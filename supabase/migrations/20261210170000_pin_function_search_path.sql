-- Pin search_path on every function in schema public that the Supabase linter
-- flags as "function_search_path_mutable" (lint 0011).
--
-- Behaviour is unchanged: Supabase's effective default for anon/authenticated/
-- service_role/postgres is "$user", public, extensions, and no function in
-- public references objects in other schemas without qualification
-- (auth.*, storage.*, net.*, cron.* are always schema-qualified).
-- Functions owned by extensions (pg_depend deptype 'e', e.g. pg_net) are skipped.
-- Idempotent: functions that already have a search_path setting are skipped.
-- Uses ALTER ROUTINE because the query also matches procedures (prokind 'p'),
-- and ALTER FUNCTION fails on a procedure ("is not a function").
do $$
declare
  f record;
begin
  for f in
    select p.oid::regprocedure as sig
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.prokind in ('f', 'p')
      and not exists (
        select 1 from pg_depend d
        where d.objid = p.oid and d.deptype = 'e'
      )
      and not exists (
        select 1 from unnest(coalesce(p.proconfig, '{}'::text[])) c
        where c like 'search_path=%'
      )
  loop
    execute format('alter routine %s set search_path = public, extensions', f.sig);
  end loop;
end
$$;
