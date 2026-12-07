# DaweiDeli — UI/UX Proposal

> Based on the proven **"map stage + bottom sheet"** pattern used by Uber, Grab, Bolt, inDrive, Lalamove.
> Goal: dead-simple A→B booking that works for **first-time, low-literacy, one-handed, Burmese-speaking** users on mid-range Android phones.
> Last updated: 2026-12-06

---

## 1. Design principles

1. **Map is the stage.** Full-screen map; everything else floats on top in a bottom sheet. (Industry standard — Uber/Grab/Bolt/inDrive/Lalamove all use it.)
2. **Progressive disclosure.** Show only what matters *right now*. Map + "Where to?" at launch → fare appears only after A & B are set → driver info only after match.
3. **Thumb-first.** Primary actions live in the **bottom third** of the screen. Tap targets ≥ 48dp.
4. **Pin + landmark, not addresses.** Dawei has poor street data — users drop a pin and add a landmark + phone number instead of typing an address.
5. **Price up front, always.** Never let a user confirm without seeing the delivery fee first. The app charges **only a delivery fee** — it does not collect the item's purchase price (sender & customer settle that themselves).
6. **Forgiving flow.** Let users edit A, B, or payment without restarting.
7. **Burmese-first, icon-supported.** Every action pairs an icon with Burmese (Unicode) text so it reads even at a glance.

---

## 2. Navigation model

Single-activity, **stacked bottom sheets over one persistent map** for the whole booking flow. No tab bar during booking. A small profile/menu button sits top-left; order history and wallet live behind it.

```
Launch ─► Home (map + Where to?)
            │
            ▼
      Set A & B ─► Price & Vehicle ─► Confirm ─► Finding driver
                                                      │
                                                      ▼
                                             Driver assigned (track)
                                                      │
                                                      ▼
                                         Picked up ─► In transit ─► Delivered ─► Rate
```

---

## 3. Customer app — screen wireframes

### 3.1 Home
```
┌─────────────────────────────┐
│ ☰                        🔔 │
│                             │
│        [ MAP VIEW ]         │
│        📍 you are here       │
│                             │
│                             │
├─────────────────────────────┤
│  📦  ဘယ်ကိုပို့မလဲ?           │  ← "Where to?" primary bar
│      Where to deliver?      │
│                             │
│  🕑 Recent:  Myoma Market   │
│  🕑          Dawei Hospital  │
└─────────────────────────────┘
```
Collapsed bottom sheet. Tapping the bar expands to location entry.

### 3.2 Set pickup (A) & drop-off (B)
```
┌─────────────────────────────┐
│ ←   Set pickup & drop-off   │
│                             │
│        [ MAP + PIN ]        │
│           📍 (drag)          │
│                             │
├─────────────────────────────┤
│ 🟢 A  Pickup                │
│     [ Shwe Taung St ____ ]  │
│     📞 phone   📝 note       │
│                             │
│ 🔴 B  Drop-off              │
│     [ Tap to set on map  ]  │
│     📞 phone   📝 note       │
│                             │
│   [     Confirm points   ]  │  ← full-width bottom button
└─────────────────────────────┘
```
User drags map to position the pin (easier than typing in Dawei). Landmark text + phone + optional note per point.

### 3.3 Price & vehicle
```
┌─────────────────────────────┐
│ ←   A → B                   │
│        [ MAP w/ route ]     │
│        🟢━━━━━━━🔴 3.2 km    │
├─────────────────────────────┤
│  🏍  Motorbike      2,000 Ks│  ← selected (v1 = bike only)
│      ~12 min · up to 10kg   │
│  ─────────────────────────  │
│  💵 Pay fee with  Cash/KBZ ▾ │
│  Distance            3.2 km │
│  ─────────────────────────  │
│  Delivery fee        2,000 Ks│
│  TOTAL               2,000 Ks│
│                             │
│   [   Find a driver   ]     │
└─────────────────────────────┘
```

