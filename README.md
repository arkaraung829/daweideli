# DaweiDeli

On-demand **A → B courier / delivery app** for **Dawei, Myanmar**.

Pick a pickup point (A) and a drop-off point (B), see the price up front, and get matched with a nearby driver — Uber-*ride* style, but carrying an item (food / parcel / documents) instead of a passenger. **No menus, no item catalog.**

## Status
🌱 Planning / research phase.

## Docs
- [docs/build-plan.md](docs/build-plan.md) — **research-backed build plan**: findings (maps/economics/pricing/regulation), architecture reuse, phased roadmap, setup checklist.
- [docs/decisions.md](docs/decisions.md) — locked v1 scope decisions.
- [docs/research.md](docs/research.md) — competitor analysis, Myanmar market notes, data model, pricing logic, MVP screens, tech stack, and risks.
- [docs/flows.md](docs/flows.md) — end-to-end flows: customer & driver journeys, **money flows (COD)**, order state machine, edge cases, notifications, trust & safety.
- [docs/ui-ux.md](docs/ui-ux.md) — UI/UX proposal: design principles, full screen inventory, detailed per-screen specs, wireframes, design system, and v1 scope.
- [design/mockups.html](design/mockups.html) — visual, openable HTML mockups of **all 55 screens** (14 customer · 10 driver · 14 admin · 17 states/edge-cases).

## Quick summary
- **Model:** crowdsourced courier (like Lalamove / Grab Express / Borzo).
- **First market:** Dawei.
- **Payments v1:** Cash on Delivery first; KBZPay / Wave Pay / MMQR later.
- **Suggested stack:** Flutter + Supabase + Maps SDK.
