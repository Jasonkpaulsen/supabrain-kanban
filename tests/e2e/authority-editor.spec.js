// SB-886 — Jason's level and category editor in the ticket sheet of all three
// boards (jarvis-dashboard.html, jarvis-pwa.html, index.html).
// Marker: sb886-authority-editor.
//
// Transport: the batch-3 write stub, plus authority_action_map answered here and
// a PATCH refusal / category floor emulated here when a case asks for it. Like
// the rest of the stub it is NOT the database: enforce_human_approval (GOV-001 /
// SB-802), enforce_authority_floor and enforce_authority_governance are the
// server's. What these cases prove is the client half: hidden and nothing read
// for a session that is not Jason's, exactly one PATCH of work_items carrying
// only authority_level and/or action_category, the row re-read after a save, the
// refusal shown as the database wrote it, a confirm dialog that opens on "Keep
// as is" so a stray Enter never saves (PR #29, QA cbf6eea9), and a layout that
// fits a 360 and a 390 px phone.
const { test, expect } = require('@playwright/test');
const { installWriteStubs, requestsFor, BASE } = require('./writestub');

const EMAIL = process.env.QA_FIXTURE_EMAIL;
const PASSWORD = process.env.QA_FIXTURE_PASSWORD;

test.use({ serviceWorkers: 'block' });

// The text enforce_human_approval raises for a raise that is not from Jason's login.
const REFUSAL = "GOV-001 (SB-802): ticket AE-001 keeps Jason's approval while its authority level is raised from L3 to L4; " +
  'only Jason raises an approved ticket to L3/L4 (his Kanban login). Nothing was changed. Do not retry: to escalate, move it to ' +
  'awaiting_jason with the new level in the same update, with a decision package (the approver is cleared and Jason decides at the new level).';

// ── Fixture: an approved L3 ticket, an L2 ticket ─────────────────────────────
const proj = BASE.projects[0];
const base = BASE.items.find((i) => i.ticket_code === 'QAA-001');
function mk(id, code, title, extra) {
  return Object.assign({}, base, {
    id, ticket_code: code, title, type: 'task', labels: [], archived: false,
    project_id: proj.id, project_name: proj.name, project_icon: proj.icon, project_domain: proj.domain,
    status: 'todo', authority_level: 3, action_category: 'engineering_execution',
    approval_status: 'approved', approved_by: 'Jason Paulsen',
    needs_jason: false, needs_jason_kind: null, waiting_days: null, aging_breached: false,
    decision_needed: null, sort_order: 70,
  }, extra);
}
const T = {
  approved: mk('00000000-0000-4000-8000-000000000886', 'AE-001', 'Approved L3 ticket to raise to L4'),
  l2: mk('00000000-0000-4000-8000-000000000887', 'AE-002', 'L2 ticket to recategorise',
    { authority_level: 2, action_category: 'process_change', approval_status: 'pending', approved_by: null }),
};
const SEED = Object.assign({}, BASE, { items: BASE.items.concat(Object.values(T)) });
const LIVE_TOTAL = SEED.items.filter((i) => !i.archived).length;
const CATEGORIES = [
  { action_category: 'engineering_execution', default_level: 1 },
  { action_category: 'governance_change', default_level: 4 },
  { action_category: 'process_change', default_level: 2 },
  { action_category: 'research', default_level: 0 },
];

