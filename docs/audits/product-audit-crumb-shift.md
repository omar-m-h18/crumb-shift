# Product audit — Crumb Shift

Date: 2026-12-25. Mode: identify only (no product/code changes). Skill: `product-audit`.

## 1. Decision

**After this audit we will identify — not build or price — the next product opportunity worth investigating for Crumb Shift, and we will not recommend a paid feature or gate until there is behavioural and transaction evidence.**

This is a build-priority / evidence-gap audit on a free local game, not a pricing exercise. The skill's paid-tier rules (R6/R7/R8) are applied as gates and stop conditions, not as a mandate to add a subscription.

## 2. App facts from the code (not the pitch)

- **Product:** one-room bakery management game in Godot 4.7; single-player, local, no accounts, no network/payment code found in `scripts/` (`store.gd` writes local `ConfigFile` settings/progress/run only).
- **Price:** no store price or purchase path exists in this repository; **price not verified / not applicable** to this local build.
- **Feature list (read from `README.md`, `CHANGELOG.md`, and scripts):**
  - five-chapter campaign with coin goals, day limits, reputation, stars, carried shop (oven slots, mixer speed, shelf space, unlocked recipes), goal/flow scaling with carried demand (`scripts/game.gd:12-53, 298-350`);
  - Endless mode unlocked after Chapter 5, fresh starter stall, no goal/day limit, best coins only (`scripts/game.gd:307-310`; `scripts/store.gd:29-30,188-193`);
  - HOT/FADING trend shifts, order tickets with patience/payout, reputation loss, stale shelf stock; mixer → tray → oven → shelf pipeline;
  - a protected five-step practice tutorial and clickable NEXT STEP coach;
  - HUD clarity: served counters, `need/have`, expiry/stale split, countdowns, covered-order glow/check badge (`CHANGELOG.md` 0.2–0.6);
  - menus/settings (dark mode, sound, fullscreen, reduce motion, speed), What's New/changelog, autosave/resume, one-time tips, keyboard/WASD navigation.
- **Local persistence:** settings, chapter best stars/earned, Endless best, tutorial flags, carried shop, one mid-run snapshot (`scripts/store.gd:18-35, 130-163, 220-269`). No analytics, telemetry, session counts or transaction records.

## 3. Alternative set

- **Status quo / non-consumption:** a player with no Crumb Shift can simply keep playing something else, replay a game they own, or do nothing. The local build is not listed on a store with a public review corpus in this repository.
- **Competitor evidence:** none collected or claimed. The category has cozy/management games broadly, but without a real player shortlist or public review sample any competitor would be a phantom competitor. I therefore do not use competitor-failure evidence, and the competitor-dependent scorecard fields are marked untestable rather than invented.
- **Confidence:** this is the skill's "no real competitors / reachable user evidence" boundary; the audit still works on status quo and local behaviour, but cannot establish willingness to pay or competitor failure.

## 4. Behaviour evidence available

| Evidence | Source | What it actually supports | Limit |
| --- | --- | --- | --- |
| Product owner reported having to mentally calculate which waiting orders were already being fulfilled vs missed, risking under/over-baking | Local project report recorded in `docs/audits/covered-order-glow.md` | A real, dated struggle in the order-production loop; it motivated the covered-order glow | One owner report; no frequency or sample |
| Earlier local newbie playtest found competing order/pace measures, unprotected training on the live clock, and unclear failure attribution (recorded in project history and `docs/audits/covered-order-glow.md`) | Newbie playtest audit, 2026-12-23 | Newcomer comprehension/feedback was a real problem; fixes shipped in 0.2–0.6 | Small/single playtest; not re-run with moderators; no measured comprehension result |
| Recent releases are mostly clarity/QoL, not new content | `CHANGELOG.md` 0.1–0.6 | The team has been addressing clarity debt; this is not evidence that players want more content | Output history, not player behaviour |
| Local store records only best scores/stars/progress, no return/session/payment data | `scripts/store.gd:18-35,130-193` | The app currently cannot observe repeat sessions or willingness to pay | Absence of instrumentation is not itself demand |

**Evidence assessment (Product-audit R3):** the only dated, concrete behaviour is around first-run/order clarity and was addressed by shipped features. There is no behavioural or transaction evidence yet for a new paid feature, content demand, or repeat-session goal.

## 5. Convert complaints into opportunities (no solution named in the need)