### 3.4 Finding driver → assigned
```
┌─────────────────────────────┐
│        [ MAP ]              │
│     🔎 radar animation      │
├─────────────────────────────┤        after match:
│  Finding a nearby driver…   │   ┌─────────────────────────────┐
│  ●●● (cancel)               │   │  🏍  Ko Aung · ⭐4.8          │
└─────────────────────────────┘   │  1A/2345 · Honda             │
                                   │  Arriving in 4 min           │
                                   │  [ 📞 Call ]  [ 💬 Message ] │
                                   │  Status: driver arriving     │
                                   └─────────────────────────────┘
```

### 3.5 Live tracking (status progresses)
```
┌─────────────────────────────┐
│     [ MAP: driver moving ]  │
│      🏍 ───► 🟢 ───► 🔴      │
├─────────────────────────────┤
│  ● Picked up ✓              │
│  ● In transit  (now)        │
│  ○ Delivered                │
│  Ko Aung · ⭐4.8   📞  💬     │
└─────────────────────────────┘
```

### 3.6 Delivered → rate
```
┌─────────────────────────────┐
│        ✅ Delivered!         │
│   Paid 7,000 Ks (cash)      │
│                             │
│   Rate Ko Aung              │
│   ⭐ ⭐ ⭐ ⭐ ⭐              │
│   [ Add tip (optional) ]    │
│                             │
│   [        Done        ]    │
└─────────────────────────────┘
```

---

## 4. Driver app — screen wireframes

### 4.1 Online toggle (home)
```
┌─────────────────────────────┐
│  Ko Aung      Today: 24k Ks │
│        [ MAP ]              │
│                             │
│     ┌───────────────────┐   │
│     │   🟢  GO ONLINE   │   │  ← big toggle
│     └───────────────────┘   │
└─────────────────────────────┘
```

### 4.2 Incoming job card
```
┌─────────────────────────────┐
│   NEW JOB · ⏱ 15s           │
│   🟢 Myoma Market (A)        │
│   🔴 Dawei Hospital (B)      │
│   3.2 km · ~12 min          │
│   Fee 2,000 Ks              │
│   📝 Handle with care        │
│  [ Decline ]   [ ACCEPT ]   │
└─────────────────────────────┘
```

### 4.3 Job in progress
```
┌─────────────────────────────┐
│     [ MAP + nav to A ]      │
├─────────────────────────────┤
│  Go to pickup (A)           │
│  📞 Call sender             │
│  [  📷 Arrived & Picked up ] │  ← photo proof
└─────────────────────────────┘
        ▼ then
│  [  📷 Delivered to B     ] │  ← photo/signature proof
```

---

## 5. Design system

### Colors (blue / white)
Clean **blue on white** — trustworthy, familiar (matches the Google sign-in look), and high-contrast in sunlight. Green/red are kept only as *functional* colors for map pins and delivered/cancel states.

| Token | Hex | Use |
|-------|-----|-----|
| `primary` | `#1976D2` (blue) | buttons, active pins, brand |
| `primary-dark` | `#0D47A1` (deep blue) | pressed states, headers, admin sidebar |
| `accent` | `#2979FF` (bright blue) | "Find driver", key CTAs, highlights |
| `success` | `#2E9E5B` (green) | delivered, pickup pin (A) — functional only |
| `danger` | `#E5484D` (red) | drop-off pin (B), cancel — functional only |
| `surface` | `#FFFFFF` | bottom sheets, cards |
| `bg` | `#F3F7FC` (blue-tinted white) | app background |
| `text` | `#13233A` / `muted #64748B` | copy |

### Typography
- **Burmese:** Noto Sans Myanmar (Unicode — NOT Zawgyi).
- **Latin/numerals:** Inter or Noto Sans.
- Scale: H1 22 / H2 18 / Body 16 / Caption 13. Min body 16 for readability on cheap screens.

### Core components
- **Bottom sheet** with 3 states: collapsed (peek) / half / full — the spine of the whole app.
- **Full-width bottom button** (56dp) for the single primary action per screen.
- **Pin markers:** 🟢 A (green), 🔴 B (red), 🏍 driver (blue).
- **Status stepper:** dots (requested → picked up → in transit → delivered).
- **Driver card:** photo, name, rating, plate, call + message.

