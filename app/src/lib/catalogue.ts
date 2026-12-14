import { allInKind, money, railKey, type OfferKind, CATEGORY_ALIASES } from "./config";
import { t, type Lang } from "./i18n";

/* One object, seven offers (brief §4.3): a Listing (events row) sells tiers of a kind, VIP tables and deals. */
export type Tier = {
  id: string; name: string; name_ar: string | null; face_price: number; capacity: number; sold: number; held: number;
  kind: OfferKind; member_free: boolean; plan_months: number | null; per_order_limit: number; note: string | null; sort: number;
  /** v6 access first: an entry offer admits people; a service is consumed inside and needs an entrance (unless requires_access is off) */
  role?: "access" | "service"; admits?: number; requires_access?: boolean; per?: "order" | "person";
};
export type Table = { id: string; name: string; name_ar: string | null; seats: number; min_spend: number; deposit: number; reserved_by_order: string | null; includes_entry?: boolean; packages?: { id: string; name: string; name_ar?: string; price: number; desc?: string }[] };
export type AddonOption = { id: string; name: string; name_ar?: string | null; price: number; per: "order" | "ticket"; max?: number; requires_access?: boolean };
/** Entry or service — legacy rows without a role: items are services, everything else is an entry. */
export const roleOf = (x: { role?: "access" | "service"; kind: OfferKind }): "access" | "service" => x.role ?? (x.kind === "item" ? "service" : "access");
export const isAccess = (x: { role?: "access" | "service"; kind: OfferKind }) => roleOf(x) === "access";
export type Deal = { id: string; name: string; name_ar?: string; member_only?: boolean };
export type Venue = { id?: string; name: string; name_ar: string | null; city: string; city_ar: string | null; address?: string | null; address_ar?: string | null; lat?: number | null; lng?: number | null };
export type Listing = {
  id: string; slug: string; title: string; title_ar: string | null; description?: string | null; description_ar?: string | null;
  category: string; kind: "event" | "venue" | "stay" | "pass"; starts_at: string; ends_at?: string | null; doors_at?: string | null; status: string;
  featured_until: string | null; cover_url: string | null; credit?: string | null;
  /** Link-out listings (v0.9.2): an event WhatsUp lists but does not sell. No tiers; the organiser's own ticket page and its lowest price. */
  ticket_url?: string | null; price_from?: number | null; deals: Deal[]; addon_options?: AddonOption[]; pinned?: string | null; pinned_ar?: string | null;
  venues: Venue | null; organisers?: { id: string; name: string; name_ar: string | null; plan?: string } | null;
  tiers: Tier[]; tables_vip?: Table[];
};

export const LIST_SELECT =
  "id,slug,title,title_ar,category,kind,starts_at,ends_at,doors_at,status,featured_until,cover_url,credit,ticket_url,price_from,deals,addon_options,pinned,pinned_ar,venues(id,name,name_ar,city,city_ar,address,address_ar,lat,lng),tiers(id,name,name_ar,face_price,capacity,sold,held,kind,member_free,plan_months,per_order_limit,note,sort,role,admits,requires_access,per),tables_vip(id,name,name_ar,seats,min_spend,deposit,reserved_by_order,includes_entry,packages)";

/** An event is over when it ends, or six hours after it starts when it has no end time (the wallet and create-order use the same rule).
    Venues, stays and passes run on their own sale dates. */
export const eventEnd = (e: { starts_at: string; ends_at?: string | null }) => (e.ends_at ? new Date(e.ends_at).getTime() : new Date(e.starts_at).getTime() + 6 * 3600e3);
export const isOver = (l: { kind: string; status?: string; starts_at: string; ends_at?: string | null }, now = Date.now()) =>
  l.status === "ended" || (l.kind === "event" && eventEnd(l) < now);

/** PostgREST filter for what the public sees: venues, stays and passes, events that start from yesterday on,
    and multi-night runs (a play, a festival, a Christmas village) until their last night. */
export const upcomingOr = (now = Date.now()) =>
  `kind.neq.event,starts_at.gte.${new Date(now - 864e5).toISOString()},ends_at.gte.${new Date(now).toISOString()}`;

/** Link-out listing: sold on the organiser's own ticket page, never through WhatsUp checkout. Only https links count. */
export const externalUrl = (l: { ticket_url?: string | null; tiers?: unknown[] }) =>
  l.ticket_url && /^https:\/\//i.test(l.ticket_url) && !(l.tiers ?? []).length ? l.ticket_url : null;
