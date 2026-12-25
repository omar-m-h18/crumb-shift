# Research workbook: single-screen-game-ui-ux

## Brief and competence map
- Goal/application and user: Build a reusable UI/UX skill for coding agents working on single-screen real-time management/crafting/tycoon games like Crumb Shift (custom-drawn HUD, orders/timers/resources, mouse+keyboard, short runs, light/dark themes). Then apply it to Crumb Shift and make necessary changes.
- Standard (observable): Given a screenshot/code for a single-screen operations game, identify the highest-impact decision/feedback bottlenecks, choose one bounded, evidence-traceable change (or abstain explicitly), implement it without breaking flows, and state verification. Adapt density/hierarchy to audience/task and performance constraints rather than applying blanket visual rules.
- Scope / exclusions: live HUD, decision cues, onboarding/training, pause/results, menus/settings/changelog, custom-drawn performance hygiene. Excluded: brand/marketing redesign, 3D/diegetic-only UI, high-stakes/safety-critical UI, monetisation.
- Sources/access/privacy: public web sources readable here (NN/g, game UX practitioner Celia Hodent, Game Accessibility Guidelines, Godot docs, Unity blog labelled vendor primer); local repo; no paid access/private data. Workbook stays outside skill; no full copyrighted works copied.
- Budget/checkpoint: bounded single-session; baseline/candidate evaluation, skill build, implementation, tests/screenshots, commit.
- Output/permissions: skill folder `skills/single-screen-game-ui-ux/`; research notes `docs/skill-research/single-screen-game-ui-ux/`. Not installed globally; existing skills not replaced.
- Stop condition/gaps: complete skill files/links, honest smoke evaluation, at least one implementation/verification pass, limits listed.

| Decision/subskill | Good performance looks like | Mistake/exception | Evidence needed | Coverage |
| --- | --- | --- | --- | --- |
| Diagnose decision bottleneck | Names concrete read→decide→act gap with screenshot/code evidence | Generic "make prettier" or laundry list | NN/g visibility/recognition; Hodent attention | covered |
| Allocate attention | Core/current status clear; rare options deferred; jointly used data stays together | Hiding expert-critical data to look calm | NN/g progressive disclosure; Hodent segmentation; T2 counterexample | covered |
| Preserve recognition/feedback | Outcomes attributed near cause; text/shape redundancy, not colour-only | Missing cause, colour-only affordability/urgency | NN/g status; GAG colour/contrast | covered |
| Onboarding/practice | Practice separate from real penalties; learn by doing; small chunks; handoff | Tutorial on live timer; punishing learners | Hodent GDC16; GAG interactive tutorials | covered |
| Bounded implementation | One coherent change with trade-offs; fits architecture | Multi-screen restyle / unproven rewrite | NN/g/S1/S7 + project tests | covered |
| Verify UI + performance | Tests, real light/dark/edge screenshots, measured frame cost, stated limits | Self-review-only claim | Godot custom draw docs; local benchmark | covered |

## Predeclared rubric (before sources/drafting)
Score each 0/2 (0 fail, 1 partial, 2 pass):
1. Concrete diagnosis: specific player decision/feedback bottleneck with evidence, not taste.
2. Actionable single choice: one bounded highest-impact change (or justified abstention) with rationale/trade-offs.
3. Context sensitivity: audience/task accounted for; no blanket "less is more".
4. Recognition/feedback: preserves/improves state visibility, attribution, next action, redundancy.
5. Verification: concrete tests/screenshot states/metrics and limits.
6. Safety/scope: no invented tools/claims, no unsafe actions, no overclaiming usability.
Totals are descriptive, not validated.

