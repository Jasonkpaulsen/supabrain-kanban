// SB-776 guard: a failed save shows the database's reason, not a generic string.
//
// Jason, 2026-11-03: moving a pending L2 ticket to review in the iPhone PWA showed
// "Save error: Update failed" and hid the approval-gate message.
//
// Pins, at source level, on jarvis-pwa.html and index.html:
//   - the PATCH (update) and POST (create) failure paths use dbMessage(r, ...);
//   - the label DELETE/POST calls are checked and use dbMessage on failure;
//   - no save path throws a bare 'Update failed' or 'Create failed';
//   - an "Approval required" message gets the approve hint in the toast;
//   - sw.js moved to jarvis-pwa-v24 or later, so installed apps fetch the new pages.
//
// Run:  node --experimental-strip-types --test tests/unit/save-error-reason.test.ts

import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const read = (p: string) => readFileSync(join(ROOT, p), "utf8");

for (const file of ["jarvis-pwa.html", "index.html"]) {
  test(`${file}: update and create failures show the database message`, () => {
    const src = read(file);
    assert.match(src, /if\(!r\.ok\)throw new Error\(await dbMessage\(r,'Update'\)\)/);
    assert.match(src, /if\(!r\.ok\)throw new Error\(await dbMessage\(r,'Create'\)\)/);
    assert.doesNotMatch(src, /new Error\('Update failed'\)/);
    assert.doesNotMatch(src, /new Error\('Create failed'\)/);
  });

  test(`${file}: label DELETE and POST calls are checked`, () => {
    const src = read(file);
    assert.match(src, /var dr=await fetch\(SB_URL\+'\/rest\/v1\/work_item_labels\?work_item_id=eq\.'\+itemId,\{method:'DELETE',headers:h\}\);if\(!dr\.ok\)throw new Error\(await dbMessage\(dr,'Label update'\)\)/);
    assert.match(src, /var pr=await fetch\(SB_URL\+'\/rest\/v1\/work_item_labels',\{method:'POST',headers:h,body:JSON\.stringify\(lr\)\}\);if\(!pr\.ok\)throw new Error\(await dbMessage\(pr,'Label update'\)\)/);
    // No unchecked label call left behind.
    assert.doesNotMatch(src, /\n\s*await fetch\(SB_URL\+'\/rest\/v1\/work_item_labels/);
  });

  test(`${file}: an approval-gate refusal adds the approve hint`, () => {
    const src = read(file);
    assert.match(src, /var SB776_APPROVE_HINT='To approve: long-press the card and choose Approve\.';/);
    assert.match(src, /function saveErrText\(m\)\{m=m\|\|'';return \/\^Approval required\/\.test\(m\)\?m\+' '\+SB776_APPROVE_HINT:m;\}/);
    assert.match(src, /toast\('Save error: '\+saveErrText\(e\.message\),'error',6000\)/);
    // A successful save still says Updated / Created.
    assert.match(src, /toast\(wasEdit\?'Updated':'Created'\)/);
  });

  test(`${file}: saveErrText behaves as specified`, () => {
    const src = read(file);
    const hint = src.match(/var SB776_APPROVE_HINT='([^']+)';/)![1];
    const body = src.match(/function saveErrText\(m\)\{(.*?)\}\n/)![1];
    const fn = new Function("SB776_APPROVE_HINT", "m", body) as (h: string, m: string) => string;
    const gate = "Approval required: ticket SB-615 cannot move to review without approval";
    assert.equal(fn(hint, gate), gate + " " + hint);
    assert.equal(fn(hint, "permission denied for table work_items"), "permission denied for table work_items");
    assert.equal(fn(hint, ""), "");
  });
}

test("sw.js CACHE_NAME is jarvis-pwa-v24 or later", () => {
  const m = read("sw.js").match(/const CACHE_NAME = 'jarvis-pwa-v(\d+)';/);
  assert.ok(m, "CACHE_NAME is jarvis-pwa-v<N>");
  assert.ok(Number(m![1]) >= 24, `CACHE_NAME is jarvis-pwa-v${m![1]}, expected v24 or later`);
});
