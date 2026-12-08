// Article Studio service worker — app-shell cache, network-first for data.
// LCE-021 (#14): v3 for mobile image curation.
// SB-182: config.js enters the shell. SB-631: the removal fix in index.html.
// SB-633/SB-635: library-safe removals and purge logging.
// SB-632 port of ae45367 onto main: v6, above both main's v3 and the branch's v5.
// SB-638: v7, guarded article writes (no lost updates).
// SB-639: v8, row ids out of inline handlers (data-act dispatch), https-only image URLs.
// SB-640: v9, the vendored supabase-js (pinned 2.112.3) joins the shell, so an offline cold start after one
// online visit has the library and reaches the sign-in or board screen instead of a blank page.
// SB-642: shares the v9 bump (same PR): in-flight guards, stars() clamp, lean list load, library paged at 24.
// SB-637/SB-641: v10, approval through Approve & schedule (server-stamped) and Eastern Time scheduling.
const CACHE = 'article-studio-v10';
const SHELL = ['./', './index.html', './config.js', './manifest.webmanifest', './icon.svg', './vendor/supabase-js-2.112.3.umd.js'];

self.addEventListener('install', (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(SHELL)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (e) => {
  const url = new URL(e.request.url);
  if (url.hostname.endsWith('supabase.co')) return;
  if (e.request.mode === 'navigate') {
    e.respondWith(fetch(e.request).catch(() => caches.match('./index.html')));
    return;
  }
  e.respondWith(caches.match(e.request).then((r) => r || fetch(e.request)));
});
