-- ============================================================================
-- SB-829 migration_PROD.sql: sb829_agent_last_run_sync, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-10.
-- Trigger trg_sb829_agent_runs_last_run_at keeps agents.last_run_at >= max(agent_runs.started_at) (greatest); one-time backfill of behind/NULL rows (AC1: 0 behind, 0 NULL).
-- Design: package 1491a417 (comment 40d8767e), spec sprint_l3/prompt2/docs/SB-829-spec-2026-12-09.md 7feaa40b, Jason B4 2026-12-10 10:19 ET. Built from process/package-template (SB-887). Basis words.
-- Order: authority (words) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb829_agent_last_run_sync with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-829', true);

-- WORDS (basis words, as SB-889): Jason's own words recorded with public.audit_record_jason_decision on SB-829, for an
-- L4 change that touches no ddl_guard-protected object. Fill the two bracketed placeholders with fill.py.
do $words$
declare
  v_quote text := nullif($w$I approve the SB-829 production apply: migration_PROD.sql md5 a413252b, new trigger function sb829_sync_agent_last_run_at c281cb3e (absent before) on trg_sb829_agent_runs_last_run_at, and the one-time last_run_at backfill so 0 agents are behind and 0 are NULL; if last_run_at syncing goes wrong, roll back with rollback_PROD.sql md5 dbc4172f.$w$, '<JASON' || '_APPLY_WORDS>');
  v_said  timestamptz := '2026-12-10T12:17:00-05:00'::timestamptz;
  v_id    uuid;
begin
  if public.is_blank_text(v_quote) then
    raise exception 'SB-829: migration_PROD.sql is not filled with Jason''s words. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-829', 'c281cb3e']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-829: migration_PROD.sql: Jason''s words must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-829', 'c281cb3e'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said < pg_catalog.now() - interval '24 hours' or v_said > pg_catalog.now() + interval '5 minutes' then
    raise exception 'SB-829: migration_PROD.sql: said_at % must be within the last 24 hours and at most 5 minutes ahead. Nothing was applied.', v_said using errcode = '22023';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-829: migration_PROD.sql: production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  v_id := public.audit_record_jason_decision('1ae53cc7-c88e-452a-917a-e849e272bee4'::uuid, 2, 'schema_change_minor', 'approved', v_quote, v_said,
                                             'SB-829 production apply: migration_PROD.sql');
  perform pg_catalog.set_config('sb887.words_audit', v_id::text, true);
  perform pg_catalog.set_config('sb887.words_quote', v_quote, true);
  raise notice 'SB-829 words recorded: governance_audit %', v_id;
end
$words$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-829: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-829: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-829: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = '1d3d292f4c28604cb6b60ba209481790'
     and l.migration_name ~ '^sb829_agent_last_run_sync(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-829): no TEST migration with stored md5 1d3d292f named like ^sb829_agent_last_run_sync(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb829_agent_last_run_sync_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-829): TEST was rolled back after % (%); re-apply on TEST (sb829_agent_last_run_sync_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-829): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb829_agent_last_run_sync (SB-829): package 1491a417740eb28c7c636f4173ca578d (System Architect, comment 40d8767e, phb-sb run 376d9a8c,
-- 2026-12-09 14:41 ET; spec 7feaa40b) wrapped in the package template. AC1 per Jason's B4 (2026-12-10 10:19 ET): greatest,
-- met when 0 agents are behind max(agent_runs.started_at) and 0 agents with runs are NULL. Nothing is lowered.
-- Changes to 1491a417 (README section 5): W1 no application_name line (set above); W2 the function is created only when
-- absent (prosrc c281cb3e8eca7aadbbcd0da77055398d); W3 create OR REPLACE trigger + enable trigger, so it re-applies after the no-DROP
-- rollback; W4 public.sb829_last_run_at_backfill snapshot of each raised row (for the rollback); W5 preflight and post-check.
set local lock_timeout = '5s';

