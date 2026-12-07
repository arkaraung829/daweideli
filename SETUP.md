# DaweiDeli — Setup (Phase 0)

Steps to stand up the backend + keys. Items marked **(you)** need your login/billing;
I can do the rest once these exist.

## 1. Supabase (database + auth + storage + realtime)
- **(you)** Create a project at supabase.com (free tier). Region: Singapore (closest).
- Copy the **Project URL** and **anon key** (Settings → API) — the apps need them.
- Run the migrations in `database-schema/migrations/` **in order** (SQL editor), or link the
  Supabase CLI and `supabase db push`.
- Create a **Storage bucket** `proofs` (public read) for KYC + delivery proof photos.

## 2. Google sign-in (auth)
- **(you)** In Google Cloud console, configure the **OAuth consent screen**.
- Create OAuth **client IDs**: Web (for Supabase), Android (needs the app's SHA-1), iOS (bundle id).
- In Supabase → Auth → Providers → **Google**: paste the Web client ID + secret.

## 3. Google Maps
- **(you)** Enable **Maps SDK for Android** + **Maps SDK for iOS** and **enable billing**.
- Create an API key, restrict it to those SDKs + your app ids.
- (Places Autocomplete stays OFF for v1 — pin-drop is primary.)

## 4. Firebase (push notifications + realtime fallback)
- Project `daweideli` already exists (used for hosting).
- **(you)** Add Android + iOS apps → download `google-services.json` / `GoogleService-Info.plist`.
- Enable **Cloud Messaging**.

## 5. Store accounts (for release — not needed to develop)
- **(you)** Google Play Console ($25 one-time).
- **(you)** Apple Developer ($99/yr) — only if shipping iOS now. Suggest Android-first.

## 6. Local dev prerequisites
- Flutter SDK (installed), Android Studio + an emulator or a real phone.
- `supabase` CLI (optional) for migrations.

---

## What's already done
- ✅ Monorepo skeleton (`flutter_app/`, `dawei_common/`, `admin-dashboard/`, `database-schema/`, `supabase/`)
- ✅ Full database schema (migrations 001–008) — see `database-schema/README.md`
- ✅ Research-backed pricing defaults seeded for Dawei
- ✅ Public proposal site + 55 screens + PDFs
- ✅ **Supabase connected** — project `DaweiDeli` (ref `yughlparibupwgrsfvga`, Mumbai).
  All migrations applied, `proofs` storage bucket created, keys wired into
  `flutter_app/env.json` (gitignored). Run with `./flutter_app/run.sh`.

## Still needed to finish auth + maps
- ⏳ **Google OAuth**: create client IDs in Google Cloud, then paste the Web
  client id/secret into Supabase → Auth → Providers → Google. (Sign-in won't
  work until this is done.)
- ⏳ **Google Maps**: create a Maps API key (billing on) and put it in
  `env.json` → `GOOGLE_MAPS_API_KEY` to replace the placeholder map.
- ⏳ **Firebase**: add Android/iOS apps + enable FCM for push.

## Next (once §1–§4 exist)
1. Copy & adapt the reusable `canteen_common` services into `dawei_common`.
2. Scaffold the Flutter app (Google sign-in → booking → tracking).
3. Fork the CanteenPay admin shell into `admin-dashboard/`.
