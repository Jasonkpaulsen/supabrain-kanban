select set_config('application_name', 'attended:jason:SB-662', true) ;
-- REBASED v2 (Supabase Platform Engineer, 2026-11-20): package 5c3c4b37 text with one change. activity_log_action_check allows only
-- created|updated|archived|commented|moved|shared|unshared, so the two activity_log inserts use action 'commented' (as cron_health_check does)
-- and carry the event name in meta.artifact ('sql_audit_integrity_fail' / 'sql_audit_daily_digest'). The original raised 23514 on every digest and every FAIL.
-- REBASED v3 (TEST rehearsal 2026-11-20): (a) trigger names are stored and compared as schema.table.trigger from pg_namespace/pg_class, because
-- regclass::text depends on search_path (the migration session prints sql_audit_log..., the search_path='' function prints public.sql_audit_log...,
-- so v2 reported all 43 triggers missing); (b) project/user are the SB constants cron_health_check uses, not a lookup of the SB-662 row.
-- 1. audit triggers (Standard v1.0 "Adding a table" recipe), 7 tables
create trigger sql_audit_row_removal after delete on public.articles referencing old table as removed_rows for each statement execute function public.sql_audit_row_removal() ;
create trigger sql_audit_truncation after truncate on public.articles for each statement execute function public.sql_audit_truncation() ;
create trigger sql_audit_row_removal after delete on public.crm_contact_points referencing old table as removed_rows for each statement execute function public.sql_audit_row_removal() ;
create trigger sql_audit_truncation after truncate on public.crm_contact_points for each statement execute function public.sql_audit_truncation() ;
create trigger sql_audit_row_removal after delete on public.crm_steward_decisions referencing old table as removed_rows for each statement execute function public.sql_audit_row_removal() ;
create trigger sql_audit_truncation after truncate on public.crm_steward_decisions for each statement execute function public.sql_audit_truncation() ;
create trigger sql_audit_row_removal after delete on public.crm_people referencing old table as removed_rows for each statement execute function public.sql_audit_row_removal() ;
create trigger sql_audit_truncation after truncate on public.crm_people for each statement execute function public.sql_audit_truncation() ;
create trigger sql_audit_row_removal after delete on public.crm_external_ids referencing old table as removed_rows for each statement execute function public.sql_audit_row_removal() ;
create trigger sql_audit_truncation after truncate on public.crm_external_ids for each statement execute function public.sql_audit_truncation() ;
create trigger sql_audit_row_removal after delete on public.crm_affiliations referencing old table as removed_rows for each statement execute function public.sql_audit_row_removal() ;
create trigger sql_audit_truncation after truncate on public.crm_affiliations for each statement execute function public.sql_audit_truncation() ;
create trigger sql_audit_row_removal after delete on public.crm_organizations referencing old table as removed_rows for each statement execute function public.sql_audit_row_removal() ;
create trigger sql_audit_truncation after truncate on public.crm_organizations for each statement execute function public.sql_audit_truncation() ;
-- 2. insert-only guard on lce_deletion_log (users_insert_own policy untouched, SB-491)
create function public.lce_deletion_log_guard() returns trigger language plpgsql set search_path = '' as $f$
begin
  raise exception 'SB-662: lce_deletion_log is insert-only' using errcode = '42501';
end
$f$ ;
create trigger lce_deletion_log_guard before update or delete on public.lce_deletion_log for each row execute function public.lce_deletion_log_guard() ;
create trigger lce_deletion_log_no_truncate before truncate on public.lce_deletion_log for each statement execute function public.lce_deletion_log_guard() ;
-- 3. expected-trigger config row
create table public.sql_audit_config (key text primary key, value jsonb not null, updated_at timestamptz not null default now()) ;
alter table public.sql_audit_config enable row level security ;
revoke all on public.sql_audit_config from anon, authenticated ;
insert into public.sql_audit_config (key, value)
select 'expected_triggers', jsonb_build_object('count', count(*), 'triggers', jsonb_agg(n.nspname || '.' || c.relname || '.' || t.tgname order by n.nspname, c.relname, t.tgname))
from pg_trigger t join pg_class c on c.oid = t.tgrelid join pg_namespace n on n.oid = c.relnamespace
where not t.tgisinternal and (t.tgname like 'sql_audit_%' or t.tgname like 'lce_deletion_log_%') ;
-- 4. integrity check
create function public.sql_audit_integrity() returns jsonb language plpgsql security definer set search_path = '' as $f$
declare
  exp jsonb; gaps text[] := '{}'; t text; ok boolean; pid uuid; uid uuid;
