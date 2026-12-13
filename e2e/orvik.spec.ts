import { expect, test, type Page } from '@playwright/test';
// @ts-expect-error harness em JS puro compartilhado com screenshots
import { seedDemo, startStack, WEB } from './harness.mjs';

let stack: { stop(): Promise<void> };
let demo: { email: string; password: string };

test.beforeAll(async () => {
  stack = await startStack();
  demo = await seedDemo();
});
test.afterAll(async () => {
  await stack.stop();
});

async function waitLabel(page: Page, label: string) {
  await page.waitForFunction((text) =>
    [...document.querySelectorAll('flt-semantics')]
      .some((el) => (el.getAttribute('aria-label') ?? '').includes(text)),
    label, { timeout: 30_000 });
}

async function login(page: Page) {
  await page.goto(`${WEB}/?semantics=1`);
  await expect(page.getByText('Já tenho conta')).toBeVisible({ timeout: 30_000 });
  await page.getByText('Já tenho conta').click();
  await expect(page.getByText('Entro na minha rota')).toBeVisible();
  const fields = page.locator('input');
  await page.waitForTimeout(600);
  await fields.nth(0).fill(demo.email);
  await page.waitForTimeout(300);
  await fields.nth(1).fill(demo.password);
  await page.waitForTimeout(400);
  await page.getByRole('button', { name: /Entrar/ }).click();
  await waitLabel(page, 'OS-0001');
}

test('landing mostra a rota do dia e entra na conta', async ({ page }) => {
  await page.goto(`${WEB}/?semantics=1`);
  await expect(page.getByText('Meu dia na rua, numa ficha só')).toBeVisible({ timeout: 30_000 });
  await expect(page.getByText('Rota de hoje')).toBeVisible();
  await login(page);
  await waitLabel(page, 'A caminho');
  await waitLabel(page, 'Padaria Trigo Real');
});

test('ficha da OS abre com checklist e fotos', async ({ page }) => {
  await login(page);
  await page.evaluate(() => {
    const node = [...document.querySelectorAll('flt-semantics')]
      .find((el) => (el.getAttribute('aria-label') ?? '').includes('OS-0002'));
    node?.click();
  });
  await expect(page.getByText('Checklist')).toBeVisible({ timeout: 30_000 });
  await waitLabel(page, 'Conferir energia e disjuntor');
  await page.mouse.move(720, 700);
  await page.mouse.down();
  await page.mouse.move(720, 200, { steps: 12 });
  await page.mouse.up();
  await page.waitForTimeout(800);
  await waitLabel(page, 'Fotos de antes');
});

test('largura 390 sem overflow horizontal na landing', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto(`${WEB}/?semantics=1`);
  await expect(page.getByText('Eu começo agora')).toBeVisible({ timeout: 30_000 });
  const overflow = await page.evaluate(
    () => document.documentElement.scrollWidth - document.documentElement.clientWidth);
  expect(overflow).toBeLessThanOrEqual(0);
});
