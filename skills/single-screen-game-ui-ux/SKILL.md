---
name: single-screen-game-ui-ux
description: Audit and improve single-screen management game HUDs.
license: UNLICENSED
metadata:
  author: Omar — local project skill
  version: "0.1.0"
---

# Single-Screen Management Game UI/UX

Audit and improve the interface of a single-screen, real-time management/crafting/tycoon game (for example, Crumb Shift): one main playfield, persistent HUD counters and timers, a repeated read-decide-act loop, mouse and keyboard, short sessions, and optional light/dark themes. It produces one evidence-traceable, implementable change rather than a general design critique. It does not replace playtesting with real players or establish visual-design art direction.

## When to use

- Reviewing a live game HUD, dashboard, coach/tutorial, pause/result screen, or menu for a single-screen operations game.
- Deciding whether to reduce clutter, move information, add a cue, or redesign onboarding.
- Implementing and verifying a UI/UX change in a custom-drawn game UI (for example, Godot `_draw`).

Do not use for: brand/logo/marketing work, 3D/cinematic or diegetic-only UI, safety-critical interfaces, or as proof of usability without testing. For competitive high-tempo HUDs used by experts, apply only the context-sensitive parts (especially R3's exception).

## Inputs and prerequisites

- The actual rendered screen(s) — ideally light and dark plus important states: empty, dense, blocked, affordable/insufficient, tutorial, pause, result.
- Readable source for the UI and input mapping, and the controls/tests available to verify.
- The player goal and audience (newcomer, returning, or expert; session length; platform/input).
- Missing inputs: ask only for what changes the choice. If no screen or game loop is available, state the limit and do not invent visual findings.

## Procedure

1. **Trace one player loop.** Write the read → decide → act → feedback loop the screen serves. List at most three player-facing bottlenecks tied to a screen/code fact (R1).
2. **Diagnose against the rules.** Check state/outcome visibility and attribution (R2), cue/target proximity and density (R3), practice/onboarding (R4), and custom-draw performance if the HUD animates continuously (R5). Apply accessibility basics (R6).
3. **Choose one bounded option.** Compare at least two candidate changes on player impact, performance, risk/effort, and testability; select one coherent change (or abstain / recommend a coordinated sweep only if local fixes would contradict) and state its trade-offs (R7).
4. **Implement or hand off.** Keep the existing architecture and controls where possible. Preserve keyboard/mouse parity, light/dark parity, saved settings, confirmations, and reduced-motion behavior.
5. **Verify and report.** Run project tests/rendering harness; inspect real screenshots for affected states; measure performance before/after where claimed; state what was not tested with users.

## Core rules

- **R1 [evidence]** When reviewing a screen, ask: *what must the player notice, decide, and do next, and where do they look for each?* Name ≤3 bottlenecks with screen/code evidence, then pick the highest-impact one. Because attention and working memory are limited (S1, S2), status and cues must be perceivable and retrievable (S3, S4). Check: every issue describes a concrete read/action, not taste.
- **R2 [evidence]** When state changes affect a choice, ask: *what happened, to what, why, and what next?* Attribute outcomes near their cause (for example, “Loaf order expired — lost 1 reputation”), pair colour with text/shape/position, separate spendable vs cumulative values, and never make essential information depend on colour or sound alone (S3, S6). Exception: keep alerts concise; do not duplicate every number everywhere. Check: readable in greyscale and at the target window size; each loss/block has a message or visible cause.
- **R3 [evidence/heuristic]** When a repeated action needs a cue or menus feel crowded, put the cue/target on the control the player will use (matching accent/pointer/click action), group related readouts together, and defer rare/secondary options behind one obvious labelled control. Because recognition beats recall and related cues/items should sit together (S4, S2, S5). Exception: do not hide constantly monitored or jointly needed data in expert/high-tempo HUDs; keep those visible and branch by audience/mode with a test (S5, S7; T2). Check: a new player can point to the next action; expert core data still needs no extra navigation.
- **R4 [evidence]** When onboarding a timed/penalized loop, ask: *does the learner have to act while the real clock/penalties run, and how many new things at once?* Separate practice from real stakes, keep each chunk to a few items (≤3 at a time per game-UX guidance), teach by doing with an immediate meaningful payoff, hand off explicitly to real play, and allow skip/replay (S1, S2, S6). Exception: deliberately punishing games still need a clean learning condition — surface the trade-off if the user wants harsh onboarding. Check: practice freezes real penalties; clean reset/day on handoff; replay keeps progress.
- **R5 [evidence + local observation]** When a custom-drawn HUD redraws continuously, ask: *am I rebuilding static chrome/text every frame, and did I measure it?* Cache static layers and shaped text, repaint static screens only on input/transient feedback, keep immediate redraw on input/critical feedback, and measure frame time before/after (S8). Exception: never trade input responsiveness or critical timing feedback for lower redraw count; if unmeasured, say so. Check: tests pass, screenshots match, frame/draw-call numbers recorded.
- **R6 [evidence]** When the interface has interactive elements, treat accessibility as baseline: readable default text and contrast, no colour-only/sound-only essential state, full keyboard and mouse access with visible focus, large/spaced targets, remembered settings, adjustable speed/volume, and confirmation for destructive actions (S6). Check: keyboard walkthrough, greyscale check, settings persistence test.
- **R7 [heuristic]** Before implementing, compare options and choose one bounded change with explicit trade-offs; avoid a multi-screen restyle unless local fixes would contradict. Verify rendered states and project tests; report limits. Source guidance is ingredients, not proof — only player observation establishes usability (S1, S5, S7). Check: scoped diff, test/results evidence, named untested gaps.

## Decision guide

- **Newcomer vs expert conflict:** keep task-critical and jointly-used information in one view (S5 single-screen example); use progressive disclosure for rare settings, not core loop data; branch with settings/layers rather than deleting expert density (T2).
- **Screenshot-only review:** you may diagnose visible ambiguity or crowding, but mark interactivity/learnability claims as unverified and ask for playtest or states.
- **Performance vs clarity:** fix clarity/feedback and structure first; then cache/measure. Never hide lag behind throttled redraws.
- **One change vs sweep:** one bounded change normally; a sweep only when existing screens disagree systematically and a local fix worsens inconsistency.

## Reference index

- `references/evidence.md` — source register, verified short passages, coverage notes and tensions. Load when justifying or challenging a rule.
- `references/examples.md` — worked decisions, contrasting failure cases and the dense-expert counterexample. Load for ambiguous applications.
- `references/tests.md` — task prompts, rubric, evaluation conditions and actual results/limits. Load when validating or revising this skill.

## Pitfalls

- Turning every review into “make it calmer” and hiding data experts need in the same glance.
- Treating colour as the only difference between affordable/locked, urgent/safe, or selected/unselected.
- Running a tutorial while the real timer or penalty is active, or teaching more than a few new things at once.
- Moving a recommendation card to the corner but not connecting it to the control it names.
- Calling a screenshot tidy a usability success, or claiming measured improvement without a before/after test.
- Copying vendor tips or one game's HUD conventions as universal law; verify context and cite the source label.

## Verification

The skill is working when a review names a concrete player decision bottleneck, chooses one bounded change (or justified abstention) with trade-offs, keeps or improves state/outcome recognition, adapts to expert-density exceptions, and specifies rendered/test evidence. Representative cases T1 (Crumb Shift live HUD) and T2 (expert RTS counterexample) are recorded in `references/tests.md`; baseline and with-skill runs were self-graded and unblinded, so no general usability improvement is established.

## Maintenance

Last checked: 2026-12-25. Revisit when a cited source changes, a real gameplay test contradicts a rule, a new counterexample appears, or the game/platform (input, rendering) shifts. Recheck the affected source passages and rerun T1/T2 (plus a fresh transfer case) before changing rules.
