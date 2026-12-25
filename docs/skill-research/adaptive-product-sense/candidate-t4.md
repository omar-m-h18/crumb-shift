# Candidate T4 (reserved transfer: consumer habit app, with candidate skill)

Condition: fresh `explorer` subagent, session `ses_d51b455c2ffedRPfDVSgYyOAlo` (retry after first candidate session `ses_d51b4c280ffe4hVfEPvDmgndM6` reported the skill "not installed" and answered without reading it; retry read SKILL.md directly). Prompt identical to baseline T4 plus a direct file-read instruction and "do not read references/tests.md" (references optional).

Response:
**Highest-leverage opportunity:** Find out why users stop returning after week 2, then address that retention cliff before expanding the app. One promising hypothesis is that people need a better way to see their progress and regain momentum after missed days. The calendar requests and competitor’s history paywall make a **free, lightweight history view** worth testing—not yet proven as the cause of churn.

**Evidence to seek:** Define “churn” and inspect week-by-week sessions and habit completions, especially before users lapse. Compare retained and lapsed users’ use of existing progress features; review the five requests for context; and interview recent lapsed users about what happened the last time they stopped. The reviews are useful signals, not proof of broad demand or the reason users churn.

**Why other options are weaker:** Dark mode addresses a stated preference, but the evidence doesn’t connect it to the week-two drop. Building a full calendar immediately risks treating a requested feature as the underlying need. Copying the competitor’s paid history gate is especially weak: its criticism is a warning about trust, not evidence that users here will pay.

**Falsifiable test:** Randomly offer eligible week-two users a simple, ungated calendar-style progress view or the current experience. Predefine a minimum worthwhile lift in week-three active habit completion and monitor logging as a guardrail. If the view fails to meet that threshold, don’t expand it as a retention fix; investigate other causes.
