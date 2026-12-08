# DaweiDeli Driver

The separate **driver** app (bundle `com.daweideli.driver`). Shares `../dawei_common`
with the customer app (`../flutter_app`). Driver-only: sign in → register (auto-
approved) → go online + live GPS → accept jobs → photo-proof pickup/delivery → earnings.

## Run
```bash
cd flutter_driver_app
flutter create . --platforms=android,ios   # first time only (generates native folders already present)
./run.sh
```
Keys live in `env.json` (gitignored). OAuth deep-link scheme: `daweideli-driver://login-callback`.
