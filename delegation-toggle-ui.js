/* SB-874 (kill switch, design 3.6) — the JARVIS L3 delegation switch on the
   board header, shared by jarvis-dashboard.html, jarvis-pwa.html and index.html.
   Marker: sb874-delegation-toggle.

   Loading and wiring follow uat-signoff-ui.js (SB-803): cancel-ui.js, which
   exactly these three boards load, adds this script, and autoWire() puts a
   small pill next to the Needs Jason badge and wraps the board's own badge
   render (renderNjBadge on the PWA and index, renderNeedsJasonBadge on the
   dashboard), which each board calls right after it sets isJason from
   rpc/is_jason_session. The board HTML is unchanged.

   What it shows: authority_levels.jarvis_delegation_enabled for level 3, read
   with the board's own session through the authority_levels_read policy. The
   pill is shown to Jason's login only; for anyone else it stays hidden and
   nothing is read.

   What it writes: nothing itself. A flip is ONE rpc/phb_set_jarvis_delegation
   call (p_enabled, p_note) from Jason's own login. That RPC checks
   is_jason_session, sets the level-3 row and writes its own governance_audit
   row; the database refuses every other session (42501) and the
   authority-table trigger refuses a direct write. Never a PATCH of
   authority_levels from here.

   Like the approve and sign-off buttons, isJason only decides what is OFFERED,
   the database is the gate, and a refusal is shown exactly as the database
   wrote it (SB-776). After a flip the state is re-read, so the pill shows what
   the server stored, not what was asked for. */
