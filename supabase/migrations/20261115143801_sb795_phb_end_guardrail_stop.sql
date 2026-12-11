-- SB-795 (HB3 FU-8): phb_end accepts GUARDRAIL_STOP and the journal check allows it. Package migration.sql md5 7f3e9046 (template). Applied on Jason's words 2026-11-15 09:36 ET.
select public.ddl_arm_override('ddcbb670-c07f-42b6-9a39-adbb4de8a988'::uuid,
       nullif($w$approval (B) for the PE daily bundle, SB-844 batches B and C, and SB-795.$w$, '<JASON' || '_APPLY_WORDS>'),
       '2026-11-15T09:36:00-05:00'::timestamptz) as override_token ;
do $pre$
declare v_tok text := current_setting('supabrain.ddl_override', true) ;
begin
  if to_regclass('_env.marker') is not null then raise exception 'SB-795 apply: this is the TEST database (_env.marker exists). Nothing written.' ; end if ;
  if not exists (select 1 from public.work_items w where w.id = 'ddcbb670-c07f-42b6-9a39-adbb4de8a988'::uuid and w.ticket_code = 'SB-795') then
    raise exception 'SB-795 apply: work item ddcbb670-c07f-42b6-9a39-adbb4de8a988 is not SB-795. Nothing written.' ; end if ;
  if not exists (select 1 from public.ddl_override_tokens t where t.id::text = v_tok and t.txid = txid_current()
                  and t.work_item_id = 'ddcbb670-c07f-42b6-9a39-adbb4de8a988'::uuid and t.quote !~ '^<.*>$') then
    raise exception 'SB-795 apply: no override armed for SB-795 in this transaction. Nothing written.' ; end if ;
  if (select md5(p.prosrc) from pg_proc p where p.oid = 'public.phb_end(uuid,text,text,jsonb)'::regprocedure) <> 'c3a6a1bed0c3822e194495dd921347cd' then
    raise exception 'SB-795 apply: phb_end is not the build this was made from (prosrc md5 c3a6a1bed0c3822e194495dd921347cd). Nothing written.' ; end if ;
  if (select md5(pg_get_constraintdef(c.oid)) from pg_constraint c
       where c.conrelid = 'public.project_heartbeat_journal'::regclass and c.conname = 'project_heartbeat_journal_outcome_check') is distinct from '755086979592fa3035653e2b8cae1b57' then
    raise exception 'SB-795 apply: project_heartbeat_journal_outcome_check is not the expected definition (md5 755086979592fa3035653e2b8cae1b57). Nothing written.' ; end if ;
end
$pre$ ;
alter table public.project_heartbeat_journal
  drop constraint project_heartbeat_journal_outcome_check,
  add constraint project_heartbeat_journal_outcome_check
    check (outcome = any (array['OK'::text, 'IDLE'::text, 'GATE_ERROR'::text, 'GATE_EMPTY'::text, 'CONNECTOR_MISSING'::text, 'REPO_UNAVAILABLE'::text, 'DEVICE_OFFLINE'::text, 'ABORTED'::text, 'PROFILE_DRIFT'::text, 'STATE_CONFLICT'::text, 'BUDGET_STOP'::text, 'PAUSED'::text, 'OFF_SCHEDULE'::text, 'DUPLICATE_SLOT'::text, 'GUARDRAIL_STOP'::text])) ;
