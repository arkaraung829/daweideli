# DaweiDeli — Database Schema

PostgreSQL migrations for Supabase. Run **in order** in the Supabase SQL editor
(or via `supabase db push` once the CLI is linked).

| # | File | What it creates |
|---|------|-----------------|
| 001 | `helpers.sql` | `update_updated_at_column()`, `haversine_km()` distance |
| 002 | `profiles.sql` | `profiles` (extends `auth.users`), auto-create on Google sign-up |
| 003 | `drivers.sql` | `drivers` — KYC, live location, commission ledger |
| 004 | `pricing_zones.sql` | Admin-adjustable pricing + seeded **Dawei City** zone + `quote_fee()` |
| 005 | `orders.sql` | `orders` (A→B, delivery-fee-only) + `status_events` audit trail |
| 006 | `functions.sql` | `create_order`, `accept_order`, `advance_order_status`, `cancel_order`, `rate_and_complete` |
| 007 | `rls.sql` | Row Level Security on all tables + `is_staff()` |
| 008 | `realtime.sql` | Realtime on orders / status_events / drivers (live tracking) |

## Design notes
- **Money** is `BIGINT` kyats (smallest unit) — no floats for money.
- **All mutations go through SECURITY DEFINER functions** (006); tables are otherwise locked by RLS (007). This keeps business rules in one place and prevents clients from forging status/fees.
- **Delivery fee only** — there is no item-price / COD column anywhere.
- **Fare** = `base_fare + per_km_rate * max(0, distance - base_km)`, clamped to min/max, × surge. Distance is straight-line `haversine_km` (good for city v1; swap for a routing API later).
- **Driver matching** (v1): app queries online, KYC-approved drivers near the pickup and offers the job; `accept_order` uses a row lock so the first accept wins.

## Defaults seeded (Dawei, research-backed — tune in Admin)
base 1,000 Ks · first 2 km included · +300 Ks/km · min 1,000 / max 4,000 · commission 0% · no surge.