(function (root) {
  var RPC = 'phb_set_jarvis_delegation';
  var LEVEL = 3;
  var READ = '/rest/v1/authority_levels?level=eq.' + LEVEL + '&select=level,jarvis_delegation_enabled';
  var cfg = null, enabled = null, seq = 0, busy = false, readErr = '';

  function esc(s) {
    return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
  }

  /* What the pill shows. Pure, so the unit test can pin it. `enabled` is the
     stored value (true / false), or null while unread or unreadable: then no
     flip is offered, because the direction would be a guess. */
  function pillView(stored, isJason) {
    var known = stored === true || stored === false;
    return {
      show: isJason === true,
      state: !known ? 'unknown' : stored ? 'on' : 'off',
      label: !known ? 'L3 delegation ?' : stored ? 'L3 delegation ON' : 'L3 delegation OFF',
      canFlip: isJason === true && known,
      next: known ? !stored : null,
    };
  }
  /* The RPC body: the target state, and the note or null. */
  function rpcBody(next, rawNote) {
    var note = String(rawNote == null ? '' : rawNote).trim();
    return { p_enabled: next === true, p_note: note || null };
  }
  /* The level-3 row from the read, or null if the answer is not exactly one row
     carrying a boolean. */
  function storedFrom(rows) {
    if (!Array.isArray(rows) || rows.length !== 1) return null;
    var v = rows[0] && rows[0].jarvis_delegation_enabled;
    return v === true || v === false ? v : null;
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
    if (document.getElementById('jd-ui-css')) return;
    var css =
      '.jd-pill{display:none;align-items:center;gap:6px;font-size:10px;font-weight:700;letter-spacing:.5px;text-transform:uppercase;padding:5px 8px;border-radius:6px;border:1px solid var(--card-b,var(--card-border,#2a2f42));background:transparent;color:var(--tx-m,var(--text-muted,#8b949e));font-family:"SF Mono",monospace;cursor:pointer;min-height:30px;white-space:nowrap}' +
      '.jd-pill.show{display:inline-flex}' +
      '.jd-pill .jd-dot{width:8px;height:8px;border-radius:50%;background:#6e7681;flex:none}' +
      '.jd-pill[data-state="on"]{border-color:rgba(63,185,80,.5);background:rgba(63,185,80,.14);color:#3fb950}' +
      '.jd-pill[data-state="on"] .jd-dot{background:#3fb950}' +
      '.jd-pill[data-state="unknown"]{border-style:dashed}' +
      '.jd-pill:disabled{opacity:.6;cursor:progress}' +
      '@media (max-width:420px){.jd-pill .jd-long{display:none}}' +
      '#jd-dlg-bg{position:fixed;inset:0;background:rgba(0,0,0,.55);display:none;align-items:center;justify-content:center;z-index:10000;padding:16px}' +
      '#jd-dlg-bg.open{display:flex}' +
      '#jd-dlg{background:var(--sf,var(--surface,#161b22));border:1px solid var(--card-b,var(--card-border,#2a2f42));border-radius:14px;width:100%;max-width:440px;padding:18px;color:var(--tx,var(--text,#e6edf3));box-sizing:border-box}' +
      '#jd-dlg h3{margin:0 0 4px;font-size:16px}' +
      '#jd-dlg .jd-sub{font-size:12px;line-height:1.45;color:var(--tx-m,var(--text-muted,#8b949e));margin-bottom:12px;overflow-wrap:anywhere}' +
      '#jd-dlg label{display:block;font-size:12px;color:var(--tx-m,var(--text-muted,#8b949e));margin-bottom:4px}' +
      '#jd-dlg input{width:100%;box-sizing:border-box;padding:10px 12px;background:var(--bg,#0d1117);border:1px solid var(--card-b,var(--card-border,#2a2f42));border-radius:8px;color:var(--tx,var(--text,#e6edf3));font-size:16px}' +
      '#jd-dlg .jd-err{display:none;margin-top:10px;font-size:12px;color:var(--red,var(--accent-red,#f85149));overflow-wrap:anywhere}' +
      '#jd-dlg .jd-err.open{display:block}' +
      '#jd-dlg .jd-actions{display:flex;justify-content:flex-end;gap:8px;margin-top:14px;flex-wrap:wrap}' +
      '#jd-dlg .jd-keep{background:transparent;border:1px solid var(--card-b,var(--card-border,#2a2f42));color:var(--tx,var(--text,#e6edf3));border-radius:8px;padding:9px 14px;font-size:13px;cursor:pointer}' +
      '#jd-dlg .jd-go{border:1px solid transparent;color:#fff;border-radius:8px;padding:9px 14px;font-size:13px;cursor:pointer;background:#6e7681}' +
      '#jd-dlg .jd-go[data-next="on"]{background:#3fb950}' +
      '#jd-dlg .jd-go:disabled{opacity:.45;cursor:not-allowed}' +
      '@media (max-width:600px){#jd-dlg-bg{align-items:flex-end;padding:0}#jd-dlg{max-width:none;border-radius:14px 14px 0 0}}';
    var st = document.createElement('style');
    st.id = 'jd-ui-css';
    st.textContent = css;
    document.head.appendChild(st);
  }

  function injectDialog() {
    if (document.getElementById('jd-dlg-bg')) return;
    var bg = document.createElement('div');
    bg.id = 'jd-dlg-bg';
    bg.innerHTML =
      '<div id="jd-dlg" role="dialog" aria-modal="true" aria-labelledby="jd-h" data-sb874="delegation-dialog">' +
      '<h3 id="jd-h"></h3><div class="jd-sub" id="jd-sub"></div>' +
      '<label for="jd-note">Note for the audit record (optional)</label>' +
      '<input id="jd-note" maxlength="400" autocomplete="off">' +
      '<div class="jd-err" id="jd-err" role="alert"></div>' +
      '<div class="jd-actions"><button type="button" class="jd-keep" id="jd-keep">Keep as is</button>' +
      '<button type="button" class="jd-go" id="jd-go"></button></div></div>';
    document.body.appendChild(bg);
    bg.addEventListener('click', function (e) { if (e.target === bg) close(); });
    document.getElementById('jd-keep').addEventListener('click', close);
    // QA cbf6eea9 on PR #29: the only way to flip is an explicit click or tap on
    // Switch, or Enter / Space while Switch itself has focus (the button's own
    // activation, which arrives here as a click). Enter in the note field does
    // nothing, so a stray Enter can never switch delegation.
    document.getElementById('jd-go').addEventListener('click', flip);
    document.getElementById('jd-note').addEventListener('keydown', function (e) {
      if (e.key === 'Enter') e.preventDefault();
    });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && bg.classList.contains('open') && !busy) close();
    });
  }

  function pill() { return document.getElementById('jd-pill'); }

  function render() {
    var p = pill();
    if (!p) return;
    var isJ = !!(cfg && cfg.isJason && cfg.isJason());
    var v = pillView(enabled, isJ);
    p.classList.toggle('show', v.show);
    p.setAttribute('data-state', v.state);
    p.setAttribute('aria-hidden', v.show ? 'false' : 'true');
    p.title = !v.show ? '' : v.state === 'unknown'
      ? 'Could not read the JARVIS L3 delegation switch' + (readErr ? ': ' + readErr : '') + '. Tap to read it again.'
      : 'JARVIS L3 delegation is ' + (v.state === 'on' ? 'ON' : 'OFF') + '. Tap to switch it ' + (v.next ? 'ON' : 'OFF') + '.';
    // Phones show "L3 OFF"; the title and the dialog carry the full wording.
    p.setAttribute('aria-label', v.show ? v.label : '');
    p.innerHTML = '<span class="jd-dot"></span><span>L3 <span class="jd-long">delegation </span>' +
      (v.state === 'on' ? 'ON' : v.state === 'off' ? 'OFF' : '?') + '</span>';
  }

  /* Read the stored switch. Only for Jason's login: anyone else sees nothing,
     so nothing is read. */
  async function read() {
    var mySeq = ++seq;
    if (!(cfg && cfg.isJason && cfg.isJason())) { enabled = null; readErr = ''; render(); return; }
    try {
      var h = await cfg.headers();
      var r = await fetch(cfg.url + READ, { headers: h });
      if (!r.ok) throw new Error(await dbMessage(r, 'Reading the delegation switch'));
      var rows = await r.json();
      if (mySeq !== seq) return;
      enabled = storedFrom(rows);
      readErr = enabled === null ? 'expected one level-3 row' : '';
    } catch (e) {
      if (mySeq !== seq) return;
      enabled = null;
      readErr = e && e.message ? e.message : String(e);
    }
    render();
  }

  function open() {
    if (busy) return;
    var v = pillView(enabled, !!(cfg && cfg.isJason && cfg.isJason()));
    if (!v.show) return;
    if (!v.canFlip) { read(); return; }   // unknown: read again, never guess a direction
    var on = v.next === true;
    document.getElementById('jd-h').textContent = on ? 'Switch JARVIS L3 delegation ON?' : 'Switch JARVIS L3 delegation OFF?';
    document.getElementById('jd-sub').textContent = (on
      ? 'Currently OFF. When ON, JARVIS may decide L3 items in the categories delegated to it.'
      : 'Currently ON. When OFF, JARVIS decides no L3 items; they wait for you.') +
      ' This calls ' + RPC + ' from your login, which records the change in governance_audit.';
    var go = document.getElementById('jd-go');
    go.textContent = on ? 'Switch ON' : 'Switch OFF';
    go.setAttribute('data-next', on ? 'on' : 'off');
    go.disabled = false;
    var err = document.getElementById('jd-err');
    err.textContent = ''; err.classList.remove('open');
    document.getElementById('jd-note').value = '';
    document.getElementById('jd-dlg-bg').classList.add('open');
    // The safe choice has focus: Enter or Space straight after opening keeps the switch as it is.
    document.getElementById('jd-keep').focus();
  }
  function close() {
    document.getElementById('jd-dlg-bg').classList.remove('open');
  }

  async function flip() {
    if (busy) return;
    var v = pillView(enabled, !!(cfg && cfg.isJason && cfg.isJason()));
    if (!v.canFlip) return;
    if (cfg.offline && cfg.offline()) return;
    var go = document.getElementById('jd-go'), err = document.getElementById('jd-err'), p = pill();
    err.textContent = ''; err.classList.remove('open');
    busy = true; go.disabled = true; if (p) p.disabled = true;
    try {
      var h = await cfg.headers();
      var r = await fetch(cfg.url + '/rest/v1/rpc/' + RPC, {
        method: 'POST', headers: h,
        body: JSON.stringify(rpcBody(v.next, document.getElementById('jd-note').value)),
      });
      if (!r.ok) throw new Error(await dbMessage(r, 'Switching delegation'));
      var out = (await r.json()) || {};
      close();
      cfg.toast('JARVIS L3 delegation switched ' + (out.jarvis_delegation_enabled === true ? 'ON' : 'OFF') +
        ' (was ' + (out.was === true ? 'ON' : out.was === false ? 'OFF' : '?') + ')', 'success', 4000);
      await read();   // show what the server stored
    } catch (e) {
      var m = e && e.message ? e.message : String(e);
      err.textContent = m; err.classList.add('open');
      cfg.toast(m, 'error', 8000);
      go.disabled = false;
    }
    busy = false;
    if (p) p.disabled = false;
  }

  function init(c) {
    cfg = c;
    injectCss();
    injectDialog();
    var p = pill();
    if (p) p.addEventListener('click', open);
    render();
  }

  /* The board globals this module reads. A board that lacks any of them is not
     wired, so a page other than the three boards is left alone. */
  function autoWire() {
    var w = root;
    if (!w.document || document.getElementById('jd-pill')) return false;
    var badge = document.getElementById('nj-badge');
    var renderName = typeof w.renderNjBadge === 'function' ? 'renderNjBadge'
      : (typeof w.renderNeedsJasonBadge === 'function' ? 'renderNeedsJasonBadge' : null);
    var headers = typeof w.hdr === 'function' ? w.hdr : (typeof w.getHeaders === 'function' ? w.getHeaders : null);
    if (!badge || !renderName || !headers || typeof w.toast !== 'function' || !w.SB_CONFIG) return false;
    var p = document.createElement('button');
    p.type = 'button';
    p.id = 'jd-pill';
    p.className = 'jd-pill';
    p.setAttribute('data-sb874', 'delegation-toggle');
    badge.parentNode.insertBefore(p, badge);
    init({
      url: w.SB_CONFIG.url,
      headers: headers,
      toast: function (m, t, d) { w.toast(m, t || 'success', d); },
      offline: typeof w.offlineGuard === 'function' ? w.offlineGuard : function () {
        if (navigator.onLine === false) { w.toast('Offline — changes are locked', 'error'); return true; }
        return false;
      },
      isJason: function () { return w.isJason === true; },
    });
    // The board calls its badge render right after it sets isJason on every load.
    var orig = w[renderName];
    w[renderName] = function () {
      var r = orig.apply(this, arguments);
      read();
      return r;
    };
    read();   // a board that loaded before this script arrived
    return true;
  }

  var api = {
    RPC: RPC,
    LEVEL: LEVEL,
    MARKER: 'sb874-delegation-toggle',
    init: init,
    read: read,
    autoWire: autoWire,
    pillView: pillView,
    rpcBody: rpcBody,
    storedFrom: storedFrom,
  };
  root.DelegationToggleUI = api;
  if (typeof module !== 'undefined' && module.exports) module.exports = api;
  if (typeof document !== 'undefined') {
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', autoWire);
    else autoWire();
  }
})(typeof window !== 'undefined' ? window : globalThis);
