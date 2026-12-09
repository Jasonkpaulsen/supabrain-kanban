// SB-642 guard: Article Studio in-flight guards, the duplicate-set toast, the stars() clamp and the lean loads.
//
// Pins (client half; the partial unique index and the engagement_score CHECK are the Platform Engineer's
// migrations phb_sb_642_01/02 and are checked with SQL):
//   - AC1: createArticle, emptyTrash and requestNewImages run inside inFlight(), which disables the button
//     before the first await, returns at once while busy, and restores the button in a finally block;
//   - AC2 (client): requestNewImages maps error code 23505 to "A set is already requested";
//   - AC3: stars() (evaluated from the page source) clamps to an integer 0..5 and never throws, and renders
//     scores 1..5 exactly as the previous implementation did;
//   - AC5: no select('*') on articles or image_assets; the list select names no body or history column; the
//     sheet fetches body and history by id; the library is paged with range() at 24 and a Load more control;
//   - AC6: the SB-642 marker is present.
//
// Run:  node --experimental-strip-types --test tests/unit/article-studio-robust.test.ts

import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const HTML = readFileSync(join(ROOT, "article-studio", "index.html"), "utf8");
// Comments may name what the code must not do; code may not.
const code = (src: string) => src.replace(/\/\*[\s\S]*?\*\//g, "").replace(/^\s*\/\/.*$/gm, "").replace(/<!--[\s\S]*?-->/g, "");
const JS = code(HTML);

const starsSrc = HTML.match(/^function stars\(n\)\{.*\}$/m);
const stars = new Function(`${starsSrc ? starsSrc[0] : ""}; return stars;`)() as (n: unknown) => string;
const count = (out: string) => {
  const m = out.match(/^(★*)<span class="muted">(★*)<\/span>$/);
  assert.ok(m, `well-formed output: ${out}`);
  return [m[1].length, m[2].length];
};
const oldStars = (n: number) => { n = n || 0; return "★".repeat(n) + '<span class="muted">' + "★".repeat(5 - n) + "</span>"; };

test("AC3: stars() is a single-line function in the page", () => assert.ok(starsSrc, "function stars(n){...}"));

test("AC3: stars() clamps to an integer 0..5 and never throws", () => {
  const cases: Array<[unknown, number]> = [
    [-1, 0], [0, 0], [1, 1], [3, 3], [5, 5], [6, 5], [7.5, 5], [2.4, 2], [2.5, 3], [-0.4, 0],
    [null, 0], [undefined, 0], [NaN, 0], ["4", 4], ["junk", 0], [Infinity, 5], [-Infinity, 0], [1e9, 5], [-1e9, 0], [{}, 0], [[], 0],
  ];
  for (const [n, want] of cases) {
    let out = "";
    assert.doesNotThrow(() => { out = stars(n); }, `stars(${String(n)})`);
    assert.deepEqual(count(out), [want, 5 - want], `stars(${String(n)})`);
  }
});

test("AC3: scores 1..5 render exactly as before", () => {
  for (const n of [1, 2, 3, 4, 5]) assert.equal(stars(n), oldStars(n));
});

test("AC1: Create Draft, Empty Trash and Request set run inside the in-flight guard", () => {
  assert.match(JS, /async function inFlight\(key,btnId,label,fn\)\{if\(BUSY\[key\]\)return;BUSY\[key\]=true;/);
  const body = JS.match(/async function inFlight[\s\S]*?\n\s*try\{return await fn\(\);\}finally\{([^\n]*)\}\}/);
  assert.ok(body, "inFlight awaits fn inside try/finally");
  assert.match(body[1], /BUSY\[key\]=false;/);
  assert.match(body[1], /b\.disabled=false;/);
  assert.match(JS, /if\(b\)\{b\.disabled=true;if\(label\)b\.textContent=label;\}\s*try/, "disabled before the first await");
  assert.match(JS, /return inFlight\('create','createBtn','Creating…',createArticleNow\);/);
  assert.match(JS, /return inFlight\('trash','emptyTrashBtn','Emptying…',emptyTrashNow\);/);
  assert.match(JS, /async function requestNewImages\(articleId\)\{return inFlight\('req:'\+articleId,'reqBtn',null,/);
});

test("AC2 (client): 23505 on a set request shows the toast, not the raw error", () => {
  assert.match(JS, /if\(error\.code==='23505'\)\{toast\('A set is already requested'\);/);
});

test("AC5: no select('*') on articles or image_assets; the list names no body or history column", () => {
  assert.equal(/from\('(articles|image_assets)'\)\.select\('\*'\)/.test(JS), false);
  const cols = JS.match(/const LIST_COLS='([^']+)';/);
  assert.ok(cols, "LIST_COLS");
  const list = cols[1].split(",");
  for (const c of ["body_md", "feedback_history", "editorial_feedback", "meta"]) assert.equal(list.includes(c), false, `${c} not in the list`);
  for (const c of ["id", "title", "status", "engagement_score", "scheduled_for", "updated_at"]) assert.ok(list.includes(c), `${c} in the list`);
  assert.match(JS, /sb\.from\('articles'\)\.select\(LIST_COLS\)/);
  assert.match(JS, /const DETAIL_KEYS=\['body_md','feedback_history',/);
  assert.match(JS, /select\('id,updated_at,'\+DETAIL_KEYS\.join\(','\)\)\.eq\('id',id\)/, "detail fetched by id");
  assert.match(JS, /if\(!a\._full\)\{const f=await full\(id\);/, "the sheet waits for the detail before rendering");
});

test("AC5: write actions that extend history load the full row first", () => {
  // SB-637 removed the dead approve() (no caller, not in ACT_NAMES); the rest still load the full row first.
  for (const fn of ["sendRevision", "approveForWriting", "backToDraft", "trash", "restore", "confirmSchedule"]) {
    const re = new RegExp(`async function ${fn}\\([^)]*\\)\\{const a=await full\\(id\\);if\\(!a\\)return;`);
    assert.match(JS, re, fn);
  }
  assert.match(JS, /async function markPublished\(id\)\{[^\n]*const a=await full\(id\);if\(!a\)return;/);
});

test("AC5: the library and the picker are paged at 24 with Load more", () => {
  assert.match(JS, /const LIB_PAGE=24,/);
  assert.match(JS, /\.range\(from,from\+LIB_PAGE-1\)/);
  assert.match(JS, /\(page\.length<LIB_PAGE\?'':moreBtn\('libMore'\)\)/);
  assert.match(JS, /\(page\.length<LIB_PAGE\?'':moreBtn\('pickMore',articleId\)\)/);
  assert.match(JS, /class="btn-ghost" style="width:100%;/, "full-width btn-ghost");
});

test("SB-638 and SB-639 are intact", () => {
  assert.match(JS, /async function guardedPatch\(id,f\)\{const a=ARTICLES\.find\(x=>x\.id===id\);if\(!a\|\|!a\.updated_at\)return patch\(id,f\);const \{data,error\}=await sb\.from\('articles'\)\.update\(f\)\.eq\('id',id\)\.eq\('updated_at',a\.updated_at\)\.select\('id'\);/);
  assert.match(JS, /async function staleReload\(id\)\{/);
  assert.match(JS, /const httpsUrl=\(u\)=>/);
  assert.match(JS, /document\.addEventListener\('click',e=>\{const el=e\.target\.closest&&e\.target\.closest\('\[data-act\]'\);if\(!el\|\|el\.disabled\)return;const n=el\.dataset\.act;if\(!ACT_NAMES\.has\(n\)/);
});

test("AC6: the SB-642 marker is present", () => assert.ok(HTML.includes("SB-642")));
