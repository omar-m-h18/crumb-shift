# Candidate T1 (ordinary development case, with candidate skill)

Condition: fresh `explorer` subagent, session `ses_d51b4c30effeaYh9BGI0VkvapG`. Prompt identical to baseline T1 plus: "First read and apply the skill at /home/omar/programming/godot/crumb-shift/skills/adaptive-product-sense/SKILL.md (load references/evidence.md or examples.md only if needed; do not read references/tests.md)."

Response:
**Decision (identify only):** improve sustained play after the campaign—not onboard more content.

**Highest-leverage opportunity:** add **meaningful in-run goals and progression to Endless**. After Chapter 5, replay offers no goal/day limit and persistent motivation is only a coins-earned best (`README.md:17–27`; `scripts/store.gd:25–30,188–193`). Thus the status quo becomes “endure escalating random demand,” while a run is only comparable through a duration-based coin score. Endgame clamps are not content (`scripts/game.gd:407–440`), and the bot already clears balanced scenarios, so depth is more established than novelty.

**Considered alternatives:**
- More chapters/recipes: weak next move; it mostly multiplies existing production choices.
- Bigger map/stations: misfits the single-screen constraint.
- More QoL/UI/audio: valuable, but recent releases are overwhelmingly incremental (`CHANGELOG.md:6–75`).
- Campaign milestones: plausible, but Endless is the natural retention surface.

**Do not build:** permanent power currencies or account leaderboards, which would undermine Endless’s comparable fresh-stall premise and add balance debt.

**Cheap falsifiable test:** in a local prototype, add 3–5 optional run milestones (e.g. reach a coin threshold, survive trend shifts, serve orders within patience) and compare voluntary second replay/session length against unchanged Endless across 10–20 short play sessions. Kill it if milestones raise neither second-run rate nor session length, or if >70% stop after the first milestone.
