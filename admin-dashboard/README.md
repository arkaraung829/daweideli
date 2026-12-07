# DaweiDeli — Admin Dashboard (Next.js)

Operator console connected to the live Supabase project (service-role, server-side).

## Run
```bash
cd admin-dashboard
npm install
npm run dev     # http://localhost:3000  (password in .env.local)
```
`.env.local` (gitignored) holds SUPABASE_URL, SUPABASE_SERVICE_ROLE, ADMIN_PASSWORD.

## Pages
- `/login` — password gate (cookie session, protected by middleware)
- `/dashboard` — live KPIs (active orders, drivers online, completed today)
- `/dashboard/orders` — recent orders
- `/dashboard/drivers` — drivers + **KYC approve/reject** (writes live)
- `/dashboard/pricing` — **edit pricing** (base fare, per-km, commission — live)

## Notes
- Uses the service-role key server-side (bypasses RLS) — standard for an operator console.
- Password gate is simple for the pilot; harden (Supabase admin auth + 2FA) before wide use.
