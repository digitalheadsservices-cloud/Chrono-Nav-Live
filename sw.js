// Chrono·Nav service worker: works offline after the first visit.
const CACHE = 'chrono-nav-v18';
const SHELL = [
  './', './index.html', './manifest.webmanifest',
  './icons/icon.svg', './icons/icon-192.png', './icons/icon-512.png',
  './icons/maskable-512.png', './icons/apple-touch-icon.png', './icons/favicon-32.png',
  './audio/adhan-aaqib-azeez.mp3',
  './privacy.html', './terms.html', './vendor/supabase.js',
];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(SHELL)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', e => {
  e.waitUntil(
    caches.keys()
      .then(keys => Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  // Software downloads go straight to the network and are never stored.
  if (url.pathname.includes('/downloads/')) return;

  // The page itself: try the network first so updates arrive, fall back to the cached copy offline.
  if (req.mode === 'navigate') {
    e.respondWith(
      fetch(req)
        .then(res => {
          if (res.ok && (res.headers.get('content-type') || '').includes('text/html')) {
            // the app itself is stored as index.html; other pages (privacy, terms) under their own address
            const isApp = /\/(index\.html)?$/.test(url.pathname);
            const copy = res.clone(); caches.open(CACHE).then(c => c.put(isApp ? './index.html' : req, copy));
          }
          return res;
        })
        .catch(() => caches.match(req, { ignoreSearch:true }).then(r => r || caches.match('./index.html')))
    );
    return;
  }

  // Google Fonts: serve from cache, refresh in the background.
  if (url.hostname === 'fonts.googleapis.com' || url.hostname === 'fonts.gstatic.com') {
    e.respondWith(
      caches.open(CACHE).then(async c => {
        const hit = await c.match(req);
        const net = fetch(req).then(res => { c.put(req, res.clone()); return res; }).catch(() => hit);
        return hit || net;
      })
    );
    return;
  }

  // Everything else from this site: cache first.
  if (url.origin === self.location.origin) {
    e.respondWith(
      caches.match(req, { ignoreSearch: true }).then(hit => hit || fetch(req).then(res => {
        // Only whole, successful responses are stored (audio players ask for partial ranges).
        if (res.status === 200) { const copy = res.clone(); caches.open(CACHE).then(c => c.put(req, copy)).catch(() => {}); }
        return res;
      }))
    );
  }
});
