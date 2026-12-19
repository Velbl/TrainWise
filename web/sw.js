// Makes TrainWise open without a connection.
//
// tool/build_web.dart fills in VERSION and FILES after `flutter build web`.
// In `flutter run` they stay empty and this worker does nothing.
//
// FinWise lives on the same origin, so only caches with our prefix are
// touched, and only requests inside our own folder are answered.
'use strict';

const VERSION = '';
const FILES = [];

const PREFIX = 'trainwise-';
const CACHE = PREFIX + VERSION;
const SCOPE = new URL(self.registration.scope);

// All or nothing: if one file fails, the old version stays in charge.
self.addEventListener('install', (event) => {
  if (!VERSION) return;
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE);
    await cache.addAll(
      FILES.map((f) => new Request(new URL(f, SCOPE), { cache: 'reload' })));
  })());
});

// No skipWaiting: a new version takes over only once the app is closed, so a
// running workout never gets files of two versions.
self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const name of await caches.keys()) {
      if (name.startsWith(PREFIX) && name !== CACHE) await caches.delete(name);
    }
    // The first visit is served offline-ready without a reload.
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  const url = new URL(request.url);
  if (!VERSION || request.method !== 'GET') return;
  if (url.origin !== SCOPE.origin || !url.pathname.startsWith(SCOPE.pathname)) {
    return;
  }
  event.respondWith((async () => {
    const cache = await caches.open(CACHE);
    const isApp = request.mode === 'navigate' &&
      (url.pathname === SCOPE.pathname ||
        url.pathname === SCOPE.pathname + 'index.html');
    const hit = await cache.match(
      isApp ? new URL('index.html', SCOPE) : request, { ignoreSearch: true });
    return hit || fetch(request);
  })());
});
