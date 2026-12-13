import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { readFileSync, existsSync } from 'node:fs';
import { extname, join, normalize } from 'node:path';
import { authRoutes } from './auth.js';
import { billingRoutes } from './billing.js';
import type { AppDeps, Env } from './ctx.js';
import { opsRoutes } from './ops.js';

const MIME: Record<string, string> = {
  '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.webp': 'image/webp',
};

export function createApp(deps: AppDeps): Hono<Env> {
  const app = new Hono<Env>();
  app.use('*', cors({ origin: (origin) => origin, credentials: true }));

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
