-- ============================================================================
-- SB-872 migration_PROD.sql: sb872_review_evidence_state, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-06.
-- review_evidence_state(id) + v_review_sla_classified.evidence_state (appended); v_review_sla_breaches; review_sla_sweep
-- abdb27f6 -> 9a658f74 (return-to-rework step, headings); enforce_qa_gate 80f411e6 -> 46346b8a. Needs SB-848 applied first.
-- Design: ../spec.md 30468f02 (comment 4d538d70) + SPEC v2 (44261c8f) + v3 (37e0260b) deltas. Body v3: migration_body_v3.sql 10cdeb53 byte for byte.
-- ddl_guard: enforce_qa_gate is protected (enforce_ name; trigger function of trg_qa_gate on work_items): ONE override use.
-- Not H15-pinned (holder af95ea5b lists no enforce_qa_gate).
-- Production: Jason's own words, attended override on SB-872 (the edit of enforce_qa_gate is a ddl_guard-protected gate; the
-- quote gate refuses DL-1 and text close to it). The words must name SB-872, 80f411e6, 46346b8a, abdb27f6 and 9a658f74;
-- said_at within 24 hours. Fill the two bracketed placeholders on the arm line (the only bracketed tokens). Unfilled, the arm
-- refuses and nothing is written. As ONE migration named sb872_review_evidence_state with apply_migration, attended, between slots, after SB-848.
-- Below the SHARED BODY marker this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select public.ddl_arm_override('18e7a5f6-59b2-4056-beb3-f187aba89095'::uuid,
  nullif($w$Merge pr34, QA record TC-SB886-2 as passed, and I approve the SB-872 production apply: migration_PROD.sql md5 b8d61ad4, review_sla_sweep abdb27f6 to 9a658f74, enforce_qa_gate 80f411e6 to 46346b8a; if it goes wrong, roll back with rollback_PROD.sql md5 3f388861.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-06T10:39:00-05:00'::timestamptz);
do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-872: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it)';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-872: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_binding(uuid,text,text,text,text,numeric)')) is distinct from '0eb3c4c608238aee5dfd3d438863d4e1'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-872: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / audit_record_binding 0eb3c4c6 / phb_dl1_quote_class 13a4628e; rebuild on the live stack';
  end if;
