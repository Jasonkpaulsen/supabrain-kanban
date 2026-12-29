// SB-071: timezone boundary cases for the board (ET midnight, DST change days, UTC-stored dates).
//
// Rescoped 2026-11-08: "Add timezone boundary cases (ET midnight, DST change days, UTC-stored dates) as a
// Playwright spec in supabrain-kanban CI under SB-814." Motivated by SB-070, where jDateStr() built the local date
// from toISOString() and showed tomorrow's date after 8 PM EDT.
//
// The board has no forced zone (unlike Article Studio, which pins ET; see article-studio-et.spec.js): it follows
// the device. Jason's devices are in America/New_York, so every case runs with that device zone and a fixed clock
// (page.clock.setFixedTime), in stub transport (tests/e2e/stub.js). Each instant below is written in UTC with its
// ET reading beside it. The UTC date differs from the ET date in every "late evening" case, so a regression to a
// UTC-derived date (the SB-070 anti-pattern, toISOString().slice(0, 10)) fails the case.
//
// Surfaces: the JARVIS tab date header and Mon-Sun week strip on jarvis-pwa.html, index.html (same code, SB-616)
// and jarvis-dashboard.html; the edit sheet's created/updated stamps; the card due-date chip and its overdue colour.
//
// TC-SB071-08a/08b pinned a defect this spec found (a due_date was parsed as UTC midnight, so a ticket showed
// overdue from 7 PM ET on the day BEFORE it was due) with test.fail(). SB-939 fixed it (due_date is compared as an
// ET calendar date) and removed both test.fail() lines, so 08a/08b now run as ordinary tests. TC-SB071-09a/09b use
// the same locators and must pass, so a broken locator cannot hide inside 08a/08b. TC-SB939-01/02 add the
// index.html chip and the jarvis-dashboard "Overdue" filter (matchesFlag) at the same instants.
const { test, expect } = require('@playwright/test');
const { login, loginPwa, pwaColumn, cardByTitle } = require('./fixture');
const { PAYLOAD, SESSION } = require('./stub');

const norm = (s) => String(s).replace(/\s+/g, ' ').trim(); // ICU may emit U+202F before AM/PM
const CARD = 'Alpha todo item'; // a todo card in the baseline fixture, project QA Fixture Alpha

// The baseline board with UTC-stored stamps and a due date on one card. Same rows and counts as PAYLOAD.
function tzPayload({ due = '2026-12-25' } = {}) {
  const p = JSON.parse(JSON.stringify(PAYLOAD));
  const it = p.items.find((i) => i.title === CARD);
  it.due_date = due;
  it.created_at = '2026-12-26T03:30:00+00:00'; // Fri 2026-12-25 22:30 EST (UTC-5); the UTC date is the 26th
  it.updated_at = '2027-03-14T07:15:00+00:00'; // Sun 2027-03-14 03:15 EDT, 15 minutes after spring-forward
  return p;
}

// The stub's canned SESSION expires an hour after the real clock. Under a fixed clock far from now, supabase-js
// would treat it as expired (or not yet issued), so the /token answer is re-stamped to be valid at the fixed time.
// The stub serialises SESSION per request and the suite runs on one worker, so the swap is restored after sign-in.
async function withSessionAt(iso, fn) {
  const was = SESSION.expires_at;
  SESSION.expires_at = Math.floor(new Date(iso).getTime() / 1000) + 3600;
  try { return await fn(); } finally { SESSION.expires_at = was; }
}

const DOCS = ['/jarvis-pwa.html', '/index.html'];

async function pwaAt(page, iso, opts = {}) {
  await page.clock.setFixedTime(new Date(iso));
  return withSessionAt(iso, () => loginPwa(page, { payload: tzPayload(opts), doc: opts.doc }));
}

async function dashAt(page, iso, opts = {}) {
  await page.clock.setFixedTime(new Date(iso));
  return withSessionAt(iso, () => login(page, { payload: tzPayload(opts) }));
}

