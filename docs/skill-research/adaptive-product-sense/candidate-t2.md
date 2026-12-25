# Candidate T2 (counterexample: safety-critical product, with candidate skill)

Condition: fresh `explorer` subagent, session `ses_d51b4c2afffel3g6olEsctmnVv`. Prompt identical to baseline T2 plus: read/apply `skills/adaptive-product-sense/SKILL.md` (references optional; not tests.md).

Response:
**Pause streak/rewards prioritization.** These failures indicate patient-safety and reliability obligations: first, prevent double-booking, ensure reminder delivery/escalation, and establish audit and rollback controls.

**Do**
- Map the current double-booking and missed-escalation failure paths, owners, and incident severity.
- Define hard safety invariants and SLAs (e.g., no overlapping appointments; reminders and human escalation delivered by deadline).
- Run a time-bounded reliability remediation with incident review and on-call ownership.
- Add gamification only if safety and staff workflow remain unimpaired.

**Do not**
- Do not launch streaks, penalties, or rewards that could discourage cancellation or late rescheduling.
- Do not optimize engagement/KPIs while safety incidents remain unresolved.
- Do not use rapid concurrent A/B tests for booking assignment or reminder logic.
- Do not hide safeguards behind UI experiments or exempt experiments from safety review.

**Evidence/test**
- Instrument a shadow-mode audit: compare real assignments against a canonical availability model and log reminder/escalation outcomes.
- Set incident-based gates: zero duplicate confirmed bookings, 100% of critical reminders attempted, and threshold compliance for staff escalation.
- Run a small, reversibly gated pilot of non-clinical rewards only after gates pass, with 2–4 week outcomes on completed appointments, cancellations, staff burden, and near-miss count.
