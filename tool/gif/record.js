// Takes one screenshot per tour page. Usage:
//   NODE_PATH=tool/e2e/node_modules node tool/gif/record.js <build dir> <out dir>
const puppeteer = require('puppeteer-core');
const http = require('http');
const fs = require('fs');
const path = require('path');

const [root, out] = process.argv.slice(2);
fs.mkdirSync(out, { recursive: true });
const types = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png' };
const server = http.createServer((req, res) => {
  const p = path.join(root, decodeURIComponent(req.url.split('?')[0]).replace(/\/$/, '/index.html'));
  fs.readFile(p, (e, d) => {
    if (e) { res.writeHead(404); res.end(); return; }
    res.writeHead(200, { 'Content-Type': types[path.extname(p)] || 'application/octet-stream' });
    res.end(d);
  });
});
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

server.listen(8099, async () => {
  const browser = await puppeteer.launch({ executablePath: '/usr/bin/chromium', headless: 'new', args: ['--no-sandbox'] });
  const page = await browser.newPage();
  await page.setViewport({ width: 390, height: 720, deviceScaleFactor: 1 });
  await page.goto('http://localhost:8099/', { waitUntil: 'networkidle0' });
  await sleep(4000);
  for (let i = 0; i < 5; i++) {
    await page.screenshot({ path: path.join(out, `p${i}.png`) });
    if (i < 4) {
      await page.mouse.click(195, 720 - 16 - 20); // the Next button
      await sleep(900);
    }
  }
  await browser.close();
  server.close();
});
