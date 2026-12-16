# What's Up Lebanon: developer documentation

*App version 0.9.2 · written 16 December 2026 · repository `willytheboy/whatsup-ticketing`, branch `main`*

This document is the starting point for a developer joining the project. It covers what the app is, where it runs, how the code is laid out, how data and money move, how to run, deploy and change it, and what is still open. No secrets or passwords appear here. Where a value is a secret, the document names the setting, not its content.

---

## 0. Links

| What | Link |
|---|---|
| **Consumer app (live)** | https://whatsup-ticketing.vercel.app · also https://whatsup-ticketing-app.vercel.app |
| **Back office (live)** | https://whatsup-backoffice.vercel.app · also https://whatsup-backoffice-app.vercel.app (the root URL redirects to `/admin`) |
| **Organiser tools** | https://whatsup-ticketing.vercel.app/org (needs an organiser membership) |
| **Public API base** | https://whatsup-ticketing-app.vercel.app/api/v1 |
| **Source code** | https://github.com/willytheboy/whatsup-ticketing |
| **Vercel project: consumer app** | https://vercel.com/wabunassar-gmailcoms-projects/whatsup-ticketing |
| **Vercel project: back office** | https://vercel.com/wabunassar-gmailcoms-projects/whatsup-backoffice |
| **Supabase project dashboard** | https://supabase.com/dashboard/project/xhwmgnhspyaqsgggvujo |
| **Supabase API URL** | https://xhwmgnhspyaqsgggvujo.supabase.co |
| **Edge functions base URL** | https://xhwmgnhspyaqsgggvujo.supabase.co/functions/v1/ |
| **WhatsApp webhook (for the Meta app)** | https://xhwmgnhspyaqsgggvujo.supabase.co/functions/v1/wa-inbound |
| **Payment webhook (for providers)** | https://xhwmgnhspyaqsgggvujo.supabase.co/functions/v1/payment-webhook?provider=<stripe\|areeba\|whish> |

Documents in the repository:

| Document | Link | Contents |
|---|---|---|
| README | https://github.com/willytheboy/whatsup-ticketing/blob/main/README.md | Product summary, money model in short |
| Architecture | https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/ARCHITECTURE.md | Runtime, roles, key tables, the main flows |
| Deployment | https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/DEPLOYMENT.md | Vercel, Supabase, secrets, going live |
| Public API | https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/API.md | `/api/v1` endpoints and signed webhooks |
| Design system | https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/DESIGN.md | Tokens, components, themes, rebrand checklist |
| Upgrade strategy | https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/UPGRADE-STRATEGY.md | Monetisation ladder (fees, plans, promotions) |
| WhatsApp templates | https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/WHATSAPP-TEMPLATES.md | Message templates to register with Meta |
| Second country | https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/SECOND-COUNTRY.md | Go-live runbook for another tenant |
| Founding venues | https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/FOUNDING-VENUES.md | Partner onboarding offer |
| Review, Dec 2026 | https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/REVIEW-2026-12.md | Full-app review, defects, AI-agent plan, roadmap |
| Project tracker | https://github.com/willytheboy/whatsup-ticketing/blob/main/claude/project-tracker.md | Working log: decisions, versions, open actions |
| Database layer | https://github.com/willytheboy/whatsup-ticketing/blob/main/supabase/README.md | Short note on migrations, functions and seeds (older; §7 to §9 below are current) |

---

## 1. What the product is

What's Up Lebanon grew out of the @whatsuplebanon community. It is a place to discover and book everything to do in a city:

- events, music, theatre and sport;
- dining with table bookings, beach clubs with day passes, and stays;
- deals, and passes or memberships.

Every price is shown **all-in**, fees included. Tickets arrive as QR codes in a web wallet and on WhatsApp. Buyers can pay by card, at the door in cash, or by OMT transfer. WhatsApp is also a sales channel: people message the business number, a concierge answers from the live catalogue and sends a one-tap checkout link.

One Next.js codebase serves three surfaces:

| Surface | Who uses it | Routes |
|---|---|---|
| Consumer app | Buyers | `/`, `/search`, `/e/[slug]`, `/checkout`, `/wallet`, `/ask`, `/vibe`, `/radio`… |
| Organiser tools | Venues and promoters | `/org/*` |
| Back office | The platform team | `/admin/*` |

The same build is deployed twice on Vercel. On the back-office host, the root URL redirects to `/admin`.

### State as of 16 Dec 2026

| Area | State |
|---|---|
| Catalogue | **39 live listings.** 35 are real Lebanon events (14 Dec 2026 to 14 Mar 2027) loaded as *link-out listings*: the app shows the official ticket site instead of its own checkout. 34 of them carry their official poster. The other 4 are demo venue listings with real offers. |
| Tenants | `lb` (WhatsUp Lebanon, live), plus `ae` (UAE) and `eg` (Egypt) as coming-soon tenants |
| Payments | **Sandbox.** Card and Whish settle instantly. Cash at the door and OMT create reservations. No card provider credentials are set yet. |
| WhatsApp | **Sandbox.** Messages are rendered and logged in `message_log` with status `sandbox`. The Meta Cloud API number is not connected yet. |
| AI | **Rules only.** `ANTHROPIC_API_KEY` is not set, so every AI screen answers from plain rules and templates. |
| Email sign-up | Works, but confirmation emails reach only Supabase team members until custom SMTP (for example Resend) is configured. |

---

## 2. Quick start

Prerequisites: Node 18.17 or later (Node 20+ recommended) and npm. For database work you also need the Supabase CLI.

```bash
git clone https://github.com/willytheboy/whatsup-ticketing.git
cd whatsup-ticketing/app
npm ci
cp .env.example .env.local     # optional: every value has a working default
npm run dev                    # http://localhost:3000
npm run typecheck              # tsc --noEmit
npm run build                  # the production build Vercel runs
```

With no environment variables, the app talks to the shared Supabase project using the public anon key. Row-level security protects the data, so this is safe.

- **Back-office role.** Set `NEXT_PUBLIC_APP_ROLE=backoffice` to run locally as the back office.
- **Theme preview.** Add `?theme=volt` (or `cedar`, `sunset`, `ultraviolet`) to any URL to preview a theme in your browser only. `?theme=tenant` clears the preview.
- **Language.** Use the language switch in Profile, or set the `lang` cookie to `ar`. Arabic renders right-to-left.

There is no automated test suite yet. Before every push the current practice is:

1. Run `npm run typecheck` and `npm run build`.
2. Run Playwright smoke scripts by hand against the local build or the live site, at phone width (360–390 px) in English and Arabic.

`scripts/load/k6-onsale.js` is a k6 load test for an on-sale rush.

---

## 3. Repository map

