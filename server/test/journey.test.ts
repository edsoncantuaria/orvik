import { createHmac } from 'node:crypto';
import { mkdtempSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { createApp } from '../src/app.js';
import { loadConfig } from '../src/config.js';
import { openDb } from '../src/db.js';

type Obj = Record<string, any>; // eslint-disable-line @typescript-eslint/no-explicit-any

function boot() {
  const dir = mkdtempSync(join(tmpdir(), 'orvik-journey-'));
  const config = loadConfig({
    ...process.env, DB_PATH: ':memory:', UPLOAD_DIR: dir, APP_SECRET: 'journey-secret',
    PIX_KEY: 'loja@exemplo.com', PIX_NAME: 'ORVIK TESTE', PIX_CITY: 'RIO',
    PIX_WEBHOOK_SECRET: 'pix-secret', STRIPE_SECRET_KEY: '', MERCADOPAGO_ACCESS_TOKEN: '',
  });
  const app = createApp({
    db: openDb(':memory:'), config,
    mailer: { configured: false, async send() { /* sem SMTP no teste */ } },
  });
  const call = async (token: string | null, method: string, path: string, body?: unknown) => {
    const res = await app.request(`/api${path}`, {
      method,
      headers: { ...(body ? { 'content-type': 'application/json' } : {}),
        ...(token ? { authorization: `Bearer ${token}` } : {}) },
      body: body ? JSON.stringify(body) : undefined,
    });
    const text = await res.text();
    let data: Obj = {};
    try { data = JSON.parse(text) as Obj; } catch { data = { raw: text }; }
    return { status: res.status, data, res };
  };
  const signUp = async (company: string, email: string) => {
    const r = await call(null, 'POST', '/auth/register',
      { companyName: company, name: `Gestor ${company}`, email, password: 'senha-forte-1' });
    expect(r.status).toBe(200);
    return r.data.token as string;
  };
  return { app, call, signUp };
}

const PNG = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAwMCAO+ip1sAAAAASUVORK5CYII=';

describe('jornada completa com dado criado no fluxo', () => {
  it('cliente com foto -> tecnico -> OS -> remarcar/cancelar -> concluir -> orcamento -> cobranca -> CSV -> relogar', async () => {
    const { app, call, signUp } = boot();
    const gestor = await signUp('Clima Sul', 'gestor@sul.exemplo.com');

    // equipe: tecnico entra com a propria senha
    const tech = await call(gestor, 'POST', '/users',
      { name: 'Rafa Tecnico', email: 'rafa@sul.exemplo.com', password: 'senha-rafa-1', role: 'tecnico' });
    expect(tech.status).toBe(201);
    const techLogin = await call(null, 'POST', '/auth/login',
      { email: 'rafa@sul.exemplo.com', password: 'senha-rafa-1' });
    const tecnico = techLogin.data.token as string;
    const technicianId = tech.data.user.id as string;

    // cliente com foto de fachada (upload multipart real)
    const client = (await call(gestor, 'POST', '/clients',
      { name: 'Padaria Trigo Real', address: 'Av. Central, 450', email: 'padaria@exemplo.com' })).data.client;
    const form = new FormData();
    form.set('photo', new File([Buffer.from(PNG.split(',')[1] as string, 'base64')], 'fachada.png', { type: 'image/png' }));
    const photo = await app.request(`/api/clients/${client.id}/photo`,
      { method: 'POST', headers: { authorization: `Bearer ${gestor}` }, body: form });
    expect(photo.status).toBe(200);
    const photoPath = ((await photo.json()) as Obj).photoPath as string;
    expect(photoPath).toMatch(/^\/uploads\/.+\.png$/);
    const served = await app.request(photoPath);
    expect(served.status).toBe(200);

    // arquivo que nao e imagem e recusado
    const bad = new FormData();
    bad.set('photo', new File(['<script>'], 'x.html', { type: 'text/html' }));
    const refused = await app.request(`/api/clients/${client.id}/photo`,
      { method: 'POST', headers: { authorization: `Bearer ${gestor}` }, body: bad });
    expect(refused.status).toBe(422);

    // equipamento e peca com estoque
    const equipment = (await call(gestor, 'POST', '/equipments',
      { name: 'Split 12.000 BTU', clientId: client.id, brand: 'Marca X' })).data.equipment;
    const part = (await call(gestor, 'POST', '/parts',
      { name: 'Capacitor 35uF', sku: 'CAP-35', stock: 4, priceCents: 8900 })).data.part;

    // OS com horario, tecnico e checklist; aparece na agenda e na rota do tecnico
    const day = '2026-12-22';
    const os1 = (await call(gestor, 'POST', '/work-orders', {
      title: 'Troca de capacitor', clientId: client.id, equipmentId: equipment.id, technicianId,
      scheduledDate: day, scheduledTime: '09:00', checklist: ['Desligar disjuntor', 'Testar com cliente'],
    })).data.order;
    const os2 = (await call(gestor, 'POST', '/work-orders', {
      title: 'Higienizacao', clientId: client.id, technicianId, scheduledDate: day, scheduledTime: '14:00',
    })).data.order;
    expect(os1.technicianName).toBe('Rafa Tecnico');
    expect(os1.equipmentName).toBe('Split 12.000 BTU');
    const agenda = await call(gestor, 'GET', `/work-orders?date=${day}`);
    expect(agenda.data.orders.map((o: Obj) => o.code)).toEqual(['OS-0001', 'OS-0002']);
    const route = await call(tecnico, 'GET', `/route?date=${day}&technicianId=${technicianId}`);
    expect(route.data.stops).toHaveLength(2);

    // horario invalido nao entra
    const badTime = await call(gestor, 'POST', '/work-orders',
      { title: 'X', clientId: client.id, scheduledDate: day, scheduledTime: '25:99' });
    expect(badTime.status).toBe(422);

    // remarcar a OS 2 reflete na agenda; cancelar sai da rota mas fica no historico
    const moved = await call(gestor, 'PATCH', `/work-orders/${os2.id}`,
      { scheduledDate: '2026-12-23', scheduledTime: '10:30' });
    expect(moved.data.order.scheduledDate).toBe('2026-12-23');
    expect((await call(gestor, 'GET', `/route?date=${day}`)).data.stops).toHaveLength(1);
    expect((await call(gestor, 'GET', `/route?date=2026-12-23`)).data.stops[0].scheduledTime).toBe('10:30');
    await call(gestor, 'PATCH', `/work-orders/${os2.id}`, { status: 'cancelada' });
    expect((await call(gestor, 'GET', `/route?date=2026-12-23`)).data.stops).toHaveLength(0);
    expect((await call(gestor, 'GET', `/work-orders/${os2.id}`)).data.order.status).toBe('cancelada');

    // tecnico executa: a caminho, inicio, checklist, fotos antes/depois, peca, assinatura, conclusao
    await call(tecnico, 'PATCH', `/work-orders/${os1.id}`, { status: 'a_caminho', travelMinutes: 18 });
    await call(tecnico, 'PATCH', `/work-orders/${os1.id}`, { status: 'em_execucao' });
    for (const item of os1.checklist as Obj[]) {
      await call(tecnico, 'PATCH', `/work-orders/${os1.id}/checklist/${item.id}`, { done: true });
    }
    for (const kind of ['antes', 'depois']) {
      const f = new FormData();
      f.set('kind', kind);
      f.set('photo', new File([Buffer.from(PNG.split(',')[1] as string, 'base64')], `${kind}.png`, { type: 'image/png' }));
      const r = await app.request(`/api/work-orders/${os1.id}/photos`,
        { method: 'POST', headers: { authorization: `Bearer ${tecnico}` }, body: f });
      expect(r.status).toBe(201);
    }
    expect((await call(tecnico, 'POST', `/work-orders/${os1.id}/parts`, { partId: part.id, quantity: 1 })).status).toBe(201);
    expect((await call(tecnico, 'POST', `/work-orders/${os1.id}/signature`,
      { imageBase64: PNG, signedBy: 'Dona Ana' })).status).toBe(200);
    const done = await call(tecnico, 'PATCH', `/work-orders/${os1.id}`, { status: 'concluida', executionMinutes: 52 });
    const finished = done.data.order;
    expect(finished.status).toBe('concluida');
    expect(finished.checklist.every((i: Obj) => i.done)).toBe(true);
    expect(finished.photos.map((p: Obj) => p.kind).sort()).toEqual(['antes', 'depois']);
    expect(finished.parts[0].quantity).toBe(1);
    expect(finished.signedBy).toBe('Dona Ana');
    expect((await call(gestor, 'GET', '/parts')).data.parts[0].stock).toBe(3);

    // orcamento por link assinado, aprovado pelo cliente sem conta
    const quote = await call(gestor, 'POST', '/quotes', {
      title: 'Troca de capacitor + mao de obra', clientId: client.id, orderId: os1.id,
      items: [{ label: 'Capacitor', quantity: 1, unitPriceCents: 8900 },
        { label: 'Mao de obra', quantity: 1, unitPriceCents: 21100 }],
    });
    expect(quote.data.quote.totalCents).toBe(30000);
    const publicView = await call(null, 'GET', `/public/quotes/${quote.data.approvalToken}`);
    expect(publicView.status).toBe(200);
    expect((await call(null, 'POST', `/public/quotes/${quote.data.approvalToken}/decide`,
      { approve: true, name: 'Dona Ana' })).data.status).toBe('aprovado');

    // cobranca da OS: parcial com recibo, cancelamento preserva o pago, nao aceita novo pagamento
    const charge = (await call(gestor, 'POST', '/charges', {
      clientId: client.id, orderId: os1.id, quoteId: quote.data.quote.id, amountCents: 30000,
      installments: 2, method: 'pix', description: 'OS-0001',
    })).data.charge;
    expect(charge.pixPayload).toContain('br.gov.bcb.pix');
    const partial = await call(gestor, 'POST', `/charges/${charge.id}/payments`, { amountCents: 10000, method: 'pix' });
    expect(partial.data.charge.status).toBe('parcial');
    const cancelled = await call(gestor, 'POST', `/charges/${charge.id}/cancel`);
    expect(cancelled.data.charge.status).toBe('cancelada');
    expect(cancelled.data.charge.paidCents).toBe(10000);
    const receipt = await call(gestor, 'GET', `/charges/${charge.id}/receipt`);
    expect(receipt.data.receipt.payments).toHaveLength(1);
    expect((await call(gestor, 'POST', `/charges/${charge.id}/payments`, { amountCents: 100 })).status).toBe(409);

    // webhook assinado nao reabre cobranca cancelada
    const hook = JSON.stringify({ chargeId: charge.id, amountCents: 20000, txid: 'tx-cancel' });
    const sig = createHmac('sha256', 'pix-secret').update(hook).digest('hex');
    await app.request('/api/webhooks/pix', { method: 'POST', headers: { 'x-pix-signature': sig }, body: hook });
    expect((await call(gestor, 'GET', `/charges/${charge.id}/receipt`)).data.receipt.paidCents).toBe(10000);

    // CSVs trazem os dados criados neste fluxo
    const orders = await app.request('/api/reports/orders.csv', { headers: { authorization: `Bearer ${gestor}` } });
    const ordersCsv = await orders.text();
    expect(ordersCsv).toContain('OS-0001');
    expect(ordersCsv).toContain('Padaria Trigo Real');
    expect(ordersCsv).toContain('Rafa Tecnico');
    const chargesCsv = await (await app.request('/api/reports/charges.csv',
      { headers: { authorization: `Bearer ${gestor}` } })).text();
    expect(chargesCsv).toContain('cancelada');
    expect(chargesCsv).toContain('10000');

    // sair e relogar: tudo persiste
    await call(gestor, 'POST', '/auth/logout');
    expect((await call(gestor, 'GET', '/me')).status).toBe(401);
    const relog = await call(null, 'POST', '/auth/login', { email: 'gestor@sul.exemplo.com', password: 'senha-forte-1' });
    const again = relog.data.token as string;
    expect((await call(again, 'GET', '/clients')).data.clients[0].photoPath).toBe(photoPath);
    expect((await call(again, 'GET', `/work-orders/${os1.id}`)).data.order.status).toBe('concluida');
  });

  it('isolamento entre empresas e papeis', async () => {
    const { app, call, signUp } = boot();
    const a = await signUp('Empresa A', 'a@exemplo.com');
    const b = await signUp('Empresa B', 'b@exemplo.com');
    const clientA = (await call(a, 'POST', '/clients', { name: 'Cliente da A' })).data.client;
    const os = (await call(a, 'POST', '/work-orders',
      { title: 'OS A', clientId: clientA.id, scheduledDate: '2026-12-22' })).data.order;
    const charge = (await call(a, 'POST', '/charges',
      { clientId: clientA.id, amountCents: 5000, method: 'pix' })).data.charge;
    const part = (await call(a, 'POST', '/parts', { name: 'Peca A', stock: 2 })).data.part;

    // B nao enxerga nem altera nada da A
    expect((await call(b, 'GET', `/work-orders/${os.id}`)).status).toBe(404);
    expect((await call(b, 'PATCH', `/work-orders/${os.id}`, { status: 'cancelada' })).status).toBe(404);
    expect((await call(b, 'GET', `/charges/${charge.id}/receipt`)).status).toBe(404);
    expect((await call(b, 'POST', `/charges/${charge.id}/cancel`)).status).toBe(404);
    expect((await call(b, 'POST', `/charges/${charge.id}/payments`, { amountCents: 100 })).status).toBe(404);
    expect((await call(b, 'POST', `/parts/${part.id}/stock`, { delta: 5 })).status).toBe(404);
    expect((await call(b, 'GET', '/clients')).data.clients).toHaveLength(0);
    expect((await call(b, 'GET', '/charges')).data.charges).toHaveLength(0);

    // B nao referencia cliente da A em OS, equipamento, orcamento ou cobranca
    const foreign = { clientId: clientA.id };
    expect((await call(b, 'POST', '/work-orders', { title: 'X', scheduledDate: '2026-12-22', ...foreign })).status).toBe(422);
    expect((await call(b, 'POST', '/equipments', { name: 'X', ...foreign })).status).toBe(422);
    expect((await call(b, 'POST', '/quotes',
      { title: 'X', items: [{ label: 'a', quantity: 1, unitPriceCents: 100 }], ...foreign })).status).toBe(422);
    expect((await call(b, 'POST', '/charges', { amountCents: 100, ...foreign })).status).toBe(422);

    // tecnico: sem cobranca, orcamento, relatorios nem equipe; estoque nao fica negativo
    await call(a, 'POST', '/users', { name: 'Tec', email: 'tec@exemplo.com', password: 'senha-tec-123', role: 'tecnico' });
    const tec = (await call(null, 'POST', '/auth/login', { email: 'tec@exemplo.com', password: 'senha-tec-123' })).data.token as string;
    for (const path of ['/charges', '/quotes', '/reports/orders.csv', '/reports/charges.csv']) {
      expect((await call(tec, 'GET', path)).status).toBe(403);
    }
    expect((await call(tec, 'POST', '/charges', { clientId: clientA.id, amountCents: 100 })).status).toBe(403);
    expect((await call(tec, 'POST', `/charges/${charge.id}/cancel`)).status).toBe(403);
    expect((await call(a, 'POST', `/parts/${part.id}/stock`, { delta: -3 })).status).toBe(409);

    // link publico so abre o proprio orcamento e rejeita token adulterado
    const quote = (await call(a, 'POST', '/quotes',
      { title: 'Q', clientId: clientA.id, items: [{ label: 'a', quantity: 1, unitPriceCents: 100 }] })).data;
    expect((await call(null, 'GET', `/public/quotes/${quote.approvalToken}`)).data.quote.title).toBe('Q');
    const forged = `${quote.approvalToken.slice(0, -2)}aa`;
    expect((await call(null, 'GET', `/public/quotes/${forged}`)).status).toBe(404);
    void app;
  });

  it('webhook repetido nao duplica pagamento e provedor sem env falha visivel', async () => {
    const { app, call, signUp } = boot();
    const token = await signUp('Empresa C', 'c@exemplo.com');
    const client = (await call(token, 'POST', '/clients', { name: 'Cliente C' })).data.client;
    const charge = (await call(token, 'POST', '/charges',
      { clientId: client.id, amountCents: 90000, method: 'pix' })).data.charge;
    const hook = JSON.stringify({ chargeId: charge.id, amountCents: 30000, txid: 'tx-repetido' });
    const sig = createHmac('sha256', 'pix-secret').update(hook).digest('hex');
    for (let i = 0; i < 3; i += 1) {
      const r = await app.request('/api/webhooks/pix', { method: 'POST', headers: { 'x-pix-signature': sig }, body: hook });
      expect(r.status).toBe(200);
    }
    const receipt = (await call(token, 'GET', `/charges/${charge.id}/receipt`)).data.receipt;
    expect(receipt.payments).toHaveLength(1);
    expect(receipt.paidCents).toBe(30000);

    // Stripe e Mercado Pago sem chave no ambiente: erro 503 honesto, sem cobranca nem recibo demo
    for (const method of ['stripe', 'mercadopago']) {
      const r = await call(token, 'POST', '/charges', { clientId: client.id, amountCents: 1000, method });
      expect(r.status).toBe(503);
      expect(r.data.error).toBe('provedor_indisponivel');
    }
    expect((await call(token, 'GET', '/charges')).data.charges).toHaveLength(1);
  });

  it('parcelas ficam entre 1 e 12 e valor invalido e recusado', async () => {
    const { call, signUp } = boot();
    const token = await signUp('Empresa D', 'd@exemplo.com');
    const client = (await call(token, 'POST', '/clients', { name: 'Cliente D' })).data.client;
    const many = (await call(token, 'POST', '/charges',
      { clientId: client.id, amountCents: 5000, installments: 99, method: 'pix' })).data.charge;
    expect(many.installments).toBe(12);
    const none = (await call(token, 'POST', '/charges',
      { clientId: client.id, amountCents: 5000, installments: 0, method: 'pix' })).data.charge;
    expect(none.installments).toBe(1);
    expect((await call(token, 'POST', '/charges', { clientId: client.id, amountCents: 0 })).status).toBe(422);
    expect((await call(token, 'POST', `/charges/${many.id}/payments`, { amountCents: 999999 })).status).toBe(422);
  });

  it('offline: fila aplica uma vez, conflito aparece e reenvio rebaseado nao perde o digitado', async () => {
    const { call, signUp } = boot();
    const token = await signUp('Empresa E', 'e@exemplo.com');
    const client = (await call(token, 'POST', '/clients', { name: 'Cliente E' })).data.client;
    const os = (await call(token, 'POST', '/work-orders',
      { title: 'Visita', clientId: client.id, scheduledDate: '2026-12-22', checklist: ['Item'] })).data.order;

    // aparelho edita offline com a versao 1; enquanto isso o gestor remarca (versao 2)
    await call(token, 'PATCH', `/work-orders/${os.id}`, { scheduledTime: '11:00' });
    const mine = { id: 'm-offline-1', type: 'work_order.update', entityId: os.id, baseVersion: os.version,
      payload: { status: 'concluida', executionMinutes: 40, description: 'Trocado o capacitor' } };
    const first = await call(token, 'POST', '/sync', { mutations: [mine] });
    expect(first.data.applied).toEqual([]);
    expect(first.data.conflicts[0].reason).toBe('versao_divergente');
    const flagged = (await call(token, 'GET', `/work-orders/${os.id}`)).data.order;
    expect(flagged.conflictNote).toContain('Conflito');
    expect(flagged.status).toBe('agendada'); // nada sobrescrito em silencio

    // resolver mantendo o digitado: mesma mutacao, base na versao do servidor
    const rebased = { ...mine, baseVersion: flagged.version };
    const second = await call(token, 'POST', '/sync', { mutations: [rebased] });
    expect(second.data.applied).toEqual(['m-offline-1']);
    const replay = await call(token, 'POST', '/sync', { mutations: [rebased] });
    expect(replay.data.applied).toEqual(['m-offline-1']);
    const after = (await call(token, 'GET', `/work-orders/${os.id}`)).data.order;
    expect(after.status).toBe('concluida');
    expect(after.description).toBe('Trocado o capacitor');
    expect(after.executionMinutes).toBe(40);
    expect(after.conflictNote).toBeNull();
    expect(after.version).toBe(flagged.version + 1); // aplicada uma unica vez

    // item de checklist offline tambem entra uma vez
    const item = os.checklist[0];
    const toggle = { id: 'm-offline-2', type: 'checklist.toggle', entityId: item.id, baseVersion: 0, payload: { done: true } };
    await call(token, 'POST', '/sync', { mutations: [toggle, toggle] });
    const done = (await call(token, 'GET', `/work-orders/${os.id}`)).data.order;
    expect(done.checklist[0].done).toBeTruthy();
  });

  it('links publicos do e-mail abrem de verdade: orcamento e redefinicao de senha', async () => {
    const { app, call, signUp } = boot();
    const token = await signUp('Empresa F', 'f@exemplo.com');
    const client = (await call(token, 'POST', '/clients', { name: 'Cliente <F>' })).data.client;
    const quote = (await call(token, 'POST', '/quotes', {
      title: 'Placa <b>x</b>', clientId: client.id, items: [{ label: 'Placa', quantity: 2, unitPriceCents: 10000 }],
    })).data;
    const path = new URL(quote.approvalUrl).pathname;
    const page = await app.request(path, { headers: { 'accept-language': 'pt-BR' } });
    expect(page.status).toBe(200);
    expect(page.headers.get('content-type')).toContain('text/html');
    expect(page.headers.get('content-security-policy')).toContain("default-src 'none'");
    const body = await page.text();
    expect(body).toContain('Aprovar orçamento');
    expect(body).toContain('R$');
    expect(body).not.toContain('<b>x</b>'); // escapado no HTML e no JSON do script
    expect(body).not.toMatch(/\b(alert|confirm|prompt)\(/);
    const en = await (await app.request(`${path}?lang=en`)).text();
    expect(en).toContain('Approve quote');
    // adulterado: pagina de link invalido
    const bad = await app.request(`${path}x`);
    expect(bad.status).toBe(404);
    expect(await bad.text()).toContain('Link inválido');
    // depois de decidido a pagina mostra o resultado e nao oferece decidir de novo
    await call(null, 'POST', `/public/quotes/${quote.approvalToken}/decide`, { approve: true, name: 'X' });
    const decided = await (await app.request(path)).text();
    expect(decided).toContain('Orçamento aprovado');
    expect(decided).not.toContain('id="a"');
    expect((await call(null, 'POST', `/public/quotes/${quote.approvalToken}/decide`, { approve: false })).status).toBe(409);

    const reset = await app.request('/redefinir?token=abc123&lang=es');
    expect(reset.status).toBe(200);
    expect(await reset.text()).toContain('Guardar contraseña');
  });

  it('logout por cookie encerra a sessao e cookie Secure so com https', async () => {
    const dir = mkdtempSync(join(tmpdir(), 'orvik-cookie-'));
    const config = loadConfig({ ...process.env, DB_PATH: ':memory:', UPLOAD_DIR: dir, APP_SECRET: 's',
      PUBLIC_BASE_URL: 'https://orvik.exemplo.com', CORS_ORIGINS: 'https://orvik.exemplo.com' });
    const app = createApp({ db: openDb(':memory:'), config, mailer: { configured: false, async send() { /* */ } } });
    const res = await app.request('/api/auth/register', { method: 'POST', headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ companyName: 'G', name: 'G', email: 'g@exemplo.com', password: 'senha-forte-1' }) });
    const cookie = res.headers.get('set-cookie') as string;
    expect(cookie).toContain('Secure');
    expect(cookie).toContain('HttpOnly');
    const pair = cookie.split(';')[0] as string;
    expect((await app.request('/api/me', { headers: { cookie: pair } })).status).toBe(200);
    await app.request('/api/auth/logout', { method: 'POST', headers: { cookie: pair } });
    expect((await app.request('/api/me', { headers: { cookie: pair } })).status).toBe(401);
    const cors = await app.request('/api/health', { headers: { origin: 'https://evil.exemplo.com' } });
    expect(cors.headers.get('access-control-allow-origin')).toBeNull();
    const ok = await app.request('/api/health', { headers: { origin: 'https://orvik.exemplo.com' } });
    expect(ok.headers.get('access-control-allow-origin')).toBe('https://orvik.exemplo.com');
  });
});
