import { chromium } from '@playwright/test';
import { mkdirSync } from 'node:fs';
import { seedDemo, startStack, WEB } from './harness.mjs';

// SHOT_DIR troca a pasta de saida (ex.: capturas-depois para conferencia).
const outDir = process.env.SHOT_DIR
  ? new URL(`../${process.env.SHOT_DIR}`, import.meta.url).pathname
  : new URL('../capturas', import.meta.url).pathname;
mkdirSync(outDir, { recursive: true });

const stack = await startStack();
const demo = await seedDemo();
const browser = await chromium.launch({ channel: 'chrome', headless: true });
const HERO = 'O dia da equipe num quadro só, do despacho ao recibo';

async function shot(name, width, height, actions, { url = `${WEB}/?semantics=1`, ready = HERO } = {}) {
  const page = await browser.newPage({ viewport: { width, height } });
  page.on('response', (r) => {
    if (r.url().includes('/api/') && r.status() >= 400) process.stdout.write(`API ${r.status()} ${r.url()}\n`);
  });
  await page.goto(url);
  if (ready) await page.getByText(ready).first().waitFor({ timeout: 30_000 });
  await page.waitForTimeout(600);
  if (actions) await actions(page);
  await page.waitForTimeout(700);
  await page.screenshot({ path: `${outDir}/${name}-${width}.png` });
  await page.close();
  process.stdout.write(`${name}-${width}.png\n`);
}

async function openLogin(page) {
  await page.getByText('Acessar conta').first().click();
  await page.getByRole('button', { name: 'Entrar' }).waitFor({ timeout: 30_000 });
  await page.waitForTimeout(600);
}
async function login(page) {
  await openLogin(page);
  const fields = page.locator('input');
  await fields.nth(0).fill(demo.email);
  await page.waitForTimeout(300);
  await fields.nth(1).fill(demo.password);
  await page.waitForTimeout(400);
  await page.getByRole('button', { name: /Entrar/ }).click();
  await page.waitForFunction(
    () => [...document.querySelectorAll('flt-semantics')].some((el) =>
      `${el.getAttribute('aria-label') ?? ''} ${el.textContent ?? ''}`.includes('Troca de capacitor do condensador')),
    null, { timeout: 45_000 });
  await page.waitForTimeout(800);
}
const goTab = async (page, label) => {
  await page.getByText(label).first().click();
  await page.waitForTimeout(1500);
};

await shot('landing-inicial', 1440, 900);
await shot('landing-inicial', 390, 844);
await shot('landing-prova', 1440, 900, async (page) => {
  await page.mouse.wheel(0, 1500);
  await page.waitForTimeout(900);
});
await shot('login', 1440, 900, openLogin);
await shot('login', 390, 844, openLogin);
await shot('sistema', 1440, 900, login);
await shot('sistema', 390, 844, login);
const clickCard = async (page, text) => {
  await page.evaluate((t) => {
    const node = [...document.querySelectorAll('flt-semantics')].find((el) =>
      `${el.getAttribute('aria-label') ?? ''} ${el.textContent ?? ''}`.includes(t));
    node?.click();
  }, text);
};

await shot('ficha-os', 1440, 900, async (page) => {
  await login(page);
  await page.getByText('Troca de capacitor do condensador').first().click();
  await page.getByText('Checklist').first().waitFor();
});
await shot('ficha-os', 390, 844, async (page) => {
  await login(page);
  await clickCard(page, 'Troca de capacitor do condensador');
  await page.getByText('Checklist').first().waitFor({ timeout: 30_000 });
});
await shot('clientes', 1440, 900, async (page) => { await login(page); await goTab(page, 'Clientes'); });
await shot('clientes', 390, 844, async (page) => { await login(page); await goTab(page, 'Clientes'); });
await shot('estoque', 1440, 900, async (page) => { await login(page); await goTab(page, 'Estoque'); });
await shot('estoque', 390, 844, async (page) => { await login(page); await goTab(page, 'Estoque'); });
await shot('cobranca', 1440, 900, async (page) => { await login(page); await goTab(page, 'Cobrança'); });
await shot('cobranca', 390, 844, async (page) => { await login(page); await goTab(page, 'Cobrança'); });
await shot('cobranca-cobrancas', 1440, 900, async (page) => {
  await login(page); await goTab(page, 'Cobrança');
  await page.getByRole('button', { name: 'Cobranças', exact: true }).click();
});
await shot('relatorios', 1440, 900, async (page) => {
  await login(page); await goTab(page, 'Cobrança');
  await page.getByRole('button', { name: 'Relatórios' }).first().click();
  await page.getByText('Baixar CSV de ordens').first().waitFor({ timeout: 15_000 });
});
await shot('orcamento-publico', 1440, 900, null, { url: demo.approvalUrl, ready: 'Aprovar orçamento' });
await shot('orcamento-publico', 390, 844, null, { url: demo.approvalUrl, ready: 'Aprovar orçamento' });

await browser.close();
await stack.stop();
