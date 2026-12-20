-- ============================================================================
-- SB-917 migration_PROD.sql: sb917_misfile_suspects_view, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-13.
-- SB-917 guard: new read-only view public.v_sb_misfile_suspects (viewdef ac4a6ac2, security_invoker, no anon/authenticated SELECT) listing SB tickets that look like another project's work. No existing object changed.
-- Design: sprint_l3/SB-917/spec-2026-12-13.md d5d040b5 section 4 (Process Engineer 91ed8088); rule adopted by Jason 2026-12-13 19:20 ET (governance_audit 344f0cec); build authority Jason 2026-12-13 19:58 ET (words/jason-2026-12-13-1958-tonight.txt bcad998c). Built from process/package-template (SB-887). Basis words.
-- Order: authority (words) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb917_misfile_suspects_view with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-917', true);

-- WORDS (basis words, as SB-889; template v2, SB-911: apply window of up to 72 h named in the quote, stop revokes): Jason's own words recorded with public.audit_record_jason_decision on SB-917, for an
-- L4 change that touches no ddl_guard-protected object. Fill the two bracketed placeholders with fill.py.
do $words$
declare
  v_quote text := nullif($w$I approve the SB-917 production apply of sprint_l3/SB-917/guard (md5sums.txt af5beb1e, MANIFEST.txt 0b8f370b): migration_PROD.sql md5 dedcbd8f, after JARVIS mirrors TEST versions 20261214012421, 20261214012603 and 20261214012643 (sb917_misfile_suspects_view_reapply4, TEST stored 9421f82f), creating the read-only view public.v_sb_misfile_suspects from absent to ac4a6ac2 (no anon or authenticated SELECT); if it lists wrongly or errors, roll back with rollback_PROD.sql md5 96537213, which makes it an inert empty view (1dff06e6); this line is good for 72 hours.$w$, '<JASON' || '_APPLY_WORDS>');
  v_said  timestamptz := '2026-12-14T00:08:00-05:00'::timestamptz;
  v_id    uuid;
  v_wins  integer[];
  v_hours integer;
begin
  if public.is_blank_text(v_quote) then
    raise exception 'SB-917: migration_PROD.sql is not filled with Jason''s words. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-917', 'ac4a6ac2']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-917: migration_PROD.sql: Jason''s words must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-917', 'ac4a6ac2'], ', ') using errcode = '22023';
  end if;
  -- ===== SB-911 APPLY WINDOW (package template v2) =====
  -- The apply window the quote names (fill.py WINDOW_RX, the same three patterns byte for byte), else 24 h. Two different
  -- windows, or one outside 1..72 h, refuse (never clipped). Then a stop Jason recorded on SB-917 after said_at refuses.
  select pg_catalog.array_agg(distinct m.a[1]::integer order by m.a[1]::integer) into v_wins
    from pg_catalog.unnest(array[
           '(?<![a-z0-9])(?:good|valid) for ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9])window of ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9.])([0-9]{1,3})(?: |-)?(?:h|hr|hour) (?:apply )?window(?![a-z0-9])']) p (rx)
         cross join lateral pg_catalog.regexp_matches(pg_catalog.lower(v_quote), p.rx, 'g') m (a);
  if pg_catalog.cardinality(v_wins) > 1 then
    raise exception 'SB-917: migration_PROD.sql: the quote names more than one apply window (% h). Nothing was applied.', pg_catalog.array_to_string(v_wins, ' h, ') using errcode = '22023';
  end if;
  v_hours := coalesce(v_wins[1], 24);
  if v_hours < 1 or v_hours > 72 then
    raise exception 'SB-917: migration_PROD.sql: the quote names an apply window of % h; the most is 72 h (refused, not clipped). Nothing was applied.', v_hours using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - pg_catalog.make_interval(hours => v_hours) then
    raise exception 'SB-917: migration_PROD.sql: said_at % is not within the last % hours (the apply window) and at most 5 minutes ahead. Nothing was applied.', v_said, v_hours using errcode = '22023';
  end if;
  if exists (select 1 from public.governance_audit s
              where s.work_item_id = '2b55f52b-2325-481f-a536-716daa1c5e5f'::uuid and s.decided_by = 'Jason Paulsen' and s.created_at > v_said
                and (s.decision in ('revoked', 'stop', 'stopped', 'un_approve', 'rejected', 'cancelled')
                     or s.notes ~* ('quote: *stop +' || 'SB-917' || '(?![0-9])'))) then
    raise exception 'SB-917: migration_PROD.sql: a stop by Jason on SB-917 is recorded after said_at %; the words no longer authorise an apply. Nothing was applied.', v_said using errcode = '42501';
  end if;
  -- ===== SB-911 END APPLY WINDOW =====
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-917: migration_PROD.sql: production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  v_id := public.audit_record_jason_decision('2b55f52b-2325-481f-a536-716daa1c5e5f'::uuid, 3, 'schema_change_minor', 'approved', v_quote, v_said,
                                             'SB-917 production apply: migration_PROD.sql');
  perform pg_catalog.set_config('sb887.words_audit', v_id::text, true);
  perform pg_catalog.set_config('sb887.words_quote', v_quote, true);
  raise notice 'SB-917 words recorded: governance_audit %', v_id;
