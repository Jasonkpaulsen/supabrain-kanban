// SB-641 (Eastern Time) and SB-637 (Approve & schedule) UI cases, spec sprint_l3/SB-637-641/spec.md section 11.3.
//
// Stubbed backend in the style of article-studio-robust.spec.js: it honours select and eq/in/match filters, records
// every request, and (opts.trigger) mimics the SB-637 server trigger's text rule (a text change on a scheduled article
// returns it to in_review). Unit cases call the page's own functions with page.evaluate under a device zone set by
// test.use({ timezoneId }); text is compared with whitespace normalised (ICU may emit U+202F before AM/PM).
const { test, expect } = require('@playwright/test');
const { SESSION } = require('./stub');

const CORS = { 'access-control-allow-origin': '*', 'access-control-allow-headers': '*', 'access-control-allow-methods': 'GET,POST,PATCH,DELETE,OPTIONS' };
const R = '44444444-4444-4444-8444-444444444444'; // in_review with text
const S = '55555555-5555-4555-8555-555555555555'; // scheduled with text
const P = '66666666-6666-4666-8666-666666666666'; // published
const D = '77777777-7777-4777-8777-777777777777'; // draft idea
const norm = (s) => String(s).replace(/\s+/g, ' ').trim();

function seed() {
  const base = { pillar: 'AI in Enterprise', engagement_score: 4, word_count: 3, revision_count: 0, feedback_history: [], editorial_feedback: '', approved_by: null, approved_at: null, scheduled_for: null, publish_slot_label: null };
  return {
    articles: [
      { ...base, id: R, title: 'Ready For Review', hook: 'Review me.', status: 'in_review', updated_at: '2026-12-07T12:00:00Z', body_md: 'Reviewed body text.' },
      { ...base, id: S, title: 'Already Scheduled', hook: 'Scheduled.', status: 'scheduled', updated_at: '2026-12-06T12:00:00Z', body_md: 'Scheduled body text.', approved_by: 'qa-fixture@supabrain.test', approved_at: '2026-12-06T12:00:00Z', scheduled_for: '2026-12-17T21:00:00Z', publish_slot_label: 'Wed 4:00 PM ET — peak of the week' },
      { ...base, id: P, title: 'Went Live', hook: 'Live.', status: 'published', updated_at: '2026-12-05T12:00:00Z', body_md: 'Published body text.', approved_by: 'qa-fixture@supabrain.test', approved_at: '2026-12-01T12:00:00Z', scheduled_for: '2026-12-02T15:00:00Z' },
      { ...base, id: D, title: 'An Idea', hook: 'Idea.', status: 'draft', updated_at: '2026-12-04T12:00:00Z', body_md: '', word_count: 0 },
    ],
    image_assets: [],
    image_requests: [],
    lce_deletion_log: [],
  };
}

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
    if (method === 'GET') {
      let out = rows.filter(match(u));
      if (u.searchParams.get('order')) out = out.slice().sort((a, b) => (a.updated_at < b.updated_at ? 1 : -1));
      const lim = u.searchParams.get('limit');
      if (lim) out = out.slice(0, Number(lim));
      return json(r, out.map((row) => project(row, u.searchParams.get('select'))));
    }
    if (method === 'PATCH') {
      const hit = rows.filter(match(u));
      hit.forEach((row) => {
        const wasScheduled = row.status === 'scheduled';
        Object.assign(row, body, { updated_at: new Date().toISOString() });
        if (opts.trigger && wasScheduled && body && 'body_md' in body && (!('status' in body) || body.status === 'scheduled')) {
          Object.assign(row, { status: 'in_review', approved_by: null, approved_at: null, scheduled_for: null });
        }
      });
      return json(r, hit.map((row) => ({ id: row.id })));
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
const open = async (page) => { await page.goto('/article-studio/index.html'); await page.waitForFunction(() => typeof etToUtc === 'function'); };
const toast = (page) => page.locator('#toast');
const WED4 = { dow: 3, h: 16, m: 0 };
const TUE10 = { dow: 2, h: 10, m: 0 };
const iso = (page, fn, ...args) => page.evaluate(([f, a]) => { const r = window[f](...a.map((x) => (typeof x === 'string' && /^\d{4}-\d\d-\d\dT/.test(x) ? new Date(x) : x))); return r ? r.toISOString() : null; }, [fn, args]);

test.use({ viewport: { width: 375, height: 812 }, isMobile: true, hasTouch: true });

test.describe('SB-641 Eastern Time, device in London @sb641', () => {
  test.use({ timezoneId: 'Europe/London' });

  test('TC-SB641-U01 next Wed 4 PM slot is 21:00Z and fmt shows it in ET', async ({ page }) => {
    await install(page);
    await open(page);
    const r = await iso(page, 'nextSlotDate', WED4, '2026-12-08T15:00:00Z');
    expect(r).toBe('2026-12-09T21:00:00.000Z');
    expect(norm(await page.evaluate((x) => fmt(x), r))).toBe('Wed, Dec 9 · 4:00 PM ET');
  });

  test('TC-SB641-U03 DST week of 2027-03-14 (US on EDT, UK still on GMT)', async ({ page }) => {
    await install(page);
    await open(page);
    expect(await iso(page, 'nextSlotDate', TUE10, '2027-03-13T12:00:00Z')).toBe('2027-03-16T14:00:00.000Z');
    expect(await iso(page, 'nextSlotDate', TUE10, '2027-03-06T12:00:00Z')).toBe('2027-03-09T15:00:00.000Z');
    expect(await iso(page, 'nextSlotDate', WED4, '2027-03-13T12:00:00Z')).toBe('2027-03-17T20:00:00.000Z');
  });

  test('TC-SB641-U05 (London) etToUtc: a normal time, the spring-forward gap, the repeated fall-back hour; the gap sends no PATCH', async ({ page }) => {
    const be = await install(page);
    await open(page);
    expect(await page.evaluate(() => etToUtc(2026, 12, 9, 16, 0).toISOString())).toBe('2026-12-09T21:00:00.000Z');
    expect(await page.evaluate(() => etToUtc(2027, 3, 14, 2, 30))).toBeNull();
    expect(await page.evaluate(() => etToUtc(2027, 11, 7, 1, 30).toISOString())).toBe('2027-11-07T05:30:00.000Z');
    await page.evaluate(() => { document.body.insertAdjacentHTML('beforeend', '<input type="datetime-local" id="customDt">'); document.getElementById('customDt').value = '2027-03-14T02:30'; });
    await page.evaluate((id) => customSchedule(id), R);
    await expect(toast(page)).toContainText('does not exist in ET');
    expect(be.calls('PATCH', 'articles')).toHaveLength(0);
  });

  test('TC-SB641-U06 week calendar uses the ET week (Mon 02:00 London = Sun 21:00 ET)', async ({ page }) => {
    await page.clock.setFixedTime(new Date('2026-12-14T02:00:00Z'));
    await install(page);
    await open(page);
    await page.evaluate(() => { ARTICLES = [{ id: 'x', title: 'Wed article', status: 'scheduled', scheduled_for: '2026-12-09T21:00:00Z' }]; renderAgenda(); });
    const days = await page.locator('#agenda .day').evaluateAll((els) => els.map((e) => ({
      dow: e.querySelector('h4').textContent, date: e.querySelector('.date').textContent,
      best: [...e.querySelectorAll('.best')].map((b) => b.textContent.replace(/\s+/g, ' ')),
      ev: [...e.querySelectorAll('.ev')].map((b) => b.textContent.replace(/\s+/g, ' ')),
    })));
    expect(days[0]).toMatchObject({ dow: 'Monday', date: '7' });
    expect(days[2].dow).toBe('Wednesday');
    expect(days[2].ev).toHaveLength(1);
    expect(days[2].ev[0]).toContain('4:00 PM ET');
    expect(days[2].ev[0]).toContain('Wed article');
    expect(days[2].best).toContain('4:00 PM ET peak');
    expect(days.filter((d) => d.ev.length)).toHaveLength(1);
  });

  test('TC-SB641-PW01 Approve & schedule in London picks ET slots and PATCHes once with the ET instant', async ({ page }) => {
    await page.clock.setFixedTime(new Date('2026-12-08T15:00:00Z'));
    const be = await install(page);
    await signIn(page);
    await page.locator('#list .card', { hasText: 'Ready For Review' }).tap();
    const btn = page.locator('#sheetActions button', { hasText: 'Approve & schedule' });
    await expect(btn).toBeVisible();
    await btn.tap();
    await expect(page.locator('#sheetBody h2')).toHaveText('Approve & schedule');
    const sub = norm(await page.locator('#sheetBody p.muted').first().textContent());
    expect(sub).toContain('ET');
    await expect(page.locator('#sheetBody .lbl', { hasText: 'Custom time (ET)' })).toBeVisible();
    const slots = (await page.locator('#sheetBody .slot > div > div:first-child').allTextContents()).map(norm);
    expect(slots[0]).toBe('Tue, Dec 8 · 4:00 PM ET');
    const k = slots.indexOf('Wed, Dec 9 · 4:00 PM ET');
    expect(k).toBeGreaterThan(-1);
    const before = be.calls('PATCH', 'articles').length;
    await page.locator('#sheetBody .slot').nth(k).tap();
    await expect(toast(page)).toHaveText('Approved & scheduled');
    const patches = be.calls('PATCH', 'articles').slice(before);
    expect(patches).toHaveLength(1);
    expect(patches[0].url).toContain('updated_at=eq.');
    expect(patches[0].body).toMatchObject({ status: 'scheduled', scheduled_for: '2026-12-09T21:00:00.000Z', publish_slot_label: 'Wed 4:00 PM ET — peak of the week' });
    expect(patches[0].body).not.toHaveProperty('body_md');
    expect(be.errors).toEqual([]);
  });
});

test.describe('SB-641 Eastern Time, device in Los Angeles @sb641', () => {
  test.use({ timezoneId: 'America/Los_Angeles' });

  test('TC-SB641-U02 same slot is 21:00Z, not the device-local 2026-12-10T00:00Z; tm shows ET', async ({ page }) => {
    await install(page);
    await open(page);
    expect(await iso(page, 'nextSlotDate', WED4, '2026-12-08T15:00:00Z')).toBe('2026-12-09T21:00:00.000Z');
    expect(norm(await page.evaluate(() => tm('2026-12-09T21:00:00Z')))).toBe('4:00 PM ET');
  });

  test('TC-SB641-U04 DST week of 2027-11-07', async ({ page }) => {
    await install(page);
    await open(page);
    expect(await iso(page, 'nextSlotDate', TUE10, '2027-11-06T12:00:00Z')).toBe('2027-11-09T15:00:00.000Z');
    expect(await iso(page, 'nextSlotDate', TUE10, '2027-10-30T12:00:00Z')).toBe('2027-11-02T14:00:00.000Z');
  });

  test('TC-SB641-U05 (Los Angeles) etToUtc is device-zone independent', async ({ page }) => {
    await install(page);
    await open(page);
    expect(await page.evaluate(() => etToUtc(2026, 12, 9, 16, 0).toISOString())).toBe('2026-12-09T21:00:00.000Z');
    expect(await page.evaluate(() => etToUtc(2027, 3, 14, 2, 30))).toBeNull();
    expect(await page.evaluate(() => etToUtc(2027, 11, 7, 1, 30).toISOString())).toBe('2027-11-07T05:30:00.000Z');
  });
});

test.describe('SB-637 Approve & schedule UI @sb637', () => {
  test('TC-SB637-U07 idea approval sends no stamp; in_review shows Approve & schedule only; approve() is gone', async ({ page }) => {
    const be = await install(page);
    await signIn(page);
    expect(await page.evaluate(() => typeof window.approve)).toBe('undefined');
    await page.locator('#list .card', { hasText: 'Ready For Review' }).tap();
    await expect(page.locator('#sheetActions button', { hasText: 'Approve & schedule' })).toBeVisible();
    const labels = (await page.locator('#sheetActions button').allTextContents()).map(norm);
    expect(labels).toContain('✓ Approve & schedule');
    expect(labels.some((l) => /^📅 Schedule$/.test(l) || l === 'Schedule')).toBe(false);
    await page.locator('#sheet .shead button').tap();
    await page.locator('#list .card', { hasText: 'An Idea' }).tap();
    await page.locator('#sheetActions button', { hasText: 'Approve for Writing' }).tap();
    await expect(toast(page)).toHaveText('Approved for writing');
    const p = be.calls('PATCH', 'articles');
    expect(p).toHaveLength(1);
    expect(p[0].body.status).toBe('approved');
    expect(p[0].body).not.toHaveProperty('approved_by');
    expect(p[0].body).not.toHaveProperty('approved_at');
  });

  test('TC-SB637-U08 saveBody on scheduled reports the return to review; published is read only; unsaved text opens no picker', async ({ page }) => {
    const be = await install(page, { trigger: true });
    await signIn(page);
    await page.locator('#list .card', { hasText: 'Already Scheduled' }).tap();
    await expect(page.locator('#segEdit')).toBeVisible();
    await page.evaluate(() => toggleBody('edit'));
    await page.fill('#body', 'Changed after approval.');
    await page.locator('#bodyEdit button', { hasText: 'Save text' }).tap();
    await expect(toast(page)).toContainText('back In Review');
    expect(be.db.articles.find((a) => a.id === S).status).toBe('in_review');

    await page.locator('#sheet .shead button').tap();
    await page.locator('#tabs .tab', { hasText: 'Published' }).tap();
    await page.locator('#list .card', { hasText: 'Went Live' }).tap();
    await expect(page.locator('#bodyLocked')).toHaveText('Published text is read only.');
    await expect(page.locator('#segEdit')).toHaveCount(0);
    await expect(page.locator('#body')).toHaveCount(0);
    await expect(page.locator('#sheetBody button', { hasText: 'Save text' })).toHaveCount(0);

    await page.locator('#sheet .shead button').tap();
    await page.locator('#tabs .tab', { hasText: 'In Review' }).tap();
    await page.locator('#list .card', { hasText: 'Ready For Review' }).tap();
    await expect(page.locator('#segEdit')).toBeVisible();
    await page.evaluate(() => toggleBody('edit'));
    await page.fill('#body', 'Unsaved edit.');
    const n = be.calls('PATCH', 'articles').length;
    await page.locator('#sheetActions button', { hasText: 'Approve & schedule' }).tap();
    await expect(toast(page)).toHaveText('Save or discard your text changes first');
    await expect(page.locator('#sheetTitle')).not.toHaveText('Approve & schedule');
    await expect(page.locator('#sheetBody .slot')).toHaveCount(0);
    expect(be.calls('PATCH', 'articles')).toHaveLength(n);
  });
});
