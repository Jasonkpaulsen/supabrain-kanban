-- SB-860: heartbeats pick up ready backlog build tickets. New public.phb_promote_backlog(uuid); phb_begin calls it
-- after phb_unpark_check and before the bundle (spec section 9 minimal diff). Part C (phb_run_summary) DEFERRED by JARVIS (J3).
-- Supabase Platform Engineer (cf702c67), built 2026-11-22 to spec md5 3a0bcfdccbbd4fd24e2ff0e1cb660a72.
-- Migration name: sb860_phb_promote_backlog (NOT phb_*). One transaction. No GRANT. No registry key change
-- (missing backlog_promotion_mode = dry_run).
-- Built against phb_begin prosrc fbacebe650dfc6871dd7e12055a4db23 (functiondef addb3cd9dd505b401c7ac39bdd2f6b85).
-- Result: phb_begin prosrc 7a6432f1dd235609f081985ce6b3a43e (functiondef 069eb6106428fde392d7a3f491d8a473); phb_promote_backlog prosrc 5b1c060252764cef3cc6c04e337a8b33.
-- Body (everything after the pre-check, up to the post-check) md5 bef10de4de332d2fa0f14c8ff7e58db8, identical in the TEST variant.
-- TARGET: PRODUCTION hzqqvbvhnzmgqivfigej. Fill <JASON_APPLY_WORDS> (Jason's exact words) and <JASON_SAID_AT> (ISO 8601 with
-- offset). Unfilled: the timestamp cast fails, or the quote is null and ddl_arm_override refuses (22023). Nothing is written.
select public.ddl_arm_override('66239ac0-2ea6-4e33-9a69-187c10e9ab3e'::uuid,
       nullif($w$apply SB-860 to production, and test including the phb_begin change$w$, '<JASON' || '_APPLY_WORDS>'),
       '2026-11-22T11:45:00-05:00'::timestamptz) as override_token ;
do $pre$
declare v_tok text := current_setting('supabrain.ddl_override', true) ;
begin
  if to_regclass('_env.marker') is not null then raise exception 'SB-860 apply: this is the TEST database (_env.marker exists). Nothing written.' ; end if ;
  if not exists (select 1 from public.work_items w where w.id = '66239ac0-2ea6-4e33-9a69-187c10e9ab3e'::uuid and w.ticket_code = 'SB-860') then
    raise exception 'SB-860 apply: work item 66239ac0-2ea6-4e33-9a69-187c10e9ab3e is not SB-860. Nothing written.' ; end if ;
  if not exists (select 1 from public.ddl_override_tokens t where t.id::text = v_tok and t.txid = txid_current()
                  and t.work_item_id = '66239ac0-2ea6-4e33-9a69-187c10e9ab3e'::uuid and t.quote !~ '^<.*>$') then
    raise exception 'SB-860 apply: no override armed for SB-860 in this transaction. Nothing written.' ; end if ;
  if (select md5(p.prosrc) from pg_proc p where p.oid = 'public.phb_begin(text,text,text)'::regprocedure) <> 'fbacebe650dfc6871dd7e12055a4db23' then
    raise exception 'SB-860 apply: phb_begin is not the build this was made from (prosrc md5 fbacebe650dfc6871dd7e12055a4db23). Nothing written.' ; end if ;
  if (select p.proacl::text from pg_proc p where p.oid = 'public.phb_begin(text,text,text)'::regprocedure) is distinct from '{postgres=X/postgres,service_role=X/postgres}' then
    raise exception 'SB-860 apply: phb_begin ACL is not {postgres=X/postgres,service_role=X/postgres}. Nothing written.' ; end if ;
  if to_regprocedure('public.phb_promote_backlog(uuid)') is not null then raise exception 'SB-860 apply: phb_promote_backlog already exists. Nothing written.' ; end if ;
end
$pre$ ;
create function public.phb_promote_backlog(p_run_id uuid)
 returns jsonb
 language plpgsql
 security definer
 set search_path = ''