begin
  select value into exp from public.sql_audit_config where key = 'expected_triggers';
  if exp is null then gaps := gaps || 'config row missing'; end if;
  for t in select jsonb_array_elements_text(coalesce(exp->'triggers', '[]')) loop
    select exists (select 1 from pg_trigger g join pg_class c on c.oid = g.tgrelid join pg_namespace n on n.oid = c.relnamespace
      where not g.tgisinternal and g.tgenabled = 'O' and n.nspname || '.' || c.relname || '.' || g.tgname = t) into ok;
    if not ok then gaps := gaps || ('trigger missing or disabled: ' || t) ; end if;
  end loop;
  if to_regclass('public.sql_audit_log') is null then gaps := gaps || 'sql_audit_log missing'::text; end if;
  if not exists (select 1 from pg_event_trigger where evtname = 'sql_audit_object_removal' and evtenabled = 'O') then gaps := gaps || 'event trigger sql_audit_object_removal missing or disabled'::text; end if;
  for t in select unnest(array['public.sql_audit_row_removal()','public.sql_audit_truncation()','public.sql_audit_object_removal()','public.sql_audit_log_guard()','public.sql_audit_caller_uid()','public.lce_deletion_log_guard()']) loop
    if to_regprocedure(t) is null then gaps := gaps || ('function missing: ' || t) ; end if;
  end loop;
  if cardinality(gaps) > 0 then
    pid := 'a07a7f3d-722f-468f-81fa-84e2c5fba704'; uid := '5ecbd44a-a3e2-4363-9133-dff3851ba0f5';
    insert into public.activity_log (project_id, user_id, agent_name, action, target_table, summary, meta)
    values (pid, uid, 'sql_audit_integrity', 'commented', 'scheduled_health', 'SQL audit integrity FAIL: ' || cardinality(gaps) || ' gap(s)', jsonb_build_object('artifact', 'sql_audit_integrity_fail', 'gaps', to_jsonb(gaps))) ;
    return jsonb_build_object('status', 'FAIL', 'gaps', to_jsonb(gaps)) ;
  end if;
  return jsonb_build_object('status', 'OK', 'expected', exp->'count') ;
end
$f$ ;
-- 5. daily digest
create function public.sql_audit_daily_digest() returns jsonb language plpgsql security definer set search_path = '' as $f$
declare d jsonb; unattr bigint; pid uuid; uid uuid;
begin
  select coalesce(jsonb_agg(jsonb_build_object('operation', operation, 'object', schema_name || '.' || object_name, 'application_name', coalesce(application_name, '(none)'), 'events', n, 'rows', r) order by n desc), '[]')
    into d from (select operation, schema_name, object_name, application_name, count(*) n, sum(rows_affected) r
                 from public.sql_audit_log where created_at > now() - interval '24 hours' group by 1, 2, 3, 4) s;
  select count(*) into unattr from public.sql_audit_log where created_at > now() - interval '24 hours'
    and (application_name is null or application_name not like '%:%') ;
  pid := 'a07a7f3d-722f-468f-81fa-84e2c5fba704'; uid := '5ecbd44a-a3e2-4363-9133-dff3851ba0f5';
  insert into public.activity_log (project_id, user_id, agent_name, action, target_table, summary, meta)
  values (pid, uid, 'sql_audit_daily_digest', 'commented', 'scheduled_health', 'SQL audit digest, last 24 h', jsonb_build_object('artifact', 'sql_audit_daily_digest', 'groups', d, 'unattributed', unattr)) ;
  return jsonb_build_object('groups', d, 'unattributed', unattr) ;
end
$f$ ;
revoke execute on function public.sql_audit_integrity(), public.sql_audit_daily_digest(), public.lce_deletion_log_guard() from public, anon, authenticated ;
;
