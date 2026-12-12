-- ============================================================================
-- SB-865 migration_PROD.sql: sb865_for_jason_handoff, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-05.
-- For Jason handoff: 5 new phb_ functions, 6 anchor edits, H15 pins and holder 742483d2 -> a205d846 in one migration.
-- Effective L4 (governance_change by effect: enforce_authority_governance and signoff_test_case_uat are H15-pinned; the holder
-- is re-pinned). DL-1 point 3 keeps it with Jason: his own words, attended override on SB-865. The quote gate refuses the DL-1
-- text and text close to it, and needs SB-865 and every from -> to md5 (short form): 435b21ac->7df702ce, a7fdf452->15c3bc0c, 7ef3ee26->f44cb3ab, c1da7c9a->1bfc22b0, c6bbd4dd->8dde92f8, 12740885->5f783177, 742483d2->a205d846.
-- said_at within 24 hours. Base B, after SB-882 line B only (ddl_guard c9e68054, ddl_arm_override 0bc14df5, audit_record_binding 222c844b,
-- holder 742483d2): use only when SB-882 is on production and SB-884 GR-2a-1 is not.
-- As ONE migration named sb865_for_jason_handoff with apply_migration, attended, between slots. Fill the two bracketed placeholders on the arm
-- line (his exact words and when he said them). Unfilled, the arm refuses and nothing is written. Below the SB-865 SHARED BODY marker
-- Below the SB-865 SHARED BODY marker: the System Architect's generator re-run on holder 742483d2 (spec section 3 rebase rule) (md5 03c1dcbd0da22cc13991b668e22fde9b).
-- ============================================================================
select public.ddl_arm_override('c45ed2a9-ec42-42d8-ab95-f30acbbc1d9b'::uuid,
  nullif($w$I approve the SB-865 production apply: migration_PROD_B.sql md5 8d4c007d, enforce_authority_governance 435b21ac to 7df702ce, signoff_test_case_uat 12740885 to 5f783177, enforce_approval_awaiting_sync a7fdf452 to 15c3bc0c, enforce_review_wip_limit c1da7c9a to 1bfc22b0, track_review_entry 7ef3ee26 to f44cb3ab, wip_load c6bbd4dd to 8dde92f8, pe_governance_drift_checks 742483d2 to a205d846; if H15 or H17 is red after it, roll back with rollback_PROD_B.sql md5 95a539e7.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-05T12:23:00-05:00'::timestamptz);

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-865: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it)';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-865: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from 'c9e68054069c19fe0faaa629237a49fe' or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from '0bc14df5a8c4cf965c542edd916f65ed' or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_binding(uuid,text,text,text,text,numeric)')) is distinct from '222c844bcee9b59b2793c32d371351b0' then
    raise exception 'SB-865: migration_PROD.sql refused, the production guard stack is not c9e68054 / 0bc14df5 / 222c844b; this variant is for another base (see README section 4)';
  end if;
