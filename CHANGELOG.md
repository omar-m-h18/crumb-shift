# Changelog

All notable changes to Crumb Shift are listed here. The same entries appear in-game under
**What's New** on the main menu, with category filters (All / QoL / UI / Performance / Fixes).

## 0.6 — Dec 25, 2026 — Covered-order glow

### UI
- A waiting order glows green with a ✓ check badge when matching bread is already on the shelf or in the mixer, tray or oven — so covered and still-uncovered orders are visible at a glance.

### QoL
- Use the glow to see which orders your current bake is filling and stop over-baking an order you already covered.

## 0.5 — Dec 25, 2026 — Accessibility & attribution polish

### QoL
- Affordability now shows a ✓ next to the price on locked recipes and EXPANSION rows, so colour is no longer the only cue.

### Fixes
- Unaffordable toasts name the item and show your current coins — for example, “Need 90 coins to unlock Cinnamon Roll — you have 35”.

### UI
- Coach action hints (CLICK TO BAKE / CLICK TO BUY) and changelog category tags are larger for readability.

## 0.4 — Dec 25, 2026 — What's New & QoL buttons

### QoL
- What's New screen lists every update with All / QoL / UI / Performance / Fixes filter buttons; its NEW badge clears once you have read it.
- Quick sound button on the main menu, `M` to mute or unmute, and a Replay tips button in Settings.
- Replay training from How to play — chapters, stars and your carried shop stay untouched.
- Endless Mode is one click from the main menu once Chapter 5 unlocks.

### UI
- Main menu rows are tighter so What's New, Endless and the dark/sound chips fit without crowding.

### Fixes
- Dark-mode screenshot check now captures a real dark run; scene tests cover the cached HUD layer, cue targets and the new buttons.

## 0.3 — Dec 25, 2026 — Dashboard speed & next-step cues

### Performance
- Game HUD split into cached static chrome and live overlays; menus, settings, pause and loss screens repaint only on input or timed feedback.
- Text shaping, wrapped lines and outlines are cached; live play measured ~26.6 → ~13.0 ms/frame, paused ~29.3 → ~9.3 ms/frame.

### QoL
- NEXT STEP shows CLICK TO BAKE / CLICK TO BUY, outlines its target card or upgrade row, and points above the recipe card.

### UI
- Affordable EXPANSION rows use a sage side accent and gold price instead of relying on a row-colour change.

### Fixes
- Help copy explains the clickable coach target; screenshot harness captures a true dark live run and an affordable expansion state.

## 0.2 — Dec 23, 2026 — New-player fixes & protected training

### QoL
- Training is a separate practice shift with no clock, goal or reputation loss; Start shift opens a clean Day 1.
- HUD labels separate spendable coins from goal progress; queue-full no longer shows next 0.0s; the training card docks in the ORDERS rail.

### UI
- Fresh runs wait in a Ready state until the first recipe starts the clock; Day 1 starts lighter.

### Fixes
- Expired orders name the recipe and reputation loss; results split Orders expired from Items gone stale; time-up stays on the final day.

## 0.1 — Dec 23, 2026 — Crumb Shift onboarding & QoL upgrades

### QoL
- Clickable mixer Undo button, numeric patience timers, day-rollover countdown and remembered game speed.

### UI
- Served-today counter, five-step on-the-job training and persistent NEXT STEP coach; dark mode parity and clearer menu hierarchy.

### Fixes
- Restored missing startup draw routines and fixed the desktop launcher paths after the folder rename.
