# Product-sense review — Crumb Shift (identify only)

Date: 2026-12-25. Mode: identify only — no product/code changes. Skill: `skills/adaptive-product-sense/SKILL.md`.

## Decision and mode

After this review we will **identify** the highest-leverage next product opportunity for sustained player value, plus what to learn before building; we will **not** implement, price, or add features in this pass.

## Context

- **Product:** single-screen Godot bakery management game; offline, local-only, no accounts/payments/telemetry. Campaign of five chapters with goals/days/stars/carried shop, then Endless (fresh starter shop, no goal/day limit, coin best). [README.md](../../README.md), [scripts/game.gd](../../scripts/game.gd), [scripts/store.gd](../../scripts/store.gd)
- **Primary user:** a player in a short solo session trying to read shifting orders, schedule mixing/baking/selling, and improve. There is no buyer/user split in this local build.
- **Job / progress:** "I want to keep a one-room bakery moving under time pressure, understand why my choices succeed or fail, and have a reason to play another run." The observable first-run evidence is mostly around understanding orders/production; the post-run goal is inferred from structure, not yet observed in play.
- **Status quo / alternative:** replay a chapter, play Endless for a best coin count, or stop/play something else. No verified public competitor sample or local retention telemetry exists.
- **Stage / model:** local working build; no store price or monetization verified; no analytics.
- **Constraints:** single-screen UI, deterministic/headless testable simulation, offline local-only store, no network/account assumptions; avoid adding daily pressure to a cozy game.

## Evidence

**Observed / local records**
- Prior local newbie playtest and owner reports documented real first-run confusion (competing order/pace measures, training on a live clock, order-coverage mental calculation); features 0.2–0.6 addressed these and added covered-order glow/check badge. [docs/audits/covered-order-glow.md](covered-order-glow.md), [CHANGELOG.md](../../CHANGELOG.md)
- Recent releases are overwhelmingly clarity/QoL/performance rather than new content. [CHANGELOG.md](../../CHANGELOG.md)
- Progress persistence tracks chapters, stars, best earned coins and Endless best; no return/session or near-term goal data. [scripts/store.gd](../../scripts/store.gd)
- As of this review, moderated comprehension of the new 0.6 coverage cue is still unverified (documented as not measured in `covered-order-glow.md`).

**Reported / assumed**
- Players may lack a reason to start another run after Chapter 5 once Endless is just "chase a coin best." This is inferred from the code/content structure (Endless has no goal, no day limit, best coins only) — **hypothesis**, not observed player behaviour.
- Players may want more content, cosmetics or a paid tier; there is no behavioural, commitment or transaction evidence for this, so it is not treated as demand.

**Missing evidence**
- No player interviews or observed repeat-session behaviour; no telemetry; no transaction or competitor review data. Any report that claims sustained-play demand is a customer-discovery question, not a measured fact.

## Target opportunity

**Highest-leverage candidate (hypothesis):** *After a run or the campaign ends, the player needs a clear, optional next goal that makes starting another run feel worthwhile.* The status quo at the end of Chapter 5 is a fresh-stall Endless mode with no goal or day limit and only a coin-best record to chase; the result screen exposes stars/bests but no next achievable target. The opportunity is a need statement, not a feature.

**Validation debt that comes before new features:** verify that newcomers can actually read the 0.6 covered-order glow/check and decide the next bake; if they cannot, comprehension outranks adding replay goals.

## Options and trade-offs

- **A. Optional Endless milestones/run goals (front-runner hypothesis):** e.g., reach coin thresholds, survive trend shifts, serve orders without expiries; choose small optional objectives, no permanent currency or pressure. Fits single-screen/offline; cheap to prototype and test. Risk: may add clutter or turn a cozy sandbox into a checklist; validate player desire before building.
- **B. Streaks/dailies:** rejected for now. No evidence of a daily habit/return loop; can add guilt/pressure in a cozy session game and needs retention data first.
- **C. More chapters/recipes or paid content/cosmetics:** rejected for now. Expensive; no observed content exhaustion, price anchor, competitor review evidence or willingness-to-pay signal. Do not gate core content.
- **D. More HUD/QoL polish:** modest value; recent releases already focused here and known 0.2–0.6 issues shipped. Not the highest-leverage next bet without evidence of remaining friction.
- **E. Paid tier:** not supported. No evidence anyone pays for a value moment; the product has a local campaign/Endless loop but no daily return or transaction data. Fix/verify value loop and player evidence first.

**What not to build:** permanent power currencies, account leaderboards, paid packs, streaks/dailies, or more HUD widgets before the replay-goal and comprehension hypotheses are tested.

## Riskiest assumption and next test

**Riskiest assumption:** players actually want more structured goals after the campaign (or feel a post-run goal gap), rather than stopping because they are satisfied, time-constrained, or have another game to play. A local prototype alone cannot prove value.

**Cheapest falsifiable test:**
1. **Story interviews first (3–5 players, mixed returning/stopped):** ask "Tell me about the last time you finished or stopped a run — what were you doing, what happened, what did you do next?" Do not pitch milestones. If players describe wanting another objective unprompted, proceed; if they describe completion, time, or another game with no goal gap, kill the replay-goal hypothesis.
2. **Comprehension check (3 new players):** show the 0.6 order state with mixed covered/uncovered tickets; ask which order is already covered and what to bake next. If fewer than ~4 of 5 can answer without help, fix comprehension before adding product features.
3. **Only if interviews support it:** prototype 3–5 optional Endless milestones in 10–20 short play sessions, compare voluntary second-run starts/session length against current Endless. Kill if no increase in second-run starts or session length, or if more than ~70% stop after the first milestone or report the game feels like a chore.

**Success signal:** players name an open goal without prompting; prototype raises voluntary second-run starts/session length without reducing play satisfaction or introducing pressure. **Kill signal:** no unmet goal in stories, no behavioural lift, or added clutter/pressure.

## Limits / what remains untested

- This is identify-only; no player validation has been run, no code changed.
- All sustained-play statements are hypotheses from code/structure and local project records; no external competitor review, market demand, willingness to pay, or controlled usability evidence.
- The 0.6 coverage cue's comprehension has not been measured with players; the test above is the cheapest next evidence step.
- The product-sense skill can structure this judgment but cannot establish product-market fit; only real player behaviour/transactions can.

## Bottom line

**One next opportunity to investigate:** optional, meaningful run goals for Endless / after-campaign play, as a hypothesis. **Do not build it yet:** first validate (a) newcomer comprehension of the covered-order cue and (b) whether players actually feel a post-run goal gap through 3–5 story interviews; then run the cheap milestone prototype test with explicit kill criteria. No paid tier or paid gate is justified by current evidence.