end
$envgate$;

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_missing text;
begin
  select t.quote, t.said_at, t.work_item_id into v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if not found then
    raise exception 'SB-865: migration_PROD.sql: ddl_arm_override is not armed in this transaction';
  end if;
  if v_wi is distinct from 'c45ed2a9-ec42-42d8-ab95-f30acbbc1d9b'::uuid then
    raise exception 'SB-865: migration_PROD.sql: the override is not armed on SB-865';
  end if;
  if pg_catalog.md5(v_quote) = 'f5dc18f5f1e55dc85dd50448e802385b'
     or exists (select 1 from (select pg_catalog.lower(pg_catalog.regexp_replace(v_quote, '[^A-Za-z0-9]+', '', 'g')) as x) a,
                              pg_catalog.generate_series(1, pg_catalog.length(a.x) - 39) g (i)
                 where pg_catalog.md5(pg_catalog.substr(a.x, g.i, 40)) in ('7caee2160bedb6bb9814b5e152851008', '5534c2a894570a200c6604c724d9445d', '3ca5a6591f81a95d9ffbc25feff97784', '4fc1f28aecb984852b6b69cd90c2596a', 'd92d3830a8070e154b17f30e547da47e', '8c6920c90e5347938abb36ea2922597f', '3345f0a7730c2ef8ae3d240c0484902e', 'e81a1a7c4b729107cdda979ef026e02e', '711b4f98115ebf9a128b6cc12202a15f', 'fcb70596c162c215bbb71039cab59bd1', '6d7acb586ce0109956dbbb59b70c8ed3', 'f1311fcf31435e7bf5cef9c949c88d1c', 'a8a97401a229b8d483d93a3ef2e2db05', '972947d2346d412b2c547764797d2eac', '20e42e266c0a5b0914f819cb8d65806d', '18620c85274ba05977ab0d82ab0926f7', 'd50c9b1d44c7f61ce945a2cc3b582e6e', '0fb4007809e70ef69e38b6fde9165d67', '69baaea8782bf7ff0c385fcfb6fcd9f6', '49afc3cdb0281999178724d866f8c6c7', 'db9071305432ec53d34f3b0356ebe063', '871479cdbd938eab67658d3144fb77be', 'a8ed59fa348c095f5d63f8fa1b1426da', '7c56fe9c914f680cce6020a8fae44651', '3aed331f499ce18041940a16f76e54a6', '861c5c43309b0f7e361f1f78951f4caf', 'cca0314df6cfab715e29a5c27e131c27', '87e6e2cf61ac247a51e060aa6eea29bd', '8e78856f1042a7a631e6f3581d745d0c', 'e57338c805d1e4e7f95a515f5e269211')) then
    raise exception 'SB-865: migration_PROD.sql: SB-865 is L4 by effect (H15-pinned governance functions and the holder); DL-1 point 3 keeps it with Jason, so production needs his own words, not the DL-1 text or text close to it';
  end if;
  select pg_catalog.string_agg(n.s, ', ') into v_missing from pg_catalog.unnest(array['SB-865', '435b21ac', '7df702ce', 'a7fdf452', '15c3bc0c', '7ef3ee26', 'f44cb3ab', 'c1da7c9a', '1bfc22b0', 'c6bbd4dd', '8dde92f8', '12740885', '5f783177', '742483d2', 'a205d846']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0;
  if v_missing is not null then
    raise exception 'SB-865: migration_PROD.sql: the armed quote must name SB-865 and every from -> to md5; missing: %', v_missing;
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-865: migration_PROD.sql: said_at % is not within the last 24 hours', v_said;
  end if;
end
$quotegate$;

-- SB-868 pre-apply (as SB-882): the newest persisted TEST migration with stored_md5 6ea526d62bf46ffbfcd7f45e533817ff (the md5 of migration_TEST.sql)
-- and a name matching ^sb865_for_jason_handoff(_reapply[0-9]*)?$, found on the production copy of the TEST ledger, then audit_env_preapply_assert.
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = '6ea526d62bf46ffbfcd7f45e533817ff'
     and l.migration_name ~ '^sb865_for_jason_handoff(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-865): no TEST migration with stored md5 6ea526d6 named like ^sb865_for_jason_handoff(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb865_for_jason_handoff_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-865): TEST was rolled back after % (%); re-apply on TEST (sb865_for_jason_handoff_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-865): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SB-865 SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb865_for_jason_handoff (SB-865, spec 2026-12-05, System Architect; approved by Jason 2026-11-27 "the ticket as written",
-- design direction from his 11:27 ET words 2026-12-05). Review tickets that wait only on Jason move to the For Jason column
-- (awaiting_jason, assignee Jason Paulsen) through phb_route_to_jason, keep their approval, and come back to review through
-- phb_return_from_jason with the review round kept (review_entered_at), so his sign-off given meanwhile counts for the L4 close.
-- Review rows waiting on a person no longer count as agent review load (wip_load), and the WIP hold records them.
-- H15: enforce_authority_governance 435b21ac -> 7df702ce and signoff_test_case_uat 12740885 -> 5f783177 are re-pinned in the
-- holder (742483d2 -> a205d846 on the post-SB-882 base) with the holder-pin row naming this transaction's override token (SB-877 R1).
-- Override uses: 5 new phb_ functions, 3 enforce_ functions and the pe_ holder (protected names for ddl_guard c9e68054).
set local lock_timeout = '5s';
set local statement_timeout = '300s';
do $pre$
declare v_bad text; v_used integer; v_h15v integer; v_h15p integer; v_h17v integer; v_h17p integer;
begin
  if session_user::text <> 'postgres' or coalesce(pg_catalog.current_setting('application_name', true), '') like 'supabase/dashboard%' then
    raise exception 'SB-865 apply preflight: needs a postgres session that ddl_guard sees';
  end if;
  select t.used_count into v_used from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if not found or v_used <> 0 then
    raise exception 'SB-865 apply preflight: ddl_arm_override is not armed (fresh) in this transaction';
  end if;
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_authority_governance()')) is distinct from '435b21acc30384b257b391967c3482a6' then 'enforce_authority_governance_not_435b21ac' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_approval_awaiting_sync()')) is distinct from 'a7fdf4528ef1c0d5cae571fcea3b1268' then 'enforce_approval_awaiting_sync_not_a7fdf452' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.track_review_entry()')) is distinct from '7ef3ee26424e08e2dab0ae46bac6fe5b' then 'track_review_entry_not_7ef3ee26' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_review_wip_limit()')) is distinct from 'c1da7c9a120c479cfd38aa31ccf4d67e' then 'enforce_review_wip_limit_not_c1da7c9a' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.wip_load(text,text,uuid,uuid)')) is distinct from 'c6bbd4dd35986cd760335c8c2b4bdb04' then 'wip_load_not_c6bbd4dd' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)')) is distinct from '12740885e3400dfd0e9e4f96164c1419' then 'signoff_test_case_uat_not_12740885' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from '742483d2165d522cfd5ba78c5d751401' then 'pe_governance_drift_checks_not_742483d2' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-865 apply preflight failed: %', v_bad;
  end if;
  select count(*) filter (where d.check_code = 'H15' and d.is_violation),
         count(*) filter (where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: 32 functions and 17 triggers match the pins%'),
         count(*) filter (where d.check_code = 'H17' and d.is_violation),
         count(*) filter (where d.check_code = 'H17' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: %')
    into v_h15v, v_h15p, v_h17v, v_h17p
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d;
  if v_h15v <> 0 or v_h15p <> 1 or v_h17v <> 0 or v_h17p <> 1 then
    raise exception 'SB-865 apply preflight: H15 or H17 is not green (H15 %/%, H17 %/% violations/pass rows)', v_h15v, v_h15p, v_h17v, v_h17p;
  end if;
  perform pg_catalog.set_config('sb865.props', (select pg_catalog.string_agg(p.oid::regprocedure::text || '|' || p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text, ';' order by p.oid::regprocedure::text)
      from pg_catalog.pg_proc p where p.oid in ('public.enforce_authority_governance()'::regprocedure, 'public.enforce_approval_awaiting_sync()'::regprocedure, 'public.track_review_entry()'::regprocedure, 'public.enforce_review_wip_limit()'::regprocedure, 'public.wip_load(text,text,uuid,uuid)'::regprocedure, 'public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)'::regprocedure, 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure)), true);
end
$pre$;
do $newfns$
declare v_bad text;
begin
  select pg_catalog.string_agg(f.sig || ' (' || coalesce(pg_catalog.md5(p.prosrc), 'absent') || ')', ', ') into v_bad
    from (values
    ('public.phb_jason_step_eligible(public.work_items,text)', array['absent', 'a04b0df1ecfbeb5a9b3aedae497bf9c9']),
    ('public.phb_jason_step_ready(public.work_items)', array['absent', '03c4a402c3820b1a942d23d6c065e2c2']),
    ('public.phb_route_to_jason(uuid,uuid,text,text)', array['absent', '6a83c3921543a8f13b6e5950d22e4a77', 'e41974ec45bf929f8bd10996e463557e']),
    ('public.phb_return_from_jason(uuid,uuid,text)', array['absent', '009381b0ba9c62148ddacc61712f8e46', 'e41974ec45bf929f8bd10996e463557e']),
    ('public.phb_jason_step_sweep(uuid)', array['absent', '77049d211474387a3c794886460b4894', 'e41974ec45bf929f8bd10996e463557e'])
    ) f (sig, ok)
    left join pg_catalog.pg_proc p on p.oid = pg_catalog.to_regprocedure(f.sig)
   where coalesce(pg_catalog.md5(p.prosrc), 'absent') <> all (f.ok);
  if v_bad is not null then
    raise exception 'SB-865 apply precheck: unexpected state of the new functions: %', v_bad;
  end if;
end
$newfns$;
create or replace function public.phb_jason_step_eligible(p_w public.work_items, p_reason text)
 returns text
 language sql
 stable
 set search_path to 'public', 'pg_temp'
as $function$
  -- SB-865: null when the review ticket waits only on Jason for p_reason; otherwise the refusal code.
  with live as (
    select t.* from public.test_cases t
     where t.work_item_id = p_w.id and t.status is distinct from 'retired' and not coalesce(t.archived, false)
  )
  select case
    when p_reason is null or p_reason not in ('L4_SIGNOFF', 'MERGE', 'ATTENDED_QA') then 'REASON_UNKNOWN'
    when p_w.status is distinct from 'review' or coalesce(p_w.archived, false) then 'NOT_IN_REVIEW'
    when p_w.authority_level is not null and p_w.authority_level <= 1 then 'L0_L1_NEVER_WAITS'
    when coalesce(p_w.meta, '{}'::jsonb) ? 'jason_step' then 'ALREADY_ROUTED'
    when exists (select 1 from live where live.status = 'failed' or live.last_result = 'fail') then 'HAS_FAILED_CASE'
    when p_reason = 'L4_SIGNOFF' and coalesce(p_w.authority_level, 0) < 4 then 'NOT_L4'
    when p_reason = 'L4_SIGNOFF' and not exists (select 1 from live) then 'NO_LIVE_CASE'
    when p_reason = 'L4_SIGNOFF' and exists (select 1 from live where live.status not in ('passed', 'uat_pending', 'uat_approved')) then 'CASES_NOT_ALL_PASSED'
    when p_reason = 'L4_SIGNOFF' and exists (select 1 from live where live.uat_signed_off_by = 'Jason Paulsen' and live.uat_signed_off_at is not null
                                              and p_w.review_entered_at is not null and live.uat_signed_off_at >= p_w.review_entered_at) then 'ALREADY_SIGNED'
    when p_reason = 'MERGE' and not public.ticket_awaiting_merge(p_w.meta) then 'NOT_AWAITING_MERGE'
    when p_reason = 'MERGE' and exists (select 1 from live where live.status not in ('passed', 'uat_pending', 'uat_approved')
                                         and coalesce(live.meta ->> 'post_merge', 'false') <> 'true') then 'CASES_NOT_ALL_PASSED'
    when p_reason = 'ATTENDED_QA'
         and not (coalesce(p_w.meta ->> 'needs_human', 'false') = 'true'
                  or exists (select 1 from public.phb_blocked_reports b where b.work_item_id = p_w.id
                               and b.blocker_code = 'NEEDS_HUMAN_PERSISTED' and b.cleared_at is null)
                  or (coalesce(p_w.meta ->> 'qa_attended_only', 'false') = 'true'
                      and exists (select 1 from live where live.status not in ('passed', 'uat_pending', 'uat_approved')))) then 'NOT_ATTENDED_QA'
    else null
  end
$function$;

create or replace function public.phb_jason_step_ready(p_w public.work_items)
 returns boolean
 language sql
 stable
 set search_path to 'public', 'pg_temp'
as $function$
  -- SB-865: true when the step Jason owed on a For Jason card is done, so the card may go back to review.
  select p_w.status = 'awaiting_jason' and coalesce(p_w.meta, '{}'::jsonb) ? 'jason_step' and not coalesce(p_w.archived, false)
     and case p_w.meta -> 'jason_step' ->> 'reason'
           when 'L4_SIGNOFF' then exists (
             select 1 from public.test_cases t
              where t.work_item_id = p_w.id and t.status is distinct from 'retired' and not coalesce(t.archived, false)
                and t.uat_signed_off_by = 'Jason Paulsen' and t.uat_signed_off_at is not null
                and t.uat_signed_off_at >= (p_w.meta -> 'jason_step' ->> 'review_entered_at')::timestamptz)
           when 'MERGE' then not public.ticket_awaiting_merge(p_w.meta)
           when 'ATTENDED_QA' then coalesce(p_w.meta ->> 'needs_human', 'false') <> 'true'
             and not exists (select 1 from public.phb_blocked_reports b where b.work_item_id = p_w.id
                               and b.blocker_code = 'NEEDS_HUMAN_PERSISTED' and b.cleared_at is null)
             and not exists (select 1 from public.test_cases t
                              where t.work_item_id = p_w.id and t.status is distinct from 'retired' and not coalesce(t.archived, false)
                                and (t.status = 'blocked' or t.last_result = 'blocked'))
           else false
         end
$function$;

create or replace function public.phb_route_to_jason(p_run_id uuid, p_work_item_id uuid, p_reason text, p_note text)
 returns jsonb
 language plpgsql
 security definer
 set search_path to 'public', 'pg_temp'
as $function$
declare
  r       public.agent_runs ;
  w       public.work_items ;
  v_jason boolean := public.is_jason_session() ;
  v_job   text ;
  v_mode  text ;
  v_claim record ;
  v_code  text ;
  v_step  jsonb ;
  v_after public.work_items ;
begin
  -- SB-865: the only path from review to the For Jason column (awaiting_jason) for a ticket that waits only on Jason.
  -- Callers: the phb QA stage with its run and its qa claim, or Jason's own login. The approval is kept.
  select * into w from public.work_items where id = p_work_item_id for update ;
  if not found then
    return jsonb_build_object('ok', false, 'reason_code', 'TICKET_NOT_FOUND') ;
  end if ;
  if not v_jason then
    select * into r from public.agent_runs where id = p_run_id ;
    if not found then
      return jsonb_build_object('ok', false, 'reason_code', 'RUN_NOT_FOUND') ;
    end if ;
    v_job := coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job') ;
    v_mode := coalesce(r.run_metadata ->> 'mode', (select jp.mode from public.v_phb_job_projects jp where jp.job = v_job limit 1), 'dry_run') ;
    select l.stage, l.agent_id, a.name as agent_name into v_claim
      from public.phb_run_ticket_log l left join public.agents a on a.id = l.agent_id
     where l.run_id = p_run_id and l.work_item_id = p_work_item_id and l.outcome = 'CLAIMED'
     order by l.at desc limit 1 ;
    -- No QA claim is needed: phb_review_queue omits the very tickets this is for (an L4 without sign-off, a
    -- NEEDS_HUMAN block). The server checks the reason itself (phb_jason_step_eligible) and the run's projects.
    if r.status <> 'running' then
      v_code := 'RUN_NOT_RUNNING' ;
    elsif v_mode = 'dry_run' then
      v_code := 'DRY_RUN' ;
    elsif w.project_id not in (select jp.project_id from public.v_phb_job_projects jp where jp.job = v_job) then
      v_code := 'NOT_IN_RUN_PROJECTS' ;
    end if ;
  end if ;
  v_code := coalesce(v_code, public.phb_jason_step_eligible(w, p_reason)) ;
  if v_code is null and public.is_blank_text(p_note) then
    v_code := 'NOTE_REQUIRED' ;
  end if ;
  if v_code is not null then
    return jsonb_build_object('ok', false, 'reason_code', v_code, 'status', w.status) ;
  end if ;

  v_step := jsonb_build_object('reason', p_reason, 'note', left(btrim(p_note), 500), 'from_status', 'review',
                               'from_assignee', w.assignee, 'from_agent_id', w.assigned_agent_id,
                               'review_entered_at', w.review_entered_at, 'routed_at', now(),
                               'routed_by', case when v_jason then 'Jason Paulsen' else coalesce(v_claim.agent_name, w.assignee) end,
                               'run_id', p_run_id) ;
  -- enforce_authority_governance recognises the next statement by the md5 of its text, run from this function.
  -- Editing its text needs the pin in enforce_authority_governance (and its H15 pin) updated with it.
  update public.work_items x set status = 'awaiting_jason', assignee = 'Jason Paulsen', assigned_agent_id = null, meta = coalesce(x.meta, '{}'::jsonb) || jsonb_build_object('jason_step', v_step) where x.id = p_work_item_id and x.status = 'review' ;

  select * into v_after from public.work_items where id = p_work_item_id ;
  insert into public.work_item_comments (work_item_id, user_id, body)
  values (w.id, w.user_id,
          format('[%s] For Jason (%s): %s It returns to review by itself when %s, and QA closes it on its next run.',
                 case when v_jason then 'Jason Paulsen' else coalesce(v_claim.agent_name, w.assignee) end, p_reason, btrim(p_note),
                 case p_reason when 'L4_SIGNOFF' then 'you sign off one of its live test cases'
                               when 'MERGE' then 'the merge is recorded (meta.pr_merged_at)'
                               else 'the human step is cleared (your comment, or the blocked cases replaced or passed)' end)) ;
  insert into public.activity_log (project_id, user_id, agent_name, action, target_table, target_id, summary, meta)
  values (w.project_id, w.user_id, 'System', 'updated', 'work_items', w.id,
          format('For Jason: %s moved from review to awaiting_jason (%s).', coalesce(w.ticket_code, w.id::text), p_reason),
          jsonb_build_object('trigger', 'phb_route_to_jason', 'event', 'routed_to_jason', 'ticket_code', w.ticket_code,
                             'reason', p_reason, 'run_id', p_run_id, 'from_assignee', w.assignee)) ;
  return jsonb_build_object('ok', v_after.status = 'awaiting_jason', 'reason_code', null, 'status_after', v_after.status,
                            'assignee', v_after.assignee, 'approval_status', v_after.approval_status,
                            'review_entered_at', v_after.review_entered_at) ;
end
$function$;

create or replace function public.phb_return_from_jason(p_run_id uuid, p_work_item_id uuid, p_note text)
 returns jsonb
 language plpgsql
 security definer
 set search_path to 'public', 'pg_temp'
as $function$
declare
  r       public.agent_runs ;
  w       public.work_items ;
  v_jason boolean := public.is_jason_session() ;
  v_mode  text ;
  v_code  text ;
  v_step  jsonb ;
  v_from  text ;
  v_from_id uuid ;
  v_after public.work_items ;
begin
  -- SB-865: the only path back from the For Jason column to review. A phb run may call it only when the step is done
  -- (phb_jason_step_ready); Jason's own login may call it at any time. review_entered_at is kept (track_review_entry),
  -- so his sign-off given while the card was with him counts for the L4 close.
  select * into w from public.work_items where id = p_work_item_id for update ;
  if not found then
    return jsonb_build_object('ok', false, 'reason_code', 'TICKET_NOT_FOUND') ;
  end if ;
  if w.status is distinct from 'awaiting_jason' or not (coalesce(w.meta, '{}'::jsonb) ? 'jason_step') then
    v_code := 'NOT_JASON_STEP' ;
  elsif not v_jason then
    select * into r from public.agent_runs where id = p_run_id ;
    if not found then
      v_code := 'RUN_NOT_FOUND' ;
    else
      v_mode := coalesce(r.run_metadata ->> 'mode',
                         (select jp.mode from public.v_phb_job_projects jp
                           where jp.job = coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job') limit 1), 'dry_run') ;
      if r.status <> 'running' then
        v_code := 'RUN_NOT_RUNNING' ;
      elsif v_mode = 'dry_run' then
        v_code := 'DRY_RUN' ;
      elsif not public.phb_jason_step_ready(w) then
        v_code := 'JASON_STEP_OPEN' ;
      end if ;
    end if ;
  end if ;
  if v_code is not null then
    return jsonb_build_object('ok', false, 'reason_code', v_code, 'status', w.status) ;
  end if ;

  v_from := coalesce(nullif(w.meta -> 'jason_step' ->> 'from_assignee', ''), 'SupaBrain QA') ;
  v_from_id := nullif(w.meta -> 'jason_step' ->> 'from_agent_id', '')::uuid ;
  v_step := (w.meta -> 'jason_step') || jsonb_build_object('returned_at', now(),
              'returned_by', case when v_jason then 'Jason Paulsen' else 'phb run ' || p_run_id::text end,
              'return_note', nullif(btrim(coalesce(p_note, '')), '')) ;
  -- enforce_authority_governance recognises the next statement by the md5 of its text, run from this function.
  -- Editing its text needs the pin in enforce_authority_governance (and its H15 pin) updated with it.
  update public.work_items x set status = 'review', assignee = v_from, assigned_agent_id = v_from_id, meta = (coalesce(x.meta, '{}'::jsonb) - 'jason_step') || jsonb_build_object('jason_step_history', coalesce(x.meta -> 'jason_step_history', '[]'::jsonb) || jsonb_build_array(v_step)) where x.id = p_work_item_id and x.status = 'awaiting_jason' ;

  select * into v_after from public.work_items where id = p_work_item_id ;
  insert into public.work_item_comments (work_item_id, user_id, body)
  values (w.id, w.user_id,
          format('[%s] Back to review from For Jason (%s)%s. Review round kept from %s; QA closes it on its next run.',
                 case when v_jason then 'Jason Paulsen' else 'phb run' end, w.meta -> 'jason_step' ->> 'reason',
                 coalesce(': ' || nullif(btrim(coalesce(p_note, '')), ''), ''), coalesce(v_after.review_entered_at::text, 'null'))) ;
  insert into public.activity_log (project_id, user_id, agent_name, action, target_table, target_id, summary, meta)
  values (w.project_id, w.user_id, 'System', 'updated', 'work_items', w.id,
          format('For Jason: %s returned to review (%s).', coalesce(w.ticket_code, w.id::text), w.meta -> 'jason_step' ->> 'reason'),
          jsonb_build_object('trigger', 'phb_return_from_jason', 'event', 'returned_from_jason', 'ticket_code', w.ticket_code,
                             'reason', w.meta -> 'jason_step' ->> 'reason', 'run_id', p_run_id, 'status_after', v_after.status,
                             'held_by_gate', v_after.held_by_gate)) ;
  return jsonb_build_object('ok', v_after.status = 'review', 'reason_code', null, 'status_after', v_after.status,
                            'assignee', v_after.assignee, 'held_by_gate', v_after.held_by_gate,
                            'review_entered_at', v_after.review_entered_at) ;
end
$function$;

create or replace function public.phb_jason_step_sweep(p_run_id uuid)
 returns jsonb
 language plpgsql
 security definer
 set search_path to 'public', 'pg_temp'
as $function$
declare
  r      public.agent_runs ;
  v_job  text ;
  v_res  jsonb ;
  v_out  jsonb := '[]'::jsonb ;
  c      record ;
begin
  -- SB-865: phb STAGE 1 calls this once per run, before the QA picks. It returns every For Jason card of the run's
  -- projects whose step is done; each goes through phb_return_from_jason (one card failing never stops the others).
  select * into r from public.agent_runs where id = p_run_id ;
  if not found or r.status <> 'running' then
    return jsonb_build_object('ok', false, 'reason_code', case when not found then 'RUN_NOT_FOUND' else 'RUN_NOT_RUNNING' end) ;
  end if ;
  v_job := coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job') ;
  for c in
    select w.id, w.ticket_code
      from public.work_items w
     where w.status = 'awaiting_jason' and not w.archived and coalesce(w.meta, '{}'::jsonb) ? 'jason_step'
       and w.project_id in (select jp.project_id from public.v_phb_job_projects jp where jp.job = v_job)
       and public.phb_jason_step_ready(w)
     order by w.updated_at
  loop
    begin
      v_res := public.phb_return_from_jason(p_run_id, c.id, null) ;
    exception when others then
      v_res := jsonb_build_object('ok', false, 'reason_code', 'GATE_OTHER', 'message', left(sqlerrm, 280)) ;
    end ;
    v_out := v_out || jsonb_build_array(jsonb_build_object('ticket', c.ticket_code) || v_res) ;
  end loop ;
  return jsonb_build_object('ok', true, 'returned', v_out) ;
end
$function$;

revoke all on function public.phb_jason_step_eligible(public.work_items, text) from public, anon ;
revoke all on function public.phb_jason_step_ready(public.work_items) from public, anon ;
revoke all on function public.phb_route_to_jason(uuid, uuid, text, text) from public, anon ;
revoke all on function public.phb_return_from_jason(uuid, uuid, text) from public, anon ;
revoke all on function public.phb_jason_step_sweep(uuid) from public, anon, authenticated ;
grant execute on function public.phb_route_to_jason(uuid, uuid, text, text) to authenticated ;
grant execute on function public.phb_return_from_jason(uuid, uuid, text) to authenticated ;
do $e1$
declare
  v_def text;
  a0 text := $a0$  jarvis_effective boolean := false;
$a0$;
  b0 text := $b0$  jarvis_effective boolean := false;
  v_js_entry boolean := false;
  v_js_exit boolean := false;
  v_js_ctx text;
  v_js_cut integer;
$b0$;
  a1 text := $a1$  status_changed := NEW.status IS DISTINCT FROM old_status;
$a1$;
  b1 text := $b1$  status_changed := NEW.status IS DISTINCT FROM old_status;
  -- SB-865 (For Jason handoff): meta.jason_step is added only by the pinned UPDATE in phb_route_to_jason
  -- (review -> awaiting_jason; the approval and the approver are kept: Jason owes a step, not a decision) and removed
  -- only by the pinned UPDATE in phb_return_from_jason (awaiting_jason -> review, no new decision needed). Frame and
  -- statement md5 are checked as in SB-770 fix1. Any other write that adds or removes it is refused.
  IF TG_OP = 'UPDATE'
     AND (COALESCE(NEW.meta, '{}'::jsonb) ? 'jason_step') IS DISTINCT FROM (COALESCE(OLD.meta, '{}'::jsonb) ? 'jason_step') THEN
    GET DIAGNOSTICS v_js_ctx = PG_CONTEXT;
    v_js_ctx := substr(v_js_ctx, position(E'\n' in v_js_ctx) + 1);
    IF left(v_js_ctx, 15) = 'SQL statement "' THEN
      IF COALESCE(NEW.meta, '{}'::jsonb) ? 'jason_step' THEN
        v_js_cut := greatest(position(E'"\nPL/pgSQL function phb_route_to_jason(uuid,uuid,text,text) line ' in v_js_ctx),
                             position(E'"\nPL/pgSQL function public.phb_route_to_jason(uuid,uuid,text,text) line ' in v_js_ctx));
        v_js_entry := v_js_cut > 16 AND md5(substr(v_js_ctx, 16, v_js_cut - 16)) = 'c6c2e1169bd975991b98128f08804687'
                      AND old_status = 'review' AND NEW.status = 'awaiting_jason';
      ELSE
        v_js_cut := greatest(position(E'"\nPL/pgSQL function phb_return_from_jason(uuid,uuid,text) line ' in v_js_ctx),
                             position(E'"\nPL/pgSQL function public.phb_return_from_jason(uuid,uuid,text) line ' in v_js_ctx));
        v_js_exit := v_js_cut > 16 AND md5(substr(v_js_ctx, 16, v_js_cut - 16)) = 'c5ea74a858f5dff8e0e4667b8668452d'
                     AND old_status = 'awaiting_jason' AND NEW.status = 'review';
      END IF;
    END IF;
    IF NOT ((v_js_entry OR v_js_exit)
            AND NEW.authority_level IS NOT DISTINCT FROM OLD.authority_level
            AND NEW.approval_status IS NOT DISTINCT FROM OLD.approval_status
            AND NEW.approved_by IS NOT DISTINCT FROM OLD.approved_by) THEN
      RAISE EXCEPTION 'GOV-001 (SB-865): meta.jason_step on ticket % is added only by phb_route_to_jason and removed only by phb_return_from_jason. Nothing was changed.', NEW.ticket_code
        USING errcode = '42501';
    END IF;
  ELSIF TG_OP = 'UPDATE' AND status_changed AND old_status = 'awaiting_jason'
        AND COALESCE(OLD.meta, '{}'::jsonb) ? 'jason_step' THEN
    -- A For Jason card leaves by another path only on a Jason decision (reject, revoke) or from his own login; it then
    -- drops its step (no returned_at, so track_review_entry opens a new review round) and the SB-644 rules below apply.
    IF NOT (public.is_jason_session()
            OR NEW.approval_status IS DISTINCT FROM OLD.approval_status
            OR NEW.approved_at IS DISTINCT FROM OLD.approved_at) THEN
      RAISE EXCEPTION 'GOV-001 (SB-865): ticket % is a For Jason card (meta.jason_step); it leaves awaiting_jason through phb_return_from_jason, or by a Jason decision. Nothing was changed.', NEW.ticket_code
        USING errcode = '42501';
    END IF;
    NEW.meta := (NEW.meta - 'jason_step') || jsonb_build_object('jason_step_history',
                  COALESCE(NEW.meta -> 'jason_step_history', '[]'::jsonb)
                  || jsonb_build_array((OLD.meta -> 'jason_step') || jsonb_build_object('left_at', now(), 'left_to', NEW.status)));
  END IF;
$b1$;
  a2 text := $a2$  IF status_changed AND NEW.status = 'awaiting_jason' THEN
$a2$;
  b2 text := $b2$  IF status_changed AND NEW.status = 'awaiting_jason' AND NOT v_js_entry THEN
$b2$;
  a3 text := $a3$     AND COALESCE(GREATEST(lvl_was, lvl), -1) >= 2
$a3$;
  b3 text := $b3$     AND COALESCE(GREATEST(lvl_was, lvl), -1) >= 2
     AND NOT v_js_exit
$b3$;
  a4 text := $a4$AND old_status = 'awaiting_jason' AND NOT jason_decided THEN$a4$;
  b4 text := $b4$AND old_status = 'awaiting_jason' AND NOT jason_decided AND NOT v_js_exit THEN$b4$;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_authority_governance()')) is distinct from '435b21acc30384b257b391967c3482a6' then
    raise exception 'SB-865: enforce_authority_governance is not 435b21ac before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.enforce_authority_governance()'::regprocedure);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a0, ''))) / pg_catalog.length(a0) <> 1 then
    raise exception 'SB-865: enforce_authority_governance anchor 1 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a0, b0);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a1, ''))) / pg_catalog.length(a1) <> 1 then
    raise exception 'SB-865: enforce_authority_governance anchor 2 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a1, b1);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a2, ''))) / pg_catalog.length(a2) <> 1 then
    raise exception 'SB-865: enforce_authority_governance anchor 3 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a2, b2);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a3, ''))) / pg_catalog.length(a3) <> 1 then
    raise exception 'SB-865: enforce_authority_governance anchor 4 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a3, b3);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a4, ''))) / pg_catalog.length(a4) <> 1 then
    raise exception 'SB-865: enforce_authority_governance anchor 5 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a4, b4);
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_authority_governance()')) is distinct from '7df702cea827db8ef120d0111d3bc9fa' then
    raise exception 'SB-865: enforce_authority_governance is not 7df702ce after the edit';
  end if;
