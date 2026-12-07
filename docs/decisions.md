# DaweiDeli — Locked v1 Decisions

> Confirmed with the founder on 2026-12-06. These lock the scope for the first build/pilot.

| Area | Decision |
|------|----------|
| First customers | General public (anyone in Dawei) |
| Driver supply | Founder onboards riders they know personally |
| Payment | **Cash only** (pay the rider). Wallets = v2 |
| Platform | Android + iOS together (Flutter) |
| Sign-in | **Google only** (no phone-OTP fallback in v1) |
| Maps | Google Maps base map; **pin-drop + landmark primary**, address autocomplete OFF |
| Service area | **Dawei city only** |
| Vehicles | **Motorbike only** |
| Commission | Admin-adjustable; **default 0%** at launch |
| Pricing | **Flat** (no surge in v1); numbers are placeholders, tuned in field |
| Driver KYC | NRC + selfie + plate number |
| Operations | Founder + 1–2 helpers; admin staff roles enabled |
| Legal | Business registered / in progress |
| Budget | Keep near-free (free tiers) |

## In v1
Customer, rider, and admin apps per [ui-ux.md](ui-ux.md) — happy paths + all edge/error states.

## Deferred to v2+
KBZPay/Wave digital payments · address autocomplete · surge pricing · multi-stop & scheduled delivery · car/tricycle vehicle tiers · rich in-app chat · new cities/townships · B2B accounts · food-menu add-on.

## Still to validate in the pilot (not design decisions — market facts)
- Real delivery-fee numbers (floor from rider economics, ceiling from willingness to pay)
- Commission % that keeps riders happy
- Actual Google/OSM map quality in Dawei (whether autocomplete is worth enabling)
