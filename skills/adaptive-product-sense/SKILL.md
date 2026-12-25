---
name: adaptive-product-sense
description: Diagnose any product and choose the next value move.
license: UNLICENSED
metadata:
  author: Omar
  version: "0.1.0"
---

# Adaptive Product Sense

Turn product context and available evidence into a defensible target opportunity and a next test or safe action, for any product domain. This is learned, evidence-disciplined judgment, not innate taste; it cannot guarantee product-market fit, willingness to pay, or that a recommendation will succeed. High-stakes safety, legal, medical or financial decisions still require qualified expert review.

## When to use

- Identify the highest-leverage opportunity for a product, game, service, internal tool, marketplace or feature.
- Evaluate a feature request, roadmap item or "users asked for X" claim before building.
- Choose between competing product moves, or decide whether to validate, ship small, or abstain.
- Audit whether a product's existing evidence actually supports its next step.

Do not use for: visual polish/component craft alone, brand identity, pricing contracts, legal advice, or as a substitute for domain experts in medicine, safety, finance or other regulated work. For those, use this skill to frame the risk and evidence gap, then route to expert review.

**Modes:** default to **identify only** when asked to identify, assess or audit: stop after opportunity, evidence quality and next test, with no code/asset changes. Use **decide** to choose one bounded option, or **implement** only when explicitly asked. Never turn an identify-only request into a build.

## Inputs and prerequisites

Use readable files/data as facts; ask only for missing inputs that would change the decision. Mark unknowns rather than inventing them.

- **Product promise:** what the product helps someone do, and for whom.
- **Primary user/beneficiary and buyer** (may differ): who acts, who pays, who is harmed.
- **Job/struggling moment and status quo:** what they do today, including "do nothing" or a manual workaround.
- **Stage and business model:** concept/zero-to-one, live, scaling or mature; free, paid, ad, internal, subscription, one-off.
- **Constraints:** platform, team/time, technical, privacy, accessibility, legal/ethical/safety.
- **Evidence available:** usage/cohort data, transactions, playtests, interviews, reviews, tickets, sales calls, code/feature list, or only opinion.
- **Decision to change:** "After this we will decide/identify ___ and not ___." If there is no decision, identify questions and stop.

If evidence is missing, proceed only as far as the evidence supports; recommend the cheapest way to obtain it. Do not fabricate quotes, counts, prices or metrics.

## Procedure

1. **Set the decision and mode.** State the exact decision, who owns it, and whether the output is identify-only, a choice, a test plan or implementation. If the request is already a solution ("add X"), restate the underlying need before judging it.
2. **Frame context and classify evidence.** Fill the inputs above. Separate observed behaviour/transactions/data from reported stories, expert judgement and opinion. Check sample, segment, recency and bias. If safety/legal/reliability risk is present, put that gate before growth or engagement work.
3. **Map opportunities, not solutions.** Convert complaints, requests and observations into need statements that do not name a product/feature. Include the status quo and non-consumption. List 2–4 candidate opportunities, assess importance, reach/frequency, dissatisfaction and strategic fit, then choose one target or explicitly abstain to learn.
4. **Compare solution shapes and locate the risk.** For the target opportunity generate at least two distinct solution shapes, including a smaller/non-build/do-nothing option where relevant. Name the riskiest assumption among value, usability, feasibility and business viability (including legal/ethical/operational). Check whether existing evidence already answers it.
5. **Choose the next step.** Pick the cheapest credible test for the riskiest assumption, or a small reversible delivery with a guardrail when risk is low. Define an observable success signal and a kill/stop signal before acting. For high-stakes/irreversible harm, do not experiment on affected people; use incident evidence, simulation, staged rollout or expert review.
6. **Report and close the loop.** Use the memo format below. For identify-only, stop before implementation and explicitly name missing behavioural/transaction evidence; structural inference from code or features is a hypothesis, not observed demand. If a change ships, record the reasoning and expected outcome first, then compare real outcomes, reflect and update the product knowledge.

## Core rules

