const { defineConfig } = require('@playwright/test');
const executablePath = process.env.PLAYWRIGHT_CHROMIUM_EXECUTABLE;

module.exports = defineConfig({
  testDir: './tests',
  timeout: 30000,
  expect: { timeout: 10000 },
  reporter: 'list',
  use: { baseURL: 'http://127.0.0.1:8080', browserName: 'chromium', trace: 'retain-on-failure', ...(executablePath ? { launchOptions: { executablePath } } : {}) },
  projects: [
    { name: 'desktop', use: { viewport: { width: 1440, height: 900 } } },
    { name: 'iphone-15-size', use: { viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true, deviceScaleFactor: 3 } },
  ],
  webServer: { command: 'npm start', url: 'http://127.0.0.1:8080', timeout: 30000, reuseExistingServer: false },
});
