// SB-874 — the JARVIS L3 delegation switch on the header of all three boards
// (jarvis-dashboard.html, jarvis-pwa.html, index.html). Marker: sb874-delegation-toggle.
//
// Transport: the batch-3 write stub, plus the authority_levels read and
// rpc/phb_set_jarvis_delegation answered here from an in-memory switch. Like the
// rest of the stub it is NOT the database: the real is_jason_session check, the
// authority-table trigger and the governance_audit row are the server's. What
// these cases prove is the client half: the pill only for Jason's login, the
// stored state shown, exactly one RPC and no other write, the refusal shown as
// the database wrote it, the stored state re-read after a flip, and a dialog
// that opens on "Keep as is" so a stray Enter never flips (QA cbf6eea9).
const { test, expect } = require('@playwright/test');
const { installWriteStubs, requestsFor, BASE } = require('./writestub');

const EMAIL = process.env.QA_FIXTURE_EMAIL;
const PASSWORD = process.env.QA_FIXTURE_PASSWORD;

test.use({ serviceWorkers: 'block' });

const LIVE_TOTAL = BASE.items.filter((i) => !i.archived).length;
const REFUSAL = "SB-874: only Jason switches JARVIS L3 delegation on or off, in his app. Nothing was changed.";

// The level-3 switch and the RPC, applied to an in-memory copy.
async function installSwitch(page, backend, initial) {
  const st = backend.state;
  st.delegation = initial;          // true, false, or undefined for "no row"
  const json = (route, body, status = 200) => route.fulfill({
    status, contentType: 'application/json', headers: { 'access-control-allow-origin': '*' }, body: JSON.stringify(body) });
  await page.route('**/rest/v1/authority_levels**', (route) => {
    const req = route.request();
    st.requests.push({ method: req.method(), url: req.url(), body: null });
    if (req.method() !== 'GET') return json(route, { message: 'stub: authority_levels is read-only here' }, 405);
    if (st.delegation === undefined) return json(route, []);
    return json(route, [{ level: 3, jarvis_delegation_enabled: st.delegation }]);
  });
  await page.route('**/rest/v1/rpc/phb_set_jarvis_delegation', (route) => {
    const req = route.request();
    const body = req.postDataJSON();
    st.requests.push({ method: 'POST', url: req.url(), body });
    if (st.refuseSwitch || !st.isJason) return json(route, { code: '42501', message: REFUSAL, details: null, hint: null }, 403);
    const was = st.delegation;
    st.delegation = body.p_enabled;
    return json(route, { jarvis_delegation_enabled: body.p_enabled, was, audit_id: 'a0000000-0000-4000-8000-000000000874' });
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

async function open(page, file, isJason, initial) {
  needCreds();
  const errors = guard(page);
  const backend = await installWriteStubs(page, BASE, { isJason });
  await installSwitch(page, backend, initial);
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
    await page.waitForFunction(() => Array.isArray(window.items) && window.items.length > 20, null, { timeout: 20000 });
  }
  return { backend, errors };
}
const pill = (page) => page.locator('#jd-pill');
const dlg = (page) => page.locator('#jd-dlg-bg');
const switches = (b) => requestsFor(b, 'POST', '/rpc/phb_set_jarvis_delegation');
const reads = (b) => requestsFor(b, 'GET', '/rest/v1/authority_levels');
const writes = (b) => b.state.requests.filter((r) => r.method !== 'GET' && !r.url.includes('/rpc/'));
const otherRpcs = (b) => b.state.requests.filter((r) => r.url.includes('/rpc/')
  && !r.url.includes('/rpc/is_jason_session') && !r.url.includes('/rpc/phb_set_jarvis_delegation'));
const lastToast = (page) => page.locator('.toast').last();

for (const file of ['jarvis-dashboard.html', 'jarvis-pwa.html', 'index.html']) {
  test.describe(`@sb874 ${file}`, () => {
    test('TC-SB874-UI-1 Jason sees the stored state (OFF), read from authority_levels level 3', async ({ page }) => {
      const { backend, errors } = await open(page, file, true, false);
      await expect(pill(page)).toBeVisible();
      await expect(pill(page)).toHaveAttribute('data-sb874', 'delegation-toggle');
      await expect(pill(page)).toHaveAttribute('data-state', 'off');
      await expect(pill(page)).toHaveAttribute('aria-label', 'L3 delegation OFF');
      expect(reads(backend).length).toBeGreaterThanOrEqual(1);
      for (const r of reads(backend)) expect(r.url).toContain('authority_levels?level=eq.3&select=level,jarvis_delegation_enabled');
      expect(switches(backend)).toHaveLength(0);
      expect(writes(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });

    test('TC-SB874-UI-2 Switch ON with a note is one phb_set_jarvis_delegation call and no other write; the pill re-reads ON', async ({ page }) => {
      const { backend, errors } = await open(page, file, true, false);
      await expect(pill(page)).toHaveAttribute('data-state', 'off');
      const before = reads(backend).length;
      await pill(page).click();
      await expect(dlg(page)).toBeVisible();
      await expect(page.locator('#jd-h')).toHaveText('Switch JARVIS L3 delegation ON?');
      await expect(page.locator('#jd-go')).toHaveText('Switch ON');
      await page.fill('#jd-note', 'release and H17 green');
      await page.click('#jd-go');
      await expect(lastToast(page)).toHaveText('JARVIS L3 delegation switched ON (was OFF)');
      await expect(dlg(page)).toBeHidden();
      await expect(pill(page)).toHaveAttribute('data-state', 'on');
      await expect(pill(page)).toHaveAttribute('aria-label', 'L3 delegation ON');
      expect(switches(backend)).toHaveLength(1);
      expect(switches(backend)[0].body).toEqual({ p_enabled: true, p_note: 'release and H17 green' });
      expect(reads(backend).length).toBeGreaterThan(before);   // the state shown is the re-read one
      expect(writes(backend)).toEqual([]);
      expect(otherRpcs(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });

    test('TC-SB874-UI-3 Switch OFF without a note sends p_note null', async ({ page }) => {
      const { backend, errors } = await open(page, file, true, true);
      await expect(pill(page)).toHaveAttribute('data-state', 'on');
      await pill(page).click();
      await expect(page.locator('#jd-h')).toHaveText('Switch JARVIS L3 delegation OFF?');
      await page.click('#jd-go');
      await expect(pill(page)).toHaveAttribute('data-state', 'off');
      expect(switches(backend)).toHaveLength(1);
      expect(switches(backend)[0].body).toEqual({ p_enabled: false, p_note: null });
      expect(writes(backend)).toEqual([]);
      expect(otherRpcs(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });

    test('TC-SB874-UI-4 a database refusal is shown exactly as the database wrote it, and the state stays', async ({ page }) => {
      const { backend, errors } = await open(page, file, true, false);
      backend.state.refuseSwitch = true;
      await pill(page).click();
      await page.click('#jd-go');
      await expect(page.locator('#jd-err')).toHaveText(REFUSAL);
      await expect(lastToast(page)).toHaveText(REFUSAL);
      await expect(lastToast(page)).toHaveClass(/error/);
      await expect(dlg(page)).toBeVisible();
      await expect(pill(page)).toHaveAttribute('data-state', 'off');
      expect(backend.state.delegation).toBe(false);
      expect(writes(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });

    test('TC-SB874-UI-5 Keep as is closes the dialog and calls nothing', async ({ page }) => {
      const { backend, errors } = await open(page, file, true, false);
      await pill(page).click();
      await expect(dlg(page)).toBeVisible();
      await page.click('#jd-keep');
      await expect(dlg(page)).toBeHidden();
      await expect(pill(page)).toHaveAttribute('data-state', 'off');
      expect(switches(backend)).toHaveLength(0);
      expect(writes(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });

    test('TC-SB874-UI-6 not Jason: no pill, no read of the switch, no call', async ({ page }) => {
      const { backend, errors } = await open(page, file, false, false);
      await expect(pill(page)).toHaveCount(1);
      await expect(pill(page)).toBeHidden();
      expect(reads(backend)).toHaveLength(0);
      expect(switches(backend)).toHaveLength(0);
      expect(errors).toEqual([]);
    });

    test('TC-SB874-UI-7 an unreadable state shows "?" and a tap reads again instead of offering a flip', async ({ page }) => {
      const { backend, errors } = await open(page, file, true, undefined);
      await expect(pill(page)).toHaveAttribute('data-state', 'unknown');
      await expect(pill(page)).toHaveAttribute('aria-label', 'L3 delegation ?');
      const before = reads(backend).length;
      backend.state.delegation = false;
      await pill(page).click();
      await expect(pill(page)).toHaveAttribute('data-state', 'off');
      await expect(dlg(page)).toBeHidden();
      expect(reads(backend).length).toBeGreaterThan(before);
      expect(switches(backend)).toHaveLength(0);
      expect(errors).toEqual([]);
    });

    // QA cbf6eea9 on PR #29: the dialog defaults to the safe choice, and a stray
    // Enter never switches delegation.
    test('TC-SB874-UI-8 open + Enter → 0 RPC calls (Keep as is has focus, the switch stays)', async ({ page }) => {
      const { backend, errors } = await open(page, file, true, false);
      await pill(page).click();
      await expect(dlg(page)).toBeVisible();
      await expect(page.locator('#jd-keep')).toBeFocused();
      await page.keyboard.press('Enter');
      await expect(dlg(page)).toBeHidden();
      await page.waitForTimeout(300);   // give a wrongly sent call time to show up
      expect(switches(backend)).toHaveLength(0);
      expect(backend.state.delegation).toBe(false);
      await expect(pill(page)).toHaveAttribute('data-state', 'off');
      expect(writes(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });

    test('TC-SB874-UI-9 open, type a note + Enter → 0 RPC calls (the dialog stays open)', async ({ page }) => {
      const { backend, errors } = await open(page, file, true, false);
      await pill(page).click();
      await expect(dlg(page)).toBeVisible();
      await expect(page.locator('#jd-note')).not.toHaveAttribute('enterkeyhint', /.*/);
      await page.click('#jd-note');
      await page.keyboard.type('release and H17 green');
      await page.keyboard.press('Enter');
      await page.waitForTimeout(300);
      await expect(dlg(page)).toBeVisible();
      await expect(page.locator('#jd-note')).toHaveValue('release and H17 green');
      expect(switches(backend)).toHaveLength(0);
      expect(backend.state.delegation).toBe(false);
      await expect(pill(page)).toHaveAttribute('data-state', 'off');
      expect(writes(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });

    test('TC-SB874-UI-10 Enter while Switch itself has focus is an explicit choice: one RPC call', async ({ page }) => {
      const { backend, errors } = await open(page, file, true, false);
      await pill(page).click();
      await page.fill('#jd-note', 'keyboard path');
      await page.focus('#jd-go');
      await page.keyboard.press('Enter');
      await expect(pill(page)).toHaveAttribute('data-state', 'on');
      expect(switches(backend)).toHaveLength(1);
      expect(switches(backend)[0].body).toEqual({ p_enabled: true, p_note: 'keyboard path' });
      expect(writes(backend)).toEqual([]);
      expect(otherRpcs(backend)).toEqual([]);
      expect(errors).toEqual([]);
    });
  });
}