end
$e1$;
do $e2$
declare
  v_def text;
  a0 text := $a0$     AND OLD.status IS DISTINCT FROM 'awaiting_jason' THEN
$a0$;
  b0 text := $b0$     AND OLD.status IS DISTINCT FROM 'awaiting_jason'
     -- SB-865: a For Jason handoff from review keeps its approval (enforce_authority_governance admits it only from phb_route_to_jason)
     AND NOT (OLD.status = 'review' AND COALESCE(NEW.meta, '{}'::jsonb) ? 'jason_step' AND NOT (COALESCE(OLD.meta, '{}'::jsonb) ? 'jason_step')) THEN
$b0$;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_approval_awaiting_sync()')) is distinct from 'a7fdf4528ef1c0d5cae571fcea3b1268' then
    raise exception 'SB-865: enforce_approval_awaiting_sync is not a7fdf452 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.enforce_approval_awaiting_sync()'::regprocedure);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a0, ''))) / pg_catalog.length(a0) <> 1 then
    raise exception 'SB-865: enforce_approval_awaiting_sync anchor 1 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a0, b0);
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_approval_awaiting_sync()')) is distinct from '15c3bc0c9b402f3d33d269a7dc1a9324' then
    raise exception 'SB-865: enforce_approval_awaiting_sync is not 15c3bc0c after the edit';
  end if;
