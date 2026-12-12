select set_config('application_name', 'attended:SB-785', true) ;
select public.ddl_arm_override('6d1e8667-ad0f-4603-967c-e133b60b238e'::uuid, $q$Apply SB-785 to production$q$, '2026-12-06T13:42:00-05:00'::timestamptz) ;
-- SB-785: a review-lane WIP release keeps the reviewer whose slot was freed (option b, Jason Paulsen 2026-12-06).
-- Same file for TEST and production. Changes two functions by anchored replace; refuses unless both are at the known base.
-- Run under the ddl_guard override for this ticket (wip_release and enforce_* are protected names).
do $sb785$
declare
  w_oid regprocedure := 'public.wip_release(text,uuid,text,uuid,text)'::regprocedure;
  r_oid regprocedure := 'public.enforce_review_assignee()'::regprocedure;
  w text; r text; w2 text; r2 text;
  a1 constant text := 'ORDER BY wip_first_blocked_at(w.meta) ASC NULLS LAST, w.created_at ASC, w.id ASC';
  a2 constant text := 'UPDATE work_items SET status = v_target';
  a3 constant text := 'SELECT status INTO v_after FROM work_items WHERE id = v_c.id;';
  a4 constant text := 'OR NEW.assigned_agent_id IS DISTINCT FROM OLD.assigned_agent_id) ;';
begin
  select prosrc into w from pg_catalog.pg_proc where oid = w_oid;
  select prosrc into r from pg_catalog.pg_proc where oid = r_oid;
  if md5(w) <> '6116ca7018017cb46b76b8c9d8d9b26c' or md5(r) <> 'b491262907cae9e4d1873cea642e7ce2' then
    raise exception 'SB-785: base mismatch (wip_release %, enforce_review_assignee %). Nothing was changed.', md5(w), md5(r);
  end if;
  w2 := replace(replace(replace(w,
    a1, 'ORDER BY (p_lane = ''review'' AND coalesce(w.meta->''gate_hold''->>''reviewer'', w.meta->>''review_wip_reviewer'') = p_assignee) DESC NULLS LAST,  -- SB-785: tickets held for this reviewer first' || chr(10) || '              wip_first_blocked_at(w.meta) ASC NULLS LAST, w.created_at ASC, w.id ASC'),
    a2, '-- SB-785: a review release keeps the reviewer whose slot was freed (SB-714 caller-supplied path).' || chr(10) || '      PERFORM set_config(''sb.wip_release_reviewer'', CASE WHEN p_lane = ''review'' THEN p_assignee ELSE '''' END, true);' || chr(10) || '      UPDATE work_items SET status = v_target,' || chr(10) || '             assignee = CASE WHEN p_lane = ''review'' THEN p_assignee ELSE assignee END,' || chr(10) || '             assigned_agent_id = CASE WHEN p_lane = ''review'' THEN coalesce(p_agent_id, (SELECT a.id FROM agents a WHERE a.name = p_assignee AND a.status = ''active'' ORDER BY a.created_at LIMIT 1)) ELSE assigned_agent_id END'),
    a3, 'PERFORM set_config(''sb.wip_release_reviewer'', '''', true);' || chr(10) || '      ' || a3);
  r2 := replace(r, a4, 'OR NEW.assigned_agent_id IS DISTINCT FROM OLD.assigned_agent_id' || chr(10) || '         -- SB-785: a WIP release that names the held reviewer already on the row keeps that reviewer.' || chr(10) || '         OR (v_held_reviewer AND coalesce(current_setting(''sb.wip_release_reviewer'', true), '''') = NEW.assignee)) ;');
  if md5(w2) <> '6f124525c3d76e3c7cbd14ade74f8d94' or md5(r2) <> 'a5fb1e334472a558a3877c4213e1aa72' then
    raise exception 'SB-785: built bodies do not match the reviewed md5s (% / %). Nothing was changed.', md5(w2), md5(r2);
  end if;
  execute replace(pg_catalog.pg_get_functiondef(w_oid), w, w2);
  execute replace(pg_catalog.pg_get_functiondef(r_oid), r, r2);
  if (select md5(prosrc) from pg_catalog.pg_proc where oid = w_oid) <> '6f124525c3d76e3c7cbd14ade74f8d94'
     or (select md5(prosrc) from pg_catalog.pg_proc where oid = r_oid) <> 'a5fb1e334472a558a3877c4213e1aa72' then
    raise exception 'SB-785: read-back mismatch after replace. Rolled back.';
  end if;
end
$sb785$ ;
;
