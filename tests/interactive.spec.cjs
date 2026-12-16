const { test, expect } = require('@playwright/test');

async function navigate(page, view, title) {
  await page.locator(`#primary-nav [data-view="${view}"]`).click();
  await expect(page.locator('#breadcrumb')).toHaveText(title);
  await expect(page.locator(`#primary-nav [data-view="${view}"]`)).toHaveClass(/\bactive\b/);
}

test.beforeEach(async ({ page, context }) => {
  await context.grantPermissions(['clipboard-read', 'clipboard-write']);
  await page.goto('/');
  await expect(page.locator('#breadcrumb')).toHaveText('Overview');
});

test('navigation and top profile button', async ({ page }) => {
  for (const [view, title] of [
    ['components', 'Components'], ['errors', 'Error states'],
    ['effects', '3D effects'], ['tokens', 'Design tokens'], ['rgb', 'RGB colors'],
    ['shadows', 'Shadow system'], ['breakpoints', 'Breakpoints'],
    ['grid', 'Grid system'], ['resources', 'Resources'], ['blog', 'Blog'],
  ]) await navigate(page, view, title);
  await page.locator('#top-avatar').click();
  await expect(page.locator('#breadcrumb')).toHaveText('Profile');
  await navigate(page, 'overview', 'Overview');
});

test('component filters, copy and customize buttons', async ({ page }) => {
  await navigate(page, 'components', 'Components');
  const articles = page.locator('#main article');
  const allCount = await articles.count();
  await page.locator('[data-category="Forms"]').click();
  await expect(page.locator('[data-category="Forms"]')).toHaveClass(/selected/);
  expect(await articles.count()).toBeLessThan(allCount);
  expect(await articles.count()).toBeGreaterThan(0);
  await page.locator('[data-category="All"]').click();
  await expect(articles).toHaveCount(allCount);
  await page.locator('.copy-component[data-name="Buttons"]').click();
  await expect(page.locator('#toast')).toHaveText('Copied to clipboard');
  await expect.poll(() => page.evaluate(() => navigator.clipboard.readText())).toContain('<button');
  await page.locator('[data-select-component="Buttons"]').click();
  await expect(page.locator('#breadcrumb')).toHaveText('Live playground');
});

test('playground label, color, device buttons, code tab and reset', async ({ page }) => {
  await navigate(page, 'playground', 'Live playground');
  await page.locator('#play-label').fill('QA preview');
  await expect(page.locator('#play-button')).toContainText('QA preview');
  await page.locator('[data-play-color="#FF8B76"]').click();
  await expect(page.locator('#play-color-value')).toHaveText('#FF8B76');
  await page.locator('[data-device="Mobile"]').click();
  await expect(page.locator('#play-canvas')).toHaveCSS('max-width', '390px');
  await page.getByRole('button', { name: 'JavaScript', exact: true }).click();
  await expect(page.locator('#play-code')).toContainText('studio-button');
  await page.locator('#reset-playground').click();
  await expect(page.locator('#play-label')).toHaveValue('Get started');
  await expect(page.locator('#play-color-value')).toHaveText('#C6F36B');
});

test('icon catalog search, pagination, dropdowns and copy', async ({ page }) => {
  await navigate(page, 'icons', 'Icon library');
  await expect(page.locator('.icon-tile').first()).toBeVisible();
  const firstPage = await page.locator('#icon-page-label').innerText();
  await page.locator('#icon-next').click();
  await expect(page.locator('#icon-page-label')).not.toHaveText(firstPage);
  await page.locator('#icon-prev').click();
  await expect(page.locator('#icon-page-label')).toHaveText(firstPage);
  await page.locator('#icon-search').fill('apple_logo');
  await expect(page.locator('.icon-tile')).toHaveCount(1);
  await page.locator('#icon-style').selectOption({ index: 1 });
  await page.locator('#icon-size').selectOption({ index: 1 });
  await page.locator('.icon-tile').click();
  await expect.poll(() => page.evaluate(() => navigator.clipboard.readText())).toBe('apple_logo');
  await page.locator('#icon-search').fill('no_such_icon_qa_99999');
  await expect(page.locator('#icon-grid')).toContainText('No icons match your search');
});

test('mesh gradient preset, color edit, copy and reset buttons', async ({ page }) => {
  await navigate(page, 'mesh-gradient', 'Mesh gradient colors');
  await page.locator('[data-mesh-preset="ocean"]').click();
  await expect(page.locator('#mesh-current-state')).toHaveText('Ocean');
  await expect(page.locator('[data-mesh-preset="ocean"]')).toHaveAttribute('aria-pressed', 'true');
  await page.locator('#mesh-color-0').fill('#123456');
  await expect(page.locator('#mesh-current-state')).toContainText('customized');
  await expect(page.locator('#mesh-gradient-css')).toContainText('#123456');
  await page.locator('#copy-mesh-css').click();
  await expect.poll(() => page.evaluate(() => navigator.clipboard.readText())).toContain('#123456');
  await page.locator('#mesh-reset').click();
  await expect(page.locator('#mesh-current-state')).toHaveText('Ocean');
  await expect(page.locator('#mesh-color-0')).toHaveValue('#00d1ff');
});

test('sign-up and sign-in demo form buttons', async ({ page }) => {
  await navigate(page, 'signup', 'Sign up');
  await page.locator('#full-name').fill('QA Tester');
  await page.locator('#username').fill('qatester');
  await page.locator('#email').fill('qa@example.invalid');
  await page.locator('#password').fill('Test-only-password-123');
  await page.locator('[data-demo-form="signup"] button').click();
  await expect(page.locator('#toast')).toContainText('Authentication is not connected');
  await page.locator('#main [data-view="signin"]').click();
  await expect(page.locator('#breadcrumb')).toHaveText('Sign in');
  await page.locator('#email').fill('qa@example.invalid');
  await page.locator('#password').fill('Test-only-password-123');
  await page.locator('[data-demo-form="signin"] button').click();
  await expect(page.locator('#toast')).toContainText('Authentication is not connected');
});

test('local demo support chat open, send and close', async ({ page }) => {
  await page.locator('#support-launch').click();
  await expect(page.locator('#support-panel')).toBeVisible();
  await page.locator('#support-input').fill('QA test message');
  await page.locator('#support-form button').click();
  await expect(page.locator('#support-messages')).toContainText('QA test message');
  await expect(page.locator('#support-messages')).toContainText('not connected to a live support agent');
  await page.locator('#support-close').click();
  await expect(page.locator('#support-panel')).toBeHidden();
});

test('homepage and core navigation produce no uncaught JavaScript errors', async ({ page }) => {
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  await page.reload();
  for (const [view, title] of [['components','Components'], ['icons','Icon library'], ['playground','Live playground'], ['mesh-gradient','Mesh gradient colors'], ['profile','Profile']]) {
    await navigate(page, view, title);
  }
  expect(errors).toEqual([]);
});