end
$e2$;
do $e3$
declare
  v_def text;
  a0 text := $a0$    NEW.review_entered_at := NOW();
    NEW.review_completed_at := NULL;  -- reset completed since we are (re-)entering review
$a0$;
  b0 text := $b0$    -- SB-865: a return from the For Jason column (phb_return_from_jason) keeps the review round open, so a sign-off
    -- Jason gave while the card was with him counts for the L4 close. Any other entry starts a new round (SB-805).
    IF NOT (OLD.status = 'awaiting_jason' AND OLD.review_entered_at IS NOT NULL
            AND COALESCE(OLD.meta, '{}'::jsonb) ? 'jason_step' AND NOT (COALESCE(NEW.meta, '{}'::jsonb) ? 'jason_step')
            AND (NEW.meta -> 'jason_step_history' -> -1) ? 'returned_at'
            AND (NEW.meta -> 'jason_step_history' -> -1 ->> 'routed_at') IS NOT DISTINCT FROM (OLD.meta -> 'jason_step' ->> 'routed_at')
            AND (OLD.meta -> 'jason_step' ->> 'review_entered_at')::timestamptz IS NOT DISTINCT FROM OLD.review_entered_at) THEN
      NEW.review_entered_at := NOW();
    END IF;
    NEW.review_completed_at := NULL;  -- reset completed since we are (re-)entering review
