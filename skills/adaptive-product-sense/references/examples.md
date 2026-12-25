# Worked decisions and failure cases

These are illustrative applications of the rules, not universal answers. Each shows the evidence quality, context adaptation and trade-off.

## 1. Consumer photo app: feature request hides a sharing-confidence need (R1–R4, R7)

- **Context:** free mobile photo-sharing app; new users create albums but many do not share in their first 48 hours; recent reviews ask for "more filters and stickers".
- **Evidence:** analytics show first-share is the strongest observed retention differentiator; 4 new-user sessions show hesitation about who can see an album; filter requests come from a small vocal subset of existing users. Evidence: behavioural + observed, but limited sample.
- **Opportunity:** "I want to share a moment and get a response without feeling exposed or making a social mistake." (More than one solution could address it.)
- **Options:** A) clearer default audience + preview before sharing; B) guided first share to one trusted person; C) add a filter pack. C addresses a different (aesthetic) need and not the observed activation gap.
- **Next test:** test A/B as a prototype or small staged release with guardrail: first-share rate, share completion, privacy complaints, opt-out; kill if complaints rise or first-share does not improve over 2 weeks.
- **Not now:** filter pack; no evidence it addresses the 48-hour drop-off. Do not treat "more filters" reviews as the need.

## 2. B2B accounting tool: buyer request vs user workflow (R1, R3, R5–R7)

- **Context:** finance teams use the tool monthly; a buyer asks for a wider dashboard; support logs show repeat spreadsheet exports and manual reconciliation.
- **Evidence:** 7 recent support tickets and 5 observed month-end closes show users export data to patch entries; no data on how many teams do this. Buyer likes dashboards; users complain about reconciliation time.
- **Opportunity:** "I need to close the month without manually matching records."
- **Options:** A) canned export template; B) audit trail with exception list; C) API/webhook sync. A is cheapest to learn from; B addresses trust; C is heavier feasibility risk.
- **Riskiest risk:** value/usability for the actual preparer and viability (audit/compliance). Buyer commitment is not usability proof; buyer is not the sole evidence.
- **Next test:** observe 3–5 real closes (with consent) and prototype an exception list; ask for a named pilot and success metric (time-to-close / corrected entries). Kill if observed reconciliations are rare or users keep exporting without changing behaviour.

## 3. Safety-critical medication reminder: engagement is not the first risk (R5, R7)

- **Context:** app reminds people to take medication; there are reports of missed reminders and wrong escalation; growth team proposes streaks and rewards and wants rapid A/B tests.
- **Safety gate:** missed or wrong reminders can cause harm. Reliability and escalation are the product promise; engagement features cannot offset failures (Cagan viability/ethical risk + "Test Ideas Responsibly"; safety rule is a heuristic).
- **Next step:** review incident logs and failure paths; test duplicate/missed reminder handling under realistic offline/notification failure conditions; verify escalation rules and handoffs with clinical/ops experts; roll out fixes in stages with monitoring and rollback.
- **Not now:** A/B tests on reminder timing in live patients, streaks/rewards that shame missed doses, or public launch before safety metrics meet threshold. After safety is demonstrably reliable, a small opt-in usability/pacing experiment with patient benefit and safety guardrails can be considered.
- **Boundary:** this is not an argument that engagement never matters; it is that low-frequency catastrophic failures outrank average engagement and need domain oversight.

## 4. Low-risk reversible change: skip heavy ceremony (R5, R6, R7)

- **Context:** a settings screen has one confusing label; prior usability sessions observed users hesitating for 5–10 seconds, then succeeding.
- **Decision:** direct fix to the label and empty-state copy; it is cheap, reversible, does not affect safety/payments/irreversible data.
- **Next step:** ship with a short review and check that support confusion does not rise; use a small before/after task observation if needed.
- **Why no 3–4 interviews or full opportunity tree:** evidence is already adequate, risk is low, and delaying adds cost without changing the decision. Record the assumption so a future result can challenge it.

## 5. Cross-domain transfer trap (R2, S11)

- **Context:** a B2B product team copies a consumer social "streak" feature because it worked in a game. Users seem engaged in a mockup review; buyers are indifferent.
- **What looked valid:** surface similarity and the team's prior success. What was different: users are assigned by employers, the buyer is not the user, and the job is compliance rather than play.
- **Action:** treat the pattern as a hypothesis; run local story interviews with actual users/buyers and a small workflow prototype. Do not ship based on remembered success from another context.
- **Why:** in a wicked situation, pattern familiarity inflates confidence while the old solution no longer fits.

## 6. Free/local tool: no repeat loop, no paid gate (R6, R8)

- **Context:** an open-source note-taking plugin has a few hundred users; a vendor offers to buy a "pro cloud sync" tier; core local editing works, but users report losing notes when switching devices.
- **Evidence:** issue tracker shows repeated backup/restore problems; there is no telemetry on weekly return use, and no one has paid currently. "Pro" demand is from a handful of comments.
- **Opportunity:** "I need to trust that my notes persist and move between devices."
- **Options:** fix local backup/export first, document a supported sync workaround, or build hosted sync. Do not gate export/lossless portability.
- **Next test:** instrument optional local-only return/use, interview active users about last device switch, and prototype an export/restore path. Pricing/hosted sync is a later test after repeat value and real commitments exist.

## Short failure catalogue

- Quoting a support request as "users need a dashboard" (solution in disguise).
- Running an A/B test on a low-traffic, safety-critical flow, or treating a 3-call positivity sample as demand.
- Asking "would you pay $20?" instead of observing current spend/commitment.
- Treating a pattern from another domain as evidence in a new audience.
- Choosing a high-effort rewrite for a low-risk copy fix, or shipping a high-risk change without discovery.
- Reporting outputs ("shipped 8 features") as outcomes ("fewer errors", "voluntary return") and moving on before measuring.
