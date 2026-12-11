-- ============================================================================
-- SB-848 migration_PROD.sql: sb848_review_blocker_state, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-06.
-- review_blocker_state(meta) + wait_class blocked_upstream in v_review_sla_classified; v_review_stale_blockers; review_sla_sweep
-- 4019484a -> abdb27f6 (STALE BLOCKER line). Design: ../spec.md 711be7b4 (comment e99faed2) + SPEC v2 delta (comment ec67a34b).
-- Body v2: the Architect's migration_body_v2.sql ff75d0a4 byte for byte (re-appliable over its own rollback leftovers).
-- No ddl_guard-protected object, no H15 pin: no override.
-- Production under DL-1 point 1 at L2: JARVIS's PRODUCTION binding (fill <<BINDING_ID>>; the only placeholder). Today SB-848 has
-- level/category null (effective null) and audit_record_binding refuses the binding until the PM classifies it (README).
-- As ONE migration named sb848_review_blocker_state with apply_migration, attended, between slots.
-- Below the SHARED BODY marker this file is byte-identical to migration_TEST.sql.
-- ============================================================================
do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-848: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it)';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-848: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_binding(uuid,text,text,text,text,numeric)')) is distinct from '0eb3c4c608238aee5dfd3d438863d4e1'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-848: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / audit_record_binding 0eb3c4c6 / phb_dl1_quote_class 13a4628e; rebuild on the live stack';
  end if;
end
$envgate$;
-- DL-1 BINDING GATE (DL-1 point 1; SB-848 is L2 and touches no ddl_guard-protected object, so no override is armed).
-- Fill <<BINDING_ID>> with the id of JARVIS's own governance_audit row written by public.audit_record_binding('ee378110-4986-41e3-977a-40da3469e94c',
-- 'PRODUCTION', ...) after QA TEST GO and the R5 baseline match, within the hour before this apply, whose files name ff75d0a4, abdb27f6.
-- audit_record_binding refuses PRODUCTION above effective L3 and for an unapproved ticket. Unfilled, this gate refuses.
do $bindgate$
declare
  c_binding constant text := 'b96345fe-11bb-41d4-b8c7-e89130ab1415';
  v_b record;
begin
  if c_binding like '%<<%' then
    raise exception 'SB-848: migration_PROD.sql unfilled: <<BINDING_ID>> must be JARVIS''s DL-1 BINDING row on SB-848 (scope PRODUCTION). Nothing was applied.';
  end if;
  select g.id, g.work_item_id, g.decided_by, g.decision, g.notes, g.created_at into v_b
    from public.governance_audit g where g.id::text = c_binding;
  if not found then
    raise exception 'SB-848: migration_PROD.sql: binding % not found in governance_audit. Nothing was applied.', c_binding;
  end if;
  if v_b.work_item_id is distinct from 'ee378110-4986-41e3-977a-40da3469e94c'::uuid or v_b.decided_by is distinct from 'JARVIS — Master Orchestrator'
       or v_b.decision is distinct from 'approved'
       or v_b.notes not like 'DL-1 BINDING (JARVIS decision) | scope PRODUCTION |%' or v_b.notes not like '%| via audit_record_binding'
       or pg_catalog.strpos(v_b.notes, 'ff75d0a4') = 0
       or pg_catalog.strpos(v_b.notes, 'abdb27f6') = 0 then
    raise exception 'SB-848: migration_PROD.sql: binding % is not a JARVIS DL-1 BINDING row (scope PRODUCTION, via audit_record_binding) on SB-848 naming ff75d0a4, abdb27f6. Nothing was applied.', c_binding;
  end if;
  if v_b.created_at < pg_catalog.now() - interval '1 hour' or v_b.created_at > pg_catalog.now() then
    raise exception 'SB-848: migration_PROD.sql: binding % was written at %, not within the last hour. Nothing was applied.', c_binding, v_b.created_at;
  end if;
  raise notice 'SB-848: migration_PROD.sql: DL-1 binding %', c_binding;
end
$bindgate$;
-- SB-868 pre-apply (as SB-882 / SB-865): the newest persisted TEST migration with stored_md5 0521ff048a34161e9885464970faeb5f (the md5 of
-- migration_TEST.sql) named like ^sb848_review_blocker_state(_reapply[0-9]*)?$, found on the production copy of the TEST ledger, not followed
-- by a newer TEST rollback; then public.audit_env_preapply_assert.
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = '0521ff048a34161e9885464970faeb5f'
     and l.migration_name ~ '^sb848_review_blocker_state(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-848): no TEST migration with stored md5 0521ff04 named like ^sb848_review_blocker_state(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb848_review_blocker_state_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-848): TEST was rolled back after % (%); re-apply on TEST (sb848_review_blocker_state_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-848): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;
