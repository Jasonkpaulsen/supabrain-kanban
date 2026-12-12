-- SB-778 (decision E8) part 1: server-side DDL guard. File sb778_ddl_guard.sql md5 781d3c271842a57329bc646835908d05.
-- Applied on Jason's "apply 778 guard" (2026-11-14 21:59 ET) and "ok thus is great proceed as palnned" (22:03 ET), after the backup window.
-- Rollback: sb778_ddl_guard_rollback.sql (md5 528e1952c31c660c5d83878a644e7439).
-- >>> SB778-DDL-BEGIN
create table if not exists public.ddl_override_tokens (
  id          uuid primary key default gen_random_uuid(),
  work_item_id uuid not null references public.work_items(id),
  quote       text not null check (btrim(quote) <> ''),
  said_at     timestamptz not null,
  txid        bigint not null,
  app         text,
  armed_at    timestamptz not null default now(),
  used_count  int not null default 0,
  last_used   text
);
alter table public.ddl_override_tokens enable row level security;
revoke all on public.ddl_override_tokens from public, anon, authenticated;
comment on table public.ddl_override_tokens is 'SB-778: attended DDL overrides. One row per armed override; valid only in the transaction that armed it (txid). Written only by ddl_arm_override(). Read by ddl_guard().';

create or replace function public.ddl_arm_override(p_work_item_id uuid, p_quote text, p_said_at timestamptz)
returns uuid
language plpgsql
security definer
set search_path = ''
as $fn$
declare v_id uuid; v_app text := coalesce(pg_catalog.current_setting('application_name', true), '');
begin
  if v_app ~ '^cloud:' then
    raise exception 'SB-778: overrides are attended only; a scheduled session (%) cannot arm one', v_app using errcode = '42501';
  end if;
  if p_quote is null or pg_catalog.btrim(p_quote) = '' then
    raise exception 'SB-778: an override needs Jason''s exact words' using errcode = '22023';
  end if;
  if not exists (select 1 from public.work_items w where w.id = p_work_item_id) then
    raise exception 'SB-778: work item % not found', p_work_item_id using errcode = 'P0002';
  end if;
  insert into public.ddl_override_tokens (work_item_id, quote, said_at, txid, app)
  values (p_work_item_id, p_quote, p_said_at, pg_catalog.txid_current(), v_app)
  returning id into v_id;
  insert into public.governance_audit (user_id, work_item_id, authority_level, action_category, decided_by, decision, notes)
  select w.user_id, w.id, w.authority_level, w.action_category, 'Jason Paulsen', 'approved',
         pg_catalog.format('SB-778 DDL override armed | token %s | txid %s | app %s | said_at %s | quote: %s', v_id, pg_catalog.txid_current(), v_app, p_said_at, p_quote)
    from public.work_items w where w.id = p_work_item_id;
  perform pg_catalog.set_config('supabrain.ddl_override', v_id::text, true);
  return v_id;
end
$fn$;
revoke all on function public.ddl_arm_override(uuid, text, timestamptz) from public, anon, authenticated;
comment on function public.ddl_arm_override(uuid, text, timestamptz) is 'SB-778: arm an attended DDL override for the current transaction only. Requires Jason''s exact words; refused from scheduled (cloud:) sessions; logged to governance_audit.';

create or replace function public.ddl_guard()
returns event_trigger
language plpgsql
security definer
set search_path = ''
as $fn$
declare
  v_app  text := coalesce(pg_catalog.current_setting('application_name', true), '');
  v_what text;
  v_ov   text;
  r      record;
  c_protected_fn  constant text := '^(enforce_|audit_|phb_|log_scheduled_run_|decide_work_item|wip_release|ddl_|external_connection_)';
  c_protected_tbl constant text[] := array['work_items','governance_audit','governance_principal','authority_action_map','authority_levels',
    'scheduled_job_registry','scheduled_slot_claims','scheduled_slot_rejections','project_heartbeats','project_heartbeat_state',
    'project_heartbeat_journal','phb_core_versions','phb_parks','phb_run_ticket_log','phb_ticket_cooldowns','phb_blocked_reports',
    'heartbeat_instructions','wip_limits','meta_key_registry','test_cases','test_runs','sql_audit_log','ddl_override_tokens',
    'agent_operator_grants','external_connections','external_connection_limits','external_connection_resource_grants','security_grant_baseline'];