end
$envgate$;
do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_missing text;
begin
  select t.quote, t.said_at, t.work_item_id into v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if not found then
    raise exception 'SB-872: migration_PROD.sql: ddl_arm_override is not armed in this transaction';
  end if;
  if v_wi is distinct from '18e7a5f6-59b2-4056-beb3-f187aba89095'::uuid then
    raise exception 'SB-872: migration_PROD.sql: the override is not armed on SB-872';
  end if;
  if public.phb_dl1_quote_class(v_quote) is distinct from 'other' then
    raise exception 'SB-872: migration_PROD.sql: SB-872 edits enforce_qa_gate, a ddl_guard-protected gate; production needs Jason''s own words, not the DL-1 text or text close to it';
  end if;
  select pg_catalog.string_agg(n.s, ', ') into v_missing from pg_catalog.unnest(array['SB-872', '80f411e6', '46346b8a', 'abdb27f6', '9a658f74']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0;
  if v_missing is not null then
    raise exception 'SB-872: migration_PROD.sql: the armed quote must name SB-872, 80f411e6, 46346b8a, abdb27f6, 9a658f74; missing: %', v_missing;
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-872: migration_PROD.sql: said_at % is not within the last 24 hours', v_said;
  end if;
end
$quotegate$;
-- SB-868 pre-apply (as SB-882 / SB-865): the newest persisted TEST migration with stored_md5 6a2ecf939054191ae2435fb4ee2561fd (the md5 of
-- migration_TEST.sql) named like ^sb872_review_evidence_state(_reapply[0-9]*)?$, found on the production copy of the TEST ledger, not followed
-- by a newer TEST rollback; then public.audit_env_preapply_assert.
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = '6a2ecf939054191ae2435fb4ee2561fd'
     and l.migration_name ~ '^sb872_review_evidence_state(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-872): no TEST migration with stored md5 6a2ecf93 named like ^sb872_review_evidence_state(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb872_review_evidence_state_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-872): TEST was rolled back after % (%); re-apply on TEST (sb872_review_evidence_state_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-872): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;
-- ===== SB-872 SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb872_review_evidence_state (SB-872, approved by Jason 2026-11-30; System Architect spec 2026-12-05). Applies after SB-848.
-- 1+5. review_evidence_state(id) and v_review_sla_classified.evidence_state (appended column): failed / blocked / none /
--      attended_only items are excluded from sla_level and counts_as_breach; v_review_sla_breaches and the 72 h stamp follow.
-- 2.   review_sla_sweep returns agent-held failed items to in_progress (not L4), noting the reason; headings in its summary.
-- 3.   enforce_qa_gate refuses qa_status 'tested' outside the close while a live case has failed.
-- 4.   qa-gate-runner stays retired (Jason 11-21); case execution is the phb QA stage's (core v1.6) and attended verification.
-- Override uses: 1 (enforce_qa_gate is an enforce_ name for ddl_guard).
-- SPEC v2 delta (2026-12-06): re-appliable after its own rollback. The preflight accepts the exact objects the rollback leaves
-- (helper prosrc 176556cf or 907e13aa; the appended evidence_state column); the helper is CREATE OR REPLACE; the column is not added a
-- second time; a post-check asserts the helper and exactly one evidence_state column. Same after-state. No other change.
-- SPEC v3 delta (2026-12-06): review_evidence_state is NULL-safe (a never-run case, last_result NULL, is open; a case without
-- meta.needs_human is not attended), so unrun and attended_only are reachable. Helper prosrc 176556cf -> 907e13aa; the
-- preflight also accepts the 176556cf helper left by a v1/v2 rollback (CREATE OR REPLACE then installs 907e13aa).
set local lock_timeout = '5s';
set local statement_timeout = '120s';
do $pre$
begin
  if pg_catalog.strpos(pg_catalog.pg_get_viewdef('public.v_review_sla_classified'::regclass), 'blocked_upstream') = 0 then
    raise exception 'SB-872 preflight: SB-848 is not applied (v_review_sla_classified has no blocked_upstream)';
  end if;
  if pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_review_sla_breaches'::regclass)) is distinct from '1ecdee509f32d3dca57ad828e647d1f4' then
    raise exception 'SB-872 preflight: v_review_sla_breaches is not 1ecdee50';
  end if;
  -- the helper: absent, or exactly the one this body creates (left by the SB-872 rollback, no DROP)
  if pg_catalog.to_regprocedure('public.review_evidence_state(uuid)') is not null and not exists (
       select 1 from pg_catalog.pg_proc p join pg_catalog.pg_language l on l.oid = p.prolang
        where p.oid = pg_catalog.to_regprocedure('public.review_evidence_state(uuid)')
          and pg_catalog.md5(p.prosrc) in ('176556cf40e357a9ec83d30562fa6e49', '907e13aa566e80af8465b4061d75859c') and l.lanname = 'sql'
          and p.provolatile = 's' and not p.prosecdef and pg_catalog.pg_get_function_result(p.oid) = 'text'
          and p.proconfig = array['search_path=public, pg_temp']) then
    raise exception 'SB-872 preflight: review_evidence_state(uuid) exists and is not the SB-872 helper (prosrc 176556cf or 907e13aa)';
  end if;
  -- the column: absent, or exactly the SB-872 leftover (its two inserted texts once each) with the SB-872 SLA logic absent
  if exists (select 1 from pg_catalog.pg_attribute a where a.attrelid = 'public.v_review_sla_classified'::regclass
              and a.attname = 'evidence_state' and a.attnum > 0 and not a.attisdropped) then
    if pg_catalog.strpos(pg_catalog.pg_get_viewdef('public.v_review_sla_classified'::regclass), 'evidence_state <> ALL') > 0
       or pg_catalog.strpos(pg_catalog.pg_get_viewdef('public.v_review_sla_classified'::regclass), 'evidence_state = ANY') > 0 then
      raise exception 'SB-872 preflight: SB-872 is already applied (v_review_sla_classified reads evidence_state)';
    end if;
  end if;
end
$pre$;
create or replace function public.review_evidence_state(p_work_item_id uuid)
 returns text
 language sql
 stable
 set search_path to 'public', 'pg_temp'
as $function$
  -- SB-872: the state of a review item's live test evidence. failed > blocked > none > all_passed > attended_only > unrun.
  -- attended_only: every not-passed live case needs a person or the Mac (meta.needs_human true, meta.runner mac /
  -- attended / jason, meta.runs_on naming the Mac, or tag qa-attended / attended / mac), so no cloud agent can clear it.
  with live as (
    select t.status, t.last_result, coalesce(t.meta, '{}'::jsonb) as meta, coalesce(t.tags, '{}'::text[]) as tags
      from public.test_cases t
     where t.work_item_id = p_work_item_id and t.status is distinct from 'retired' and not coalesce(t.archived, false)
  ), open_cases as (
    select * from live where not (coalesce(live.status, '') in ('passed', 'uat_pending', 'uat_approved') or coalesce(live.last_result, '') = 'pass')
  )
  select case
    when not exists (select 1 from live) then 'none'
    when exists (select 1 from live where live.status = 'failed' or live.last_result = 'fail') then 'failed'
    when exists (select 1 from live where live.status = 'blocked' or live.last_result = 'blocked') then 'blocked'
    when not exists (select 1 from open_cases) then 'all_passed'
    when not exists (select 1 from open_cases o
                      where not (coalesce(o.meta ->> 'needs_human', '') = 'true'
                                 or pg_catalog.lower(coalesce(o.meta ->> 'runner', '')) in ('mac', 'attended', 'jason')
                                 or pg_catalog.lower(coalesce(o.meta ->> 'runs_on', '')) like '%mac%'
                                 or o.tags && array['qa-attended', 'attended', 'mac'])) then 'attended_only'
    else 'unrun'
  end
$function$;
revoke all on function public.review_evidence_state(uuid) from public, anon;
do $v1$
declare
  v_def text;
  v_cols_before text;
  a0 text := $a0$            (wi.review_entered_at IS NULL) AS entry_stamp_missing,
$a0$;
  b0 text := $b0$            (wi.review_entered_at IS NULL) AS entry_stamp_missing,
            review_evidence_state(wi.id) AS evidence_state,
$b0$;
  a1 text := $a1$            WHEN (wait_class <> 'agent'::text) THEN 'excluded'::text
$a1$;
  b1 text := $b1$            WHEN (wait_class <> 'agent'::text) THEN 'excluded'::text
            WHEN (evidence_state <> ALL (ARRAY['unrun'::text, 'all_passed'::text])) THEN 'excluded'::text
$b1$;
  a2 text := $a2$    ((wait_class = 'agent'::text) AND ((EXTRACT(epoch FROM (now() - clock_start)) / (3600)::numeric) >= (48)::numeric)) AS counts_as_breach,$a2$;
  b2 text := $b2$    ((wait_class = 'agent'::text) AND (evidence_state = ANY (ARRAY['unrun'::text, 'all_passed'::text])) AND ((EXTRACT(epoch FROM (now() - clock_start)) / (3600)::numeric) >= (48)::numeric)) AS counts_as_breach,$b2$;
  a3 text := $a3$    review_sla_breached_at
   FROM base$a3$;
  b3 text := $b3$    review_sla_breached_at,
    evidence_state
   FROM base$b3$;
  v_left boolean;
begin
  select pg_catalog.string_agg(a.attname || ':' || pg_catalog.format_type(a.atttypid, a.atttypmod), ',' order by a.attnum) into v_cols_before
    from pg_catalog.pg_attribute a where a.attrelid = 'public.v_review_sla_classified'::regclass and a.attnum > 0 and not a.attisdropped;
  v_def := pg_catalog.pg_get_viewdef('public.v_review_sla_classified'::regclass);
  -- SB-872 v2: the evidence_state column left by this ticket's own rollback is kept as it is; only the SLA anchors are applied.
  v_left := exists (select 1 from pg_catalog.pg_attribute a where a.attrelid = 'public.v_review_sla_classified'::regclass
                     and a.attname = 'evidence_state' and a.attnum > 0 and not a.attisdropped);
  if v_left then
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, b0, ''))) / pg_catalog.length(b0) <> 1
       or (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, b3, ''))) / pg_catalog.length(b3) <> 1 then
      raise exception 'SB-872: public.v_review_sla_classified has an evidence_state column that is not the SB-872 leftover';
    end if;
  else
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a0, ''))) / pg_catalog.length(a0) <> 1 then
      raise exception 'SB-872: public.v_review_sla_classified anchor 1 not found exactly once';
    end if;
    v_def := pg_catalog.replace(v_def, a0, b0);
  end if;
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a1, ''))) / pg_catalog.length(a1) <> 1 then
    raise exception 'SB-872: public.v_review_sla_classified anchor 2 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a1, b1);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a2, ''))) / pg_catalog.length(a2) <> 1 then
    raise exception 'SB-872: public.v_review_sla_classified anchor 3 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a2, b2);
  if not v_left then
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a3, ''))) / pg_catalog.length(a3) <> 1 then
      raise exception 'SB-872: public.v_review_sla_classified anchor 4 not found exactly once';
    end if;
    v_def := pg_catalog.replace(v_def, a3, b3);
  end if;
  execute 'create or replace view public.v_review_sla_classified with (security_invoker = true) as ' || v_def;
  if pg_catalog.strpos(pg_catalog.pg_get_viewdef('public.v_review_sla_classified'::regclass), $m$evidence_state$m$) = 0 then
    raise exception 'SB-872: public.v_review_sla_classified does not carry the change after the replace';
  end if;
  if (select pg_catalog.string_agg(a.attname || ':' || pg_catalog.format_type(a.atttypid, a.atttypmod), ',' order by a.attnum)
        from pg_catalog.pg_attribute a where a.attrelid = 'public.v_review_sla_classified'::regclass and a.attnum > 0 and not a.attisdropped) not like v_cols_before || '%' then
    raise exception 'SB-872: public.v_review_sla_classified columns changed other than appended';
  end if;
  if not coalesce((select 'security_invoker=true' = any (c.reloptions) from pg_catalog.pg_class c where c.oid = 'public.v_review_sla_classified'::regclass), false) then
    raise exception 'SB-872: public.v_review_sla_classified lost security_invoker';
  end if;
  v_def := pg_catalog.pg_get_viewdef('public.v_review_sla_classified'::regclass);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, b0, ''))) / pg_catalog.length(b0) <> 1
     or (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, b3, ''))) / pg_catalog.length(b3) <> 1
     or (select count(*) from pg_catalog.pg_attribute a where a.attrelid = 'public.v_review_sla_classified'::regclass
          and a.attname = 'evidence_state' and a.attnum > 0 and not a.attisdropped) <> 1 then
    raise exception 'SB-872: public.v_review_sla_classified does not carry exactly one evidence_state column';
  end if;