```
whatsup-ticketing/
├── app/                          Next.js 14 application (the only thing Vercel builds; rootDirectory = "app")
│   ├── src/app/                  App Router routes (pages, layouts, API routes)
│   │   ├── page.tsx              Home
│   │   ├── e/[slug]/             Listing page + OfferPicker (client)
│   │   ├── checkout/             Checkout, hosted-pay hand-off, return page
│   │   ├── org/                  Organiser tools
│   │   ├── admin/                Back office (_lib.ts and _ui.tsx are shared helpers)
│   │   ├── api/ai/route.ts       AI layer (concierge, vibe, kit, extract, ledger, copilot, statement, translate)
│   │   ├── api/v1/               Public API (X-Api-Key)
│   │   ├── api/listing/          A listing's offers as JSON (used by the concierge)
│   │   ├── api/me/export/        The signed-in user's data export
│   │   ├── layout.tsx            Root layout: language, direction, theme, tenant config, Shell, PWA
│   │   └── globals.css           The whole design system (tokens + components), about 420 lines
│   ├── src/components/           Shared UI (Shell, Cards, TicketCard, LoginForm, Chat, MapCard…)
│   ├── src/lib/                  Config, catalogue helpers, search, i18n, Supabase clients, tenant, wallet…
│   ├── src/middleware.ts         Hostname → role and tenant; theme preview cookie
│   ├── public/                   manifest.webmanifest, sw.js (service worker), icons, splash
│   ├── next.config.mjs           reactStrictMode, images.unoptimized, eslint ignored during builds
│   └── vercel.json               {"framework": "nextjs"}
├── supabase/
│   ├── migrations/               22 SQL migrations, applied in filename order
│   ├── functions/                8 Deno edge functions + _shared_lib.ts / _shared_providers.ts
│   ├── seed/                     demo.sql, demo_v2.sql, live_listings_2026_12.sql (+ _covers.sql), refresh_demo_dates.sql
│   └── sync-lib.sh               Copies the shared helpers into each function folder before deploy
├── docs/                         Architecture, deployment, API, design, review, runbooks
├── claude/project-tracker.md     Working log of the AI-assisted build (decisions, versions, open actions)
├── assets/                       Brand assets (mark, wordmark, bands, badges, icons)
└── scripts/load/k6-onsale.js     Load test
```

Code size: about 9,400 lines of TypeScript/TSX in `app/src` and about 2,500 lines of SQL across the migrations. Edge functions total about 1,200 lines.

---

## 4. Architecture

```text
 Browser / PWA ──► Vercel (Next.js 14, two projects, same build)
   │                 ├─ middleware.ts  host → role (ticketing | backoffice) and tenant (x-tenant)
   │                 ├─ server components read public data with the anon key
   │                 └─ /api/ai, /api/v1, /api/listing, /api/me/export
   │
   ├──────────────► Supabase (Postgres, eu-central-1)
   │                 ├─ PostgREST with row-level security (browser uses the anon key + user session)
   │                 ├─ SQL functions (RPC) for every privileged action
   │                 ├─ Realtime for chat rooms
   │                 ├─ Storage: covers (public posters), moments (private uploads)
   │                 └─ pg_cron: holds, settlements, reminders, digest, message drain, promoter tiers
   │
   └──────────────► Edge functions (Deno)
                     create-order · pay · payment-webhook · scan · wallet · notify · wa-otp-hook · wa-inbound
                          │
                          ├─ Payment providers (Stripe / Areeba / Whish), sandbox by default
                          ├─ Meta WhatsApp Cloud API (sandbox until a token is set)
                          ├─ Resend (email copies)
                          └─ Anthropic Messages API (AI, optional)
```

### 4.1 Two deployments, one build

`src/middleware.ts` runs on every request except `_next` and static files. It does three things:

1. **Role.** It reads `NEXT_PUBLIC_APP_ROLE`. When that is unset, it decides from the hostname: a host starting `whatsup-backoffice` is the back office. On the back office, `/` redirects to `/admin`.
2. **Tenant.** It maps the hostname to a tenant slug, first through `TENANT_HOSTS` (JSON `{"host":"slug"}`), then through a subdomain of `TENANT_BASE_HOST`. It sets the `x-tenant` request header and always strips a client-sent `x-tenant`. Server code reads the tenant with `getTenantSlug()` from `lib/tenant-server.ts`, falling back to `NEXT_PUBLIC_TENANT` (default `lb`).
3. **Theme preview.** `?theme=` sets or clears a `theme` cookie and redirects.

### 4.2 Rendering model

- **Server components** (Home, listing page, search) read public data with `sbServer()` from `lib/supabase-server.ts`, the anon key without a session. They read the signed-in user with `sbUser()`, which carries the auth cookies, is read-only and applies RLS as that user.
- **Client components** (checkout, wallet, org, admin) use the browser singleton in `lib/supabase-browser.ts` (`@supabase/ssr`). The session is stored in cookies.
- **Tenant configuration.** `lib/features-server.ts` (`getTenantConfig()`) loads it once per request. The root layout hands it to client components through `components/Config.tsx` (`useConfig()`).
- **Language and direction.** The `lang` cookie decides language. `<html lang dir>` is rendered by the server, and the `city` cookie scopes Home to a city.
- **Fonts and images.** The app uses only the system font stack, so it renders offline. Images are plain `<img>` tags (`images.unoptimized`).

### 4.3 Roles and access

`memberships.role` (enum `tenant_role`) is one of:

| Role | Access |
|---|---|
| `buyer` | Implicit for everyone |
| `organiser` | Their events, offers and finance |
| `door` | The scanner |
| `promoter` | Attribution links |
| `country_admin`, `super_admin` | The back office |

`is_tenant_admin()` gates back-office data in row-level security. Partner finance access also comes from `partner_members`. `lib/roles.ts` derives capability flags on the client. Hiding a screen on the client is only cosmetic: **row-level security and SQL functions are the real enforcement.**

---

## 5. Front end

### 5.1 Consumer routes

| Route | What it does |
|---|---|
| `/` | Home. The feed is the box office: facet band, city pill, category rail (All, tonight, weekend, categories), a featured card, a two-column grid, a pass promo and a "For you" rail. Lists only upcoming listings (`upcomingOr()`). |
| `/search` | Free text plus filter words in English and Arabic ("tonight", "this weekend", "السبت", "under $30", "free"), handled by `lib/search.ts`, with one-tap shortcuts. A run of nights (Christmas villages) matches every day it is on. The query stays in the URL. |
| `/e/[slug]` | Listing page: poster hero with credit link, description, live meter, map with directions, offers, sticky total bar, room and radio. Link-out listings show "Sold by <site> · Get tickets on <site>". Past listings show an "ended" card. |
| `/checkout` | Cart from the listing, sign-in if needed, promo code, payment method (cash is offered alongside card), all-in total. Errors such as `event_over` and `access_required` are explained. |
| `/checkout/pay` | Hands the buyer to the provider's hosted checkout (live mode) or settles the sandbox order |
| `/checkout/done` | Return page: waits for the webhook to issue tickets, then opens the first one |
| `/wallet` | Passes first, then upcoming, coupons and past (collapsed). QR codes rotate on the device every 2 minutes. Transfer, sell back and refund request. A calendar `.ics` file per ticket. |
| `/t/[code]` | One ticket, after checkout or from a link (the holder must be signed in) |
| `/claim/[code]` | A transferred ticket attaches to the signed-in account |
| `/saved` | Hearted listings |
| `/ask` | The AI concierge chat: city-scoped opening line, quick chips, action chips after each answer, cart pre-fill |
| `/vibe` | Mood → a generated track idea and a day → dinner → night plan from the catalogue |
| `/radio`, `/live/[slug]` | Venue stations (HLS, YouTube or a URL), paid stream passes, station room. `/live` is a legacy redirect. |
| `/room/[id]` | Realtime chat room for a listing or venue |
| `/story/[slug]` | A 9:16 Story card generated on the device (1080×1920 PNG) |
| `/moment` | Upload a photo to the private `moments` bucket for editors |
| `/squad/new`, `/squad/[id]` | Group buying: one link, everyone pays their own share |
| `/profile` | Name and WhatsApp line, referral card, settings, venue entry points, data export, sign out |
| `/login` | Email and password sign-in, sign-up and reset, or WhatsApp OTP. Redirects a signed-in visitor (except `?reset`). |
| `/tickets` | Legacy redirect to `/wallet` |

