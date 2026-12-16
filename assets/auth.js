/* Account UI and Supabase PKCE flows, using only a publishable key. */
(() => {
  'use strict';
  const state = { client: null, ready: false, user: null, recovery: false, confirmed: false, busy: false };
  let ui = null;
  const authViews = new Set(['signup', 'signin', 'forgot', 'reset', 'confirmed']);
  const recoveryKey = 'studio-password-recovery-user';
  const status = (message, tone = 'info') => {
    const el = document.getElementById('auth-status');
    if (el) { el.textContent = message; el.dataset.tone = tone; }
  };
  const field = (name, label, type, autocomplete, extra = '') =>
    `<div class="mb-3"><label class="field-label" for="${name}">${label}</label><input class="field-control" id="${name}" name="${name}" type="${type}" autocomplete="${autocomplete}" ${extra} required></div>`;
  const pass = (name, label, autocomplete, min = 12) =>
    field(name, label, 'password', autocomplete, `minlength="${min}" maxlength="128"`);
  const nav = (view, label) => `<button type="button" class="font-bold text-[#0610FC]" data-view="${view}">${label}</button>`;
  const headings = {
    signup: ['Create your account', 'Register for your Design System Studio workspace.', 'Sign up'],
    signin: ['Welcome back', 'Sign in to continue to your design workspace.', 'Sign in'],
    forgot: ['Forgot your password?', 'Enter your email address to request a secure password-reset link.', 'Send reset link'],
    reset: ['Choose a new password', 'Enter and confirm your new password.', 'Update password'],
    confirmed: ['Email confirmation', '', '']
  };
  function panel(title, description, content) {
    return `<div class="auth-stage"><section class="form-panel"><div class="form-panel-content"><div class="mb-6 flex items-center gap-3"><span class="flex h-11 w-11 items-center justify-center rounded-xl bg-[#0610FC] text-lg font-bold text-white">DS</span><div><div class="text-xs font-bold uppercase tracking-[.16em] text-[#0610FC]">Design System Studio</div><div class="mt-1 text-[10px] text-slate-400">Your creative workspace</div></div></div><h1 class="text-2xl font-bold tracking-tight">${title}</h1><p class="mb-5 mt-2 text-sm leading-6 text-slate-500">${description}</p>${content}<p id="auth-status" class="auth-status mx-2" role="status" aria-live="polite"></p></div></section></div>`;
  }
  function view(mode) {
    const [title, description, action] = headings[mode];
    if (mode === 'confirmed') {
      return panel(state.confirmed ? 'Email confirmed successfully' : 'Email confirmation',
        state.confirmed ? 'Your email address is confirmed ✅ successfully.' : 'Open the confirmation link from your email to verify your address.',
        `<div class="mt-5 text-center text-xs">${nav(state.confirmed && state.user ? 'profile' : 'signin', state.confirmed && state.user ? 'View your profile' : 'Sign in')}</div>`);
    }
    if (mode === 'reset' && !state.recovery) {
      return panel('Password recovery', 'Open a valid password recovery link in the same browser before setting a new password.',
        `<div class="mt-5 text-center text-xs">${nav('forgot','Request a new link')}</div>`);
    }
    const fields = mode === 'signup'
      ? field('full-name','Full name','text','name','maxlength="100"') +
        field('username','Username','text','username','maxlength="40"') +
        field('email','Email address','email','email','maxlength="254"') +
        pass('password','Password','new-password')
      : mode === 'signin'
      ? field('email','Email address','email','email','maxlength="254"') +
        pass('password','Password','current-password',1)
      : mode === 'forgot'
      ? field('email','Email address','email','email','maxlength="254"')
      : pass('password','New password','new-password') + pass('confirm-password','Confirm new password','new-password');
    const footer = mode === 'signup' ? `Already have an account? ${nav('signin','Sign in')}`
      : mode === 'signin' ? `${nav('forgot','Forgot password?')} · ${nav('signup','Create an account')}`
      : nav('signin','Back to sign in');
    const note = (mode === 'signup' || mode === 'reset') ? '<p class="text-xs text-slate-500">Use at least 12 characters.</p>' : '';
    const block = !state.ready || !state.client || state.busy;
    return panel(title, description,
      `<form data-auth-form="${mode}">${fields}${note}<button class="form-submit" type="submit" ${block?'disabled':''}>${action}</button></form><div class="mt-5 text-center text-xs text-slate-500">${footer}</div><p id="auth-availability" class="form-demo-note mx-2 mt-3">${!state.ready?'Connecting to authentication…':state.client?'Your account is managed by Supabase Auth.':'Authentication is unavailable. Check the server configuration and try again.'}</p>`);
  }
  function updateAvatar() {
    const avatar = document.getElementById('top-avatar');
    if (avatar) {
      avatar.textContent = state.user && !state.recovery ? (state.user.email || 'Account').slice(0,2).toUpperCase() : 'DS';
      avatar.setAttribute('aria-label', 'Open profile');
    }
  }
  function fillProfile() {
    const section = document.getElementById('account-auth');
    if (!section) return;
    const user = state.recovery ? null : state.user;
    section.querySelector('[data-account-state]').textContent = !state.ready ? 'Checking your session…' : user ? 'Signed in' : 'Not signed in';
    const details = section.querySelector('[data-account-details]');
    details.hidden = !user;
    section.querySelector('[data-account-email]').textContent = user?.email || '';
    section.querySelector('[data-account-name]').textContent = typeof user?.user_metadata?.full_name === 'string' ? user.user_metadata.full_name : '';
    section.querySelector('[data-account-username]').textContent = typeof user?.user_metadata?.username === 'string' ? user.user_metadata.username : '';
    section.querySelector('[data-account-verified]').textContent = user?.email_confirmed_at ? 'Confirmed' : 'Not confirmed';
    section.querySelector('[data-account-signin]').hidden = !!user || !state.ready;
    section.querySelector('[data-account-signout]').hidden = !user;
  }
  function redrawAuth() {
    updateAvatar();
    if (ui && authViews.has(ui.getView())) ui.render(ui.getView(), false);
    if (ui?.getView() === 'profile') fillProfile();
  }
  function callbackURL(kind) {
    const u = new URL('/', location.origin);
    u.searchParams.set('auth', kind);
    return u.href;
  }
  function clearRecovery() {
    state.recovery = false;
    sessionStorage.removeItem(recoveryKey);
  }
  async function verifiedUser() {
    const { data, error } = await state.client.auth.getUser();
    return !error && data?.user ? data.user : null;
  }
  function genericError(error, mode) {
    if (error?.status === 429 || error?.code === 'over_email_send_rate_limit') return 'Too many requests. Please wait and try again.';
    if (mode === 'signin') return 'Unable to sign in. Check your email and password, and make sure your email is confirmed.';
    if (mode === 'signup') return 'Unable to create the account. Check the details and try again.';
    if (mode === 'forgot') return 'Unable to request a password reset. Please try again later.';
    if (mode === 'reset') return 'Unable to change your password. Request a new reset link and try again.';
    return 'Authentication is temporarily unavailable.';
  }
  async function submit(form, event) {
    event.preventDefault();
    if (!state.client || !state.ready || state.busy) return;
    const mode = form.dataset.authForm;
    const f = new FormData(form);
    const email = String(f.get('email') || '').trim();
    const password = String(f.get('password') || '');
    if (mode === 'reset' && password !== f.get('confirm-password')) { status('Passwords do not match.', 'error'); return; }
    if (mode === 'reset' && !state.recovery) { status('Request a new password recovery link.', 'error'); return; }
    state.busy = true;
    const button = form.querySelector('button[type="submit"]');
    button.disabled = true;
    form.setAttribute('aria-busy','true');
    status('Please wait…');
    try {
      if (mode === 'signup') {
        const { data, error } = await state.client.auth.signUp({ email, password, options: {
          emailRedirectTo: callbackURL('confirm'),
          data: { full_name: String(f.get('full-name') || '').trim(), username: String(f.get('username') || '').trim() }
        } });
        if (error) throw error;
        if (data.session) {
          // A session at registration means email confirmation is not mandatory.
          await state.client.auth.signOut({scope:'local'});
          state.user = null;
          throw new Error('Email confirmation must be enabled for this application.');
        }
        form.reset();
        status('Check your email for a confirmation link. Open it in this browser. If the address is eligible, an email will arrive.', 'success');
      } else if (mode === 'signin') {
        const { data, error } = await state.client.auth.signInWithPassword({email, password});
        if (error) throw error;
        if (!data.user?.email_confirmed_at || !data.session) {
          await state.client.auth.signOut({scope:'local'}); state.user = null; throw new Error('Email not confirmed');
        }
        state.user = data.user; clearRecovery(); state.confirmed = false;
        form.reset(); updateAvatar();
        if (ui.getView() === mode) ui.render('profile');
      } else if (mode === 'forgot') {
        const { error } = await state.client.auth.resetPasswordForEmail(email,{redirectTo:callbackURL('recovery')});
        if (error) throw error;
        form.reset();
        status('If an account exists, a reset link will be sent. Open it in this same browser.', 'success');
      } else if (mode === 'reset') {
        const { error } = await state.client.auth.updateUser({password});
        if (error) throw error;
        const { error: logoutError } = await state.client.auth.signOut({scope:'global'});
        clearRecovery(); state.user = null; state.confirmed = false; updateAvatar();
        if (logoutError) { status('Password updated, but sign-out could not be completed. Close this session and sign in again.', 'error'); return; }
        if (ui.getView() === mode) { ui.render('signin'); status('Password updated successfully. Sign in with your new password.', 'success'); }
      }
    } catch (error) {
      if (ui.getView() === mode) status(genericError(error, mode), 'error');
    } finally {
      state.busy = false; button.disabled = false; form.removeAttribute('aria-busy');
      // A new screen can be rendered while an operation is pending.
      const active = document.querySelector('[data-auth-form] button[type="submit"]');
      if (active && state.ready && state.client) active.disabled = false;
    }
  }
  function bind() {
    const form = document.querySelector('[data-auth-form]');
    form?.addEventListener('submit', event => submit(form,event));
    fillProfile();
    const signout = document.querySelector('[data-account-signout]');
    signout?.addEventListener('click', async () => {
      if (state.busy || !state.client) return;
      state.busy = true; signout.disabled = true;
      try {
        const {error} = await state.client.auth.signOut({scope:'local'});
        if (error) throw error;
        state.user=null; clearRecovery(); state.confirmed=false; updateAvatar();
        ui.render('signin'); status('Signed out.', 'success');
      } catch { const el=document.querySelector('[data-account-state]'); if(el) el.textContent='Unable to sign out. Try again.'; }
      finally { state.busy=false; signout.disabled=false; const active=document.querySelector('[data-auth-form] button[type="submit"]'); if(active && state.ready && state.client) active.disabled=false; }
    });
  }
  async function init(adapter) {
    ui = adapter;
    const callback = new URL(location.href);
    const code = callback.searchParams.get('code');
    const kind = callback.searchParams.get('auth');
    const failed = callback.searchParams.has('error') || callback.searchParams.has('error_code');
    const isCallback = !!code || failed || kind === 'confirm' || kind === 'recovery';
    // Remove one-time codes and error details before any rendering/navigation.
    if (isCallback) {
      for (const key of ['code','auth','error','error_code','error_description']) callback.searchParams.delete(key);
      history.replaceState(null,'',callback.pathname + callback.search + callback.hash);
    }
    try {
      const response = await fetch('assets/auth-config.json', {cache:'no-store'});
      if (!response.ok) throw new Error('Missing auth configuration');
      const {url, publishableKey} = await response.json();
      if (!/^https:\/\/[a-z0-9-]+\.supabase\.co$/.test(url) || !/^sb_publishable_[A-Za-z0-9_-]+$/.test(publishableKey)) throw new Error('Invalid public configuration');
      state.client = window.supabase.createClient(url,publishableKey,{auth:{
        flowType:'pkce', detectSessionInUrl:false, persistSession:true, autoRefreshToken:true
      }});
      state.ready = true;
      if (isCallback) {
        if (!code || failed || !['confirm','recovery'].includes(kind)) throw new Error('Invalid link');
        const {data,error} = await state.client.auth.exchangeCodeForSession(code);
        if (error || !data.session || !data.user) throw new Error('Invalid link');
        const recovery = data.redirectType === 'recovery';
        if ((kind === 'recovery') !== recovery) {
          await state.client.auth.signOut({scope:'local'}); throw new Error('Unexpected link type');
        }
        state.user = await verifiedUser();
        if (!state.user?.email_confirmed_at) { await state.client.auth.signOut({scope:'local'}); state.user=null; throw new Error('Unverified session'); }
        if (recovery) {
          state.recovery = true; sessionStorage.setItem(recoveryKey,state.user.id);
          ui.render('reset');
        } else {
          clearRecovery(); state.confirmed = true; ui.render('confirmed');
        }
      } else {
        const {data} = await state.client.auth.getSession();
        if (data?.session) state.user = await verifiedUser();
        if (state.user && !state.user.email_confirmed_at) {
          await state.client.auth.signOut({scope:'local'}); state.user = null;
        }
        state.recovery = !!state.user && sessionStorage.getItem(recoveryKey) === state.user.id;
        if (state.recovery) ui.render('reset');
        else clearRecovery();
      }
      state.client.auth.onAuthStateChange((event,session)=>{
        if (event === 'SIGNED_OUT' || !session) {
          state.user = null; clearRecovery(); state.confirmed = false; updateAvatar(); fillProfile();
          if (ui.getView() === 'reset' && !state.busy) ui.render('signin');
        }
        // Verify cross-tab sign-in and refreshed sessions outside SDK callback lock.
        if (event === 'SIGNED_IN' || event === 'TOKEN_REFRESHED') {
          setTimeout(async()=>{
            if (state.busy) return;
            const user = await verifiedUser();
            state.user = user?.email_confirmed_at ? user : null;
            updateAvatar(); fillProfile();
          },0);
        }
      });
      redrawAuth();
    } catch {
      if (isCallback && state.client) {
        await state.client.auth.signOut({scope:'local'}).catch(()=>{});
        state.user=null; clearRecovery(); state.confirmed=false;
        ui.render(kind==='recovery'?'forgot':'signin');
        status('This link is invalid, expired, or was opened in a different browser. Request a new link.', 'error');
        updateAvatar();
      } else {
        state.client=null; state.ready=true; redrawAuth();
      }
    }
  }
  window.StudioAuth = {view,bind,init};
})();