$b0$;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.track_review_entry()')) is distinct from '7ef3ee26424e08e2dab0ae46bac6fe5b' then
    raise exception 'SB-865: track_review_entry is not 7ef3ee26 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.track_review_entry()'::regprocedure);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a0, ''))) / pg_catalog.length(a0) <> 1 then
    raise exception 'SB-865: track_review_entry anchor 1 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a0, b0);
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.track_review_entry()')) is distinct from 'f44cb3ab7b0886a4509294fd3636ab2b' then
    raise exception 'SB-865: track_review_entry is not f44cb3ab after the edit';
  end if;
end
$e3$;
do $e4$
declare
  v_def text;
  a0 text := $a0$  IF NEW.assignee = 'Jason Paulsen' THEN RETURN NEW; END IF;
$a0$;
  b0 text := $b0$  IF NEW.assignee = 'Jason Paulsen' THEN RETURN NEW; END IF;
  -- SB-865: a card coming back from the For Jason column re-enters review without a WIP hold (it held this slot before)
  IF TG_OP = 'UPDATE' AND OLD.status = 'awaiting_jason' AND COALESCE(OLD.meta, '{}'::jsonb) ? 'jason_step'
     AND NOT (COALESCE(NEW.meta, '{}'::jsonb) ? 'jason_step') THEN RETURN NEW; END IF;
