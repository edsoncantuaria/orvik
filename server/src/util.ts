import { createHash, createHmac, randomBytes, scryptSync, timingSafeEqual } from 'node:crypto';

export const sha256 = (value: string): string => createHash('sha256').update(value).digest('hex');

export function hashPassword(password: string): string {
  const salt = randomBytes(16).toString('hex');
  const hash = scryptSync(password, salt, 64).toString('hex');
  return `scrypt$${salt}$${hash}`;
}

export function verifyPassword(password: string, stored: string): boolean {
  const [, salt, hash] = stored.split('$');
  if (!salt || !hash) return false;
  const candidate = scryptSync(password, salt, 64);
  const expected = Buffer.from(hash, 'hex');
  return candidate.length === expected.length && timingSafeEqual(candidate, expected);
}

export const newToken = (): string => randomBytes(32).toString('base64url');

export function signPayload(secret: string, payload: string): string {
  return createHmac('sha256', secret).update(payload).digest('base64url');
}

export function verifySigned(secret: string, payload: string, signature: string): boolean {
  const expected = Buffer.from(signPayload(secret, payload));
  const given = Buffer.from(signature);
  return expected.length === given.length && timingSafeEqual(expected, given);
}

/** Signed public link token: base64url(json).signature */
export function makePublicToken(secret: string, data: Record<string, unknown>): string {
  const body = Buffer.from(JSON.stringify(data)).toString('base64url');
  return `${body}.${signPayload(secret, body)}`;
}

export function readPublicToken<T>(secret: string, token: string): T | null {
  const [body, signature] = token.split('.');
  if (!body || !signature || !verifySigned(secret, body, signature)) return null;
  try {
    return JSON.parse(Buffer.from(body, 'base64url').toString('utf8')) as T;
  } catch {
    return null;
  }
}

export function csvEscape(value: unknown): string {
  const text = value === null || value === undefined ? '' : String(value);
  return /[",\n;]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
}

export function toCsv(headers: string[], rows: unknown[][]): string {
  return [headers, ...rows].map((row) => row.map(csvEscape).join(';')).join('\n') + '\n';
}

export const isEmail = (value: string): boolean => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);

/** Pix BR Code (EMV) static payload with CRC16-CCITT. */
export function pixPayload(input: {
  key: string; name: string; city: string; amountCents: number; txid: string;
}): string {
  const field = (id: string, value: string): string =>
    `${id}${String(value.length).padStart(2, '0')}${value}`;
  const merchant = field('26', field('00', 'br.gov.bcb.pix') + field('01', input.key));
  const amount = (input.amountCents / 100).toFixed(2);
  const body =
    field('00', '01') + merchant + field('52', '0000') + field('53', '986') +
    field('54', amount) + field('58', 'BR') +
    field('59', input.name.slice(0, 25)) + field('60', input.city.slice(0, 15)) +
    field('62', field('05', input.txid.slice(0, 25))) + '6304';
  let crc = 0xffff;
  for (const byte of Buffer.from(body, 'utf8')) {
    crc ^= byte << 8;
    for (let i = 0; i < 8; i += 1) crc = crc & 0x8000 ? ((crc << 1) ^ 0x1021) & 0xffff : (crc << 1) & 0xffff;
  }
  return body + crc.toString(16).toUpperCase().padStart(4, '0');
}
