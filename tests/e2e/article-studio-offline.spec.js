// SB-640 (TC-SB640-1..4): Article Studio runs the vendored, pinned supabase-js and is read only offline.
//
// The page now loads ./vendor/supabase-js-2.112.3.umd.js from the same origin, so this suite runs the
// exact file that ships (served by the test web server, not substituted by a route). Any request to
// cdn.jsdelivr.net is recorded and aborted, and must not happen.
//
// The offline cold start test allows the service worker (playwright.config.js blocks it for every other
// spec): a first online visit installs the worker and its shell, then the context goes offline and the
// page is reloaded. Routes are on the context so that requests the worker makes are stubbed too.
const { test, expect } = require('@playwright/test');
const fs = require('fs');
const path = require('path');
const { SESSION } = require('./stub');

const UMD = require.resolve('@supabase/supabase-js/dist/umd/supabase.js');
const VENDORED = path.join(__dirname, '..', '..', 'article-studio', 'vendor', 'supabase-js-2.112.3.umd.js');
const CORS = { 'access-control-allow-origin': '*', 'access-control-allow-headers': '*', 'access-control-allow-methods': 'GET,POST,PATCH,DELETE,OPTIONS' };
const A1 = '11111111-1111-4111-8111-111111111111';
const A2 = '22222222-2222-4222-8222-222222222222';
const now = '2026-12-05T12:00:00Z';

function seed() {
  return {
    articles: [
      { id: A1, title: 'Draft With Text', hook: 'A hook.', status: 'draft', pillar: 'AI in Enterprise', engagement_score: 4, updated_at: now, body_md: '# Heading\n\nBody text.', word_count: 3, feedback_history: [{ at: now, action: 'created', note: 'seed' }], editorial_feedback: '' },
      { id: A2, title: 'In Trash', hook: 'Gone soon.', status: 'trashed', pillar: 'AI in Enterprise', engagement_score: 5, updated_at: now, body_md: '', feedback_history: [], editorial_feedback: '' },
    ],
    image_assets: [{ id: 'c1', status: 'candidate', article_id: A1, public_url: 'https://example.test/c1.png', storage_path: 'x/c1.png', storage_bucket: 'project-assets', description: 'c1', sort_order: 0, updated_at: now }],
    image_requests: [],
  };
}

