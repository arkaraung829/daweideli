# DaweiDeli — Build Plan (research-backed)

> Turns the locked [decisions](decisions.md) + research into a concrete plan to build the pilot.
> Last updated: 2026-12-06

---

## 1. Research findings & what they mean

### 🗺 Maps in Dawei — GOOD news
- Dawei's road network **is actively mapped in OpenStreetMap** — MIMU mapped roads/rail/facilities, and OSM has a "complete road dataset of Dawei with newly surveyed and verified data." Myanmar's OSM community is active (UN Mapper of the Month, Aug 2026).
- **Implication:** base map + roads are reliable enough. POI/landmark detail is still thin → **pin-drop + landmark + phone stays primary.** We can use **OSM tiles (free, via Mapbox/flutter_map)** or Google Maps; roads will render fine either way.
- **Decision:** Google Maps SDK for the pilot (ties to Google sign-in), autocomplete OFF. OSM is a proven free fallback if Maps cost bites.

### 🏍 Rider economics & fuel — sets the price floor
- Delivery riders earn **~20,000–30,000 Ks/day** ($10–15).
- Petrol is **~4,400–4,700 Ks/L** in late 2026 (volatile; was ~2,400 early year; occasional rationing).
- A ~3 km city trip burns roughly **500–700 Ks of fuel**. So a fee must clear fuel + meaningful time value.
- **Myanmar note:** motorbikes are **banned in Yangon** — but **common in Dawei**, which is exactly why the motorbike model works here (a real local advantage).

### 💵 Pricing benchmark — validates our placeholders
- Market reference fees: **GrabFood flat 2,500 Ks/order**; local couriers **1,000 Ks (Quick), 2,500 Ks (1-hr express), 1,500 Ks (next-day)** in Yangon.
- Dawei is smaller/cheaper than Yangon, so a **flat 1,000–2,000 Ks** per delivery is a sensible starting band.
- **Recommended launch defaults (admin-adjustable):** base **1,000 Ks** (incl. first 2 km), **+300 Ks/km** after, **min 1,000 / max ~4,000 Ks**, commission **0%** at launch, **no surge**. Tune with live test deliveries.

### ⚖️ Regulation — low barrier for a pilot
- **No specific ride-hailing/delivery-platform regulation** in Myanmar; no national regulator. Regional government controls entry of new mobility businesses.
- Practical requirements: **drivers should hold valid public driving licenses**; business needs a **permit from the state/regional government + business license from the Municipal Committee**.
- A **digital-platform-provider license** only kicks in **above 100,000 users** (Cybersecurity Law) — irrelevant at pilot scale.
- **Implication:** legally clear to pilot. Add a **driving-license photo to rider KYC** (we currently have NRC+selfie+plate) to stay on the right side of the license requirement. Secure the municipal business license in parallel.

---

## 2. Architecture — reuse CanteenPay

Mirror the proven CanteenPay monorepo (same stack, already Myanmar-ready):

```
DaweiDeli/
├── flutter_app/        # one Flutter app, role-based (customer | rider | admin-lite)
├── dawei_common/       # shared package — COPIED from canteen_common
├── admin-dashboard/    # Next.js web admin — forked from CanteenPay admin
├── database-schema/    # numbered SQL migrations (Supabase)
└── supabase/functions/ # edge functions (push on order events)
```

**Lift from CanteenPay nearly as-is** (see decisions for the list): `notification_service`, `notification_storage_service`, `firebase_realtime_service` (→ live rider location), `connectivity`/`offline_cache`/`offline_action_queue`, `supabase_service`, `photo_upload_service` (→ KYC + proof photos), `session`/`secure_storage`/`device_id`, `error_handler`/`logging`/`crash_reporting`/`analytics`/`rate_limiter`/`security`, `auth_provider` + `safe_change_notifier`, l10n (EN/MM) infra, and the admin shell components (`DataTable`, `Sidebar`, `StatCard`, `Skeleton`, `EmptyState`, `charts`, login, privacy/support/delete-account pages).

**Build new (delivery-specific):** A→B booking, distance/fare calc, driver matching, order state machine, live tracking screen, rider job flow, delivery-specific admin pages.

---

## 3. Data model (first migration target)

Core tables (Postgres + RLS), from [research.md §4](research.md):
`users` (google_id, email, phone, role, rating) · `drivers` (vehicle, plate, kyc_status, is_online, location, commission_owed) · `orders` (A/B coords+label+phone+note, distance, delivery_fee, fee_payment, status, driver_id, proof urls) · `status_events` (append-only) · `payments` · `pricing_zones` (base/per_km/min/max/commission_pct).
Reuse CanteenPay's migration numbering + RLS patterns + atomic Postgres functions (e.g. `assign_driver`, `advance_status`).

