# DaweiDeli — Research & Reference

> On-demand **A → B courier/delivery app** for Dawei, Myanmar.
> Model: Uber *ride* style (pick pickup + drop-off, get a price, match a driver) — **no menus / no item catalog**.
> Last updated: 2026-12-06

---

## 1. Concept summary

**What DaweiDeli is:** a crowdsourced, on-demand courier app. A customer drops two pins — **A (pickup)** and **B (drop-off)** — the app shows a **price up front**, and a nearby driver accepts the job and delivers the item (food, parcel, documents).

**What it is NOT (v1):** It is *not* a restaurant marketplace. There are no menus, no product photos, no stock management. The item is simply "whatever is at point A." This is the key scope decision — it removes ~90% of the content/onboarding work that Foodpanda/Uber Eats require.

**Category (proven worldwide):** on-demand courier / "parcel-hailing."
Closest references: **Lalamove, Grab Express, Borzo (Dostavista), Pathao Parcel (BD/Nepal), Gojek GoSend.**

---

## 2. Competitor / reference apps

| App | Model | Pricing | Notes relevant to DaweiDeli |
|-----|-------|---------|--------------------------|
| **Lalamove** | A→B courier, anything from envelopes to furniture | Distance-based, per vehicle type (bike/car/van); surge up to 300% peak; ~₱5–6.5/km in PH | Multi-stop routing, scheduling, real-time GPS, proof of delivery, business dashboard. **Closest model to DaweiDeli.** |
| **Grab Express** | Courier add-on inside Grab super-app | Distance-based, bike vs car | Benefits from existing Grab driver pool — DaweiDeli won't have this, supply is the hard part |
| **Foodpanda / Uber Eats** | Restaurant marketplace w/ menus | Item price + delivery fee + service fee | What DaweiDeli deliberately avoids (menu maintenance, restaurant partnerships) |
| **Borzo / Dostavista** | Pure same-day courier | Distance + weight | Good reference for a courier-only UX with no catalog |
| **Uber (ride)** | A→B passenger | Base + per-km + per-min + surge | **DaweiDeli's UX template** — the booking flow is nearly identical, just carrying an item instead of a person |

### Key takeaways from competitors
- **Vehicle tiers** (motorbike / car / van) let one app cover small parcels → furniture. Start with **motorbike only** in Dawei.
- **Transparent price shown before confirm** is the expected standard.
- **Real-time GPS tracking + proof of delivery (photo/signature)** are table stakes.
- **Multi-stop** and **scheduling** are v2+ features, not MVP.

---

## 3. Myanmar / Dawei market specifics (critical)

- **Cash is still dominant.** Expect most customers to pay the **delivery fee in cash** to the rider; support that from day one. (Note: DaweiDeli does **not** collect item purchase prices — it only charges the delivery fee.)
- **Mobile wallets:** **KBZPay** (~19M active users, KBZ Bank), **Wave Pay** (Yoma, 200k+ merchants), **AYA Pay**. QR-based.
- **MMQR:** national QR payment standard launched by Central Bank of Myanmar (4 Mar 2025) — a unified QR layer worth targeting instead of integrating each wallet separately.
- **Common informal flow today:** order form → seller confirms via **Viber/Telegram** → customer pays by wallet QR. DaweiDeli can formalize this.
- **Maps data for small cities (Dawei) is weak:** missing roads, no reliable house numbers. **Design around dropping a pin + landmark text + phone number**, not typed street addresses.
- **Language:** Burmese (Myanmar) UI required; plan for Unicode (not Zawgyi) and a font fallback.

