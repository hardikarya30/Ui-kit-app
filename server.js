const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');

const ROOT = __dirname;
const PORT = Number(process.env.PORT) || 8080;
const config = require('./assets/auth-config.json');
const projectUrl = new URL(config.url);
if (!/^https:\/\/[a-z0-9-]+\.supabase\.co$/.test(config.url) ||
    !/^sb_publishable_[A-Za-z0-9_-]+$/.test(config.publishableKey)) {
  throw new Error('Invalid public Supabase configuration');
}
const browserBundle = path.join(path.dirname(require.resolve('@supabase/supabase-js')), 'umd', 'supabase.js');
const htmlPath = path.join(ROOT, 'index.html');
const html = fs.readFileSync(htmlPath, 'utf8');
const inlineScripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)];
const hashes = inlineScripts.map(([, content]) => "'sha256-" + crypto.createHash('sha256').update(content).digest('base64') + "'");
const csp = [
  "default-src 'self'",
  "script-src 'self' " + hashes.join(' '),
  "style-src 'self' 'unsafe-inline' https://fonts.googleapis.com",
  "font-src 'self' https://fonts.gstatic.com",
  "img-src 'self' data: blob:",
  "connect-src 'self' " + projectUrl.origin,
  "frame-src https://www.google.com",
  "object-src 'none'",
  "base-uri 'none'",
  "frame-ancestors 'none'",
  "form-action 'self'"
].join('; ');
const mimeTypes = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.webp': 'image/webp',
  '.ico': 'image/x-icon',
  '.codepoints': 'text/plain; charset=utf-8',
};
const rootFiles = new Set(['/index.html', '/favicon.png', '/apple-touch-icon.png']);

function sendJson(response, status, value) {
  response.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
    'X-Content-Type-Options': 'nosniff',
  });
  response.end(JSON.stringify(value));
}

function serveStatic(request, response, pathname) {
  let decodedPath;
  try { decodedPath = decodeURIComponent(pathname); }
  catch { sendJson(response, 400, {error: 'Invalid URL path.'}); return; }
  if (decodedPath === '/') decodedPath = '/index.html';
  const parts = decodedPath.split('/').slice(1);
  if (parts.some(part => !part || part.startsWith('.') || part.includes('\\') || part.includes('\0'))) {
    sendJson(response, 404, {error: 'Not found.'}); return;
  }
  // Only explicitly public files; do not expose source, .git, .env or node_modules.
  if (!rootFiles.has(decodedPath) && !decodedPath.startsWith('/assets/')) {
    sendJson(response, 404, {error: 'Not found.'}); return;
  }
  const filePath = decodedPath === '/assets/supabase.js' ? browserBundle : path.resolve(ROOT, '.' + decodedPath);
  const isHtml = decodedPath === '/index.html';
  fs.stat(filePath, (statError, stat) => {
    if (statError || !stat.isFile()) { sendJson(response, 404, {error:'Not found.'}); return; }
    const headers = {
      'Content-Type': mimeTypes[path.extname(filePath).toLowerCase()] || 'application/octet-stream',
      'Content-Length': stat.size,
      'Cache-Control': isHtml || decodedPath === '/assets/auth-config.json' ? 'no-store' : 'public, max-age=3600',
      'X-Content-Type-Options': 'nosniff',
      'Referrer-Policy': 'no-referrer',
    };
    if (isHtml) headers['Content-Security-Policy'] = csp;
    response.writeHead(200, headers);
    if (request.method === 'HEAD') { response.end(); return; }
    fs.createReadStream(filePath).pipe(response);
  });
}

const server = http.createServer((request, response) => {
  let pathname;
  try { pathname = new URL(request.url, 'http://localhost').pathname; }
  catch { sendJson(response, 400, {error: 'Invalid request URL.'}); return; }
  if (request.method !== 'GET' && request.method !== 'HEAD') {
    response.writeHead(405, {Allow:'GET, HEAD'}); response.end('Method not allowed'); return;
  }
  serveStatic(request, response, pathname);
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`Design System Studio listening on 0.0.0.0:${PORT}`);
});