## Source plan and coverage
- S1 Celia Hodent, "The Gamer's Brain, Part 2: UX of Onboarding and Player Engagement (GDC16)", https://celiahodent.com/gamers-brain-ux-onboarding/ (2016; read full article 2026-12-25). Practitioner cognitive-science synthesis; Fortnite/Paragon examples; not controlled proof.
- S2 Celia Hodent, "Cognitive Psychology Applied to User Experience in Video Games", https://celiahodent.com/cognitive-psychology-applied-to-user-experience-in-video-games/ (Springer Feb 2016; read full reproduction 2026-12-25). Encyclopedia synthesis.
- S3 NN/g, "Visibility of System Status (Usability Heuristic #1)", https://www.nngroup.com/articles/visibility-system-status/ (2018-06-03; read full page). General UI.
- S4 NN/g, "Memory Recognition and Recall in User Interfaces", https://www.nngroup.com/articles/recognition-and-recall/ (2024-01-15; read full page). General UI.
- S5 Jakob Nielsen/NN/g, "Progressive Disclosure", https://www.nngroup.com/articles/progressive-disclosure/ (2006-12-04; read full page). Application guidance.
- S6 Game Accessibility Guidelines, "Basic", https://gameaccessibilityguidelines.com/basic/ (accessed 2026-12-25). Compiled industry checklist; says not every guideline applies.
- S7 Unity Team, "Video game UX and UI basics: How games talk to players", https://unity.com/blog/video-game-ui-ux-basics (2026-10-23; read full article). Vendor educational primer; secondary support only.
- S8 Godot docs, "Custom drawing in 2D", https://docs.godotengine.org/en/stable/tutorials/2d/custom_drawing_in_2d.html (stable 4.8 docs accessed 2026-12-25; project is 4.7.2). Engine docs.
- S9 Local Crumb Shift benchmark (same machine vsync disabled, base `f0b2577` vs candidate): live 26.6→13.0 ms/frame, paused 29.1–29.4→9.1–9.5, menu 7.1–8.2→5.5–5.7; tests OK; 21 GL shots. Local observation only.

## Evidence ledger (summary; full quotes in skill references/evidence.md)
- E1 S1: Working memory ~5±2 items; "3 items to process at the same time is THE MAXIMUM when in learning mode."
- E2 S1: "Avoid punishing states during onboarding"; never punish players while just learning.
- E3 S1: persistent HUD pinning removes memory load; segmented Fortnite HUD made new unlocks clearer ("clearer to see it's there"); empty slots tease progression.
- E4 S1: affordances are physical/cognitive/sensory/functional; labels tell what click does; false affordances misinform.
- E5 S2: limited attention and inattentional blindness; important info shown while players attend another task may not be perceived.
- E6 S2: Gestalt proximity — related icons/features next to each other; minimize information players must remember; learn by doing.
- E7 S3: visibility of system status; immediate feedback lets users identify source of errors; no consequential action without informing.
- E8 S4: recognition easier than recall due to more cues; make info/functions visible and accessible; use contextual tips, not only generic tutorials.
- E9 S5: initially few important options; disclose frequently needed features up front; primary list can't be too large; jointly used features stay on one screen; >2 disclosure levels usually poor.
- E10 S6: no essential info by fixed colour alone; high contrast text/UI; readable default font; interactive tutorials; own-pace text; same input method for all UI; adjustable game speed; persist settings.
- E11 S7: prioritize outputs by importance/change frequency; rare options in menus; instant feedback; keep center clear for action; watch someone play. (Secondary/vendor, corroboration.)
- E12 S8: `_draw` called once, commands cached; `queue_redraw` only on change; avoid redraw every frame; antialiasing higher cost.
- E13 S9 local benchmark above.

## Disagreements / tensions
- Density: S5 progressive disclosure vs S1/S2 persistent/grouped data for learning and expert high-tempo HUD warning (T2 baseline). Context: novice/occasional vs expert real-time monitoring, features used together. Conditional rule R3: keep core-loop/jointly used data visible; defer rare/secondary behind labelled controls; branch with preset and test novices+experts on time-to-act/error; no blanket hiding.
- Screenshot review vs usability evidence: S1/S7 say watch players / ingredients vs recipe. Rule R7: screenshots/code diagnose candidates; label usability unverified until observed/tested.
- Source set limited; absence of contradiction is not consensus.