$b0$;
  a1 text := $a1$  v_idle INTEGER;
$a1$;
  b1 text := $b1$  v_idle INTEGER;
  v_human INTEGER;
$b1$;
  a2 text := $a2$    SELECT count(*)::int - v_count INTO v_idle FROM work_items w
$a2$;
  b2 text := $b2$    -- SB-865: rows waiting on a person (SB-786 wait_class other than agent) are not counted (wip_load); record them
    SELECT count(*) FILTER (WHERE EXISTS (SELECT 1 FROM v_review_sla_classified c WHERE c.id = w.id AND c.wait_class <> 'agent'))::int,
           count(*)::int - v_count
             - count(*) FILTER (WHERE EXISTS (SELECT 1 FROM v_review_sla_classified c WHERE c.id = w.id AND c.wait_class <> 'agent'))::int
      INTO v_human, v_idle FROM work_items w
$b2$;
  a3 text := $a3$        'idle_excluded', v_idle));$a3$;
  b3 text := $b3$        'idle_excluded', v_idle, 'human_excluded', v_human));$b3$;
  a4 text := $a4$'held_under',NEW.assignee,'idle_excluded',v_idle,$a4$;
  b4 text := $b4$'held_under',NEW.assignee,'idle_excluded',v_idle,'human_excluded',v_human,$b4$;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_review_wip_limit()')) is distinct from 'c1da7c9a120c479cfd38aa31ccf4d67e' then
    raise exception 'SB-865: enforce_review_wip_limit is not c1da7c9a before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.enforce_review_wip_limit()'::regprocedure);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a0, ''))) / pg_catalog.length(a0) <> 1 then
    raise exception 'SB-865: enforce_review_wip_limit anchor 1 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a0, b0);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a1, ''))) / pg_catalog.length(a1) <> 1 then
    raise exception 'SB-865: enforce_review_wip_limit anchor 2 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a1, b1);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a2, ''))) / pg_catalog.length(a2) <> 1 then
    raise exception 'SB-865: enforce_review_wip_limit anchor 3 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a2, b2);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a3, ''))) / pg_catalog.length(a3) <> 1 then
    raise exception 'SB-865: enforce_review_wip_limit anchor 4 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a3, b3);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a4, ''))) / pg_catalog.length(a4) <> 1 then
    raise exception 'SB-865: enforce_review_wip_limit anchor 5 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a4, b4);
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_review_wip_limit()')) is distinct from '1bfc22b04574dc0f730d971db3dd67d4' then
    raise exception 'SB-865: enforce_review_wip_limit is not 1bfc22b0 after the edit';
  end if;