### 5.2 Organiser routes (`/org`)

| Route | What it does |
|---|---|
| `/org` | Dashboard: KPIs, 7-day chart, nudges, inventory with sell-through and forecast (`lib/forecast.ts`), payout waterfall, plan, station, AI copilot |
| `/org/new` | New listing. A poster or Instagram caption becomes a draft (AI `extract`), then the organiser adds as many offers as the venue sells. |
| `/org/e/[id]` | Full listing editor with tabs: offers (access first), tables, add-ons, pricing assistant (`tier_pace`, flash codes), status |
| `/org/kit/[id]` | Marketing kit: captions EN/AR, WhatsApp broadcast, hashtags, an A4 poster and a QR stand drawn on a canvas |
| `/org/promote/[id]` | Buy a Boost ($40), Story bundle ($120) or Takeover ($300) |
| `/org/plan` | Plans: Free, Pro ($49/month), Venue |
| `/org/promoters` | Promoter links (`?ref=CODE`), clicks, sales, commissions, tiers |
| `/org/codes` | Promo codes: percentage or fixed, per listing or venue-wide, with caps and a time window |
| `/org/insights` | Audience insights (Pro) and buyer CSV export |
| `/org/refunds` | Refund queue. Approving voids the tickets and frees the seats. |
| `/org/developers` | API keys for `/api/v1` and signed webhooks (`order.paid`, `ticket.scanned`) |
| `/org/door` | Door scanner: camera via `BarcodeDetector` with a jsQR fallback, paste, name lookup. Works offline with IndexedDB (`lib/door.ts`). |
| `/org/finance` | Partner ledger balance, statements, settlements (payout requests), invoices |

### 5.3 Back-office routes (`/admin`)

| Route | What it does |
|---|---|
| `/admin` | Dashboard with daily figures, plain-threshold anomaly flags and "ask the ledger" |
| `/admin/orders` | Orders with admin actions (`admin_order_action`) |
| `/admin/ledger` | Journals, account balances, reversal (`admin_reverse_journal`), adjustments |
| `/admin/partners`, `/admin/partners/[id]` | Partners, members, statements |
| `/admin/settlements` | Weekly settlements. Draft and send statements by WhatsApp or email through `notify`. |
| `/admin/invoices`, `/admin/invoices/[id]` | Invoices (printable) |
| `/admin/reconcile` | Import provider statements and match them to orders |
| `/admin/rules` | Revenue-share rules (percentage or fixed of each sale to a partner) |
| `/admin/reports`, `/admin/reports/board` | 30-day forecast. Monthly board pack (printable). |
| `/admin/promotions` | Promotion queue (Boost, Story, Takeover delivery) |
| `/admin/moments` | Moderation of photo submissions |
| `/admin/streams` | Venue streams and their credentials |
| `/admin/fraud` | Fraud and door signals (`v_fraud_signals`), ticket lock and release |
| `/admin/whatsapp` | WhatsApp concierge conversations, hand-off and release, and a "Try the concierge" box |
| `/admin/team` | Memberships and roles |
| `/admin/tenants` | Countries (tenants) and their fees and status |
| `/admin/settings` | **Tenant configuration**: theme, bottom tabs, about thirty feature switches, brand words |
| `/admin/errors` | Client errors reported by the PWA (`client_errors`) |
| `/admin/audit` | Audit log |

### 5.4 API routes in the Next.js app

| Route | Method | Auth | Purpose |
|---|---|---|---|
| `/api/ai` | POST | **none today** (see §14) | AI layer. The `mode` field selects the feature (§10). |
| `/api/listing?slug=` | GET | public | A live listing's offers, sorted |
| `/api/me/export` | GET | session | The user's data as a JSON download (`my_export()` RPC) |
| `/api/v1/events`, `/api/v1/events/[slug]` | GET | `X-Api-Key: wu_…` | The organiser's listings with offers and live counts |
| `/api/v1/orders?since=` | GET | `X-Api-Key` | Orders on the organiser's listings |

API keys are created at `/org/developers`, shown once and stored hashed (`api_keys.key_hash`). They resolve to an organiser scope through the `api_*` SQL functions. Full reference: https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/API.md

### 5.5 Library modules (`app/src/lib`)

| Module | Purpose |
|---|---|
| `config.ts` | Defaults for every environment value, the fee table (`FEES`), `allInKind()`, `organiserNet()`, money and LBP display, Beirut time formatting (`fmtDate`, `fmtRange`, `isRun`, `timeTbc`), the Home rail definition |
| `catalogue.ts` | Types (`Listing`, `Tier`, `Table`, `Venue`), `LIST_SELECT` (the one select string for listings), access-first helpers (`roleOf`, `isAccess`), `upcomingOr()`, `isOver()`, `eventEnd()`, link-out helpers (`externalUrl`, `ticketHost`), `lowest()` price label, fill meter |
| `search.ts` | `parseQuery()` for day, price and "free" words in EN/AR, `lowestPrice()`, `matches()` (runs match each day), `searchOrder()` |
| `i18n.ts` | All UI strings as `[English, Lebanese Arabic]` pairs, `t(lang, key)` |
| `lang.ts`, `lang-server.ts` | `useLang()`, `useT()`, the language switch, the `lang` and `city` cookies |
| `features.ts`, `features-server.ts` | Tenant config types: themes, tabs, the `FEATURES` switch list, brand. Server loader with defaults. |
| `themes.ts` | Browser-chrome colour per theme |
| `tenant-server.ts` | `getTenantSlug()` from `x-tenant` |
| `supabase-browser.ts`, `supabase-server.ts` | Supabase clients (browser singleton; server anon `sbServer()`; server user session `sbUser()`) |
| `roles.ts`, `org.ts` | The signed-in user's roles and capability flags. The user's organiser account and plan. |
| `wallet.ts`, `walletSelect.ts` | Rotating QR minting on the device (WU2), `.ics` calendar files, ticket images, wallet column list |
| `door.ts` | IndexedDB manifest and offline scan queue for the door |
| `forecast.ts` | Sales-pace forecast, nudges, pricing-assistant suggestions |
| `synth.ts` | A small Web Audio loop for the Vibe "track" |

### 5.6 Components (`app/src/components`)

