// Proves, on the real web build in real Chrome, that
//  1. a saved record survives killing the browser right after the save,
//  2. the app opens with the server gone and the record is there,
//  3. an update takes over without losing records or FinWise's caches.
//
//   dart run tool/build_web.dart
//   cd tool/e2e && npm ci && node offline_test.js
//
// OLD_WEB is the folder of an earlier build to update from, to prove that a
// database migration keeps the records. CHROME sets the browser's path. Serves build/web under /TrainWise/ without
// special headers, like GitHub Pages.
'use strict';
const puppeteer = require('puppeteer-core');
const http = require('http');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { execFileSync } = require('child_process');

const CHROME = process.env.CHROME ||
  (process.platform === 'win32'
    ? 'C:/Program Files/Google/Chrome/Application/chrome.exe'
    : '/usr/bin/google-chrome');
const SOURCE = path.join(__dirname, '../../build/web');
const OLD = process.env.OLD_WEB;
const ROUNDS = 5;
const TYPES = {
  '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json',
  '.wasm': 'application/wasm', '.png': 'image/png',
};
const temp = fs.mkdtempSync(path.join(os.tmpdir(), 'trainwise-e2e-'));
const root = path.join(temp, 'web');

let server, port = 0;
let current; // the running browser and page, and its console
const log = [];
const foreign = new Set(); // other sites the app contacted
const start = () => new Promise((done) => {
  server = http.createServer((req, res) => {
    const p = decodeURIComponent(req.url.split('?')[0]);
    if (p === '/FinWise/') {
      res.writeHead(200, { 'content-type': 'text/html' });
      return res.end('<title>FinWise</title>');
    }
    let file = p.startsWith('/TrainWise/') && path.join(root, p.slice(11));
    if (file && p.endsWith('/')) file = path.join(file, 'index.html');
    if (!file || !fs.existsSync(file)) { res.writeHead(404); return res.end(); }
    res.writeHead(200, {
      'content-type': TYPES[path.extname(file)] || 'application/octet-stream',
      'cache-control': 'max-age=600',
    });
    fs.createReadStream(file).pipe(res);
  });
  server.listen(port, '127.0.0.1', () => { port = server.address().port; done(); });
});
const stop = () => new Promise((done) => {
  server.close(done);
  server.closeAllConnections?.();
});

async function until(what, check, ms = 30000) {
  const end = Date.now() + ms;
  for (;;) {
    const value = await check().catch(() => null);
    if (value) return value;
    if (Date.now() > end) throw new Error('Timed out: ' + what);
    await new Promise((r) => setTimeout(r, 50));
  }
}

const texts = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics, flt-semantics *')]
    .map((e) => e.getAttribute('aria-label') || e.textContent).join('\n'));
const tap = (page, label) => until('button ' + label, () => page.evaluate((l) => {
  const hit = [...document.querySelectorAll('flt-semantics')].filter((e) =>
    (e.getAttribute('aria-label') || e.textContent).trim() === l).pop();
  if (!hit) return false;
  (hit.querySelector('[flt-tappable]') || hit).click();
  return true;
}, label));
const count = async (page) => {
  const m = (await texts(page)).match(/Saved test records: (\d+)/);
  return m && Number(m[1]);
};

async function launch(profile, oldAndroid, offline) {
  const browser = await puppeteer.launch({
    executablePath: CHROME, headless: 'new', userDataDir: profile,
    args: ['--lang=en-US', '--no-first-run',
      // No other site resolves: the whole internet is gone, not just ours.
      ...(offline ? ['--host-resolver-rules=MAP * ~NOTFOUND, EXCLUDE 127.0.0.1'] : []),
      ...(process.env.CI ? ['--no-sandbox'] : [])],
  });
  const page = (await browser.pages())[0];
  current = { browser, page };
  log.length = 0;
  page.on('console', (m) => log.push(m.text()));
  page.on('pageerror', (e) => log.push('ERROR ' + e.message));
  page.on('request', (r) => {
    const url = new URL(r.url());
    if (url.protocol.startsWith('http') && url.hostname !== '127.0.0.1') foreign.add(url.hostname);
  });
  // Chrome on Android may have no SharedWorker; drift then stores differently.
  if (oldAndroid) await page.evaluateOnNewDocument(() => { delete window.SharedWorker; });
  await page.goto(`http://127.0.0.1:${port}/TrainWise/`, { waitUntil: 'domcontentloaded' });
  await until('first frame', () => page.evaluate(() => {
    const button = document.querySelector('flt-semantics-placeholder');
    if (button) button.click();
    return !!document.querySelector('flt-semantics');
  }));
  return { browser, page };
}

async function open(profile, oldAndroid, offline = false) {
  const { browser, page } = await launch(profile, oldAndroid, offline);
  await tap(page, 'Settings');
  await tap(page, 'Device check');
  const records = await until('record count', async () => {
    const n = await count(page);
    return n === null ? null : { n };
  });
  return { browser, page, records: records.n };
}

// Like Android killing the app: no chance to finish anything.
function kill(browser) {
  const pid = browser.process().pid;
  if (process.platform === 'win32') {
    execFileSync('taskkill', ['/PID', String(pid), '/T', '/F'], { stdio: 'ignore' });
  } else {
    process.kill(pid, 'SIGKILL');
  }
  return new Promise((r) => setTimeout(r, 1000)); // the profile lock
}