do $preflight$
declare
  v_bad  text[] := '{}';
  v_fn   record;
  v_tg   record;
  v_n    bigint;
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-829 preflight: needs a postgres session (session_user %). Nothing was applied.', session_user;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.start_agent_run(uuid,uuid,uuid,text)'))
       is distinct from 'cf9ef6af38bc1d8e2daff272f8ce072d' then
    v_bad := v_bad || 'start_agent_run is not cf9ef6af (the design read it)'::text;
  end if;
  if (select pg_catalog.format_type(a.atttypid, a.atttypmod) from pg_catalog.pg_attribute a where a.attrelid = 'public.agent_runs'::regclass and a.attname = 'agent_id' and not a.attisdropped) is distinct from 'uuid'
     or (select pg_catalog.format_type(a.atttypid, a.atttypmod) from pg_catalog.pg_attribute a where a.attrelid = 'public.agent_runs'::regclass and a.attname = 'started_at' and not a.attisdropped) is distinct from 'timestamp with time zone'
     or (select pg_catalog.format_type(a.atttypid, a.atttypmod) from pg_catalog.pg_attribute a where a.attrelid = 'public.agents'::regclass and a.attname = 'last_run_at' and not a.attisdropped) is distinct from 'timestamp with time zone' then
    v_bad := v_bad || 'agent_runs.agent_id/started_at or agents.last_run_at is missing or has another type'::text;
  end if;
  select p.oid, pg_catalog.md5(p.prosrc) as h, p.prosecdef, p.proconfig, p.proowner::regrole::text as own into v_fn
    from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.sb829_sync_agent_last_run_at()');
  if v_fn.oid is not null and (v_fn.h is distinct from 'c281cb3e8eca7aadbbcd0da77055398d' or not v_fn.prosecdef or v_fn.proconfig is distinct from array['search_path=public']) then
    v_bad := v_bad || ('public.sb829_sync_agent_last_run_at() exists with another body or attributes (' || coalesce(v_fn.h, '?') || ')');
  end if;
  select t.oid, t.tgfoid, t.tgtype, t.tgenabled,
         (select pg_catalog.array_agg(att.attname::text order by att.attname) from pg_catalog.unnest(t.tgattr::int2[]) k (n)
            join pg_catalog.pg_attribute att on att.attrelid = t.tgrelid and att.attnum = k.n) as cols
    into v_tg from pg_catalog.pg_trigger t
   where t.tgrelid = 'public.agent_runs'::regclass and t.tgname = 'trg_sb829_agent_runs_last_run_at' and not t.tgisinternal;
  if v_tg.oid is not null and (v_fn.oid is null or v_tg.tgfoid <> v_fn.oid or v_tg.tgtype <> 21 or v_tg.cols is distinct from array['agent_id', 'started_at']) then
    v_bad := v_bad || 'trg_sb829_agent_runs_last_run_at exists with another function or shape'::text;
  end if;
  select pg_catalog.count(*) into v_n
    from public.agents a join (select agent_id, max(started_at) as m from public.agent_runs where agent_id is not null group by agent_id) r on r.agent_id = a.id
   where (a.last_run_at is null or a.last_run_at < r.m)
     and a.status = 'active' and coalesce(pg_catalog.btrim(a.system_prompt), '') = '' and not coalesce((a.meta ->> 'qa_fixture')::boolean, false);
  if v_n > 0 then
    v_bad := v_bad || (v_n || ' behind/NULL agents are active with an empty system_prompt (trg_agent_prompt_present would refuse the backfill)');
  end if;
  perform pg_catalog.set_config('sb829.behind_before', (select pg_catalog.count(*) from public.agents a join (select agent_id, max(started_at) as m from public.agent_runs where agent_id is not null group by agent_id) r on r.agent_id = a.id where a.last_run_at < r.m)::text, true);
  perform pg_catalog.set_config('sb829.nulls_before', (select pg_catalog.count(*) from public.agents a where a.last_run_at is null and exists (select 1 from public.agent_runs x where x.agent_id = a.id))::text, true);
  perform pg_catalog.set_config('sb829.kept_before',
    (select coalesce(pg_catalog.md5(pg_catalog.string_agg(a.id::text || '|' || coalesce(a.last_run_at::text, 'null'), ',' order by a.id)), 'none')
       from public.agents a left join (select agent_id, max(started_at) as m from public.agent_runs where agent_id is not null group by agent_id) r on r.agent_id = a.id
      where not (r.m is not null and (a.last_run_at is null or a.last_run_at < r.m))), true);
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-829 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-829 preflight ok: behind %, NULL %, function %, trigger %', pg_catalog.current_setting('sb829.behind_before'),
    pg_catalog.current_setting('sb829.nulls_before'), case when v_fn.oid is null then 'absent' else 'present (kept)' end,
    case when v_tg.oid is null then 'absent' else 'present (' || v_tg.tgenabled::text || ')' end;
end
$preflight$;