| Component | Purpose |
|---|---|
| `Shell` | Bottom tab bar (up to six tabs, chosen per tenant), nav counter for `BackLink` |
| `TopBar`, `BackLink` | Section header; back arrow that returns to the previous in-app page |
| `Cards` | Listing cards (photo or brand colour, date line with ranges, price) |
| `TicketCard` | Wallet ticket: entry vs service, QR, states, past handling, "No longer listed" |
| `LoginForm` | Sign-in, sign-up, reset and recovery, WhatsApp OTP, `returnTo` |
| `Chat` | Realtime room with translation of Arabic lines |
| `CalendarSheet` | Check-in/check-out picker for stays |
| `MapCard` | OpenStreetMap tile, pin, address, Directions |
| `Player` | HLS (hls.js), YouTube or media URL player |
| `CityPill`, `Band`, `Logo`, `Icons`, `PassPromo`, `Toast` | Brand and small UI |
| `Config` | Tenant config provider |
| `Pwa` | Registers the service worker and reports client errors to `client_errors` |

### 5.7 Design system, themes and switches

- **Styles.** Everything lives in `app/src/app/globals.css` (tokens and component classes). No UI library and no CSS framework are used. The design brief is in https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/DESIGN.md
- **Themes.** There are four: Cedar (default), Volt, Sunset Beirut and Ultraviolet. Each is a `data-theme` attribute on `<html>` mapped to tokens.
- **Switches are data, not code.** `/admin/settings` writes `tenants.config` (`theme`, `tabs`, `features`) and `tenants.brand`. To hide a surface such as squads, streams, moments, refund protection or Vibe, turn it off there. No deploy is needed. Every switch has a default, so an empty config behaves like v0.6.
- **Phone layout.** The page is locked to the device width: no zoom, no sideways pan (v0.8.1). Inputs are 16 px on touch devices. Horizontal scrolling is allowed only inside rails and tables.

### 5.8 Adding UI text

1. Add a key to `D` in `lib/i18n.ts` as `key: ["English", "Lebanese Arabic"]`. Keys must be unique: a duplicate key silently overrides the earlier one.
2. Use it on the client with `const t = useT(); t("key")`, or on the server with `t(getLang(), "key")`.
3. Check both languages at 360 px. Arabic is right-to-left.

---

## 6. Data model

The live database has 47 tables, 21 views and 94 functions in schema `public`. All tables carry `tenant_id` where it applies. Row-level security is on everywhere.

### 6.1 Main tables and their key columns

| Table | Key columns | Notes |
|---|---|---|
| `tenants` | `slug`, `name`, `brand`, `config`, `languages`, `base_currency`, `fx_rate`, `buyer_fee_pct`, `buyer_fee_fixed`, `organiser_fee_pct`, `processing_pct`, `payment_methods`, `checkout_hold_minutes`, `cash_hold_hours_before_doors`, `live`, `country` | One row per country |
| `organisers` | `name`, `plan` (free/pro/venue), `plan_until`, `whatsapp`, `verified`, payout fields | Venues and promoters that list |
| `venues` | `name`/`name_ar`, `city`/`city_ar`, `address`, `lat`, `lng` | |
| `events` | `slug`, `kind` (event, venue, stay, pass), `title`/`title_ar`, `description`/`_ar`, `category`, `starts_at`, `ends_at`, `doors_at`, `status`, `cover_url`, `credit`, `deals`, `pinned`, `featured_until`, `addon_options`, `pass_venue_ids`, `refund_policy`, **`ticket_url`**, **`price_from`** | A *listing*. `ticket_url` must be https (check constraint). |
| `tiers` | `name`/`name_ar`, `kind` (ticket, daypass, item, stay, pass), `face_price`, `capacity`, `sold`, `held`, `per_order_limit`, `sale_starts/ends`, `member_free`, `plan_months`, **`role`** (access/service), **`admits`**, **`requires_access`**, **`per`** (order/person), `sort` | An *offer* |
| `tables_vip` | `name`, `seats`, `min_spend`, `deposit`, `packages`, `includes_entry`, `reserved_by_order` | Bookable tables |
| `orders` | `status`, `payment_method`, `payment_ref`, `face_total`, `buyer_fee`, `discount`, `table_deposit`, `credit_used`, `total`, `organiser_fee`, `processing_fee`, `fee_snapshot`, `promo_code`, `promoter_code`, `referral_code`, `hold_expires_at`, `paid_at`, `addons`, `refund_status`, `meta` | Money stays in `numeric`, rounded to cents |
| `order_lines` | `tier_id` or `table_id`, `qty`, `unit_face`, `unit_fee` | |
| `tickets` | `code`, `token` (WU1), `rot_key` (WU2), `state`, `holder_id`, `valid_until`, `transferred_from`, `claim_code`, `recipient`, `resale_listed_at`, `sold_back_at`, `scanned_at` | One per admitted unit or service |
| `scans` | `ticket_id`, `result`, `device_id`, `scanned_by`, `synced_at` | Door log, including offline sync |
| `memberships` | `tenant_id`, `user_id`, `role`, `organiser_id` | Roles |
| `profiles` | `name`, `phone`, `email`, `lang`, `currency`, `referral_code`, `referred_by`, `credit` | Created by `handle_new_user` on sign-up |
| `partners`, `partner_members` | `kind` (platform, organiser, venue, promoter, media, service_provider), payout details | Ledger counterparties |
| `accounts`, `journals`, `journal_lines` | `journals.kind`, `stream`, `ref_type/ref_id`, `reversal_of`. `journal_lines.debit/credit`, `account_id`, `partner_id`. | **Append-only** double-entry ledger |
| `settlements`, `invoices`, `doc_sequences` | period, amount, status, statement, invoice | Weekly partner settlements |
| `provider_batches`, `provider_transactions` | Acquirer statements | Reconciliation |
| `revenue_share_rules`, `service_charges`, `promotion_orders` | | Revenue streams |
| `message_log` | `channel`, `template`, `payload`, `status` (queued, sent, failed, sandbox), `provider_ref` | Outbound queue and log |
| `wa_conversations` | `phone`, `lang`, `history`, `cart`, `handoff`, `messages`, `last_in_at` | WhatsApp concierge state |
| `api_keys`, `webhook_endpoints`, `webhook_deliveries` | | Developer platform |
| Other | `promo_codes`, `promoters`, `waitlist`, `saved_listings`, `saved_deals`, `squads`, `streams`, `stream_passes`, `chat_rooms`, `chat_messages`, `moments`, `ticket_locks`, `client_errors`, `audit_log`, `app_settings`, `build_artifacts` (old deploy helper, not product data) | |

**Enums:**

| Enum | Values |
|---|---|
| `event_status` | `draft`, `live`, `sold_out`, `ended`, `archived` |
| `order_status` | `pending`, `paid`, `reserved`, `cancelled`, `refunded`, `expired` |
| `payment_method` | `card`, `omt`, `whish`, `cash_door`, `credit` |
| `ticket_state` | `valid`, `scanned`, `transferred`, `void`, `reserved` |
| `tenant_role` | `buyer`, `organiser`, `door`, `promoter`, `country_admin`, `super_admin` |

Also defined: `partner_kind`, `account_kind`, `revenue_stream`, `invoice_status`, `settlement_status`, `recon_status`, `stream_status`.

### 6.2 Views (all `security_invoker`, so they respect the caller's RLS)

| Group | Views |
|---|---|
| Organiser | `organiser_event_stats`, `organiser_daily_sales`, `promoter_stats`, `v_my_organisers`, `v_org_refunds` |
| Ledger | `v_account_balances`, `v_partner_balances`, `v_partner_ledger`, `v_platform_pnl`, `v_unreconciled_orders` |
| Back office | `v_admin_daily`, `v_admin_orders`, `v_admin_journals`, `v_admin_members`, `v_admin_moments`, `v_admin_promotions`, `v_scan_alerts`, `v_fraud_signals` |
| Live | `v_streams`, `v_chat_messages`, `v_room_counts` |

