import { chromium } from '@playwright/test';
import { mkdirSync } from 'node:fs';
import { seedDemo, startStack, WEB } from './harness.mjs';

const outDir = new URL('../capturas-antes', import.meta.url).pathname;
mkdirSync(outDir, { recursive: true });

const stack = await startStack();
const demo = await seedDemo();
const browser = await chromium.launch({ channel: 'chrome', headless: true });

async function shot(name, width, height, actions) {
  const page = await browser.newPage({ viewport: { width, height } });
  await page.goto(`${WEB}/?semantics=1`);
  await page.getByText('Dia na rua, numa ficha só').waitFor({ timeout: 30_000 });
  await page.waitForTimeout(800);
  if (actions) await actions(page);
  await page.waitForTimeout(800);
  await page.screenshot({ path: `${outDir}/${name}-${width}.png` });
  await page.close();
  process.stdout.write(`capturas-antes/${name}-${width}.png\n`);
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
  await page.waitForTimeout(900);
}

await shot('landing-inicial', 1440, 900);
await shot('landing-inicial', 390, 844);
await shot('sistema', 1440, 900, login);
await shot('sistema', 390, 844, login);
await shot('os-390', 390, 844, async (page) => {
  await login(page);
  await page.evaluate(() => {
    const node = [...document.querySelectorAll('flt-semantics')]
      .find((el) => (el.getAttribute('aria-label') ?? '').includes('OS-0002'));
    node?.click();
  });
  await page.getByText('Checklist').waitFor({ timeout: 30_000 });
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

await browser.close();
await stack.stop();
