select set_config('application_name', 'attended:SB-491', true);
-- SB-491 (Jason approved 2026-12-02 "SB-491 drop policy", governance_audit 91b432c8; apply words "go SB-491"). Applied on TEST first, verified.
select public.ddl_arm_override('9e7072f9-876f-46a5-b440-6ed236b45f29'::uuid, 'go SB-491', now());
-- The log is written only by the retention job (service_role). users_insert_own was out-of-band drift (no migration created it)
-- and let any authenticated user insert rows into the deletion audit log.
drop policy if exists users_insert_own on public.lce_deletion_log;;