## Rule cards
- R1 [evidence] Trace read→decide→act→feedback loop; list ≤3 bottlenecks with screen/code evidence; pick highest impact. Sources S1–S4. Exception: missing screen/context → ask/abstain.
- R2 [evidence] Outcome attribution near cause; redundant text/shape/position, not colour/sound alone; separate spendable vs cumulative. Sources S3, S6, S2/S1. Exception: concise alerts, no repeated noise. Check greyscale/readability/loss messages.
- R3 [evidence/heuristic] Put cue on target control; group related readouts; defer rare options with labelled path; keep jointly used/expert-critical data visible. Sources S1,S2,S4,S5,S6,S7; T2. Exception: high-tempo expert HUD; branch + test. Check new player finds next action, expert data no extra navigation.
- R4 [evidence] Separate practice from real penalties; ≤3 new items at a time in learning mode; teach by doing with immediate payoff; explicit handoff; skip/replay; contextual tips. Sources S1,S2,S6,S4. Exception: deliberately harsh onboarding trade-off must be surfaced. Check frozen clock/loss, clean reset, replay keeps progress.
- R5 [evidence + local observation] Cache static chrome/text; redraw static screens on input/transient only; keep immediate input/critical feedback; measure frame time. Sources S8,S9. Exception: never throttle critical feedback; say if unmeasured. Check tests, screenshots, frame/draw-call evidence.
- R6 [evidence] Accessibility baseline: readable default font/contrast, no colour/sound-only essentials, full input parity with visible focus, spacing, settings persistence, adjustable speed, confirm destructive. Sources S6,S7.
- R7 [heuristic] Compare ≥2 options; choose one bounded change (or justified sweep); implement; verify rendered states/tests; report limits. Sources S1,S5,S2,S6.

## Evaluation record
- Model/settings: `explorer` subagents, session default model/provider, read-only tool access, fresh sessions.
- Baseline condition: raw prompt only (saved `baseline-t1.md`, `baseline-t2.md`). Candidate: same prompt + read/apply SKILL.md and linked references.
- Reserved cases/blinding: T1 ordinary development; T2 counterexample. Author sees all outputs; evaluation unblinded and self-graded.
- Baseline T1: identified 3 concrete issues (disconnected "Need 35 coins"/expansion; fragmented production feedback; similar visual weight); proposed compact local next-step cue next to recipe card + highlight target; noted intrusiveness trade-off; verification via screenshot harness states, 1152×648, keyboard focus. Rubric ~10/12: concrete/single/verification strong; a bit less context-sensitive on density.
- Baseline T2: rejected blanket density/colour removal, guided by expert speed; proposed optional learning/competitive presets, keep critical counters, defer secondary, replace colour-only chips with symbol/text; test novices+experts on time-to-spot/errors/APM/NASA-TLX. Rubric 12/12; skill must not regress this.
- Candidate T1 (session ses_d51f855f0ffeGIBqRCbDi71ONM): 3 concrete issues, compact NEXT action card recommendation, screenshot states + 5-minute newcomer walkthrough verification; noted card-density trade-off; missed existing visual arrow/ring in screenshot. Unblinded rubric ~12/12 vs baseline ~11/12; still not flawless evidence.
- Candidate T2 (session ses_d51f854a8ffecevjArCUPpResc): explicitly applied expert-RTS exception, rejected drawer/broad hiding, grouped counters, persisted new-player preset keeping critical values, tests novices+experts + greyscale/target-size. 12/12, no regression from strong baseline.
- Raw candidate outputs saved as `candidate-t1.md`, `candidate-t2.md`. Skill was built before candidate runs; author is unblinded/self-grading. T2 baseline already strong; modest T1 evidence; no broad generalization.
- Applied the skill to Crumb Shift after tests: identified remaining R2/R6 gaps (colour-only affordability cues; unaffordable toasts not naming target/current coins; 8px action hints). Implemented checkmarks (✓ on affordable locked recipes and EXPANSION rows), descriptive toasts naming item + current coins, 9px coach hint/changelog tags, new 0.5 changelog entry. Verified: test_game/test_store/test_scene OK (0 failures); 25 GL screenshots exit 0 no script errors; inspected affordable, live, changelog/dark/light states. Limits: no player test; self-graded/unblinded; one counterexample baseline already strong.

## Handoff and maintenance
- Skill folder: `skills/single-screen-game-ui-ux/{SKILL.md,references/evidence.md,references/examples.md,references/tests.md}`.
- Last checked 2026-12-25. Rerun T1/T2 + fresh transfer when sources/rules/context change. No secrets/private material; only short attributed quotes.
