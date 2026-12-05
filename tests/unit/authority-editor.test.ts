// SB-886 guard: Jason's level and category editor in the ticket sheet.
//
// Pins the client half (the server half is enforce_human_approval GOV-001/SB-802,
// enforce_authority_floor and enforce_authority_governance):
//   - authority-editor-ui.js makes exactly one write, a PATCH of
//     work_items?id=eq.<id>, whose body carries only authority_level and/or
//     action_category (patchBody), and no POST, PUT, DELETE or RPC;
//   - it reads the categories from authority_action_map and the ticket row from
//     work_items, and re-reads the row after a save;
//   - the section is shown, and anything read, only for Jason's login (strict true);
//   - the database's refusal text is what the user sees (SB-776);
//   - the confirm dialog opens on "Keep as is", Enter in a field never saves, and
//     save() is reachable only as the Save button's click handler (PR #29, QA cbf6eea9);
//   - cancel-ui.js (loaded by exactly the three boards) loads the module, each board
//     still has every global autoWire() reads, and none of the boards writes the
//     two fields itself;
//   - sw.js precaches it and its cache name moved past v18.
//
// Run:  node --experimental-strip-types --test tests/unit/authority-editor.test.ts

import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
import { createRequire } from "node:module";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const read = (p: string) => readFileSync(join(ROOT, p), "utf8");
// Comments may name what the code must not do; code may not.
const code = (src: string) => src.replace(/\/\*[\s\S]*?\*\//g, "").replace(/^\s*\/\/.*$/gm, "");
const UI = createRequire(import.meta.url)(join(ROOT, "authority-editor-ui.js"));
const BOARDS = ["index.html", "jarvis-pwa.html", "jarvis-dashboard.html"] as const;
const FILE = "authority-editor-ui.js";

test("one write in all: a PATCH of work_items?id=eq.<id>; no POST, PUT, DELETE or RPC", () => {
  const src = code(read(FILE));
  const methods = src.match(/method:\s*'[A-Z]+'/g) || [];
  assert.deepEqual(methods, ["method: 'PATCH'"], "exactly one method: PATCH");
  assert.match(src, /fetch\(cfg\.url \+ '\/rest\/v1\/work_items\?id=eq\.' \+ encodeURIComponent\(t\.id\), \{\s*method: 'PATCH'/);
  assert.match(src, /body: JSON\.stringify\(body\)/);
  assert.doesNotMatch(src, /\/rpc\//, "no RPC");
  assert.doesNotMatch(src, /rest\/v1\/(governance_audit|test_cases|authority_levels|work_item_comments|work_item_labels)/, "touches no other table");
  assert.doesNotMatch(src, /approval_status\s*:|approved_by\s*:|status\s*:|meta\s*:/, "never builds an approval, status or meta field");
  const fetches = src.match(/\bfetch\(/g) || [];
  assert.equal(fetches.length, 4, "the row read, the category read, the PATCH and the re-read");
  assert.match(src, /sb886-authority-editor/, "ticket marker present");
});

test("patchBody carries only authority_level and/or action_category, and only what changed", () => {
  const cur = { id: "x", authority_level: 3, action_category: "engineering_execution", approval_status: "approved" };
  assert.deepEqual(UI.patchBody(cur, "4", "engineering_execution"), { authority_level: 4 });
  assert.deepEqual(UI.patchBody(cur, "3", "governance_change"), { action_category: "governance_change" });
  assert.deepEqual(UI.patchBody(cur, "4", "governance_change"), { authority_level: 4, action_category: "governance_change" });
  assert.equal(UI.patchBody(cur, "3", "engineering_execution"), null, "nothing changed: nothing sent");
  assert.equal(UI.patchBody(cur, "", ""), null, "blank choices: nothing sent");
  assert.equal(UI.patchBody(cur, "5", ""), null, "out-of-range level ignored");
  assert.equal(UI.patchBody(cur, "-1", ""), null, "negative level ignored");
  assert.equal(UI.patchBody(cur, "abc", ""), null, "non-numeric level ignored");
  assert.deepEqual(UI.patchBody(cur, "0", ""), { authority_level: 0 }, "L0 is a level, not blank");
  assert.deepEqual(UI.patchBody({ authority_level: null, action_category: null }, "2", "research"), { authority_level: 2, action_category: "research" });
  for (const [l, c] of [["4", "governance_change"], ["0", "research"], [4, "x"]] as const) {
    const b = UI.patchBody(cur, l, c) || {};
    for (const k of Object.keys(b)) assert.ok(k === "authority_level" || k === "action_category", `unexpected key ${k}`);
  }
  assert.deepEqual(UI.LEVELS, [0, 1, 2, 3, 4]);
});

test("save() rebuilds the body through patchBody, so only the two fields can leave", () => {
  const src = code(read(FILE));
  assert.match(src, /body = body \? patchBody\(stored, body\.authority_level, body\.action_category\) : null;/);
});

test("categories come from authority_action_map and the row from work_items; the row is re-read after a save", () => {
  const src = code(read(FILE));
  assert.match(src, /'\/rest\/v1\/authority_action_map\?select=action_category,default_level&order=action_category'/);
  assert.match(src, /'id,ticket_code,status,approval_status,approved_by,authority_level,action_category'/);
  const rereads = src.match(/'\/rest\/v1\/work_items\?id=eq\.' \+ encodeURIComponent\([a-z]+\.id\) \+ '&select=' \+ ROW_SELECT/g) || [];
  assert.equal(rereads.length, 2, "the read on open and the re-read after the PATCH");
  assert.deepEqual(UI.categoriesFrom([{ action_category: "research", default_level: 0 }, { action_category: "governance_change", default_level: 4 }]),
    [{ category: "governance_change", level: 4 }, { category: "research", level: 0 }]);
  assert.equal(UI.categoriesFrom({ message: "x" }), null, "an error body is not a list");
  assert.equal(UI.categoriesFrom([{ default_level: 1 }]), null, "a row without a category is not a list");
  assert.deepEqual(UI.categoriesFrom([]), []);
  assert.equal(UI.floorFor([{ category: "governance_change", level: 4 }], "governance_change"), 4);
  assert.equal(UI.floorFor([{ category: "governance_change", level: 4 }], "research"), null);
});

test("shown to Jason's login only, and nothing is read for anyone else", () => {
  assert.deepEqual(UI.sectionView({ id: "a" }, true), { show: true });
  assert.deepEqual(UI.sectionView({ id: "a" }, false), { show: false });
  assert.deepEqual(UI.sectionView(null, true), { show: false }, "a new item has no stored row");
  assert.deepEqual(UI.sectionView({ id: "a" }, "true" as unknown as boolean), { show: false }, "only a strict true counts as Jason");
  const src = code(read(FILE));
  // syncModal returns before load() when the section is not shown.
  assert.match(src, /if \(!sectionView\(ticket, isJ\(\)\)\.show\) \{ b\.style\.display = 'none'; b\.innerHTML = ''; return; \}\s*render\('<div class="ae-sub">Loading…<\/div>'\);/);
  assert.match(src, /isJason: function \(\) \{ return w\.isJason === true; \}/);
  assert.match(src, /if \(busy \|\| !stored \|\| !isJ\(\)\) return;/);
});

test("the database's refusal text is what the user sees (SB-776)", () => {
  const src = code(read(FILE));
  assert.match(src, /b\.message \|\| b\.error_description \|\| b\.error \|\| b\.hint/);
  assert.match(src, /if \(!r\.ok\) throw new Error\(await dbMessage\(r, 'Changing the level'\)\);/);
  assert.match(src, /err\.textContent = m;/);
});

// PR #29, QA cbf6eea9: the confirm dialog defaults to the safe choice.
test("the dialog opens on Keep as is, Enter in a field never saves, and save is only Save's click handler", () => {
  const src = code(read(FILE));
  assert.match(src, /document\.getElementById\('ae-keep'\)\.focus\(\);/, "Keep as is has focus on open");
  assert.doesNotMatch(src, /getElementById\('ae-go'\)\.focus\(\)/, "Save is never focused on open");
  assert.doesNotMatch(src, /enterkeyhint/, "no field carries an enterkeyhint");
  assert.match(src, /el\.addEventListener\('keydown', function \(e\) \{ if \(e\.key === 'Enter'\) e\.preventDefault\(\); \}\);/,
    "Enter in the level and category fields is swallowed");
  assert.match(src, /if \(e\.key === 'Enter' && e\.target && e\.target\.id !== 'ae-go' && e\.target\.id !== 'ae-keep'\) e\.preventDefault\(\);/,
    "Enter anywhere else in the dialog is swallowed");
  const refs = src.match(/\bsave\b/g) || [];
  assert.equal(refs.length, 2, "save appears only in its definition and the #ae-go click listener");
  assert.match(src, /getElementById\('ae-go'\)\.addEventListener\('click', save\)/);
  // The section's button only opens the dialog.
  assert.match(src, /ch\.addEventListener\('click', openConfirm\);/);
});

test("cancel-ui.js loads authority-editor-ui.js once, and only the three boards load cancel-ui.js", () => {
  const src = code(read("cancel-ui.js"));
  assert.match(src, /querySelector\('script\[src\$="authority-editor-ui\.js"\]'\)\) return;/);
  assert.match(src, /s\.src = 'authority-editor-ui\.js';/);
  for (const other of ["oauth-consent.html", "article-studio/index.html", "reset-password.html"]) {
    assert.doesNotMatch(read(other), /cancel-ui\.js|authority-editor-ui\.js/, `${other} must not load the editor`);
  }
});

test("autoWire stands down when the section exists and wraps the sheet's open and close", () => {
  const src = code(read(FILE));
  assert.match(src, /if \(!w\.document \|\| document\.getElementById\('m-auth'\)\) return false;/);
  assert.match(src, /b\.setAttribute\('data-sb886', 'authority-editor'\)/);
  assert.match(src, /w\.openModal = function/);
  assert.match(src, /w\.openNewModal = function/);
  assert.match(src, /w\.closeModal = function/);
});

for (const file of BOARDS) {
  test(`${file} loads cancel-ui.js, still has every global the editor's autoWire() reads, and does not write the two fields itself`, () => {
    const src = read(file);
    assert.match(src, /<script src="cancel-ui\.js"><\/script>/);
    assert.match(src, /id="(cmt-s|comments-section)"/);
    assert.match(src, /\n(async )?function openModal\(/);
    assert.match(src, /\nfunction openNewModal\(/);
    assert.match(src, /\nfunction closeModal\(/);
    assert.match(src, /\n(async )?function (hdr|getHeaders)\(/);
    assert.match(src, /\nfunction toast\(/);
    assert.match(src, /\nasync function loadAll\(/);
    assert.match(src, /\nvar [^\n;]*\bisJason=false/);
    assert.match(src, /\nvar [^\n;]*\b(editItem|editingItem)=null/);
    assert.doesNotMatch(src, /<script type="module"/, "autoWire needs the board's globals on window");
    assert.doesNotMatch(code(src), /authority_level\s*:|action_category\s*:/, `${file} must not write the level or category itself`);
  });
}

test("sw.js precaches authority-editor-ui.js and moved past jarvis-pwa-v18", () => {
  const src = read("sw.js");
  assert.match(src, /'\.\/authority-editor-ui\.js'/);
  const m = src.match(/const CACHE_NAME = 'jarvis-pwa-v(\d+)';/);
  assert.ok(m, "CACHE_NAME is jarvis-pwa-v<N>");
  assert.ok(Number(m![1]) >= 19, `CACHE_NAME is v${m![1]}, expected v19 or later`);
});
