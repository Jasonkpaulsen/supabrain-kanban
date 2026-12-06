/* SB-886 — Jason's level and category editor on the ticket sheet, shared by
   jarvis-dashboard.html, jarvis-pwa.html and index.html.
   Marker: sb886-authority-editor.

   Why: enforce_human_approval (GOV-001 / SB-802) lets only Jason's own Kanban
   login raise an approved ticket to L3/L4, and the board had no control for it.

   Loading and wiring follow delegation-toggle-ui.js (SB-874) and
   uat-signoff-ui.js (SB-803): cancel-ui.js, which exactly these three boards
   load, adds this script, and autoWire() puts an "Authority" section in the
   board's edit sheet (above the comments) and wraps the board's global
   openModal / openNewModal / closeModal. The board HTML is unchanged.

   Shown to Jason's login only (isJason, which each board sets from
   rpc/is_jason_session). For anyone else the section stays hidden and nothing
   is read.

   What it reads (Jason only): the live categories from authority_action_map
   (authority_action_map_read lets `authenticated` SELECT), and the ticket's row
   from work_items, so the sheet starts from what the server stored.

   What it writes: ONE PATCH of work_items?id=eq.<id> carrying only
   authority_level and/or action_category (whichever changed), after an explicit
   Save in a confirm dialog that opens on "Keep as is". Then it re-reads the row
   and shows what the server stored (enforce_authority_floor may raise a level
   below the category floor). No other write: no approval fields, no status, no
   meta, no RPC.

   Like the approve, sign-off and delegation controls, isJason only decides what
   is OFFERED; the database is the gate (enforce_human_approval,
   enforce_authority_floor, enforce_authority_governance), and a refusal is shown
   exactly as the database wrote it (SB-776). */
