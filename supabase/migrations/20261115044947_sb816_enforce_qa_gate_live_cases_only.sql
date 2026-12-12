-- SB-816 migration: enforce_qa_gate ignores retired and archived test cases (option a)
-- Author: Supabase Platform Engineer (cf702c67), wave 1 of 2026-W46-AUTO, built 2026-11-14. Applied on Jason's words 2026-11-14 23:46 ET.
-- Pre-check: md5(pg_get_functiondef) must be e11bccf97650101f9dfcc84b7a3f5bbb; post-check: fe11768393045be034066d504451f7ee. Either mismatch raises and nothing changes.
do $sb816$
declare
  v_quote   text := 'apply SB-816, SB-513, SB-838, SB-743, SB-786 and SB-783 | Apply all six now';
  v_said_at text := '2026-11-14T23:46:00-05:00';
  v_md5     text;
begin
  select md5(pg_get_functiondef('public.enforce_qa_gate()'::regprocedure)) into v_md5;
  if v_md5 is distinct from 'e11bccf97650101f9dfcc84b7a3f5bbb' then
    raise exception 'SB-816: enforce_qa_gate is not the expected build (md5 %, expected e11bccf97650101f9dfcc84b7a3f5bbb). Nothing was changed.', v_md5;
  end if;

  perform public.ddl_arm_override('d1aedfb7-b5dd-4ce9-b565-60d02d45398b'::uuid, v_quote, v_said_at::timestamptz);

CREATE OR REPLACE FUNCTION public.enforce_qa_gate()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
DECLARE
  test_count int;
  fail_count int;
  unrun_count int;
  blocked_count int;
  pass_count int;
  retired_count int;
  exempt_types text[] := ARRAY['epic', 'chore', 'spike', 'requirement'];
  is_design boolean := false;
  is_exempt boolean := false;
  project_domain text;
  engineering_domains text[] := ARRAY['products', 'operations', 'prediction-markets'];
