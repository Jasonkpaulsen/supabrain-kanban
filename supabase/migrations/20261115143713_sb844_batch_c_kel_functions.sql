-- SB-844 batch C (KEL cleanup), applied on Jason's words 2026-11-15 09:36 ET: "approval (B) for the PE daily bundle, SB-844 batches B and C, and SB-795."
-- C2: qa_shiftleft_sweep drops 'prediction-markets'. D1: drop orphan protect_sentinel_columns() (its table and trigger are gone).
-- C1 (enforce_qa_gate) is deliberately held until SB-816's production test case (pins md5 fe117683) has been run by QA.
do $sb844c$
declare d text; d2 text;
begin
  perform public.ddl_arm_override('b03d90cd-cfe6-48e2-9e8f-0c973be85d82'::uuid,
    'approval (B) for the PE daily bundle, SB-844 batches B and C, and SB-795.', '2026-11-15T09:36:00-05:00'::timestamptz);

  select pg_get_functiondef('public.qa_shiftleft_sweep()'::regprocedure) into d;
  if md5(d) <> '68ddd9c99f48d0569f3d4cd4e432d7ba' then raise exception 'C2: qa_shiftleft_sweep md5 changed (%)', md5(d); end if;
  d2 := replace(d, '(''products'',''operations'',''prediction-markets'')', '(''products'',''operations'')');
  if d2 = d or d2 ~ 'prediction-markets' then raise exception 'C2: literal not found exactly once'; end if;
  execute d2;

  if md5(pg_get_functiondef('public.protect_sentinel_columns()'::regprocedure)) <> 'f22a9acf82c0343619253449cddd95ce' then
    raise exception 'D1: protect_sentinel_columns md5 changed'; end if;
  if exists (select 1 from pg_trigger where tgfoid = 'public.protect_sentinel_columns()'::regprocedure) then
    raise exception 'D1: function is attached to a trigger'; end if;
  execute 'drop function public.protect_sentinel_columns()';

  if (select prosrc from pg_proc where oid = 'public.qa_shiftleft_sweep()'::regprocedure) ~ 'prediction-markets'
     or to_regprocedure('public.protect_sentinel_columns()') is not null then
    raise exception 'SB-844 C post-check failed';
  end if;
end $sb844c$;;
