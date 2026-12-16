# Ui-kit-app
UI kit for Design System Studio.

## Local authentication (Node.js 22)
```sh
npm ci --ignore-scripts
npm start
```
Visit http://127.0.0.1:8080/ in your browser (use the same browser and origin to open email links). The Supabase project's public URL and **publishable** key are in `assets/auth-config.json`. Never put a secret or service-role key in that file.

Before testing with a real email, ensure the dedicated Ui-kit-app project's Authentication settings have email/password sign-in and **Confirm email** enabled. In Authentication → URL Configuration, allow the root local site URL `http://127.0.0.1:8080/` and exact callback URLs `http://127.0.0.1:8080/?auth=confirm` and `http://127.0.0.1:8080/?auth=recovery`. Keep existing production URLs intact. Set Site URL to the actual HTTPS deployment URL when hosting is ready. The Supabase default email sender may restrict delivery; configure your own SMTP provider for public registration.

Sign up with email/password, open the confirmation link in the same browser, and see the confirmation screen. Sign in and sign out from Profile. Use Forgot password for a recovery link. PKCE codes are exchanged once and removed from the visible URL. The profile displays account metadata only; no authorization or private database tables are added.

This app uses its Node server to serve the pinned Supabase browser bundle; static-only hosting requires a separate build setup. Use HTTPS for deployment. On iPhone, loopback points to the iPhone itself; a hosted HTTPS URL is needed for a practical real-device email-link test.

## Tests
```sh
npm test
npx playwright install chromium
npm run test:browser
```
The browser suite simulates Supabase Auth requests and responses on desktop and iPhone-size viewports, without sending real emails or creating live accounts. Real email delivery, production hosting and verification links still require a separate test.
