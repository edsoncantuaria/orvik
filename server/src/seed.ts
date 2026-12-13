import { loadConfig } from './config.js';
import { newId, nowIso, openDb, one, run } from './db.js';
import { hashPassword } from './util.js';

/** Optional demo seed. Credentials come from env, never from code. */
const email = process.env.SEED_EMAIL ?? '';
const password = process.env.SEED_PASSWORD ?? '';
if (!email || password.length < 8) {
  process.stderr.write('Defina SEED_EMAIL e SEED_PASSWORD (8+ caracteres) para semear a demonstracao.\n');
  process.exit(1);
}
const config = loadConfig();
const db = openDb(config.dbPath);
if (one(db, 'SELECT id FROM users WHERE email = ?', email)) {
  process.stdout.write('Seed ja aplicado para este e-mail.\n');
  process.exit(0);
}
const companyId = newId(); const gestorId = newId(); const tecnicoId = newId();
run(db, 'INSERT INTO companies (id, name, email, phone, address, created_at) VALUES (?,?,?,?,?,?)',
  companyId, 'Clima Sul Assistencia (demonstracao)', email, '(21) 4000-0000',
  'Rua das Palmeiras, 120 - Rio de Janeiro/RJ', nowIso());
run(db, `INSERT INTO users (id, company_id, name, email, password_hash, role, created_at)
         VALUES (?,?,?,?,?,'gestor',?)`,
  gestorId, companyId, 'Marina Duarte', email, hashPassword(password), nowIso());
run(db, `INSERT INTO users (id, company_id, name, email, password_hash, role, created_at)
         VALUES (?,?,?,?,?,'tecnico',?)`,
  tecnicoId, companyId, 'Rafael Costa', `tecnico+${email}`, hashPassword(password), nowIso());

const clients = [
  ['Padaria Trigo Real', 'Av. Central, 450 - Centro', '(21) 98888-1001'],
  ['Condominio Vista Alegre', 'Rua do Lago, 88 - Barra', '(21) 97777-2002'],
  ['Mercado Bom Preco', 'Estrada Velha, 1200 - Campo Grande', '(21) 96666-3003'],
  ['Clinica Vida Plena', 'Rua Saude, 33 - Tijuca', '(21) 95555-4004'],
];
const clientIds = clients.map(([name, address, phone]) => {
  const id = newId();
  run(db, `INSERT INTO clients (id, company_id, name, phone, address, created_at, updated_at)
           VALUES (?,?,?,?,?,?,?)`, id, companyId, name, phone, address, nowIso(), nowIso());
  return id;
});
const equipmentId = newId();
run(db, `INSERT INTO equipments (id, company_id, client_id, name, brand, model, serial, created_at, updated_at)
         VALUES (?,?,?,?,?,?,?,?,?)`,
  equipmentId, companyId, clientIds[0], 'Ar-condicionado split 18.000 BTU', 'FrioMax', 'FM-18INV',
  'SN-884120', nowIso(), nowIso());
const parts: [string, string, number, number][] = [
  ['FLT-01', 'Filtro de ar split', 24, 4590],
  ['GAS-410', 'Gas refrigerante R410A (kg)', 9, 18900],
  ['CAP-35', 'Capacitor 35uF', 3, 3290],
  ['PLQ-INV', 'Placa inverter universal', 5, 54900],
];
for (const [sku, name, stock, price] of parts) {
  run(db, `INSERT INTO parts (id, company_id, sku, name, stock, min_stock, price_cents, created_at, updated_at)
           VALUES (?,?,?,?,?,2,?,?,?)`, newId(), companyId, sku, name, stock, price, nowIso(), nowIso());
}
const today = new Date().toLocaleDateString('en-CA');
const orders: [string, number, string, string, string][] = [
  ['Manutencao preventiva do split da loja', 0, '08:00', 'normal', 'agendada'],
  ['Troca de capacitor do condensador', 1, '10:30', 'alta', 'a_caminho'],
  ['Instalacao de split 12.000 BTU', 2, '13:00', 'normal', 'agendada'],
  ['Reparo de vazamento na tubulacao', 3, '15:30', 'urgente', 'agendada'],
];
orders.forEach(([title, clientIdx, time, priority, status], i) => {
  const id = newId();
  run(db, `INSERT INTO work_orders (id, company_id, code, client_id, equipment_id, technician_id,
           title, description, status, priority, scheduled_date, scheduled_time, route_order,
           address, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)`,
    id, companyId, `OS-${String(i + 1).padStart(4, '0')}`, clientIds[clientIdx],
    i === 0 ? equipmentId : null, tecnicoId, title,
    'Atendimento de demonstracao com dados ficticios.', status, priority, today, time, i + 1,
    clients[clientIdx]?.[1] ?? '', nowIso(), nowIso());
  ['Conferir energia e disjuntor', 'Fotografar antes do servico', 'Testar funcionamento com o cliente']
    .forEach((label, pos) => {
      run(db, 'INSERT INTO checklist_items (id, order_id, label, position) VALUES (?,?,?,?)',
        newId(), id, label, pos);
    });
});
process.stdout.write(`Seed aplicado: empresa de demonstracao criada para ${email}\n`);