as $function$
declare
  c_rule  constant text := 'SB-860' ;
  c_cap   constant integer := 3 ;
  c_tries constant integer := 10 ;
  c_idle  constant interval := interval '14 days' ;
  r public.agent_runs ;
  v_hb public.project_heartbeats ;
  v_job text ; v_run_mode text ; v_reg_mode text ; v_mode text ;
  t record ; v_vd record ;
  v_tries integer := 0 ; v_hit boolean ; v_msg text ;
  v_ok jsonb := '[]'::jsonb ; v_refused jsonb := '[]'::jsonb ;
  v_prom jsonb ; v_out jsonb ; v_idle numeric ;
begin
  -- G0 only from phb_begin, once per running run
  if pg_catalog.current_setting('supabrain.phb_begin_run', true) is distinct from p_run_id::text then
    return pg_catalog.jsonb_build_object('rule', c_rule, 'outcome', 'REFUSED', 'reason', 'NOT_FROM_PHB_BEGIN') ;
  end if ;
  select * into r from public.agent_runs ar where ar.id = p_run_id for update ;
  if not found or r.status <> 'running' then
    return pg_catalog.jsonb_build_object('rule', c_rule, 'outcome', 'REFUSED', 'reason', 'RUN_NOT_RUNNING') ;
  end if ;
  if r.run_metadata ? 'backlog_promotion' then
    return pg_catalog.jsonb_build_object('rule', c_rule, 'outcome', 'REFUSED', 'reason', 'ALREADY_RAN') ;
  end if ;
  v_job := coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job') ;
  select * into v_hb from public.project_heartbeats ph where ph.job = v_job or ph.mac_job = v_job ;
  if v_hb.id is null then
    return pg_catalog.jsonb_build_object('rule', c_rule, 'outcome', 'REFUSED', 'reason', 'NOT_PHB_RUN') ;
  end if ;

  -- mode
  v_run_mode := r.run_metadata ->> 'mode' ;
  select j.meta ->> 'backlog_promotion_mode' into v_reg_mode from public.scheduled_job_registry j where j.job = v_job ;
  v_mode := case when v_reg_mode = 'off' then 'off'
                 when v_reg_mode = 'live' and v_run_mode = 'live' and v_hb.status = 'live' then 'live'
                 else 'dry_run' end ;
  v_out := pg_catalog.jsonb_build_object('rule', c_rule, 'at', now(), 'job', v_job, 'mode', v_mode, 'cap', c_cap,
                                         'registry_mode', v_reg_mode) ;
  if v_mode = 'off' or v_job is distinct from v_hb.job then
    v_out := v_out || pg_catalog.jsonb_build_object('outcome', case when v_mode = 'off' then 'OFF' else 'SKIPPED_MAC_LANE' end,
                                                    'considered', 0, 'promoted', '[]'::jsonb, 'would_promote', '[]'::jsonb, 'refused', '[]'::jsonb) ;
    update public.agent_runs ar set run_metadata = ar.run_metadata || pg_catalog.jsonb_build_object('backlog_promotion', v_out) where ar.id = p_run_id ;
    return v_out ;
  end if ;

  for t in
    select w.id, w.ticket_code, w.priority, w.created_at, w.meta, public.wip_last_activity_at(w.id) as last_activity
      from public.work_items w
     where w.status = 'backlog' and not w.archived and w.held_by_gate is null                                   -- E1
       and w.user_id = v_hb.user_id
       and w.project_id in (select jp.project_id from public.v_phb_job_projects jp where jp.job = v_job)         -- E2
       and w.authority_level in (0, 1)                                                                            -- E3
       and public.phb_is_approved(w)                                                                              -- E4
       and w.assigned_agent_id in (select e.agent_id from public.phb_profile_agents(v_hb.profile, 'engineers') e) -- E5
       and w.type is distinct from 'epic' and coalesce(w.meta ->> 'tracker', 'false') <> 'true'                    -- E6
       and coalesce(w.action_category, '') not in ('monitoring', 'reporting', 'notification', 'research', 'analysis',
                                                   'test_execution', 'ticket_closure', 'ticket_cancellation')     -- E7
       and w.type is distinct from 'spike'
       and not (coalesce(w.meta, '{}'::jsonb) ?| array['closes_with', 'closes_with_id', 'close_condition', 'drift_check', 'drift_subject'])
       and coalesce(w.title, '') !~* '^\s*(PROCESS|ESCALATION|TRACKING|TRACKER|NOTE|QA)\s*:'
       and coalesce(w.meta ->> 'proposal_type', '') <> 'process_improvement'
       and public.wip_last_activity_at(w.id) <= now() - c_idle                                                    -- E8
       and not case                                                                                               -- H1 (section 5)
             when not (coalesce(w.meta, '{}'::jsonb) ? 'keep_in_backlog') then false
             when pg_catalog.jsonb_typeof(w.meta -> 'keep_in_backlog') <> 'object' then true
             when nullif(pg_catalog.btrim(w.meta -> 'keep_in_backlog' ->> 'until'), '') is null then true
             when (w.meta -> 'keep_in_backlog' ->> 'until') ~ '^\d{4}-\d{2}-\d{2}$'
               then case when pg_catalog.pg_input_is_valid(w.meta -> 'keep_in_backlog' ->> 'until', 'date')
                         then (w.meta -> 'keep_in_backlog' ->> 'until')::date >= current_date else true end
             when not pg_catalog.pg_input_is_valid(w.meta -> 'keep_in_backlog' ->> 'until', 'timestamptz') then true
             else (w.meta -> 'keep_in_backlog' ->> 'until')::timestamptz > now() end
       and not case                                                                                               -- H2 (SB-783 deferral)
             when not (coalesce(w.meta, '{}'::jsonb) ? 'process_promotion_deferred') then false
             when pg_catalog.pg_input_is_valid(coalesce(nullif(w.meta -> 'process_promotion_deferred' ->> 'revisit_on', ''), '9999-12-31'), 'date')
               then coalesce(nullif(w.meta -> 'process_promotion_deferred' ->> 'revisit_on', ''), '9999-12-31')::date >= current_date
             else true end
       and coalesce(nullif(pg_catalog.lower(pg_catalog.btrim(w.meta ->> 'awaiting_external')), ''), 'false') = 'false' -- H3 (awaiting_external)
     order by case w.priority when 'critical' then 1 when 'high' then 2 when 'medium' then 3 else 4 end, w.created_at, w.ticket_code
     for update of w skip locked
  loop
    exit when pg_catalog.jsonb_array_length(v_ok) >= c_cap or v_tries >= c_tries ;
    v_tries := v_tries + 1 ;
    v_hit := false ; v_vd := null ;
    v_idle := round(extract(epoch from (now() - t.last_activity)) / 86400.0, 1) ;
    v_prom := pg_catalog.jsonb_build_object('at', now(), 'run_id', p_run_id, 'job', v_job, 'rule', c_rule, 'from', 'backlog',
                                            'mode', v_mode, 'idle_days', v_idle)
              || case when t.meta ? 'backlog_promotion'
                      then pg_catalog.jsonb_build_object('previous', (t.meta -> 'backlog_promotion') - 'previous') else '{}'::jsonb end
              || case when t.meta ? 'keep_in_backlog'
                      then pg_catalog.jsonb_build_object('expired_hold', t.meta -> 'keep_in_backlog') else '{}'::jsonb end ;
    begin
      update public.work_items x
         set status = 'todo', meta = coalesce(x.meta, '{}'::jsonb) || pg_catalog.jsonb_build_object('backlog_promotion', v_prom)
       where x.id = t.id and x.status = 'backlog' ;
      v_hit := exists (select 1 from public.v_phb_candidates c where c.job = v_job and c.work_item_id = t.id) ;
      if not v_hit then
        select v.verdict, v.blockers, v.cooling into v_vd
          from public.v_phb_ticket_verdicts v where v.job = v_job and v.work_item_id = t.id limit 1 ;
        raise exception using errcode = 'P0001', message = 'sb860-undo' ;
      end if ;
      if v_mode <> 'live' then
        raise exception using errcode = 'P0001', message = 'sb860-undo' ;
      end if ;
      insert into public.activity_log (project_id, user_id, agent_name, action, target_table, target_id, summary, meta)
      select x.project_id, x.user_id, 'System', 'updated', 'work_items', x.id,
             pg_catalog.format('SB-860: %s promoted backlog -> todo by %s run %s', x.ticket_code, v_job, p_run_id),
             pg_catalog.jsonb_build_object('trigger', 'phb_promote_backlog', 'event', 'backlog_promoted', 'rule', c_rule,
                                           'run_id', p_run_id, 'job', v_job, 'ticket_code', x.ticket_code, 'idle_days', v_idle)
        from public.work_items x where x.id = t.id ;
    exception when others then
      get stacked diagnostics v_msg = message_text ;
      if v_msg is distinct from 'sb860-undo' then
        v_refused := v_refused || pg_catalog.jsonb_build_object('ticket', t.ticket_code, 'reason', 'UPDATE_REFUSED', 'message', left(v_msg, 280)) ;
        continue ;
      end if ;
    end ;
    if v_hit then
      v_ok := v_ok || pg_catalog.jsonb_build_object('ticket', t.ticket_code, 'work_item_id', t.id, 'priority', t.priority, 'idle_days', v_idle) ;
    else
      v_refused := v_refused || pg_catalog.jsonb_build_object('ticket', t.ticket_code, 'reason', 'NOT_CANDIDATE',
                     'verdict', v_vd.verdict, 'blockers', to_jsonb(v_vd.blockers), 'cooling', v_vd.cooling) ;
    end if ;
  end loop ;

  v_out := v_out || pg_catalog.jsonb_build_object(
    'outcome', case when pg_catalog.jsonb_array_length(v_ok) = 0 then 'NONE' when v_mode = 'live' then 'PROMOTED' else 'WOULD_PROMOTE' end,
    'considered', v_tries,
    'promoted', case when v_mode = 'live' then v_ok else '[]'::jsonb end,
    'would_promote', case when v_mode = 'live' then '[]'::jsonb else v_ok end,
    'refused', v_refused) ;
  update public.agent_runs ar set run_metadata = ar.run_metadata || pg_catalog.jsonb_build_object('backlog_promotion', v_out) where ar.id = p_run_id ;
  return v_out ;
