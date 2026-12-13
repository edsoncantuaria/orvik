import { createHmac } from 'node:crypto';
import { mkdtempSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { createApp } from '../src/app.js';
import { loadConfig } from '../src/config.js';
import { openDb } from '../src/db.js';
import { pixPayload } from '../src/util.js';

function makeApp(extraEnv: Record<string, string> = {}) {
  const dir = mkdtempSync(join(tmpdir(), 'orvik-test-'));
  const sent: { to: string; text: string }[] = [];
  const config = loadConfig({
    ...process.env, DB_PATH: ':memory:', UPLOAD_DIR: dir, APP_SECRET: 'test-secret',
    PIX_KEY: 'loja@exemplo.com', PIX_NAME: 'ORVIK TESTE', PIX_CITY: 'RIO',
    PIX_WEBHOOK_SECRET: 'pix-secret', STRIPE_WEBHOOK_SECRET: 'whsec_test',
    ...extraEnv,
  });
  const app = createApp({
    db: openDb(':memory:'), config,
    mailer: { configured: true, async send(to, _s, text) { sent.push({ to, text }); } },
    fetchFn: async () => new Response(JSON.stringify({ id: 'pref_1', init_point: 'https://mp.exemplo/checkout' }),
      { status: 200, headers: { 'content-type': 'application/json' } }),
  });
  return { app, sent };
}

const json = (body: unknown, token?: string): RequestInit => ({
  method: 'POST',
  headers: { 'content-type': 'application/json', ...(token ? { authorization: `Bearer ${token}` } : {}) },
  body: JSON.stringify(body),
});

async function register(app: ReturnType<typeof makeApp>['app']) {
  const res = await app.request('/api/auth/register', json({
    companyName: 'Clima Sul', name: 'Marina', email: 'marina@exemplo.com', password: 'senha-forte-1',
  }));
  expect(res.status).toBe(200);
  expect(res.headers.get('set-cookie')).toContain('HttpOnly');
  return (await res.json()) as { token: string };
}

describe('auth e recuperacao', () => {
  it('registra gestor, loga e recupera senha por e-mail', async () => {
    const { app, sent } = makeApp();
    const { token } = await register(app);
    const me = await app.request('/api/me', { headers: { authorization: `Bearer ${token}` } });
    expect(((await me.json()) as { user: { role: string } }).user.role).toBe('gestor');

    const forgot = await app.request('/api/auth/forgot', json({ email: 'marina@exemplo.com' }));
    expect(forgot.status).toBe(200);
    const link = /token=([\w-]+)/.exec(sent[0]?.text ?? '')?.[1];
    expect(link).toBeTruthy();
    const reset = await app.request('/api/auth/reset', json({ token: link, password: 'nova-senha-2' }));
    expect(reset.status).toBe(200);
    const login = await app.request('/api/auth/login',
      json({ email: 'marina@exemplo.com', password: 'nova-senha-2' }));
    expect(login.status).toBe(200);
  });

  it('sem SMTP a recuperacao falha de forma visivel', async () => {
    const dir = mkdtempSync(join(tmpdir(), 'orvik-test-'));
    const config = loadConfig({ ...process.env, UPLOAD_DIR: dir, APP_SECRET: 'x' });
    const app = createApp({
      db: openDb(':memory:'), config,
      mailer: { configured: false, async send() { throw new Error('sem smtp'); } },
    });
    await register(app);
    const res = await app.request('/api/auth/forgot', json({ email: 'marina@exemplo.com' }));
    expect(res.status).toBe(503);
  });
});

describe('operacao de campo', () => {
  it('cliente, equipamento, peca, OS, checklist, assinatura, estoque e rota', async () => {
    const { app } = makeApp();
    const { token } = await register(app);
    const auth = { authorization: `Bearer ${token}` };

    const clientRes = await app.request('/api/clients',
      json({ name: 'Padaria Trigo Real', address: 'Av. Central, 450' }, token));
    const client = ((await clientRes.json()) as { client: { id: string } }).client;

    const partRes = await app.request('/api/parts',
      json({ name: 'Filtro', sku: 'FLT-01', stock: 5, priceCents: 4590 }, token));
    const part = ((await partRes.json()) as { part: { id: string } }).part;

    const today = new Date().toISOString().slice(0, 10);
    const orderRes = await app.request('/api/work-orders', json({
      title: 'Preventiva split', clientId: client.id, scheduledDate: today,
      scheduledTime: '08:00', routeOrder: 1, checklist: ['Conferir energia', 'Testar com cliente'],
    }, token));
    expect(orderRes.status).toBe(201);
    const order = ((await orderRes.json()) as { order: { id: string; code: string; checklist: { id: string }[] } }).order;
    expect(order.code).toBe('OS-0001');

    const itemId = order.checklist[0]?.id as string;
    const toggled = await app.request(`/api/work-orders/${order.id}/checklist/${itemId}`,
      { ...json({ done: true }, token), method: 'PATCH' });
    expect(toggled.status).toBe(200);

    const used = await app.request(`/api/work-orders/${order.id}/parts`,
      json({ partId: part.id, quantity: 2 }, token));
    expect(used.status).toBe(201);
    const parts = await app.request('/api/parts', { headers: auth });
    expect(((await parts.json()) as { parts: { stock: number }[] }).parts[0]?.stock).toBe(3);

    const tooMany = await app.request(`/api/work-orders/${order.id}/parts`,
      json({ partId: part.id, quantity: 99 }, token));
    expect(tooMany.status).toBe(409);

    const png = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAwMCAO+ip1sAAAAASUVORK5CYII=';
    const signed = await app.request(`/api/work-orders/${order.id}/signature`,
      json({ imageBase64: png, signedBy: 'Ana Cliente' }, token));
    expect(signed.status).toBe(200);

    const route = await app.request(`/api/route?date=${today}`, { headers: auth });
    const stops = ((await route.json()) as { stops: { mapUrl: string }[] }).stops;
    expect(stops[0]?.mapUrl).toContain('google.com/maps');
  });

  it('sync offline aplica uma vez e expoe conflito de versao', async () => {
    const { app } = makeApp();
    const { token } = await register(app);
    const client = ((await (await app.request('/api/clients',
      json({ name: 'Cliente A' }, token))).json()) as { client: { id: string } }).client;
    const order = ((await (await app.request('/api/work-orders', json({
      title: 'Visita', clientId: client.id, scheduledDate: '2026-12-12',
    }, token))).json()) as { order: { id: string; version: number } }).order;

    const mutation = {
      id: 'mut-1', type: 'work_order.update', entityId: order.id,
      baseVersion: order.version, payload: { status: 'em_execucao', travelMinutes: 25 },
    };
    const first = await app.request('/api/sync', json({ mutations: [mutation] }, token));
    expect(((await first.json()) as { applied: string[] }).applied).toEqual(['mut-1']);
    const replay = await app.request('/api/sync', json({ mutations: [mutation] }, token));
    expect(((await replay.json()) as { applied: string[] }).applied).toEqual(['mut-1']);

    const stale = await app.request('/api/sync', json({
      mutations: [{ ...mutation, id: 'mut-2', payload: { status: 'concluida' } }],
    }, token));
    const body = (await stale.json()) as { conflicts: { reason: string }[] };
    expect(body.conflicts[0]?.reason).toBe('versao_divergente');
    const after = await app.request(`/api/work-orders/${order.id}`,
      { headers: { authorization: `Bearer ${token}` } });
    const afterOrder = ((await after.json()) as { order: { conflictNote: string } }).order;
    expect(afterOrder.conflictNote).toContain('Conflito');
  });
});

describe('orcamento e cobranca', () => {
  it('link assinado aprova orcamento e nao aceita adulteracao', async () => {
    const { app } = makeApp();
    const { token } = await register(app);
    const client = ((await (await app.request('/api/clients',
      json({ name: 'Cliente B' }, token))).json()) as { client: { id: string } }).client;
    const quoteRes = await app.request('/api/quotes', json({
      title: 'Troca de placa', clientId: client.id,
      items: [{ label: 'Placa inverter', quantity: 1, unitPriceCents: 54900 }],
    }, token));
    const { approvalToken } = (await quoteRes.json()) as { approvalToken: string };
    const pub = await app.request(`/api/public/quotes/${approvalToken}`);
    expect(pub.status).toBe(200);
    const decide = await app.request(`/api/public/quotes/${approvalToken}/decide`,
      json({ approve: true, name: 'Cliente B' }));
    expect(((await decide.json()) as { status: string }).status).toBe('aprovado');
    const tampered = await app.request(`/api/public/quotes/${approvalToken}x`);
    expect(tampered.status).toBe(404);
  });

  it('pix gera payload, pagamento parcial gera recibo e webhook assinado quita', async () => {
    const { app } = makeApp();
    const { token } = await register(app);
    const client = ((await (await app.request('/api/clients',
      json({ name: 'Cliente C', email: 'c@exemplo.com' }, token))).json()) as { client: { id: string } }).client;
    const chargeRes = await app.request('/api/charges', json({
      clientId: client.id, amountCents: 100000, installments: 3, method: 'pix',
      description: 'Instalacao',
    }, token));
    const charge = ((await chargeRes.json()) as {
      charge: { id: string; pixPayload: string; installments: number };
    }).charge;
    expect(charge.installments).toBe(3);
    expect(charge.pixPayload).toContain('br.gov.bcb.pix');

    const partial = await app.request(`/api/charges/${charge.id}/payments`,
      json({ amountCents: 40000, method: 'pix' }, token));
    const partialBody = (await partial.json()) as { charge: { status: string }; receipt: { receiptCode: string } };
    expect(partialBody.charge.status).toBe('parcial');
    expect(partialBody.receipt.receiptCode).toMatch(/^REC-/);

    const webhookBody = JSON.stringify({ chargeId: charge.id, amountCents: 60000, txid: 'tx1' });
    const signature = createHmac('sha256', 'pix-secret').update(webhookBody).digest('hex');
    const bad = await app.request('/api/webhooks/pix', {
      method: 'POST', headers: { 'x-pix-signature': 'errada' }, body: webhookBody,
    });
    expect(bad.status).toBe(400);
    const good = await app.request('/api/webhooks/pix', {
      method: 'POST', headers: { 'x-pix-signature': signature }, body: webhookBody,
    });
    expect(good.status).toBe(200);
    const receipt = await app.request(`/api/charges/${charge.id}/receipt`,
      { headers: { authorization: `Bearer ${token}` } });
    expect(((await receipt.json()) as { receipt: { status: string } }).receipt.status).toBe('paga');
  });

  it('payload pix tem CRC valido e relatorio CSV sai com cabecalho', async () => {
    const payload = pixPayload({
      key: 'loja@exemplo.com', name: 'ORVIK', city: 'RIO', amountCents: 12345, txid: 'abc123',
    });
    expect(payload).toMatch(/6304[0-9A-F]{4}$/);
    const { app } = makeApp();
    const { token } = await register(app);
    const csv = await app.request('/api/reports/orders.csv',
      { headers: { authorization: `Bearer ${token}` } });
    expect(csv.headers.get('content-type')).toContain('text/csv');
    expect(await csv.text()).toContain('codigo;titulo;status');
  });
});
