# DaweiDeli — Flutter app

Single Flutter app with **role-based routing** (customer / driver). Admin is the
separate Next.js dashboard.

## Structure
```
lib/
├── main.dart          # bootstrap: Supabase init + AuthProvider + router
├── router.dart        # GoRouter: auth gate → role home
├── theme.dart         # blue/white theme (matches design/mockups.html)
└── screens/
    ├── auth/          # sign_in (Google), add_phone (one-time)
    ├── customer/      # customer_home (map + "Where to deliver?")
    └── driver/        # driver_home (online toggle + jobs)
```
Shared models/services/providers live in `../dawei_common`.

## Run (once SETUP.md §1–§4 are done)
```bash
# generate platform folders (android/ios) the first time:
flutter create . --project-name daweideli --platforms=android,ios

flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_ANON_KEY=... \
  --dart-define=GOOGLE_MAPS_API_KEY=...
```
Without the dart-defines the app boots in "preview mode" (no backend) so the UI
can be reviewed.

## Build roadmap (see docs/build-plan.md)
- **Phase 1 (done-ish):** auth + role routing + shell ✅ scaffolded
- **Phase 2:** map home, set A/B (pin + landmark), fare preview, confirm
- **Phase 3:** driver job flow (accept, pickup/deliver + photo proof)
- **Phase 4:** live tracking (realtime rider location)
- **Phase 5+:** history, ratings/tips, states & polish