end
$words$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-917: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-917: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-917: migration_PROD.sql refused, the production guard stack is not ddl_guard 3faabe36 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
  end if;
end
$envgate$;

-- ===== F1 SB-868 PRE-APPLY (package template fixed block F1, apply variant) =====
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = '9421f82fd5ff699940273165320a77bf'
     and l.migration_name ~ '^sb917_misfile_suspects_view(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-917): no TEST migration with stored md5 9421f82f named like ^sb917_misfile_suspects_view(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb917_misfile_suspects_view_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-917): TEST was rolled back after % (%); re-apply on TEST (sb917_misfile_suspects_view_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-917): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb917_misfile_suspects_view (SB-917 section 4 guard). One new read-only view, no existing object changed, no trigger, no DROP:
--   public.v_sb_misfile_suspects (pg_get_viewdef md5 ac4a6ac2), security_invoker = true, SELECT revoked from public, anon, authenticated.
--   It lists open or 7-day-new SB tickets that look like another project's work (R1 agent not in SB, R2 another
--   project's management role, R3 another project's ticket code, R4 known-risk generator), skipping meta.platform_for,
--   meta.misfile_reviewed = true, platform action categories and cancelled tickets re-homed into another project (QA D1).
--   A warning list for the SupaBrain Operations PM, never a refusal.
-- Starting state: absent, or (after a rollback) the inert view 1dff06e6.
set local lock_timeout = '5s';
do $preflight$
declare
  v_bad text[] := '{}';
  v_v text := coalesce((select pg_catalog.md5(pg_catalog.pg_get_viewdef(pg_catalog.to_regclass('public.v_sb_misfile_suspects'), true))), 'absent');
begin
  if v_v not in ('absent', '1dff06e67d45d05bd0fe65966342edc4') then
    v_bad := v_bad || ('public.v_sb_misfile_suspects is ' || v_v || ', not absent or the inert view 1dff06e6');
  end if;
  if pg_catalog.to_regclass('public.v_sb_misfile_suspects') is not null
     and (select c.relkind from pg_catalog.pg_class c where c.oid = pg_catalog.to_regclass('public.v_sb_misfile_suspects')) <> 'v' then
    v_bad := v_bad || 'public.v_sb_misfile_suspects exists and is not a view'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-917 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
end
$preflight$;

create or replace view public.v_sb_misfile_suspects
 with (security_invoker = true)
as
with keys as (
  -- every other project's ticket key (SB's own key excluded; TEST calls the SB project TOPS)
  select distinct p.user_id, p.project_key
    from public.projects p
   where p.project_key ~ '^[A-Za-z0-9]+$'
     and p.project_key is distinct from (select s.project_key from public.projects s where s.id = 'a07a7f3d-722f-468f-81fa-84e2c5fba704'::uuid)
), cand as (
  select w.id, w.user_id, w.project_id, w.ticket_code, w.status, w.created_at, w.title, w.assignee, w.assigned_agent_id, w.meta
    from public.work_items w
   where w.project_id = 'a07a7f3d-722f-468f-81fa-84e2c5fba704'::uuid
     and not coalesce(w.archived, false)
     and (w.status not in ('done', 'cancelled') or w.created_at > now() - interval '7 days')
     and coalesce(w.meta ->> 'platform_for', '') = ''
     and coalesce(w.meta ->> 'misfile_reviewed', '') <> 'true'
     and coalesce(w.action_category, '') !~ '^(schema_change|heartbeat|agent_config|backup|security_hardening|governance)'
     -- QA D1: a cancelled ticket re-homed into another project (cancel_replaced_by there, spec 3a) needs no action
     and not (w.status = 'cancelled'
              and exists (select 1 from public.work_items rh where rh.id = w.cancel_replaced_by and rh.project_id <> w.project_id))
)
select c.id as work_item_id, c.user_id, c.ticket_code, c.status, c.created_at, c.title, c.assignee, c.assigned_agent_id,
       c.meta ->> 'generated_by' as generated_by, r.reasons
  from cand c
  cross join lateral (
    select array_remove(array[
      case when c.assigned_agent_id is not null
             and exists (select 1 from public.agents a where a.id = c.assigned_agent_id and coalesce(a.meta ->> 'tier', '') <> 'system')
             and not exists (select 1 from public.agent_projects ap where ap.agent_id = c.assigned_agent_id and ap.project_id = c.project_id)
           then 'R1_assigned_agent_not_in_sb' end,
      case when exists (select 1 from public.agents a
                         where a.name = c.assignee and a.meta ->> 'tier' = 'management'
                           and exists (select 1 from public.agent_projects ap where ap.agent_id = a.id)
                           and not exists (select 1 from public.agent_projects ap where ap.agent_id = a.id and ap.project_id = c.project_id))
           then 'R2_assignee_other_project_role' end,
      case when exists (select 1 from keys k
                         where k.user_id = c.user_id
                           and (coalesce(c.title, '') || ' ' || coalesce(c.meta ->> 'upstream_ticket', '') || ' ' || coalesce(c.meta ->> 'tickets', ''))
                               ~ ('(^|[^A-Za-z0-9-])' || k.project_key || '-[0-9]+'))
           then 'R3_other_project_ticket_ref' end,
      case when coalesce(c.meta ->> 'generated_by', '') in ('weekly-license-sentinel-audit', 'management-agent-sweep')
           then 'R4_known_risk_source' end
    ], null::text) as reasons
  ) r
 where pg_catalog.cardinality(r.reasons) > 0;