-- ===== SB-848 SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb848_review_blocker_state (SB-848, approved by Jason 2026-11-27 "the ticket as written"; System Architect spec 2026-12-05).
-- SPEC v2 delta (2026-12-06): re-appliable after its own rollback. The preflight accepts the exact objects the rollback leaves
-- (helper prosrc af34edbb; stale view with its 9 columns and security_invoker) and the SB-872 leftover column; both objects
-- are created with CREATE OR REPLACE; a post-check asserts them. No other change.
-- 1. review_blocker_state(meta) and wait_class 'blocked_upstream' in v_review_sla_classified (live blocker: excluded from
--    breach, listed under the review waits). 2. v_review_stale_blockers and a STALE BLOCKER line in review_sla_sweep's
--    summary (read by the PE daily audit and the JARVIS sweeps). No protected name: no override is used.
set local lock_timeout = '5s';
set local statement_timeout = '120s';
do $pre$
declare
  v_cls text := pg_catalog.pg_get_viewdef('public.v_review_sla_classified'::regclass);
  -- SB-872 (body 9f0136e5) leaves its appended column after its own rollback (no DROP). Stripping exactly that column
  -- must give the base 13dfb5b3; anything else refuses.
  c0 text := $c0$            review_evidence_state(wi.id) AS evidence_state,
$c0$;
  c1 text := $c1$    review_sla_breached_at,
    evidence_state
   FROM base$c1$;
  d1 text := $d1$    review_sla_breached_at
   FROM base$d1$;
  v_fn oid := pg_catalog.to_regprocedure('public.review_blocker_state(jsonb)');
  v_sv oid := pg_catalog.to_regclass('public.v_review_stale_blockers');
begin
  if pg_catalog.md5(v_cls) is distinct from '13dfb5b3119722c0b365a107ee271f6b'
     and pg_catalog.md5(pg_catalog.replace(pg_catalog.replace(v_cls, c0, ''), c1, d1)) is distinct from '13dfb5b3119722c0b365a107ee271f6b' then
    raise exception 'SB-848 preflight: v_review_sla_classified is not 13dfb5b3 (nor 13dfb5b3 plus the SB-872 leftover column)';
  end if;
  -- the helper: absent, or exactly the one this body creates (left by the SB-848 rollback)
  if v_fn is not null and not exists (
       select 1 from pg_catalog.pg_proc p join pg_catalog.pg_language l on l.oid = p.prolang
        where p.oid = v_fn and pg_catalog.md5(p.prosrc) = 'af34edbbd1df1a0101379fcd24e84125' and l.lanname = 'sql'
          and p.provolatile = 's' and not p.prosecdef and pg_catalog.pg_get_function_result(p.oid) = 'text'
          and p.proconfig = array['search_path=public, pg_temp']) then
    raise exception 'SB-848 preflight: review_blocker_state(jsonb) exists and is not the SB-848 helper (prosrc af34edbb)';
  end if;
  -- the stale view: absent, or a view with exactly this body's 9 columns and security_invoker (left by the SB-848 rollback)
  if v_sv is not null and not (
       (select c.relkind from pg_catalog.pg_class c where c.oid = v_sv) = 'v'
       and coalesce((select 'security_invoker=true' = any (c.reloptions) from pg_catalog.pg_class c where c.oid = v_sv), false)
       and (select pg_catalog.string_agg(a.attname || ':' || pg_catalog.format_type(a.atttypid, a.atttypmod), ',' order by a.attnum)
              from pg_catalog.pg_attribute a where a.attrelid = v_sv and a.attnum > 0 and not a.attisdropped)
           = 'id:uuid,ticket_code:text,title:text,assignee:text,project_key:text,hours_in_review:numeric,blockers:text,blocker_closed_at:timestamp with time zone,days_since_blocker_closed:numeric') then
    raise exception 'SB-848 preflight: v_review_stale_blockers exists and is not the SB-848 view (9 columns, security_invoker)';
  end if;
end
$pre$;
create or replace function public.review_blocker_state(p_meta jsonb)
 returns text
 language sql
 stable
 set search_path to 'public', 'pg_temp'