- **R1 [evidence/heuristic]:** When given a task or feature request, first ask *what decision changes and what is the user really trying to make progress on?* Write the decision and context frame before evaluating options. Because product work fails when teams solve a different problem than the user has [S2, S3, S4, S5]. Except when the problem/decision is already explicit and constraints are tight; skip restating and go to evidence. Check: a reader can name the decision, user, outcome and constraint without seeing the proposed feature.
- **R2 [evidence]:** When judging a product situation, treat product sense as *learned domain knowledge plus evidence discipline*, not innate taste. Inventory what is actually known about users, data, alternatives, industry and enabling technology; label gaps. Because strong product sense comes from immersion and feedback in a domain, and confidently transferring patterns across domains can be "wicked" (it feels familiar while being wrong) [S1, S10, S11]. Except when the new situation is genuinely high-validity/similar and low-risk; then use experience as a hypothesis. Check: claims cite observed facts or are marked as hypotheses/assumptions.
- **R3 [evidence]:** When weighing evidence, prefer past behaviour, transactions, repeated use, workarounds and commitments over compliments, opinions and hypothetical intent. Ask for a recent concrete story ("what happened last time?"), quantify frequency/reach/segment, and state sampling bias. Because opinions and future promises are unreliable, while a struggling moment and actual current behaviour expose real demand; non-consumption matters too [S8, S9, S5]. Except for a labelled domain-expert judgement when direct data is unavailable. Check: every load-bearing opportunity has behaviour or is explicitly hypothesis-only; no "users would love it" is treated as proof.
- **R4 [evidence]:** When a request or observation appears, ask *is there more than one way to address this need?* Rewrite it as an opportunity without naming a solution; compare status quo/do-nothing and any shortlisted alternatives, never phantom competitors the audience does not consider. Because opportunities are needs/pains/desires, not feature names; the status quo is the first alternative to beat [S5, S8, S7]. Except cheap reversible changes where the need is already clear (still name the assumption). Check: at least two approaches could address the chosen opportunity; chosen target includes current alternative.
- **R5 [evidence/heuristic]:** When choosing where to spend discovery, classify the riskiest of the four risks — value (will they choose/buy?), usability, feasibility, viability (business, legal, ethical, compliance, operations). Test the riskiest risk with the relevant party; tackle big risks early; protect general users and don't test every assumption. Because discovery should reduce consequential uncertainty, not become ritual; low-risk reversible work can proceed, while safety/reliability or ethical/legal risk must be handled before engagement/growth [S2, S3, S4]. Except high-trust domains: incident evidence, reliability and domain expert review precede experiments on users; low-frequency high-harm cases can outrank frequency ranking. Check: named riskiest assumption, who is tested, and any safety/guardrail.
- **R6 [heuristic/evidence]:** When choosing a solution, prefer the smallest coherent shape that can create the target outcome; avoid a feature factory and avoid gating the core loop, trust, safety or table-stakes reliability. Do not attach a price or paid gate to unvalidated value; paid intent needs a concrete commitment/transaction, and a free product with no repeat value loop should fix the loop before monetizing. Because people are hiring a product for progress, and switching depends on beating the status quo, not on shipping more outputs [S5, S6, S7, S9]. Except legitimate scale/outcomes or unique value moments, where pricing can be explored with real price tests; label as experiment. Check: chosen option has a clear user/business outcome and rejected options explain the trade-off.
- **R7 [evidence/heuristic]:** When designing the next test, target the riskiest assumption, not the easiest metric. Define one observable success signal, one kill/stop signal, guardrails, timeframe and (if relevant) sample before running; choose interviews/story probes, prototypes, behavioural measures, pre-orders, pilots or staged releases to fit the risk. Because discovery techniques differ in what they can establish; an experiment that cannot disprove the assumption is waste, and A/B testing is not always ethical or adequately powered [S3, S4, S5, S11]. Except when a safe, reversible delivery with guardrails is cheaper than a test; then ship and review. Check: a result that would make you change course is named.
- **R8 [evidence/heuristic]:** When reporting or closing, distinguish outputs from outcomes, separate fact/evidence/heuristic/hypothesis, state uncertainty and limits, and stop before building on identify-only requests. Before looking at results, record the decision rule and expected outcome; afterward measure real outcomes and reflect. Because product sense develops only by closing the full loop and reflecting on results; shipping features is not proof of value [S6, S10, S11]. Except when the task is a snapshot audit: report evidence gaps and the next learning step instead of pretending validation occurred. Check: output states what is known, what is assumed, what was not tested, and next decision; in identify-only mode, any claim inferred only from code/structure is labelled a hypothesis and missing player/transaction evidence is named.

## Adapting to the product context

