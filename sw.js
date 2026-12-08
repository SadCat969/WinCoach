```javascript
/* WinCoach PC — Service Worker v1.22 */

const CACHE_NAME = 'wincoach-static-v1.22';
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

    await Promise.all(
      keys
        .filter(key => key.startsWith('wincoach-') && key !== CACHE_NAME)
        .map(key => caches.delete(key))
    );

    await self.clients.claim();
  })());
});

self.addEventListener('fetch', event => {
  const request = event.request;
  const url = new URL(request.url);

  if (url.origin !== self.location.origin || request.method !== 'GET') return;

  // Toujours récupérer les pages HTML sur le réseau.
  if (
    request.mode === 'navigate' ||
    url.pathname.endsWith('/index.html') ||
    url.pathname.endsWith('/')
  ) {
    event.respondWith((async () => {
      const cache = await caches.open(CACHE_NAME);

      try {
        const response = await fetch(request, { cache: 'no-store' });

        if (response.ok) {
          await cache.put('./index.html', response.clone());
        }

        return response;
      } catch {
        return (await cache.match('./index.html')) || Response.error();
      }
    })());

    return;
  }

  // Les ressources JavaScript et CSS sont toujours actualisées.
  const isDynamicAsset = /\.(?:js|css)$/i.test(url.pathname);

  if (isDynamicAsset) {
    event.respondWith(fetch(request, { cache: 'no-store' }));
    return;
  }

  // Cache uniquement les autres ressources statiques.
  const isStaticAsset = /\.(?:webmanifest|svg|png|jpg|jpeg|webp|woff2?)$/i.test(url.pathname);

  if (!isStaticAsset) return;

  event.respondWith((async () => {
    const cache = await caches.open(CACHE_NAME);

    try {
      const response = await fetch(request);

      if (response.ok) {
        await cache.put(request, response.clone());
      }

      return response;
    } catch {
      return (await cache.match(request)) || Response.error();
    }
  })());
});
```