### Iconography & accessibility
- Every button = icon + Burmese label.
- Tap targets ≥ 48dp; primary actions in bottom third (one-handed use).
- High contrast; works in bright outdoor sunlight (common use context).

---

## 5b. Full screen inventory

Every screen the two apps need for v1, grouped. Screens already wireframed above are marked ✎.

**Customer app**
| # | Screen | Purpose |
|---|--------|---------|
| C0 | Splash / language pick | MM / EN toggle, logo |
| C1 | Google sign-in | "Continue with Google" (phone sign-in as fallback) |
| C1b | Add phone (once) | After first Google login, collect phone (drivers call it) |
| C2 | Home (map) ✎ | Current location + "Where to deliver?" |
| C3 | Set A (search/autofill) ✎ | Current location / typed address w/ autocomplete / pin |
| C3b | Confirm A & B on map ✎ | Adjust pin + landmark + phone + note each |
| C4 | Price & vehicle ✎ | Delivery fee + pay-with (cash / KBZPay) |
| C5 | Finding driver ✎ | Radar, cancel |
| C6 | Driver found / assigned ✎ | The "driver found" moment — radar (C5) swaps inline into this card: name, rating, plate, ETA, call/message |
| C7 | Live tracking ✎ | Status stepper + driver on map |
| C8 | Delivered & rate ✎ | Receipt, stars, optional tip |
| C9 | Order history | Past orders, tap → receipt |
| C10 | Order detail / receipt | Full breakdown + both proof photos |
| C11 | Profile / menu | Name, phone, saved places, language, help, logout |

**Driver app**
| # | Screen | Purpose |
|---|--------|---------|
| D0 | Google sign-in | Same as customer (phone fallback) |
| D1 | KYC / registration | ID photo + selfie + plate + vehicle → pending approval |
| D2 | Pending approval | "We're reviewing you" waiting state |
| D3 | Home / go online ✎ | Online toggle + today's earnings |
| D4 | Incoming job ✎ | Job card with 15s timer, accept/decline |
| D5 | Go to pickup ✎ | Nav to A, call sender, "Picked up" + photo |
| D6 | Go to drop-off | Nav to B, call receiver, "Delivered" + photo |
| D7 | Job complete | Earnings for this job, cash collected summary |
| D8 | Earnings / cash owed | Daily/weekly totals, commission owed to platform |
| D9 | Profile | Rating, vehicle, KYC status, logout |

**Admin web** (full operator dashboard — 14 screens)
| # | Screen | Purpose |
|---|--------|---------|
| A1 | Dashboard | KPIs: active orders, drivers online, deliveries, fees, commission, avg time + 7-day chart |
| A2 | Live dispatch | Map of active orders + online drivers; manually assign an unmatched order |
| A3 | Orders (list) | Filter by status, search, see customer + driver + fee |
| A4 | Order detail | Full timeline, both proof photos, reassign driver / contact / cancel |
| A5 | Drivers (list) | All drivers, status, rating, job count; suspend/reactivate |
| A6 | Driver approval (KYC) | Review NRC + selfie + plate, approve/reject pending drivers |
| A7 | Customers | Search by name/phone, order count, block |
| A8 | Disputes & support | Failed deliveries / complaints; open to see proofs + timeline, resolve |
| A9 | Pricing & zones | base_fare, per_km, surge window, commission, service-area polygon |
| A10 | Payouts / commission | Each driver's commission_owed on cash fees, mark settled, export |
| A11 | Promotions | Create/manage promo codes (discount, usage, active/ended) |
| A12 | Reports & analytics | Deliveries, revenue, completion %, charts, CSV export |
| A13 | Announcements | Send push to customers/drivers; history of sent messages |
| A14 | Settings (staff & roles) | Invite staff, assign roles (owner/dispatcher/support); app config |

---

## 5c. Detailed screen specs (key screens)

Format per screen: **elements · states · interactions · empty/error.**

