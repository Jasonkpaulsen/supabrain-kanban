// SB-874 guard: the JARVIS L3 delegation switch on the board header.
//
// Pins the client half of the kill switch (design 3.6):
//   - delegation-toggle-ui.js flips the switch through rpc/phb_set_jarvis_delegation
//     only (p_enabled, p_note), sends exactly one POST, and never writes
//     authority_levels or any other table (the RPC and the authority-table
//     trigger are the gate, and the RPC writes its own audit row);
//   - it reads the state from authority_levels level 3, jarvis_delegation_enabled;
//   - the pill is shown, and a flip offered, only to Jason's login, and never
//     when the stored state is unknown (pillView);
//   - the database's refusal text is what the user sees (SB-776);
//   - cancel-ui.js (loaded by exactly the three boards) loads the module, and each
//     board still has every global autoWire() reads, so the wiring cannot go silently dead;
//   - sw.js precaches it and its cache name moved to v17 or later.
//
// Run:  node --experimental-strip-types --test tests/unit/delegation-toggle.test.ts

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
const UI = createRequire(import.meta.url)(join(ROOT, "delegation-toggle-ui.js"));
const BOARDS = ["index.html", "jarvis-pwa.html", "jarvis-dashboard.html"] as const;

test("delegation-toggle-ui.js calls rpc/phb_set_jarvis_delegation and makes no other write", () => {
  const src = code(read("delegation-toggle-ui.js"));
  assert.equal(UI.RPC, "phb_set_jarvis_delegation");
  assert.match(src, /'\/rest\/v1\/rpc\/'\s*\+\s*RPC/);
  assert.doesNotMatch(src, /method:\s*'(PATCH|PUT|DELETE)'/, "no PATCH, PUT or DELETE from the toggle module");
  const posts = src.match(/method:\s*'POST'/g) || [];
  assert.equal(posts.length, 1, "exactly one POST: the RPC");
  const fetches = src.match(/\bfetch\(/g) || [];
  assert.equal(fetches.length, 2, "two requests in all: the level-3 read and the RPC");
  assert.doesNotMatch(src, /rest\/v1\/(governance_audit|work_items|test_cases|authority_action_map)/, "touches no other table");
  assert.match(src, /sb874-delegation-toggle/, "ticket marker present");
});

test("the state is read from authority_levels level 3, jarvis_delegation_enabled", () => {
  const src = code(read("delegation-toggle-ui.js"));
  assert.equal(UI.LEVEL, 3);
  assert.match(src, /'\/rest\/v1\/authority_levels\?level=eq\.' \+ LEVEL \+ '&select=level,jarvis_delegation_enabled'/);
  assert.equal(UI.storedFrom([{ level: 3, jarvis_delegation_enabled: true }]), true);
  assert.equal(UI.storedFrom([{ level: 3, jarvis_delegation_enabled: false }]), false);
  assert.equal(UI.storedFrom([]), null, "no row: unknown");
  assert.equal(UI.storedFrom([{ level: 3, jarvis_delegation_enabled: null }]), null, "null: unknown");
  assert.equal(UI.storedFrom([{ level: 3, jarvis_delegation_enabled: true }, { level: 3, jarvis_delegation_enabled: false }]), null, "two rows: unknown");
  assert.equal(UI.storedFrom({ message: "x" }), null, "an error body: unknown");
});

test("the RPC body is the target state and the trimmed note or null", () => {
  assert.deepEqual(UI.rpcBody(true, "  release and H17 green  "), { p_enabled: true, p_note: "release and H17 green" });
  assert.deepEqual(UI.rpcBody(false, ""), { p_enabled: false, p_note: null });
  assert.deepEqual(UI.rpcBody(false, "   "), { p_enabled: false, p_note: null });
  assert.deepEqual(UI.rpcBody(true, undefined), { p_enabled: true, p_note: null });
});

test("pillView shows the pill to Jason only, and offers a flip only when the stored state is known", () => {
  assert.deepEqual(UI.pillView(false, true), { show: true, state: "off", label: "L3 delegation OFF", canFlip: true, next: true });
  assert.deepEqual(UI.pillView(true, true), { show: true, state: "on", label: "L3 delegation ON", canFlip: true, next: false });
  assert.deepEqual(UI.pillView(null, true), { show: true, state: "unknown", label: "L3 delegation ?", canFlip: false, next: null });
  for (const stored of [true, false, null]) {
    const v = UI.pillView(stored, false);
    assert.equal(v.show, false, "not Jason: hidden");
    assert.equal(v.canFlip, false, "not Jason: no flip");
  }
  assert.equal(UI.pillView(false, "true" as unknown as boolean).show, false, "only a strict true counts as Jason");
});

test("the database's refusal text is what the user sees (SB-776)", () => {
  const src = code(read("delegation-toggle-ui.js"));
  assert.match(src, /b\.message \|\| b\.error_description \|\| b\.error \|\| b\.hint/);
  assert.match(src, /if \(!r\.ok\) throw new Error\(await dbMessage\(r, 'Switching delegation'\)\)/);
  assert.match(src, /err\.textContent = m/);
});

test("nothing is read for a session that is not Jason's", () => {
  const src = code(read("delegation-toggle-ui.js"));
  assert.match(src, /if \(!\(cfg && cfg\.isJason && cfg\.isJason\(\)\)\) \{ enabled = null; readErr = ''; render\(\); return; \}/);
});

test("cancel-ui.js loads delegation-toggle-ui.js once, and only the three boards load cancel-ui.js", () => {
  const src = code(read("cancel-ui.js"));
  assert.match(src, /querySelector\('script\[src\$="delegation-toggle-ui\.js"\]'\)\) return;/);
  assert.match(src, /s\.src = 'delegation-toggle-ui\.js';/);
  for (const other of ["oauth-consent.html", "article-studio/index.html", "reset-password.html"]) {
    assert.doesNotMatch(read(other), /cancel-ui\.js|delegation-toggle-ui\.js/, `${other} must not load the toggle module`);
  }
});

