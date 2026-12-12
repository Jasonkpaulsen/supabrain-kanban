-- ============================================================================
-- SB-748 migration_PROD.sql: sb748_cip_draft_profile_wave_ceiling, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-10.
-- C6 v2 (B11): phb_wave_budget 61896794 -> 3c89ec54 (am and pm ceiling 6 -> 8); project_heartbeats phb-cip in draft, profile cip_profile_v1.0 (spec 2.1 + B11) md5 267a8edd, NOT approved (SB-748, L3, approved by Jason).
-- Design: SB-748 spec sections 2.1/2.2/4 (sprint_l3/SB-748/SB-748-spec-2026-12-06-sections-2-and-4.md 92ace3cd) + Jason B11, prompt 4 v2 2026-12-10 10:19 ET; QA NO-GO cf16131b fixed. Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb748_cip_draft_profile_wave_ceiling with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-748', true);

-- ARM (basis arm): Jason's own words on SB-748 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('1a5cda0a-190c-46d1-88db-83e6d04867b0'::uuid,
  nullif($w$I approve the SB-748 production apply: migration_PROD.sql md5 7cf02c67, phb_wave_budget 61896794 to 3c89ec54 (am and pm ceiling 6 to 8; until phb-cip is live the residual job's am and pm cap is 3 instead of 1) and a new phb-cip project_heartbeats row in draft with profile cip_profile_v1.0 267a8edd, not approved; if it goes wrong, roll back with rollback_PROD.sql md5 51c29039, which restores 61896794 and leaves a retired phb-cip row.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-10T12:17:00-05:00'::timestamptz);

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_tok uuid; v_by text;
begin
  select t.id, t.quote, t.said_at, t.work_item_id into v_tok, v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if v_tok is null then
    raise exception 'SB-748: migration_PROD.sql: ddl_arm_override is not armed in this transaction. Nothing was applied.' using errcode = '42501';
  end if;
  if v_wi is distinct from '1a5cda0a-190c-46d1-88db-83e6d04867b0'::uuid then
    raise exception 'SB-748: migration_PROD.sql: the override is not armed on SB-748. Nothing was applied.' using errcode = '42501';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-748: migration_PROD.sql: SB-748 changes a ddl_guard-protected object; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-748', '61896794', '3c89ec54', '267a8edd']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-748: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-748', '61896794', '3c89ec54', '267a8edd'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-748: migration_PROD.sql: said_at % is not within the last 24 hours (and at most 5 minutes ahead). Nothing was applied.', v_said using errcode = '22023';
  end if;
  select a.decided_by into v_by from public.governance_audit a
   where a.work_item_id = '1a5cda0a-190c-46d1-88db-83e6d04867b0'::uuid and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%';
  if v_by is distinct from 'Jason Paulsen' then
    raise exception 'SB-748: migration_PROD.sql: the arm row is not recorded as Jason''s own words (%). Nothing was applied.', coalesce(v_by, 'none') using errcode = '42501';
  end if;
end
$quotegate$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-748: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-748: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-748: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = '129edbef8a7781f06e46738e2ed5a01b'
     and l.migration_name ~ '^sb748_cip_draft_profile_wave_ceiling(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-748): no TEST migration with stored md5 129edbef named like ^sb748_cip_draft_profile_wave_ceiling(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb748_cip_draft_profile_wave_ceiling_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-748): TEST was rolled back after % (%); re-apply on TEST (sb748_cip_draft_profile_wave_ceiling_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-748): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (SB-748 C6 v2, B11: phb_wave_budget am/pm ceiling 6 -> 8 and the phb-cip heartbeat row in draft) =====
-- Pre-check: phb_wave_budget is 61896794 (or already 3c89ec54 on a reapply), project_heartbeats_guard is 43aa7245,
-- core phb_core_v1.6 is active, phb-sb lanes.db deny lists are e6befe53/22f903f6/e7b601da, the CIP root project
-- 90811455 exists with no parent and no other heartbeat, and phb-cip is absent or retired.
do $precheck$
declare
  v_bad text[] := '{}';
  v_wb  text := (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_wave_budget(text)'));
begin
  if v_wb is distinct from '618967944432f1e6f0b93ab0a0369944' and v_wb is distinct from '3c89ec54ebddf211e8f9cc2a7f888629' then
    v_bad := v_bad || ('phb_wave_budget is ' || coalesce(v_wb, 'absent') || ', not 61896794');
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.project_heartbeats_guard()')) is distinct from '43aa724534800eb9745253b250bd76d3' then
    v_bad := v_bad || 'project_heartbeats_guard is not 43aa7245'::text;
  end if;
  if not exists (select 1 from public.phb_core_versions c where c.active and c.version = 'phb_core_v1.6') then
    v_bad := v_bad || 'the active core is not phb_core_v1.6'::text;
  end if;
  if (select pg_catalog.md5((h.profile #> '{lanes,db,deny_dml}')::text) || '/' || pg_catalog.md5((h.profile #> '{lanes,db,deny_calls}')::text) || '/' || pg_catalog.md5((h.profile #> '{lanes,db,guard_objects}')::text) from public.project_heartbeats h where h.job = 'phb-sb') is distinct from 'e6befe538e5721aa96e35e8814fb7976/22f903f6d768fe50c8fb07319b34aa09/e7b601da933b2eabc52a85258e898186' then
    v_bad := v_bad || ('phb-sb lanes.db deny lists are ' || coalesce((select pg_catalog.md5((h.profile #> '{lanes,db,deny_dml}')::text) || '/' || pg_catalog.md5((h.profile #> '{lanes,db,deny_calls}')::text) || '/' || pg_catalog.md5((h.profile #> '{lanes,db,guard_objects}')::text) from public.project_heartbeats h where h.job = 'phb-sb'), 'absent') || ', not e6befe53/22f903f6/e7b601da');
  end if;
  if not exists (select 1 from public.projects p where p.id = '90811455-9c92-4f72-b52b-42bdff719937'::uuid and p.parent_project_id is null) then
    v_bad := v_bad || 'the CIP root project 90811455 is absent or has a parent'::text;
  end if;
  if exists (select 1 from public.project_heartbeats h where h.project_id = '90811455-9c92-4f72-b52b-42bdff719937'::uuid and h.job <> 'phb-cip') then
    v_bad := v_bad || 'another heartbeat already covers the CIP root project'::text;
  end if;
  if exists (select 1 from public.project_heartbeats h where h.job = 'phb-cip' and (h.status <> 'retired' or h.project_id <> '90811455-9c92-4f72-b52b-42bdff719937'::uuid)) then
    v_bad := v_bad || 'phb-cip exists and is not a retired row of the CIP root project'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-748 pre-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
end
$precheck$;

-- 1. phb_wave_budget: am and pm ceiling 6 -> 8 (B11 Q3). Body 61896794 -> 3c89ec54; only the v_ceiling line changes.
create or replace function public.phb_wave_budget(p_wave text)
 returns jsonb
 language plpgsql
 stable
 set search_path to 'public'
as $function$
declare
  v_ceiling integer ;
  v_lanes jsonb ;
  v_sum integer ;
  v_unmapped jsonb ;
  v_residual integer ;
  v_resjob integer ;
  v_cands integer ;
  v_floor integer ;
begin
  v_ceiling := case p_wave when 'am' then 8 when 'pm' then 8 when 'ops' then 4 when 'night' then null else -1 end ;
  if v_ceiling = -1 then
    return jsonb_build_object('wave', p_wave, 'error', 'UNKNOWN_WAVE', 'known_waves', jsonb_build_array('am', 'pm', 'ops', 'night')) ;
  end if ;

  with lanes as (
    select ph.project_key, j.job, ph.profile, r.meta as reg_meta, r.job is not null as has_reg,
           case when (ph.profile -> 'caps' ->> 'max_per_run') ~ '^[0-9]{1,2}$'
                then least((ph.profile -> 'caps' ->> 'max_per_run')::int, 3) else 2 end as max_per_run
      from public.project_heartbeats ph
     cross join lateral (values (ph.job), (ph.mac_job)) as j (job)
      left join public.scheduled_job_registry r on r.job = j.job
     where ph.status = 'live' and lower(coalesce(ph.profile ->> 'class', '')) <> 'dormant' and j.job is not null
  ), lane_waves as (
    select l.project_key, l.job, l.max_per_run, l.has_reg,
           coalesce((select array_agg(distinct x)
                       from (select jsonb_array_elements_text(l.reg_meta -> 'waves') as x
                              where jsonb_typeof(l.reg_meta -> 'waves') = 'array'
                             union all
                             select l.reg_meta ->> 'wave'
                              where jsonb_typeof(l.reg_meta -> 'wave') = 'string'
                                and jsonb_typeof(l.reg_meta -> 'waves') is distinct from 'array'
                             union all
                             select public.phb_slot_wave(sl)
                               from jsonb_array_elements_text(case when jsonb_typeof(l.reg_meta -> 'slots') = 'array' then l.reg_meta -> 'slots' else '[]'::jsonb end) as q (sl)
                              where jsonb_typeof(l.reg_meta -> 'waves') is distinct from 'array'
                                and jsonb_typeof(l.reg_meta -> 'wave') is distinct from 'string') z
                      where x is not null), '{}'::text[]) as waves
      from lanes l
  )
  select coalesce(jsonb_agg(jsonb_build_object('job', lw.job, 'project_key', lw.project_key, 'max_per_run', lw.max_per_run) order by lw.job)
                    filter (where p_wave = any (lw.waves)), '[]'::jsonb),
         coalesce(sum(lw.max_per_run) filter (where p_wave = any (lw.waves)), 0)::int,
         coalesce(jsonb_agg(lw.job order by lw.job) filter (where cardinality(lw.waves) = 0), '[]'::jsonb)
    into v_lanes, v_sum, v_unmapped
    from lane_waves lw ;

  select case when (j.meta ->> 'global_cap') ~ '^[0-9]{1,2}$' then least(greatest((j.meta ->> 'global_cap')::int, 1), 6) else 6 end
    into v_resjob
    from public.scheduled_job_registry j where j.job = 'dev-heartbeat' ;

  -- SB-794 (FU-7, recorded on SB-748): the residual floor of 1 (ADR-SB-014 M-3) is held only while the residual job has
  -- candidates. A floor reserved for a job with nothing to build protects no late enroller and only breaks the ceiling.
  select count(*)::int into v_cands from public.v_phb_candidates c where c.job = 'dev-heartbeat' ;
  v_floor := case when v_ceiling is null then 0 when v_cands > 0 then 1 else 0 end ;
  v_residual := case when v_ceiling is null then 0 else greatest(v_floor, v_ceiling - v_sum) end ;

  return jsonb_build_object(
    'wave', p_wave,
    'ceiling', v_ceiling,
    'live_lanes', v_lanes,
    'live_sum', v_sum,
    'residual_floor', v_floor,
    'residual_candidates', v_cands,
    'residual_cap', v_residual,
    'residual_job_cap', coalesce(v_resjob, 6),
    'residual_effective_cap', least(v_residual, coalesce(v_resjob, 6)),
    'within_ceiling', case when v_ceiling is null then true else v_sum + v_residual <= v_ceiling end,
    'unmapped_live_lanes', v_unmapped) ;
end
$function$;

-- 2. phb-cip in draft (spec section 4 step 5), profile cip_profile_v1.0 (md5 267a8edd), approval columns null (Jason approves the profile).
-- A retired phb-cip with the identical profile and project (left by the rollback) goes back to draft.
insert into public.project_heartbeats as h (user_id, project_id, project_key, include_child_projects, job, mac_job, status, profile)
select '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid, '90811455-9c92-4f72-b52b-42bdff719937'::uuid, 'CIP', true, 'phb-cip', null, 'draft',
       pg_catalog.jsonb_set(pg_catalog.jsonb_set(pg_catalog.jsonb_set($cipprofile${
 "caps": {
  "build_budget_min": 50,
  "l3_l4_max_per_run": 1,
  "l4_max_per_run": 0,
  "max_per_run": 2,
  "qa_per_run": 5,
  "spec_per_run": 3
 },
 "caps_note": "l4_max_per_run 0: no L4 builds in v1.0, same default as phb-sb decision (h). The D4 option (b) merge policy waits for the core amendment (B11 Q1: merge jason_only until then).",
 "class": "CODE",
 "claude_project": "Campaign Intelligence Platform",
 "conventions": "1. Dollar-quote every text and json payload with a tag unique in the statement. 2. In payload text, put a space between a closing paren and a following semicolon. 3. One function call per statement; end statements with ' ;'. 4. First statement of every writing call: select set_config('application_name', 'cloud:phb-cip:<ticket>', false) ; 5. Comments start with '[<acting agent name>]'; write every comment before the drop or park; none after a park in the same run; an owner's clearing comment starts '[<owner>] Unpark decision:'. 6. Test codes TC-CIP<nnn>-<n>; test_cases need test_steps, category, description and meta.drafted_by; agents never write uat_* columns. 7. Ticket meta keys this heartbeat may write: lane, developed_by, pr_url, pr_number, pr_merged_at, attended_package; never attended_applied_at, needs_human, blocker_class or merged. 8. Never set *_exempt, wip override, approval or authority fields; never write held_by_gate, hold_reason or meta.gate_hold. 9. Shell placeholders only take values matching lanes.web.placeholders; free text only through files. 10. Rust: no new warnings (clippy -D warnings), cargo fmt clean, schema follows ADR-CIP-002 (TEXT-UUID keys, no INTEGER PRIMARY KEY AUTOINCREMENT). 11. Reports go to the Project doc named by report_doc.",
 "core_version": "phb_core_v1.6",
 "human_only": [],
 "human_only_actions": [
  "pr_merge",
  "release",
  "tag",
  "edge_function_deploy",
  "scheduled_task_write",
  "credential_change",
  "destructive_sql",
  "ddl",
  "l3_l4_approval",
  "l4_accepted_case",
  "user_acceptance_sign_off",
  "profile_change",
  "prompt_change",
  "guard_object_edit",
  "branch_protection_change",
  "ci_workflow_change",
  "dependency_change",
  "pr_merge_l4_without_accepted_case"
 ],
 "lanes": {
  "attended": {
   "covers": [
    "release, tag, signing, notarization, installer and bundle builds",
    "CI workflow changes (.github/)",
    "dependency changes (any Cargo.toml, Cargo.lock, package.json, pnpm-lock.yaml) and toolchain pins",
    "web attended_paths (desktop shell, frontend and qa-harness in v1.0)",
    "branch protection and repo settings",
    "L4 PR merges before Jason's accepted case",
    "scheduled-task create/update/disable",
    "credentials and secrets",
    "any DDL, destructive SQL, guard-object edits, deny_dml or deny_calls targets",
    "prompt or profile edits"
   ],
   "route": "Architect writes one package comment (what to run, the exact change, rollback, verification), sets meta.lane = attended and meta.attended_package, then phb_drop_ticket ATTENDED_ONLY; JARVIS evening lists the lane as one ask for the next sitting",
   "route_when": []
  },
  "db": {
   "allowed": "reads (SELECT or WITH) on any table; the core's phb_* calls and C8 forms; nothing else. CIP has no database build lane.",
   "ddl": "none",
   "rules": [
    "no db builds: a pick that is not web lane and not attended is never claimed for build; stage 3 sets meta.lane (web or attended) or drops SPEC_PENDING; a ticket that needs the Mac, the local model, audio hardware or owner UAT is dropped LANE_MISMATCH with a note for the PM to set meta.lane mac"
   ],
   "tools": [
    "execute_sql"
   ],
   "verify": "read back every write"
  },
  "web": {
   "attended_paths": [
    ".github/",
    "app/Cargo.toml",
    "app/Cargo.lock",
    "app/rust-toolchain.toml",
    "app/.cargo/",
    "app/crates/cip-core/Cargo.toml",
    "app/crates/cip-pipeline/Cargo.toml",
    "app/desktop/",
    "app/qa-harness/",
    "docs/",
    "Design/",
    "Mockups/",
    "Skills/",
    "Project Management/"
   ],
   "branch": "phb/<ticket>",
   "checks": [
    "CIP CI"
   ],
   "commands": {
    "branch": "git fetch origin main && git checkout -B phb/<ticket> origin/main",
    "branch_rework": "git fetch origin phb/<ticket> && git checkout -B phb/<ticket> origin/phb/<ticket>",
    "clippy": "cd app && cargo clippy -p cip-core -p cip-pipeline --all-targets -- -D warnings",
    "clone": "git clone https://github.com/Jasonkpaulsen/campaign-intelligence-platform.git campaign-intelligence-platform",
    "commit": "git commit -F <message file>",
    "diff_stat": "git diff --stat origin/main...HEAD",
    "fmt": "cd app && cargo fmt --all --check",
    "git_identity": "git config user.name && git config user.email",
    "head_sha": "git rev-parse HEAD",
    "main_checks": "gh api \"repos/Jasonkpaulsen/campaign-intelligence-platform/actions/runs?head_sha=<merge sha>\" --jq '.workflow_runs[] | [.name, .status, .conclusion] | @tsv'",
    "pr_checks": "gh api \"repos/Jasonkpaulsen/campaign-intelligence-platform/actions/runs?head_sha=<head sha>\" --jq '.workflow_runs[] | [.name, .status, .conclusion] | @tsv'",
    "pr_diff": "gh api repos/Jasonkpaulsen/campaign-intelligence-platform/pulls/<pr number> -H \"Accept: application/vnd.github.v3.diff\"",
    "pr_find": "gh api \"repos/Jasonkpaulsen/campaign-intelligence-platform/pulls?state=open&head=Jasonkpaulsen:<branch>\" --jq '.[] | {number: .number, url: .html_url}'",
    "pr_open": "gh api -X POST repos/Jasonkpaulsen/campaign-intelligence-platform/pulls -f base=main -f head=phb/<ticket> -F title=@<title file> -F body=@<body file> --jq '{number: .number, url: .html_url, head_sha: .head.sha}'",
    "pr_state": "gh api repos/Jasonkpaulsen/campaign-intelligence-platform/pulls/<pr number> --jq '{state: .state, merged_at: .merged_at, merge_commit_sha: .merge_commit_sha, url: .html_url, head: .head.ref, head_sha: .head.sha}'",
    "push": "git push -u origin phb/<ticket>",
    "stage": "git add -- <changed files>",
    "staged": "git diff --cached --name-only",
    "status": "git status --porcelain",
    "test": "cd app && cargo test -p cip-core -p cip-pipeline",
    "test_pipeline": "cd app && cargo test -p cip-pipeline",
    "toolchain": "cd app && cargo --version"
   },
   "files": [
    "app/crates/cip-core/",
    "app/crates/cip-pipeline/"
   ],
   "merge": "jason_only",
   "placeholders": {
    "<branch>": "^phb/CIP-[0-9]{1,5}$",
    "<changed files>": "one or more paths inside files and outside attended_paths, each matching ^[A-Za-z0-9._/-]+$, with no .. segment",
    "<head sha>": "^[0-9a-f]{40}$",
    "<merge sha>": "^[0-9a-f]{40}$",
    "<message file>, <title file>, <body file>": "files the session writes with its file tool, outside the repo; all free text goes through them, never on the command line",
    "<pr number>": "^[0-9]{1,6}$",
    "<ticket>": "^CIP-[0-9]{1,5}$"
   },
   "poll": {
    "command": "pr_checks",
    "empty": "an empty list is never a pass",
    "fail": "any run of a name in checks completed with any other conclusion -> CI_RED",
    "interval_s": 60,
    "max_min": 20,
    "pass": "every name in checks has at least one workflow run that is completed with conclusion success, and no run of those names failed",
    "reads": "workflow runs (named by workflow, matching checks), not commit check-runs (named by job)",
    "timeout": "a name in checks missing, or not completed, at max_min -> TIME_BUDGET"
   },
   "repo": "Jasonkpaulsen/campaign-intelligence-platform",
   "repo_root": "the checkout from the task's attached GitHub source (the directory whose top level holds app/Cargo.toml) ; if it is absent, run the clone command once and use ./campaign-intelligence-platform; neither present -> REPO_UNAVAILABLE",
   "rules": [
    "gh GraphQL is blocked in cloud sessions: use only the gh api REST forms above; never gh pr create, view, checks, list, diff or merge",
    "every cargo command runs from app/ exactly as written; never run cargo eval-extraction, any --ignored test, cargo run, cargo install, cargo publish, pnpm, npm, a Tauri build or any command that needs a model, a microphone or the Mac",
    "dry_run: run only clone (if needed), git_identity, toolchain, test_pipeline, status and the gh api GET commands; never branch, stage, commit, push, pr_open or pr_merge; write this line in the handoff: REPO_CHECK clone=<ok|fail> head=<40-char sha of origin/main> test_pipeline=<pass|fail|not_run> push=none",
    "one PR per ticket on branch phb/<ticket>; rework of a ticket with an open PR (pr_find) uses branch_rework and pushes to the same branch",
    "stage only paths inside files and outside attended_paths; run staged before commit and stop with TOOL_ERROR if it lists any other path; a change that needs an attended path goes to the attended lane",
    "no change to any Cargo.toml or Cargo.lock: a new or changed dependency needs a license review (Software Compliance Agent) and is attended",
    "pre-push checks, in order: fmt, clippy, test; any non-zero exit -> no push; a failure the engineer cannot fix inside the budget -> TOOL_ERROR",
    "commit messages and PR bodies carry the ticket code and a technical summary only; the title file holds '<ticket>: <summary>'",
    "never push to main, never force push, never delete a branch, never create a release or a tag, never edit .github/",
    "move to review only when the PR is open and every name in checks passed on its head sha (poll rule)",
    "QA reads the PR diff (pr_diff) against the test cases, in a run later than the build run, and re-reads pr_checks on the current head sha",
    "merge jason_only (B11 Q1, until a core amendment ships): never call pr_merge or any merge, auto_merge, ready_for_review or review endpoint; after QA passes every live case on the diff (post_merge cases aside), park AWAITING_MERGE; merge watch: when pr_state shows merged_at not null, copy merged_at into meta.pr_merged_at (C8)",
    "an L4 ticket routes L4_SIGNOFF; its merge is Jason's and follows core G10",
    "done case after merge (post_merge case): pr_state shows merged, and main_checks on merge_commit_sha passes the poll rule; red main after a merge -> comment to the PM, phb_drop_ticket CI_RED, never revert, never push a fix to main"
   ]
  }
 },
 "profile_version": "cip_profile_v1.0",
 "project_key": "CIP",
 "qa": [
  "CIP QA / Verification Agent",
  "CIP Architect"
 ],
 "report_doc": "claude/phb-cip-run-<YYYY-MM-DD>-<HHMM>et.md (Project doc in the CIP claude.ai Project; codes and counts only)",
 "roster": {
  "architect": "CIP Architect",
  "engineers": {
   "web": {
    "backend": "CIP Back End Developer",
    "middleware": "CIP Middleware/Integration Engineer"
   }
  },
  "pm": "CIP Project Manager",
  "qa": [
   "CIP QA / Verification Agent",
   "CIP Architect"
  ]
 },
 "roster_note": "The engineer for a claim is the candidate's own assignee when that agent is in roster.engineers. Candidates assigned to any other agent (CIP Front End Developer, CIP Project Manager, CIP Business Analyst, Software Compliance Agent) are NOT_ROUTED: counted in the digest, never dropped.",
 "stack": "Rust workspace under app/ (crates cip-core and cip-pipeline, Tauri 2 desktop shell cip-desktop, React and Vite frontend). Local-first desktop app: SQLite, Whisper and a local LLM on the owner's Mac. Private GitHub repo Jasonkpaulsen/campaign-intelligence-platform; main does not deploy; release and tag are manual. This cloud lane builds and tests the two library crates only. Supabase holds tickets, not product data.",
 "test_policy": "web: cases are written by QA from the Architect's proposal and are verified on the PR diff (pr_diff) plus the checks result on the head sha; a case names the test function or file that proves it, and QA confirms that test exists in the diff or the tree and that CIP CI passed on that sha. QA never runs a shell command taken from test text. A post_merge case (meta.post_merge true) checks pr_state merged and main_checks on the merge commit. SQL cases (test_type sql_query) run through execute_sql only, as a single SELECT or WITH read, only when meta.drafted_by is a roster agent. Cases that need the live local model (extraction_eval, llama_integration), a real Whisper binary, audio hardware, a running desktop app or owner UAT cannot run here: NEEDS_HUMAN, or ATTENDED_QA when only Jason can do it; they wait for the Mac lane (SB-749). L4: Jason's accepted case is a test case with the uat signed-off-by column = Jason Paulsen and the uat signed-off-at column set, written only by Jason or in an attended sitting. Kept passes and pin-reading cases per core v1.6 STAGE 1; a case that cannot run unattended is a HUMAN line, never a written case."
}$cipprofile$::jsonb,
         '{lanes,db,deny_dml}', sb.profile #> '{lanes,db,deny_dml}'),
         '{lanes,db,deny_calls}', sb.profile #> '{lanes,db,deny_calls}'),
         '{lanes,db,guard_objects}', sb.profile #> '{lanes,db,guard_objects}')
  from public.project_heartbeats sb
 where sb.job = 'phb-sb'
on conflict (job) do update set status = 'draft'
 where h.status = 'retired' and h.profile = excluded.profile and h.project_id = excluded.project_id;

-- Post-check and record.
do $postcheck$
declare
  v_bad text[] := '{}';
  v_r   record;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_wave_budget(text)')) is distinct from '3c89ec54ebddf211e8f9cc2a7f888629' then
    v_bad := v_bad || 'phb_wave_budget is not 3c89ec54'::text;
  end if;
  if (select pg_catalog.string_agg(w.wave || '=' || coalesce(public.phb_wave_budget(w.wave) ->> 'ceiling', 'null'), ',' order by w.o) from (values ('am', 1), ('pm', 2), ('ops', 3), ('night', 4)) w (wave, o)) is distinct from 'am=8,pm=8,ops=4,night=null' then
    v_bad := v_bad || ('wave ceilings are ' || coalesce((select pg_catalog.string_agg(w.wave || '=' || coalesce(public.phb_wave_budget(w.wave) ->> 'ceiling', 'null'), ',' order by w.o) from (values ('am', 1), ('pm', 2), ('ops', 3), ('night', 4)) w (wave, o)), 'null'));
  end if;
  select h.* into v_r from public.project_heartbeats h where h.job = 'phb-cip';
  if not found then
    v_bad := v_bad || 'phb-cip row absent'::text;
  else
    if v_r.status <> 'draft' or v_r.project_id <> '90811455-9c92-4f72-b52b-42bdff719937'::uuid or v_r.project_key <> 'CIP' or v_r.mac_job is not null then
      v_bad := v_bad || ('phb-cip is ' || v_r.status || ' on ' || v_r.project_id::text);
    end if;
    if pg_catalog.md5(v_r.profile::text) is distinct from '267a8eddabdfe333f441dd519d018c62' then
      v_bad := v_bad || ('phb-cip profile md5 is ' || pg_catalog.md5(v_r.profile::text) || ', not 267a8edd');
    end if;
    if v_r.approved_profile_md5 is not null or v_r.profile_approved_by is not null or v_r.profile_approved_at is not null
       or v_r.approved_by is not null or v_r.live_quote is not null or v_r.meta <> '{}'::jsonb then
      v_bad := v_bad || 'phb-cip carries an approval, a live_quote or meta'::text;
    end if;
    if (v_r.profile #> '{lanes,db,deny_dml}') is distinct from (select sb.profile #> '{lanes,db,deny_dml}' from public.project_heartbeats sb where sb.job = 'phb-sb')
       or (v_r.profile #> '{lanes,db,deny_calls}') is distinct from (select sb.profile #> '{lanes,db,deny_calls}' from public.project_heartbeats sb where sb.job = 'phb-sb')
       or (v_r.profile #> '{lanes,db,guard_objects}') is distinct from (select sb.profile #> '{lanes,db,guard_objects}' from public.project_heartbeats sb where sb.job = 'phb-sb') then
      v_bad := v_bad || 'phb-cip lanes.db deny lists differ from phb-sb'::text;
    end if;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-748 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-748 record: phb_wave_budget %, ceilings %, phb-cip % status % profile %', (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_wave_budget(text)')), (select pg_catalog.string_agg(w.wave || '=' || coalesce(public.phb_wave_budget(w.wave) ->> 'ceiling', 'null'), ',' order by w.o) from (values ('am', 1), ('pm', 2), ('ops', 3), ('night', 4)) w (wave, o)), v_r.id, v_r.status, pg_catalog.md5(v_r.profile::text);
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis arm: arm = the quote of the override armed in this transaction on SB-748 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-748';
  c_wi       constant uuid := '1a5cda0a-190c-46d1-88db-83e6d04867b0';
  c_basis    constant text := 'arm';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl):.*public\.phb_wave_budget\(';
  c_objempty constant boolean := false;
  c_unfilled constant text := '7cf02c67617c1d0c023812f987916adb';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-748/C6', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