revoke all on table public.v_sb_misfile_suspects from public, anon, authenticated;

do $postcheck$
declare
  v_bad text[] := '{}';
begin
  if (select pg_catalog.md5(pg_catalog.pg_get_viewdef(pg_catalog.to_regclass('public.v_sb_misfile_suspects'), true))) is distinct from 'ac4a6ac29e271fc5db167e93d0fb0971' then
    v_bad := v_bad || ('viewdef md5 ' || coalesce((select pg_catalog.md5(pg_catalog.pg_get_viewdef(pg_catalog.to_regclass('public.v_sb_misfile_suspects'), true))), 'absent') || ', not ac4a6ac2');
  end if;
  if (select coalesce(c.reloptions::text, '') || '|' || c.relkind::text || '|' || pg_catalog.pg_get_userbyid(c.relowner) from pg_catalog.pg_class c where c.oid = pg_catalog.to_regclass('public.v_sb_misfile_suspects')) is distinct from '{security_invoker=true}|v|postgres' then
    v_bad := v_bad || ('options/kind/owner ' || coalesce((select coalesce(c.reloptions::text, '') || '|' || c.relkind::text || '|' || pg_catalog.pg_get_userbyid(c.relowner) from pg_catalog.pg_class c where c.oid = pg_catalog.to_regclass('public.v_sb_misfile_suspects')), 'absent'));
  end if;
  if (select pg_catalog.string_agg(a.attname || ' ' || pg_catalog.format_type(a.atttypid, a.atttypmod), ', ' order by a.attnum) from pg_catalog.pg_attribute a where a.attrelid = pg_catalog.to_regclass('public.v_sb_misfile_suspects') and a.attnum > 0 and not a.attisdropped) is distinct from 'work_item_id uuid, user_id uuid, ticket_code text, status text, created_at timestamp with time zone, title text, assignee text, assigned_agent_id uuid, generated_by text, reasons text[]' then
    v_bad := v_bad || ('columns ' || coalesce((select pg_catalog.string_agg(a.attname || ' ' || pg_catalog.format_type(a.atttypid, a.atttypmod), ', ' order by a.attnum) from pg_catalog.pg_attribute a where a.attrelid = pg_catalog.to_regclass('public.v_sb_misfile_suspects') and a.attnum > 0 and not a.attisdropped), 'absent'));
  end if;
  if pg_catalog.has_table_privilege('anon', 'public.v_sb_misfile_suspects', 'select')
     or pg_catalog.has_table_privilege('authenticated', 'public.v_sb_misfile_suspects', 'select') then
    v_bad := v_bad || 'anon or authenticated can SELECT public.v_sb_misfile_suspects'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-917 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-917 build record: public.v_sb_misfile_suspects %, % row(s) now', 'ac4a6ac2', (select count(*) from public.v_sb_misfile_suspects);
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis words: arm = the quote of the override armed in this transaction on SB-917 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-917';
  c_wi       constant uuid := '2b55f52b-2325-481f-a536-716daa1c5e5f';
  c_basis    constant text := 'words';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(view|relation|column|acl:relation):public\.v_sb_misfile_suspects($|\.)';
  c_objempty constant boolean := false;
  c_unfilled constant text := 'dedcbd8f92da45de204b13980923daca';
  v_cap      text;
  v_quote    text;
  v_audit    uuid;
  v_tok      uuid;
  v_objs     jsonb;
