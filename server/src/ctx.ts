import type { Context } from 'hono';
import { mkdirSync, writeFileSync } from 'node:fs';
import { extname, join } from 'node:path';
import type { Config } from './config.js';
import { newId, nowIso, one, run, type Db } from './db.js';
import type { Mailer } from './mail.js';
import type { FetchFn } from './payments.js';
import { sha256 } from './util.js';

export interface UserRow {
  id: string; company_id: string; name: string; email: string;
  password_hash: string; role: 'gestor' | 'tecnico'; active: number;
}

export interface AppDeps {
  db: Db;
  config: Config;
  mailer: Mailer;
  fetchFn?: FetchFn;
}

export type Env = { Variables: { user: UserRow } };
export type Ctx = Context<Env>;

export const SESSION_COOKIE = 'orvik_session';
export const SESSION_DAYS = 30;

/** `; Secure` quando a URL publica e https (cookie nunca viaja em http em producao). */
export const cookieSecure = (deps: AppDeps): string =>
  deps.config.publicBaseUrl.startsWith('https://') ? '; Secure' : '';

export function sessionToken(c: Ctx): string | null {
  const auth = c.req.header('authorization') ?? '';
  if (auth.startsWith('Bearer ')) return auth.slice(7);
  const cookie = (c.req.header('cookie') ?? '').split(';').map((p) => p.trim())
    .find((p) => p.startsWith(`${SESSION_COOKIE}=`));
  return cookie ? cookie.slice(SESSION_COOKIE.length + 1) : null;
}

export function createSession(db: Db, userId: string, token: string): void {
  const expires = new Date(Date.now() + SESSION_DAYS * 86400_000).toISOString();
  run(db, 'INSERT INTO sessions (token_hash, user_id, expires_at, created_at) VALUES (?,?,?,?)',
    sha256(token), userId, expires, nowIso());
}

export function userFromRequest(deps: AppDeps, c: Ctx): UserRow | null {
  const auth = c.req.header('authorization') ?? '';
  const cookie = c.req.header('cookie') ?? '';
  const fromCookie = cookie.split(';').map((p) => p.trim())
    .find((p) => p.startsWith(`${SESSION_COOKIE}=`))?.slice(SESSION_COOKIE.length + 1);
  const token = auth.startsWith('Bearer ') ? auth.slice(7) : fromCookie;
  if (!token) return null;
  const row = one<UserRow & { expires_at: string }>(deps.db,
    `SELECT u.*, s.expires_at FROM sessions s JOIN users u ON u.id = s.user_id
     WHERE s.token_hash = ? AND u.active = 1`, sha256(token));
  if (!row || row.expires_at < nowIso()) return null;
  return row;
}

export function requireUser(deps: AppDeps) {
  return async (c: Ctx, next: () => Promise<void>): Promise<Response | void> => {
    const user = userFromRequest(deps, c);
    if (!user) return c.json({ error: 'nao_autenticado' }, 401);
    c.set('user', user);
    await next();
  };
}

export function requireGestor(c: Ctx): Response | null {
  return c.get('user').role === 'gestor' ? null : c.json({ error: 'somente_gestor' }, 403);
}

const ALLOWED_IMAGE = new Set(['.png', '.jpg', '.jpeg', '.webp']);

/** Saves an uploaded image (multipart file or base64) and returns its public path. */
export async function saveImage(
  deps: AppDeps, companyId: string, file: File | null, base64: string | null,
): Promise<string | null> {
  mkdirSync(deps.config.uploadDir, { recursive: true });
  if (file && file.size > 0) {
    const ext = extname(file.name).toLowerCase() || '.jpg';
    if (!ALLOWED_IMAGE.has(ext) || file.size > 8 * 1024 * 1024) return null;
    const name = `${companyId}-${newId()}${ext}`;
    writeFileSync(join(deps.config.uploadDir, name), Buffer.from(await file.arrayBuffer()));
    return `/uploads/${name}`;
  }
  if (base64) {
    const match = /^data:image\/(png|jpeg|webp);base64,(.+)$/.exec(base64);
    if (!match) return null;
    const ext = match[1] === 'jpeg' ? '.jpg' : `.${match[1]}`;
    const name = `${companyId}-${newId()}${ext}`;
    writeFileSync(join(deps.config.uploadDir, name), Buffer.from(match[2] as string, 'base64'));
    return `/uploads/${name}`;
  }
  return null;
}

export async function readBody(c: Ctx): Promise<Record<string, unknown>> {
  try {
    return (await c.req.json()) as Record<string, unknown>;
  } catch {
    return {};
  }
}

export const str = (v: unknown, fallback = ''): string =>
  typeof v === 'string' ? v.trim() : fallback;
export const num = (v: unknown, fallback = 0): number =>
  typeof v === 'number' && Number.isFinite(v) ? v : fallback;

const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;
const TIME_RE = /^([01]\d|2[0-3]):[0-5]\d$/;
export const validDate = (v: string): boolean => DATE_RE.test(v) && !Number.isNaN(Date.parse(v));
export const validTime = (v: string): boolean => TIME_RE.test(v);

/** True when the row exists and belongs to the company (isolation guard for foreign ids). */
export function ownedBy(db: Db, table: 'clients' | 'equipments' | 'users' | 'work_orders' | 'quotes',
  id: string, companyId: string): boolean {
  return Boolean(one(db, `SELECT id FROM ${table} WHERE id = ? AND company_id = ?`, id, companyId));
}

const attempts = new Map<string, { count: number; resetAt: number }>();

/** Small in-memory rate limit for sensitive routes. */
export function rateLimited(key: string, limit = 20, windowMs = 15 * 60_000): boolean {
  const now = Date.now();
  const entry = attempts.get(key);
  if (!entry || entry.resetAt < now) {
    attempts.set(key, { count: 1, resetAt: now + windowMs });
    return false;
  }
  entry.count += 1;
  return entry.count > limit;
}