CREATE OR REPLACE FUNCTION public.phb_end(p_run_id uuid, p_digest text, p_handoff text, p_state jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  r public.agent_runs ;
  v_job text ;
  v_hb public.project_heartbeats ;
  v_mode text ;
  v_state public.project_heartbeat_state ;
  v_expected integer ;
  v_conflict boolean := false ;
  v_summary jsonb ;
  v_acked uuid[] ;
  v_outcome text ;
  v_claims integer ;
  v_metrics jsonb ;
  v_m7 jsonb ;
  v_journal uuid ;
  v_version integer ;
  v_msg text ;
begin
  select * into r from public.agent_runs where id = p_run_id ;
  if not found then
    return jsonb_build_object('outcome', 'RUN_NOT_FOUND') ;
  end if ;
  v_job := coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job') ;
  select * into v_hb from public.project_heartbeats ph where ph.job = v_job or ph.mac_job = v_job ;
  if v_hb.id is null then
    return jsonb_build_object('outcome', 'NOT_PHB_RUN', 'job', v_job) ;
  end if ;
  if exists (select 1 from public.project_heartbeat_journal j where j.run_id = p_run_id) then
    return jsonb_build_object('outcome', 'ALREADY_ENDED', 'run_id', p_run_id) ;
  end if ;
  if r.status <> 'running' then
    return jsonb_build_object('outcome', 'NOT_RUNNING', 'run_id', p_run_id, 'status', r.status) ;
  end if ;
  v_mode := case when r.run_metadata ->> 'mode' in ('dry_run', 'live') then r.run_metadata ->> 'mode'
                 when v_hb.status in ('dry_run', 'live') then v_hb.status else 'dry_run' end ;

  begin
    v_summary := public.phb_run_summary(p_run_id) ;
    select coalesce(array_agg(i.id order by i.id), '{}'::uuid[]) into v_acked from public.heartbeat_instructions i where i.ack_run_id = p_run_id ;
    select count(*)::int into v_claims from public.phb_run_ticket_log l where l.run_id = p_run_id and l.outcome = 'CLAIMED' ;
    v_outcome := case when p_state ->> 'outcome' in ('OK', 'IDLE', 'BUDGET_STOP', 'REPO_UNAVAILABLE', 'CONNECTOR_MISSING', 'DEVICE_OFFLINE', 'GATE_ERROR', 'GATE_EMPTY', 'GUARDRAIL_STOP')
                      then p_state ->> 'outcome'
                      when v_claims > 0 then 'OK' else 'IDLE' end ;
    v_metrics := coalesce(case when jsonb_typeof(p_state -> 'metrics') = 'object' then p_state -> 'metrics' end, '{}'::jsonb)
                 || jsonb_build_object(
                      'claimed', (select coalesce(jsonb_object_agg(x.stage, x.n), '{}'::jsonb)
                                    from (select l.stage, count(*) as n from public.phb_run_ticket_log l
                                           where l.run_id = p_run_id and l.outcome = 'CLAIMED' group by l.stage) x),
                      'refused', (select count(*) from public.phb_run_ticket_log l where l.run_id = p_run_id and l.outcome = 'REFUSED'),
                      'dropped', (select count(*) from public.phb_run_ticket_log l where l.run_id = p_run_id and l.outcome = 'DROPPED'),
                      'acting_agents', coalesce(r.run_metadata -> 'acting_agents', '[]'::jsonb),
                      'budget_used_min', round(extract(epoch from (now() - r.started_at)) / 60.0, 1),
                      'digest_chars_in', char_length(coalesce(p_digest, '')),
                      'handoff_chars_in', char_length(coalesce(p_handoff, ''))) ;

    v_expected := case when (p_state ->> 'version') ~ '^[0-9]+$' then (p_state ->> 'version')::int end ;
    select * into v_state from public.project_heartbeat_state s where s.project_heartbeat_id = v_hb.id for update ;
    if found then
      v_conflict := v_expected is not null and v_expected <> v_state.version ;
    else
      v_conflict := v_expected is not null and v_expected <> 0 ;
    end if ;

    insert into public.project_heartbeat_journal (project_heartbeat_id, run_id, slot_key, mode, outcome, summary, instructions_acked, handoff, metrics)
    values (v_hb.id, p_run_id, r.run_metadata ->> 'slot_key', v_mode, case when v_conflict then 'STATE_CONFLICT' else v_outcome end,
            v_summary, v_acked, left(p_handoff, 2000), v_metrics || jsonb_build_object('state_version_expected', v_expected, 'state_version_found', v_state.version))
    returning id into v_journal ;

    if not v_conflict then
      select jsonb_build_object(
               'runs', count(*), 'idle_runs', count(*) filter (where j.outcome = 'IDLE'),
               'aborted', count(*) filter (where j.outcome = 'ABORTED'), 'state_conflicts', count(*) filter (where j.outcome = 'STATE_CONFLICT'),
               'built', (select count(*) from public.phb_run_ticket_log l where l.job in (v_hb.job, coalesce(v_hb.mac_job, v_hb.job)) and l.outcome = 'BUILT' and l.at > now() - interval '7 days'),
               'verified', (select count(*) from public.phb_run_ticket_log l where l.job in (v_hb.job, coalesce(v_hb.mac_job, v_hb.job)) and l.outcome = 'QA_PASS' and l.at > now() - interval '7 days'),
               'qa_failed', (select count(*) from public.phb_run_ticket_log l where l.job in (v_hb.job, coalesce(v_hb.mac_job, v_hb.job)) and l.outcome = 'QA_FAIL' and l.at > now() - interval '7 days'),
               'parked', (select count(*) from public.phb_run_ticket_log l where l.job in (v_hb.job, coalesce(v_hb.mac_job, v_hb.job)) and l.outcome = 'PARKED' and l.at > now() - interval '7 days'),
               'reworked', (select count(*) from public.phb_run_ticket_log l where l.job in (v_hb.job, coalesce(v_hb.mac_job, v_hb.job)) and l.outcome = 'CLAIMED' and l.stage = 'rework' and l.at > now() - interval '7 days'),
               'mean_cycle_min', (select round(avg(extract(epoch from (b.at - c.at)) / 60.0)::numeric, 1)
                                    from public.phb_run_ticket_log b
                                    join public.phb_run_ticket_log c on c.run_id = b.run_id and c.work_item_id = b.work_item_id
                                                                    and c.outcome = 'CLAIMED' and c.stage in ('build', 'rework')
                                   where b.job in (v_hb.job, coalesce(v_hb.mac_job, v_hb.job)) and b.outcome = 'BUILT' and b.at > now() - interval '7 days'),
               'computed_at', now())
        into v_m7
        from public.project_heartbeat_journal j
       where j.project_heartbeat_id = v_hb.id and j.created_at > now() - interval '7 days' ;
      if v_state.project_heartbeat_id is null then
        insert into public.project_heartbeat_state (project_heartbeat_id, last_run_id, last_slot_key, digest, open_handoffs, decisions_pending, metrics_7d)
        values (v_hb.id, p_run_id, r.run_metadata ->> 'slot_key', coalesce(p_digest, ''),
                case when jsonb_typeof(p_state -> 'open_handoffs') = 'array' then p_state -> 'open_handoffs' else '[]'::jsonb end,
                case when jsonb_typeof(p_state -> 'decisions_pending') = 'array' then p_state -> 'decisions_pending' else '[]'::jsonb end,
                v_m7)
        returning version into v_version ;
      else
        update public.project_heartbeat_state s
           set last_run_id = p_run_id, last_slot_key = r.run_metadata ->> 'slot_key', digest = coalesce(p_digest, ''),
               open_handoffs = case when jsonb_typeof(p_state -> 'open_handoffs') = 'array' then p_state -> 'open_handoffs' else s.open_handoffs end,
               decisions_pending = case when jsonb_typeof(p_state -> 'decisions_pending') = 'array' then p_state -> 'decisions_pending' else s.decisions_pending end,
               metrics_7d = v_m7
         where s.project_heartbeat_id = v_hb.id
        returning version into v_version ;
      end if ;
    end if ;

    perform public.log_scheduled_run_finish(p_run_id, 'completed',
              left(coalesce(case when v_conflict then 'STATE_CONFLICT' else v_outcome end, 'OK') || ': ' || coalesce(p_handoff, ''), 4000),
              null, null,
              jsonb_build_object('outcome', case when v_conflict then 'STATE_CONFLICT' else v_outcome end, 'mode', v_mode,
                                 'tickets', coalesce(v_summary -> 'selected', '[]'::jsonb), 'summary', v_summary, 'stage_counts', v_metrics -> 'claimed',
                                 'acting_agents', v_metrics -> 'acting_agents')) ;
  exception when others then
    get stacked diagnostics v_msg = message_text ;
    return jsonb_build_object('outcome', 'GATE_ERROR', 'run_id', p_run_id, 'message', left(v_msg, 280)) ;
  end ;

  return jsonb_build_object(
    'outcome', case when v_conflict then 'STATE_CONFLICT' else v_outcome end,
    'run_id', p_run_id, 'journal_id', v_journal, 'state_version', v_version,
    'state_version_expected', v_expected, 'state_version_found', v_state.version,
    'truncated', jsonb_build_object('digest', char_length(coalesce(p_digest, '')) > 6000, 'handoff', char_length(coalesce(p_handoff, '')) > 2000,
                                    'open_handoffs', coalesce(jsonb_typeof(p_state -> 'open_handoffs') = 'array' and jsonb_array_length(p_state -> 'open_handoffs') > 20, false),
                                    'decisions_pending', coalesce(jsonb_typeof(p_state -> 'decisions_pending') = 'array' and jsonb_array_length(p_state -> 'decisions_pending') > 10, false))) ;
end
$function$ ;
do $post$
declare v_src text ; v_def text ; v_chk text ; v_used int ;
begin
  select md5(p.prosrc), md5(pg_get_functiondef(p.oid)) into v_src, v_def from pg_proc p where p.oid = 'public.phb_end(uuid,text,text,jsonb)'::regprocedure ;
  select md5(pg_get_constraintdef(c.oid)) into v_chk from pg_constraint c
   where c.conrelid = 'public.project_heartbeat_journal'::regclass and c.conname = 'project_heartbeat_journal_outcome_check' ;
  select t.used_count into v_used from public.ddl_override_tokens t where t.id::text = current_setting('supabrain.ddl_override', true) ;
  if v_src <> '20277b3f8374f2a86106fbaa6bb71a6f' or v_def <> '2a3b54bc7f2ade26b85ae7d48d858d4a' or v_chk is distinct from '648ffd2af90203d995f3ed2dbc99f914' then
    raise exception 'SB-795 apply: post-check failed (prosrc %, def %, check %). Rolled back.', v_src, v_def, v_chk ; end if ;
  raise notice 'SB-795 apply: ok. phb_end prosrc %, constraint %, override used % times', v_src, v_chk, v_used ;
end
$post$ ;;
