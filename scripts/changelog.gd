extends RefCounted
## In-game changelog shown on the What's New screen (and mirrored in CHANGELOG.md).
## Newest entry first; category values are the filter buttons.

const ENTRIES: Array = [
	{
		"version": "0.6",
		"id": "2026-12-25-covered-glow",
		"date": "Dec 25, 2026",
		"title": "Covered-order glow",
		"items": [
			{"cat": "UI", "text": "A waiting order glows green with a ✓ check badge when matching bread is already on the shelf or in the mixer, tray or oven — so covered and still-uncovered orders are visible at a glance."},
			{"cat": "QoL", "text": "Use the glow to see which orders your current bake is filling and stop over-baking an order you already covered."},
		],
	},
	{
		"version": "0.5",
		"id": "2026-12-25-skill-polish",
		"date": "Dec 25, 2026",
		"title": "Accessibility & attribution polish",
		"items": [
			{"cat": "QoL", "text": "Affordability now shows a ✓ next to the price on locked recipes and EXPANSION rows, so colour is no longer the only cue."},
			{"cat": "Fixes", "text": "Unaffordable toasts name the item and show your current coins — for example, “Need 90 coins to unlock Cinnamon Roll — you have 35”."},
			{"cat": "UI", "text": "Coach action hints (CLICK TO BAKE / CLICK TO BUY) and changelog category tags are larger for readability."},
		],
	},
	{
		"version": "0.4",
		"id": "2026-12-25-qol",
		"date": "Dec 25, 2026",
		"title": "What's New & QoL buttons",
		"items": [
			{"cat": "QoL", "text": "What's New screen lists every update with All / QoL / UI / Performance / Fixes filter buttons; its NEW badge clears once you have read it."},
			{"cat": "QoL", "text": "Quick sound button on the main menu, M to mute or unmute, and a Replay tips button in Settings."},
			{"cat": "QoL", "text": "Replay training from How to play — chapters, stars and your carried shop stay untouched."},
			{"cat": "QoL", "text": "Endless Mode is one click from the main menu once Chapter 5 unlocks."},
			{"cat": "UI", "text": "Main menu rows are tighter so What's New, Endless and the dark/sound chips fit without crowding."},
			{"cat": "Fixes", "text": "Dark-mode screenshot check now captures a real dark run; scene tests cover the cached HUD layer, cue targets and the new buttons."},
		],
	},
	{
		"version": "0.3",
		"id": "2026-12-25-dashboard",
		"date": "Dec 25, 2026",
		"title": "Dashboard speed & next-step cues",
		"items": [
			{"cat": "Performance", "text": "Game HUD split into cached static chrome and live overlays; menus, settings, pause and loss screens repaint only on input or timed feedback."},
			{"cat": "Performance", "text": "Text shaping, wrapped lines and outlines are cached; live play measured ~26.6 → ~13.0 ms/frame, paused ~29.3 → ~9.3 ms/frame."},
			{"cat": "QoL", "text": "NEXT STEP shows CLICK TO BAKE / CLICK TO BUY, outlines its target card or upgrade row, and points above the recipe card."},
			{"cat": "UI", "text": "Affordable EXPANSION rows use a sage side accent and gold price instead of relying on a row-colour change."},
			{"cat": "Fixes", "text": "Help copy explains the clickable coach target; screenshot harness captures a true dark live run and an affordable expansion state."},
		],
	},
	{
		"version": "0.2",
		"id": "2026-12-23-newbie",
		"date": "Dec 23, 2026",
		"title": "New-player fixes & protected training",
		"items": [
			{"cat": "QoL", "text": "Training is a separate practice shift with no clock, goal or reputation loss; Start shift opens a clean Day 1."},
			{"cat": "UI", "text": "Fresh runs wait in a Ready state until the first recipe starts the clock; Day 1 starts lighter."},
			{"cat": "Fixes", "text": "Expired orders name the recipe and reputation loss; results split Orders expired from Items gone stale; time-up stays on the final day."},
			{"cat": "QoL", "text": "HUD labels separate spendable coins from goal progress; queue-full no longer shows next 0.0s; the training card docks in the ORDERS rail."},
		],
	},
	{
		"version": "0.1",
		"id": "2026-12-23-onboarding",
		"date": "Dec 23, 2026",
		"title": "Crumb Shift onboarding & QoL upgrades",
		"items": [
			{"cat": "QoL", "text": "Clickable mixer Undo button, numeric patience timers, day-rollover countdown and remembered game speed."},
			{"cat": "UI", "text": "Served-today counter, five-step on-the-job training and persistent NEXT STEP coach; dark mode parity and clearer menu hierarchy."},
			{"cat": "Fixes", "text": "Restored missing startup draw routines and fixed the desktop launcher paths after the folder rename."},
		],
	},
]

const FILTERS: Array = ["All", "QoL", "UI", "Performance", "Fixes"]


static func latest_id() -> String:
	return String(ENTRIES[0]["id"])


static func latest_version() -> String:
	return String(ENTRIES[0]["version"])
