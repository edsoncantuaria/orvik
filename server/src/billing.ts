import { Hono } from 'hono';
import {
  num, ownedBy, readBody, requireGestor, requireUser, str, type AppDeps, type Ctx, type Env,
} from './ctx.js';
import { all, newId, nowIso, one, run, type Db } from './db.js';
import {
  createCheckout, verifyMercadoPagoSignature, verifyPixSignature, verifyStripeSignature,
} from './payments.js';
import { makePublicToken, readPublicToken, toCsv } from './util.js';

type Row = Record<string, unknown>;
const camel = (row: Row): Row => Object.fromEntries(
  Object.entries(row).map(([k, v]) => [k.replace(/_([a-z])/g, (_, ch: string) => ch.toUpperCase()), v]));

function applyPayment(db: Db, chargeId: string, amountCents: number, method: string, providerRef: string | null): Row {
  const charge = one<Row>(db, 'SELECT * FROM charges WHERE id = ?', chargeId) as Row;
  const paid = Math.min(Number(charge.amount_cents), Number(charge.paid_cents) + amountCents);
  const status = paid >= Number(charge.amount_cents) ? 'paga' : 'parcial';
  const receiptCode = `REC-${chargeId.slice(0, 8).toUpperCase()}-${Date.now().toString(36).toUpperCase()}`;
  run(db, `INSERT INTO payments (id, charge_id, amount_cents, method, provider_ref, receipt_code, created_at)
           VALUES (?,?,?,?,?,?,?)`,
    newId(), chargeId, amountCents, method, providerRef, receiptCode, nowIso());
  run(db, `UPDATE charges SET paid_cents = ?, status = ?, updated_at = ?, version = version + 1
           WHERE id = ?`, paid, status, nowIso(), chargeId);
  return { receiptCode, paidCents: paid, status };
}

/** Quote behind a signed approval link (null when forged, expired or unknown). */
export function findPublicQuote(db: Db, secret: string, token: string): Row | null {
  const data = readPublicToken<{ quoteId: string; exp: number }>(secret, token);
  if (!data || data.exp < Date.now()) return null;
  const quote = one<Row>(db, `SELECT q.*, c.name AS client_name, co.name AS company_name,
    co.logo_path AS company_logo FROM quotes q JOIN clients c ON c.id = q.client_id
    JOIN companies co ON co.id = q.company_id WHERE q.id = ?`, data.quoteId);
  return quote ?? null;
}

/** Webhook settlement: ignores cancelled charges and replays of the same provider reference. */
function settleFromProvider(db: Db, chargeId: string, amountCents: number | null, method: string,
  providerRef: string | null): void {
  const charge = one<Row>(db, 'SELECT * FROM charges WHERE id = ?', chargeId);
  if (!charge || charge.status === 'paga' || charge.status === 'cancelada') return;
  if (providerRef && one(db, 'SELECT id FROM payments WHERE charge_id = ? AND provider_ref = ?',
    chargeId, providerRef)) return;
  const remaining = Number(charge.amount_cents) - Number(charge.paid_cents);
  const amount = amountCents && amountCents > 0 ? Math.min(amountCents, remaining) : remaining;
  applyPayment(db, chargeId, amount, method, providerRef);
}