### Fee payment strategy for v1
1. **Cash to the rider** (simplest, matches market) — customer pays the delivery fee on hand-over.
2. **Manual wallet QR** (show driver's / platform KBZPay/Wave QR, customer uploads screenshot) — low-tech but works.
3. **MMQR / wallet merchant APIs** — v2, needs business registration & merchant accounts.

---

## 4. Core data model (reference schema)

Eight core entities (standard for delivery apps): **User, Driver, Order, Location, Trip/Delivery, Payment, Pricing/Zone, StatusEvent.**

```
User            id, google_id, email (from Google), name, avatar_url,
                phone (collected once after sign-in; drivers call it),
                role(customer|driver|admin), wallet_pref, created_at, rating

Driver          id (→User), vehicle_type, plate_no, is_online,
                current_lat, current_lng, last_seen, kyc_status, rating,
                commission_owed (commission owed to platform on cash fees)

Order           id, customer_id, pickup(lat,lng,label,phone,note),
                dropoff(lat,lng,label,phone,note),
                item_note,
                distance_km, delivery_fee, fee_payment(cash|kbzpay|wave),
                commission, status, driver_id,
                pickup_proof_url, dropoff_proof_url, created_at

StatusEvent     id, order_id, status, actor, lat, lng, timestamp
                # append-only audit trail (offline-friendly)

Payment         id, order_id, method, delivery_fee,
                commission, settled(bool), proof_url

PricingZone     id, city(Dawei), base_fare, base_km, per_km,
                min_fee, max_fee, surge_multiplier, commission_pct
```

> **Delivery fee only:** the app never collects the item's purchase price — there is no cash-on-delivery for goods. The customer pays only the delivery fee (cash to rider or KBZPay/Wave). See [flows.md §3](flows.md) for the money flow and commission settlement.

### Order status lifecycle (mirror Uber ride states)
```
requested → matched → driver_arriving → picked_up → in_transit → delivered → completed
                                                              ↘ cancelled / failed
```

### Tech notes
- **PostgreSQL** (or Supabase) for users/orders/payments (structured, transactional).
- **Real-time location:** Redis geospatial or Firebase/Supabase Realtime; driver app streams GPS every few seconds.
- **Status as append-only events** → server derives current status. Resilient to flaky mobile networks (common in Myanmar).
- **Driver matching:** find online drivers within radius via geospatial index, pick **lowest ETA**.

---

## 5. Pricing / distance logic (reference formula)

**Distance:** Haversine (straight-line) between A and B is "good enough" for city-level v1. Upgrade to a routing API (OSRM/Google Directions) later for real road distance.

**Fare formula:**
```
fare = clamp(
         base_fare + per_km_rate * max(0, distance_km - base_km),
         min_fee, max_fee
       ) * surge_multiplier
```
Components:
- `base_fare` — minimum charge for any delivery in Dawei
- `base_km` — distance already included in base fare
- `per_km_rate` — charge per km beyond base
- `surge_multiplier` — 1.0 normally; >1 during rush (7–9am, 5–7pm), rain, events

**Delivery fee only:** the customer pays just this fee (**cash to the rider is the primary/default method**; KBZPay/Wave optional). The app does not collect the item's purchase price.

### How to set the numbers (we do NOT have real metrics yet)
The current values (base 1,000 Ks, 300 Ks/km, 1.3× surge, 15% commission) are **placeholders, not researched figures.** Derive the real ones from three inputs before launch:

1. **Driver economics (floor):** motorbike fuel + time. If a rider spends ~X Ks of fuel and wants ~Y Ks/hour, a typical 3 km / 12 min job must clear that. This sets the *minimum* fee.
2. **Customer willingness (ceiling):** what people in Dawei already pay informally (asking a friend/trishaw/current ad-hoc couriers). The fee must sit below this.
3. **Commission:** start low (10–15%) to attract drivers; the market reference is 15–25%. Too high and drivers leave or go off-platform.

> **Method:** run 10–20 real test deliveries at a trial price, ask drivers if it's worth it and customers if it's fair, then tune. There is no shortcut — the number is a market fact, not a design choice.

### All of these are admin-adjustable
`base_fare`, `base_km`, `per_km_rate`, `min_fee`, `max_fee`, `surge_multiplier` (+ window), and `commission_pct` all live in the **Admin → Pricing & zones** screen (A9) and are editable without a code change. This is deliberate so you can tune pricing from the field during the pilot.

---

## 6. MVP screen list

**Customer app**
1. Phone OTP login
2. Map home — "Where from? / Where to?" (two pins + landmark/phone/note)
3. Price preview + fee payment method (cash / KBZPay)
4. Confirm → "finding driver"
5. Driver assigned — track on map, call/chat driver
6. Delivered → confirm + rate

**Driver app**
1. Phone OTP login + KYC
2. Go online/offline toggle
3. Incoming job card (pickup, dropoff, distance, fee, item note) → accept/decline
4. Navigate to A → mark "picked up" (photo proof)
5. Navigate to B → mark "delivered" (photo/signature proof)
6. Earnings / cash-owed summary

**Admin (web — full operator dashboard, 14 screens)**
- Dashboard (KPIs) · Live dispatch map · Orders list + order detail
- Drivers list (suspend) · Driver KYC approval · Customers (block)
- Disputes & support · Pricing & zones · Payouts/commission reconciliation
- Promotions · Reports & analytics · Announcements/push · Settings (staff & roles)
- See [ui-ux.md §5b](ui-ux.md) for the full screen-by-screen breakdown.

---

## 7. Suggested tech stack (matches your machine)

- **Mobile:** **Flutter** (one codebase, Android-first for Myanmar; you already have Flutter + Android SDK installed).
- **Backend:** **Supabase** (Postgres + Auth + Realtime + Storage) — fastest path to MVP; or Firebase.
- **Maps:** see the dedicated map-data plan below.

### Maps in Dawei — plan + open question
**Status: UNVERIFIED.** I have not confirmed how good any provider's map/search data is for Dawei — this must be checked on the ground. The design is built to work *even if coverage is poor*:
- **Pin-drop is primary, address autocomplete is secondary.** Users move the map to drop A/B and add a landmark + phone. So the app works with just **base map tiles + GPS**, which all providers have for Dawei; it does not depend on rich street/address data.
- **Provider options:** (1) **Google Maps SDK** — best tiles + Places autocomplete, paid, check Dawei street detail; (2) **Mapbox** — cheaper, customizable, OSM-based; (3) **OpenStreetMap (free tiles)** — coverage depends on community mapping of Dawei.
- **Distance:** straight-line (Haversine) for v1 fare calc — needs no routing data. Add a routing API later for accurate road distance/ETA.
- **To verify before building:** open Google Maps + OSM for Dawei and judge whether streets/landmarks are mapped well enough for autocomplete to add value, or whether pin+landmark must carry everything.
- **Auth:** **Google / Gmail sign-in** (Google OAuth via Supabase Auth or Firebase Auth — no SMS cost, most Android users already signed into Google). Collect phone number once after first sign-in (drivers call it). Phone-OTP kept as an optional fallback for users without Google.
- **Push:** Firebase Cloud Messaging.

---

## 8. Biggest risks (non-technical)

1. **Two-sided chicken-and-egg:** no drivers → no orders → no drivers. Plan to **hand-recruit the first 10–20 Dawei drivers** (Viber/Facebook groups) before launch.
2. **Fee collection & trust** — fee paid cash to rider; commission settled with platform periodically.
3. **Fake orders / no-shows** — Google sign-in + a verified phone number on both sides.
4. **Map accuracy in Dawei** — pin + landmark + phone is the mitigation.
5. **Payments regulation** — charging only a delivery fee (no handling of goods payments) keeps money-handling risk low at launch.

---

## 9. Sources

- [Lalamove vs GrabExpress 2026 — EasyParcel](https://blog.easyparcel.com/my/lalamove-vs-grabexpress/)
- [Lalamove/GrabExpress/LBC worth it PH 2026 — Sulit](https://sulit.ph/lalamove-grabexpress-lbc-jt-padala-worth-it-philippines-2026/)
- [GrabExpress vs Lalamove for small shops — Android Malaysia](https://android.com.my/grabexpress-vs-lalamove-android-app-for-small-shops/)
- [On-Demand Food Delivery Backend Template — Back4App](https://www.back4app.com/templates/food-delivery-platform)
- [How to Build a Delivery App — Back4App](https://www.back4app.com/tutorials/how-to-build-a-delivery-app)
- [Database Design for a Food Delivery App — Medium](https://medium.com/@aftab4092/database-design-for-a-food-delivery-app-f66502ad8b13)
- [MongoDB Food Delivery Schema — OneUptime](https://oneuptime.com/blog/post/2026-03-31-mongodb-design-food-delivery-platform-schema/view)
- [Myanmar Payments Guide: Wave Money, KBZPay 2026 — Kaadxpay](https://www.kaadxpay.com/en/countries/myanmar)
- [Selling on Shopify in Myanmar: COD Market Guide 2026 — EasySellApp](https://easysellapp.com/en-eu/blogs/wiki/myanmar-ecommerce-cod-shopify-market-guide-2026)
- [MyanmarPay / MMQR — Wikipedia](https://en.wikipedia.org/wiki/MyanmarPay)
- [LLD: Taxi/Ride-Hailing Dispatch — Driver Matching & Surge](https://www.techinterview.org/post/3233465965/lld-taxi-dispatch/)
- [Design a Ride-Sharing Service Like Uber — HelloInterview](https://www.hellointerview.com/learn/system-design/problem-breakdowns/uber)
- [Design Uber Rider App: Location, Maps, Real-Time ETA — TechInterview](https://www.techinterview.org/post/3233474984/design-uber-rider-mobile-app/)
- [How Uber Works — Uber](https://www.uber.com/us/en/about/how-does-uber-work/)