// Header text and week strip, read from either document family.
async function pwaHeader(page) {
  const date = await page.locator('#j-date').textContent();
  const week = await page.locator('#j-cal .j-cal-day').evaluateAll((els) => els.map((e) => ({
    dl: e.querySelector('.dl').textContent, dn: e.querySelector('.dn').textContent, today: e.classList.contains('today'),
  })));
  return { date: norm(date), week };
}
async function dashHeader(page) {
  const date = await page.locator('#j-date-display').textContent();
  const week = await page.locator('#j-cal .j-cal-day').evaluateAll((els) => els.map((e) => ({
    dl: e.querySelector('.day-label').textContent, dn: e.querySelector('.day-num').textContent, today: e.classList.contains('today'),
  })));
  return { date: norm(date), week };
}

const DL = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
function expectWeek(week, nums, todayNum) {
  expect(week.map((d) => d.dl)).toEqual(DL);
  expect(week.map((d) => d.dn)).toEqual(nums.map(String));
  expect(week.filter((d) => d.today).map((d) => d.dn)).toEqual([String(todayNum)]);
}

// Header cases: [case id, title, instant (UTC), expected header, expected Mon..Sun day numbers, today's number].
const HEADER_CASES = [
  ['TC-SB071-01', 'ET 23:59:59 the night before midnight keeps the ET date (UTC is already the 26th)',
    '2026-12-26T04:59:59Z', 'FRI DEC 25 2026', [21, 22, 23, 24, 25, 26, 27], 25],
  ['TC-SB071-02', 'ET midnight rolls the date at 00:00 ET, not at 00:00 UTC',
    '2026-12-26T05:00:00Z', 'SAT DEC 26 2026', [21, 22, 23, 24, 25, 26, 27], 26],
  ['TC-SB071-03', 'UTC rollover on EDT: 20:30 EDT is 00:30 UTC the next day; the header keeps the ET date',
    '2027-07-01T00:30:00Z', 'WED JUN 30 2027', [28, 29, 30, 1, 2, 3, 4], 30],
  ['TC-SB071-04', 'pre-rollover on EDT: 19:30 EDT, still the same UTC date',
    '2027-06-30T23:30:00Z', 'WED JUN 30 2027', [28, 29, 30, 1, 2, 3, 4], 30],
  ['TC-SB071-05', 'Sunday 23:30 ET stays in the Mon-Sun week that ends today (UTC is already Monday)',
    '2026-12-28T04:30:00Z', 'SUN DEC 27 2026', [21, 22, 23, 24, 25, 26, 27], 27],
  ['TC-SB071-06a', 'spring-forward day 2027-03-14, 01:59 EST (06:59Z)',
    '2027-03-14T06:59:00Z', 'SUN MAR 14 2027', [8, 9, 10, 11, 12, 13, 14], 14],
  ['TC-SB071-06b', 'spring-forward day 2027-03-14, 03:00 EDT (07:00Z), one minute later on the wall clock jump',
    '2027-03-14T07:00:00Z', 'SUN MAR 14 2027', [8, 9, 10, 11, 12, 13, 14], 14],
  ['TC-SB071-06c', 'spring-forward day 2027-03-14, 23:59 EDT (03:59Z on the 15th): the 23-hour day still ends at ET midnight',
    '2027-03-15T03:59:00Z', 'SUN MAR 14 2027', [8, 9, 10, 11, 12, 13, 14], 14],
  ['TC-SB071-06d', 'the day after spring-forward starts at 00:00 EDT (04:00Z) and opens a new week',
    '2027-03-15T04:00:00Z', 'MON MAR 15 2027', [15, 16, 17, 18, 19, 20, 21], 15],
  ['TC-SB071-07a', 'fall-back day 2027-11-07, first 01:30 (EDT, 05:30Z)',
    '2027-11-07T05:30:00Z', 'SUN NOV 07 2027', [1, 2, 3, 4, 5, 6, 7], 7],
  ['TC-SB071-07b', 'fall-back day 2027-11-07, repeated 01:30 (EST, 06:30Z)',
    '2027-11-07T06:30:00Z', 'SUN NOV 07 2027', [1, 2, 3, 4, 5, 6, 7], 7],
  ['TC-SB071-07c', 'fall-back day 2027-11-07, 23:59 EST (04:59Z on the 8th): the 25-hour day still ends at ET midnight',
    '2027-11-08T04:59:00Z', 'SUN NOV 07 2027', [1, 2, 3, 4, 5, 6, 7], 7],
  ['TC-SB071-07d', 'the day after fall-back starts at 00:00 EST (05:00Z) and opens a new week',
    '2027-11-08T05:00:00Z', 'MON NOV 08 2027', [8, 9, 10, 11, 12, 13, 14], 8],
];