end
$v1$;
do $v2$
declare
  v_def text;
  v_cols_before text;
  a0 text := $a0$(c.wait_class = 'agent'::text)))$a0$;
  b0 text := $b0$(c.wait_class = 'agent'::text) AND (c.evidence_state = ANY (ARRAY['unrun'::text, 'all_passed'::text]))))$b0$;
begin
  select pg_catalog.string_agg(a.attname || ':' || pg_catalog.format_type(a.atttypid, a.atttypmod), ',' order by a.attnum) into v_cols_before
    from pg_catalog.pg_attribute a where a.attrelid = 'public.v_review_sla_breaches'::regclass and a.attnum > 0 and not a.attisdropped;
  v_def := pg_catalog.pg_get_viewdef('public.v_review_sla_breaches'::regclass);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a0, ''))) / pg_catalog.length(a0) <> 1 then
    raise exception 'SB-872: public.v_review_sla_breaches anchor 1 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a0, b0);
  execute 'create or replace view public.v_review_sla_breaches with (security_invoker = true) as ' || v_def;
  if pg_catalog.strpos(pg_catalog.pg_get_viewdef('public.v_review_sla_breaches'::regclass), $m$'all_passed'::text$m$) = 0 then
    raise exception 'SB-872: public.v_review_sla_breaches does not carry the change after the replace';
  end if;
  if (select pg_catalog.string_agg(a.attname || ':' || pg_catalog.format_type(a.atttypid, a.atttypmod), ',' order by a.attnum)
        from pg_catalog.pg_attribute a where a.attrelid = 'public.v_review_sla_breaches'::regclass and a.attnum > 0 and not a.attisdropped) not like v_cols_before || '%' then
    raise exception 'SB-872: public.v_review_sla_breaches columns changed other than appended';
  end if;
  if not coalesce((select 'security_invoker=true' = any (c.reloptions) from pg_catalog.pg_class c where c.oid = 'public.v_review_sla_breaches'::regclass), false) then
    raise exception 'SB-872: public.v_review_sla_breaches lost security_invoker';
  end if;