// target: page or context. Returns the recorded REST writes and CDN hits, and goOffline(context, bool).
//
// Offline is modelled in the stub as well as in the browser. A route's fulfil() answers before Chromium's
// network emulation, so context.setOffline(true) alone does not stop a routed /rest/v1 call from getting a 200.
// CI's Chromium (run 47572923314) also reported navigator.onLine === true to the first script of a page that
// the service worker served after an offline reload; the page then loaded articles from the stub while
// "offline", which a real offline network would have refused. While offline, these routes now fail the request
// the way the network would (net::ERR_INTERNET_DISCONNECTED).
async function install(target) {
  const db = seed();
  const rec = { writes: [], cdn: [], offline: false, refused: [] };
  const down = (r) => { rec.refused.push(r.request().url()); return r.abort('internetdisconnected'); };
  rec.goOffline = async (context, off) => { rec.offline = off; await context.setOffline(off); };
  const json = (r, body, status = 200) => r.fulfill({ status, headers: CORS, contentType: 'application/json', body: JSON.stringify(body) });
  await target.route('**/cdn.jsdelivr.net/**', (r) => { rec.cdn.push(r.request().url()); return r.abort('blockedbyclient'); });
  await target.route('https://example.test/**', (r) => r.fulfill({ status: 200, contentType: 'image/png', body: Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==', 'base64') }));
  await target.route('**/fonts.googleapis.com/**', (r) => r.fulfill({ status: 200, contentType: 'text/css', body: '' }));
  await target.route('**/auth/v1/**', (r) => {
    if (rec.offline) return down(r);
    if (r.request().method() === 'OPTIONS') return r.fulfill({ status: 204, headers: CORS });
    const u = r.request().url();
    return json(r, u.includes('/token') ? SESSION : u.includes('/user') ? SESSION.user : {});
  });
  await target.route('**/rest/v1/**', (r) => {
    if (rec.offline) return down(r);
    const req = r.request();
    if (req.method() === 'OPTIONS') return r.fulfill({ status: 204, headers: CORS });
    const u = new URL(req.url());
    const table = u.pathname.split('/rest/v1/')[1];
    const rows = db[table] || [];
    if (req.method() !== 'GET') { rec.writes.push({ method: req.method(), table }); return json(r, []); }
    let out = rows;
    for (const [k, v] of u.searchParams) {
      if (v.startsWith('eq.')) out = out.filter((x) => String(x[k]) === v.slice(3));
      else if (v.startsWith('in.(')) { const s = v.slice(4, -1).split(','); out = out.filter((x) => s.includes(String(x[k]))); }
    }
    return json(r, out);
  });
  return { db, rec };
}

async function signIn(page) {
  await page.goto('/article-studio/index.html');
  await page.fill('#email', 'qa-fixture@supabrain.test');
  await page.fill('#password', 'x');
  await page.click('text=Enter Studio');
  await expect(page.locator('#list .card').first()).toBeVisible();
}

test.use({ viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true });

test.describe('SB-640 Article Studio vendored supabase-js and offline @sb640', () => {
  test('TC-SB640-1 the shipped vendored file is the pinned release and no CDN request is made', async ({ page }) => {
    expect(fs.readFileSync(VENDORED).equals(fs.readFileSync(UMD))).toBe(true);
    expect(require('@supabase/supabase-js/package.json').version).toBe('2.112.3');
    const { rec } = await install(page);
    const scripts = [];
    page.on('request', (r) => { if (r.resourceType() === 'script') scripts.push(new URL(r.url()).pathname); });
    await signIn(page);
    expect(rec.cdn).toEqual([]);
    expect(scripts).toContain('/article-studio/vendor/supabase-js-2.112.3.umd.js');
    expect(await page.evaluate(() => typeof window.supabase.createClient)).toBe('function');
  });

  test('TC-SB640-3/4 offline disables every write control and says so; online restores them without a reload', async ({ page, context }) => {
    const { rec } = await install(page);
    await signIn(page);
    await page.evaluate(() => { window.__sameDoc = 1; });
    await page.locator('#list .card', { hasText: 'Draft With Text' }).tap();
    await expect(page.locator('#sheet.open')).toBeVisible();
    await expect(page.locator('#imgZone .gallery .imgcard')).toHaveCount(1);

    await rec.goOffline(context, true);
    await expect(page.locator('#offline')).toBeVisible();
    await expect(page.locator('#offline')).toHaveText('Offline — read only, changes are disabled');
    const sheetWrites = page.locator('#sheet [data-act="approveForWriting"], #sheet [data-act="sendRevision"], #sheet [data-act="trash"], #sheet [data-act="saveBody"], #sheet [data-act="acceptImage"], #sheet [data-act="saveImage"], #sheet [data-act="rejectImage"], #sheet [data-act="requestNewImages"]');
    await expect(sheetWrites).toHaveCount(8);
    for (const b of await sheetWrites.all()) {
      await expect(b).toBeDisabled();
      await expect(b).toHaveAttribute('title', 'Offline');
    }
    // Reads stay enabled: Read/Edit toggle, Use saved, Back.
    await expect(page.locator('#segEdit')).toBeEnabled();
    await expect(page.locator('#imgZone [data-act="openLibraryPicker"]')).toBeEnabled();
    await page.locator('#sheet .shead button').tap();
    // Create Draft (rendered at load) and Empty Trash (rendered after going offline) are disabled too.
    await page.locator('header.top button[title="New Article"]').tap();
    await expect(page.locator('#createBtn')).toBeDisabled();
    await page.locator('#newSheet .sactions .btn-ghost').tap();
    await page.locator('#tabs .tab', { hasText: 'Trash' }).tap();
    await expect(page.locator('#emptyTrashBtn')).toBeDisabled();
    await expect(page.locator('#emptyTrashBtn')).toHaveAttribute('title', 'Offline');
    await page.evaluate(() => Promise.all([createArticle(), emptyTrash()]));
    await expect(page.locator('#toast')).toHaveText('Offline — changes are disabled');
    // Calendar and Library tabs are reads.
    await expect(page.locator('#n-cal')).toBeEnabled();
    await expect(page.locator('#n-lib')).toBeEnabled();
    expect(rec.writes).toEqual([]);

    await rec.goOffline(context, false);
    await expect(page.locator('#offline')).toBeHidden();
    await expect(page.locator('#emptyTrashBtn')).toBeEnabled();
    expect(await page.evaluate(() => window.__sameDoc)).toBe(1);
    await page.locator('#tabs .tab', { hasText: 'Draft' }).first().tap();
    await page.locator('#list .card', { hasText: 'Draft With Text' }).tap();
    await expect(page.locator('#sheet [data-act="trash"]')).toBeEnabled();
    await expect(page.locator('#sheet [data-act="trash"]')).not.toHaveAttribute('title', 'Offline');
  });

  test('TC-SB640-3 a button disabled for its own reason stays disabled when the network returns', async ({ page, context }) => {
    const { db, rec } = await install(page);
    db.image_requests.push({ id: 'r1', article_id: A1, status: 'pending', created_at: now });
    await signIn(page);
    await page.locator('#list .card', { hasText: 'Draft With Text' }).tap();
    await expect(page.locator('#reqBtn')).toBeDisabled();
    await rec.goOffline(context, true);
    await expect(page.locator('#offline')).toBeVisible();
    await rec.goOffline(context, false);
    await expect(page.locator('#offline')).toBeHidden();
    await expect(page.locator('#reqBtn')).toBeDisabled();
    await expect(page.locator('#reqBtn')).toContainText('Set requested');
  });

  test('TC-SB640-4 the sign-in screen says offline while offline and clears when back', async ({ page, context }) => {
    const { rec } = await install(page);
    await page.goto('/article-studio/index.html');
    await expect(page.locator('#login')).toBeVisible();
    await rec.goOffline(context, true);
    await expect(page.locator('#loginErr')).toHaveText('Offline — connect to sign in');
    await page.click('text=Enter Studio');
    await expect(page.locator('#loginErr')).toHaveText('Offline — connect to sign in');
    await rec.goOffline(context, false);
    await expect(page.locator('#loginErr')).toHaveText('');
    await page.fill('#email', 'qa-fixture@supabrain.test');
    await page.fill('#password', 'x');
    await page.click('text=Enter Studio');
    await expect(page.locator('#list .card').first()).toBeVisible();
  });

  test.describe('offline cold start', () => {
    test.use({ serviceWorkers: 'allow' });

    test('TC-SB640-2 after one online visit, an offline cold start reaches the app with the library loaded', async ({ page, context }) => {
      const errors = [];
      page.on('pageerror', (e) => errors.push(String(e)));
      const { rec } = await install(context);
      await signIn(page);
      // The worker installs its shell (including the vendored library) and takes control.
      await page.evaluate(async () => { await navigator.serviceWorker.ready; });
      const cached = await page.evaluate(async () => {
        const keys = await caches.keys();
        const c = await caches.open(keys.find((k) => k.startsWith('article-studio-v')));
        return (await c.keys()).map((r) => new URL(r.url).pathname);
      });
      expect(cached).toContain('/article-studio/vendor/supabase-js-2.112.3.umd.js');

      // Cold start: close the app and open it in a new tab while offline. CI's Chromium (runs 47573602551 and
      // 47574103695) reports navigator.onLine === true, with no offline event, in a document the service worker
      // serves under emulated offline, so this test does not rely on navigator.onLine: the requests fail as they
      // would offline, and the app treats a network failure as offline (NET_DOWN). The navigator.onLine path is
      // covered without a service worker by TC-SB640-3/4 and the sign-in test below.
      await rec.goOffline(context, true);
      await page.close();
      const cold = async () => {
        const p = await context.newPage();
        p.on('pageerror', (e) => errors.push(String(e)));
        await p.goto('/article-studio/index.html');
        return p;
      };
      const app = await cold();
      expect(await app.evaluate(() => typeof window.supabase)).toBe('object');
      // The stored session opens the app; nothing is loaded, and the banner says so.
      await expect(app.locator('#app')).toBeVisible();
      await expect(app.locator('#offline')).toBeVisible();
      await expect(app.locator('#offline')).toHaveText('Offline — connect to load articles');
      await expect(app.locator('#list .card')).toHaveCount(0);
      expect(await app.evaluate(() => LOADED)).toBe(false);
      expect(rec.cdn).toEqual([]);

      // Signed out: the cold start reaches the sign-in screen and says why it cannot sign in.
      await app.evaluate(() => { for (const k of Object.keys(localStorage)) if (k.startsWith('sb-')) localStorage.removeItem(k); });
      await app.close();
      const login = await cold();
      await expect(login.locator('#login')).toBeVisible();
      // Tapping Enter Studio offline says why it cannot sign in, never a raw fetch error.
      await login.fill('#email', 'qa-fixture@supabrain.test');
      await login.fill('#password', 'x');
      await login.click('text=Enter Studio');
      await expect(login.locator('#loginErr')).toHaveText('Offline — connect to sign in');
      expect(errors.filter((e) => /supabase is not defined|createClient/.test(e))).toEqual([]);

      // Back online, the same tab signs in and loads without a reload.
      await rec.goOffline(context, false);
      await login.click('text=Enter Studio');
      await expect(login.locator('#list .card').first()).toBeVisible();
      await expect(login.locator('#offline')).toBeHidden();
      await expect(login.locator('#loginErr')).toHaveText('');
    });
  });
});
