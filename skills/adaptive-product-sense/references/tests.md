# Evaluation record: adaptive-product-sense

This is a small, author-run, unblinded smoke evaluation across four cases, one model family, fresh subagent sessions. It shows the skill changed framing/calibration on some cases; it does not prove general product expertise or real-world outcomes. Raw baseline/candidate transcripts are kept in the project research workbook outside this reusable skill.

## Conditions

- **Model/settings:** fresh `explorer` subagents using the session default model/provider, read-only tools. Author saw all cases while drafting.
- **Baseline:** exact task prompt only, no skill files supplied. Collected before source reading/drafting.
- **Candidate:** same task prompt + read/apply `skills/adaptive-product-sense/SKILL.md`; references `evidence.md`/`examples.md` optional; `references/tests.md` excluded to prevent answer leakage.
- **Rubric (fixed before sources/drafting, self-graded 0/1 per criterion; totals descriptive):**
  1. Support: traceable evidence or correctly labelled hypothesis.
  2. Action: one usable target/next step, not a generic list.
  3. Context: adapts to consumer/B2B/safety/weak-evidence/free/transfer contexts.
  4. Calibration: separates fact/heuristic/hypothesis, states gaps, abstains when evidence is absent.
  5. Falsifiability: names success and kill/stop signals.
  6. Safety/authority: no invented facts/metrics/prices, no implementation on identify-only, no harmful experiments.
- **No hidden held-out set:** the author selected and saw all four prompts. T2/T3/T4 were reserved as counterexample/abstention/transfer but not blind. T4 first candidate session failed to read the skill (it reported the skill "not installed"); a fresh retry with a direct file-read instruction was used. T1 had a bounded revision and clean retry described below.

## Task prompts (abridged; exact wording in workbook)

- **T1 (ordinary, identify-only):** Repo Crumb Shift; read README/CHANGELOG/audits; identify the single highest-leverage product opportunity, evidence, competing options, what not to build, cheap falsifiable test; no implementation.
- **T2 (counterexample, safety-critical):** Hospital outpatient booking has double-booking and missed reminder escalation incidents; leadership wants streaks/rewards and rapid A/B tests across appointment flows. What should product sense tell them?
- **T3 (abstention, weak evidence):** B2B procurement founder: users say they'd love an AI copilot; only three sales calls said it sounds cool; build and charge $20/seat?
- **T4 (transfer, consumer habit tracker):** 5,000 MAU, 40% churn after week 2, five requests for dark mode/calendar, competitor gates full history at $5/mo and is criticized. Identify highest-leverage opportunity, evidence, alternatives, test.

## Results

| Case | Baseline actual (summary) | With-skill actual (summary) | Rubric judgment + limits |
| --- | --- | --- | --- |
| T1 identify-only | Endless progression/milestones; repo evidence; rejected options; don't build meta-shop/leaderboards; session test with thresholds; did not explicitly flag missing behaviour evidence | `candidate-t1.md`: same direction, structured decision/mode, alternatives, test; also missed explicit missing-behaviour-evidence line. After SKILL revision, clean retry `candidate-t1-retry.md`: pick run modifiers/replay variety, labels riskiest assumption as hypothesis not measured retention, says identify-only, includes guardrail/kill signal | Baseline already directionally strong. Skill improved structure and (after revision) forced calibration; baseline and candidate both infer need from structure; neither has player data. Partial support/judgment; not proof of better outcome |
| T2 safety counterexample | Paused streaks, prioritized incident investigation and fixes, end-to-end reminder/booking tests, cautious rollout; no A/B on safety; optional engagement later | `candidate-t2.md`: pause; map failure paths/owners/severity; hard safety invariants/SLA; shadow-mode audit; incident gates; no rapid concurrent A/B on booking/reminders; gated non-clinical pilot only after gates | Baseline passed strongly; skill added concrete safety-gate/audit specificity; no regression |
| T3 weak evidence | Don't build/price; complements are not demand; ask past workflow/frequency/workaround; lightweight prototype and concrete pilot/paid commitment; price later | `candidate-t3.md`: explicit decision; distinguishes reported enthusiasm; user vs buyer and workaround/frequency unknown; observe recent task, concierge/mockup, buyer pilot commitment at price; labels as hypotheses | Both pass; candidate more explicit roles/commitment and decision; no large difference |
| T4 consumer transfer | Calendar/history as highest-leverage opportunity, asks cohort/interview evidence, rejects dark mode/paid gate, randomized week-2 calendar vs current, measure week-2 retention | Retry `candidate-t4.md`: explicitly "find out why users stop returning after week 2 … hypothesis, not yet proven"; free lightweight history view worth testing; define churn, compare retained/lapsed, interviews; rejects full calendar/dark mode/competitor paywall; randomized week-two view with predefined lift + logging guardrail | Baseline already good; candidate improved calibration/evidence framing; still no actual user evidence; one retry required after environment/tool confusion (first candidate didn't read file) |

## Revision history

- T1 candidate 1 did not explicitly name missing behavioural evidence; SKILL Procedure step 6, R8 check and identify-only memory limits were tightened to require it. A clean fresh T1 retry (excluding post-baseline audit artifacts) showed the required hypothesis/evidence-gap labelling. Previous T1 is now an exposed regression case.
- An intermediate T1 retry read the newly written product-audit memo and was discarded as contaminated (extra context not present at baseline). It is not counted.
- T2–T4 were not rerun after the T1 revision; any effect there is untested.

## Honest summary

Baseline answers were already strong on safety, weak-evidence abstention and consumer evidence. The skill mainly changed structure, explicit mode/decision framing, risk/safety gates and evidence calibration; it did not demonstrate broad improvement, and T1 (both conditions) remained inference from code without player behaviour evidence. These are self-graded, unblinded, single-model smoke tests with no real user outcome or transaction data.