### 6.3 SQL functions by area

| Area | Functions |
|---|---|
| Checkout and holds | `hold_tickets`, `release_hold`, `confirm_sale`, `fee_quote`, `expire_holds`, `settle_reservation`, `door_collect`, `gen_ticket_code` |
| Access first | `held_access`, `my_access`, `check_access_offers`, `tiers_role_default`, `pass_covers`, `my_pass_covers` |
| Ledger | `post_journal`, `post_order`, `post_promotion`, `post_service_charge`, `post_adjustment`, `reverse_journal`, `refund_order_ledger`, `apply_share_rules`, `rules_for_event`, `ensure_account`, `ensure_partner`, `check_journal_balance`, `ledger_immutable`, and the triggers `orders_ledger_trigger`, `promotion_ledger_trigger`, `service_ledger_trigger` |
| Settlement and finance | `generate_settlements`, `mark_settlement_paid`, `request_settlement`, `partner_statement`, `next_doc_number`, `generate_payouts`, `request_payout` |
| Reconciliation | `import_provider_batch`, `reconcile_batch`, `resolve_transaction` |
| Monetisation | `upgrade_plan`, `buy_promotion`, `buy_stream_pass`, `buy_stream_subscription`, `tip_stream`, `create_flash_code`, `promoter_click`, `promoter_tier_refresh`, `award_referral_credit`, `add_credit`, `gen_referral_code` |
| Organiser tools | `org_insights`, `org_buyers`, `org_refund_order`, `tier_pace`, `notify_waitlist`, `org_set_stream_status`, `org_set_stream_url`, `org_can_manage_stream` |
| Fraud | `lock_ticket_if_abused`, `release_ticket_lock` |
| Messaging | `queue_reminders`, `queue_weekly_digest`, `drain_messages`, `dispatch_webhook` (+ the `orders_webhook_trigger` and `tickets_webhook_trigger` triggers) |
| Public API | `create_api_key`, `api_key_org`, `api_events`, `api_orders` |
| Admin | `is_tenant_admin`, `is_org_member`, `is_partner_member`, `admin_order_action`, `admin_reverse_journal`, `admin_set_membership`, `admin_add_partner_member`, `create_tenant`, `audit_row` |
| Account | `handle_new_user`, `my_export`, `delete_my_account`, `join_squad`, `squad_pay_share`, `event_room`, `can_access_room`, `can_access_stream` |

