-- v7 link-out listings: events WhatsUp lists but does not sell. Such a listing has no tiers; it carries the
-- organiser's own ticket page and the lowest price shown there. Only https links are accepted, so a listing can
-- never carry a script URL (organisers can edit their own events).
alter table events add column if not exists ticket_url text;
alter table events add column if not exists price_from numeric(10,2);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'events_ticket_url_https') then
    alter table events add constraint events_ticket_url_https check (ticket_url is null or ticket_url ~* '^https://[^[:space:]]+$');
  end if;
  if not exists (select 1 from pg_constraint where conname = 'events_price_from_nonneg') then
    alter table events add constraint events_price_from_nonneg check (price_from is null or price_from >= 0);
  end if;
end $$;
