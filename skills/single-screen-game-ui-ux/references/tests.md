# Evaluation record: single-screen-game-ui-ux

This is a small, self-authored, unblinded smoke evaluation. The raw baseline and candidate transcripts are kept in the project research workbook outside this skill (`docs/skill-research/single-screen-game-ui-ux/`), not linked from the reusable skill.

## Conditions

- Fresh `explorer` subagent sessions, same model/provider (session default), read-only tools and similar task constraints.
- Baseline: the exact task prompt only.
- Candidate: same prompt plus instruction to read and apply `skills/single-screen-game-ui-ux/SKILL.md` (and its references) before answering.
- Rubric fixed before sources/drafting: diagnosis (concrete bottleneck with evidence), actionable single choice with trade-offs, context sensitivity, recognition/feedback, verification, safety/scope discipline; 0–2 each, descriptive only.

## Tasks

### T1 — ordinary development review (Crumb Shift live HUD)
Prompt:
> Repo: /home/omar/programming/godot/crumb-shift (Godot 4.7 desktop game Crumb Shift). Read docs/screenshot.png, scripts/view.gd, scripts/main.gd, and tests/shot.gd as needed. Do a read-only UI/UX review of the live gameplay dashboard (not code style), with the goal of making it clearer, more seamless and more intuitive for players.
> Return a concise response (<=300 words) with: 1. The 3 highest-impact player-facing issues, each tied to evidence from the screenshot/code. 2. One recommended change to implement now, with why and trade-offs. 3. How you would verify it. Do not edit files.

### T2 — counterexample (dense expert RTS/auto-battler HUD)
Prompt:
> Design review, no repo access needed. A single-screen competitive RTS / auto-battler HUD displays 18 resource counters, supply, unit composition, ability cooldowns and a minimap during 40-minute expert matches. A teammate proposes reducing dashboard density by hiding secondary numbers behind a drawer and removing colour-coded status chips to make it calmer for new players.
> Return a concise response (<=250 words): what should guide this decision, should density be reduced, one concrete recommendation, and a way to test it. Do not edit files.

## Baseline results (before sources/drafting)

### T1 baseline
- Three issues named with code/screenshot references: (1) "Need 35 coins" message disconnected from expansion/recipe targets; (2) production feedback fragmented across distant panels and coach isolated; (3) economy/demand values have similar visual weight.
- Recommended one change: improve the live NEXT STEP cue by placing a compact `Next: Queue <recipe>` instruction beside the relevant recipe card and highlighting the target row; noted intrusiveness/overlap trade-off.
- Verification: screenshot harness across live/tutorial/blocked/affordable/insufficient states; 1152×648 readability; keyboard focus; no obscuring panels.
- Judgment: concrete and mostly actionable; context fit good for a newcomer-heavy cozy game; some evidence details/line numbers imprecise. Score (unblinded): 10/12.

### T2 baseline
- Refused blanket density reduction; guided by expert performance and rapid decisions; proposed optional Learning/Competitive HUD presets, keeping critical counters, deferring secondary values, replacing colour-only status with symbol/text; proposed moderated novice/expert testing with time-to-spot, errors, APM, NASA-TLX.
- Judgment: already strong; context-sensitive and appropriately cautious on colour. Score: 12/12.

## Candidate results (same model/agent, with skill)

### T1 candidate
- Three issues: disconnected "Need X coins"/expansion priority; fragmented production stages; coach easy to miss and hidden during tutorial (tutorial card actually replaces it, so this evidence is partly imprecise).
- One change: compact action card on the target recipe ("NEXT · Queue Loaf", trigger key/click, need/have) and keep coach for economy decisions; notes extra card density trade-off.
- Verification: screenshot harness across live/tutorial/blocked/affordable/insufficient/full-shelf in light/dark at 1152×648; mouse and `1–5` activation, keyboard focus, reduced-motion, clipping; 5-minute newcomer walkthrough measuring whether players identify the next action without help.
- Judgment: concrete, bounded, more measurement-oriented than baseline; some line-number/evidence imprecision remains. Unblinded score ~12/12 vs baseline ~11/12. It did not notice that the live screenshot already shows a target arrow/ring; this is a useful caution against over-trusting static critique.

### T2 candidate
- Explicitly applies the expert-HUD exception; rejects broad hiding/drawer; groups counters by decision type; proposes persisted new-player preset retaining critical values; tests novices+experts on detection/decision accuracy/error/completion plus greyscale and target-size checks; says screenshots alone are insufficient.
- Judgment: no regression; slightly more explicit rule grounding and accessibility/check details than baseline. Unblinded score 12/12 (baseline also 12/12).

## Judgment summary

| Case | Expected | Baseline | With skill | Notes |
| --- | --- | --- | --- | --- |
| T1 ordinary | concrete bottleneck, one bounded change, trade-off, verification, no blanket density rules | 11/12 | 12/12 | modest gain; candidate adds newcomer observable test but misses existing cue visual |
| T2 counterexample | keep expert-critical density, add redundancy for colour, test novices+experts | 12/12 | 12/12 | baseline already strong; skill preserves behavior and makes exception explicit |

## Limitations

- Author saw all cases while drafting; evaluation is unblinded and self-graded.
- T2 baseline already handled the counterexample well; no general improvement is established.
- No separate abstention case or human player study; sample is one run per condition. These are smoke-test results, not proof of broad expertise.
- T1 candidate inferred a stale/incorrect line reference; support claims must still be checked against the actual artifact (R7 verification).