async function installAuthority(page, backend) {
  const st = backend.state;
  const json = (route, body, status = 200) => route.fulfill({
    status, contentType: 'application/json', headers: { 'access-control-allow-origin': '*' }, body: JSON.stringify(body) });
  await page.route('**/rest/v1/authority_action_map**', (route) => {
    const req = route.request();
    st.requests.push({ method: req.method(), url: req.url(), body: null });
    if (req.method() !== 'GET') return json(route, { message: 'stub: authority_action_map is read-only here' }, 405);
    return json(route, CATEGORIES);
  });
  // Registered after the write stub, so it sees work_items first. Anything it does
  // not handle falls through to the write stub (which records it).
  await page.route('**/rest/v1/work_items**', (route) => {
    const req = route.request();
    if (req.method() !== 'PATCH') return route.fallback();
    const body = req.postDataJSON();
    if (st.refusePatch) {
      st.requests.push({ method: 'PATCH', url: req.url(), body });
      return json(route, { code: '42501', message: REFUSAL, details: 'ticket AE-001: authority_level 3 to 4', hint: null }, 403);
    }
    if (st.patch204) {
      // SB-886 rework E2: the PATCH answers 204 (return=minimal). 'keep' leaves the row
      // as it was (the re-read shows the old level); 'apply' stores the body.
      st.requests.push({ method: 'PATCH', url: req.url(), body });
      if (st.patch204 === 'apply') {
        const id = new URL(req.url()).searchParams.get('id').replace(/^eq\./, '');
        Object.assign(st.items.find((i) => i.id === id), body);
      }
      return route.fulfill({ status: 204, body: '' });
    }
    if (st.floor) {
      // enforce_authority_floor: a level below the category default is raised to it.
      st.requests.push({ method: 'PATCH', url: req.url(), body });
      const id = new URL(req.url()).searchParams.get('id').replace(/^eq\./, '');
      const it = st.items.find((i) => i.id === id);
      Object.assign(it, body);
      const f = CATEGORIES.find((c) => c.action_category === it.action_category);
      if (f && it.authority_level < f.default_level) it.authority_level = f.default_level;
      // 'row': answer with the floored row, as PostgREST does under return=representation.
      if (st.floor === 'row') return json(route, [it]);
      return route.fulfill({ status: 204, body: '' });
    }
    return route.fallback();
  });
}

function guard(page) {
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  page.on('dialog', (d) => { errors.push('unexpected dialog: ' + d.message()); d.dismiss(); });
  return errors;
}
function needCreds() {
  if (!EMAIL || !PASSWORD) throw new Error('QA_FIXTURE_EMAIL and QA_FIXTURE_PASSWORD must be set.');
}

async function open(page, file, isJason) {
  needCreds();
  const errors = guard(page);
  const backend = await installWriteStubs(page, SEED, { isJason });
  await installAuthority(page, backend);
  await page.goto('/' + file);
  if (file === 'jarvis-dashboard.html') {
    await page.fill('#login-email', EMAIL);
    await page.fill('#login-password', PASSWORD);
    await page.click('#login-btn');
    await expect(page.locator('#login-overlay')).toHaveClass(/hidden/, { timeout: 20000 });
    await page.click('.g-tab[data-tab="board"]');
    await expect(page.locator('#s-total')).toHaveText(String(LIVE_TOTAL), { timeout: 20000 });
  } else {
    await page.fill('#l-email', EMAIL);
    await page.fill('#l-pass', PASSWORD);
    await page.click('#l-btn');
    await expect(page.locator('#login-overlay')).toBeHidden({ timeout: 20000 });
    await page.waitForFunction(() => Array.isArray(window.items) && window.items.length > 25, null, { timeout: 20000 });
  }
  await page.waitForFunction(() => !!document.getElementById('m-auth'), null, { timeout: 10000 });
  return { backend, errors };
}
const openTicket = (page, id) => page.evaluate((x) => openModal(x), id);
const sec = (page) => page.locator('#m-auth');
const dlg = (page) => page.locator('#ae-dlg-bg');
const patches = (b) => requestsFor(b, 'PATCH', '/rest/v1/work_items');
// Every request that is not a read. rpc/is_jason_session is the board's own login check (a POST that writes nothing).
const writes = (b) => b.state.requests.filter((r) => r.method !== 'GET' && !r.url.includes('/rpc/is_jason_session'));
const rowReads = (b, id) => b.state.requests.filter((r) => r.method === 'GET'
  && r.url.includes('/rest/v1/work_items?id=eq.' + id) && r.url.includes('authority_level'));
const catReads = (b) => requestsFor(b, 'GET', '/rest/v1/authority_action_map');
const lastToast = (page) => page.locator('.toast').last();

