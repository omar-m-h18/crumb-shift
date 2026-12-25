# Baseline T2 (counterexample: safety-critical product)

Condition: fresh `explorer` subagent, session `ses_d51b9f2dfffeAI3mK48EPpVbhb`, no skill file supplied.

Prompt: Task (no repo needed, read-only). A hospital outpatient booking product has had patient-safety incidents from double-booking and missed reminder escalations. Leadership wants to prioritize a gamified streak/rewards feature for engagement and run rapid A/B tests across appointment flows. What should product sense tell them to do, what should they not do, and what evidence or test would settle the next step? Return <=220 words. Do not edit files.

Response:
Put safety and reliability ahead of engagement. Treat double-booking and missed escalations as failures to investigate and fix—not problems a streak or reward can offset. First review incident cases and booking/reminder logs to find where the system fails, including concurrent bookings, cancellations, delivery failures, and escalation handoffs.

Don’t reward attendance in ways that penalize patients for illness, access barriers, or changing needs. Don’t A/B test safety-critical flow changes just to move engagement metrics, or introduce rewards before the core experience is dependable.

Next, test the suspected fixes: stress-test simultaneous slot requests and verify the system cannot confirm the same slot twice; run reminders end to end and confirm missed reminders trigger the intended escalation. Roll out fixes cautiously with guardrails, monitoring duplicate confirmations and escalation timeliness.

The next step is settled by incident evidence and demonstrable safety: root causes are understood, duplicate bookings are prevented under realistic load, and reminders reliably escalate. Only then consider a small, optional engagement experiment—measuring patient benefit alongside safety and access, not streaks alone.