end
$v2$;
do $s1$
declare
  v_def text;
  a0 text := $a0$    AND EXISTS (SELECT 1 FROM public.v_review_sla_classified c WHERE c.id = w.id AND c.wait_class = 'agent');$a0$;
  b0 text := $b0$    AND EXISTS (SELECT 1 FROM public.v_review_sla_classified c WHERE c.id = w.id AND c.wait_class = 'agent'
                AND c.evidence_state IN ('unrun', 'all_passed'));  -- SB-872: rework, blocked and evidence-less items are not reviewer dwell$b0$;
  a1 text := $a1$  v_stale jsonb;
$a1$;
  b1 text := $b1$  v_stale jsonb;
  v_evidence jsonb;
  v_returned jsonb := '[]'::jsonb;
  r record;
$b1$;
  a2 text := $a2$  IF jsonb_array_length(v_stale) > 0 THEN
$a2$;
  b2 text := $b2$  -- SB-872 item 2: an agent-held review item with a failed live case goes back to its developer (in_progress), one at a
  -- time, with the reason noted. L4 and Jason-held items are left alone. A gate that refuses the move leaves it in review.
  FOR r IN SELECT c.id, c.ticket_code FROM public.v_review_sla_classified c
            WHERE c.wait_class = 'agent' AND c.evidence_state = 'failed' AND coalesce(c.authority_level, 0) < 4 LOOP
    BEGIN
      UPDATE public.work_items w
         SET status = 'in_progress',
             assignee = coalesce(nullif(w.meta->>'developed_by', ''), w.assignee),
             qa_status = CASE WHEN w.qa_status = 'tested' THEN 'defect-found' ELSE w.qa_status END
       WHERE w.id = r.id AND w.status = 'review';
      INSERT INTO public.work_item_comments (work_item_id, user_id, body)
      SELECT w.id, w.user_id, format('[System] SB-872: returned from review to in_progress: live test case(s) failed (%s). Fix and re-enter review.',
             (SELECT string_agg(t.test_code, ', ' ORDER BY t.test_code) FROM public.test_cases t WHERE t.work_item_id = w.id
                AND t.status IS DISTINCT FROM 'retired' AND NOT coalesce(t.archived, false) AND (t.status = 'failed' OR t.last_result = 'fail')))
        FROM public.work_items w WHERE w.id = r.id AND w.status IS DISTINCT FROM 'review';
      v_returned := v_returned || jsonb_build_array(jsonb_build_object('ticket', r.ticket_code,
                      'status_after', (SELECT w.status FROM public.work_items w WHERE w.id = r.id)));
    EXCEPTION WHEN OTHERS THEN
      v_returned := v_returned || jsonb_build_array(jsonb_build_object('ticket', r.ticket_code, 'refused', left(SQLERRM, 200)));
    END;
  END LOOP;
  -- SB-872 item 1: review items that are not reviewer waits, under their own headings
  SELECT coalesce(jsonb_object_agg(s.heading, s.items), '{}'::jsonb) INTO v_evidence
    FROM (SELECT CASE c.evidence_state WHEN 'failed' THEN 'Needs rework' WHEN 'blocked' THEN 'Blocked on an external condition'
                   WHEN 'none' THEN 'No QA evidence authored' ELSE 'Needs an attended run' END AS heading,
                 jsonb_agg(jsonb_build_object('ticket', c.ticket_code, 'assignee', c.assignee, 'hours', c.hours_in_review)
                           ORDER BY c.hours_in_review DESC) AS items
            FROM public.v_review_sla_classified c
           WHERE c.wait_class = 'agent' AND c.evidence_state IN ('failed', 'blocked', 'none', 'attended_only')
           GROUP BY 1) s;
  IF v_evidence <> '{}'::jsonb OR jsonb_array_length(v_returned) > 0 THEN
    v_summary := v_summary || format(' Not reviewer waits: %s. Returned to rework: %s.',
      (SELECT string_agg(format('%s %s', e.key, jsonb_array_length(e.value)), ', ') FROM jsonb_each(v_evidence) e),
      jsonb_array_length(v_returned));
  END IF;
  IF jsonb_array_length(v_stale) > 0 THEN
