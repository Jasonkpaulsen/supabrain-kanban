// JARVIS PWA — Service Worker
// SB-184: Fixed references (was kanban-pwa.html)
// SB-185: Safe update flow (skipWaiting only on user acceptance)
// SB-186: Background-sync queue removed, cache purge on logout
// SB-199/200: Domain-aware narrative swap in dashboards
// SB-771: Needs Jason lane + header badge, Approve / Reject / Un-approve through
//         rpc/decide_work_item (SB-770). v12 makes installed iPhone apps take it.
// SB-182, SB-565, SB-616, SB-623 (from PR #10, split under SB-775): config.js and
//         cancel-ui.js join the app shell, and the pages gain the cancelled state,
//         summary-card filters and the automation_status toggle. v13 so returning
//         visitors fetch the new shell instead of the cached v12 one.
// SB-803: uat-signoff-ui.js joins the app shell (Sign off button for test cases of a
//         ticket in review, rpc/signoff_test_case_uat). v14 so installed apps take it.
// SB-817: board search matches the ticket code on all three boards. v15 so installed
//         apps fetch the new pages instead of the cached v14 ones.
// Password recovery: password-reset.js joins the app shell ("Forgot password?" on the
//         sign-in forms, reset-password.html landing page). v16 so installed apps take it.
// SB-874: delegation-toggle-ui.js joins the app shell (JARVIS L3 delegation pill on the
//         header, Jason's login only, rpc/phb_set_jarvis_delegation). v17 so installed apps take it.
// SB-638: Article Studio guarded writes (cache bump per web lane rule). Merged over SB-874's
//         v17, so v18; the shell keeps delegation-toggle-ui.js.
// SB-886: authority-editor-ui.js joins the app shell (Jason-only level and category editor
//         in the edit sheet, one PATCH of authority_level / action_category). v19 so installed apps take it.
// SB-639: Article Studio handler and URL hardening (cache bump per web lane rule). Merged over
//         SB-886's v19, so v20; the shell keeps authority-editor-ui.js and delegation-toggle-ui.js.
// SB-640: Article Studio vendors a pinned supabase-js (cache bump per web lane rule and TC-SB640-5). v21; the
//         shell is unchanged. SB-642 (same PR, Article Studio guards and lean loads) shares this bump.
// SB-886 follow-up: the edit sheet's Project select is filled again, an edit never sends an empty
//         project_id, and a failed Save shows the server's message (jarvis-pwa.html, index.html). v22 so
//         installed apps fetch the fixed pages instead of the cached v21 ones; the shell is unchanged.
// SB-886 rework: the edit sheet's Save is blocked while the Authority level/category selects differ
//         from the stored row, so it can no longer say "Updated" for a level it did not save
//         (authority-editor-ui.js). v23 so installed apps fetch the new module instead of the cached v22
//         one; the shell is unchanged.
// SB-939: a card's due_date is read as an Eastern Time calendar date, so it no longer shows overdue from
//         19:00/20:00 ET the evening before (jarvis-pwa.html, index.html, jarvis-dashboard.html). v24 so
//         installed apps fetch the fixed pages instead of the cached v23 ones; the shell is unchanged.
const CACHE_NAME = 'jarvis-pwa-v24';
const SUPABASE_HOST = 'hzqqvbvhnzmgqivfigej.supabase.co';

// App shell files to precache
const APP_SHELL = [
  './jarvis-pwa.html',
  './config.js',
  './cancel-ui.js',
  './uat-signoff-ui.js',
  './delegation-toggle-ui.js',
  './authority-editor-ui.js',
  './password-reset.js',
  './manifest.json',
  './kanban-icon.svg',
  'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2'
];

// ------------------------------------------------------------------
// Install — cache the app shell, but do NOT auto-skipWaiting
// The client will send SKIP_WAITING when the user accepts the update
// ------------------------------------------------------------------
self.addEventListener('install', (e) => {
  e.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(APP_SHELL))
  );
  // Do NOT call self.skipWaiting() here — wait for user acceptance
});

// ------------------------------------------------------------------
// Activate — clean old caches, then claim clients
// ------------------------------------------------------------------
self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(keys.filter((k) => k !== CACHE_NAME).map((k) => caches.delete(k)))
    ).then(() => self.clients.claim())
  );
});

// ------------------------------------------------------------------
// Fetch — network-first for API, cache-first for shell
// ------------------------------------------------------------------
self.addEventListener('fetch', (e) => {
  const url = new URL(e.request.url);

  // Supabase API calls — network first, fall back to cache
  if (url.hostname === SUPABASE_HOST) {
    // Only cache GET requests (reads)
    if (e.request.method === 'GET') {
      e.respondWith(
        fetch(e.request)
          .then((res) => {
            const clone = res.clone();
            caches.open(CACHE_NAME).then((cache) => cache.put(e.request, clone));
            return res;
          })
          .catch(() => caches.match(e.request))
      );
    }
    // Non-GET API calls: just fetch, don't cache
    return;
  }

  // HTML pages — network first so code updates land immediately
  if (url.pathname.endsWith('.html') || url.pathname.endsWith('/')) {
    e.respondWith(
      fetch(e.request)
        .then((res) => {
          const clone = res.clone();
          caches.open(CACHE_NAME).then((cache) => cache.put(e.request, clone));
          return res;
        })
        .catch(() => caches.match(e.request))
    );
    return;
  }

  // Other app shell & CDN assets — cache first, fall back to network
  e.respondWith(
    caches.match(e.request).then((cached) => {
      if (cached) return cached;
      return fetch(e.request).then((res) => {
        if (res.ok) {
          const clone = res.clone();
          caches.open(CACHE_NAME).then((cache) => cache.put(e.request, clone));
        }
        return res;
      });
    })
  );
});

// ------------------------------------------------------------------
// Message handler — SKIP_WAITING + PURGE_CACHE
// No background-sync queue — removed per SB-186 (governance guardrail)
// ------------------------------------------------------------------
self.addEventListener('message', (e) => {
  // User accepted the update toast — activate the new SW now
  if (e.data && e.data.type === 'SKIP_WAITING') {
    self.skipWaiting();
  }

  // Logout — purge all cached API responses to prevent stale auth data
  if (e.data && e.data.type === 'PURGE_CACHE') {
    caches.open(CACHE_NAME).then((cache) => {
      cache.keys().then((requests) => {
        requests.forEach((req) => {
          const url = new URL(req.url);
          // Delete cached Supabase API responses (authenticated data)
          if (url.hostname === SUPABASE_HOST) {
            cache.delete(req);
          }
        });
      });
    });
  }
});
