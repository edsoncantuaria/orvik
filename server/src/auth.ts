import { Hono } from 'hono';
import {
  cookieSecure, createSession, rateLimited, readBody, requireGestor, requireUser, saveImage, sessionToken, str,
  SESSION_COOKIE, type AppDeps, type Env, type UserRow,
} from './ctx.js';
import { all, newId, nowIso, one, run } from './db.js';
import { hashPassword, isEmail, newToken, sha256, verifyPassword } from './util.js';

interface CompanyRow {
  id: string; name: string; document: string; phone: string; email: string;
  address: string; logo_path: string | null;
}

const publicUser = (u: UserRow) => ({ id: u.id, name: u.name, email: u.email, role: u.role });
const publicCompany = (c: CompanyRow) => ({
  id: c.id, name: c.name, document: c.document, phone: c.phone, email: c.email,
  address: c.address, logoPath: c.logo_path,
});

export function authRoutes(deps: AppDeps): Hono<Env> {
  const app = new Hono<Env>();
  const { db } = deps;

  const sessionResponse = (c: Parameters<typeof readBody>[0], user: UserRow) => {
    const token = newToken();
    createSession(db, user.id, token);
    c.header('Set-Cookie',
      `${SESSION_COOKIE}=${token}; HttpOnly; Path=/; Max-Age=${30 * 86400}; SameSite=Lax${cookieSecure(deps)}`);
    const company = one<CompanyRow>(db, 'SELECT * FROM companies WHERE id = ?', user.company_id);
    return c.json({ token, user: publicUser(user), company: company ? publicCompany(company) : null });
  };

  app.post('/auth/register', async (c) => {
    const body = await readBody(c);
    const companyName = str(body.companyName); const name = str(body.name);
    const email = str(body.email).toLowerCase(); const password = str(body.password);
    if (!companyName || !name || !isEmail(email) || password.length < 8) {
      return c.json({ error: 'dados_invalidos', detail: 'empresa, nome, e-mail valido e senha de 8+ caracteres' }, 422);
    }
    if (one(db, 'SELECT id FROM users WHERE email = ?', email)) {
      return c.json({ error: 'email_em_uso' }, 409);
    }
    const companyId = newId(); const userId = newId();
    run(db, 'INSERT INTO companies (id, name, email, created_at) VALUES (?,?,?,?)',
      companyId, companyName, email, nowIso());
    run(db, `INSERT INTO users (id, company_id, name, email, password_hash, role, created_at)
             VALUES (?,?,?,?,?,'gestor',?)`,
      userId, companyId, name, email, hashPassword(password), nowIso());
    const user = one<UserRow>(db, 'SELECT * FROM users WHERE id = ?', userId) as UserRow;
    return sessionResponse(c, user);
  });

  app.post('/auth/login', async (c) => {
    const body = await readBody(c);
    const email = str(body.email).toLowerCase(); const password = str(body.password);
    if (rateLimited(`login:${email}`)) return c.json({ error: 'muitas_tentativas' }, 429);
    const user = one<UserRow>(db, 'SELECT * FROM users WHERE email = ? AND active = 1', email);
    if (!user || !verifyPassword(password, user.password_hash)) {
      return c.json({ error: 'credenciais_invalidas' }, 401);
    }
    return sessionResponse(c, user);
  });

  app.post('/auth/logout', requireUser(deps), async (c) => {
    const token = sessionToken(c);
    if (token) run(db, 'DELETE FROM sessions WHERE token_hash = ?', sha256(token));
    c.header('Set-Cookie', `${SESSION_COOKIE}=; HttpOnly; Path=/; Max-Age=0; SameSite=Lax${cookieSecure(deps)}`);
    return c.json({ ok: true });
  });

  app.get('/me', requireUser(deps), (c) => {
    const user = c.get('user');
    const company = one<CompanyRow>(db, 'SELECT * FROM companies WHERE id = ?', user.company_id);
    return c.json({ user: publicUser(user), company: company ? publicCompany(company) : null });
  });

  app.post('/auth/forgot', async (c) => {
    const body = await readBody(c);
    const email = str(body.email).toLowerCase();
    if (rateLimited(`forgot:${email}`, 5)) return c.json({ error: 'muitas_tentativas' }, 429);
    const user = one<UserRow>(db, 'SELECT * FROM users WHERE email = ? AND active = 1', email);
    if (!user) return c.json({ ok: true }); // nao revela se o e-mail existe
    if (!deps.mailer.configured) {
      return c.json({ error: 'smtp_nao_configurado', detail: 'recuperacao por e-mail indisponivel neste servidor' }, 503);
    }
    const token = newToken();
    run(db, 'INSERT INTO password_resets (token_hash, user_id, expires_at) VALUES (?,?,?)',
      sha256(token), user.id, new Date(Date.now() + 3600_000).toISOString());
    const link = `${deps.config.publicBaseUrl}/redefinir?token=${token}`;
    await deps.mailer.send(email, 'Orvik: redefina a sua senha',
      `Ola, ${user.name}. Foi recebido um pedido para redefinir a sua senha no Orvik.\n` +
      `Abra este link em ate 1 hora: ${link}\nSe nao foi voce, ignore este e-mail.`);
    return c.json({ ok: true });
  });

  app.post('/auth/reset', async (c) => {
    const body = await readBody(c);
    const token = str(body.token); const password = str(body.password);
    if (!token || password.length < 8) return c.json({ error: 'dados_invalidos' }, 422);
    const reset = one<{ user_id: string; expires_at: string; used_at: string | null }>(
      db, 'SELECT * FROM password_resets WHERE token_hash = ?', sha256(token));
    if (!reset || reset.used_at || reset.expires_at < nowIso()) {
      return c.json({ error: 'token_invalido' }, 400);
    }
    run(db, 'UPDATE users SET password_hash = ? WHERE id = ?', hashPassword(password), reset.user_id);
    run(db, 'UPDATE password_resets SET used_at = ? WHERE token_hash = ?', nowIso(), sha256(token));
    run(db, 'DELETE FROM sessions WHERE user_id = ?', reset.user_id);
    return c.json({ ok: true });
  });

  app.get('/users', requireUser(deps), (c) => {
    const rows = all<UserRow>(db,
      'SELECT * FROM users WHERE company_id = ? AND active = 1 ORDER BY name', c.get('user').company_id);
    return c.json({ users: rows.map(publicUser) });
  });

  app.post('/users', requireUser(deps), async (c) => {
    const denied = requireGestor(c); if (denied) return denied;
    const body = await readBody(c);
    const name = str(body.name); const email = str(body.email).toLowerCase();
    const password = str(body.password);
    const role = body.role === 'gestor' ? 'gestor' : 'tecnico';
    if (!name || !isEmail(email) || password.length < 8) return c.json({ error: 'dados_invalidos' }, 422);
    if (one(db, 'SELECT id FROM users WHERE email = ?', email)) return c.json({ error: 'email_em_uso' }, 409);
    const id = newId();
    run(db, `INSERT INTO users (id, company_id, name, email, password_hash, role, created_at)
             VALUES (?,?,?,?,?,?,?)`,
      id, c.get('user').company_id, name, email, hashPassword(password), role, nowIso());
    return c.json({ user: { id, name, email, role } }, 201);
  });

  app.put('/company', requireUser(deps), async (c) => {
    const denied = requireGestor(c); if (denied) return denied;
    const body = await readBody(c);
    const companyId = c.get('user').company_id;
    const current = one<CompanyRow>(db, 'SELECT * FROM companies WHERE id = ?', companyId) as CompanyRow;
    run(db, `UPDATE companies SET name = ?, document = ?, phone = ?, email = ?, address = ?
             WHERE id = ?`,
      str(body.name, current.name), str(body.document, current.document),
      str(body.phone, current.phone), str(body.email, current.email),
      str(body.address, current.address), companyId);
    const updated = one<CompanyRow>(db, 'SELECT * FROM companies WHERE id = ?', companyId) as CompanyRow;
    return c.json({ company: publicCompany(updated) });
  });

  app.post('/company/logo', requireUser(deps), async (c) => {
    const denied = requireGestor(c); if (denied) return denied;
    const form = await c.req.formData().catch(() => null);
    const file = form?.get('photo');
    const path = await saveImage(deps, c.get('user').company_id,
      file instanceof File ? file : null, null);
    if (!path) return c.json({ error: 'imagem_invalida' }, 422);
    run(db, 'UPDATE companies SET logo_path = ? WHERE id = ?', path, c.get('user').company_id);
    return c.json({ logoPath: path });
  });

  return app;
}