1. **Closed / recently addressed:** "While orders are waiting, I need to know which ones my current production covers so I do not under- or over-bake." The covered-order glow (0.6) and order/coach clarity (0.1–0.5) address this. **Not an open next opportunity**; remaining gap is validation with real newcomers, not a new feature.
2. **Hypothesis, not yet behaviour-backed:** "After a run/chapter ends, I need a reason or clear next goal to start another run." Structural clue: five chapters, Endless locked behind Chapter 5, Endless has only a coin-best record (`scripts/game.gd:12-53,307-310`; `scripts/store.gd:29-30,188-193`). No player report or observed second-session behaviour yet.
3. **Hypothesis, not yet behaviour-backed:** "When I stop playing, I need to understand what would make my next run better / different." No direct local report; result screens now report counts, but no observation of whether that changes behaviour.
4. **Rejected for now:** "Add more content/paid packs." No evidence anyone has exhausted or would pay for extra chapters/recipes; the code/structure alone does not establish demand. This is expensive and fails the behaviour gate.

## 6. Candidate scorecard (paid/gated candidates considered)

Score 0–2 per `product-audit`; Q1 (behaviour evidence) and Q2 (not table stakes) are gates. Q4/Q6 untestable because there is no verified competitor/review/price sample.

| Candidate | Q1 behaviour | Q2 not table stakes | Q3 frequency | Q4 competitor failure | Q5 who pays | Q6 price anchor | Q7 falsifiability | Q8 trust cost | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Extra chapter/recipe pack (paid) | 0 — no player describes workaround or paying | 1 — extra content is not core loop but not proven a valued outcome | 0/1 — only after finishing current content; unobserved | untestable | 0 — no segment identified | 0 — not verified | 1 — prototype/interview possible but expensive | 2 — gating optional content does not break core | **Fails Q1/Q5; do not build/price** |
| Endless run goals / score structure (product hypothesis, not paid) | 0 — inferred from structure only | 1 — run structure is beyond core but maybe table stakes for replay | 1 — replay surface; unobserved | untestable | 0 — no paid segment | 0 — none | 2 — cheap local prototype/playtest | 2 — optional | **Hypothesis only; test cheaply before building** |
| Cosmetics/theme pack (paid) | 0 — no one mentions or spends on it | 2 — clearly optional | 0/1 — unknown | untestable | 0 | 0 | 1 | 2 | **Fails Q1/Q5/Q6; reject** |
| Daily challenge/streak (growth loop) | 0 — no daily return behaviour observed | 1 — contested; could become core loop pressure | 0 — no daily habit evidence | untestable | 0 | 0 | 1 | 1 — can pressure/penalize | **Do not add; no return loop first** |

Per the skill's rules: no candidate clears the evidence gate, so the honest output is **no paid feature to build or charge for now**, and fix the evidence gap before choosing one. No table-stakes/reliability feature (tutorial, save/resume, controls, order feedback) should be gated.

## 7. One next test (cheap and falsifiable)

**Target opportunity to explore (hypothesis):** after a run/chapter, a new/returning player lacks a clear next goal or reason to start another run.

**Next evidence step (no code required):**
1. Recruit 3–5 players who have played Crumb Shift at least once (mix of people who returned and people who stopped); use story-based questions: "Tell me about the last time you finished or stopped a run. What were you doing before, what happened, and what did you do next?" Do not pitch features.
2. Observe 3 first-time players through the current tutorial and first run; ask them to point to an uncovered order and say what they would bake next. Record whether they hesitate or misread urgency/practice/coverage.
3. If the story interviews show a recurring post-run goal gap, prototype 3–5 optional Endless milestones (coin threshold, trend-shift survival, served-without-expiry) and compare second-run starts/session length against current Endless in 10–20 short sessions.

**What would falsify each hypothesis:**
- If players describe stopping because of time, other games, or satisfaction with the 5-chapter arc, and no one asks for a next goal, **do not build Endless progression or a retention loop**.
- If 3+ of 5 new players cannot correctly identify covered/uncovered orders or the next bake despite the 0.6 cues, **fix comprehension before adding any new product feature**.
- If players complete the campaign but no one can name a paid outcome they would buy or no one commits (pilot/pre-order/price choice), **do not price or gate Crumb Shift**; keep the core free.

**Success/stop rule before any build:** at least 3 of 5 interviewed players describe the same post-run struggle unprompted, and a prototype milestone test increases voluntary second-run starts or session length versus a control without suppressing core play; otherwise stop and record the negative result.

## 8. Verification and limits

- Traceable claims come from this repo's `README.md`, `CHANGELOG.md`, `scripts/game.gd`, `scripts/store.gd`, and `docs/audits/covered-order-glow.md`; no external competitor review count, exact quote or price is invented.
- This audit is identify-only: no code, settings or content changed.
- It cannot establish demand or willingness to pay; only real player behaviour/transactions can. The next step above is designed to produce that evidence cheaply.