**Security convention (since PRs #1 and #2, Dec 2026).**

- An internal or scheduled `SECURITY DEFINER` function is revoked from `public`, `anon` and `authenticated` and granted to `service_role` only.
- A function a user may call checks the caller itself (with `is_tenant_admin()`, organiser membership and similar).
- Every function in `public` has a pinned `search_path` (`public, extensions`).
- New functions must follow the same pattern.

### 6.4 Storage

| Bucket | Public | Use |
|---|---|---|
| `covers` | yes | Listing posters, stored as `<event id>/poster-v1.jpg` |
| `moments` | no | Fan photo submissions for editors |

### 6.5 Scheduled jobs (pg_cron, UTC)

| Job | Schedule | Calls |
|---|---|---|
| `expire-holds` | every minute | `expire_holds()`: releases unpaid holds and expired reservations |
| `drain-messages` | every 5 min | `drain_messages()`: POSTs to the `notify` function (`app_settings.notify_url` + `notify_secret`) |
| `queue-reminders` | every 15 min | `queue_reminders()` |
| `promoter-tiers` | 05:00 daily | `promoter_tier_refresh()` |
| `weekly-settlements` | Mondays 06:00 | `generate_settlements(last 7 days)` |
| `weekly-digest` | Thursdays 08:00 | `queue_weekly_digest()` |

(`weekly-payouts` from the first migration was unscheduled when settlements replaced it.)

### 6.6 Migrations

All migrations are in https://github.com/willytheboy/whatsup-ticketing/tree/main/supabase/migrations and are applied in filename order:

| File | Contents |
|---|---|
| `20260913154851_core_schema_v1` | Multi-tenant core: tenants, organisers, venues, events, tiers, orders, tickets, scans, memberships; holds and confirm sale |
| `20260913160602_sweeper_payouts_v1` | Hold sweeper, payouts, organiser views, promoter attribution |
| `20260913161238_views_security_invoker` | Views respect the caller's RLS. Profile on sign-up. |
| `20260913173103_ledger_partners_v1` | Partners, double-entry ledger, share rules, settlements, invoices, reconciliation, streams, rooms |
| `…173233` / `…173258_ledger_reconcile_fix(2)` | Reconcile fixes |
| `20260913173507_backoffice_v1` | Admin views and actions |
| `20260913191501_build_artifacts` | Old deploy helper (not product) |
| `20260914100000_listings_v2` | One listing, seven offer types; plans; promotions; rooms |
| `20260914125900_v3a_enum_values` / `20260914130000_v3_everything_else` | Squads, waitlist, reminders, digest, API keys, webhooks, export, delete account, insights |
| `20260914140000_v3b_rot_keys` | Rotating QR keys; door collect; organiser refunds |
| `20260914141000_v3c_credit_and_holds` | Fan credit, hold sweeper update |
| `20260914142000_v3d_venue_tools` | Organiser self-edit, refunds view, waitlist notify |
| `20260914143000_v3e_chat_tenants` | Chat message deletion |
| `20260914150000_v4_tenant_config` | Tenant config, add-ons, fraud signals, flash codes, pricing pace |
| `20260914151000_v4b_addons_ledger` | Add-ons in the order journal |
| `20260914160000_v5_wa_inbound` | `wa_conversations`, statement delivery |
| `20260915100000_v6_access_first` | Offer roles, admits, entry requirement, per-person caps |
| `20261210150000_lock_down_public_functions` | Revoke public access to internal SECURITY DEFINER functions |
| `20261210170000_pin_function_search_path` | Pin `search_path` on every function |
| `20261214130000_v7_link_out_listings` | `events.ticket_url` (https only) and `events.price_from` |

To add a migration, create a file `supabase/migrations/<YYYYMMDDHHMMSS>_<name>.sql`. Make it idempotent (`if not exists`, `create or replace`), apply it, and commit it in the same change as the code that uses it.

---

## 7. Money

### 7.1 Fees (`lib/config.ts` `FEES`, mirrored server-side in `create-order`)

| Offer kind | Buyer fee (inside the all-in price) |
|---|---|
| ticket | tenant `buyer_fee_pct` + `buyer_fee_fixed` (Lebanon: 5% + $0.50) |
| daypass, item | 5% |
| stay | 4% |
| pass, table, deal | none |
| anything free | none |

Further rules:

- **Organiser fee:** 3% on Free, 2.5% on Pro, 2% on Venue. Card processing is about 2.5%.
- **Organiser net:** face − organiser fee − processing (`organiserNet()`).
- **Refund protection add-on:** 8% of the order, minimum $1.
- **Order limits:** an order holds at most 20 units, and `per_order_limit` caps each offer.
- **Referral window:** 30 days.
- **Currency:** prices are stored in USD. LBP is display-only, at `FX_RATE` 89,500.

**The client shows prices; the server decides them.** `create-order` recomputes every amount from the database and the tenant's fee snapshot (`orders.fee_snapshot`).

### 7.2 Ledger

Every paid order posts a balanced journal through `orders_ledger_trigger` → `post_order()`:

1. Cash collected, to clearing, or to an organiser receivable for cash at the door.
2. The organiser payable.
3. Platform revenue (`rev:tickets`, `rev:promotions`, `rev:services`, `rev:protection`).
4. Processing recovery.
5. Promoter commission and revenue-share rules.

Refunds, settlements, provider batches, promotions and service charges post journals too. **Journals are immutable** (`ledger_immutable`). A mistake is corrected with `reverse_journal`, never by editing. `check_journal_balance` guarantees debits equal credits.

### 7.3 Settlements

`generate_settlements(start, end)` runs every Monday for the previous week:

- A partner with a positive balance gets a settlement (payout).
- A partner with a negative balance (an organiser who kept door cash) gets an invoice automatically.
- `mark_settlement_paid()` posts the bank movement.
- Statements are drafted and sent from `/admin/settlements`.

---

## 8. Core flows

### 8.1 Listing types

| Kind | Example | Offers |
|---|---|---|
| `event` | A concert | Tickets, tables, items, add-ons |
| `venue` | A rooftop or beach club | Day passes, tables with packages, items, deals |
| `stay` | A guesthouse | Nights (calendar sheet) |
| `pass` | A season or member pass | Plan cards. It covers `member_free` offers at the venues in `pass_venue_ids`. |
| **Link-out** (v0.9.2) | Any listing with **no tiers and an https `ticket_url`** | None. The page shows "Sold by <host> · Get tickets on <host>" and the lowest price from `price_from`. WhatsUp does not sell it. All 35 real events are link-out listings. |

**Dates.**

- A start at local midnight in Beirut means "time to be announced" (`timeTbc()`).
- An `ends_at` on a later day makes the listing a *run* (`isRun()`). Cards then show "18 – 19 Dec" or "Until 6 Jan", and search matches every day of the run.
- A listing is over after `ends_at`, or 24 hours after `starts_at` when it has no end (`isOver()`, `upcomingOr()`).
- Over listings leave Home, Search and the AI catalogue. Their page shows an "ended" card, and `create-order` refuses them with `event_over`.

### 8.2 Access first (v0.9)

Every offer has a `role`:

- **Entries** (`access`) let people in. `admits` sets how many per unit; a cabana admits 6.
- **Services** (`service`: items, rentals, kits, table packages) are for people already inside.

A service needs an entrance in the same order, or one the buyer already holds (`held_access()`). Otherwise `create-order` returns `409 access_required` with the cheapest entry. Per-person services (`per='person'`) are capped at the admitted headcount. An organiser can switch "no entry needed" (`requires_access=false`), for example for a shuttle.

At the door:

- An entry QR admits `admits` people.
- A service QR is a *pickup*, accepted only after the holder's entrance was scanned (`entry_first` otherwise).
- Check-in counts people, never pickups.

The concierge and the WhatsApp bot always pair a service with the cheapest entry.

### 8.3 Checkout and payment

1. **Listing.** `OfferPicker` builds the cart in `sessionStorage`, with a sticky total bar.
2. **Checkout.** `/checkout` signs the buyer in if needed (inline `LoginForm`) and calls the **`create-order`** edge function. That function validates kinds, limits, pass coverage, access first and event-not-over. It holds inventory (or fulfils from the resale pool when sold out), applies promo, promoter or referral attribution and credit, prices add-ons server-side from `events.addon_options`, and creates the order and its lines.
3. **Payment.**
   - Sandbox: card and Whish are marked paid immediately, and tickets are issued (`fulfilOrder`).
   - Live (`PAYMENTS_MODE=live`): the order stays `pending`, `/checkout/pay` calls **`pay`**, which returns the provider's hosted checkout URL, and **`payment-webhook`** confirms with the provider before issuing tickets.
   - Cash at the door and OMT create a `reserved` order that expires before doors (`cash_hold_hours_before_doors`).
4. **Tickets.**
   - A static token: `WU1.<id>.<hmac>`.
   - A per-ticket `rot_key`, from which the wallet mints a rotating token every 120 s: `WU2.<id>.<slot>.<hmac>`.
   - Signing uses `TICKET_SECRET`.

### 8.4 Wallet actions (`wallet` function)

| Action | What it does |
|---|---|
| `transfer` | Re-issue with a new QR to a recipient and send a claim link (`/claim/[code]`). The old QR is dead. |
| `claim` | Attach a transferred ticket to the signed-in account |
| `sell_back` / `unlist` | List a ticket on the resale pool at face value; the seller gets fan credit when it sells |
| `refund_request` | Per the listing's refund policy or the refund-protection add-on. The organiser approves in `/org/refunds`. |
| `keys` | Rotating-QR keys for tickets the caller holds |

### 8.5 Door (`scan` function)

The `result` values the function returns are:

| `result` | Meaning |
|---|---|
| `valid` | Entry accepted; the response carries how many people it admits |
| `service` | Pickup accepted (an item, rental or kit) |
| `entry_first` | Service refused until the holder's entrance has been scanned |
| `duplicate` | Already scanned (for a day pass: already scanned today) |
| `reserved` | A pay-at-the-door order; staff collect with `{action:"collect", order_id}` |
| `expired` | A one-day pass used on an earlier day |
| `void` | Ticket voided (refunded or transferred away) |
| `invalid` | Not a valid token |
| `locked` | Fraud lock: 3 duplicate scans within 10 minutes, when the tenant's `fraud_lockout` switch is on |

Other rules:

- Day passes scan once per day. Member passes scan every visit until `valid_until`.
- `{action:"manifest"}` downloads the event for offline use. `{action:"sync"}` replays the offline queue. `{action:"lookup"}` finds a ticket by code or name.

### 8.6 Messaging (`notify` function)

1. Templates are queued in `message_log`.
2. pg_cron's `drain-messages` calls `notify` every 5 minutes.
3. `notify` renders each message in EN or AR and sends it on WhatsApp (Meta Cloud API, approved templates `WA_TPL_*`, or free text with `WHATSAPP_TEXT_MODE=1`) and by email (Resend).

Without credentials, messages are marked `sandbox` and are readable in the back office. Template copy is in https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/WHATSAPP-TEMPLATES.md

### 8.7 WhatsApp selling (`wa-inbound` function)

- **Webhook.** `GET` answers Meta's verification (`WHATSAPP_VERIFY_TOKEN`). `POST` handles messages.
- **Signatures.** Once `WHATSAPP_TOKEN` is set, `WHATSAPP_APP_SECRET` is required and every payload's `X-Hub-Signature-256` is verified (fail closed). Without a token, the function runs in sandbox.
- **Language.** It is detected per message (Arabic script means Arabic).
- **What it answers:** catalogue questions, "my tickets", refunds, greetings, and hand-off ("human", "شخص"). After a hand-off the bot stays silent until staff release it or the person writes "bot".
- **Booking.** It replies with a deep link `/e/<slug>?tier=<id>&qty=<n>&via=wa` that pre-selects the offer.
- **State** is kept in `wa_conversations`.
- **Testing.** The back-office "Try the concierge" box posts `{test:true, from, text}` with the admin's session.

### 8.8 WhatsApp OTP (`wa-otp-hook`)

This is a Supabase Auth "Send SMS" hook that delivers phone OTPs on WhatsApp (`WHATSAPP_OTP_TEMPLATE`). It is verified with `SEND_SMS_HOOK_SECRET`. Phone sign-in must be enabled in Supabase Auth for it to be used; until then the login form offers email.

---

## 9. Edge functions reference

Source: https://github.com/willytheboy/whatsup-ticketing/tree/main/supabase/functions

| Function | Caller | Auth | Purpose | Deploy flag |
|---|---|---|---|---|
| `create-order` | Checkout | User JWT | Validate, hold, price, create the order; sandbox fulfil | — |
| `pay` | `/checkout/pay` | User JWT (order owner) | Start the hosted checkout (live) or settle (sandbox) | — |
| `payment-webhook` | Stripe / Areeba / Whish / test rigs | Provider signature or re-query; sandbox secret | Confirm payment, issue tickets | `--no-verify-jwt` |
| `scan` | Door page | User JWT (door/organiser) | Verify tokens, check-in, collect, manifest, sync, lookup | — |
| `wallet` | Wallet | User JWT | Transfer, claim, sell back, unlist, refund request, keys | — |
| `notify` | pg_cron, admins | `X-Notify-Secret` | Deliver queued WhatsApp and email | `--no-verify-jwt` |
| `wa-otp-hook` | Supabase Auth | Hook secret | WhatsApp OTP delivery | — |
| `wa-inbound` | Meta, back office | Meta signature; test mode needs an admin JWT, the notify secret or the service key | WhatsApp concierge | `--no-verify-jwt` |

Shared code:

- **`_shared_lib.ts`.** Supabase clients (`admin()` = service role, `asUser(req)` = caller), JSON/CORS helpers, `round2`, ticket signing and verification (WU1/WU2), claim codes, `fulfilOrder`.
- **`_shared_providers.ts`.** Payment providers: `startCheckout`, `confirmPaid`.

Supabase deploys one folder per function, so **run `sh supabase/sync-lib.sh` before deploying**. It copies them into each function as `lib.ts` and `providers.ts`.

```bash
sh supabase/sync-lib.sh
supabase functions deploy create-order pay scan wallet wa-otp-hook
supabase functions deploy payment-webhook notify wa-inbound --no-verify-jwt
```

---

## 10. AI layer (current implementation)

All AI goes through one route: `app/src/app/api/ai/route.ts`, POST with a `mode`. The WhatsApp bot has its own copy of the concierge logic in `wa-inbound`.

Both call the Anthropic Messages API with plain `fetch`. The model comes from `ANTHROPIC_MODEL`, defaulting to `claude-sonnet-4-6`. **Without `ANTHROPIC_API_KEY`, every mode falls back to rules or templates**, so every screen works without AI. Each response carries `ai: true|false`.

| Mode | Used by | What it does | Fallback |
|---|---|---|---|
| `concierge` | `/ask` | Recommends only from the live catalogue, which is put in the system prompt. The model ends with `OPEN: <title>` and optionally `BOOK: <title> \| <offer> \| <qty>`. The server resolves the title to a slug and builds a cart (an offer plus the paired entry); the user confirms in checkout. | EN/AR keyword and intent scoring |
| `vibe` | `/vibe` | Mood → name, track line, BPM and a 3-stop plan from catalogue titles (JSON) | Fixed vibes + intent picks |
| `kit` | `/org/kit/[id]` | Captions EN/AR, broadcast, hashtags (JSON) | Templates |
| `extract` | `/org/new` | A poster image (vision) or caption becomes a listing draft (JSON) | Regex extraction |
| `ledger` | `/admin` | A question becomes one of 8 fixed intents plus a number of days. The server runs a fixed query under the caller's RLS; the model never writes SQL. | Keyword intent |
| `copilot` | `/org` | Advice phrased from a facts JSON sent by the client | Rule sentences |
| `statement` | `/admin/settlements` | Drafts a WhatsApp statement message | Template |
| `translate` | Chat | Translates EN ↔ Lebanese Arabic | none |

**Known weaknesses, to be fixed before setting the key** (details and the agent plan in https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/REVIEW-2026-12.md §4):

- The route has no authentication and no rate limit.
- The browser sends the conversation history.
- Organiser text is put into system prompts.
- The whole catalogue is sent with every call.
- JSON is parsed out of free text.
- The concierge exists twice, in Next.js and in Deno, and the copies are already drifting.
- The default model is outdated: the current Claude models are `claude-opus-5-5`, `claude-sonnet-5-5` and `claude-haiku-5-5`.

---

## 11. Environment variables and secrets

### 11.1 Vercel (both projects; every value is optional)

| Variable | Default | Purpose |
|---|---|---|
| `NEXT_PUBLIC_SUPABASE_URL` | the shared project URL | Supabase API |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | the shared public anon key | Public by design; RLS protects the data |
| `NEXT_PUBLIC_TENANT` | `lb` | Tenant when the hostname is not mapped |
| `TENANT_HOSTS` | `{}` | JSON hostname → tenant slug |
| `TENANT_BASE_HOST` | — | Subdomain = tenant slug |
| `NEXT_PUBLIC_APP_ROLE` | `ticketing` (or detected from the hostname) | `backoffice` sends `/` to `/admin` |
| `NEXT_PUBLIC_BACKOFFICE_URL` | https://whatsup-backoffice-app.vercel.app | "Back office" tab for admins |
| `NEXT_PUBLIC_APP_URL` | https://whatsup-ticketing-app.vercel.app | Previews and share links from the back office |
| `NEXT_PUBLIC_SUPPORT_WA` | placeholder number | Platform WhatsApp number for hand-off and support |
| `ANTHROPIC_API_KEY` | unset | Turns on AI in `/api/ai` (secret) |
| `ANTHROPIC_MODEL` | `claude-sonnet-4-6` | Model override |

### 11.2 Supabase edge function secrets (`supabase secrets set KEY=value`)

| Secret | Used by | Purpose |
|---|---|---|
| `TICKET_SECRET` | create-order, scan, wallet, pay, webhook | HMAC for ticket tokens. Defaults to the service key, so **set a dedicated one before launch.** |
| `APP_URL` | all | Links in messages and return URLs |
| `PAYMENTS_MODE` | create-order, pay, webhook | `sandbox` (default) or `live` |
| `PAYMENTS_PROVIDER` + credentials | pay, payment-webhook | `stripe` (`STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`), `areeba` (`AREEBA_MERCHANT_ID`, `AREEBA_API_PASSWORD`, `AREEBA_GATEWAY_URL`) or `whish` (`WHISH_CHANNEL`, `WHISH_SECRET`, `WHISH_WEBSITE_URL`, `WHISH_API_URL`) |
| `PAYMENTS_SANDBOX_SECRET` | payment-webhook | Test rigs only |
| `WHATSAPP_TOKEN`, `WHATSAPP_PHONE_ID` | notify, wa-inbound, wa-otp-hook | Meta Cloud API |
| `WHATSAPP_VERIFY_TOKEN`, `WHATSAPP_APP_SECRET` | wa-inbound | Webhook handshake and signature |
| `WHATSAPP_OTP_TEMPLATE`, `WHATSAPP_TEXT_MODE`, `WA_TPL_<NAME>` | wa-otp-hook, notify | Templates |
| `RESEND_API_KEY`, `EMAIL_FROM` | notify | Email copies |
| `NOTIFY_SECRET` | notify, wa-inbound | Must equal `app_settings.notify_secret` |
| `SEND_SMS_HOOK_SECRET` | wa-otp-hook | Supabase Auth hook secret |
| `ANTHROPIC_API_KEY`, `ANTHROPIC_MODEL` | wa-inbound | AI for the WhatsApp concierge |
| `TENANT` | wa-inbound | Tenant slug (default `lb`) |

Database settings (`app_settings` table): `notify_url` = https://xhwmgnhspyaqsgggvujo.supabase.co/functions/v1/notify, and `notify_secret`.

---

## 12. Deployment

### 12.1 Vercel

| Project | Root dir | Hosts |
|---|---|---|
| `whatsup-ticketing` | `app` | https://whatsup-ticketing-app.vercel.app (domain record, follows every push) · https://whatsup-ticketing.vercel.app (short alias) |
| `whatsup-backoffice` | `app` | https://whatsup-backoffice-app.vercel.app (domain record) · https://whatsup-backoffice.vercel.app (short alias) |

- **Pushes to `main` deploy both projects to production.** Other branches get preview deployments.
- **The short hosts are aliases set by hand.** The old `-legacy` projects still own the `whatsup-ticketing.vercel.app` and `whatsup-backoffice.vercel.app` domain records. **After each push, re-point the two short aliases** to the new production deployments (Vercel dashboard → deployment → Assign domain).
- **Permanent fix (owner action).** Delete the projects `whatsup-ticketing-legacy` and `whatsup-backoffice-legacy`, then add the short names as domains of the git-linked projects. After that the short hosts follow every push.
- No environment variable is required for a green build.

### 12.2 Supabase

1. **Migrations:** `supabase db push`, or run the files in order in the SQL editor.
2. **Functions:** see §9, and set the secrets from §11.2.
3. **Auth:**
   - Set custom SMTP (Auth → SMTP, for example Resend). Otherwise confirmation and reset emails reach only Supabase team members.
   - Add the app hosts with `/**` to Auth → URL Configuration → Redirect URLs.
   - Point Auth → Hooks → Send SMS at `wa-otp-hook`.
4. **Messaging:** insert `notify_url` and `notify_secret` into `app_settings`.
5. **Data:** see §13.

### 12.3 Going live with payments

1. Set `PAYMENTS_MODE=live`, `PAYMENTS_PROVIDER` and that provider's credentials on `pay` and `payment-webhook`.
2. Point the provider at the payment webhook URL in §0.
3. Run one full purchase → webhook → ticket → scan → refund → settlement test before opening sales.

---

## 13. Data operations

| Task | How |
|---|---|
| Demo data | `supabase/seed/demo.sql`, then `demo_v2.sql`: demo tenant, organisers, venues, listings, offers, a promoter and stations |
| Real listings | `supabase/seed/live_listings_2026_12.sql`: 35 researched events with venues, organiser "WhatsUp Guide (public listings)" and link-out fields. It also archives the six fictional sample events. |
| Posters | `supabase/seed/live_listings_2026_12_covers.sql`: sets `cover_url` to the posters in the `covers` bucket and `credit` to `Poster: <site> · <ticket_url>` |
| Re-date demo events | `supabase/seed/refresh_demo_dates.sql`: moves each passed sample event forward by whole weeks |
| First admin | Create the user in Supabase Auth, then insert a `super_admin` row in `memberships` (instructions at the end of `demo.sql`) |

**Refreshing listings (currently manual, about monthly):**

1. Research upcoming events on the organisers' and box offices' own pages.
2. Write a new seed file following `live_listings_2026_12.sql`. Every listing gets a verified date, venue, `price_from` and an https `ticket_url`. A start at local midnight means the time is not announced.
3. Archive listings that are gone with `status='archived'`. Never delete them, because tickets may reference them.
4. Upload posters to `covers/<event id>/poster-v1.jpg` and set `cover_url` and `credit`.

The review proposes replacing this with an ingestion agent and an admin review queue.

---

## 14. Known issues and open items

| # | Item | Owner |
|---|---|---|
| 1 | `/api/ai` has no auth and no rate limit. Lock it down **before** setting `ANTHROPIC_API_KEY`. | dev |
| 2 | Custom SMTP and auth redirect URLs are missing, so real sign-ups cannot confirm | owner |
| 3 | Delete the two `-legacy` Vercel projects and attach the short domains | owner |
| 4 | Card provider, WhatsApp Cloud API number, Resend and the Anthropic key are not configured | owner |
| 5 | No automated tests or CI, and no lint script (`eslint.ignoreDuringBuilds`) | dev |
| 6 | No per-listing link preview (`generateMetadata`) and no sitemap or structured data | dev |
| 7 | `event_status` has no `postponed` or `cancelled` | dev |
| 8 | The concierge is duplicated in `/api/ai` and `wa-inbound` | dev |
| 9 | The WhatsApp signature comparison uses `===`; it should be constant-time | dev |
| 10 | Posters are full-size JPEGs in plain `<img>` | dev |
| 11 | Next.js 14.2.35, to be upgraded after CI exists | dev |
| 12 | `TICKET_SECRET` falls back to the service key; set a dedicated one | owner |
| 13 | One real listing (the Women's Race) has no poster | content |
| 14 | `supabase/README.md`, `docs/ARCHITECTURE.md` and parts of `README.md` predate v0.9. This document is current where they differ. | dev |

Ranked fixes, the product benchmark and the AI-agent design: https://github.com/willytheboy/whatsup-ticketing/blob/main/docs/REVIEW-2026-12.md

---

## 15. Working conventions

- **Branches and deploys.** `main` is production. A push to `main` deploys both Vercel projects. Feature work goes on a branch with a pull request; small verified fixes have been pushed straight to `main`.
- **Versioning.** Bump `app/package.json` `version` with each release (0.9.2 now). Record what changed, why and how it was verified in `claude/project-tracker.md`: the header line (revision), §8 decision log and §9 open actions.
- **Before pushing:**
  1. `npm run typecheck` and `npm run build` in `app/`.
  2. Smoke-test the changed screens at 360–390 px in English and Arabic.
  3. For money changes, check that journals still balance.
- **SQL.** Use idempotent migrations. Follow the RLS-first and SECURITY DEFINER rules in §6.3. Pin `search_path`. Never edit journals; reverse them. Keep money in `numeric` and round to cents (`round2` / `r2`).
- **Time.** Store UTC and display `Asia/Beirut` (`TZ` in `lib/config.ts`). A local-midnight start means "time to be announced".
- **Language.** Every user-facing string goes through `i18n.ts` with English and Lebanese Arabic, and must be checked right-to-left.
- **Feature visibility.** Use tenant switches (`/admin/settings`) rather than code branches.
- **Secrets.** Never commit them. Vercel env and Supabase secrets only. The anon key is public by design.
- **Data safety.** Archive rather than delete listings. Keep the test accounts listed in the tracker (§8b) out of production before launch.
