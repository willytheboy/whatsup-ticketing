-- Lock down SECURITY DEFINER functions that anyone could call through /rest/v1/rpc.
--
-- Found in the 10 Dec 2026 security check: about 25 functions ran with owner rights and had
-- no check on the caller, so a visitor with the public anon key could mark a reserved order
-- paid (settle_reservation), send signed webhooks to organisers (dispatch_webhook), trigger
-- WhatsApp sends (queue_weekly_digest, queue_reminders, drain_messages) and run payout,
-- settlement and reconciliation jobs.
--
-- Callers checked before this change:
--   * pg_cron jobs run as postgres (the owner), so revoking from API roles does not affect them.
--   * Edge functions (create-order, scan, wallet) call through the service role.
--   * Triggers and other SECURITY DEFINER functions call these as the owner.
--   * The browser only calls generate_settlements, reconcile_batch (admin pages),
--     notify_waitlist and tier_pace (organiser pages), always signed in.

-- 1. Internal and scheduled functions: service role and owner only.
do $$
declare f record;
begin
  for f in
    select p.oid::regprocedure as sig
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname in (
        'settle_reservation', 'dispatch_webhook', 'drain_messages', 'queue_weekly_digest',
        'queue_reminders', 'generate_payouts', 'request_payout', 'expire_holds',
        'promoter_tier_refresh', 'put_build_artifact', 'held_access', 'pass_covers',
        'lock_ticket_if_abused', 'rules_for_event')
  loop
    execute format('revoke execute on function %s from public, anon, authenticated', f.sig);
    execute format('grant execute on function %s to service_role', f.sig);
  end loop;
end $$;

-- 2. Functions signed-in staff call from the app: no anonymous calls.
do $$
declare f record;
begin
  for f in
    select p.oid::regprocedure as sig
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname in ('generate_settlements', 'reconcile_batch', 'notify_waitlist', 'tier_pace')
  loop
    execute format('revoke execute on function %s from public, anon', f.sig);
    execute format('grant execute on function %s to authenticated, service_role', f.sig);
  end loop;
end $$;

-- 3. Add a caller check to the two admin jobs. The check is inserted right after the
--    function's first BEGIN so the rest of each body stays exactly as it was. Calls from
--    pg_cron (postgres) and the service role carry no anon/authenticated role and pass.
create or replace function pg_temp.add_caller_check(p_fn regprocedure, p_check text)
returns void language plpgsql as $$
declare
  d text := pg_get_functiondef(p_fn);
  marker text := 'AS $function$';
  pos int := position(marker in d);
  head text;
  body text;
  patched text;
begin
  if position('caller-check' in d) > 0 then return; end if;  -- already applied
  if pos = 0 then raise exception 'unexpected definition for %', p_fn; end if;
  head := left(d, pos + length(marker) - 1);
  body := substr(d, pos + length(marker));
  patched := regexp_replace(body, '\mbegin\M', E'BEGIN\n  -- caller-check\n  ' || p_check || E'\n', 'i');
  if patched = body then raise exception 'no BEGIN found in %', p_fn; end if;
  execute head || patched;
end $$;

select pg_temp.add_caller_check('public.generate_settlements(date, date)'::regprocedure,
  $c$if coalesce(auth.role(), '') in ('anon', 'authenticated') and not exists (select 1 from memberships m where m.user_id = auth.uid() and m.role in ('country_admin', 'super_admin')) then raise exception 'admin only' using errcode = '42501'; end if;$c$);

select pg_temp.add_caller_check('public.reconcile_batch(uuid)'::regprocedure,
  $c$if coalesce(auth.role(), '') in ('anon', 'authenticated') and not exists (select 1 from provider_batches pb where pb.id = p_batch and is_tenant_admin(pb.tenant_id)) then raise exception 'admin only' using errcode = '42501'; end if;$c$);

-- 4. v_streams stays a definer view on purpose (it hides stream_key and ingest_url), but it
--    returned playback_url for paid and ticket-holder streams too, so anyone could skip the
--    pass. Only show the URL to people who can access the stream or manage it.
create or replace view public.v_streams as
select
  s.id, s.tenant_id, s.venue_id, s.partner_id, s.event_id, s.slug, s.title, s.title_ar,
  s.kind, s.source,
  case
    when s.access::text = 'public' or public.can_access_stream(s.id) or public.org_can_manage_stream(s.id)
    then s.playback_url
  end as playback_url,
  s.access, s.pass_price, s.status, s.cover_url, s.description, s.listeners,
  s.started_at, s.ended_at, s.created_at
from public.streams s;