async function openJason(page, file, ticket) {
  const r = await open(page, file, true);
  await openTicket(page, ticket.id);
  await expect(sec(page)).toBeVisible();
  await expect(page.locator('#ae-stored')).toContainText('Stored: L' + ticket.authority_level + ' · ' + ticket.action_category);
  return r;
}

for (const file of ['jarvis-dashboard.html', 'jarvis-pwa.html', 'index.html']) {
  test.describe(`@sb886 ${file}`, () => {
    test('TC-SB886-UI-1 not Jason: the section is hidden and nothing is read or written', async ({ page }) => {
      const { backend, errors } = await open(page, file, false);
      await openTicket(page, T.approved.id);
      await expect(sec(page)).toHaveCount(1);
      await expect(sec(page)).toBeHidden();
      await expect(page.locator('#ae-level')).toHaveCount(0);
      await page.waitForTimeout(300);
      expect(catReads(backend)).toHaveLength(0);
      expect(rowReads(backend, T.approved.id)).toHaveLength(0);
      expect(writes(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });

    test('TC-SB886-UI-2 Jason sees the stored level and category and the live categories; nothing is offered until something changes', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.approved);
      await expect(sec(page)).toHaveAttribute('data-sb886', 'authority-editor');
      await expect(page.locator('#ae-level')).toHaveValue('3');
      await expect(page.locator('#ae-cat')).toHaveValue('engineering_execution');
      // engineering_execution's minimum is L1 (SB-886 rework: below-minimum levels are marked and disabled).
      await expect(page.locator('#ae-level option')).toHaveText(['L0 (below the engineering_execution minimum L1)', 'L1', 'L2', 'L3', 'L4']);
      await expect(page.locator('#ae-level option[disabled]')).toHaveCount(1);
      await expect(page.locator('#ae-cat option')).toHaveText(CATEGORIES.map((c) => `${c.action_category} (L${c.default_level})`));
      await expect(page.locator('#ae-change')).toBeDisabled();
      expect(catReads(backend)).toHaveLength(1);
      for (const r of catReads(backend)) expect(r.url).toContain('authority_action_map?select=action_category,default_level&order=action_category');
      expect(rowReads(backend, T.approved.id)).toHaveLength(1);
      expect(writes(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });

    test('TC-SB886-UI-3 raising an approved L3 ticket to L4 is one PATCH carrying only authority_level; the row is re-read', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.approved);
      await page.selectOption('#ae-level', '4');
      await expect(page.locator('#ae-change')).toBeEnabled();
      await page.click('#ae-change');
      await expect(dlg(page)).toBeVisible();
      await expect(page.locator('#ae-h')).toHaveText('Change AE-001?');
      await expect(page.locator('#ae-chg')).toHaveText('Level: L3 → L4');
      await expect(page.locator('#ae-keep')).toBeFocused();
      const before = rowReads(backend, T.approved.id).length;
      await page.click('#ae-go');
      await expect(dlg(page)).toBeHidden();
      await expect(lastToast(page)).toHaveText('AE-001 is L4 · engineering_execution');
      await expect(page.locator('#ae-stored')).toContainText('Stored: L4 · engineering_execution');
      await expect(page.locator('#ae-level')).toHaveValue('4');
      expect(patches(backend)).toHaveLength(1);
      expect(patches(backend)[0].url).toMatch(/\/rest\/v1\/work_items\?id=eq\.00000000-0000-4000-8000-000000000886$/);
      expect(patches(backend)[0].body).toEqual({ authority_level: 4 });
      expect(writes(backend)).toHaveLength(1);
      expect(rowReads(backend, T.approved.id).length).toBeGreaterThan(before);
      expect(backend.state.items.find((i) => i.id === T.approved.id).approval_status).toBe('approved');
      expect(errors).toEqual([]);
    });

    test('TC-SB886-UI-4 level and category together: one PATCH carrying exactly those two fields', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.l2);
      await page.selectOption('#ae-level', '4');
      await page.selectOption('#ae-cat', 'governance_change');
      await page.click('#ae-change');
      await expect(page.locator('#ae-chg')).toHaveText('Level: L2 → L4Category: process_change → governance_change');
      await page.click('#ae-go');
      await expect(page.locator('#ae-stored')).toContainText('Stored: L4 · governance_change');
      expect(patches(backend)).toHaveLength(1);
      expect(Object.keys(patches(backend)[0].body).sort()).toEqual(['action_category', 'authority_level']);
      expect(patches(backend)[0].body).toEqual({ authority_level: 4, action_category: 'governance_change' });
      expect(writes(backend)).toHaveLength(1);
      expect(errors).toEqual([]);
    });

    test('TC-SB886-UI-5 open + Enter → 0 PATCH calls (Keep as is has focus, the ticket stays)', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.approved);
      await page.selectOption('#ae-level', '4');
      await page.click('#ae-change');
      await expect(dlg(page)).toBeVisible();
      await expect(page.locator('#ae-keep')).toBeFocused();
      await page.keyboard.press('Enter');
      await expect(dlg(page)).toBeHidden();
      await page.waitForTimeout(300);   // give a wrongly sent call time to show up
      expect(patches(backend)).toHaveLength(0);
      expect(writes(backend)).toEqual([]);
      expect(backend.state.items.find((i) => i.id === T.approved.id).authority_level).toBe(3);
      await expect(page.locator('#ae-stored')).toContainText('Stored: L3');
      expect(errors).toEqual([]);
    });

    test('TC-SB886-UI-6 Enter in the level or category field → no dialog and 0 PATCH calls', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.approved);
      await page.selectOption('#ae-level', '4');
      await page.focus('#ae-level');
      await page.keyboard.press('Enter');
      await page.selectOption('#ae-cat', 'governance_change');
      await page.focus('#ae-cat');
      await page.keyboard.press('Enter');
      await page.waitForTimeout(300);
      await expect(dlg(page)).toBeHidden();
      expect(patches(backend)).toHaveLength(0);
      expect(writes(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });

    test('TC-SB886-UI-7 Enter while Save itself has focus is an explicit choice: one PATCH', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.approved);
      await page.selectOption('#ae-level', '4');
      await page.click('#ae-change');
      await page.focus('#ae-go');
      await page.keyboard.press('Enter');
      await expect(page.locator('#ae-stored')).toContainText('Stored: L4');
      expect(patches(backend)).toHaveLength(1);
      expect(patches(backend)[0].body).toEqual({ authority_level: 4 });
      expect(writes(backend)).toHaveLength(1);
      expect(errors).toEqual([]);
    });

    test('TC-SB886-UI-8 a server refusal is shown exactly as the database wrote it, and nothing changes', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.approved);
      backend.state.refusePatch = true;
      await page.selectOption('#ae-level', '4');
      await page.click('#ae-change');
      await page.click('#ae-go');
      await expect(page.locator('#ae-err')).toHaveText(REFUSAL);
      await expect(lastToast(page)).toHaveText(REFUSAL);
      await expect(lastToast(page)).toHaveClass(/error/);
      await expect(dlg(page)).toBeVisible();
      await expect(page.locator('#ae-go')).toBeEnabled();
      expect(patches(backend)).toHaveLength(1);
      expect(writes(backend)).toHaveLength(1);
      expect(backend.state.items.find((i) => i.id === T.approved.id).authority_level).toBe(3);
      await page.click('#ae-keep');
      await expect(page.locator('#ae-stored')).toContainText('Stored: L3 · engineering_execution');
      expect(errors).toEqual([]);
    });

    test('TC-SB886-UI-9 Keep as is and Escape close the dialog, call nothing, and leave the sheet open', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.approved);
      await page.selectOption('#ae-level', '4');
      await page.click('#ae-change');
      await page.click('#ae-keep');
      await expect(dlg(page)).toBeHidden();
      await page.click('#ae-change');
      await expect(dlg(page)).toBeVisible();
      await page.keyboard.press('Escape');
      await expect(dlg(page)).toBeHidden();
      await expect(sec(page)).toBeVisible();
      expect(writes(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });

    test('TC-SB886-UI-10 a category with a higher floor: the dialog warns, and the sheet shows what the server stored', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.l2);
      backend.state.floor = true;
      await page.selectOption('#ae-cat', 'governance_change');
      await page.click('#ae-change');
      await expect(page.locator('#ae-chg')).toHaveText('Category: process_change → governance_change');
      await expect(page.locator('#ae-note .ae-floor')).toHaveText('Below the category floor (L4): the server raises it to L4.');
      await page.click('#ae-go');
      await expect(page.locator('#ae-stored')).toContainText('Stored: L4 · governance_change');
      expect(patches(backend)).toHaveLength(1);
      expect(patches(backend)[0].body).toEqual({ action_category: 'governance_change' });
      expect(errors).toEqual([]);
    });
  });
}

