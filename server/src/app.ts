import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { readFileSync, existsSync } from 'node:fs';
import { extname, join, normalize } from 'node:path';
import { authRoutes } from './auth.js';
import { billingRoutes, findPublicQuote } from './billing.js';
import type { AppDeps, Env } from './ctx.js';
import { opsRoutes } from './ops.js';
import { PUBLIC_CSP, pickLang, quotePage, resetPage } from './public-pages.js';

const MIME: Record<string, string> = {
  '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.webp': 'image/webp',
};

export function createApp(deps: AppDeps): Hono<Env> {
  const app = new Hono<Env>();
  // Em producao defina CORS_ORIGINS (lista separada por virgula); vazio reflete a origem (so desenvolvimento).
  const allowed = deps.config.corsOrigins;
  app.use('*', cors({
    origin: (origin) => (allowed.length === 0 ? origin : allowed.includes(origin) ? origin : null),
    credentials: true,
  }));

  app.get('/api/health', (c) => c.json({ ok: true, service: 'orvik' }));
  app.get('/api/config', (c) => c.json({
    mapLinkTemplate: deps.config.mapLinkTemplate,
    providers: {
      pix: Boolean(deps.config.pixKey),
      mercadopago: Boolean(deps.config.mercadoPagoToken),
      stripe: Boolean(deps.config.stripeSecretKey),
    },
    smtpConfigured: deps.mailer.configured,
  }));

  app.route('/api', authRoutes(deps));
  app.route('/api', opsRoutes(deps));
  app.route('/api', billingRoutes(deps));

  // Paginas publicas dos links enviados por e-mail/mensagem (sem conta).
  const html = (c: { body: (b: string, s: number, h: Record<string, string>) => Response }, body: string, status = 200) =>
    c.body(body, status, { 'content-type': 'text/html; charset=utf-8', 'content-security-policy': PUBLIC_CSP,
      'referrer-policy': 'no-referrer', 'cache-control': 'no-store' });
  app.get('/orcamento/:token', (c) => {
    const lang = pickLang(c.req.header('accept-language'), c.req.query('lang'));
    const token = c.req.param('token') as string;
    const quote = findPublicQuote(deps.db, deps.config.appSecret, token);
    if (!quote) return html(c, quotePage(lang, token, null), 404);
    return html(c, quotePage(lang, token, {
      title: String(quote.title), clientName: String(quote.client_name),
      companyName: String(quote.company_name), companyLogo: (quote.company_logo as string | null) ?? null,
      status: String(quote.status), totalCents: Number(quote.total_cents),
      items: JSON.parse(String(quote.items_json)),
    }));
  });
  app.get('/redefinir', (c) => html(c,
    resetPage(pickLang(c.req.header('accept-language'), c.req.query('lang')), c.req.query('token') ?? '')));

  app.get('/uploads/:name', (c) => {
    const name = normalize((c.req.param('name') as string)).replace(/^(\.\.[/\\])+/, '');
    const path = join(deps.config.uploadDir, name);
    if (!existsSync(path)) return c.json({ error: 'nao_encontrado' }, 404);
    return c.body(readFileSync(path), 200, {
      'content-type': MIME[extname(name).toLowerCase()] ?? 'application/octet-stream',
      'cache-control': 'public, max-age=86400',
      'access-control-allow-origin': '*',
    });
  });

  app.notFound((c) => c.json({ error: 'rota_nao_encontrada' }, 404));
  return app;
}
