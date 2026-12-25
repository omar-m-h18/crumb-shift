# Covered-order glow — product audit + UI/UX craft

Date: 2026-12-25. Scope: adding per-order coverage feedback to Crumb Shift.

## Product audit (decision framing)

- **Decision:** Which one next build change most directly reduces under- and over-baking for a Crumb Shift player? This is a build-priority decision, not a pricing/paid-tier decision.
- **Status quo:** the player reads order tickets on the left, then scans the mixer/tray/oven/shelf and the recipe-card `need / have` counts to infer which orders their current bakes cover. When several orders share a recipe, the per-recipe count does not say which ticket is covered.
- **Struggle moment and evidence:** the project owner reported having to mentally calculate which orders are being fulfilled vs missed while playing; the earlier newbie-playtest audit independently found competing order/pace measures and four simultaneous waiting orders (project workbook, 2026-12-23). These are local behavioural reports, not a broad review sample.
- **Competitor sample:** not collected. Crumb Shift is a free local game with no public store review corpus in this repository, so no competitor quote, review count or willingness-to-pay claim is made; the paid-tier parts of the product audit (price anchor, gates) are not applicable here.
- **Opportunity (no solution named):** while production is running, tell at a glance which waiting orders current shelf/production bread will satisfy and which remain uncovered.
- **Options:** A) mark each covered waiting ticket in the existing ORDERS row (glow + check badge); B) add a separate order-to-production matching panel; C) only enlarge the recipe-card `need / have` count. A is chosen: it attaches the signal to the target the player already reads, adds no panel or navigation, and is cheap/reversible. B adds clutter and a new layout; C is already present and aggregates by recipe, which is the gap.
- **Riskiest assumption and falsifiable test:** players read the green glow + ✓ as "this order is covered by my current bake," not as "selected", "urgent" or "ready to sell". Test: put 2 Loaf tickets + 1 Cookie ticket with one Loaf mixing and one Cookie queued; ask a newcomer to point to the uncovered order and name what to bake next. Success is correct answer in under a few seconds without opening Help; failure means the cue is unclear or conflated with urgency/practice. Automated checks cover deterministic allocation and rendering states; they do not replace that player test.

## UI/UX craft (concept before pixels)

- **Problem, not request:** the real problem is not "add a glow"; it is that coverage is only aggregated per recipe, so the player cannot map current production to individual waiting tickets under time pressure. The glow is the smallest concept that directly answers "is this order already being fulfilled?"
- **Local fix, not debt:** one component/state (order ticket) extends an existing rail; no adjacent screens disagree; no redesign sweep needed.
- **Concept:** a covered ticket reads as calm progress (sage halo, soft tinted card, ✓ check badge) while an uncovered ticket stays plain and an urgent ticket keeps its coral pulse. The check badge adds shape redundancy so coverage is not colour-only.
- **Attention allocation:** tickets are the primary read in the ORDERS rail; the glow stays inside the 6px row gap and does not replace patience numbers, bars, payout or the practice label. Urgent coverage retains the coral border so urgency is not dimmed.
- **States designed:** no waiting orders; no supply (all plain); partial coverage with same-recipe duplicates (only as many tickets glow as there are shelf/pipeline items, allocated most-urgent first); multiple recipes covered; covered + urgent; covered practice; light/dark; reduced-motion (steady glow). Allocation is deterministic and matches display order.
- **Verification plan:** unit tests for partial allocation (mixer, queue, shelf, duplicate same-recipe tickets); scene test that a training order glows once its Cookie starts mixing; GL screenshot pass covering mixed covered/uncovered in light and dark; inspect that glow/badge do not overlap text, bars or neighboring tickets and remain visible in both themes. Limits: self-review + screenshots, no moderated player sample; no measured comprehension claim.

## Result and verification evidence

- Implemented `Game.covered_ticket_ids()` (deterministic most-urgent-first allocation of shelf + pipeline supply) and the ticket glow/check state in `scripts/view.gd`; urgency, practice, payout, patience numbers and bars are preserved.
- `test_game.gd`, `test_store.gd`, `test_scene.gd`: all `RESULT: OK (0 failures)` (new coverage-allocation, shelf/queue supply and training-glow checks).
- GL pass via `tests/shot.gd`: 28 shots, exit 0, no script errors. Inspected `26_covered_orders_light`, `27_covered_orders_dark`, `28_covered_urgent_light`: covered tickets show sage halo/tint/check, uncovered loaf stays plain, covered+urgent keeps the coral border and patience bar, dark-theme parity holds, and text/bars remain clear.
- README, How to play and Update 0.6 changelog updated; `docs/screenshot.png` and `docs/whats-new.png` refreshed.
- Not measured: moderated newcomer comprehension / time-to-decide; remaining risk is the check/glow being read as "urgent" instead of "covered" despite the urgent border retaining its own colour and the check being shape-coded.