### C1 — Google sign-in
- **Elements:** logo, **"Continue with Google"** button (white, Google "G"), "— or —", secondary "Sign in with phone" (fallback), terms line.
- **States:** idle → Google account chooser → authenticating → success/error.
- **Interactions:** tap → Google OAuth flow → returns with name + email + avatar.
- **Errors:** cancelled chooser → back to idle; no network → retry hint.
- **Note:** same screen reused by driver app (role inferred from / chosen on first sign-in).

### C1b — Add phone (one-time, first login only)
- **Why:** Google gives us identity, but **the driver must call the sender/receiver** to coordinate pickup/drop-off — so a phone number is still required.
- **Elements:** avatar + name + verified email (read-only), `+95` phone field, "Save & continue".
- **States:** shown only when `user.phone` is empty; skipped on later logins.
- **Validation:** valid Myanmar mobile format; can't proceed without it.

### C3 — Set A (three ways to pick a location)
A location (both A and B use this same picker) can be set **any** of three ways:
1. **🎯 Use my current location** — one tap, fills from GPS (fastest for "pick up from where I am now").
2. **🔎 Type an address / landmark** — search field with **autocomplete** (Google Places / Mapbox). Suggestions appear as you type, ranked by distance; tap one to fill.
3. **🗺 Drop a pin on the map** — fallback for places with no address data (common in Dawei).
- **Elements:** search field, "Use my current location" row, live autocomplete list (with distance + saved/recent places), "Drop a pin" button.
- **States:** empty → typing (suggestions) → selected.
- **Interactions:** typing debounces → shows predictions; selecting one jumps to C3b to confirm/adjust.
- **Note:** saved places ("Home", "Office") and recents appear at the top for one-tap reuse.

### C3b — Confirm A & B on map (+ landmark note)
- **Elements:** map with a **center-locked pin** (move the map, pin stays centered) to fine-tune the exact spot; A & B summary fields each with 📞 phone + 📝 note ("red gate", "call on arrival").
- **States:** setting A → setting B → both set (button enables).
- **Validation:** B must differ from A; phone optional but recommended; can't continue until both set.
- **Dawei adaptation:** even when an address autofills, the pin + landmark note + phone make it findable where street data is weak.

### C4 — Price & vehicle
- **Elements:** route line + distance; vehicle row (motorbike only v1, selected); **pay-fee-with selector (Cash / KBZPay)**; fee breakdown; "Find a driver" CTA.
- **States:** calculating fee (skeleton) → ready; surge badge if active.
- **Interactions:** change fee payment method inline; edit A/B via back without losing data.
- **Rule:** total = delivery fee only. The app does **not** collect the item's purchase price — sender & customer settle that themselves. Never block confirm without showing the fee.

### C6/C7 — Assigned + tracking
- **Elements:** driver card (photo, name, ⭐, plate, vehicle), ETA, call + message, **status stepper** (arriving → picked up → in transit → delivered), live driver marker.
- **States:** each status updates stepper + map + push notification.
- **Interactions:** call (masked), quick-reply messages, cancel (with fee warning if post-pickup).
- **Safety:** show plate prominently so customer verifies the right driver.

### D1 — Driver KYC
- **Elements:** steps — ID/NRC photo, selfie, plate number, vehicle type, (optional) license; progress indicator; submit.
- **States:** draft → submitted → pending → approved/rejected (with reason).
- **Interactions:** camera capture with on-screen guides; can't go online until `approved`.

### D4 — Incoming job
- **Elements:** A + B labels, distance/ETA, **delivery fee**, item note, 15s countdown ring, Accept/Decline.
- **States:** offered → accepted / declined / expired.
- **Interactions:** Accept routes to D5; decline/expire returns driver to idle, job re-offered to next driver.

### D8 / A5 — Earnings & commission reconciliation
- **Driver (D8):** today/week earnings, # jobs, **commission owed** (15% of fees paid to the driver in cash), "how to settle" note.
- **Admin (A5):** table of drivers × `commission_owed`, mark-settled action, export.
- **Note:** this only exists because the delivery *fee* can be paid in cash to the driver. There is **no item-cost (COD) collection** anywhere.

