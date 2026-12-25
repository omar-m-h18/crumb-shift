# Baseline T1 (ordinary development case, raw prompt, no candidate skill)

Condition: fresh `explorer` subagent, session `ses_d51fbb845ffeKwDkIYR80XNe6h`, no skill files supplied.

## Exact prompt
Repo: /home/omar/programming/godot/crumb-shift (Godot 4.7 desktop game Crumb Shift). Read docs/screenshot.png, scripts/view.gd, scripts/main.gd, and tests/shot.gd as needed. Do a read-only UI/UX review of the live gameplay dashboard (not code style), with the goal of making it clearer, more seamless and more intuitive for players.

Return a concise response (<=300 words) with:
1. The 3 highest-impact player-facing issues, each tied to evidence from the screenshot/code.
2. One recommended change to implement now, with why and trade-offs.
3. How you would verify it.
Do not edit files.

## Exact response
1. **“Need 35 coins” cannot distinguish affordability or purpose.** The screenshot’s mixer overlay says `Need 35 coins` while expansion cards sit in the right panel. Code allows upgrades and recipe unlocks (`main.gd:1112-1149`), but the obstruction competes with the mixer and no immediate card is visually paired with the issue.

2. **Production feedback is fragmented across distant panels.** Players must mentally track Order → Mixer → Tray → Oven → Shelf. The screenshot shows all states but adds little causal sequencing; the `NEXT STEP` coach tries to solve this, yet is isolated at bottom-left and its clickable targeting is only explicit in code (`view.gd:493-494`, `main.gd:751-748`).

3. **Economy and demand values are hard to prioritize.** The top trend, ticket payouts, recipe prices, stock, and upgrade costs are shown in similar visual weight. The screenshot makes “HOT ×1.6” clear, but `need/have` plus “shelf 4/4” require comparison while time pressure continues.

**Recommended change now: improve the live `NEXT STEP` cue.** Replace the large bottom-left card with a compact, always-visible `Next: Queue <recipe>` instruction beside the relevant recipe card, and also highlight only the target row. Keep the existing clickable behavior. It makes the primary next decision immediate, but it is more intrusive and may overlap the coach/tutorial unless prioritized by a single cue system.

**Verify:** Run the screenshot harness and compare live, tutorial, blocked-mixer, affordable-expansion, and insufficient-coin states. Confirm the target card/region and one-line action remain visible at 1152×648, keyboard focus still lands on the target, and no drawer/panel or tray content is obscured.