end
$e4$;
do $e5$
declare
  v_def text;
  a0 text := $a0$     AND wip_last_activity_at(w.id) > v_cutoff;
$a0$;
  b0 text := $b0$     AND wip_last_activity_at(w.id) > v_cutoff
     -- SB-865: a review row waiting on a person (SB-786 wait_class other than agent) is not agent review load
     AND (p_lane <> 'review' OR NOT EXISTS (SELECT 1 FROM v_review_sla_classified c WHERE c.id = w.id AND c.wait_class <> 'agent'));
$b0$;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.wip_load(text,text,uuid,uuid)')) is distinct from 'c6bbd4dd35986cd760335c8c2b4bdb04' then
    raise exception 'SB-865: wip_load is not c6bbd4dd before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.wip_load(text,text,uuid,uuid)'::regprocedure);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a0, ''))) / pg_catalog.length(a0) <> 1 then
    raise exception 'SB-865: wip_load anchor 1 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a0, b0);
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.wip_load(text,text,uuid,uuid)')) is distinct from '8dde92f8ebc0d8b45352952116a5d078' then
    raise exception 'SB-865: wip_load is not 8dde92f8 after the edit';
  end if;
end
$e5$;
do $e6$
declare
  v_def text;
  a0 text := $a0$  if coalesce(w.authority_level, 0) >= 4 and w.status is distinct from 'review' then
$a0$;
  b0 text := $b0$  if coalesce(w.authority_level, 0) >= 4 and w.status is distinct from 'review'
     -- SB-865: or a For Jason card handed over for this sign-off (phb_route_to_jason, reason L4_SIGNOFF; review round kept)
     and not (w.status = 'awaiting_jason' and w.meta -> 'jason_step' ->> 'reason' = 'L4_SIGNOFF') then
$b0$;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)')) is distinct from '12740885e3400dfd0e9e4f96164c1419' then
    raise exception 'SB-865: signoff_test_case_uat is not 12740885 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)'::regprocedure);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a0, ''))) / pg_catalog.length(a0) <> 1 then
    raise exception 'SB-865: signoff_test_case_uat anchor 1 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a0, b0);
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)')) is distinct from '5f783177bd111af3dfe376bf69de412c' then
    raise exception 'SB-865: signoff_test_case_uat is not 5f783177 after the edit';
  end if;