end
$function$ ;

comment on function public.phb_promote_backlog(uuid) is
  'SB-860: called by phb_begin only (marker supabrain.phb_begin_run). Promotes <=3 ready L0/L1 backlog build tickets of the run''s job to todo; mode from scheduled_job_registry.meta.backlog_promotion_mode (default dry_run). Never call directly.' ;
revoke all on function public.phb_promote_backlog(uuid) from public, anon, authenticated, service_role ;

CREATE OR REPLACE FUNCTION public.phb_begin(p_job text, p_trigger_id text DEFAULT NULL::text, p_host text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_hb public.project_heartbeats ;
  v_reg public.scheduled_job_registry ;
  v_claim jsonb ;
  v_run uuid ;
  v_slot text ;
  v_mode text ;
  v_lane text ;
  v_caps jsonb ;
  v_budget integer ;
  v_stale record ;
  v_aborted jsonb := '[]'::jsonb ;
  v_expired integer ;
  v_unpark jsonb ;
  v_bundle jsonb ;
  v_promo jsonb ;
  v_promo_msg text ;
  v_promo_state text ;
begin
  select * into v_hb from public.project_heartbeats ph where ph.job = p_job or ph.mac_job = p_job ;
  if not found or v_hb.status not in ('dry_run', 'live') or lower(coalesce(v_hb.profile ->> 'class', '')) = 'dormant' then
    select * into v_reg from public.scheduled_job_registry j where j.job = p_job ;
    insert into public.scheduled_slot_rejections (job, trigger_id, host, computed_slot_key, outcome, detail)
    values (p_job, coalesce(p_trigger_id, v_reg.trigger_id), coalesce(p_host, v_reg.host), null, 'PAUSED',
            jsonb_build_object('enrolled', v_hb.id is not null, 'status', v_hb.status, 'class', v_hb.profile ->> 'class')) ;
    return jsonb_build_object('outcome', 'PAUSED', 'job', p_job, 'status', v_hb.status, 'run_id', null) ;
  end if ;

  v_mode := v_hb.status ;
  v_lane := case when p_job = v_hb.mac_job then 'mac' else 'cloud' end ;
  v_claim := public.claim_scheduled_slot(p_job, p_trigger_id, p_host) ;
  if v_claim ->> 'outcome' is distinct from 'OK' then
    return v_claim || jsonb_build_object('mode', v_mode, 'project_key', v_hb.project_key) ;
  end if ;
  v_run := (v_claim ->> 'run_id')::uuid ;
  v_slot := v_claim ->> 'slot_key' ;
  update public.agent_runs ar
     set run_metadata = ar.run_metadata || jsonb_build_object('mode', v_mode, 'lane', v_lane, 'project_heartbeat_id', v_hb.id,
                                                              'class', lower(coalesce(v_hb.profile ->> 'class', 'code')),
                                                              'acting_agents', '[]'::jsonb)
   where ar.id = v_run ;
  v_caps := public.phb_run_caps(v_run) ;
  v_budget := (v_caps ->> 'build_budget_min')::int ;

  -- Stale running runs of this job: finished as failed, outcome ABORTED, journal row
  -- built from their server log so nothing they decided is lost (H-1).
  for v_stale in
    select r.id, r.run_metadata from public.agent_runs r
     where coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job') = p_job
       and r.status = 'running' and r.id <> v_run
       and r.started_at < now() - make_interval(mins => v_budget + 20)
  loop
    if not public.log_scheduled_run_finish(v_stale.id, 'failed', 'ABORTED by phb_begin: running beyond build budget + 20 min', null, null,
                                           jsonb_build_object('outcome', 'ABORTED', 'aborted_by_run', v_run)) then
      update public.agent_runs ar
         set status = 'failed', finished_at = now(), error_message = 'ABORTED by phb_begin: running beyond build budget + 20 min',
             run_metadata = ar.run_metadata || jsonb_build_object('outcome', 'ABORTED', 'aborted_by_run', v_run)
       where ar.id = v_stale.id and ar.status = 'running' ;
    end if ;
    insert into public.project_heartbeat_journal (project_heartbeat_id, run_id, slot_key, mode, outcome, summary, metrics)
    values (v_hb.id, v_stale.id, v_stale.run_metadata ->> 'slot_key',
            case when v_stale.run_metadata ->> 'mode' in ('dry_run', 'live') then v_stale.run_metadata ->> 'mode' else v_mode end,
            'ABORTED', public.phb_run_summary(v_stale.id), jsonb_build_object('aborted_by_run', v_run))
    on conflict (run_id) do nothing ;
    v_aborted := v_aborted || to_jsonb(v_stale.id) ;
  end loop ;

  -- Profile drift (H-3): journal, finish, stop.
  if v_hb.approved_profile_md5 is null or md5(v_hb.profile::text) <> v_hb.approved_profile_md5
     or v_hb.profile_approved_by is distinct from 'Jason Paulsen' then
    insert into public.project_heartbeat_journal (project_heartbeat_id, run_id, slot_key, mode, outcome, summary, metrics)
    values (v_hb.id, v_run, v_slot, v_mode, 'PROFILE_DRIFT', '{}'::jsonb,
            jsonb_build_object('approved_profile_md5', v_hb.approved_profile_md5, 'profile_md5', md5(v_hb.profile::text))) ;
    perform public.log_scheduled_run_finish(v_run, 'failed', 'PROFILE_DRIFT: profile md5 differs from approved_profile_md5', 0, 0,
                                            jsonb_build_object('outcome', 'PROFILE_DRIFT', 'mode', v_mode)) ;
    return jsonb_build_object('outcome', 'PROFILE_DRIFT', 'job', p_job, 'run_id', v_run, 'slot_key', v_slot, 'mode', v_mode, 'aborted_runs', v_aborted) ;
  end if ;

  -- Housekeeping: lazy instruction expiry for this heartbeat's projects and roster, unpark check.
  update public.heartbeat_instructions i
     set status = 'expired'
   where i.status in ('open', 'acknowledged') and i.expires_at < now()
     and (i.project_id in (select c.project_id from public.v_phb_coverage c where c.project_heartbeat_id = v_hb.id)
          or (i.project_id is null and i.target_agent_id in (select pa.agent_id from public.phb_profile_agents(v_hb.profile, 'roster') pa))) ;
  get diagnostics v_expired = row_count ;
  v_unpark := public.phb_unpark_check(v_hb.project_id, v_mode = 'dry_run') ;

  -- SB-860: promote up to 3 ready backlog build tickets to todo before candidates are read. Never fails the run.
  perform set_config('supabrain.phb_begin_run', v_run::text, true) ;
  begin
    v_promo := public.phb_promote_backlog(v_run) ;
  exception when others then
    get stacked diagnostics v_promo_state = returned_sqlstate, v_promo_msg = message_text ;
    v_promo := jsonb_build_object('rule', 'SB-860', 'outcome', 'ERROR', 'error', left(v_promo_state || ' ' || v_promo_msg, 280)) ;
    begin
      update public.agent_runs ar set run_metadata = ar.run_metadata || jsonb_build_object('backlog_promotion', v_promo)
       where ar.id = v_run ;
    exception when others then null ;
    end ;
  end ;
  perform set_config('supabrain.phb_begin_run', '', true) ;

  v_bundle := jsonb_build_object(
    'outcome', 'OK', 'job', p_job, 'run_id', v_run, 'slot_key', v_slot, 'mode', v_mode, 'lane', v_lane,
    'wave', public.phb_slot_wave(right(v_slot, 5)), 'project_key', v_hb.project_key, 'project_heartbeat_id', v_hb.id,
    'caps', v_caps,
    'profile', v_hb.profile,
    'state', coalesce((select to_jsonb(s) - 'project_heartbeat_id' from public.project_heartbeat_state s where s.project_heartbeat_id = v_hb.id),
                      jsonb_build_object('version', null)),
    'recent_journal', coalesce((select jsonb_agg(jsonb_build_object('run_id', j.run_id, 'outcome', j.outcome, 'slot_key', j.slot_key,
                                                                    'handoff', j.handoff, 'summary', j.summary, 'at', j.created_at) order by j.created_at desc)
                                  from (select * from public.project_heartbeat_journal x where x.project_heartbeat_id = v_hb.id and x.run_id <> v_run
                                         order by x.created_at desc limit 3) j), '[]'::jsonb),
    'instructions', coalesce((select jsonb_agg(jsonb_build_object('id', i.id, 'kind', i.kind, 'work_item_id', i.work_item_id,
                                                                  'ticket_code', w.ticket_code, 'priority', i.priority, 'status', i.status,
                                                                  'target_agent_id', i.target_agent_id, 'expires_at', i.expires_at,
                                                                  'body_is_data', true, 'body', i.body) order by i.priority, i.created_at)
                                from public.heartbeat_instructions i
                                left join public.work_items w on w.id = i.work_item_id
                               where i.status in ('open', 'acknowledged')
                                 and (i.project_id in (select c.project_id from public.v_phb_coverage c where c.project_heartbeat_id = v_hb.id)
                                      or (i.project_id is null and i.target_agent_id in (select pa.agent_id from public.phb_profile_agents(v_hb.profile, 'roster') pa)))),
                             '[]'::jsonb),
    'review_queue', public.phb_review_queue(v_run),
    'review_headroom', public.phb_review_headroom(v_hb.profile, v_hb.user_id),
    'agent_headroom', coalesce((select jsonb_agg(jsonb_build_object('agent_id', pa.agent_id, 'agent', pa.agent_name,
                                    'build_free', public.wip_capacity('build', pa.agent_id, pa.agent_name, v_hb.user_id) - public.wip_load('build', pa.agent_name, v_hb.user_id, null),
                                    'review_free', public.wip_capacity('review', pa.agent_id, pa.agent_name, v_hb.user_id) - public.wip_load('review', pa.agent_name, v_hb.user_id, null))
                                  order by pa.ord)
                                  from public.phb_profile_agents(v_hb.profile, 'roster') pa), '[]'::jsonb),
    'candidates', coalesce((select jsonb_agg(jsonb_build_object('work_item_id', c.work_item_id, 'ticket_code', c.ticket_code, 'kind', c.kind,
                                                                'rework_reason', c.rework_reason, 'authority_level', c.authority_level,
                                                                'lane', c.lane, 'attended_reason', c.attended_reason, 'agent', c.agent,
                                                                'priority', c.priority, 'rank', c.rank) order by c.rank)
                              from public.v_phb_candidates c where c.job = p_job and c.rank <= 15), '[]'::jsonb),
    'blocked_summary', coalesce((select jsonb_object_agg(b.blocker_code, b.n)
                                   from (select x.blocker_code, count(*) as n from public.v_phb_blocked x where x.job = p_job group by x.blocker_code) b), '{}'::jsonb),
    'stale_in_progress', coalesce((select jsonb_agg(jsonb_build_object('ticket_code', w.ticket_code, 'assignee', w.assignee,
                                                                      'last_activity', public.wip_last_activity_at(w.id)) order by w.ticket_code)
                                     from public.work_items w
                                    where w.status = 'in_progress' and not w.archived
                                      and w.project_id in (select jp.project_id from public.v_phb_job_projects jp where jp.job = p_job)
                                      and public.wip_last_activity_at(w.id) < now() - interval '48 hours'), '[]'::jsonb),
    'attended_packages', coalesce((select jsonb_agg(jsonb_build_object('ticket_code', w.ticket_code, 'parked_at', k.parked_at, 'clear_rule', k.clear_rule))
                                     from public.phb_parks k join public.work_items w on w.id = k.work_item_id
                                    where k.cleared_at is null and k.cause = 'ATTENDED_ONLY'
                                      and w.project_id in (select c.project_id from public.v_phb_coverage c where c.project_heartbeat_id = v_hb.id)), '[]'::jsonb),
    'profile_qa_gaps', public.phb_profile_qa_gaps(v_hb.id),
    'aborted_runs', v_aborted,
    'instructions_expired', v_expired,
    'unpark', v_unpark,
    'backlog_promotion', v_promo) ;
  return v_bundle ;
end
$function$ ;
do $post$
declare v_src text ; v_def text ; v_acl text ; v_psrc text ; v_pacl text ; v_powner text ; v_pdef boolean ; v_pcfg text[] ; v_used int ;
begin
  select md5(p.prosrc), md5(pg_get_functiondef(p.oid)), p.proacl::text into v_src, v_def, v_acl
    from pg_proc p where p.oid = 'public.phb_begin(text,text,text)'::regprocedure ;
  select md5(p.prosrc), p.proacl::text, pg_get_userbyid(p.proowner), p.prosecdef, p.proconfig into v_psrc, v_pacl, v_powner, v_pdef, v_pcfg
    from pg_proc p where p.oid = 'public.phb_promote_backlog(uuid)'::regprocedure ;
  select t.used_count into v_used from public.ddl_override_tokens t where t.id::text = current_setting('supabrain.ddl_override', true) ;
  if v_src <> '7a6432f1dd235609f081985ce6b3a43e' or v_def <> '069eb6106428fde392d7a3f491d8a473' or v_acl is distinct from '{postgres=X/postgres,service_role=X/postgres}' then
    raise exception 'SB-860 apply: phb_begin post-check failed (prosrc %, def %, acl %). Rolled back.', v_src, v_def, v_acl ; end if ;
  if v_psrc is distinct from '5b1c060252764cef3cc6c04e337a8b33' or v_pacl is distinct from '{postgres=X/postgres}' or v_powner is distinct from 'postgres'
     or v_pdef is distinct from true or v_pcfg is distinct from array['search_path=""'] then
    raise exception 'SB-860 apply: phb_promote_backlog post-check failed (prosrc %, acl %, owner %, secdef %, config %). Rolled back.', v_psrc, v_pacl, v_powner, v_pdef, v_pcfg ; end if ;
  raise notice 'SB-860 apply: ok. phb_begin prosrc %, phb_promote_backlog prosrc %, override used % times', v_src, v_psrc, v_used ;
end
$post$ ;
;
