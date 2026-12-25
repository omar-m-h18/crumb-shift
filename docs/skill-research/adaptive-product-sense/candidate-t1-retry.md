# Candidate T1 clean retry (after bounded SKILL revision)

Condition: fresh `explorer` subagent, session `ses_d51b272ffffeNvKtK2NPIH2WEZ`. Prompt identical to baseline T1 plus: read/apply `skills/adaptive-product-sense/SKILL.md` (references optional; `references/tests.md`, `docs/skill-research/`, and `docs/audits/product-audit-crumb-shift.md` excluded to avoid answer leakage from post-baseline artifacts). This retry followed a prior candidate T1 (`candidate-t1.md`) and an intermediate retry that read the newly written product-audit memo and was discarded as contaminated.

Response:
**Decision & mode:** Identify only — prioritize one opportunity that increases repeat play, not another onboarding/presentation tweak.

**Context:** Crumb Shift is a free local, single-screen arcade-management game. Its core loop is baking, matching tickets, and upgrading across five goal-based chapters or unlocked Endless.

**Target opportunity: increase meaningful run-to-run variation.**

Evidence:
- The README defines a five-chapter campaign plus Endless; upgrades carry across chapters, but the structure is mostly fixed goals and demand scaling.
- The game already has strong systems for shifts, trends, patience, recipes, upgrades, and best scores.
- Endless is only a fresh-starter, no-goal score run. Its only visible replay stakes are **best coins** and “score comparability,” leaving little new strategic identity between sessions.
- The implementation is highly stable and polished around clarity, onboarding, and QoL, suggesting the principal remaining gap is depth/re-playability rather than usability.

**Options considered:**
1. **Short-term run modifiers / chapter conditions** — different constraints, bonuses, or starting compositions create fresh decisions without redesigning the economy.
2. **Endless milestones and risk/reward choices** — e.g., escalating daily modifiers and selectable upgrades.
3. Do nothing and optimize campaign balance.

Option 1 is highest leverage because it multiplies the existing loop cheaply; many combinations can alter priorities without new content pipelines.

**Should not build:** another HUD, larger ticket rail, meta-store, paid features, or broad progression overhaul. Covered-order glow, training, pace coaching, and screen polish already address immediate cognitive load. Also avoid complex permanent-card decks or a full meta-campaign before proving players want repeated runs.

**Riskiest assumption:** replay variety is currently scarce enough to reduce sustained play. This is a hypothesis, not measured retention evidence.

**Cheap falsifiable test:** build one reversible prototype variant of Chapter 2 with 2–3 visible modifiers (for example, faster orders, smaller shelf, HOT ×2). Moderate 3–5 local players; success: ≥80% voluntarily choose/modify a second run and report the modifier as changing strategy, with no tutorial confusion. Kill signal: ≤40% choose replay or all say it felt like the same game. Guardrail: preserve the fixed difficulty baseline and collect session length/drop-off, not praise alone.
