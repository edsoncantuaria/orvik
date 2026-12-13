import { DatabaseSync } from 'node:sqlite';
import { mkdirSync } from 'node:fs';
import { dirname } from 'node:path';

export type Db = DatabaseSync;

const SCHEMA = `
CREATE TABLE IF NOT EXISTS companies (
  id TEXT PRIMARY KEY, name TEXT NOT NULL, document TEXT NOT NULL DEFAULT '',
  phone TEXT NOT NULL DEFAULT '', email TEXT NOT NULL DEFAULT '',
  address TEXT NOT NULL DEFAULT '', logo_path TEXT, created_at TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY, company_id TEXT NOT NULL REFERENCES companies(id),
  name TEXT NOT NULL, email TEXT NOT NULL UNIQUE, password_hash TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('gestor','tecnico')), active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS sessions (
  token_hash TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id),
  expires_at TEXT NOT NULL, created_at TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS password_resets (
  token_hash TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id),
  expires_at TEXT NOT NULL, used_at TEXT
);
CREATE TABLE IF NOT EXISTS clients (
  id TEXT PRIMARY KEY, company_id TEXT NOT NULL, name TEXT NOT NULL,
  document TEXT NOT NULL DEFAULT '', phone TEXT NOT NULL DEFAULT '',
  email TEXT NOT NULL DEFAULT '', address TEXT NOT NULL DEFAULT '',
  notes TEXT NOT NULL DEFAULT '', photo_path TEXT, created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL, version INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE IF NOT EXISTS equipments (
  id TEXT PRIMARY KEY, company_id TEXT NOT NULL, client_id TEXT NOT NULL REFERENCES clients(id),
  name TEXT NOT NULL, brand TEXT NOT NULL DEFAULT '', model TEXT NOT NULL DEFAULT '',
  serial TEXT NOT NULL DEFAULT '', notes TEXT NOT NULL DEFAULT '', photo_path TEXT,
  created_at TEXT NOT NULL, updated_at TEXT NOT NULL, version INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE IF NOT EXISTS parts (
  id TEXT PRIMARY KEY, company_id TEXT NOT NULL, sku TEXT NOT NULL DEFAULT '',
  name TEXT NOT NULL, unit TEXT NOT NULL DEFAULT 'un', stock INTEGER NOT NULL DEFAULT 0,
  min_stock INTEGER NOT NULL DEFAULT 0, price_cents INTEGER NOT NULL DEFAULT 0,
  photo_path TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
  version INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE IF NOT EXISTS work_orders (
  id TEXT PRIMARY KEY, company_id TEXT NOT NULL, code TEXT NOT NULL,
  client_id TEXT NOT NULL REFERENCES clients(id), equipment_id TEXT,
  technician_id TEXT, title TEXT NOT NULL, description TEXT NOT NULL DEFAULT '',
  status TEXT NOT NULL DEFAULT 'agendada'
    CHECK (status IN ('agendada','a_caminho','em_execucao','pausada','concluida','cancelada')),
  priority TEXT NOT NULL DEFAULT 'normal' CHECK (priority IN ('baixa','normal','alta','urgente')),
  scheduled_date TEXT NOT NULL, scheduled_time TEXT NOT NULL DEFAULT '08:00',
  route_order INTEGER NOT NULL DEFAULT 0, address TEXT NOT NULL DEFAULT '',
  travel_minutes INTEGER, execution_minutes INTEGER,
  started_at TEXT, finished_at TEXT, signature_path TEXT, signed_by TEXT NOT NULL DEFAULT '',
  conflict_note TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
  version INTEGER NOT NULL DEFAULT 1, UNIQUE (company_id, code)
);
CREATE TABLE IF NOT EXISTS checklist_items (
  id TEXT PRIMARY KEY, order_id TEXT NOT NULL REFERENCES work_orders(id),
  label TEXT NOT NULL, done INTEGER NOT NULL DEFAULT 0, position INTEGER NOT NULL DEFAULT 0,
  done_at TEXT
);
CREATE TABLE IF NOT EXISTS order_photos (
  id TEXT PRIMARY KEY, order_id TEXT NOT NULL REFERENCES work_orders(id),
  kind TEXT NOT NULL CHECK (kind IN ('antes','depois','outra')),
  path TEXT NOT NULL, caption TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS order_parts (
  id TEXT PRIMARY KEY, order_id TEXT NOT NULL REFERENCES work_orders(id),
  part_id TEXT NOT NULL REFERENCES parts(id), quantity INTEGER NOT NULL,
  unit_price_cents INTEGER NOT NULL, created_at TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS quotes (
  id TEXT PRIMARY KEY, company_id TEXT NOT NULL, client_id TEXT NOT NULL,
  order_id TEXT, title TEXT NOT NULL, items_json TEXT NOT NULL DEFAULT '[]',
  total_cents INTEGER NOT NULL DEFAULT 0,
  status TEXT NOT NULL DEFAULT 'enviado' CHECK (status IN ('rascunho','enviado','aprovado','recusado')),
  decided_at TEXT, decided_by TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL, updated_at TEXT NOT NULL, version INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE IF NOT EXISTS charges (
  id TEXT PRIMARY KEY, company_id TEXT NOT NULL, client_id TEXT NOT NULL,
  order_id TEXT, quote_id TEXT, description TEXT NOT NULL DEFAULT '',
  amount_cents INTEGER NOT NULL, paid_cents INTEGER NOT NULL DEFAULT 0,
  installments INTEGER NOT NULL DEFAULT 1,
  method TEXT NOT NULL DEFAULT 'pix' CHECK (method IN ('pix','mercadopago','stripe','manual')),
  status TEXT NOT NULL DEFAULT 'aberta' CHECK (status IN ('aberta','parcial','paga','cancelada')),
  provider_ref TEXT, checkout_url TEXT, pix_payload TEXT, due_date TEXT,
  created_at TEXT NOT NULL, updated_at TEXT NOT NULL, version INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE IF NOT EXISTS payments (
  id TEXT PRIMARY KEY, charge_id TEXT NOT NULL REFERENCES charges(id),
  amount_cents INTEGER NOT NULL, method TEXT NOT NULL DEFAULT 'pix',
  provider_ref TEXT, receipt_code TEXT NOT NULL, created_at TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS sync_log (
  mutation_id TEXT PRIMARY KEY, company_id TEXT NOT NULL, user_id TEXT NOT NULL,
  entity TEXT NOT NULL, entity_id TEXT NOT NULL, applied_at TEXT NOT NULL
);
`;

export function openDb(path: string): Db {
  if (path !== ':memory:') mkdirSync(dirname(path), { recursive: true });
  const db = new DatabaseSync(path);
  db.exec('PRAGMA journal_mode = WAL; PRAGMA foreign_keys = ON;');
  db.exec(SCHEMA);
  return db;
}

export const nowIso = (): string => new Date().toISOString();
export const newId = (): string => crypto.randomUUID();

export function one<T>(db: Db, sql: string, ...params: (string | number | null)[]): T | undefined {
  return db.prepare(sql).get(...params) as T | undefined;
}
export function all<T>(db: Db, sql: string, ...params: (string | number | null)[]): T[] {
  return db.prepare(sql).all(...params) as T[];
}
export function run(db: Db, sql: string, ...params: (string | number | null)[]): void {
  db.prepare(sql).run(...params);
}
