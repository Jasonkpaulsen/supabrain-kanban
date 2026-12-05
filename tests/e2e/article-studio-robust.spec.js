// SB-642 (TC-SB642-1, -2 client half, -3, -5): Article Studio in-flight guards, the duplicate-set toast, the stars()
// clamp, the lean list load (body and history by id on open) and the library paged at 24.
//
// Stubbed backend in the style of article-studio-images.spec.js, with what these checks need on top: it honours
// select, limit/offset, eq/in/match filters, can delay or fail a table's writes, and records every request so
// the tests can count them. The database half of AC2/AC4 (the partial unique index and the CHECK) is the
// Platform Engineer's migration and is checked with SQL, not here.
const { test, expect } = require('@playwright/test');
const { SESSION } = require('./stub');

const CORS = { 'access-control-allow-origin': '*', 'access-control-allow-headers': '*', 'access-control-allow-methods': 'GET,POST,PATCH,DELETE,OPTIONS' };
const PNG = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==', 'base64');
const A1 = '11111111-1111-4111-8111-111111111111';
const A2 = '22222222-2222-4222-8222-222222222222';
const T1 = '33333333-3333-4333-8333-333333333333';
const HIST = [{ at: '2026-12-01T10:00:00Z', action: 'created', note: 'seed history one' }, { at: '2026-12-02T10:00:00Z', action: 'revision requested', note: 'seed history two' }];

function seed() {
  const lib = Array.from({ length: 30 }, (_, k) => ({
    id: `lib-${String(k).padStart(2, '0')}`, status: k % 2 ? 'saved' : 'library', article_id: null, storage_bucket: 'project-assets',
    storage_path: `lce-images/library/${k}.png`, public_url: `https://example.test/lib-${k}.png`, description: `library ${k}`,
    prompt: null, sort_order: 0, updated_at: new Date(Date.UTC(2026, 10, 1, 0, k)).toISOString(),
  }));
  return {
    articles: [
      { id: A1, title: 'Draft With History', hook: 'Hook one.', status: 'draft', pillar: 'AI in Enterprise', engagement_score: 4, updated_at: '2026-12-05T12:00:00Z', body_md: '# Title\n\nSECRET-BODY-MARKER text.', word_count: 3, feedback_history: HIST, editorial_feedback: 'old feedback', revision_count: 1, header_image_prompt: 'a prompt' },
      { id: A2, title: 'Second Draft', hook: 'Hook two.', status: 'draft', pillar: 'AI in Enterprise', engagement_score: 3, updated_at: '2026-12-04T12:00:00Z', body_md: '', word_count: 0, feedback_history: [], editorial_feedback: '' },
      { id: T1, title: 'In Trash', hook: 'Bye.', status: 'trashed', pillar: 'AI in Enterprise', engagement_score: 5, updated_at: '2026-12-03T12:00:00Z', body_md: '', feedback_history: [], editorial_feedback: '' },
    ],
    image_assets: lib,
    image_requests: [],
    lce_deletion_log: [],
  };
}