begin
  select pg_catalog.md5(p.prosrc) into v_cap from pg_catalog.pg_proc p
   where p.oid = pg_catalog.to_regprocedure('public.audit_env_migration_capture()');
  if v_cap is distinct from '955949e65f37353fec51d7e6a7663a18' then
    raise exception 'SB-887 F2 (%): audit_env_migration_capture() is %, not the SB-887 body 955949e6; apply SB-887 first. Nothing was applied.', c_ticket, coalesce(v_cap, 'absent') using errcode = '55000';
  end if;
  if c_unfilled !~ '^[0-9a-f]{32}$' then
    raise exception 'SB-887 F2 (%): % is not filled (the file-md5 placeholder must hold its unfilled md5; use fill.py). Nothing was applied.', c_ticket, c_file using errcode = '22023';
  end if;
  if coalesce(pg_catalog.current_setting('sb887.annotation', true), '') <> '' then
    raise exception 'SB-887 F2 (%): sb887.annotation is already set in this transaction. Nothing was applied.', c_ticket using errcode = '55000';
  end if;
  if c_basis = 'arm' then
    select t.id, t.quote into v_tok, v_quote from public.ddl_override_tokens t
     where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
       and t.txid = pg_catalog.txid_current() and t.work_item_id = c_wi;
    if v_tok is null then
      raise exception 'SB-887 F2 (%): basis arm, but no override is armed on % in this transaction. Nothing was applied.', c_ticket, c_wi using errcode = '42501';
    end if;
    select a.id into v_audit from public.governance_audit a
     where a.work_item_id = c_wi and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%'
     order by a.created_at desc limit 1;
  elsif c_basis = 'words' then
    v_audit := nullif(coalesce(pg_catalog.current_setting('sb887.words_audit', true), ''), '')::uuid;
    v_quote := nullif(coalesce(pg_catalog.current_setting('sb887.words_quote', true), ''), '');
  elsif c_basis = 'binding' then
    v_audit := nullif(coalesce(pg_catalog.current_setting('sb887.binding_audit', true), ''), '')::uuid;
    v_quote := null;
  else
    raise exception 'SB-887 F2 (%): unknown basis %. Nothing was applied.', c_ticket, c_basis using errcode = '22023';
  end if;
  if v_audit is null or not exists (select 1 from public.governance_audit a where a.id = v_audit and a.work_item_id = c_wi) then
    raise exception 'SB-887 F2 (%): no governance_audit row for basis % on % in this transaction (%). Nothing was applied.', c_ticket, c_basis, c_wi, coalesce(v_audit::text, 'none') using errcode = '42501';
  end if;
  if c_basis in ('arm', 'words') then
    if public.is_blank_text(v_quote) then
      raise exception 'SB-887 F2 (%): basis % needs Jason''s quote; it is blank. Nothing was applied.', c_ticket, c_basis using errcode = '22023';
    end if;
    if pg_catalog.strpos(v_quote, pg_catalog.left(c_unfilled, 8)) = 0 then
      raise exception 'SB-887 F2 (%): Jason''s words do not name % md5 %. Nothing was applied.', c_ticket, c_file, pg_catalog.left(c_unfilled, 8) using errcode = '22023';
    end if;
  end if;
  select coalesce(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('category', o.category, 'object_key', o.object_key, 'fp', o.fp)
                                       order by o.category, o.object_key), '[]'::jsonb)
    into v_objs
    from public.audit_env_fp_objects() o
   where (o.category || ':' || o.object_key) ~ c_objre;
  if pg_catalog.jsonb_array_length(v_objs) = 0 and not c_objempty then
    raise exception 'SB-887 F2 (%): no audit_env_fp_objects() row matches %. Nothing was applied.', c_ticket, c_objre using errcode = '55000';
  end if;
  perform pg_catalog.set_config('sb887.annotation', pg_catalog.jsonb_build_object(
    'ticket_code', c_ticket, 'file_md5', c_unfilled, 'jason_quote', v_quote, 'governance_audit_id', v_audit,
    'actor', 'Supabase Platform Engineer', 'actor_agent_id', 'cf702c67-e5ad-4ce2-a3d4-51fc0c0b3121',
    'objects', v_objs,
    'evidence', pg_catalog.format('%s (unfilled %s), basis %s, governance_audit %s; form: same-transaction (SB-887)', c_file, c_unfilled, c_basis, v_audit),
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-917/guard', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
