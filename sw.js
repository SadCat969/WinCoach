/* WinCoach PC — Service Worker v1.18
 * Les données Supabase ne doivent JAMAIS être mises en cache.
 * Les pages HTML sont servies en priorité depuis le réseau afin que les
 * correctifs soient pris en compte sans vider manuellement le cache.
 */
const CACHE_NAME = 'wincoach-static-v1.18';
const APP_SHELL = ['./', './index.html', './manifest.webmanifest', './icon.svg'];

self.addEventListener('install', event => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE_NAME);
    await cache.addAll(APP_SHELL);
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter(key => key.startsWith('wincoach-') && key !== CACHE_NAME)
      .map(key => caches.delete(key)));
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', event => {
  const request = event.request;
  const url = new URL(request.url);

  // Ne jamais intercepter les appels Supabase, CDN, ni les autres domaines.
  if (url.origin !== self.location.origin || request.method !== 'GET') return;

  // Les pages HTML doivent toujours tenter le réseau en premier.
  if (request.mode === 'navigate' || url.pathname.endsWith('/index.html') || url.pathname.endsWith('/')) {
    event.respondWith((async () => {
      const cache = await caches.open(CACHE_NAME);
      try {
        const response = await fetch(request, { cache: 'no-store' });
        if (response && response.ok) await cache.put('./index.html', response.clone());
        return response;
      } catch (error) {
        return (await cache.match('./index.html')) || Response.error();
      }
    })());
    return;
  }

  // Cache uniquement les ressources statiques locales (jamais les réponses API).
  const isStaticAsset = /\.(?:webmanifest|svg|png|jpg|jpeg|webp|css|js|woff2?)$/i.test(url.pathname);
  if (!isStaticAsset) return;

  event.respondWith((async () => {
    const cache = await caches.open(CACHE_NAME);
    const cached = await cache.match(request);
    if (cached) return cached;
    const response = await fetch(request);
    if (response && response.ok) await cache.put(request, response.clone());
    return response;
  })());
});