---

## 5d. Global interaction rules
- **One primary action per screen** (the bottom button). Secondary actions are ghost/text.
- **Back never destroys data** — A/B/payment persist when navigating back to edit.
- **Everything cancellable** until pickup; post-pickup cancel warns about the fee.
- **Push + in-app** for every status change (see flows.md §6).
- **Offline tolerance:** actions queue and sync; driver proof photos cached locally first.
- **Loading = skeletons**, not spinners, on map/price screens.
- **Numbers always show "Ks"** and use Myanmar digit grouping.

---

## 5e. States & edge cases (business-ready "unhappy paths")

Every screen above is a happy path. These states are required for launch — missing them is what generates support tickets. All are mocked in `design/mockups.html` (States section).

**Customer**
| # | State | Behaviour |
|---|-------|-----------|
| S1 | Location permission prompt | Ask on first use; explain why (set pickup, find drivers) |
| S2 | Permission denied | Blocked screen → "Open Settings" / "Enter address manually" |
| S3 | No driver found | After search timeout → retry or cancel (free) |
| S4 | Cancel — reason picker | Reasons list; warn a fee may apply if driver en route |
| S5 | Cancelled confirmation | Clear "no charge / book again" |
| S6 | Offline / no internet | Full-screen + reconnecting toast; queue actions |
| S7 | Empty order history | First-time state with a "make your first delivery" CTA |
| S8 | Loading skeletons | Fare calc & map load — skeletons, never blank/spinner |
| S9 | Payment error | Toast + retry / "pay cash instead" |
| S10 | Notifications / inbox | What the 🔔 bell opens — status, delivered, promos |
| S11 | Surge pricing | Amber "busy time ×1.3" badge + surged fee shown before confirm |
| S12 | Tip picker | Preset + custom amounts; "100% goes to rider" |

**Driver**
| # | State | Behaviour |
|---|-------|-----------|
| S13 | KYC rejected | Reason + "resubmit" path (D2 was pending-only) |
| S14 | Idle / no jobs | Online but waiting — hint where demand is |
| S15 | Report a problem / cancel | Reason list (no-show, item not ready…) + call support |
| S16 | Settle commission | Pay platform via KBZPay, upload screenshot, admin confirms |

**Admin**
| # | State | Behaviour |
|---|-------|-----------|
| S17 | Admin login | Email + password, staff-only, 2FA |

---

## 6. What to skip in v1 (avoid over-building)
- ❌ Multi-stop routing
- ❌ Scheduled / later delivery
- ❌ In-app wallet & card payments (fee paid cash to rider, or manual KBZPay/Wave QR)
- ❌ Vehicle tiers (motorbike only to start)
- ❌ Chat beyond a few canned quick-replies + call button

Add these in v2 once there's real demand and driver supply.

---

## 7. Sources
- [Building an Uber-Style Home Screen (map + "Where To?" + bottom sheet) — Medium](https://medium.com/@ramadan123sayed/building-an-uber-style-home-screen-in-jetpack-compose-full-screen-map-where-to-d0693fe115d7)
- [How Uber Designs Its UI: The Base Design System — superdesign.dev](https://superdesign.dev/blog/uber-design-system)
- [Designing with Bottom Sheets — Medium](https://medium.com/@arianacao18/ui-ux-critique-through-the-lens-of-practical-ui-patterns-for-design-systems-2b8e88bd71fc)
- [Lalamove UI/UX Case Study — Medium](https://medium.com/design-bootcamp/lalamove-ui-ux-case-study-d8000c4415b1)
- [Lalamove App Redesign for Better UX — Dribbble](https://dribbble.com/shots/14284996-Lalamove-App-Redesign-for-Better-UX)
- [Mobile Navigation UX Best Practices 2026 — Design Studio](https://www.designstudiouiux.com/blog/mobile-navigation-ux/)
- [Delivery app design (part 2) — Mobivery](https://mobivery.com/en/delivery-app-design-part-2-design/)
