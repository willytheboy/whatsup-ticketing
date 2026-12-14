-- Demo only: bring the six sample events back to upcoming dates.
-- Each sample event that is over (its end time, or six hours after the start without one, the app's rule)
-- moves forward by whole weeks, keeping its weekday and Beirut local time. Venues, stays and the pass are
-- not touched. Safe to re-run: events that are still ahead are left alone. Run in the SQL editor or with psql.
do $$
declare
  demo constant text[] := array['sunset-sessions-rooftop','batroun-waterfront-fest','cedars-night-hike','souk-el-akel-harvest','comedy-night-bil-lebnene','techno-cement-works'];
  e record;
  n int;
begin
  for e in
    select ev.id, coalesce(ev.ends_at, ev.starts_at + interval '6 hours') as over_at
    from events ev join tenants t on t.id = ev.tenant_id
    where t.slug = 'lb' and ev.kind = 'event' and ev.slug = any(demo)
      and coalesce(ev.ends_at, ev.starts_at + interval '6 hours') < now()
  loop
    n := ceil(extract(epoch from (now() - e.over_at)) / (7 * 86400))::int;
    update events set
      starts_at = ((starts_at at time zone 'Asia/Beirut') + make_interval(weeks => n)) at time zone 'Asia/Beirut',
      doors_at  = ((doors_at  at time zone 'Asia/Beirut') + make_interval(weeks => n)) at time zone 'Asia/Beirut',
      ends_at   = ((ends_at   at time zone 'Asia/Beirut') + make_interval(weeks => n)) at time zone 'Asia/Beirut'
    where id = e.id;
    update tiers set sale_starts = sale_starts + make_interval(weeks => n), sale_ends = sale_ends + make_interval(weeks => n) where event_id = e.id;
  end loop;
end $$;
