const { test, expect } = require('@playwright/test');
const config = require('../assets/auth-config.json');
const { Buffer } = require('node:buffer');

function mockSession() {
  const now = Math.floor(Date.now()/1000);
  const user = {id:'11111111-1111-4111-8111-111111111111',aud:'authenticated',role:'authenticated',email:'qa@example.invalid',email_confirmed_at:new Date().toISOString(),created_at:new Date().toISOString(),app_metadata:{provider:'email',providers:['email']},user_metadata:{full_name:'QA Tester',username:'qatester'}};
  const encoded = value => Buffer.from(JSON.stringify(value)).toString('base64url');
  return {access_token:encoded({alg:'HS256',typ:'JWT'})+'.'+encoded({sub:user.id,aud:'authenticated',role:'authenticated',exp:now+3600,iat:now})+'.'+Buffer.from('mock-signature').toString('base64url'),refresh_token:'mock-refresh-token',token_type:'bearer',expires_in:3600,expires_at:now+3600,user};
}

async function mockAuth(page) {
  const calls = [];
  await page.route(/^https:\/\/[^/]+\.supabase\.co\//, route=>route.abort()); // no live project requests
  await page.route(config.url + '/**', async route=>{
    const request = route.request();
    const u = new URL(request.url());
    const body = request.postDataJSON() || {};
    const endpoint = u.pathname;
    const grant = u.searchParams.get('grant_type');
    if(request.method()==='OPTIONS') return route.fulfill({status:204,headers:{'access-control-allow-origin':'*','access-control-allow-headers':'*','access-control-allow-methods':'GET, POST, PUT, OPTIONS'}});
    calls.push({endpoint,grant,body,redirect:u.searchParams.get('redirect_to')});
    const session = mockSession();
    const respond = (json,status=200) => route.fulfill({status,json,headers:{'access-control-allow-origin':'*'}});
    if(endpoint==='/auth/v1/signup') return respond({...session.user,email_confirmed_at:null,confirmed_at:null,identities:[{id:session.user.id}]});
    if(endpoint==='/auth/v1/recover') return respond({});
    if(endpoint==='/auth/v1/token') {
      if(grant==='password' && body.password==='wrong-password') return respond({msg:'Invalid login credentials',error_code:'invalid_credentials'},400);
      if(grant==='pkce' && !body.code_verifier) return respond({msg:'Invalid code verifier'},400);
      return respond(session);
    }
    if(endpoint==='/auth/v1/user') return respond(session.user);
    if(endpoint==='/auth/v1/logout') return route.fulfill({status:204,headers:{'access-control-allow-origin':'*'}});
    return respond({message:'Unexpected mock endpoint'},404);
  });
  return calls;
}

async function navigate(page, view, title) {
  await page.locator(`#primary-nav [data-view="${view}"]`).click();
  await expect(page.locator('#breadcrumb')).toHaveText(title);
  await expect(page.locator(`#primary-nav [data-view="${view}"]`)).toHaveClass(/\bactive\b/);
}

test.beforeEach(async ({ page, context }) => {
  await page.route(/^https:\/\/fonts\.(googleapis|gstatic)\.com\//, route=>route.abort());
  await context.grantPermissions(['clipboard-read', 'clipboard-write']);
  await mockAuth(page);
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

test('registration, email confirmation, sign-in and sign-out use Supabase PKCE', async ({ page }) => {
  const calls = await mockAuth(page);
  await navigate(page, 'signup', 'Sign up');
  await page.locator('#full-name').fill('QA Tester');
  await page.locator('#username').fill('qatester');
  await page.locator('#email').fill('qa@example.invalid');
  await page.locator('#password').fill('Test-only-password-123');
  await page.locator('[data-auth-form="signup"] button').click();
  await expect(page.locator('#auth-status')).toContainText('Check your email');
  const signup = calls.find(c=>c.endpoint==='/auth/v1/signup');
  expect(signup.body.email).toBe('qa@example.invalid');
  expect(signup.body.code_challenge).toBeTruthy();
  expect(signup.redirect).toBe('http://127.0.0.1:8080/?auth=confirm');
  // Simulated link: no real email or project call.
  await page.goto('/?auth=confirm&code=mock-confirm-code');
  await expect(page.getByRole('heading',{name:'Email confirmed successfully'})).toBeVisible();
  expect(page.url()).not.toContain('code=');
  expect(calls.some(c=>c.grant==='pkce' && !!c.body.code_verifier)).toBeTruthy();
  await page.getByRole('button',{name:'View your profile'}).click();
  await expect(page.locator('[data-account-email]')).toHaveText('qa@example.invalid');
  await expect(page.locator('[data-account-verified]')).toHaveText('Confirmed');
  await page.locator('[data-account-signout]').click();
  await expect(page.locator('#auth-status')).toContainText('Signed out');
  await page.locator('#email').fill('qa@example.invalid');
  await page.locator('#password').fill('Test-only-password-123');
  await page.locator('[data-auth-form="signin"] button').click();
  await expect(page.locator('[data-account-email]')).toHaveText('qa@example.invalid');
  await page.reload();
  await expect(page.locator('[data-account-email]')).toHaveText('qa@example.invalid');
});

test('invalid login and password recovery handle errors and successful reset', async ({ page })=>{
  const calls = await mockAuth(page);
  await navigate(page,'signin','Sign in');
  await page.locator('#email').fill('qa@example.invalid');
  await page.locator('#password').fill('wrong-password');
  await page.locator('[data-auth-form="signin"] button').click();
  await expect(page.locator('#auth-status')).toContainText('Unable to sign in');
  await page.getByRole('button',{name:'Forgot password?'}).click();
  await page.locator('#email').fill('qa@example.invalid');
  await page.locator('[data-auth-form="forgot"] button').click();
  await expect(page.locator('#auth-status')).toContainText('If an account exists');
  const recover = calls.find(c=>c.endpoint==='/auth/v1/recover');
  expect(recover.body.code_challenge).toBeTruthy();
  expect(recover.redirect).toBe('http://127.0.0.1:8080/?auth=recovery');
  await page.goto('/?auth=recovery&code=mock-recovery-code');
  await expect(page.locator('[data-auth-form="reset"]')).toBeVisible();
  await page.locator('#password').fill('New-test-password-123');
  await page.locator('#confirm-password').fill('Different-password-123');
  await page.locator('[data-auth-form="reset"] button').click();
  await expect(page.locator('#auth-status')).toContainText('Passwords do not match');
  await page.locator('#confirm-password').fill('New-test-password-123');
  await page.locator('[data-auth-form="reset"] button').click();
  await expect(page.locator('#auth-status')).toContainText('Password updated successfully');
  expect(calls.some(c=>c.endpoint==='/auth/v1/user' && c.body.password==='New-test-password-123')).toBeTruthy();
});

test('direct reset and confirmation page cannot fake a verified account', async ({page})=>{
  await page.goto('/#confirmed');
  await expect(page.getByRole('heading',{name:'Email confirmation',exact:true})).toBeVisible();
  await expect(page.getByText('Email confirmed successfully',{exact:true})).toHaveCount(0);
  await page.goto('/#reset');
  await expect(page.locator('[data-auth-form=reset]')).toHaveCount(0);
  await page.goto('/?auth=confirm&error_code=otp_expired');
  await expect(page.locator('#auth-status')).toContainText('invalid, expired');
});

test('server serves only public files and confines scripts', async ({request,page})=>{
  expect((await request.get('/.env')).status()).toBe(404);
  expect((await request.get('/package-lock.json')).status()).toBe(404);
  expect((await request.get('/server.js')).status()).toBe(404);
  expect((await request.get('/node_modules/@supabase/supabase-js/package.json')).status()).toBe(404);
  const resp = await request.get('/');
  expect(resp.headers()['content-security-policy']).toContain("script-src 'self' 'sha256-");
  expect((await request.get('/assets/supabase.js')).status()).toBe(200);
  await navigate(page,'playground','Live playground');
  await page.locator('#play-label').fill('<img src=x onerror=alert(1)>');
  await expect(page.locator('#play-button img')).toHaveCount(0);
  await expect(page.locator('#play-button')).toContainText('<img src=x onerror=alert(1)>');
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