as $function$
  -- SB-848: the state of a ticket's declared blockers (meta.blocked_by: a ticket code or an array of codes;
  -- meta.upstream_ticket: a ticket code). 'live' when any resolves to an open work item, 'cleared' when all that
  -- resolve are done or cancelled, null when none resolves (free text such as CIP_MVP_UAT is ignored).
  with refs as (
    select pg_catalog.btrim(x.ref) as ref
      from (select pg_catalog.jsonb_array_elements_text(case when pg_catalog.jsonb_typeof(p_meta -> 'blocked_by') = 'array' then p_meta -> 'blocked_by' else '[]'::jsonb end) as ref
            union all select p_meta ->> 'blocked_by' where pg_catalog.jsonb_typeof(p_meta -> 'blocked_by') = 'string'
            union all select p_meta ->> 'upstream_ticket' where pg_catalog.jsonb_typeof(p_meta -> 'upstream_ticket') = 'string') x
     where nullif(pg_catalog.btrim(x.ref), '') is not null
  ), res as (
    select w.status from refs join public.work_items w on w.ticket_code = refs.ref
  )
  select case when not exists (select 1 from res) then null
              when exists (select 1 from res where res.status not in ('done', 'cancelled')) then 'live'
              else 'cleared' end
$function$;
revoke all on function public.review_blocker_state(jsonb) from public, anon;
do $v1$
declare
  v_def text;
  v_cols_before text;
  a0 text := $a0$                    ELSE 'agent'::text
                END AS wait_class$a0$;
  b0 text := $b0$                    WHEN (review_blocker_state(wi.meta) = 'live'::text) THEN 'blocked_upstream'::text
                    ELSE 'agent'::text
                END AS wait_class$b0$;
begin
  select pg_catalog.string_agg(a.attname || ':' || pg_catalog.format_type(a.atttypid, a.atttypmod), ',' order by a.attnum) into v_cols_before
    from pg_catalog.pg_attribute a where a.attrelid = 'public.v_review_sla_classified'::regclass and a.attnum > 0 and not a.attisdropped;
  v_def := pg_catalog.pg_get_viewdef('public.v_review_sla_classified'::regclass);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a0, ''))) / pg_catalog.length(a0) <> 1 then
    raise exception 'SB-848: public.v_review_sla_classified anchor 1 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a0, b0);
  execute 'create or replace view public.v_review_sla_classified with (security_invoker = true) as ' || v_def;
  if pg_catalog.strpos(pg_catalog.pg_get_viewdef('public.v_review_sla_classified'::regclass), $m$'blocked_upstream'::text$m$) = 0 then
    raise exception 'SB-848: public.v_review_sla_classified does not carry the change after the replace';
  end if;
  if (select pg_catalog.string_agg(a.attname || ':' || pg_catalog.format_type(a.atttypid, a.atttypmod), ',' order by a.attnum)
        from pg_catalog.pg_attribute a where a.attrelid = 'public.v_review_sla_classified'::regclass and a.attnum > 0 and not a.attisdropped) not like v_cols_before || '%' then
    raise exception 'SB-848: public.v_review_sla_classified columns changed other than appended';
  end if;
  if not coalesce((select 'security_invoker=true' = any (c.reloptions) from pg_catalog.pg_class c where c.oid = 'public.v_review_sla_classified'::regclass), false) then
    raise exception 'SB-848: public.v_review_sla_classified lost security_invoker';
  end if;
