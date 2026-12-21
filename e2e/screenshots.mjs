import { chromium } from '@playwright/test';
import { mkdirSync } from 'node:fs';
import { seedDemo, startStack, WEB } from './harness.mjs';

const outDir = new URL('../capturas', import.meta.url).pathname;
mkdirSync(outDir, { recursive: true });

const stack = await startStack();
const demo = await seedDemo();
const browser = await chromium.launch({ channel: 'chrome', headless: true });

async function shot(name, width, height, actions) {
  const page = await browser.newPage({ viewport: { width, height } });
  page.on('response', (r) => {
    if (r.url().includes('/api/') && r.status() >= 400) {
      process.stdout.write(`API ${r.status()} ${r.url()}\n`);
    }
  });
  await page.goto(`${WEB}/?semantics=1`);
  await page.getByText('O dia da equipe num quadro só, do despacho ao recibo').waitFor({ timeout: 30_000 });
  await page.waitForTimeout(600);
  if (actions) await actions(page);
  await page.waitForTimeout(600);
  await page.screenshot({ path: `${outDir}/${name}-${width}.png` });
  await page.close();
  process.stdout.write(`capturas/${name}-${width}.png\n`);
}

async function login(page) {
  await page.getByText('Acessar conta').first().click();
  await page.getByRole('button', { name: 'Entrar' }).waitFor({ timeout: 30_000 });
  const fields = page.locator('input');
  await page.waitForTimeout(600);
  await fields.nth(0).fill(demo.email);
  await page.waitForTimeout(300);
  await fields.nth(1).fill(demo.password);
  await page.waitForTimeout(400);
  await page.getByRole('button', { name: /Entrar/ }).click();
  await page.waitForFunction(
    () => [...document.querySelectorAll('flt-semantics')].some((el) => (el.getAttribute('aria-label') ?? '').includes('OS-0001')), null, { timeout: 45_000 });
  await page.waitForTimeout(800);
}

async function clickLabel(page, label) {
  await page.evaluate((text) => {
    const node = [...document.querySelectorAll('flt-semantics')]
      .find((el) => (el.getAttribute('aria-label') ?? '').includes(text));
    node?.click();
  }, label);
}
async function waitLabel(page, label) {
  await page.waitForFunction((text) =>
    [...document.querySelectorAll('flt-semantics')]
      .some((el) => (el.getAttribute('aria-label') ?? '').includes(text)),
    label, { timeout: 30_000 });
}

await shot('landing', 1440, 900);
await shot('landing', 390, 844);
await shot('rota', 1440, 900, login);
await shot('rota', 390, 844, login);
await shot('quadro', 1440, 900, async (page) => {
  await login(page);
  await page.waitForTimeout(1200);
});
await shot('os', 390, 844, async (page) => {
  await login(page);
  await page.evaluate(() => {
    const node = [...document.querySelectorAll('flt-semantics')]
      .find((el) => (el.getAttribute('aria-label') ?? '').includes('OS-0002'));
    node?.click();
  });
  await page.getByText('Checklist').waitFor();
});
await shot('clientes', 1440, 900, async (page) => {
  await login(page);
  await page.getByText('Clientes').first().click();
  await page.waitForTimeout(1500);
});
await shot('cobranca', 1440, 900, async (page) => {
  await login(page);
  await page.getByText('Cobrança').first().click();
  await page.waitForTimeout(1500);
});
await shot('estoque', 390, 844, async (page) => {
  await login(page);
  await page.getByText('Estoque').first().click();
  await page.waitForTimeout(1500);
});

await browser.close();
await stack.stop();
