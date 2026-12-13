import nodemailer from 'nodemailer';
import type { Config } from './config.js';

export interface Mailer {
  send(to: string, subject: string, text: string): Promise<void>;
  configured: boolean;
}

export function createMailer(config: Config, override?: Mailer): Mailer {
  if (override) return override;
  if (!config.smtp) {
    return {
      configured: false,
      async send() {
        throw new Error('SMTP nao configurado: defina SMTP_HOST, SMTP_USER e SMTP_PASS');
      },
    };
  }
  const transport = nodemailer.createTransport({
    host: config.smtp.host,
    port: config.smtp.port,
    secure: config.smtp.port === 465,
    auth: config.smtp.user ? { user: config.smtp.user, pass: config.smtp.pass } : undefined,
  });
  return {
    configured: true,
    async send(to, subject, text) {
      await transport.sendMail({ from: config.smtp?.from, to, subject, text });
    },
  };
}