$b2$;
  a3 text := $a3$      'stale_blockers', v_stale
    )
  );$a3$;
  b3 text := $b3$      'stale_blockers', v_stale,
      'evidence', v_evidence,
      'returned_to_rework', v_returned
    )
  );$b3$;
  a4 text := $a4$    'stale_blockers', v_stale
  );
END;$a4$;
  b4 text := $b4$    'stale_blockers', v_stale,
    'evidence', v_evidence,
    'returned_to_rework', v_returned
  );
END;$b4$;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.review_sla_sweep()')) is distinct from 'abdb27f66f04ca20a4691cb5af1986ae' then
    raise exception 'SB-872: public.review_sla_sweep() is not abdb27f6 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.review_sla_sweep()'::regprocedure);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a0, ''))) / pg_catalog.length(a0) <> 1 then
    raise exception 'SB-872: public.review_sla_sweep() anchor 1 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a0, b0);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a1, ''))) / pg_catalog.length(a1) <> 1 then
    raise exception 'SB-872: public.review_sla_sweep() anchor 2 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a1, b1);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a2, ''))) / pg_catalog.length(a2) <> 1 then
    raise exception 'SB-872: public.review_sla_sweep() anchor 3 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a2, b2);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a3, ''))) / pg_catalog.length(a3) <> 1 then
    raise exception 'SB-872: public.review_sla_sweep() anchor 4 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a3, b3);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a4, ''))) / pg_catalog.length(a4) <> 1 then
    raise exception 'SB-872: public.review_sla_sweep() anchor 5 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a4, b4);
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.review_sla_sweep()')) is distinct from '9a658f7485df2a20e0360ddb4f15e747' then
    raise exception 'SB-872: public.review_sla_sweep() is not 9a658f74 after the edit';
  end if;