// opts.delay: { table: ms } for writes; opts.insertError: { table: {status, body} }.
async function install(page, opts = {}) {
  const db = seed();
  const reqs = [];
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  page.on('dialog', (d) => d.accept());
  const json = (r, body, status = 200) => r.fulfill({ status, headers: CORS, contentType: 'application/json', body: JSON.stringify(body) });
  const project = (row, sel) => {
    if (!sel || sel === '*') return row;
    const out = {};
    sel.split(',').forEach((c) => { if (c in row) out[c] = row[c]; });
    return out;
  };
  const match = (u) => (row) => {
    for (const [k, v] of u.searchParams) {
      if (['select', 'order', 'limit', 'offset', 'columns'].includes(k)) continue;
      const val = row[k] == null ? 'null' : String(row[k]);
      const m = /^(not\.)?(eq|in|match)\.(.*)$/.exec(v);
      if (!m) continue;
      const hit = m[2] === 'eq' ? val === m[3]
        : m[2] === 'in' ? m[3].replace(/^\(|\)$/g, '').split(',').map((s) => s.replace(/"/g, '')).includes(val)
          : row[k] != null && new RegExp(m[3]).test(String(row[k]));
      if (m[1] ? hit : !hit) return false;
    }
    return true;
  };
  await page.route('https://example.test/**', (r) => r.fulfill({ status: 200, contentType: 'image/png', body: PNG }));
  await page.route('**/fonts.googleapis.com/**', (r) => r.fulfill({ status: 200, contentType: 'text/css', body: '' }));
  await page.route('**/auth/v1/**', (r) => {
    if (r.request().method() === 'OPTIONS') return r.fulfill({ status: 204, headers: CORS });
    const u = r.request().url();
    return json(r, u.includes('/token') ? SESSION : u.includes('/user') ? SESSION.user : {});
  });
  await page.route('**/rest/v1/**', async (r) => {
    const req = r.request();
    const method = req.method();
    if (method === 'OPTIONS') return r.fulfill({ status: 204, headers: CORS });
    const u = new URL(req.url());
    const table = u.pathname.split('/rest/v1/')[1];
    let body = null;
    try { body = req.postDataJSON(); } catch { /* none */ }
    reqs.push({ method, table, url: req.url(), params: Object.fromEntries(u.searchParams), body });
    const rows = db[table] || [];
    if (method !== 'GET' && opts.delay && opts.delay[table]) await new Promise((res) => setTimeout(res, opts.delay[table]));
    if (method === 'GET') {
      let out = rows.filter(match(u));
      const o = u.searchParams.get('order');
      if (o) {
        const keys = o.split(',').map((x) => x.split('.'));
        out = out.slice().sort((a, b) => {
          for (const [c, d] of keys) { const s = (a[c] > b[c] ? 1 : a[c] < b[c] ? -1 : 0) * (d === 'desc' ? -1 : 1); if (s) return s; }
          return 0;
        });
      }
      const off = Number(u.searchParams.get('offset') || 0);
      const lim = u.searchParams.get('limit');
      out = out.slice(off, lim ? off + Number(lim) : undefined);
      return json(r, out.map((row) => project(row, u.searchParams.get('select'))));
    }
    if (method === 'POST') {
      if (opts.insertError && opts.insertError[table]) return json(r, opts.insertError[table].body, opts.insertError[table].status);
      const list = (Array.isArray(body) ? body : [body]).map((b, k) => ({ id: `new-${reqs.length}-${k}`, created_at: new Date().toISOString(), updated_at: new Date().toISOString(), ...b }));
      rows.push(...list);
      return json(r, list, 201);
    }
    if (method === 'PATCH') {
      const hit = rows.filter(match(u));
      hit.forEach((row) => Object.assign(row, body, { updated_at: new Date().toISOString() }));
      return json(r, hit.map((row) => ({ id: row.id })));
    }
    if (method === 'DELETE') {
      const hit = rows.filter(match(u));
      db[table] = rows.filter((x) => !hit.includes(x));
      return r.fulfill({ status: 204, headers: CORS, body: '' });
    }
    return json(r, []);
  });
  const calls = (method, table, pred = () => true) => reqs.filter((x) => x.method === method && x.table === table && pred(x));
  return { db, reqs, calls, errors };
}

async function signIn(page) {
  await page.goto('/article-studio/index.html');
  await page.fill('#email', 'qa-fixture@supabrain.test');
  await page.fill('#password', 'x');
  await page.click('text=Enter Studio');
  await expect(page.locator('#list .card').first()).toBeVisible();
}
const toast = (page) => page.locator('#toast');

test.use({ viewport: { width: 375, height: 812 }, isMobile: true, hasTouch: true });

test.describe('SB-642 Article Studio guards, clamp and lean loads @sb642', () => {
  test('TC-SB642-1 a double tap on Create Draft sends one insert; the label shows while in flight and is restored', async ({ page }) => {
    const be = await install(page, { delay: { articles: 500 } });
    await signIn(page);
    await page.locator('header.top button[title="New Article"]').tap();
    await page.fill('#newTitle', 'Only Once');
    const btn = page.locator('#createBtn');
    const before = await btn.boundingBox();
    await page.evaluate(() => { createArticle(); createArticle(); });
    await expect(btn).toBeDisabled();
    await expect(btn).toHaveText('Creating…');
    const during = await btn.boundingBox();
    expect(during.height).toBe(before.height);
    expect(during.width).toBe(before.width);
    await expect(toast(page)).toHaveText('Draft created');
    await expect(btn).toBeEnabled();
    await expect(btn).toHaveText('Create Draft');
    expect(be.calls('POST', 'articles')).toHaveLength(1);
    expect(be.db.articles.filter((a) => a.title === 'Only Once')).toHaveLength(1);
  });

  test('TC-SB642-1 an early return (no title) restores Create Draft', async ({ page }) => {
    const be = await install(page);
    await signIn(page);
    await page.locator('header.top button[title="New Article"]').tap();
    await page.locator('#createBtn').tap();
    await expect(toast(page)).toHaveText('Title is required');
    await expect(page.locator('#createBtn')).toBeEnabled();
    await expect(page.locator('#createBtn')).toHaveText('Create Draft');
    expect(be.calls('POST', 'articles')).toHaveLength(0);
  });

  test('TC-SB642-1 a double tap on Empty Trash runs one purge', async ({ page }) => {
    const be = await install(page, { delay: { articles: 500 } });
    await signIn(page);
    await page.locator('#tabs .tab', { hasText: 'Trash' }).tap();
    await page.evaluate(() => { emptyTrash(); emptyTrash(); });
    await expect(page.locator('#emptyTrashBtn')).toHaveText('Emptying…');
    await expect(page.locator('#emptyTrashBtn')).toBeDisabled();
    await expect(toast(page)).toContainText('Purged 1');
    expect(be.calls('GET', 'articles', (x) => x.params.status === 'eq.trashed')).toHaveLength(1);
    expect(be.calls('DELETE', 'articles')).toHaveLength(1);
    expect(be.calls('POST', 'lce_deletion_log')).toHaveLength(1);
  });

  test('TC-SB642-1 a double tap on Request set sends one request', async ({ page }) => {
    const be = await install(page, { delay: { image_requests: 500 } });
    await signIn(page);
    await page.locator('#list .card', { hasText: 'Second Draft' }).tap();
    await expect(page.locator('#reqBtn')).toBeEnabled();
    await page.evaluate((a) => { requestNewImages(a); requestNewImages(a); }, A2);
    await expect(page.locator('#reqBtn')).toBeDisabled();
    await expect(toast(page)).toHaveText('New set requested');
    expect(be.calls('POST', 'image_requests')).toHaveLength(1);
    await expect(page.locator('#reqBtn')).toBeDisabled(); // now waiting for the set
  });

  test('TC-SB642-2 a duplicate pending set (23505) shows "A set is already requested", not the raw error', async ({ page }) => {
    await install(page, { insertError: { image_requests: { status: 409, body: { code: '23505', message: 'duplicate key value violates unique constraint "phb_sb_642_01_imgreq_pending_unique"', details: null, hint: null } } } });
    await signIn(page);
    await page.locator('#list .card', { hasText: 'Second Draft' }).tap();
    await page.locator('#reqBtn').tap();
    await expect(toast(page)).toHaveText('A set is already requested');
    await expect(page.locator('body')).not.toContainText('duplicate key');
  });

  test('TC-SB642-1 a failed request re-enables Request set', async ({ page }) => {
    await install(page, { insertError: { image_requests: { status: 400, body: { code: '42501', message: 'new row violates row-level security policy' } } } });
    await signIn(page);
    await page.locator('#list .card', { hasText: 'Second Draft' }).tap();
    await page.locator('#reqBtn').tap();
    await expect(toast(page)).toContainText('row-level security');
    await expect(page.locator('#reqBtn')).toBeEnabled();
  });

  test('TC-SB642-3 out-of-range and junk scores render without blanking the pipeline', async ({ page }) => {
    const be = await install(page);
    be.db.articles[0].engagement_score = 9;
    be.db.articles[1].engagement_score = -3;
    be.db.articles.push({ id: '44444444-4444-4444-8444-444444444444', title: 'No Score', status: 'draft', engagement_score: null, updated_at: '2026-12-01T00:00:00Z' });
    await signIn(page);
    await expect(page.locator('#list .card')).toHaveCount(3);
    const counts = await page.locator('#list .card .stars').evaluateAll((els) => els.map((e) => {
      const muted = e.querySelector('.muted').textContent.length;
      return [e.textContent.length - muted, muted];
    }));
    expect(counts).toEqual([[5, 0], [0, 5], [0, 5]]);
    expect(be.errors).toEqual([]);
  });

  test('TC-SB642-5 the list load names its columns (no body or history); the sheet fetches them by id', async ({ page }) => {
    const be = await install(page);
    await signIn(page);
    const lists = be.calls('GET', 'articles', (x) => !x.params.id && !x.params.status);
    expect(lists.length).toBeGreaterThanOrEqual(1);
    for (const l of lists) {
      expect(l.params.select).not.toBe('*');
      expect(l.params.select).not.toMatch(/body_md|feedback_history|editorial_feedback/);
    }
    // The page holds no article text before a sheet opens.
    expect(await page.evaluate(() => ARTICLES.some((a) => 'body_md' in a || 'feedback_history' in a))).toBe(false);
    await page.locator('#list .card', { hasText: 'Draft With History' }).tap();
    await expect(page.locator('#bodyRead')).toContainText('SECRET-BODY-MARKER');
    await expect(page.locator('#sheetBody')).toContainText('seed history two');
    const detail = be.calls('GET', 'articles', (x) => x.params.id === `eq.${A1}`);
    expect(detail).toHaveLength(1);
    expect(detail[0].params.select).toMatch(/body_md/);
    expect(detail[0].params.select).toMatch(/feedback_history/);
  });

  test('TC-SB642-5 a write from the sheet extends the full history (nothing lost to the lean list)', async ({ page }) => {
    const be = await install(page);
    await signIn(page);
    await page.locator('#list .card', { hasText: 'Draft With History' }).tap();
    await expect(page.locator('#sheetBody')).toContainText('seed history one');
    await page.locator('#sheet [data-act="trash"]').tap();
    await expect(toast(page)).toHaveText('Moved to trash');
    const p = be.calls('PATCH', 'articles');
    expect(p).toHaveLength(1);
    expect(p[0].params.updated_at).toBe('eq.2026-12-05T12:00:00Z'); // SB-638 guard intact
    expect(p[0].body.feedback_history.map((h) => h.note)).toEqual(['seed history one', 'seed history two', '']);
  });

  test('TC-SB642-5 SB-638 stale guard still reloads and reopens with the lean load', async ({ page }) => {
    const be = await install(page);
    await signIn(page);
    await page.locator('#list .card', { hasText: 'Draft With History' }).tap();
    await expect(page.locator('#sheetBody')).toContainText('seed history one');
    be.db.articles[0].updated_at = '2026-12-05T13:00:00Z'; // changed elsewhere
    await page.locator('#sheet [data-act="trash"]').tap();
    await expect(toast(page)).toContainText('changed elsewhere');
    await expect(page.locator('#sheet.open')).toBeVisible();
    expect(be.db.articles[0].status).toBe('draft');
  });

  test('TC-SB642-5 the Library tab loads 24 at a time with Load more', async ({ page }) => {
    const be = await install(page);
    await signIn(page);
    await page.locator('#n-lib').tap();
    await expect(page.locator('#libGrid .card')).toHaveCount(24);
    const more = page.locator('#libGrid button', { hasText: 'Load more' });
    await expect(more).toBeVisible();
    expect((await more.boundingBox()).height).toBeGreaterThanOrEqual(44);
    await more.tap();
    await expect(page.locator('#libGrid .card')).toHaveCount(30);
    await expect(page.locator('#libGrid button', { hasText: 'Load more' })).toHaveCount(0);
    const pages = be.calls('GET', 'image_assets', (x) => /status/.test(x.url) && !x.params.article_id);
    expect(pages.map((x) => [x.params.offset, x.params.limit])).toEqual([['0', '24'], ['24', '24']]);
    pages.forEach((x) => expect(x.params.select).not.toBe('*'));
    const ids = await page.locator('#libGrid .card img').evaluateAll((els) => els.map((e) => e.getAttribute('src')));
    expect(new Set(ids).size).toBe(30);
    expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(375);
  });

  test('TC-SB642-5 the library picker loads 24 at a time with Load more', async ({ page }) => {
    const be = await install(page);
    await signIn(page);
    await page.locator('#list .card', { hasText: 'Second Draft' }).tap();
    await page.locator('#imgZone button', { hasText: 'Use saved' }).tap();
    await expect(page.locator('#libPick .gallery .imgcard')).toHaveCount(24);
    await page.locator('#libPick button', { hasText: 'Load more' }).tap();
    await expect(page.locator('#libPick .gallery .imgcard')).toHaveCount(30);
    await expect(page.locator('#libPick button', { hasText: 'Load more' })).toHaveCount(0);
    await expect(page.locator('#libPick')).toContainText('30 saved images');
    const pages = be.calls('GET', 'image_assets', (x) => /status/.test(x.url) && !x.params.article_id);
    expect(pages.map((x) => [x.params.offset, x.params.limit])).toEqual([['0', '24'], ['24', '24']]);
  });

  test('TC-SB642-5 fewer than 24 library images: no Load more', async ({ page }) => {
    const be = await install(page);
    be.db.image_assets.splice(5);
    await signIn(page);
    await page.locator('#n-lib').tap();
    await expect(page.locator('#libGrid .card')).toHaveCount(5);
    await expect(page.locator('#libGrid button', { hasText: 'Load more' })).toHaveCount(0);
  });
});