function check(ok, what) {
  console.log((ok ? 'ok    ' : 'FAILED ') + what);
  if (!ok) process.exitCode = 1;
}

const signInFails = async (page) => {
  await tap(page, 'Continue with Google');
  await until('sign-in error', async () =>
    (await texts(page)).includes("Sign-in didn't work"));
};

// A new browser, so Google's script can't come from its cache.
async function googleUnreachable() {
  fs.cpSync(SOURCE, root, { recursive: true });
  await start();
  const { browser, page } =
    await launch(path.join(temp, 'blocked'), false, true);
  await signInFails(page);
  check(true, 'sign-in fails with a message when Google is unreachable');
  await browser.close();
  await stop();
}

async function scenario(name, oldAndroid) {
  console.log(`\n${name}`);
  fs.rmSync(root, { recursive: true, force: true });
  fs.cpSync(OLD || SOURCE, root, { recursive: true });
  const profile = path.join(temp, oldAndroid ? 'android' : 'desktop');
  await start();

  let { browser, page } = await open(profile, oldAndroid);
  await page.evaluate(() => caches.open('finwise-test'));
  await until('offline files', () => page.evaluate(async () =>
    !!(await navigator.serviceWorker.ready).active));
  console.log('      ' + (await texts(page)).match(/Storage: \w+/)[0]);

  const times = [];
  for (let i = 1; i <= ROUNDS; i++) {
    await tap(page, 'Save a test record');
    await until('saved', async () => (await count(page)) === i);
    const ms = (await texts(page)).match(/Saving took (\d+) ms/);
    await kill(browser); // as soon as the app says it is saved
    if (ms) times.push(Number(ms[1]));
    let opened;
    ({ browser, page, records: opened } = await open(profile, oldAndroid));
    check(opened === i, `record ${i} survived a kill (found ${opened})`);
  }
  console.log('      save times in ms: ' + times.join(', '));
  check(times.length > 0 && Math.max(...times) < 100, 'saving takes under 100 ms');

  await kill(browser);
  await stop();
  let records;
  ({ browser, page, records } = await open(profile, oldAndroid, true));
  check(records === ROUNDS, `opens without any internet (${records} records)`);
  await tap(page, 'Save a test record');
  await until('saved offline', async () => (await count(page)) === ROUNDS + 1);
  await kill(browser);
  ({ browser, page, records } = await open(profile, oldAndroid, true));
  check(records === ROUNDS + 1, 'a record saved offline survived a kill');
  await kill(browser);
  ({ browser, page } = await launch(profile, oldAndroid, true));
  await page.setOfflineMode(true); // also tells the app that it is offline
  await signInFails(page);
  check(true, 'signing in offline fails with a message');
  await kill(browser);
  ({ browser, page, records } = await open(profile, oldAndroid));

  // A new version: changed file, changed worker.
  const version = /const VERSION = '(\w+)'/;
  const worker = path.join(root, 'sw.js');
  const old = fs.readFileSync(worker, 'utf8').match(version)[1];
  if (OLD) {
    fs.rmSync(root, { recursive: true, force: true });
    fs.cpSync(SOURCE, root, { recursive: true });
  } else {
    fs.writeFileSync(worker, fs.readFileSync(worker, 'utf8')
      .replace(version, "const VERSION = 'updated'"));
  }
  fs.appendFileSync(path.join(root, 'index.html'), '<!-- updated -->');
  await start();
  const cacheNames = () => page.evaluate(() => caches.keys());
  await page.reload({ waitUntil: 'domcontentloaded' });
  await until('update downloaded', () => page.evaluate(async () =>
    !!(await navigator.serviceWorker.getRegistration()).waiting));
  check((await cacheNames()).includes('trainwise-' + old),
    'the running version keeps its files during an update');
  await browser.close();
  ({ browser, page, records } = await open(profile, oldAndroid));
  await until('update active', async () =>
    !(await cacheNames()).includes('trainwise-' + old));
  check((await page.evaluate(async () => (await fetch('index.html')).text()))
    .includes('updated'), 'the next start runs the new version');
  check(records === ROUNDS + 1, 'records survived the update');
  // The first start after an update may still run the old version.
  await kill(browser);
  ({ browser, page, records } = await open(profile, oldAndroid));
  check(records === ROUNDS + 1, 'and are there in the new version, ' +
    (await texts(page)).match(/Version: (\S+)/)[1]);
  await tap(page, 'Save a test record');
  await until('saved after the update', async () => (await count(page)) === ROUNDS + 2);
  check((await cacheNames()).includes('finwise-test'), 'FinWise caches untouched');
  await browser.close();
  await stop();
}

(async () => {
  try {
    await googleUnreachable();
    await scenario('Chrome with shared workers', false);
    await scenario('Chrome without shared workers (older Android)', true);
    foreign.delete('accounts.google.com'); // requested by the sign-in plugin
    check(foreign.size === 0, 'contacts no site but Google sign-in ' + [...foreign]);
  } catch (e) {
    console.error(e);
    process.exitCode = 1;
    if (current) {
      console.error('Screen:', await texts(current.page).catch(() => '?'));
      console.error('Console:', log.join('\n'));
      await kill(current.browser).catch(() => {});
    }
  }
  try {
    fs.rmSync(temp, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 });
  } catch (e) {
    console.warn('Left behind: ' + temp);
  }
  process.exit();
})();