end
$v1$;
create or replace view public.v_review_stale_blockers with (security_invoker = true) as
  -- SB-848: review items whose declared blockers have all closed (a STALE BLOCKER), for the PE daily audit and the
  -- JARVIS sweeps (through review_sla_sweep's summary line). Read only.
  select wi.id, wi.ticket_code, wi.title, wi.assignee, p.project_key,
         pg_catalog.round((extract(epoch from (now() - coalesce(wi.review_entered_at, wi.updated_at))) / 3600)::numeric, 1) as hours_in_review,
         b.blockers, b.blocker_closed_at,
         pg_catalog.round((extract(epoch from (now() - b.blocker_closed_at)) / 86400)::numeric, 1) as days_since_blocker_closed
    from public.work_items wi
    join public.projects p on p.id = wi.project_id
    cross join lateral (
      select pg_catalog.string_agg(u.ticket_code || ' ' || u.status, ', ' order by u.ticket_code) as blockers,
             max(coalesce(u.completed_at, u.cancelled_at, u.updated_at)) as blocker_closed_at
        from public.work_items u
       where u.ticket_code in (
               select pg_catalog.btrim(x.ref)
                 from (select pg_catalog.jsonb_array_elements_text(case when pg_catalog.jsonb_typeof(wi.meta -> 'blocked_by') = 'array' then wi.meta -> 'blocked_by' else '[]'::jsonb end) as ref
                       union all select wi.meta ->> 'blocked_by' where pg_catalog.jsonb_typeof(wi.meta -> 'blocked_by') = 'string'
                       union all select wi.meta ->> 'upstream_ticket' where pg_catalog.jsonb_typeof(wi.meta -> 'upstream_ticket') = 'string') x)
    ) b
   where wi.status = 'review' and not wi.archived and not p.archived
     and public.review_blocker_state(wi.meta) = 'cleared';
revoke all on public.v_review_stale_blockers from anon;
do $s1$
declare
  v_def text;
  a0 text := $a0$  v_human jsonb;
$a0$;
  b0 text := $b0$  v_human jsonb;
  v_stale jsonb;
$b0$;
  a1 text := $a1$  INSERT INTO public.activity_log (project_id, user_id, agent_name, action, target_table, summary, meta)$a1$;
  b1 text := $b1$  -- SB-848: stale blockers (every declared blocker closed while the item still sits in review)
  SELECT coalesce(jsonb_agg(jsonb_build_object('ticket', s.ticket_code, 'assignee', s.assignee, 'blockers', s.blockers,
           'blocker_closed_at', s.blocker_closed_at, 'days_since', s.days_since_blocker_closed) ORDER BY s.days_since_blocker_closed DESC), '[]'::jsonb)
  INTO v_stale
  FROM public.v_review_stale_blockers s;
  IF jsonb_array_length(v_stale) > 0 THEN
    v_summary := v_summary || format(' STALE BLOCKER(S) %s: %s.', jsonb_array_length(v_stale),
      (SELECT string_agg(format('%s (%s closed %s d ago)', e->>'ticket', e->>'blockers', e->>'days_since'), '; ') FROM jsonb_array_elements(v_stale) e));
  END IF;

  INSERT INTO public.activity_log (project_id, user_id, agent_name, action, target_table, summary, meta)$b1$;
  a2 text := $a2$      'human_waits', v_human
    )
  );$a2$;
  b2 text := $b2$      'human_waits', v_human,
      'stale_blockers', v_stale
    )
  );$b2$;
  a3 text := $a3$    'human_waits', v_human
  );
END;$a3$;
  b3 text := $b3$    'human_waits', v_human,
    'stale_blockers', v_stale
  );
END;$b3$;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.review_sla_sweep()')) is distinct from '4019484a3d470b18799714cfe7379b84' then
    raise exception 'SB-848: public.review_sla_sweep() is not 4019484a before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.review_sla_sweep()'::regprocedure);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a0, ''))) / pg_catalog.length(a0) <> 1 then
    raise exception 'SB-848: public.review_sla_sweep() anchor 1 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a0, b0);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a1, ''))) / pg_catalog.length(a1) <> 1 then
    raise exception 'SB-848: public.review_sla_sweep() anchor 2 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a1, b1);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a2, ''))) / pg_catalog.length(a2) <> 1 then
    raise exception 'SB-848: public.review_sla_sweep() anchor 3 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a2, b2);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, a3, ''))) / pg_catalog.length(a3) <> 1 then
    raise exception 'SB-848: public.review_sla_sweep() anchor 4 not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, a3, b3);
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.review_sla_sweep()')) is distinct from 'abdb27f66f04ca20a4691cb5af1986ae' then
    raise exception 'SB-848: public.review_sla_sweep() is not abdb27f6 after the edit';
  end if;
end
$s1$;
do $post$
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.review_blocker_state(jsonb)')) is distinct from 'af34edbbd1df1a0101379fcd24e84125' then
    raise exception 'SB-848 post-check: review_blocker_state(jsonb) is not af34edbb';
  end if;
  if (select pg_catalog.string_agg(a.attname || ':' || pg_catalog.format_type(a.atttypid, a.atttypmod), ',' order by a.attnum)
        from pg_catalog.pg_attribute a where a.attrelid = 'public.v_review_stale_blockers'::regclass and a.attnum > 0 and not a.attisdropped)
     is distinct from 'id:uuid,ticket_code:text,title:text,assignee:text,project_key:text,hours_in_review:numeric,blockers:text,blocker_closed_at:timestamp with time zone,days_since_blocker_closed:numeric'
     or not coalesce((select 'security_invoker=true' = any (c.reloptions) from pg_catalog.pg_class c where c.oid = 'public.v_review_stale_blockers'::regclass), false) then
    raise exception 'SB-848 post-check: v_review_stale_blockers columns or security_invoker wrong';
  end if;
  if pg_catalog.has_function_privilege('anon', 'public.review_blocker_state(jsonb)', 'EXECUTE')
     or pg_catalog.has_table_privilege('anon', 'public.v_review_stale_blockers', 'SELECT') then
    raise exception 'SB-848 post-check: anon can reach review_blocker_state or v_review_stale_blockers';
  end if;
end
$post$;
-- ===== END SHARED BODY =====
;
