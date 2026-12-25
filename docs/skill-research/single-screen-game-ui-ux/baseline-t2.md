# Baseline T2 (counterexample, raw prompt, no candidate skill)

Condition: fresh `explorer` subagent, session `ses_d51fbb7e3ffe1NNOIZMQNXMcil`, no skill files supplied.

## Exact prompt
Design review, no repo access needed. A single-screen competitive RTS / auto-battler HUD displays 18 resource counters, supply, unit composition, ability cooldowns and a minimap during 40-minute expert matches. A teammate proposes reducing dashboard density by hiding secondary numbers behind a drawer and removing colour-coded status chips to make it calmer for new players.

Return a concise response (<=250 words): what should guide this decision, should density be reduced, one concrete recommendation, and a way to test it. Do not edit files.

## Exact response
**Decision guide:** Expert match performance and rapid decision-making should outweigh a generic “calmer” aesthetic. The dashboard is serving two populations: it must remain dense enough for experts, but not require newcomers to decode every control.

**Should density be reduced?** Only selectively. Hiding primary RTS information—supply, essential resources, composition, and major cooldowns—would likely increase recall burden and slow reactions. Secondary, rarely acted-on numbers are better targets. Remove no information that distinguishes winners under time pressure.

**Recommendation:** Introduce a **“Learning” HUD preset** that keeps critical counters visible, collapses secondary resource/composition values into hover or drawer affordances, and replaces—but does not remove—status colour by pairing each chip with a symbol or text label. Preserve expert density through a separate **“Competitive” preset** and session settings.

**Test:** Run a moderated usability study with 20–30 new and 20–30 expert players. All play identical 10-minute scenarios, with no HUD preset switch. Measure time to spot supply blocks, resource shortfalls, ability readiness, and unit mismatches; track error rate and, for experts, actions per minute. Compare default learning/competitive presets against the current HUD using task success and NASA-TLX. Do not adopt the redesign unless it improves novice comprehension without measurable expert degradation.
