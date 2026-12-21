export interface Config {
  port: number;
  dbPath: string;
  uploadDir: string;
  appSecret: string;
  publicBaseUrl: string;
  corsOrigins: string[];
  mapLinkTemplate: string;
  smtp: { host: string; port: number; user: string; pass: string; from: string } | null;
  mercadoPagoToken: string;
  mercadoPagoWebhookSecret: string;
  stripeSecretKey: string;
  stripeWebhookSecret: string;
  pixKey: string;
  pixName: string;
  pixCity: string;
  pixWebhookSecret: string;
}

export function loadConfig(env: NodeJS.ProcessEnv = process.env): Config {
  const smtpHost = env.SMTP_HOST ?? '';
  return {
    port: Number(env.PORT ?? 8787),
    dbPath: env.DB_PATH ?? 'data/orvik.db',
    uploadDir: env.UPLOAD_DIR ?? 'data/uploads',
    appSecret: env.APP_SECRET ?? 'dev-only-change-me',
    publicBaseUrl: (env.PUBLIC_BASE_URL ?? 'http://localhost:8787').replace(/\/$/, ''),
    corsOrigins: (env.CORS_ORIGINS ?? '').split(',').map((o) => o.trim()).filter(Boolean),
    mapLinkTemplate:
      env.MAP_LINK_TEMPLATE ?? 'https://www.google.com/maps/dir/?api=1&destination={address}',
    smtp: smtpHost
      ? {
          host: smtpHost,
          port: Number(env.SMTP_PORT ?? 587),
          user: env.SMTP_USER ?? '',
          pass: env.SMTP_PASS ?? '',
          from: env.SMTP_FROM ?? env.SMTP_USER ?? 'orvik@localhost',
        }
      : null,
    mercadoPagoToken: env.MERCADOPAGO_ACCESS_TOKEN ?? '',
    mercadoPagoWebhookSecret: env.MERCADOPAGO_WEBHOOK_SECRET ?? '',
    stripeSecretKey: env.STRIPE_SECRET_KEY ?? '',
    stripeWebhookSecret: env.STRIPE_WEBHOOK_SECRET ?? '',
    pixKey: env.PIX_KEY ?? '',
    pixName: env.PIX_NAME ?? '',
    pixCity: env.PIX_CITY ?? '',
    pixWebhookSecret: env.PIX_WEBHOOK_SECRET ?? '',
  };
}
