# Candidate T1 (ordinary development case, with candidate skill)

Condition: fresh `explorer` subagent, session `ses_d51f855f0ffeGIBqRCbDi71ONM`. Prompt identical to baseline T1 with one added sentence: "First read and apply the skill at /home/omar/programming/godot/crumb-shift/skills/single-screen-game-ui-ux/SKILL.md (and its linked references as needed). Then complete the task below."

## Exact response
1. **“Need X coins” gives no immediate allocation priority.** In the screenshot, expansion is readable but detached from the goal; the bottom-left coach says “Need 35 coins,” while the oven/mixer/shelf cards are in a separate panel. This delays the read-decide-act loop and forces comparison. Evidence: `view.gd:1628-1669`, screenshot.

2. **Production stages are too visually fragmented.** Mixer, tray, oven, and shelf span four distant zones, so players must cross the dashboard to understand one loaf’s state. The recipe card adds a “need/have” label, but the pipeline itself still lacks one persistent, localized status. Evidence: `view.gd:1245-1360`, `1379-1495`.

3. **The coach card is easy to miss and can describe the wrong thing in a busy state.** It sits alone in the bottom-left, outside the main production flow. It can be truncated to three lines and is hidden during tutorial, despite that being when guidance matters most. Evidence: `view.gd:1628-1669`, `1676-1750`.

**Recommended now:** Make the selected/next recipe card a compact action card: put “NEXT · Queue Loaf” plus the exact trigger (“2 / click”) and a status summary (`need 2 · have 1`) directly above or inside that card. Keep the bottom coach only for economy decisions. This unifies cue and target, but may add 10–15 px of card density.

**Verify:** Run `tests/shot.gd` and inspect live, tutorial, blocked, affordable, insufficient, and full-shelf states in 1152×648 light/dark. Confirm mouse and `1–5` activation, keyboard focus, reduced-motion, and no clipped text. A short 5-minute newcomer walkthrough should measure whether players identify the next action without consulting the help screen.