export function billingRoutes(deps: AppDeps): Hono<Env> {
  const app = new Hono<Env>();
  const { db, config } = deps;
  const companyId = (c: Ctx): string => c.get('user').company_id;

  // ---- orcamentos com aprovacao do cliente por link assinado ----
  app.get('/quotes', requireUser(deps), (c) => requireGestor(c) ?? c.json({
    quotes: all<Row>(db, `SELECT q.*, c.name AS client_name FROM quotes q
      JOIN clients c ON c.id = q.client_id WHERE q.company_id = ? ORDER BY q.created_at DESC`,
      companyId(c)).map((q) => ({ ...camel(q), items: JSON.parse(String(q.items_json)) })),
  }));
  app.post('/quotes', requireUser(deps), async (c) => {
    const denied = requireGestor(c); if (denied) return denied;
    const body = await readBody(c);
    const items = Array.isArray(body.items) ? body.items as Row[] : [];
    const total = items.reduce((sum, item) =>
      sum + Math.trunc(num(item.quantity, 1)) * Math.trunc(num(item.unitPriceCents)), 0);
    if (!str(body.title) || !str(body.clientId) || total <= 0) {
      return c.json({ error: 'dados_invalidos' }, 422);
    }
    if (!ownedBy(db, 'clients', str(body.clientId), companyId(c))
      || (str(body.orderId) && !ownedBy(db, 'work_orders', str(body.orderId), companyId(c)))) {
      return c.json({ error: 'referencia_invalida' }, 422);
    }
    const id = newId();
    run(db, `INSERT INTO quotes (id, company_id, client_id, order_id, title, items_json, total_cents,
             created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?)`,
      id, companyId(c), str(body.clientId), str(body.orderId) || null, str(body.title),
      JSON.stringify(items), total, nowIso(), nowIso());
    const token = makePublicToken(config.appSecret, { quoteId: id, exp: Date.now() + 30 * 86400_000 });
    return c.json({
      quote: camel(one<Row>(db, 'SELECT * FROM quotes WHERE id = ?', id) as Row),
      approvalUrl: `${config.publicBaseUrl}/orcamento/${token}`,
      approvalToken: token,
    }, 201);
  });

  const publicQuote = (token: string): Row | null => findPublicQuote(db, config.appSecret, token);
  app.get('/public/quotes/:token', (c) => {
    const quote = publicQuote((c.req.param('token') as string));
    if (!quote) return c.json({ error: 'link_invalido' }, 404);
    return c.json({
      quote: { ...camel(quote), items: JSON.parse(String(quote.items_json)) },
    });
  });
  app.post('/public/quotes/:token/decide', async (c) => {
    const quote = publicQuote((c.req.param('token') as string));
    if (!quote) return c.json({ error: 'link_invalido' }, 404);
    if (quote.status !== 'enviado') return c.json({ error: 'ja_decidido', status: quote.status }, 409);
    const body = await readBody(c);
    const approve = body.approve === true;
    run(db, `UPDATE quotes SET status = ?, decided_at = ?, decided_by = ?, updated_at = ?,
             version = version + 1 WHERE id = ?`,
      approve ? 'aprovado' : 'recusado', nowIso(), str(body.name, String(quote.client_name)),
      nowIso(), String(quote.id));
    return c.json({ ok: true, status: approve ? 'aprovado' : 'recusado' });
  });

  // ---- cobrancas: Pix, Mercado Pago, Stripe, 1-12x, parcial ----
  app.get('/charges', requireUser(deps), (c) => requireGestor(c) ?? c.json({
    charges: all<Row>(db, `SELECT ch.*, c.name AS client_name FROM charges ch
      JOIN clients c ON c.id = ch.client_id WHERE ch.company_id = ? ORDER BY ch.created_at DESC`,
      companyId(c)).map(camel),
  }));
  app.post('/charges', requireUser(deps), async (c) => {
    const denied = requireGestor(c); if (denied) return denied;
    const body = await readBody(c);
    const amountCents = Math.trunc(num(body.amountCents));
    const installments = Math.min(12, Math.max(1, Math.trunc(num(body.installments, 1))));
    const method = ['pix', 'mercadopago', 'stripe', 'manual'].includes(str(body.method))
      ? str(body.method) : 'pix';
    const client = one<Row>(db, 'SELECT * FROM clients WHERE id = ? AND company_id = ?',
      str(body.clientId), companyId(c));
    if (!client || amountCents <= 0) return c.json({ error: 'dados_invalidos' }, 422);
    if ((str(body.orderId) && !ownedBy(db, 'work_orders', str(body.orderId), companyId(c)))
      || (str(body.quoteId) && !ownedBy(db, 'quotes', str(body.quoteId), companyId(c)))) {
      return c.json({ error: 'referencia_invalida' }, 422);
    }
    const id = newId();
    let checkout;
    try {
      checkout = await createCheckout(config, {
        method, amountCents, installments, description: str(body.description, 'Servico'),
        chargeId: id, payerEmail: String(client.email || ''),
      }, deps.fetchFn);
    } catch (error) {
      return c.json({ error: 'provedor_indisponivel', detail: String((error as Error).message) }, 503);
    }
    run(db, `INSERT INTO charges (id, company_id, client_id, order_id, quote_id, description,
             amount_cents, installments, method, provider_ref, checkout_url, pix_payload, due_date,
             created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)`,
      id, companyId(c), String(client.id), str(body.orderId) || null, str(body.quoteId) || null,
      str(body.description), amountCents, installments, method, checkout.providerRef,
      checkout.checkoutUrl, checkout.pixPayload, str(body.dueDate) || null, nowIso(), nowIso());
    return c.json({ charge: camel(one<Row>(db, 'SELECT * FROM charges WHERE id = ?', id) as Row) }, 201);
  });

  app.post('/charges/:id/payments', requireUser(deps), async (c) => {
    const denied = requireGestor(c); if (denied) return denied;
    const charge = one<Row>(db, 'SELECT * FROM charges WHERE id = ? AND company_id = ?',
      (c.req.param('id') as string), companyId(c));
    if (!charge) return c.json({ error: 'nao_encontrado' }, 404);
    if (charge.status === 'cancelada') return c.json({ error: 'cobranca_cancelada' }, 409);
    const body = await readBody(c);
    const amountCents = Math.trunc(num(body.amountCents));
    const remaining = Number(charge.amount_cents) - Number(charge.paid_cents);
    if (amountCents <= 0 || amountCents > remaining) return c.json({ error: 'valor_invalido' }, 422);
    const result = applyPayment(db, String(charge.id), amountCents, str(body.method, 'manual'), null);
    return c.json({
      charge: camel(one<Row>(db, 'SELECT * FROM charges WHERE id = ?', String(charge.id)) as Row),
      receipt: result,
    }, 201);
  });

  // Cancelar nunca apaga o que ja foi pago: pagamentos e recibos ficam, so o saldo deixa de ser devido.
  app.post('/charges/:id/cancel', requireUser(deps), (c) => {
    const denied = requireGestor(c); if (denied) return denied;
    const charge = one<Row>(db, 'SELECT * FROM charges WHERE id = ? AND company_id = ?',
      (c.req.param('id') as string), companyId(c));
    if (!charge) return c.json({ error: 'nao_encontrado' }, 404);
    if (charge.status === 'paga') return c.json({ error: 'cobranca_paga' }, 409);
    run(db, `UPDATE charges SET status = 'cancelada', updated_at = ?, version = version + 1 WHERE id = ?`,
      nowIso(), String(charge.id));
    return c.json({ charge: camel(one<Row>(db, 'SELECT * FROM charges WHERE id = ?', String(charge.id)) as Row) });
  });

  app.get('/charges/:id/receipt', requireUser(deps), (c) => {
    const charge = one<Row>(db, `SELECT ch.*, c.name AS client_name, co.name AS company_name
      FROM charges ch JOIN clients c ON c.id = ch.client_id
      JOIN companies co ON co.id = ch.company_id WHERE ch.id = ? AND ch.company_id = ?`,
      (c.req.param('id') as string), companyId(c));
    if (!charge) return c.json({ error: 'nao_encontrado' }, 404);
    const payments = all<Row>(db, 'SELECT * FROM payments WHERE charge_id = ? ORDER BY created_at',
      String(charge.id)).map(camel);
    return c.json({ receipt: { ...camel(charge), payments } });
  });

  // ---- webhooks assinados ----
  app.post('/webhooks/stripe', async (c) => {
    const body = await c.req.text();
    if (!verifyStripeSignature(config.stripeWebhookSecret, c.req.header('stripe-signature') ?? '', body)) {
      return c.json({ error: 'assinatura_invalida' }, 400);
    }
    const event = JSON.parse(body) as Row;
    const object = ((event.data as Row)?.object ?? {}) as Row;
    if (event.type === 'checkout.session.completed' && str(object.client_reference_id)) {
      settleFromProvider(db, str(object.client_reference_id), null, 'stripe', str(object.id) || null);
    }
    return c.json({ received: true });
  });
  app.post('/webhooks/mercadopago', async (c) => {
    const body = await c.req.text();
    const dataId = c.req.query('data.id') ?? '';
    if (!verifyMercadoPagoSignature(config.mercadoPagoWebhookSecret,
      c.req.header('x-signature') ?? '', dataId, c.req.header('x-request-id') ?? '')) {
      return c.json({ error: 'assinatura_invalida' }, 400);
    }
    const event = JSON.parse(body || '{}') as Row;
    const chargeId = str((event.data as Row)?.external_reference) || str(event.external_reference);
    if (chargeId) {
      settleFromProvider(db, chargeId, null, 'mercadopago', dataId || null);
    }
    return c.json({ received: true });
  });
  app.post('/webhooks/pix', async (c) => {
    const body = await c.req.text();
    if (!verifyPixSignature(config.pixWebhookSecret, c.req.header('x-pix-signature') ?? '', body)) {
      return c.json({ error: 'assinatura_invalida' }, 400);
    }
    const event = JSON.parse(body) as Row;
    settleFromProvider(db, str(event.chargeId), Math.trunc(num(event.amountCents)), 'pix',
      str(event.txid) || null);
    return c.json({ received: true });
  });

  // ---- relatorios CSV ----
  app.get('/reports/orders.csv', requireUser(deps), (c) => {
    const denied = requireGestor(c); if (denied) return denied;
    const rows = all<Row>(db, `SELECT o.code, o.title, o.status, o.priority, o.scheduled_date,
      o.scheduled_time, c.name AS client_name, u.name AS technician_name,
      o.travel_minutes, o.execution_minutes, o.signed_by
      FROM work_orders o JOIN clients c ON c.id = o.client_id
      LEFT JOIN users u ON u.id = o.technician_id WHERE o.company_id = ?
      ORDER BY o.scheduled_date, o.route_order`, companyId(c));
    const csv = toCsv(
      ['codigo', 'titulo', 'status', 'prioridade', 'data', 'hora', 'cliente', 'tecnico',
        'deslocamento_min', 'execucao_min', 'assinado_por'],
      rows.map((r) => [r.code, r.title, r.status, r.priority, r.scheduled_date, r.scheduled_time,
        r.client_name, r.technician_name, r.travel_minutes, r.execution_minutes, r.signed_by]));
    return c.body(csv, 200, { 'content-type': 'text/csv; charset=utf-8',
      'content-disposition': 'attachment; filename="ordens.csv"' });
  });
  app.get('/reports/charges.csv', requireUser(deps), (c) => {
    const denied = requireGestor(c); if (denied) return denied;
    const rows = all<Row>(db, `SELECT ch.description, ch.method, ch.status, ch.installments,
      ch.amount_cents, ch.paid_cents, c.name AS client_name, ch.due_date, ch.created_at
      FROM charges ch JOIN clients c ON c.id = ch.client_id WHERE ch.company_id = ?
      ORDER BY ch.created_at DESC`, companyId(c));
    const csv = toCsv(
      ['descricao', 'metodo', 'status', 'parcelas', 'valor_centavos', 'pago_centavos', 'cliente',
        'vencimento', 'criada_em'],
      rows.map((r) => [r.description, r.method, r.status, r.installments, r.amount_cents,
        r.paid_cents, r.client_name, r.due_date, r.created_at]));
    return c.body(csv, 200, { 'content-type': 'text/csv; charset=utf-8',
      'content-disposition': 'attachment; filename="cobrancas.csv"' });
  });

  return app;
}
