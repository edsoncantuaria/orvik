import { createHmac, timingSafeEqual } from 'node:crypto';
import type { Config } from './config.js';
import { pixPayload } from './util.js';

export interface CheckoutResult {
  providerRef: string | null;
  checkoutUrl: string | null;
  pixPayload: string | null;
}

export type FetchFn = typeof fetch;

/** Creates a real checkout at the chosen provider, configured only by env. */
export async function createCheckout(
  config: Config,
  input: {
    method: string; amountCents: number; installments: number;
    description: string; chargeId: string; payerEmail: string;
  },
  fetchFn: FetchFn = fetch,
): Promise<CheckoutResult> {
  const amount = input.amountCents / 100;
  if (input.method === 'pix') {
    if (!config.pixKey) throw new Error('PIX_KEY nao configurada');
    return {
      providerRef: input.chargeId,
      checkoutUrl: null,
      pixPayload: pixPayload({
        key: config.pixKey, name: config.pixName || 'ORVIK', city: config.pixCity || 'BRASIL',
        amountCents: input.amountCents, txid: input.chargeId.replaceAll('-', '').slice(0, 25),
      }),
    };
  }
  if (input.method === 'mercadopago') {
    if (!config.mercadoPagoToken) throw new Error('MERCADOPAGO_ACCESS_TOKEN nao configurado');
    const res = await fetchFn('https://api.mercadopago.com/checkout/preferences', {
      method: 'POST',
      headers: {
        authorization: `Bearer ${config.mercadoPagoToken}`,
        'content-type': 'application/json',
      },
      body: JSON.stringify({
        items: [{ title: input.description || 'Servico', quantity: 1, unit_price: amount, currency_id: 'BRL' }],
        payer: { email: input.payerEmail },
        external_reference: input.chargeId,
        payment_methods: { installments: input.installments },
        notification_url: `${config.publicBaseUrl}/api/webhooks/mercadopago`,
      }),
    });
    if (!res.ok) throw new Error(`Mercado Pago respondeu ${res.status}`);
    const data = (await res.json()) as { id: string; init_point: string };
    return { providerRef: data.id, checkoutUrl: data.init_point, pixPayload: null };
  }
  if (input.method === 'stripe') {
    if (!config.stripeSecretKey) throw new Error('STRIPE_SECRET_KEY nao configurada');
    const form = new URLSearchParams({
      mode: 'payment',
      'line_items[0][quantity]': '1',
      'line_items[0][price_data][currency]': 'brl',
      'line_items[0][price_data][unit_amount]': String(input.amountCents),
      'line_items[0][price_data][product_data][name]': input.description || 'Servico',
      client_reference_id: input.chargeId,
      customer_email: input.payerEmail,
      success_url: `${config.publicBaseUrl}/cobranca/ok`,
      cancel_url: `${config.publicBaseUrl}/cobranca/cancelada`,
    });
    if (input.installments > 1) {
      form.set('payment_method_options[card][installments][enabled]', 'true');
    }
    const res = await fetchFn('https://api.stripe.com/v1/checkout/sessions', {
      method: 'POST',
      headers: {
        authorization: `Bearer ${config.stripeSecretKey}`,
        'content-type': 'application/x-www-form-urlencoded',
      },
      body: form.toString(),
    });
    if (!res.ok) throw new Error(`Stripe respondeu ${res.status}`);
    const data = (await res.json()) as { id: string; url: string };
    return { providerRef: data.id, checkoutUrl: data.url, pixPayload: null };
  }
  return { providerRef: null, checkoutUrl: null, pixPayload: null };
}

const safeEqual = (a: string, b: string): boolean => {
  const ba = Buffer.from(a); const bb = Buffer.from(b);
  return ba.length === bb.length && timingSafeEqual(ba, bb);
};

/** Stripe webhook signature: header t=...,v1=... over `${t}.${body}`. */
export function verifyStripeSignature(secret: string, header: string, body: string): boolean {
  if (!secret || !header) return false;
  const parts = Object.fromEntries(header.split(',').map((p) => p.split('=') as [string, string]));
  if (!parts.t || !parts.v1) return false;
  const expected = createHmac('sha256', secret).update(`${parts.t}.${body}`).digest('hex');
  return safeEqual(expected, parts.v1);
}

/** Mercado Pago webhook signature: ts=...,v1=... over id/request-id/ts manifest. */
export function verifyMercadoPagoSignature(
  secret: string, header: string, dataId: string, requestId: string,
): boolean {
  if (!secret || !header) return false;
  const parts = Object.fromEntries(header.split(',').map((p) => p.trim().split('=') as [string, string]));
  if (!parts.ts || !parts.v1) return false;
  const manifest = `id:${dataId};request-id:${requestId};ts:${parts.ts};`;
  const expected = createHmac('sha256', secret).update(manifest).digest('hex');
  return safeEqual(expected, parts.v1);
}

/** Generic Pix PSP webhook: HMAC-SHA256 hex of the raw body. */
export function verifyPixSignature(secret: string, header: string, body: string): boolean {
  if (!secret || !header) return false;
  const expected = createHmac('sha256', secret).update(body).digest('hex');
  return safeEqual(expected, header.replace(/^sha256=/, ''));
}