---

## 4. Phased build roadmap

| Phase | Goal | Key work | Reuse |
|------|------|----------|-------|
| **0 · Setup** | Accounts + skeleton | Supabase, Firebase, Google Cloud (Maps+OAuth), Play/Apple accounts; monorepo scaffold; copy `dawei_common` | 90% |
| **1 · Auth + shell** | Login works | Google sign-in, add-phone, role routing, l10n, bottom-nav shell | High |
| **2 · Booking core** | Create an order | Map home, set A/B (pin+landmark), fare calc, confirm | Map new |
| **3 · Matching + rider** | Rider gets & does jobs | Rider online toggle, job offer, accept, pickup/deliver + photo proof, status events | Photo/realtime reuse |
| **4 · Live tracking** | Customer tracks rider | Realtime rider location, status stepper, call | `firebase_realtime_service` |
| **5 · Money + history** | Fee + records | Flat fee display, cash flow, ratings/tips, history, receipts, commission view | — |
| **6 · Admin** | Operate it | Fork admin shell → dispatch, orders, drivers, approvals (KYC+license), pricing, disputes, roles | High |
| **7 · States + polish** | Business-ready | Offline, no-driver, cancel, permissions, errors, empty states, notifications | `connectivity`/offline reuse |
| **8 · Pilot** | Real deliveries | Onboard your known riders, 10–20 test deliveries, tune fee/commission | — |

---

## 5. Pre-build setup checklist (do first)

**Accounts/keys**
- [ ] Supabase project (free tier) — already have Firebase org
- [ ] Firebase project `daweideli` (✅ exists — used for hosting; add FCM + Realtime DB)
- [ ] Google Cloud: enable **Maps SDK (Android+iOS)** + **billing**; create **OAuth client IDs** (needs Android SHA-1, iOS bundle id, web)
- [ ] Google Play Console ($25) · Apple Developer ($99/yr — see note)
**Assets/legal**
- [ ] App icon, logo, splash
- [ ] Privacy policy + Terms + rider agreement (adapt CanteenPay's existing pages)
- [ ] Municipal business license (in progress with registration)
**Field research (cheap, high-value)**
- [ ] Ask 3–5 locals what a cross-town delivery costs today → confirm the fee band
- [ ] Ask your riders what fee makes a trip worth it → confirm the floor
- [ ] Open Google Maps + OSM for your actual target neighborhoods → confirm usability

---

## 6. Flags / decisions to revisit
- **iOS adds $99/yr** vs. the "near-free" goal. Flutter builds both from one codebase, but you only *pay/publish* for the platforms you ship. Suggest **Android-first to launch, iOS right after** — same code, no rework.
- **Add driving-license to rider KYC** (regulation points to it).
- **Commission starts 0%**; introduce it only once riders rely on the order flow.

---

## 7. Sources
- [MyOSM / Myanmar OpenStreetMap — OSM Wiki](https://wiki.openstreetmap.org/wiki/MyOSM)
- [Myanmar Roads (OpenStreetMap export) — Humanitarian Data Exchange](https://data.humdata.org/dataset/hotosm_mmr_roads)
- [Dawei Map — Mapcarta](https://mapcarta.com/Dawei)
- [Myanmar gasoline prices — GlobalPetrolPrices](https://www.globalpetrolprices.com/Burma-Myanmar/gasoline_prices/)
- [Myanmar Fuel Prices Today — DailyFuels](https://dailyfuels.com/myanmar/)
- [With Motorbikes Banned, Yangon Delivery Riders Struggle — Irrawaddy](https://www.irrawaddy.com/news/burma/with-motorbikes-banned-yangon-delivery-riders-struggle-in-heatwave.html)
- [GrabFood Myanmar](https://www.grab.com/mm/en/food/)
- [Courier services for Yangon — MYANMORE](https://www.myanmore.com/2020/10/courier-services-for-yangon-and-beyond/)
- [Regulating App-based Mobility Services in ASEAN — ITF/OECD (PDF)](https://www.itf-oecd.org/sites/default/files/docs/regulating-app-based-mobility-services-asean.pdf)
- [Myanmar Ride Hailing Market 2025–2031 — 6Wresearch](https://www.6wresearch.com/industry-report/myanmar-ride-hailing-market)
