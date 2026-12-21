import { spawn } from 'node:child_process';
import { createServer } from 'node:http';
import { mkdtempSync, readFileSync, existsSync, statSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { extname, join } from 'node:path';

// A porta pode ser trocada por env (E2E_API_PORT) quando a 8787 estiver ocupada;
// nesse caso o web precisa ser compilado com `npm run build:web:e2e` na mesma porta.
export const API_PORT = Number(process.env.E2E_API_PORT ?? 8787);
export const WEB_PORT = 18788;
export const API = `http://localhost:${API_PORT}`;
export const WEB = `http://localhost:${WEB_PORT}`;

const MIME = {
  '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css',
  '.json': 'application/json', '.png': 'image/png', '.wasm': 'application/wasm',
  '.ttf': 'font/ttf', '.woff2': 'font/woff2',
};

// Fictional facade/equipment photo fixtures drawn for the demo seed.
const FACADE_PNG = readFileSync(new URL('./fixtures/fachada.png', import.meta.url));
const EQUIPMENT_PNG = readFileSync(new URL('./fixtures/equipamento.png', import.meta.url));

async function api(path, { method = 'GET', token, body, form } = {}) {
  const res = await fetch(`${API}${path}`, {
    method,
    headers: {
      ...(body ? { 'content-type': 'application/json' } : {}),
      ...(token ? { authorization: `Bearer ${token}` } : {}),
    },
    body: form ?? (body ? JSON.stringify(body) : undefined),
  });
  if (!res.ok) throw new Error(`${method} ${path} -> ${res.status} ${await res.text()}`);
  return res.json();
}

export async function startStack() {
  const dir = mkdtempSync(join(tmpdir(), 'orvik-e2e-'));
  const server = spawn('npx', ['tsx', 'src/index.ts'], {
    cwd: new URL('../server', import.meta.url).pathname,
    env: {
      ...process.env, PORT: String(API_PORT), DB_PATH: join(dir, 'e2e.db'),
      UPLOAD_DIR: join(dir, 'uploads'), APP_SECRET: 'e2e-secret',
      PIX_KEY: 'loja@exemplo.com', PIX_NAME: 'ORVIK DEMO', PIX_CITY: 'RIO',
      PUBLIC_BASE_URL: API,
    },
    stdio: 'pipe',
    detached: true,
  });
  process.on('exit', () => { try { process.kill(-server.pid, 'SIGKILL'); } catch { /* ja morreu */ } });
  for (let i = 0; i < 60; i += 1) {
    try {
      const res = await fetch(`${API}/api/health`);
      if (res.ok) break;
    } catch { /* sobe em instantes */ }
    await new Promise((r) => setTimeout(r, 500));
  }

  const webRoot = new URL('../app/build/web', import.meta.url).pathname;
  const web = createServer((req, res) => {
    const url = new URL(req.url, WEB);
    let path = join(webRoot, url.pathname === '/' ? 'index.html' : url.pathname);
    if (!existsSync(path) || statSync(path).isDirectory()) path = join(webRoot, 'index.html');
    res.writeHead(200, { 'content-type': MIME[extname(path)] ?? 'application/octet-stream' });
    res.end(readFileSync(path));
  });
  await new Promise((r) => web.listen(WEB_PORT, r));

  return {
    async stop() {
      try { process.kill(-server.pid, 'SIGTERM'); } catch { server.kill('SIGTERM'); }
      web.close();
    },
  };
}

/** Registers a fictional company and fills route, stock, quote and charge. */
export async function seedDemo() {
  const email = `demo-${Date.now()}@exemplo.com`;
  const password = 'senha-demonstracao-1';
  const { token } = await api('/api/auth/register', {
    method: 'POST',
    body: { companyName: 'Clima Sul Assistência', name: 'Marina Duarte', email, password },
  });
  const today = new Date().toLocaleDateString('en-CA');
  // Segundo tecnico: o quadro do dia mostra uma coluna por tecnico.
  const rafael = await api('/api/users', {
    method: 'POST', token,
    body: { name: 'Rafael Lima', email: `rafael-${Date.now()}@exemplo.com`, password: 'senha-tecnico-1', role: 'tecnico' },
  });
  const clients = [];
  for (const [name, address, phone] of [
    ['Padaria Trigo Real', 'Av. Central, 450 - Centro', '(21) 98888-1001'],
    ['Condomínio Vista Alegre', 'Rua do Lago, 88 - Barra', '(21) 97777-2002'],
    ['Mercado Bom Preço', 'Estrada Velha, 1200 - Campo Grande', '(21) 96666-3003'],
    ['Clínica Vida Plena', 'Rua Saúde, 33 - Tijuca', '(21) 95555-4004'],
  ]) {
    const { client } = await api('/api/clients', {
      method: 'POST', token, body: { name, address, phone, email: 'contato@exemplo.com' },
    });
    const form = new FormData();
    form.append('photo', new Blob([FACADE_PNG], { type: 'image/png' }), 'fachada.png');
    await api(`/api/clients/${client.id}/photo`, { method: 'POST', token, form });
    clients.push(client);
  }
  const { equipment } = await api('/api/equipments', {
    method: 'POST', token,
    body: { clientId: clients[0].id, name: 'Split 18.000 BTU', brand: 'FrioMax', model: 'FM-18INV', serial: 'SN-884120' },
  });
  const eqForm = new FormData();
  eqForm.append('photo', new Blob([EQUIPMENT_PNG], { type: 'image/png' }), 'equipamento.png');
  await api(`/api/equipments/${equipment.id}/photo`, { method: 'POST', token, form: eqForm });

  for (const [sku, name, stock, priceCents] of [
    ['FLT-01', 'Filtro de ar split', 24, 4590],
    ['GAS-410', 'Gás refrigerante R410A (kg)', 9, 18900],
    ['CAP-35', 'Capacitor 35uF', 2, 3290],
  ]) {
    await api('/api/parts', { method: 'POST', token, body: { sku, name, stock, minStock: 3, priceCents } });
  }

  const orders = [];
  for (const [i, title, time, status] of [
    [0, 'Manutenção preventiva do split da loja', '08:00', 'concluida'],
    [1, 'Troca de capacitor do condensador', '10:30', 'a_caminho'],
    [2, 'Instalação de split 12.000 BTU', '13:00', 'agendada'],
    [3, 'Reparo de vazamento na tubulação', '15:30', 'agendada'],
  ]) {
    const { order } = await api('/api/work-orders', {
      method: 'POST', token,
      body: {
        title, clientId: clients[i].id, equipmentId: i === 0 ? equipment.id : undefined,
        technicianId: i >= 2 ? rafael.user.id : undefined,
        scheduledDate: today, scheduledTime: time, routeOrder: i + 1,
        address: clients[i].address, description: 'Atendimento com dados fictícios de demonstração.',
        checklist: ['Conferir energia e disjuntor', 'Fotografar antes do serviço', 'Testar com o cliente'],
      },
    });
    if (status !== 'agendada') {
      await api(`/api/work-orders/${order.id}`, { method: 'PATCH', token, body: { status } });
    }
    orders.push(order);
  }

  const { approvalUrl } = await api('/api/quotes', {
    method: 'POST', token,
    body: {
      title: 'Troca de placa inverter', clientId: clients[1].id,
      items: [{ label: 'Placa inverter universal', quantity: 1, unitPriceCents: 54900 }],
    },
  });
  await api('/api/charges', {
    method: 'POST', token,
    body: {
      clientId: clients[0].id, orderId: orders[0].id, amountCents: 38000,
      installments: 3, method: 'pix', description: 'Manutenção preventiva',
    },
  });
  return { email, password, token, approvalUrl, clients, orders };
}
