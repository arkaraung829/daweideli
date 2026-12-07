# DaweiDeli — Flows (end-to-end)

> Every flow, money path, state, and edge case for the app.
> Read this with [ui-ux.md](ui-ux.md) (screens) and [research.md](research.md) (data model).
> Last updated: 2026-12-06

---

## 0. Roles

| Role | Who | App |
|------|-----|-----|
| **Customer** | Person who needs something delivered A→B | Customer app |
| **Driver** | Person on a motorbike who delivers | Driver app |
| **Sender** | Person/shop at point A (often the customer themselves) | no app in v1 — contacted by phone |
| **Receiver** | Person at point B (often the customer themselves) | no app in v1 — contacted by phone |
| **Admin** | Operator running DaweiDeli | Admin web |

> In the simplest case the **customer = sender = receiver** (e.g. "pick up my laptop from home and bring it to my office"). Phone numbers on A and B handle the cases where they're different people.

---

## 1. Core principle: it's always one-way A → B

The driver never returns to A. The trip is: **go to A → pick up → go to B → hand over → done.** The driver then takes the next job from wherever they are. Only *money* may be settled afterward (see §3) — never a physical round trip.

---

## 2. Customer flow (happy path)

```
1. Open app ─ map centered on current location
2. Tap "Where to deliver?"
3. Set Pickup (A): current location / type address (autocomplete) / pin  + phone + note
4. Set Drop-off (B): type address (autocomplete) / pin                    + phone + note
5. Tap "Confirm points"
6. See route, distance, delivery fee
7. Choose how to pay the fee (cash to rider / KBZPay)
8. Tap "Find a driver"
9. "Finding driver…" (radar)
10. Driver matched → see name, rating, plate, ETA
11. Track driver on map  (call / message available)
12. Status updates: driver arriving → picked up → in transit → delivered
13. Confirm receipt / auto-confirmed by driver proof
14. Rate driver (+ optional tip)
15. Done — receipt saved to history
```

## 2b. Driver flow (happy path)

```
1. Open app → KYC approved → "Go online"
2. Receive job card (A, B, distance, fee, item note, 15s timer)
3. Accept
4. Navigate to A → call sender if needed
5. "Arrived & Picked up"  → take PHOTO proof
6. Navigate to B → call receiver if needed
7. "Delivered"  → take PHOTO / signature proof
   (collect the delivery fee in cash, unless already paid by KBZPay)
8. Job closes → earnings + commission-owed updated
9. Back online for next job
```

---

## 3. Money flow (delivery fee only)

**The app charges a delivery fee and nothing else.** It does **not** collect the item's purchase price (no cash-on-delivery for goods). If the item was bought from a shop, the customer and that shop settle the price **themselves, outside the app** (pay in advance, or the customer pays the shop directly). DaweiDeli just moves the item from A to B.

```
Customer pays:   delivery fee only
Paid how:        cash to the rider at hand-over,  OR  KBZPay/Wave (manual QR)
Driver collects: the delivery fee (if cash)
Platform:        takes a commission %  (e.g. 15%) of the fee
Return trip?     No.   Money back to sender?  No — there is none.
```

### Commission & settlement (v1, simple)
- Platform takes a **commission %** (e.g. 15%) of each delivery fee.
- When the fee is paid **in cash** to the driver, the driver keeps the fee and **owes the platform the commission** → settled periodically (cash deposit / weekly). Track `driver.commission_owed`.
- When the fee is paid by **KBZPay/Wave** to the platform (later), the platform pays the driver the fee minus commission. v1 can simply ask the customer to pay the rider cash and keep settlement manual.

> **Why no COD for goods?** It removes the driver fronting cash, per-driver cash limits, disputes over item prices, and money-handling/regulatory risk. The app stays a pure courier — far simpler and safer for launch.

---

## 4. Order state machine

```
            ┌──────────── cancel (customer, pre-match, free) ──────────┐
            ▼                                                           │
 [created] ─► [searching] ─► [matched] ─► [driver_arriving] ─► [picked_up]
                    │             │               │                  │
                    │ no driver   │ driver        │ cancel (fee?)    │
                    ▼ (timeout)   ▼ cancels        ▼                  ▼
               [no_driver]   [searching]       [cancelled]      [in_transit]
                                                                      │
                                                                      ▼
                                                                 [delivered]
                                                                      │
                                                                      ▼
                                                                 [completed]
                                            (failure branch) ─► [failed]
```

| State | Meaning | Who sets it |
|-------|---------|-------------|
| `created` | Order built, not yet searching | system |
| `searching` | Looking for a driver | system |
| `no_driver` | Timed out, none found | system |
| `matched` | Driver accepted | driver |
| `driver_arriving` | Driver heading to A | driver/auto |
| `picked_up` | Item collected at A (photo) | driver |
| `in_transit` | Heading to B | auto |
| `delivered` | Handed over at B (photo) | driver |
| `completed` | Customer confirmed / auto after N min | system |
| `cancelled` | Called off | customer or driver |
| `failed` | Receiver absent, item refused, etc. | driver + admin |

Every transition writes a `StatusEvent` (append-only) with time + GPS → full audit trail, offline-safe.

---

## 5. Edge cases & rules

| Situation | Handling (v1) |
|-----------|---------------|
| No driver found | After ~2 min → `no_driver`, offer retry or cancel (free) |
| Customer cancels **before** pickup | Free (pre-match) / small fee if driver already en route |
| Customer cancels **after** pickup | Charged delivery fee; driver returns item? → phone-coordinate (rare) |
| Driver cancels after accepting | Order re-enters `searching`; repeated cancels hurt driver rating |
| Receiver not at B / won't pay | Driver calls; if unresolved → `failed`, admin reviews, driver keeps proof |
| Wrong/undeliverable address | Driver calls sender/receiver using stored phone; admin can edit B |
| Customer won't pay the fee at B | Driver marks dispute; both proofs + timeline go to admin |
| Item too big for motorbike | v1 motorbike only — note size in item note; v2 adds vehicle tiers |
| Payment dispute | Both photo proofs + status timeline shown to admin |
| Poor GPS / offline | Status events queue locally, sync when back online |

---

## 6. Notifications (push)

| Event | Customer gets | Driver gets |
|-------|--------------|-------------|
| Driver matched | "Ko Aung is coming 🏍" | "New job accepted" |
| Driver arriving | "Driver near pickup" | — |
| Picked up | "Your item is on the way" | — |
| Delivered | "Delivered ✅ — please rate" | "Job complete, +2,000 Ks" |
| No driver | "No driver found, try again" | — |
| New job available | — | "New job 3.2 km · 2,000 Ks" |

---

## 7. Trust & safety (v1 minimum)

- **Google / Gmail sign-in** for both customer and driver (phone-OTP fallback optional). A **phone number is still collected once** after first sign-in because drivers call the sender/receiver and COD is coordinated by phone.
- **Driver KYC**: NRC/ID photo + selfie + plate, admin-approved before going online.
- **Photo proof** at pickup and delivery.
- **In-app call** (masked number if possible) so neither party must share their real number permanently.
- **Ratings** both directions; low-rated drivers flagged to admin.
- **No item-cost collection** — the app only handles the delivery fee, so drivers never front or carry large customer cash.