| Context | What "value" means | Evidence priority | First risk / test | Avoid |
|---|---|---|---|---|
| Consumer app / game / subscription | Desire, progress, fun, retention; novice vs expert | Voluntary repeat play/use, cohort retention, playtests, reviews | Value/usability; prototype or 3–4 story interviews; observe real use | Feature pile, paywalling core loop, mistaking downloads for value |
| B2B / workflow / internal tool | User outcome and buyer value; workflow time/risk | Observed workflow, recurring error/time cost, budget, pilot commitment | Usability/viability; buyer + user separation; paid/committed pilot | Treating a friendly buyer as proof, build before workflow observation |
| Marketplace / two-sided | Liquidity, trust, match quality for both sides | Which side struggles, repeated transactions, failed matches | Cold-start/trust; test one side or narrow segment first | Optimizing one side at the other's expense |
| Safety / health / finance / regulated | Avoiding harm, correctness, reliability, compliance | Incidents, error logs, escalation paths, expert review, staged metrics | Safety/legal/reliability gate before growth; simulation/incident review | A/B tests on critical paths, engagement before reliability, unapproved rollout |
| Free / local / open-source / internal | User progress or joy; adoption/satisfaction | Voluntary use, repeat sessions, contribution/support burden | Value/usability; lightweight observation/prototype | Forcing a business model or paywall before value exists |
| Pre-launch / zero-to-one | Evidence that a real problem exists and a solution is preferred | Concrete stories, workarounds, commitments/pre-orders; little behavioural data | Value; 3–4 story interviews/prototype/commitment test | Treating enthusiasm as demand; over-building |
| Live / mature | Outcomes by segment/cohort, retention/expansion | Behavioural cohorts, funnel drop-off, support themes, experiments | Segment-specific value/viability; small experiment or staged change | Vanity totals, over-testing trivial reversible changes |

## Decision guide

- **Identify only vs decide vs implement:** identify gives opportunities, evidence strength and next question; decide picks one option with trade-offs; implement follows explicit authorization only.
- **Opinion-heavy evidence:** use the lowest-cost story/interview or behavioural probe; do not choose a paid feature or large build. If the request is urgent and reversible, state assumptions and ship with a review point.
- **Low-validity/wicked vs high-validity:** in a familiar, similar, low-risk context, expert intuition is a useful hypothesis; in a new domain/audience or long feedback loop, treat it as a guess and gather local evidence. Wicked cases feel certain — require explicit disconfirmation.
- **High-stakes/safety:** safety, reliability, legal/ethical constraints precede engagement or growth; don't A/B critical flows; use incident/operational evidence, expert review and guardrails.
- **No return loop / free product:** fix the value loop before pricing or adding growth mechanics; treat "do nothing" and free workarounds as real alternatives.
- **Competitor silence:** if no real competitor shortlist/public evidence exists, say so; don't manufacture a competitive set. Status quo and non-consumption remain.

## Product-sense memo format

- **Decision & mode:** [identify / choose / test / implement] — after this we will ___ and not ___.
- **Context:** user/beneficiary, job, status quo, stage/model, constraints.
- **Evidence:** observed vs reported vs assumed; gaps/bias.
- **Target opportunity:** need statement (no named solution), why this over alternatives.
- **Options & trade-offs:** at least two shapes; chosen one and what is rejected/not built.
- **Riskiest assumption & next test/action:** success signal, kill signal, guardrail, timeframe.
- **Limits (required in identify-only):** what evidence is missing, what is inferred from code/structure only, and what still requires user/expert validation.

## Reference index

- [references/evidence.md](references/evidence.md): source register, verified short passages, coverage, labels and disagreements. Load to justify/challenge a rule or check a boundary.
- [references/examples.md](references/examples.md): worked decisions and failure cases across product types. Load when application is ambiguous.
- [references/tests.md](references/tests.md): evaluation prompts, rubric, baseline vs with-skill results and limits. Load when validating or revising this skill.

## Pitfalls

- Treating product sense as innate taste or a transferable pattern; confidently importing another domain's playbook.
- Turning a feature request into the need; skipping the status quo/do-nothing alternative.
- Treating compliments, stated future intent or sales-call enthusiasm as demand or willingness to pay.
- Using frequency alone when a rare failure is catastrophic; A/B testing safety-critical or underpowered flows.
- Running full discovery on trivial reversible changes, or shipping high-risk irreversible changes without discovery.
- Mistaking shipping/output for outcome; claiming success from one review, quote or self-graded test.
- Inventing metrics, competitor reviews, prices, or a paid tier for a product with no repeat value loop.

## Verification

A good application names one target opportunity, ties it to traced evidence (or explicitly labels it a hypothesis), separates user/business value and risk, states what not to build, and gives a falsifiable next test/guardrail with a kill signal. It changes appropriately for consumer, B2B, safety-critical, free and pre-launch contexts, and stops at identify-only when asked. Representative tested cases T1–T4 and limits are in [references/tests.md](references/tests.md). Passing a few self-graded cases does not prove general expertise.

## Maintenance

Last checked: 2026-12-25. Revisit when a cited source changes, a recommended test fails in use, a new counterexample appears (new domain/business model/safety case), or the user's context shifts. Recheck affected evidence passages and rerun T1–T4 plus any fresh transfer case before changing rules.
