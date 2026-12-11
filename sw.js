/**
 * DOM ARTIGIANO - Service Worker
 * Cache策略: Stale-While-Revalidate para imagens, Network-First para HTML/CSS/JS
 */
const CACHE_NAME = 'domartigiano-v1';
const IMAGE_CACHE = 'domartigiano-images-v1';
const STATIC_CACHE = 'domartigiano-static-v1';

// Assets estáticos para cache imediato
const STATIC_ASSETS = [
  '/',
  '/index.html',
  '/styles.css',
  '/script.js',
  '/assets/favicon.svg',
];

// Imagens críticas para pré-cache (primeiras 10 do showroom)
const CRITICAL_IMAGES = [
  '/assets/img/showroom-01.jpg',
  '/assets/img/showroom-02.jpg',
  '/assets/img/showroom-03.jpg',
  '/assets/img/showroom-04.jpg',
  '/assets/img/showroom-05.jpg',
  '/assets/img/showroom-06.jpg',
  '/assets/img/showroom-07.jpg',
  '/assets/img/showroom-08.jpg',
  '/assets/img/showroom-09.jpg',
  '/assets/img/showroom-10.jpg',
];

// Install: cache estático + imagens críticas
self.addEventListener('install', (event) => {
  event.waitUntil(
    Promise.all([
      caches.open(STATIC_CACHE).then((cache) => cache.addAll(STATIC_ASSETS)),
      caches.open(IMAGE_CACHE).then((cache) => cache.addAll(CRITICAL_IMAGES)),
    ]).then(() => self.skipWaiting())
  );
});

// Activate: limpar caches antigos
self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) => {
      return Promise.all(
        keys
          .filter((key) => ![CACHE_NAME, IMAGE_CACHE, STATIC_CACHE].includes(key))
          .map((key) => caches.delete(key))
      );
    }).then(() => self.clients.claim())
  );
});

// Fetch: estratégias por tipo de recurso
self.addEventListener('fetch', (event) => {
  const { request } = event;
  const url = new URL(request.url);

  // Apenas mesmo origen
  if (url.origin !== location.origin) return;

  // HTML: Network-First (sempre fresco)
  if (request.mode === 'navigate' || request.headers.get('accept')?.includes('text/html')) {
    event.respondWith(networkFirst(request, STATIC_CACHE));
    return;
  }

  // CSS/JS: Stale-While-Revalidate
  if (request.destination === 'style' || request.destination === 'script') {
    event.respondWith(staleWhileRevalidate(request, STATIC_CACHE));
    return;
  }

  // Imagens: Cache-First com fallback de rede + cache automático
  if (request.destination === 'image') {
    event.respondWith(cacheFirstThenNetwork(request, IMAGE_CACHE));
    return;
  }

  // Fontes: Cache-First (longa validade)
  if (request.destination === 'font') {
    event.respondWith(cacheFirst(request, STATIC_CACHE));
    return;
  }

  // Demais: Network-First
  event.respondWith(networkFirst(request, CACHE_NAME));
});

// --- Estratégias de cache ---

// Cache-First: serve do cache, se não tem vai na rede e salva
async function cacheFirst(request, cacheName) {
  const cache = await caches.open(cacheName);
  const cached = await cache.match(request);
  if (cached) return cached;

  try {
    const response = await fetch(request);
    if (response.ok) cache.put(request, response.clone());
    return response;
  } catch {
    return new Response('Offline', { status: 503 });
  }
}

// Cache-First then Network: serve do cache imediatamente, atualiza em background
async function cacheFirstThenNetwork(request, cacheName) {
  const cache = await caches.open(cacheName);
  const cached = await cache.match(request);

  const networkFetch = fetch(request).then((response) => {
    if (response.ok) cache.put(request, response.clone());
    return response;
  }).catch(() => cached);

  return cached || networkFetch;
}

// Stale-While-Revalidate: serve do cache, atualiza em background
async function staleWhileRevalidate(request, cacheName) {
  const cache = await caches.open(cacheName);
  const cached = await cache.match(request);

  const networkFetch = fetch(request).then((response) => {
    if (response.ok) cache.put(request, response.clone());
    return response;
  }).catch(() => cached);

  return cached || networkFetch;
}

// Network-First: tenta rede, cai no cache se falhar
async function networkFirst(request, cacheName) {
  const cache = await caches.open(cacheName);

  try {
    const response = await fetch(request);
    if (response.ok) cache.put(request, response.clone());
    return response;
  } catch {
    const cached = await cache.match(request);
    return cached || new Response('Offline', { status: 503 });
  }
}

// Mensagem para limpar cache (útil para deploy)
self.addEventListener('message', (event) => {
  if (event.data === 'skipWaiting') self.skipWaiting();
  if (event.data === 'clearCache') {
    caches.keys().then((keys) => keys.forEach((key) => caches.delete(key)));
  }
});