const CACHE_NAME = 'azie-avc-v1.5.2';
const ASSETS = [
  './seal-meta.json',
  './stamp.png',
  './assets/founder.png',
  './assets/official_seal.jpg',
  './assets/promo_students_ai.jpg',
  './logo.jpg',
  './',
  './index.html',
  './sw.js',
  './manifest.webmanifest',
  
  
  './icon.svg'




];

self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(ASSETS))
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(keys.filter((k) => k !== CACHE_NAME).map((k) => caches.delete(k)))
    ).then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (event) => {
  event.respondWith(
    caches.match(event.request).then((cached) => cached || fetch(event.request))
  );
});
