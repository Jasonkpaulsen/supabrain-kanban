// SB-640 guard: Article Studio's supabase-js is vendored, pinned and in the service-worker shell,
// and the app is read only while offline.
//
// Pins:
//   - AC1: article-studio/index.html loads supabase-js from a same-origin file named for one exact
//     version, that version is the one package-lock.json pins (what the e2e tests run), the file is
//     byte-identical to that release's dist/umd/supabase.js (sha256 below; the e2e spec also compares
//     it with node_modules), the script tag's SRI hash matches the file, and no cdn.jsdelivr.net
//     reference remains;
//   - AC2: article-studio/sw.js SHELL lists the vendored file exactly as index.html references it;
//   - AC3: every write action named in the spec is in WRITE_ACTS, Create Draft and Empty Trash carry
//     data-write, the click dispatcher refuses write actions offline, and the online handler re-runs
//     applyOffline (no reload);
//   - AC4: the banner never says "last loaded data"; it uses the design note's two texts;
//   - AC5: article-studio CACHE is v9 or later, root CACHE_NAME is v21 or later, marker SB-640.
//
// Run:  node --experimental-strip-types --test tests/unit/article-studio-offline.test.ts

import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync, existsSync } from "node:fs";
import { createHash } from "node:crypto";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const read = (p: string) => readFileSync(join(ROOT, p), "utf8");
const HTML = read("article-studio/index.html");
const SW = read("article-studio/sw.js");
// sha256 of dist/umd/supabase.js in the npm tarball @supabase/supabase-js@2.112.3
// (tarball integrity sha512-Jv1bxVQm... as in package-lock.json).
const UMD_SHA256 = "ec004176d101aec77aeef266aa1c94411287fe2039c65ea5f6c72f5e14b3847d";

const scriptTag = () => {
  const m = HTML.match(/<script src="\.\/(vendor\/supabase-js-(\d+\.\d+\.\d+)\.umd\.js)" integrity="(sha384-[A-Za-z0-9+/=]+)"><\/script>/);
  assert.ok(m, "a same-origin <script> for vendor/supabase-js-<x.y.z>.umd.js with an integrity attribute");
  return { path: m[1], version: m[2], integrity: m[3] };
};

test("AC1: no cdn.jsdelivr.net reference in article-studio/index.html", () => {
  assert.equal(HTML.includes("cdn.jsdelivr.net"), false);
  assert.equal(/<script[^>]+src="https?:/i.test(HTML), false, "no cross-origin script at all");
});

test("AC1: the vendored version is the one package-lock.json pins for the e2e tests", () => {
  const { version } = scriptTag();
  const lock = JSON.parse(read("package-lock.json"));
  assert.equal(lock.packages["node_modules/@supabase/supabase-js"].version, version);
  assert.match(HTML, new RegExp(`pinned to ${version.replace(/\./g, "\\.")}`), "the version is recorded in a comment");
});

test("AC1: the vendored file is the release's UMD bundle, byte for byte, and its SRI hash matches", () => {
  const { path, integrity } = scriptTag();
  const file = join(ROOT, "article-studio", path);
  assert.ok(existsSync(file), `${path} exists`);
  const buf = readFileSync(file);
  assert.equal(createHash("sha256").update(buf).digest("hex"), UMD_SHA256);
  assert.equal(integrity, "sha384-" + createHash("sha384").update(buf).digest("base64"));
});

test("AC2: the vendored file is in the service-worker SHELL exactly as index.html references it", () => {
  const { path } = scriptTag();
  const m = SW.match(/const SHELL = \[([^\]]*)\];/);
  assert.ok(m, "SHELL array");
  const shell = m[1].split(",").map((s) => s.trim().replace(/^'|'$/g, ""));
  assert.ok(shell.includes("./" + path), `SHELL has ./${path}`);
  for (const f of ["./", "./index.html", "./config.js"]) assert.ok(shell.includes(f), `SHELL keeps ${f}`);
});

test("AC3: every write action is offline-guarded; reads are not", () => {
  const m = HTML.match(/const WRITE_ACTS=new Set\(\[([^\]]*)\]\);/);
  assert.ok(m, "WRITE_ACTS");
  const writes = m[1].split(",").map((s) => s.trim().replace(/^'|'$/g, ""));
  // create, save text, approve, revise, schedule, trash, restore, delete, image accept/save/reject/request
  // (empty trash and create are data-write buttons, checked below).
  for (const w of ["saveBody", "approveForWriting", "sendRevision", "backToDraft", "markPublished", "confirmScheduleAt",
    "customSchedule", "trash", "restore", "destroy", "acceptImage", "saveImage", "rejectImage", "requestNewImages",
    "useLibraryImage", "deleteImage"]) assert.ok(writes.includes(w), `${w} is a write action`);
  for (const r of ["openSheet", "openSchedule", "openLibraryPicker"]) assert.equal(writes.includes(r), false, `${r} stays a read`);
  // Every data-act name in ACT_NAMES is either a known write or a known read: a new act must be classified.
  const acts = HTML.match(/const ACT_NAMES=new Set\(\[([^\]]*)\]\);/)![1].split(",").map((s) => s.trim().replace(/^'|'$/g, ""));
  const reads = new Set(["openSheet", "openSchedule", "openLibraryPicker", "libMore", "pickMore"]);
  for (const a of acts) assert.ok(writes.includes(a) || reads.has(a), `${a} is classified as read or write`);
  assert.match(HTML, /id="createBtn" data-write/);
  assert.match(HTML, /id="emptyTrashBtn" data-write/);
  assert.match(HTML, /if\(WRITE_ACTS\.has\(n\)&&offlineRefuse\(\)\)return;/, "dispatcher refuses writes offline");
  assert.match(HTML, /async function emptyTrash\(\)\{if\(offlineRefuse\(\)\)return;/);
  assert.match(HTML, /async function createArticle\(\)\{\s*if\(offlineRefuse\(\)\)return;/);
  assert.match(HTML, /window\.addEventListener\('online',\(\)=>\{NET_DOWN=false;applyOffline\(\);/, "online re-enables without a reload");
  assert.match(HTML, /const isOffline=\(\)=>navigator\.onLine===false\|\|NET_DOWN;/, "a network failure counts as offline");
  assert.match(HTML, /el\.setAttribute\('title','Offline'\)/, "disabled controls carry title=Offline");
  assert.equal(/location\.reload/.test(HTML), false, "no full page reload");
});

test("AC4: the offline banner states what is available", () => {
  assert.equal(HTML.includes("last loaded data"), false);
  assert.ok(HTML.includes("Offline — connect to load articles"));
  assert.ok(HTML.includes("Offline — read only, changes are disabled"));
});

test("AC5: caches bumped and the SB-640 marker is present", () => {
  const a = SW.match(/const CACHE = 'article-studio-v(\d+)';/);
  assert.ok(a && Number(a[1]) >= 9, "article-studio CACHE v9 or later");
  const r = read("sw.js").match(/const CACHE_NAME = 'jarvis-pwa-v(\d+)';/);
  assert.ok(r && Number(r[1]) >= 21, "root CACHE_NAME v21 or later");
  assert.ok(HTML.includes("SB-640"));
});