end
$s1$;
do $q1$
declare
  v_def text;
  a0 text := $a0$  -- Moving INTO done
$a0$;
  b0 text := $b0$  -- SB-872 item 3: qa_status 'tested' is never accepted outside the close while a live case has failed
  IF NEW.qa_status = 'tested' AND (TG_OP = 'INSERT' OR OLD.qa_status IS DISTINCT FROM 'tested')
     AND NOT (NEW.status = 'done' AND (TG_OP = 'INSERT' OR OLD.status IS DISTINCT FROM 'done'))
     AND EXISTS (SELECT 1 FROM test_cases t WHERE t.work_item_id = NEW.id AND t.status IS DISTINCT FROM 'retired'
                 AND NOT COALESCE(t.archived, false) AND (t.status = 'failed' OR t.last_result = 'fail')) THEN
    RAISE EXCEPTION 'SB-872: ticket % cannot be marked qa_status tested while a live test case has failed. Fix it and re-run, or record defect-found.',
      COALESCE(NEW.ticket_code, NEW.id::text) USING errcode = '23514';
  END IF;

  -- Moving INTO done
$b0$;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_qa_gate()')) is distinct from '80f411e638d30f15cc8e906a07c08967' then
    raise exception 'SB-872: public.enforce_qa_gate() is not 80f411e6 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.enforce_qa_gate()'::regprocedure);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a0, ''))) / pg_catalog.length(a0) <> 1 then
    raise exception 'SB-872: public.enforce_qa_gate() anchor 1 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a0, b0);
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_qa_gate()')) is distinct from '46346b8abf60cea2ed3958c0e1438a3c' then
    raise exception 'SB-872: public.enforce_qa_gate() is not 46346b8a after the edit';
  end if;
end
$q1$;
do $post$
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.review_evidence_state(uuid)')) is distinct from '907e13aa566e80af8465b4061d75859c' then
    raise exception 'SB-872 post-check: review_evidence_state(uuid) is not 907e13aa';
  end if;
  if pg_catalog.has_function_privilege('anon', 'public.review_evidence_state(uuid)', 'EXECUTE') then
    raise exception 'SB-872 post-check: anon can execute review_evidence_state';
  end if;
end
$post$;
-- ===== END SHARED BODY =====
;
