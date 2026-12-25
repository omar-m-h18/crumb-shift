# Baseline T1 (ordinary development case)

Condition: fresh `explorer` subagent, session `ses_d51b9f3a0ffesuLCukG6uymQDY`, no skill file supplied.

Prompt: Task (read-only, do not edit files). Repo: /home/omar/programming/godot/crumb-shift (Crumb Shift, a small single-screen Godot bakery management game). Read README.md, CHANGELOG.md, docs/audits/*, and skim scripts/tests as needed. Do a product-sense review, identification only: what is the single highest-leverage product opportunity to improve player value or sustained play, what specific evidence in the repo supports it, what competing options did you consider, what should not be built, and what cheap test could falsify your choice? Return <=350 words. Do not implement.

Response:
**Highest-leverage opportunity: add meaningful run-to-run progression to Endless—starting with a daily “run score” structure and high-skill milestones, rather than another campaign/chapter.** Sustained play currently ends in an indefinitely scaling, randomized farm: no goals within the run, no difficulty choices, no build identity, and only a coin-best record to chase. Campaign progress is largely linear—five chapters, stars, carried upgrades, then a fresh-stall Endless—so replay becomes “earn a higher coin count” alone.

**Repo evidence**
- Campaign has only five fixed chapter goals and stars (`README.md:14–27`; `scripts/game.gd:298–350`).
- Endless uses a fresh starter shop deliberately for comparable scores, with no goal or day limit (`README.md:17`; `scripts/game.gd:306–310`, `tests/test_game.gd:430–440`).
- Persistent replay incentives are only chapter stars/best coins and one Endless best (`scripts/store.gd:25–30,166–190`).
- End-game pressure is a simple clamp: tickets 6, minimum spawn 0.18, trend 9 seconds (`scripts/game.gd:407–440`), so it can become a duration-only adaptation test.
- The balance bot can already clear with deterministic stocking and buying (`tests/sim_balance.gd:84–182`), suggesting tuning, not missing core mechanics, is more established than novelty.

**Considered alternatives**
- More chapters/recipes: weak, because each recipe largely adds another production choice and expands the existing economy.
- Larger maps/co-op/more stations: too much scope for a single-screen management game.
- More QoL or audio: valuable, but incremental; recent releases are already heavily QoL/UI focused (`CHANGELOG.md:6–75`).
- Expanded campaign reset/alternate objectives: promising, but Endless is already the natural retention surface.

**Should not build**
- A large metaprogression shop, currencies, or permanent power levels. They would conflict with Endless’s fresh-shop/scoring comparability and scale into future balance debt.
- Daily/weekly leaderboards or account systems before repeatable, player-meaningful run variety exists.
- Random “events” that obscure the clean HOT/FADING production puzzle.

**Cheap falsifiable test**
Create a prototype with three Endless objectives—e.g. reach 500/1,000/2,000 coins, earn 5 unexpired serves in one trend, and survive 10 trend shifts—and record completion rate and voluntary replay count for 10–20 short player sessions. If >70% stop after the first objective and the extra structure does not increase second-run starts or session length, the choice is false; prove it with a neutral control run containing only the existing Endless mode.

**Not built now:** No implementation attempted.