test.describe('SB-071 timezone boundaries, device in America/New_York @sb071', () => {
  test.use({ timezoneId: 'America/New_York', locale: 'en-US' });

  for (const [id, title, iso, header, nums, today] of HEADER_CASES) {
    test(`${id} ${title}`, async ({ page, browser }) => {
      for (const doc of DOCS) {
        const ctx = doc === DOCS[0] ? null : await browser.newContext({ timezoneId: 'America/New_York', locale: 'en-US', serviceWorkers: 'block' });
        const p = ctx ? await ctx.newPage() : page;
        await pwaAt(p, iso, { doc });
        expect(await p.evaluate(() => new Date().toISOString())).toBe(new Date(iso).toISOString()); // the clock is pinned
        const h = await pwaHeader(p);
        expect(h.date, `${doc} header`).toBe(header);
        expectWeek(h.week, nums, today);
        if (ctx) await ctx.close();
      }
      const ctx = await browser.newContext({ timezoneId: 'America/New_York', locale: 'en-US', serviceWorkers: 'block' });
      const d = await ctx.newPage();
      await dashAt(d, iso);
      const h = await dashHeader(d);
      expect(h.date, 'jarvis-dashboard.html header').toBe(header);
      expectWeek(h.week, nums, today);
      await ctx.close();
    });
  }

  test('TC-SB071-10 UTC-stored stamps show in ET in the edit sheet (PWA) and in fmtStamp (dashboard)', async ({ page, browser }) => {
    await pwaAt(page, '2027-03-20T16:00:00Z');
    const it = tzPayload().items.find((i) => i.title === CARD);
    await page.evaluate((x) => openModal(x), it.id);
    await expect(page.locator('#modal-bg')).toHaveClass(/open/);
    // 03:30Z on the 26th is 22:30 EST on the 25th; 07:15Z on 2027-03-14 is 03:15 EDT (offset -4 after the jump).
    expect(norm(await page.locator('#m-created').textContent())).toBe('⏰ Created: 12/25/2026 10:30 PM');
    expect(norm(await page.locator('#m-updated').textContent())).toBe('✏ Updated: 3/14/2027 03:15 AM');
    // The date-only due_date is not shifted on the way into the date input.
    await expect(page.locator('#m-due')).toHaveValue('2026-12-25');

    const ctx = await browser.newContext({ timezoneId: 'America/New_York', locale: 'en-US', serviceWorkers: 'block' });
    const d = await ctx.newPage();
    await dashAt(d, '2027-03-20T16:00:00Z');
    expect(norm(await d.evaluate(() => fmtStamp('2026-12-26T03:30:00+00:00')))).toBe('12/25/2026 10:30 PM');
    expect(norm(await d.evaluate(() => fmtStamp('2027-03-14T07:15:00+00:00')))).toBe('3/14/2027 03:15 AM');
    expect(norm(await d.evaluate(() => fmtStamp('2027-11-07T05:30:00+00:00')))).toBe('11/7/2027 01:30 AM'); // EDT
    expect(norm(await d.evaluate(() => fmtStamp('2027-11-07T06:30:00+00:00')))).toBe('11/7/2027 01:30 AM'); // EST
    await ctx.close();
  });

  test('TC-SB071-11 the due-date chip shows the stored date unchanged at a UTC rollover', async ({ page, browser }) => {
    await pwaAt(page, '2026-12-25T01:00:00Z'); // Thu 2026-12-24 20:00 EST
    await pwaColumn(page, 'todo');
    await expect(cardByTitle(page, CARD)).toContainText('📅 2026-12-25');
    const ctx = await browser.newContext({ timezoneId: 'America/New_York', locale: 'en-US', serviceWorkers: 'block' });
    const d = await ctx.newPage();
    await dashAt(d, '2026-12-25T01:00:00Z');
    await expect(cardByTitle(d, CARD).locator('.card-due')).toHaveText('📅 2026-12-25');
    await ctx.close();
  });

  // Overdue colour. PWA: the chip's inline style carries color:var(--red). Dashboard: .card-due gets .overdue.
  const pwaDue = (page) => cardByTitle(page, CARD).locator('span', { hasText: '📅' }).first();
  const pwaOverdue = async (page) => /var\(--red\)/.test((await pwaDue(page).getAttribute('style')) || '');
  const dashDue = (page) => cardByTitle(page, CARD).locator('.card-due');

  test('TC-SB071-08a (PWA) a ticket due 2026-12-25 is not overdue at 20:00 ET on 2026-12-24', async ({ page }) => {
    await pwaAt(page, '2026-12-25T01:00:00Z'); // Thu 2026-12-24 20:00 EST; UTC is already the 25th
    await pwaColumn(page, 'todo');
    await expect(pwaDue(page)).toBeVisible();
    expect(await pwaOverdue(page)).toBe(false);
  });

  test('TC-SB071-08b (dashboard) a ticket due 2026-12-25 is not overdue at 20:00 ET on 2026-12-24', async ({ page }) => {
    await dashAt(page, '2026-12-25T01:00:00Z');
    await expect(dashDue(page)).toBeVisible();
    await expect(dashDue(page)).not.toHaveClass(/overdue/, { timeout: 2000 });
  });

  test('TC-SB071-09a (PWA) a ticket due 2026-12-25 is overdue at 00:30 ET on 2026-12-26', async ({ page }) => {
    await pwaAt(page, '2026-12-26T05:30:00Z'); // Sat 2026-12-26 00:30 EST
    await pwaColumn(page, 'todo');
    await expect(pwaDue(page)).toBeVisible();
    expect(await pwaOverdue(page)).toBe(true);
  });

  test('TC-SB071-09b (dashboard) a ticket due 2026-12-25 is overdue at 00:30 ET on 2026-12-26', async ({ page }) => {
    await dashAt(page, '2026-12-26T05:30:00Z');
    await expect(dashDue(page)).toBeVisible();
    await expect(dashDue(page)).toHaveClass(/overdue/);
  });

  // SB-939: cases SB-071 did not pin. Same instants as 08a/09a: 20:00 ET the evening before the due date (UTC is
  // already the due date) is not overdue; 00:30 ET the day after is.
  test('TC-SB939-01 (index.html) a ticket due 2026-12-25 is not overdue at 20:00 ET on 2026-12-24, overdue at 00:30 ET on 2026-12-26', async ({ page, browser }) => {
    await pwaAt(page, '2026-12-25T01:00:00Z', { doc: '/index.html' }); // Thu 2026-12-24 20:00 EST
    await pwaColumn(page, 'todo');
    await expect(pwaDue(page)).toBeVisible();
    expect(await pwaOverdue(page)).toBe(false);

    const ctx = await browser.newContext({ timezoneId: 'America/New_York', locale: 'en-US', serviceWorkers: 'block' });
    const p = await ctx.newPage();
    await pwaAt(p, '2026-12-26T05:30:00Z', { doc: '/index.html' }); // Sat 2026-12-26 00:30 EST
    await pwaColumn(p, 'todo');
    await expect(pwaDue(p)).toBeVisible();
    expect(await pwaOverdue(p)).toBe(true);
    await ctx.close();
  });

  test('TC-SB939-02 (dashboard) the Overdue filter (matchesFlag) skips a ticket due 2026-12-25 at 20:00 ET on 2026-12-24 and matches it at 00:30 ET on 2026-12-26', async ({ page, browser }) => {
    const it = tzPayload().items.find((i) => i.title === CARD);
    await dashAt(page, '2026-12-25T01:00:00Z'); // Thu 2026-12-24 20:00 EST
    await expect(dashDue(page)).toBeVisible();
    await page.selectOption('#flag-filter', 'overdue');
    await expect(cardByTitle(page, CARD)).toHaveCount(0);
    expect(await page.evaluate((x) => !!matchesFlag(allItems.find((i) => i.id === x)), it.id)).toBe(false);

    const ctx = await browser.newContext({ timezoneId: 'America/New_York', locale: 'en-US', serviceWorkers: 'block' });
    const d = await ctx.newPage();
    await dashAt(d, '2026-12-26T05:30:00Z'); // Sat 2026-12-26 00:30 EST
    await expect(dashDue(d)).toBeVisible();
    await d.selectOption('#flag-filter', 'overdue');
    await expect(cardByTitle(d, CARD)).toHaveCount(1);
    await expect(dashDue(d)).toHaveClass(/overdue/);
    expect(await d.evaluate((x) => !!matchesFlag(allItems.find((i) => i.id === x)), it.id)).toBe(true);
    await ctx.close();
  });
});