-- W4: rollback snapshot (one row per agent the backfill raises; kept, never deleted; RLS on, no client access)
create table if not exists public.sb829_last_run_at_backfill (
  agent_id         uuid primary key,
  prev_last_run_at timestamptz,
  raised_to        timestamptz not null,
  raised_at        timestamptz not null default pg_catalog.now(),
  restored_at      timestamptz,
  migration        text not null
);
alter table public.sb829_last_run_at_backfill enable row level security;
revoke all on table public.sb829_last_run_at_backfill from public, anon, authenticated;
comment on table public.sb829_last_run_at_backfill is 'SB-829: previous agents.last_run_at of each row the sb829_agent_last_run_sync backfill raised; read by sb829_agent_last_run_sync_rollback to restore it.';

-- 1491a417 (W2: created only when absent; the function text is the package's, byte for byte)
do $mkfn$
begin
  if pg_catalog.to_regprocedure('public.sb829_sync_agent_last_run_at()') is null then
    execute $ddl$create or replace function public.sb829_sync_agent_last_run_at()
returns trigger
language plpgsql
security definer
set search_path = public
as $fn$
begin
  if new.agent_id is not null and new.started_at is not null then
    begin
      update public.agents a
         set last_run_at = new.started_at
       where a.id = new.agent_id
         and (a.last_run_at is null or a.last_run_at < new.started_at) ;
    exception when check_violation then
      raise warning 'SB-829: last_run_at sync skipped for agent % (%)', new.agent_id, sqlerrm ;
    end ;
  end if ;
  return null ;
end ;
$fn$$ddl$;
    raise notice 'SB-829: created public.sb829_sync_agent_last_run_at()';
  else
    raise notice 'SB-829: public.sb829_sync_agent_last_run_at() already present with prosrc c281cb3e (kept, not re-created)';
  end if;
end
$mkfn$;
revoke all on function public.sb829_sync_agent_last_run_at() from public, anon, authenticated ;
create or replace trigger trg_sb829_agent_runs_last_run_at
  after insert or update of started_at, agent_id on public.agent_runs
  for each row execute function public.sb829_sync_agent_last_run_at() ;
alter table public.agent_runs enable trigger trg_sb829_agent_runs_last_run_at;

-- W4 snapshot, then 1491a417's backfill (verbatim): same predicate, same transaction; agent_runs is locked by the trigger DDL
insert into public.sb829_last_run_at_backfill as s (agent_id, prev_last_run_at, raised_to, raised_at, restored_at, migration)
select a.id, a.last_run_at, r.m, pg_catalog.now(), null, 'sb829_agent_last_run_sync'
  from public.agents a
  join (select agent_id, max(started_at) as m from public.agent_runs where agent_id is not null group by agent_id) r on r.agent_id = a.id
 where a.last_run_at is null or a.last_run_at < r.m
on conflict (agent_id) do update
   set prev_last_run_at = excluded.prev_last_run_at, raised_to = excluded.raised_to, raised_at = excluded.raised_at,
       restored_at = null, migration = excluded.migration;
update public.agents a
   set last_run_at = r.m
  from (select agent_id, max(started_at) as m from public.agent_runs where agent_id is not null group by agent_id) r
 where r.agent_id = a.id
   and (a.last_run_at is null or a.last_run_at < r.m) ;

do $postcheck$
declare
  v_bad  text[] := '{}';
  v_fn   record;
  v_tg   record;
  v_raised bigint;
  v_kept text;
begin
  select p.oid, pg_catalog.md5(p.prosrc) as h, p.prosecdef, p.proconfig, p.proowner::regrole::text as own into v_fn
    from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.sb829_sync_agent_last_run_at()');
  if v_fn.oid is null or v_fn.h is distinct from 'c281cb3e8eca7aadbbcd0da77055398d' or not v_fn.prosecdef or v_fn.proconfig is distinct from array['search_path=public'] then
    v_bad := v_bad || ('function is not c281cb3e SECURITY DEFINER search_path=public (' || coalesce(v_fn.h, 'absent') || ')');
  end if;
  if v_fn.oid is not null and (pg_catalog.has_function_privilege('anon', v_fn.oid, 'EXECUTE') or pg_catalog.has_function_privilege('authenticated', v_fn.oid, 'EXECUTE')
     or exists (select 1 from pg_catalog.pg_proc p, pg_catalog.aclexplode(p.proacl) x where p.oid = v_fn.oid and x.grantee = 0)) then
    v_bad := v_bad || 'function executable by PUBLIC, anon or authenticated'::text;
  end if;
  select t.oid, t.tgfoid, t.tgtype, t.tgenabled,
         (select pg_catalog.array_agg(att.attname::text order by att.attname) from pg_catalog.unnest(t.tgattr::int2[]) k (n)
            join pg_catalog.pg_attribute att on att.attrelid = t.tgrelid and att.attnum = k.n) as cols
    into v_tg from pg_catalog.pg_trigger t
   where t.tgrelid = 'public.agent_runs'::regclass and t.tgname = 'trg_sb829_agent_runs_last_run_at' and not t.tgisinternal;
  if v_tg.oid is null or v_tg.tgfoid <> v_fn.oid or v_tg.tgtype <> 21 or v_tg.tgenabled <> 'O' or v_tg.cols is distinct from array['agent_id', 'started_at'] then
    v_bad := v_bad || ('trigger trg_sb829_agent_runs_last_run_at is not AFTER INSERT OR UPDATE OF agent_id, started_at FOR EACH ROW, enabled (' || coalesce(v_tg.tgenabled::text, 'absent') || ')');
  end if;
  if (select pg_catalog.count(*) from public.agents a join (select agent_id, max(started_at) as m from public.agent_runs where agent_id is not null group by agent_id) r on r.agent_id = a.id where a.last_run_at < r.m) <> 0 or (select pg_catalog.count(*) from public.agents a where a.last_run_at is null and exists (select 1 from public.agent_runs x where x.agent_id = a.id)) <> 0 then
    v_bad := v_bad || ('AC1 (B4): behind ' || (select pg_catalog.count(*) from public.agents a join (select agent_id, max(started_at) as m from public.agent_runs where agent_id is not null group by agent_id) r on r.agent_id = a.id where a.last_run_at < r.m) || ', NULL ' || (select pg_catalog.count(*) from public.agents a where a.last_run_at is null and exists (select 1 from public.agent_runs x where x.agent_id = a.id)) || '; expected 0 and 0');
  end if;
  select pg_catalog.count(*) into v_raised from public.sb829_last_run_at_backfill s join public.agents a on a.id = s.agent_id
   where s.raised_at = pg_catalog.now() and s.restored_at is null and a.last_run_at = s.raised_to;
  if v_raised <> (select pg_catalog.count(*) from public.sb829_last_run_at_backfill s where s.raised_at = pg_catalog.now()) then
    v_bad := v_bad || 'a snapshot row of this transaction does not match its agent'::text;
  end if;
  select coalesce(pg_catalog.md5(pg_catalog.string_agg(a.id::text || '|' || coalesce(a.last_run_at::text, 'null'), ',' order by a.id)), 'none') into v_kept
    from public.agents a where not exists (select 1 from public.sb829_last_run_at_backfill s where s.agent_id = a.id and s.raised_at = pg_catalog.now());
  if v_kept is distinct from pg_catalog.current_setting('sb829.kept_before', true) then
    v_bad := v_bad || 'an agent outside the backfill set changed (greatest: nothing may move)'::text;
  end if;
  if not (select c.relrowsecurity from pg_catalog.pg_class c where c.oid = 'public.sb829_last_run_at_backfill'::regclass)
     or pg_catalog.has_table_privilege('anon', 'public.sb829_last_run_at_backfill', 'SELECT') or pg_catalog.has_table_privilege('authenticated', 'public.sb829_last_run_at_backfill', 'SELECT') then
    v_bad := v_bad || 'snapshot table without RLS or readable by anon/authenticated'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-829 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-829 build record: function %, trigger enabled, raised % (behind % + NULL % before), AC1 behind 0 / NULL 0, others unchanged %',
    v_fn.h, v_raised, pg_catalog.current_setting('sb829.behind_before'), pg_catalog.current_setting('sb829.nulls_before'), v_kept;
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis words: arm = the quote of the override armed in this transaction on SB-829 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-829';
  c_wi       constant uuid := '1ae53cc7-c88e-452a-917a-e849e272bee4';
  c_basis    constant text := 'words';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^((function|function_attr|acl):.*public\.sb829_sync_agent_last_run_at\(|trigger:public\.agent_runs\.trg_sb829_agent_runs_last_run_at$|(relation|acl|column|constraint|index):.*public\.sb829_last_run_at_backfill)';
  c_objempty constant boolean := false;
  c_unfilled constant text := 'a413252bbd0bd07b9539248bedda355d';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-829/build', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