// ── Phone layout: the section and the dialog fit a 360 and a 390 px screen ──
for (const width of [360, 390]) {
  for (const file of ['jarvis-pwa.html', 'index.html', 'jarvis-dashboard.html']) {
    test(`@sb886 TC-SB886-UI-M${width} ${file}: the section and the dialog fit ${width}px`, async ({ page }) => {
      await page.setViewportSize({ width, height: 800 });
      const { backend, errors } = await openJason(page, file, T.approved);
      const inside = async (sel) => {
        const b = await page.locator(sel).boundingBox();
        expect(b, sel + ' has a box').not.toBeNull();
        expect(b.x, sel + ' left edge').toBeGreaterThanOrEqual(0);
        expect(b.x + b.width, sel + ' right edge').toBeLessThanOrEqual(width + 0.5);
      };
      for (const sel of ['#m-auth', '#ae-level', '#ae-cat', '#ae-change']) await inside(sel);
      const secFits = await page.evaluate(() => { const s = document.getElementById('m-auth'); return s.scrollWidth <= s.clientWidth; });
      expect(secFits).toBe(true);
      await page.selectOption('#ae-level', '4');
      await page.selectOption('#ae-cat', 'governance_change');
      await page.click('#ae-change');
      await expect(dlg(page)).toBeVisible();
      for (const sel of ['#ae-dlg', '#ae-keep', '#ae-go']) await inside(sel);
      await expect(page.locator('#ae-keep')).toBeInViewport();
      await expect(page.locator('#ae-go')).toBeInViewport();
      const fits = await page.evaluate(() => {
        const d = document.getElementById('ae-dlg');
        const e = document.documentElement;
        return { dialog: d.scrollWidth <= d.clientWidth, page: e.scrollWidth <= e.clientWidth + 1 };
      });
      expect(fits.dialog).toBe(true);
      // The phone boards never scroll sideways. jarvis-dashboard.html is the desktop
      // board and is already wider than a phone before any sheet opens (820px at
      // 390, measured on main 6fc8fc2), so there only the section and the dialog are checked.
      if (file !== 'jarvis-dashboard.html') expect(fits.page).toBe(true);
      // Both buttons are a comfortable tap target (40px or taller).
      for (const sel of ['#ae-keep', '#ae-go']) {
        const b = await page.locator(sel).boundingBox();
        expect(b.height).toBeGreaterThanOrEqual(40);
      }
      await page.click('#ae-keep');
      expect(writes(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });
  }
}

// ── SB-886 rework (Jason 2026-12-06 09:38 ET; Architect 2d2b64cc E1-E3) ─────
// The sheet's Save never sends authority_level or action_category, so while the
// Authority selects differ from the stored row it is blocked: nothing is sent, the
// sheet stays open with its edits, the reason shows in the section and as a toast,
// and focus moves to Change…. Set back to stored, Save is today's Save.
const BOARD = {
  'jarvis-dashboard.html': { save: '#btn-save-modal', title: '#m-title', sheet: '#modal-overlay', open: /active/ },
  'jarvis-pwa.html': { save: '#btn-save', title: '#m-name', sheet: '#modal-bg', open: /open/ },
  'index.html': { save: '#btn-save', title: '#m-name', sheet: '#modal-bg', open: /open/ },
};
const BLOCKED = 'Level/category not saved. Use Change… to save them, or set them back to the stored L3 · engineering_execution. Nothing was saved.';
const sheetCalls = (b, from) => b.state.requests.slice(from)
  .filter((r) => r.url.includes('/rest/v1/work_items') || r.url.includes('/rest/v1/work_item_labels'));

for (const file of ['jarvis-dashboard.html', 'jarvis-pwa.html', 'index.html']) {
  const B = BOARD[file];
  test.describe(`@sb886 rework ${file}`, () => {
    test('TC-SB886-E1 a pending level change blocks Save: 0 requests, the sheet and its edits stay, focus on Change…; set back, Save is today\'s Save', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.approved);
      await page.selectOption('#ae-level', '4');
      await page.fill(B.title, 'Approved L3 ticket, title edited');
      const from = backend.state.requests.length;
      await page.click(B.save);
      await expect(page.locator('#ae-sec-err')).toHaveText(BLOCKED);
      await expect(page.locator('#ae-sec-err')).toBeVisible();
      await expect(page.locator('.toast.error', { hasText: 'Level/category not saved' })).toHaveText(BLOCKED);
      await expect(page.locator('#ae-change')).toBeFocused();
      await expect(page.locator(B.sheet)).toHaveClass(B.open);
      await expect(page.locator(B.title)).toHaveValue('Approved L3 ticket, title edited');
      await expect(page.locator('#ae-level')).toHaveValue('4');
      // Enter and Space on Save itself are the same click: still blocked.
      await page.focus(B.save);
      await page.keyboard.press('Enter');
      await page.focus(B.save);
      await page.keyboard.press('Space');
      await page.waitForTimeout(300);   // give a wrongly sent call time to show up
      expect(sheetCalls(backend, from)).toEqual([]);
      expect(writes(backend)).toEqual([]);
      await expect(page.locator('.toast', { hasText: /^Updated$/ })).toHaveCount(0);
      await expect(page.locator(B.sheet)).toHaveClass(B.open);
      await expect(dlg(page)).toBeHidden();
      // Set back to stored: Save sends exactly today's PATCH and says "Updated".
      await page.selectOption('#ae-level', '3');
      await page.click(B.save);
      await expect(page.locator('.toast', { hasText: /^Updated$/ })).toHaveCount(1);
      expect(patches(backend)).toHaveLength(1);
      const body = patches(backend)[0].body;
      expect(patches(backend)[0].url).toMatch(/\/rest\/v1\/work_items\?id=eq\.00000000-0000-4000-8000-000000000886$/);
      expect(body.title).toBe('Approved L3 ticket, title edited');
      expect(body).not.toHaveProperty('authority_level');
      expect(body).not.toHaveProperty('action_category');
      expect(backend.state.items.find((i) => i.id === T.approved.id).authority_level).toBe(3);
      expect(errors).toEqual([]);
    });

    test('TC-SB886-E1b a pending category change alone also blocks Save', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.approved);
      await page.selectOption('#ae-cat', 'governance_change');
      const from = backend.state.requests.length;
      await page.click(B.save);
      await expect(page.locator('#ae-sec-err')).toHaveText(BLOCKED);
      await expect(page.locator('#ae-change')).toBeFocused();
      await page.waitForTimeout(300);
      expect(sheetCalls(backend, from)).toEqual([]);
      expect(writes(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });

    test('TC-SB886-E2 Change… whose re-read shows the old level: an error toast naming L3, Stored: L3, no success toast', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.approved);
      backend.state.patch204 = 'keep';
      await page.selectOption('#ae-level', '4');
      await page.click('#ae-change');
      await page.click('#ae-go');
      const err = page.locator('.toast.error', { hasText: 'did not change' });
      await expect(err).toHaveCount(1);
      await expect(err).toContainText('L3');
      await expect(page.locator('#ae-stored')).toContainText('Stored: L3 · engineering_execution');
      await expect(page.locator('.toast.success', { hasText: 'AE-001 is' })).toHaveCount(0);
      expect(patches(backend)).toHaveLength(1);
      expect(patches(backend)[0].body).toEqual({ authority_level: 4 });
      expect(writes(backend)).toHaveLength(1);
      expect(errors).toEqual([]);
    });

    test('TC-SB886-E2b Change… whose re-read shows L4: a success toast "… is L4 …" and Stored: L4', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.approved);
      backend.state.patch204 = 'apply';
      await page.selectOption('#ae-level', '4');
      await page.click('#ae-change');
      await page.click('#ae-go');
      await expect(page.locator('.toast.success', { hasText: 'AE-001 is L4' })).toHaveCount(1);
      await expect(page.locator('#ae-stored')).toContainText('Stored: L4 · engineering_execution');
      await expect(page.locator('.toast.error')).toHaveCount(0);
      expect(patches(backend)).toHaveLength(1);
      expect(patches(backend)[0].body).toEqual({ authority_level: 4 });
      expect(errors).toEqual([]);
    });

    test('TC-SB886-E4 levels below the category minimum are marked and disabled; a floored re-read says the server kept the minimum', async ({ page }) => {
      const { backend, errors } = await openJason(page, file, T.l2);
      backend.state.floor = 'row';
      // process_change (minimum L2): L0 and L1 are below it; L2 (stored) and up are open.
      await expect(page.locator('#ae-level option[disabled]')).toHaveText([
        'L0 (below the process_change minimum L2)', 'L1 (below the process_change minimum L2)']);
      await page.selectOption('#ae-level', '3');
      await page.selectOption('#ae-cat', 'governance_change');
      // governance_change (minimum L4): L0-L3 are marked and disabled; the chosen L3 stays chosen.
      await expect(page.locator('#ae-level option')).toHaveText([
        'L0 (below the governance_change minimum L4)', 'L1 (below the governance_change minimum L4)',
        'L2 (below the governance_change minimum L4)', 'L3 (below the governance_change minimum L4)', 'L4']);
      await expect(page.locator('#ae-level option[disabled]')).toHaveCount(4);
      await expect(page.locator('#ae-level option[value="4"]')).toBeEnabled();
      await expect(page.locator('#ae-level')).toHaveValue('3');
      await page.click('#ae-change');
      await expect(page.locator('#ae-chg')).toHaveText('Level: L2 → L3Category: process_change → governance_change');
      await page.click('#ae-go');
      const t = page.locator('.toast.error', { hasText: 'minimum' });
      await expect(t).toHaveText('The governance_change category has a minimum of L4; the server kept L4.');
      await expect(page.locator('.toast.success', { hasText: 'AE-002 is' })).toHaveCount(0);
      await expect(page.locator('#ae-stored')).toContainText('Stored: L4 · governance_change');
      expect(patches(backend)).toHaveLength(1);
      expect(patches(backend)[0].body).toEqual({ authority_level: 3, action_category: 'governance_change' });
      expect(writes(backend)).toHaveLength(1);
      // The sheet now starts from L4 · governance_change: L0-L3 disabled, L4 selected.
      await expect(page.locator('#ae-level')).toHaveValue('4');
      await expect(page.locator('#ae-level option[disabled]')).toHaveCount(4);
      expect(errors).toEqual([]);
    });

    test('TC-SB886-E3 not Jason: the section is hidden, no category read, and Save sends the normal PATCH', async ({ page }) => {
      const { backend, errors } = await open(page, file, false);
      await openTicket(page, T.approved.id);
      await expect(sec(page)).toBeHidden();
      await page.fill(B.title, 'Edited by a session that is not Jason');
      await page.click(B.save);
      await expect(page.locator('.toast', { hasText: /^Updated$/ })).toHaveCount(1);
      expect(catReads(backend)).toHaveLength(0);
      expect(patches(backend)).toHaveLength(1);
      expect(patches(backend)[0].body.title).toBe('Edited by a session that is not Jason');
      expect(patches(backend)[0].body).not.toHaveProperty('authority_level');
      expect(patches(backend)[0].body).not.toHaveProperty('action_category');
      expect(errors).toEqual([]);
    });
  });
}