end
$e6$;
do $holder$
declare
  v_def text;
  a0 text := $a0$('public.enforce_authority_governance()', '435b21acc30384b257b391967c3482a6')$a0$;
  b0 text := $b0$('public.enforce_authority_governance()', '7df702cea827db8ef120d0111d3bc9fa')$b0$;
  a1 text := $a1$('public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)', '12740885e3400dfd0e9e4f96164c1419')$a1$;
  b1 text := $b1$('public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)', '5f783177bd111af3dfe376bf69de412c')$b1$;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from '742483d2165d522cfd5ba78c5d751401' then
    raise exception 'SB-865: pe_governance_drift_checks (H15 pins) is not 742483d2 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a0, ''))) / pg_catalog.length(a0) <> 1 then
    raise exception 'SB-865: pe_governance_drift_checks (H15 pins) anchor 1 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a0, b0);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a1, ''))) / pg_catalog.length(a1) <> 1 then
    raise exception 'SB-865: pe_governance_drift_checks (H15 pins) anchor 2 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a1, b1);
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'a205d8460d5532d3ecd075e99f6b9003' then
    raise exception 'SB-865: pe_governance_drift_checks (H15 pins) is not a205d846 after the edit';
  end if;
end
$holder$;
insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
select t.work_item_id, 4, 'governance_change',
       case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'JARVIS — Master Orchestrator' else 'Jason Paulsen' end, 'approved',
       'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 a205d8460d5532d3ecd075e99f6b9003 | sb865_for_jason_handoff: H15 pins enforce_authority_governance 435b21ac -> 7df702ce, signoff_test_case_uat 12740885 -> 5f783177; holder 742483d2 -> a205d846 | override token ' || t.id::text
       || ' | quote md5 ' || pg_catalog.md5(t.quote) || ' | basis: '
       || case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'DL-1 standing instruction point 1, TEST build of approved SB-865' else 'Jason''s words in the token quote' end
  from public.ddl_override_tokens t
 where t.id::text = pg_catalog.current_setting('supabrain.ddl_override') and t.txid = pg_catalog.txid_current();
do $post$
declare v_bad text; v_h15v integer; v_h15p integer; v_h17v integer; v_h17p integer; v_tok text := pg_catalog.current_setting('supabrain.ddl_override');
begin
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_authority_governance()')) is distinct from '7df702cea827db8ef120d0111d3bc9fa' then 'enforce_authority_governance_not_7df702ce' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_approval_awaiting_sync()')) is distinct from '15c3bc0c9b402f3d33d269a7dc1a9324' then 'enforce_approval_awaiting_sync_not_15c3bc0c' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.track_review_entry()')) is distinct from 'f44cb3ab7b0886a4509294fd3636ab2b' then 'track_review_entry_not_f44cb3ab' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_review_wip_limit()')) is distinct from '1bfc22b04574dc0f730d971db3dd67d4' then 'enforce_review_wip_limit_not_1bfc22b0' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.wip_load(text,text,uuid,uuid)')) is distinct from '8dde92f8ebc0d8b45352952116a5d078' then 'wip_load_not_8dde92f8' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)')) is distinct from '5f783177bd111af3dfe376bf69de412c' then 'signoff_test_case_uat_not_5f783177' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'a205d8460d5532d3ecd075e99f6b9003' then 'pe_governance_drift_checks_not_a205d846' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-865 apply post-check failed: %', v_bad;
  end if;
  if (select pg_catalog.string_agg(p.oid::regprocedure::text || '|' || p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text, ';' order by p.oid::regprocedure::text)
        from pg_catalog.pg_proc p where p.oid in ('public.enforce_authority_governance()'::regprocedure, 'public.enforce_approval_awaiting_sync()'::regprocedure, 'public.track_review_entry()'::regprocedure, 'public.enforce_review_wip_limit()'::regprocedure, 'public.wip_load(text,text,uuid,uuid)'::regprocedure, 'public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)'::regprocedure, 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure)) is distinct from pg_catalog.current_setting('sb865.props') then
    raise exception 'SB-865 apply post-check: a changed function lost or changed a property (volatility, security, config, acl, owner)';
  end if;
  if (select t.used_count from public.ddl_override_tokens t where t.id::text = v_tok) < 1 then
    raise exception 'SB-865 apply post-check: the override was not used';
  end if;
  select count(*) filter (where d.check_code = 'H15' and d.is_violation),
         count(*) filter (where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: 32 functions and 17 triggers match the pins%'),
         count(*) filter (where d.check_code = 'H17' and d.is_violation),
         count(*) filter (where d.check_code = 'H17' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: %')
    into v_h15v, v_h15p, v_h17v, v_h17p
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d;
  if v_h15v <> 0 or v_h15p <> 1 or v_h17v <> 0 or v_h17p <> 1 then
    raise exception 'SB-865 apply post-check: H15 or H17 is not green (H15 %/%, H17 %/% violations/pass rows)', v_h15v, v_h15p, v_h17v, v_h17p;
  end if;

end
$post$;
do $newfns_post$
declare v_bad text;
begin
  select pg_catalog.string_agg(f.sig || ' (' || coalesce(pg_catalog.md5(p.prosrc), 'absent') || ')', ', ') into v_bad
    from (values
    ('public.phb_jason_step_eligible(public.work_items,text)', array['a04b0df1ecfbeb5a9b3aedae497bf9c9']),
    ('public.phb_jason_step_ready(public.work_items)', array['03c4a402c3820b1a942d23d6c065e2c2']),
    ('public.phb_route_to_jason(uuid,uuid,text,text)', array['6a83c3921543a8f13b6e5950d22e4a77']),
    ('public.phb_return_from_jason(uuid,uuid,text)', array['009381b0ba9c62148ddacc61712f8e46']),
    ('public.phb_jason_step_sweep(uuid)', array['77049d211474387a3c794886460b4894'])
    ) f (sig, ok)
    left join pg_catalog.pg_proc p on p.oid = pg_catalog.to_regprocedure(f.sig)
   where coalesce(pg_catalog.md5(p.prosrc), 'absent') <> all (f.ok);
  if v_bad is not null then
    raise exception 'SB-865 apply post-check: unexpected state of the new functions: %', v_bad;
  end if;
end
$newfns_post$;
;