export const ticketHost = (url: string) => { try { return new URL(url).hostname.replace(/^www\./, ""); } catch { return ""; } };

export const isFeatured = (l: Listing, now = new Date()) => !!l.featured_until && new Date(l.featured_until) > now;
export const left = (x: Tier) => Math.max(0, x.capacity - x.sold - x.held);
export const openTables = (l: Listing) => (l.tables_vip ?? []).filter((x) => !x.reserved_by_order);

/** The offer type shown on the card badge: the first sellable thing. */
export function badgeKind(l: Listing): OfferKind {
  if (l.kind === "pass") return "pass";
  // the badge and the "from" price come from entry offers — a towel kit is never the price of a beach day
  const entries = [...l.tiers].filter(isAccess).sort((a, b) => a.sort - b.sort);
  const tiers = entries.length ? entries : [...l.tiers].sort((a, b) => a.sort - b.sort);
  if (l.kind === "venue" && openTables(l).length && !tiers.some((x) => x.kind === "daypass")) return "table";
  return tiers[0]?.kind ?? (openTables(l).length ? "table" : l.deals?.length ? "deal" : "ticket");
}

/** Lowest all-in price line for a card: "From $26", "$89 / month", "$95 / night", "Free", "Book". */
export function lowest(l: Listing, lang: Lang): string {
  if (externalUrl(l)) {
    if (l.price_from == null) return t(lang, "ticketsOnline");
    return Number(l.price_from) === 0 ? t(lang, "free") : `${t(lang, "from")} ${money(Number(l.price_from))}`;
  }
  const primary = badgeKind(l);
  const entries = l.tiers.filter(isAccess);
  const avail = (entries.length ? entries : l.tiers).filter((x) => left(x) > 0 || x.kind === "pass");
  if (primary === "table") return t(lang, "book");
  const tiers = avail.some((x) => x.kind === primary) ? avail.filter((x) => x.kind === primary) : avail;
  if (!tiers.length) {
    if (openTables(l).length) return t(lang, "book");
    return l.tiers.length ? t(lang, "soldOut") : t(lang, "free");
  }
  const priced = tiers.map((x) => ({ x, p: allInKind(x.kind, Number(x.face_price)) }));
  const m = priced.reduce((a, b) => (b.p < a.p ? b : a));
  if (m.p === 0) return m.x.kind === "stay" ? t(lang, "book") : t(lang, "free");
  if (m.x.kind === "pass") return `${money(m.p)} ${t(lang, "perMonth")}`;
  if (m.x.kind === "stay") return `${money(m.p)} ${t(lang, "perNight")}`;
  return `${t(lang, "from")} ${money(m.p)}`;
}

/** Live venue meter: share of capacity sold across tickets / day passes (brief §5.3). Null when nothing to measure. */
export function fill(l: Listing): number | null {
  const o = l.tiers.filter((x) => ["ticket", "daypass"].includes(x.kind) && x.capacity > 0 && x.capacity < 5000);
  if (!o.length) return null;
  const cap = o.reduce((a, x) => a + x.capacity, 0);
  const sold = o.reduce((a, x) => a + x.sold + x.held, 0);
  return Math.min(100, Math.round((sold / cap) * 100));
}
export const meterTone = (p: number) => (p > 85 ? "var(--red)" : p > 55 ? "var(--amber)" : "var(--g2)");
export const meterWord = (p: number, lang: Lang) => t(lang, p > 85 ? "packed" : p > 55 ? "busy" : "quiet");

/** Rail filter (brief §4.2): Deals and Passes are cross-cuts. */
export function inRail(l: Listing, key: string): boolean {
  if (key === "all") return true;
  if (key === "Deals") return (l.deals ?? []).length > 0;
  if (key === "Passes") return l.kind === "pass" || l.tiers.some((x) => x.kind === "pass");
  if (key === "Stay") return l.kind === "stay" || l.tiers.some((x) => x.kind === "stay");
  return (CATEGORY_ALIASES[key] ?? [key]).includes(l.category) || railKey(l.category) === key;
}

export const kindLabel = (k: OfferKind, lang: Lang) => t(lang, k);
export const priceLabel = money;