begin
  if session_user::text <> 'postgres' or v_app like 'supabase/dashboard%' then
    return;
  end if;

  if tg_event = 'sql_drop' then
    select pg_catalog.string_agg(d.object_type || ' ' || coalesce(d.object_identity, ''), ', ')
      into v_what
      from pg_catalog.pg_event_trigger_dropped_objects() d
     where not d.is_temporary and d.original;
    if v_what is null then return; end if;
    v_what := 'drop of ' || v_what;

  elsif tg_event = 'ddl_command_start' then
    v_what := tg_tag;   -- the trigger's WHEN TAG list holds only override-only commands (G-B)

  elsif tg_event = 'ddl_command_end' then
    for r in
      select d.command_tag, d.object_type, d.schema_name, d.object_identity, d.classid, d.objid
        from pg_catalog.pg_event_trigger_ddl_commands() d
       where not d.in_extension
    loop
      -- G-E (policies): CREATE/ALTER POLICY on a protected table widens access to approval or evidence data
      if r.classid = 'pg_catalog.pg_policy'::regclass
         and exists (select 1 from pg_catalog.pg_policy po join pg_catalog.pg_class c on c.oid = po.polrelid
                      where po.oid = r.objid and c.relnamespace = 'public'::regnamespace and c.relname = any (c_protected_tbl)) then
        v_what := coalesce(v_what || '; ', '') || r.command_tag || ' on a protected table: ' || r.object_identity;
      end if;
      -- G-F: new public tables get RLS on (additive safety, never refused)
      if r.command_tag in ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO') and r.object_type = 'table' and r.schema_name = 'public' and r.classid = 'pg_catalog.pg_class'::regclass then
        execute pg_catalog.format('alter table %s enable row level security', r.objid::regclass);
      end if;
      -- G-E: any DDL touching a protected table
      if r.classid = 'pg_catalog.pg_class'::regclass and r.schema_name = 'public'
         and exists (select 1 from pg_catalog.pg_class c where c.oid = r.objid and c.relname = any (c_protected_tbl)) then
        v_what := coalesce(v_what || '; ', '') || r.command_tag || ' on protected table ' || r.object_identity;
      end if;
      -- G-E (triggers): CREATE TRIGGER on a protected table
      if r.command_tag = 'CREATE TRIGGER'
         and exists (select 1 from pg_catalog.pg_trigger t join pg_catalog.pg_class c on c.oid = t.tgrelid
                      where t.oid = r.objid and c.relnamespace = 'public'::regnamespace and c.relname = any (c_protected_tbl)) then
        v_what := coalesce(v_what || '; ', '') || 'CREATE TRIGGER on a protected table: ' || r.object_identity;
      end if;
      -- G-D: protected functions and family_gateway
      if r.command_tag in ('CREATE FUNCTION', 'ALTER FUNCTION', 'CREATE PROCEDURE', 'ALTER PROCEDURE')
         and (r.schema_name = 'family_gateway'
              or exists (select 1 from pg_catalog.pg_proc p where p.oid = r.objid and p.proname ~ c_protected_fn)) then
        v_what := coalesce(v_what || '; ', '') || r.command_tag || ' of protected ' || r.object_identity;
      end if;
      if r.schema_name = 'family_gateway' and r.command_tag not in ('CREATE FUNCTION', 'ALTER FUNCTION') then
        v_what := coalesce(v_what || '; ', '') || r.command_tag || ' in family_gateway: ' || coalesce(r.object_identity, '');
      end if;
      -- G-C: ALTER TABLE must leave RLS on and enforce_/audit_ triggers enabled
      if r.command_tag = 'ALTER TABLE' and r.schema_name = 'public' and r.classid = 'pg_catalog.pg_class'::regclass then
        if exists (select 1 from pg_catalog.pg_class c where c.oid = r.objid and c.relkind in ('r','p') and not c.relrowsecurity) then
          v_what := coalesce(v_what || '; ', '') || 'RLS disabled on ' || r.object_identity;
        end if;
        if exists (select 1 from pg_catalog.pg_trigger t join pg_catalog.pg_proc f on f.oid = t.tgfoid
                    where t.tgrelid = r.objid and not t.tgisinternal and t.tgenabled = 'D' and f.proname ~ '^(enforce_|audit_)') then
          v_what := coalesce(v_what || '; ', '') || 'gate trigger disabled on ' || r.object_identity;
        end if;
      end if;
    end loop;
    if v_what is null then return; end if;
  else
    return;
  end if;

  v_ov := pg_catalog.current_setting('supabrain.ddl_override', true);
  if v_ov is not null and v_ov <> ''
     and exists (select 1 from public.ddl_override_tokens t where t.id::text = v_ov and t.txid = pg_catalog.txid_current()) then
    update public.ddl_override_tokens
       set used_count = used_count + 1, last_used = pg_catalog.left(v_what, 500)
     where id::text = v_ov;
    return;
  end if;

  raise exception 'SB-778 DDL guard: % needs an attended override (Jason''s words via ddl_arm_override in the same transaction). Destructive DDL stays attended (E8).', pg_catalog.left(v_what, 300)
    using errcode = '42501';
end
$fn$;
revoke all on function public.ddl_guard() from public, anon, authenticated;
comment on function public.ddl_guard() is 'SB-778 (E8): event-trigger guard. Agent sessions (session_user postgres, not the Supabase dashboard) need an attended override for drops, GRANT/ALTER POLICY/ALTER DEFAULT PRIVILEGES/ALTER SCHEMA/ALTER EXTENSION/SECURITY LABEL, ALTER TABLE leaving RLS off or a gate trigger disabled, protected functions, family_gateway and protected tables. New public tables get RLS enabled. Rollback: drop the 3 event triggers ddl_guard_*, then the functions and table.';

drop event trigger if exists ddl_guard_drop;
drop event trigger if exists ddl_guard_start;
drop event trigger if exists ddl_guard_end;
create event trigger ddl_guard_drop  on sql_drop          execute function public.ddl_guard();
create event trigger ddl_guard_start on ddl_command_start
  when tag in ('GRANT', 'ALTER POLICY', 'ALTER DEFAULT PRIVILEGES', 'ALTER SCHEMA', 'ALTER EXTENSION', 'SECURITY LABEL')
  execute function public.ddl_guard();
create event trigger ddl_guard_end   on ddl_command_end   execute function public.ddl_guard();
-- <<< SB778-DDL-END;