test("autoWire stands down when the pill exists and wraps the board's badge render", () => {
  const src = code(read("delegation-toggle-ui.js"));
  assert.match(src, /if \(!w\.document \|\| document\.getElementById\('jd-pill'\)\) return false;/);
  assert.match(src, /'renderNjBadge'/);
  assert.match(src, /'renderNeedsJasonBadge'/);
  assert.match(src, /w\[renderName\] = function/);
  assert.match(src, /p\.setAttribute\('data-sb874', 'delegation-toggle'\)/);
});

for (const file of BOARDS) {
  test(`${file} loads cancel-ui.js and still has every global the toggle's autoWire() reads`, () => {
    const src = read(file);
    assert.match(src, /<script src="cancel-ui\.js"><\/script>/);
    assert.match(src, /id="nj-badge"/);
    assert.match(src, /\nfunction (renderNjBadge|renderNeedsJasonBadge)\(\)/);
    assert.match(src, /\b(renderNjBadge|renderNeedsJasonBadge)\(\);/, "the board calls its badge render");
    assert.match(src, /\n(async )?function (hdr|getHeaders)\(/);
    assert.match(src, /\nfunction toast\(/);
    assert.match(src, /\nvar [^\n;]*\bisJason=false/);
    assert.doesNotMatch(src, /<script type="module"/, "autoWire needs the board's globals on window");
    assert.doesNotMatch(code(src), /jarvis_delegation_enabled|phb_set_jarvis_delegation/, `${file} must not touch the switch itself`);
  });
}

test("sw.js precaches delegation-toggle-ui.js and moved to jarvis-pwa-v17 or later", () => {
  const src = read("sw.js");
  assert.match(src, /'\.\/delegation-toggle-ui\.js'/);
  const m = src.match(/const CACHE_NAME = 'jarvis-pwa-v(\d+)';/);
  assert.ok(m, "CACHE_NAME is jarvis-pwa-v<N>");
  assert.ok(Number(m![1]) >= 17, `CACHE_NAME is v${m![1]}, expected v17 or later`);
});

// QA cbf6eea9 on PR #29: the confirm dialog defaults to the safe choice.
test("the dialog opens on Keep as is, and Enter in the note field never flips", () => {
  const src = code(read("delegation-toggle-ui.js"));
  assert.match(src, /document\.getElementById\('jd-keep'\)\.focus\(\);/, "Keep as is has focus on open");
  assert.doesNotMatch(src, /getElementById\('jd-note'\)\.focus\(\)/, "the note field is not focused on open");
  assert.doesNotMatch(src, /enterkeyhint/, "the note field carries no enterkeyhint");
  const noteHandler = src.match(/getElementById\('jd-note'\)\.addEventListener\('keydown', function \(e\) \{([\s\S]*?)\}\);/);
  assert.ok(noteHandler, "the note field has its keydown handler");
  assert.doesNotMatch(noteHandler![1], /flip/, "Enter in the note field does not call flip()");
  assert.match(noteHandler![1], /e\.key === 'Enter'\) e\.preventDefault\(\)/);
  // flip is reachable only as the Switch button's click handler (plus its own definition).
  const refs = src.match(/\bflip\b/g) || [];
  assert.equal(refs.length, 2, "flip appears only in its definition and the #jd-go click listener");
  assert.match(src, /getElementById\('jd-go'\)\.addEventListener\('click', flip\)/);
});