(function (root) {
  var LEVELS = [0, 1, 2, 3, 4];
  var CATS = '/rest/v1/authority_action_map?select=action_category,default_level&order=action_category';
  var ROW_SELECT = 'id,ticket_code,status,approval_status,approved_by,authority_level,action_category';
  var cfg = null, boxId = null, ticket = null, stored = null, cats = null, seq = 0, busy = false;

  function esc(s) {
    return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
  }

  /* ── Pure helpers (pinned by tests/unit/authority-editor.test.ts) ── */

  /* Shown to Jason's login only, and only for a stored ticket. */
  function sectionView(it, isJason) {
    return { show: isJason === true && !!(it && it.id) };
  }
  /* The category list from the read: [{category, level}] sorted, or null when
     the answer is not a list of rows carrying a category name. */
  function categoriesFrom(rows) {
    if (!Array.isArray(rows)) return null;
    var out = [];
    for (var i = 0; i < rows.length; i++) {
      var r = rows[i];
      if (!r || typeof r.action_category !== 'string' || !r.action_category) return null;
      out.push({ category: r.action_category, level: typeof r.default_level === 'number' ? r.default_level : null });
    }
    out.sort(function (a, b) { return a.category < b.category ? -1 : a.category > b.category ? 1 : 0; });
    return out;
  }
  /* A level from a <select> value: an integer 0..4, or null. */
  function levelFrom(v) {
    if (v === '' || v == null) return null;
    var n = Number(v);
    return LEVELS.indexOf(n) === -1 ? null : n;
  }
  /* The PATCH body: only the fields that changed, and only these two fields.
     null when nothing would change (then nothing is sent). */
  function patchBody(cur, rawLevel, rawCategory) {
    cur = cur || {};
    var body = {};
    var lvl = levelFrom(rawLevel);
    if (lvl !== null && lvl !== cur.authority_level) body.authority_level = lvl;
    var cat = rawCategory == null ? '' : String(rawCategory);
    if (cat && cat !== cur.action_category) body.action_category = cat;
    return Object.keys(body).length ? body : null;
  }
  /* SB-886 rework (Architect 2d2b64cc): a level/category change is pending when
     the selects differ from the stored row, which is exactly when patchBody would
     send something. The sheet's Save is blocked while this is non-null. */
  function pendingChange(cur, rawLevel, rawCategory) {
    return patchBody(cur, rawLevel, rawCategory);
  }
  /* The text shown in the Authority section and the toast when Save is blocked. */
  function blockedText(cur) {
    cur = cur || {};
    return 'Level/category not saved. Use Change… to save them, or set them back to the stored ' +
      lvlText(cur.authority_level) + ' · ' + (cur.action_category || 'no category') + '. Nothing was saved.';
  }
  /* The category floor the server applies (enforce_authority_floor), or null. */
  function floorFor(list, category) {
    var f = (list || []).filter(function (c) { return c.category === category; })[0];
    return f && typeof f.level === 'number' ? f.level : null;
  }
  function lvlText(v) { return v === null || v === undefined || v === '' ? 'L?' : 'L' + v; }
  /* SB-886 rework (JARVIS 2026-12-06, after Jason's 09:41 ET L4 -> L3 on SB-874):
     the Level choices for a category. A level below the category's minimum
     (authority_action_map.default_level, which enforce_authority_floor applies)
     is marked and disabled, except the stored level while the category is the
     stored one, so the selects can always be set back to what is stored. */
  function levelOptions(cur, category, list) {
    cur = cur || {};
    var floor = floorFor(list, category);
    return LEVELS.map(function (l) {
      var below = floor !== null && l < floor && !(l === cur.authority_level && category === cur.action_category);
      return { level: l, disabled: below, text: 'L' + l + (below ? ' (below the ' + category + ' minimum L' + floor + ')' : '') };
    });
  }
  /* The error toast when the re-read shows a higher level than requested and it is
     the category's minimum; null otherwise. */
  function floorText(body, now, list) {
    if (!body || !now || !('authority_level' in body)) return null;
    var floor = floorFor(list, now.action_category);
    if (floor === null || now.authority_level !== floor || !(now.authority_level > body.authority_level)) return null;
    return 'The ' + now.action_category + ' category has a minimum of L' + floor + '; the server kept L' + floor + '.';
  }

  /* The same reading of a PostgREST error body as dbMessage() on the boards. */
  async function dbMessage(r, what) {
    var raw = '';
    try { raw = await r.text(); } catch (e) { /* ignore */ }
    var m = '';
    try { var b = JSON.parse(raw); m = b.message || b.error_description || b.error || b.hint || ''; } catch (e) { /* not JSON */ }
    return m || (what + ' failed (HTTP ' + r.status + ')');
  }

  function injectCss() {
    if (document.getElementById('ae-ui-css')) return;
    var css =
      '.ae-s{margin-top:14px;border-top:1px solid var(--card-b,var(--divider,#2a2f42));padding-top:12px;min-width:0}' +
      '.ae-s h3{display:flex;align-items:center;flex-wrap:wrap;gap:6px;font-size:12px;font-weight:600;text-transform:uppercase;letter-spacing:.5px;color:var(--tx-m,var(--text-muted,#8b949e));margin:0 0 6px}' +
      '.ae-tag{font-size:10px;padding:1px 7px;border-radius:10px;text-transform:none;letter-spacing:0;color:#d29922;background:rgba(210,153,34,.15)}' +
      '.ae-sub{font-size:11px;line-height:1.45;color:var(--tx-m,var(--text-muted,#8b949e));margin-bottom:8px;overflow-wrap:anywhere}' +
      '.ae-row{display:flex;flex-wrap:wrap;gap:8px;align-items:flex-end}' +
      '.ae-f{display:flex;flex-direction:column;gap:3px;min-width:0}' +
      '.ae-f.ae-cat{flex:1 1 180px}' +
      '.ae-f label{font-size:11px;color:var(--tx-m,var(--text-muted,#8b949e))}' +
      '.ae-f select{box-sizing:border-box;max-width:100%;min-width:0;padding:8px 10px;background:var(--bg,#0d1117);border:1px solid var(--card-b,var(--card-border,#2a2f42));border-radius:8px;color:var(--tx,var(--text,#e6edf3));font-size:16px}' +
      '.ae-f.ae-cat select{width:100%}' +
      '.ae-btn{background:#d29922;border:1px solid transparent;color:#fff;border-radius:8px;padding:9px 14px;font-size:13px;cursor:pointer;min-height:40px}' +
      '.ae-btn:disabled{opacity:.45;cursor:not-allowed}' +
      '.ae-err{display:none;margin-top:8px;font-size:12px;color:var(--red,var(--accent-red,#f85149));overflow-wrap:anywhere}' +
      '.ae-err.open{display:block}' +
      '#ae-dlg-bg{position:fixed;inset:0;background:rgba(0,0,0,.55);display:none;align-items:center;justify-content:center;z-index:10001;padding:16px}' +
      '#ae-dlg-bg.open{display:flex}' +
      '#ae-dlg{background:var(--sf,var(--surface,#161b22));border:1px solid var(--card-b,var(--card-border,#2a2f42));border-radius:14px;width:100%;max-width:440px;padding:18px;color:var(--tx,var(--text,#e6edf3));box-sizing:border-box}' +
      '#ae-dlg h3{margin:0 0 6px;font-size:16px;overflow-wrap:anywhere}' +
      '#ae-dlg .ae-chg{font-family:"SF Mono",monospace;font-size:13px;line-height:1.6;margin-bottom:8px;overflow-wrap:anywhere}' +
      '#ae-dlg .ae-note{font-size:12px;line-height:1.45;color:var(--tx-m,var(--text-muted,#8b949e));margin-bottom:6px;overflow-wrap:anywhere}' +
      '#ae-dlg .ae-floor{color:#d29922}' +
      '#ae-dlg .ae-err{margin-top:10px}' +
      '#ae-dlg .ae-actions{display:flex;justify-content:flex-end;gap:8px;margin-top:14px;flex-wrap:wrap}' +
      '#ae-dlg .ae-keep{background:transparent;border:1px solid var(--card-b,var(--card-border,#2a2f42));color:var(--tx,var(--text,#e6edf3));border-radius:8px;padding:9px 14px;font-size:13px;cursor:pointer;min-height:40px}' +
      '#ae-dlg .ae-go{background:#d29922;border:1px solid transparent;color:#fff;border-radius:8px;padding:9px 14px;font-size:13px;cursor:pointer;min-height:40px}' +
      '#ae-dlg .ae-go:disabled{opacity:.45;cursor:not-allowed}' +
      '@media (max-width:600px){#ae-dlg-bg{align-items:flex-end;padding:0}#ae-dlg{max-width:none;border-radius:14px 14px 0 0}}';
    var st = document.createElement('style');
    st.id = 'ae-ui-css';
    st.textContent = css;
    document.head.appendChild(st);
  }

  function injectDialog() {
    if (document.getElementById('ae-dlg-bg')) return;
    var bg = document.createElement('div');
    bg.id = 'ae-dlg-bg';
    bg.innerHTML =
      '<div id="ae-dlg" role="dialog" aria-modal="true" aria-labelledby="ae-h" data-sb886="authority-dialog">' +
      '<h3 id="ae-h"></h3><div class="ae-chg" id="ae-chg"></div><div class="ae-note" id="ae-note"></div>' +
      '<div class="ae-err" id="ae-err" role="alert"></div>' +
      '<div class="ae-actions"><button type="button" class="ae-keep" id="ae-keep">Keep as is</button>' +
      '<button type="button" class="ae-go" id="ae-go">Save</button></div></div>';
    document.body.appendChild(bg);
    bg.addEventListener('click', function (e) { if (e.target === bg && !busy) close(); });
    document.getElementById('ae-keep').addEventListener('click', close);
    // As on PR #29 (QA cbf6eea9): the only way to save is an explicit click or tap
    // on Save, or Enter / Space while Save itself has focus (the button's own
    // activation, which arrives here as a click). Enter anywhere else in the
    // dialog does nothing, so a stray Enter can never change a level.
    document.getElementById('ae-go').addEventListener('click', save);
    bg.addEventListener('keydown', function (e) {
      if (e.key === 'Enter' && e.target && e.target.id !== 'ae-go' && e.target.id !== 'ae-keep') e.preventDefault();
    });
    // Capture phase, so the board's own Escape (which closes the whole sheet) does not also fire.
    root.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && bg.classList.contains('open')) {
        e.stopImmediatePropagation();
        if (!busy) close();
      }
    }, true);
  }

  function box() { return boxId ? document.getElementById(boxId) : null; }
  function isJ() { return !!(cfg && cfg.isJason && cfg.isJason()); }

  function render(msg) {
    var b = box();
    if (!b) return;
    if (!sectionView(ticket, isJ()).show) { b.style.display = 'none'; b.innerHTML = ''; return; }
    b.style.display = 'block';
    var h = '<h3>Authority <span class="ae-tag">Jason only</span></h3>';
    if (msg) { b.innerHTML = h + msg; return; }
    var s = stored || {};
    var lvlOpts = (s.authority_level === null || s.authority_level === undefined
      ? '<option value="" selected>L? (not set)</option>' : '') +
      levelOptions(s, s.action_category, cats).map(function (o) {
        return '<option value="' + o.level + '"' + (s.authority_level === o.level ? ' selected' : '') +
          (o.disabled ? ' disabled' : '') + '>' + esc(o.text) + '</option>';
      }).join('');
    var list = cats || [];
    var known = list.some(function (c) { return c.category === s.action_category; });
    var catOpts = (!s.action_category ? '<option value="" selected>(no category)</option>'
      : !known ? '<option value="' + esc(s.action_category) + '" selected>' + esc(s.action_category) + '</option>' : '') +
      list.map(function (c) {
        return '<option value="' + esc(c.category) + '"' + (c.category === s.action_category ? ' selected' : '') + '>' +
          esc(c.category) + (c.level === null ? '' : ' (L' + c.level + ')') + '</option>';
      }).join('');
    h += '<div class="ae-sub" id="ae-stored">Stored: ' + esc(lvlText(s.authority_level)) + ' · ' + esc(s.action_category || 'no category') +
      ' · approval ' + esc(s.approval_status || '?') + (s.approved_by ? ' by ' + esc(s.approved_by) : '') + '</div>' +
      '<div class="ae-row"><div class="ae-f ae-lvl"><label for="ae-level">Level</label><select id="ae-level">' + lvlOpts + '</select></div>' +
      '<div class="ae-f ae-cat"><label for="ae-cat">Category</label><select id="ae-cat">' + catOpts + '</select></div>' +
      '<button type="button" class="ae-btn" id="ae-change" data-sb886="change" disabled>Change…</button></div>' +
      '<div class="ae-err" id="ae-sec-err" role="alert"></div>';
    b.innerHTML = h;
    var lv = document.getElementById('ae-level'), ct = document.getElementById('ae-cat'), ch = document.getElementById('ae-change');
    var sync = function () { ch.disabled = busy || !patchBody(stored, lv.value, ct.value); };
    // A new category moves the minimum: re-mark the level choices (the selected one stays as chosen).
    var mark = function () {
      levelOptions(stored, ct.value, cats).forEach(function (o) {
        var op = lv.querySelector('option[value="' + o.level + '"]');
        if (op) { op.disabled = o.disabled; op.textContent = o.text; }
      });
    };
    lv.addEventListener('change', sync);
    ct.addEventListener('change', function () { mark(); sync(); });
    // Enter in a field never opens or saves anything.
    [lv, ct].forEach(function (el) {
      el.addEventListener('keydown', function (e) { if (e.key === 'Enter') e.preventDefault(); });
    });
    ch.addEventListener('click', openConfirm);
    sync();
  }

  async function load(it, mySeq) {
    var h = await cfg.headers();
    var reqs = [fetch(cfg.url + '/rest/v1/work_items?id=eq.' + encodeURIComponent(it.id) + '&select=' + ROW_SELECT, { headers: h })];
    if (!cats) reqs.push(fetch(cfg.url + CATS, { headers: h }));
    var res = await Promise.all(reqs);
    if (mySeq !== seq) return;
    if (!res[0].ok) throw new Error(await dbMessage(res[0], 'Reading the ticket'));
    if (res[1]) {
      if (!res[1].ok) throw new Error(await dbMessage(res[1], 'Reading the categories'));
      var list = categoriesFrom(await res[1].json());
      if (!list) throw new Error('Reading the categories: unexpected answer from authority_action_map');
      cats = list;
    }
    var rows = await res[0].json();
    if (mySeq !== seq) return;
    if (!Array.isArray(rows) || rows.length !== 1) throw new Error('Reading the ticket: expected one row, got ' + (Array.isArray(rows) ? rows.length : 'none'));
    stored = rows[0];
    render();
  }

  function openConfirm() {
    if (busy || !stored || !isJ()) return;
    var lv = document.getElementById('ae-level'), ct = document.getElementById('ae-cat');
    var body = patchBody(stored, lv.value, ct.value);
    if (!body) return;
    var code = stored.ticket_code || 'this ticket';
    var lines = [];
    if ('authority_level' in body) lines.push('Level: ' + lvlText(stored.authority_level) + ' → L' + body.authority_level);
    if ('action_category' in body) lines.push('Category: ' + (stored.action_category || 'none') + ' → ' + body.action_category);
    document.getElementById('ae-h').textContent = 'Change ' + code + '?';
    document.getElementById('ae-chg').innerHTML = lines.map(esc).join('<br>');
    var lvlAfter = 'authority_level' in body ? body.authority_level : stored.authority_level;
    var floor = floorFor(cats, 'action_category' in body ? body.action_category : stored.action_category);
    var note = 'Saves only ' + Object.keys(body).join(' and ') + ' on this ticket, from your login. The server checks it and may refuse.';
    var floorNote = (floor !== null && typeof lvlAfter === 'number' && lvlAfter < floor)
      ? '<div class="ae-floor">Below the category floor (L' + floor + '): the server raises it to L' + floor + '.</div>' : '';
    document.getElementById('ae-note').innerHTML = esc(note) + floorNote;
    var go = document.getElementById('ae-go');
    go.textContent = 'Save';
    go.disabled = false;
    go.dataset.body = JSON.stringify(body);
    var err = document.getElementById('ae-err');
    err.textContent = ''; err.classList.remove('open');
    document.getElementById('ae-dlg-bg').classList.add('open');
    // The safe choice has focus: Enter or Space straight after opening keeps the ticket as it is.
    document.getElementById('ae-keep').focus();
  }
  function close() {
    var bg = document.getElementById('ae-dlg-bg');
    if (bg) bg.classList.remove('open');
  }

  async function save() {
    if (busy || !stored || !isJ()) return;
    var go = document.getElementById('ae-go'), err = document.getElementById('ae-err');
    var body = null;
    try { body = JSON.parse(go.dataset.body || 'null'); } catch (e) { body = null; }
    // Only the two fields this control owns, whatever the dataset says.
    body = body ? patchBody(stored, body.authority_level, body.action_category) : null;
    if (!body) { close(); return; }
    if (cfg.offline && cfg.offline()) return;
    err.textContent = ''; err.classList.remove('open');
    busy = true; go.disabled = true;
    var t = stored, mySeq = seq;
    try {
      var h = await cfg.headers();
      var r = await fetch(cfg.url + '/rest/v1/work_items?id=eq.' + encodeURIComponent(t.id), {
        method: 'PATCH',
        headers: Object.assign({}, h, { 'Prefer': 'return=minimal' }),
        body: JSON.stringify(body),
      });
      if (!r.ok) throw new Error(await dbMessage(r, 'Changing the level'));
      close();
      busy = false;
      // Show what the server stored, not what was asked for.
      var rr = await fetch(cfg.url + '/rest/v1/work_items?id=eq.' + encodeURIComponent(t.id) + '&select=' + ROW_SELECT, { headers: await cfg.headers() });
      if (!rr.ok) throw new Error(await dbMessage(rr, 'Reading the ticket again'));
      var rows = await rr.json();
      var now = Array.isArray(rows) && rows.length === 1 ? rows[0] : null;
      if (!now) throw new Error('Saved, but reading the ticket again returned ' + (Array.isArray(rows) ? rows.length : 'no') + ' rows');
      var asked = Object.keys(body).every(function (k) { return now[k] === body[k]; });
      var unchanged = now.authority_level === t.authority_level && now.action_category === t.action_category;
      var summary = (now.ticket_code || 'Ticket') + ' is ' + lvlText(now.authority_level) + ' · ' + (now.action_category || 'no category');
      var floored = asked ? null : floorText(body, now, cats);
      if (asked) cfg.toast(summary, 'success', 4000);
      else if (floored) cfg.toast(floored, 'error', 8000);
      else if (unchanged) cfg.toast('The server did not change ' + (now.ticket_code || 'the ticket') + ': still ' + lvlText(now.authority_level) + ' · ' + (now.action_category || 'no category'), 'error', 8000);
      else cfg.toast(summary + ' (the server stored this, not what was asked)', 'error', 8000);
      if (mySeq === seq) {
        stored = now;
        var held = cfg.held && cfg.held();
        if (held && held.id === now.id) { held.authority_level = now.authority_level; held.action_category = now.action_category; }
        render();
      }
      if (cfg.reload) { try { await cfg.reload(); } catch (e) { /* the board shows its own load error */ } }
    } catch (e) {
      var m = e && e.message ? e.message : String(e);
      if (document.getElementById('ae-dlg-bg').classList.contains('open')) {
        err.textContent = m; err.classList.add('open');
        go.disabled = false;
      } else {
        var se = document.getElementById('ae-sec-err');
        if (se) { se.textContent = m; se.classList.add('open'); }
      }
      cfg.toast(m, 'error', 8000);
    }
    busy = false;
  }

  /* Edit-sheet wiring: shown for a stored ticket on Jason's login, hidden otherwise. */
  function syncModal(it, id) {
    seq++;
    boxId = id;
    close();
    var b = box();
    if (!b) return;
    ticket = it && it.id ? it : null;
    stored = null;
    if (!sectionView(ticket, isJ()).show) { b.style.display = 'none'; b.innerHTML = ''; return; }
    render('<div class="ae-sub">Loading…</div>');
    var mySeq = seq;
    load(ticket, mySeq).catch(function (e) {
      if (mySeq !== seq) return;
      render('<div class="ae-err open" role="alert">' + esc(e && e.message ? e.message : String(e)) + '</div>');
    });
  }

  /* SB-886 rework (Jason 2026-12-06 09:38 ET: Save said "Updated" but the level
     did not change; Architect 2d2b64cc). The sheet's Save (#btn-save on the PWA
     and index, #btn-save-modal on the dashboard) never sends authority_level or
     action_category; only Change… does. So while the Authority selects differ
     from the stored row on Jason's login, Save is blocked: this capture-phase
     listener on document runs before the board's own click handler on the
     button, stops it, and nothing is sent. The sheet stays open with its edits,
     the reason shows in the Authority section and as an error toast, and focus
     moves to Change…. Enter or Space on Save arrive as the same click.
     Otherwise (selects equal to stored, not Jason, a new ticket) it returns
     without acting and Save works as before. */
  function guardSave(e) {
    var t = e.target && e.target.closest ? e.target.closest('#btn-save, #btn-save-modal') : null;
    if (!t || !isJ() || !ticket || !stored) return;
    var b = box();
    if (!b || b.style.display === 'none') return;
    var lv = document.getElementById('ae-level'), ct = document.getElementById('ae-cat');
    if (!lv || !ct || !pendingChange(stored, lv.value, ct.value)) return;
    e.preventDefault();
    e.stopImmediatePropagation();
    var m = blockedText(stored);
    var se = document.getElementById('ae-sec-err');
    if (se) { se.textContent = m; se.classList.add('open'); }
    cfg.toast(m, 'error', 8000);
    var ch = document.getElementById('ae-change');
    if (ch) ch.focus();
  }

  function init(c) { cfg = c; injectCss(); injectDialog(); }

  /* The board globals this module reads. A board that lacks any of them is not
     wired, so a page other than the three boards is left alone. */
  function autoWire() {
    var w = root;
    if (!w.document || document.getElementById('m-auth')) return false;
    if (typeof w.openModal !== 'function' || typeof w.openNewModal !== 'function' || typeof w.closeModal !== 'function') return false;
    var headers = typeof w.hdr === 'function' ? w.hdr : (typeof w.getHeaders === 'function' ? w.getHeaders : null);
    var anchor = document.getElementById('cmt-s') || document.getElementById('comments-section');
    if (!headers || typeof w.toast !== 'function' || !anchor || !w.SB_CONFIG) return false;
    var b = document.createElement('div');
    b.className = 'ae-s';
    b.id = 'm-auth';
    b.setAttribute('data-sb886', 'authority-editor');
    b.style.display = 'none';
    anchor.parentNode.insertBefore(b, anchor);
    // The item the board's sheet holds: editItem (pwa, index) or editingItem (dashboard).
    var held = function () { return w.editItem || w.editingItem || null; };
    init({
      url: w.SB_CONFIG.url,
      headers: headers,
      toast: function (m, t, d) { w.toast(m, t || 'success', d); },
      offline: typeof w.offlineGuard === 'function' ? w.offlineGuard : function () {
        if (navigator.onLine === false) { w.toast('Offline — changes are locked', 'error'); return true; }
        return false;
      },
      isJason: function () { return w.isJason === true; },
      held: held,
      // A read: the board reloads its cards so the level shows everywhere.
      reload: typeof w.loadAll === 'function' ? function () { return w.loadAll(); } : null,
    });
    // Before the board's Save handler: blocks Save while a level/category change is pending.
    document.addEventListener('click', guardSave, true);
    var openModal = w.openModal, openNewModal = w.openNewModal, closeModal = w.closeModal;
    w.openModal = function (itemId) {
      var r = openModal.apply(this, arguments);   // sets the held item before its first await
      var it = held();
      syncModal(it && it.id === itemId ? it : null, 'm-auth');
      return r;
    };
    w.openNewModal = function () {
      var r = openNewModal.apply(this, arguments);
      syncModal(null, 'm-auth');
      return r;
    };
    w.closeModal = function () {
      var r = closeModal.apply(this, arguments);
      syncModal(null, 'm-auth');
      return r;
    };
    return true;
  }

  var api = {
    MARKER: 'sb886-authority-editor',
    LEVELS: LEVELS,
    init: init,
    syncModal: syncModal,
    autoWire: autoWire,
    sectionView: sectionView,
    categoriesFrom: categoriesFrom,
    levelFrom: levelFrom,
    patchBody: patchBody,
    pendingChange: pendingChange,
    blockedText: blockedText,
    levelOptions: levelOptions,
    floorText: floorText,
    floorFor: floorFor,
  };
  root.AuthorityEditorUI = api;
  if (typeof module !== 'undefined' && module.exports) module.exports = api;
  // The boards define their globals in inline scripts at the end of <body>, so
  // wire once parsing is done (this file may arrive before or after that).
  if (typeof document !== 'undefined') {
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', autoWire);
    else autoWire();
  }
})(typeof window !== 'undefined' ? window : globalThis);
