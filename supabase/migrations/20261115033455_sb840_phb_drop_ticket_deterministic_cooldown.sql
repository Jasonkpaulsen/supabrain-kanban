-- SB-840: phb_drop_ticket, deterministic drops cool down and park REPEATED_DROP on the 2nd identical drop.
-- Fixes the SB-702 LANE_MISMATCH re-pick loop found in the SB-744 ruling. Rewrites ONE line of the live body in place:
-- refuses unless the live body md5 is bfac36d0 (reviewed pre-state), asserts the new body md5 97f27082, keeps
-- SECURITY DEFINER, search_path, owner, grants and comment (CREATE OR REPLACE).
-- phb_drop_ticket is protected by the SB-778 guard: the first statement arms an attended override with Jason's words.
-- Apply ONLY on Jason's "apply" (fill the two placeholders). Rollback: sb840_rollback.sql
select public.ddl_arm_override('f514e49c-98e3-4a6c-b986-2033411f6c14'::uuid, 'apply SB-840 tomorrow | can we complete the work now?', '2026-11-14T22:34:00-05:00'::timestamptz);
do $sb840$
declare v_src text; v_new text; v_cfg text;
  c_from constant text := $sbfrom$  if v_class in ('deterministic', 'guardrail') then$sbfrom$;
  c_to   constant text := $sbto$  if v_class = 'deterministic' then
    -- SB-840: deterministic drops cool down like transient ones and park REPEATED_DROP on the 2nd identical drop
    v_same := case when v_cd.last_reason = p_reason_code then v_cd.same_reason_count + 1 else 1 end ;
    v_until := public.phb_cooldown_until(v_job) ;
    update public.phb_ticket_cooldowns t
       set last_reason = p_reason_code, same_reason_count = v_same, cooldown_until = v_until, last_run_id = p_run_id, note = v_note
     where t.job = v_job and t.work_item_id = p_work_item_id and t.mode = v_mode ;
    insert into public.phb_run_ticket_log (run_id, job, work_item_id, stage, agent_id, outcome, reason_code, note)
    values (p_run_id, v_job, p_work_item_id, v_stage, v_agent, 'DROPPED', p_reason_code, v_note) ;
    v_res := jsonb_build_object('action', 'deterministic', 'class', v_class, 'mode', v_mode, 'same_reason_count', v_same, 'cooldown_until', v_until) ;
    if v_same >= 2 then
      v_owner := public.phb_role_agent(v_job, case when p_reason_code = 'REPO_UNAVAILABLE' then 'engineer' else 'pm' end) ;
      v_park := public.phb_park(p_run_id, v_job, v_mode, p_work_item_id, 'REPEATED_DROP', v_owner,
                                'second identical deterministic drop ' || p_reason_code || '. ' || coalesce(v_note, ''),
                                'Linked instruction to the owner is done (route the ticket: lane, approval or repo), or the reason no longer applies') ;
      v_res := v_res || jsonb_build_object('action', case when (v_park ->> 'parked')::boolean then 'parked' when v_park ? 'would_park' then 'would_park' else 'deterministic' end,
                                           'park', v_park) ;
    end if ;
    return v_res ;
  end if ;

  if v_class = 'guardrail' then$sbto$;
begin
  select prosrc, array_to_string(proconfig, ',') into v_src, v_cfg from pg_proc where oid = 'public.phb_drop_ticket(uuid,uuid,text,text)'::regprocedure;
  if md5(v_src) <> 'bfac36d050bfae4c89f7e8c1a61e2d28' then
    raise exception 'SB-840: live phb_drop_ticket body is not the expected state (md5 %). Nothing changed.', md5(v_src);
  end if;
  v_new := replace(v_src, c_from, c_to);
  if md5(v_new) <> '97f2708211cf08fa4ce77a9f2ce01c7b' then
    raise exception 'SB-840: rewritten body md5 % is not the reviewed %. Nothing changed.', md5(v_new), '97f2708211cf08fa4ce77a9f2ce01c7b';
  end if;
  execute 'create or replace function public.phb_drop_ticket(p_run_id uuid, p_work_item_id uuid, p_reason_code text, p_note text default null::text) returns jsonb language plpgsql security definer set search_path to public, pg_temp as $phbbody$' || v_new || '$phbbody$';
  if (select md5(prosrc) from pg_proc where oid = 'public.phb_drop_ticket(uuid,uuid,text,text)'::regprocedure) <> '97f2708211cf08fa4ce77a9f2ce01c7b'
     or (select array_to_string(proconfig, ',') from pg_proc where oid = 'public.phb_drop_ticket(uuid,uuid,text,text)'::regprocedure) is distinct from v_cfg
     or not (select prosecdef from pg_proc where oid = 'public.phb_drop_ticket(uuid,uuid,text,text)'::regprocedure) then
    raise exception 'SB-840: post-check failed (body, search_path or security definer differs)';
  end if;
end $sb840$;;