BEGIN
  -- Moving OUT of done: clear qa_status
  IF TG_OP = 'UPDATE' AND OLD.status = 'done' AND NEW.status != 'done' THEN
    NEW.qa_status := NULL;
    RETURN NEW;
  END IF;

  -- Moving INTO done
  IF NEW.status = 'done' AND (TG_OP = 'INSERT' OR OLD.status IS NULL OR OLD.status != 'done') THEN

    -- Coverage is measured FIRST (SB-368): exemption reasons set a flag rather
    -- than returning early, so a ticket that IS verified reports 'tested'
    -- instead of hiding behind 'exempt'.
    --
    -- SB-370: 'blocked' is counted separately and is NOT treated as coverage.
    -- test_cases_last_result_check permits pass | fail | blocked, and blocked
    -- means the case could not be executed -- the environment was missing, the
    -- source was unreachable, a precondition could not be met. That is the
    -- absence of evidence. Counting only 'fail' and NULL as problems let an
    -- item whose entire coverage was blocked come out the far end stamped
    -- 'tested', which read exactly like a clean pass.
    SELECT count(*),
           count(*) FILTER (WHERE last_result = 'fail'),
           count(*) FILTER (WHERE last_result IS NULL),
           count(*) FILTER (WHERE last_result = 'blocked'),
           count(*) FILTER (WHERE last_result = 'pass')
      INTO test_count, fail_count, unrun_count, blocked_count, pass_count
      FROM test_cases
     WHERE work_item_id = NEW.id
       -- SB-816 (option a): a retired or archived case is history, not live
       -- coverage, so it neither blocks the close nor counts as evidence.
       -- Same rule as enforce_l4_acceptance_gate (status is distinct from
       -- 'retired' and not coalesce(archived, false)).
       AND status IS DISTINCT FROM 'retired'
       AND NOT COALESCE(archived, false);

    -- SB-816: counted only to name them in the no-live-cases message.
    SELECT count(*) INTO retired_count
      FROM test_cases
     WHERE work_item_id = NEW.id
       AND (status = 'retired' OR COALESCE(archived, false));

    SELECT p.domain INTO project_domain FROM projects p WHERE p.id = NEW.project_id;

    IF project_domain IS NULL OR NOT (project_domain = ANY(engineering_domains)) THEN
      is_exempt := true;
    END IF;

    IF NEW.type = ANY(exempt_types) THEN
      is_exempt := true;
    END IF;

    IF (NEW.meta->>'qa_gate_exempt')::boolean = true THEN
      is_exempt := true;
    END IF;

    -- SB-369: ANCHORED TO THE TITLE PREFIX.
    -- Previously this matched a design word ANYWHERE in the title, so any
    -- ticket that merely mentioned design was exempted from QA. 16 done
    -- tickets were exempted by that rule and 12 of them carried no test cases
    -- at all -- including SB-122, shipped PWA front-end code exempted because
    -- its title ended "touch-optimized layout".
    -- A design deliverable announces itself at the START of the title
    -- ("DESIGN: ...", "DESIGN REVIEW: ...", "Design the X schema"). A mention
    -- further in is describing context, not declaring the deliverable.
    IF NEW.title ~* '^\s*(design|mockup|wireframe|prototype|layout|visual)\M'
       OR NEW.title ~* '^\s*IA\M' THEN
      is_design := true;
    END IF;
    -- The explicit declaration path is unchanged and remains position-free:
    -- meta.deliverable is authored deliberately, so it cannot be tripped by
    -- incidental prose the way a title match can.
    IF NOT is_design AND NEW.meta ? 'deliverable' THEN
      IF NEW.meta->>'deliverable' ~* '(mockup|design|wireframe|prototype|diagram|layout)' THEN
        is_design := true;
      END IF;
    END IF;
    IF is_design THEN
      is_exempt := true;
    END IF;

    -- An exempt ticket is never BLOCKED, but its coverage is still described
    -- honestly: fully passing says 'tested', partly-blocked says 'partial'
    -- rather than disappearing back into 'exempt'.
    IF is_exempt THEN
      IF test_count > 0 AND fail_count = 0 AND unrun_count = 0 AND blocked_count = 0 THEN
        NEW.qa_status := 'tested';
      ELSIF pass_count > 0 AND fail_count = 0 AND unrun_count = 0 THEN
        NEW.qa_status := 'partial';
      ELSE
        NEW.qa_status := 'exempt';
      END IF;
      RETURN NEW;
    END IF;

    -- Not exempt: the gate applies in full.
    IF test_count = 0 THEN
      NEW.qa_status := 'untested';
      IF retired_count > 0 THEN
        RAISE EXCEPTION
          'QA required: ticket % has no live test cases (% retired or archived case(s) are ignored, SB-816). '
          'Draft and execute a live test case, or set meta.qa_gate_exempt = true to bypass this gate.',
          COALESCE(NEW.ticket_code, NEW.id::text), retired_count;
      END IF;
      RAISE EXCEPTION
        'QA required: ticket % cannot move to done with no test cases. '
        'Draft and execute test cases first, or set meta.qa_gate_exempt = true to bypass this gate.',
        COALESCE(NEW.ticket_code, NEW.id::text);
    END IF;

    IF fail_count > 0 THEN
      NEW.qa_status := 'defect-found';
      RAISE EXCEPTION
        'QA failed: ticket % cannot move to done with % failing test case(s). '
        'Fix the defect and re-run, or set meta.qa_gate_exempt = true to bypass this gate.',
        COALESCE(NEW.ticket_code, NEW.id::text), fail_count;
    END IF;

    IF unrun_count > 0 THEN
      NEW.qa_status := 'untested';
      RAISE EXCEPTION
        'QA incomplete: ticket % has % test case(s) that have not been executed. '
        'Execute them, or set meta.qa_gate_exempt = true to bypass this gate.',
        COALESCE(NEW.ticket_code, NEW.id::text), unrun_count;
    END IF;

    -- SB-370: blocked coverage.
    IF blocked_count > 0 THEN
      -- Nothing passed. Evidentially this is indistinguishable from having no
      -- test cases at all, and that case already raises, so this one does too.
      IF pass_count = 0 THEN
        NEW.qa_status := 'untested';
        RAISE EXCEPTION
          'QA blocked: ticket % has % test case(s) and every one of them is blocked, none passing. '
          'A blocked case records that the test could not be run, which is the absence of evidence, not a pass. '
          'Unblock and execute at least one case, or set meta.qa_gate_exempt = true to bypass this gate.',
          COALESCE(NEW.ticket_code, NEW.id::text), blocked_count;
      END IF;

      -- Some coverage passed and some could not be executed. That is not a
      -- failure and should not stop the close, but it is not full verification
      -- either -- so the ticket carries 'partial' and the gap stays visible on
      -- the board instead of being rounded up to 'tested'.
      NEW.qa_status := 'partial';
      RETURN NEW;
    END IF;

    NEW.qa_status := 'tested';
  END IF;

  RETURN NEW;
END;
$function$;

  select md5(pg_get_functiondef('public.enforce_qa_gate()'::regprocedure)) into v_md5;
  if v_md5 is distinct from 'fe11768393045be034066d504451f7ee' then
    raise exception 'SB-816: post-check failed (md5 %, expected fe11768393045be034066d504451f7ee). Rolled back.', v_md5;
  end if;
  raise notice 'SB-816 migration applied: enforce_qa_gate md5 %', v_md5;
end
$sb816$;;
