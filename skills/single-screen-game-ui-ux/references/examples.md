# Worked decisions and counterexamples

These examples show the shape of the skill's output; the Crumb Shift observations are local practice, not universal proof.

## 1. Crumb Shift live dashboard: connect the recommendation to its target (applied)

- **Player loop:** scan orders → decide what to bake/buy → click recipe card or EXPANSION row → read timer/sale/stock feedback.
- **Diagnosis (R1–R3):** the `NEXT STEP` coach named a recipe/upgrade but sat isolated bottom-left; the matching recipe card or expansion row carried no matching cue. A review could point to the visible disconnect rather than say "make it prettier".
- **Bounded choice:** keep the coach, add `CLICK TO BAKE` / `CLICK TO BUY`, mark the matching recipe card or upgrade row with the same accent, and point at the recipe card. Trade-off: one more accent around a card; solved by matching one cue and not adding duplicate panels.
- **Verification:** real GL screenshots in light/dark, ready/live/blocked/affordable states; project tests still pass; click behavior verified in `test_scene.gd`.
- **Limit:** no moderated player study was run; the cue's comprehension is assumed from recognition/affordance guidance, not measured.

## 2. Onboarding while the real clock runs (failure case → fix)

- **Symptom:** tutorial steps advanced on the live chapter clock; a slow reader could finish training with Day 5 nearly over or lose reputation while learning.
- **Rules:** R4 (separate practice, no punishment while learning), R2 (attribute expiry).
- **Change:** make training a separate practice shift: no clock, no random arrivals, untimed practice orders, no reputation loss; `Start shift` opens a clean Day 1; result copy names the expired order and splits expired vs stale.
- **Why:** matches S1/S2 (working memory, avoid punishing during onboarding); does not prove this is right for every game. A game built around harsh onboarding could deliberately keep pressure, but should label that choice.

## 3. Dense expert HUD (counterexample — do not apply "less is more" blindly)

- **Situation:** competitive RTS/auto-battler, 40-minute expert matches, 18 resources + supply + composition + cooldowns; teammate wants hidden secondary numbers and a calmer colour palette for new players.
- **Correct handling:** R3 exception. Keep critical resource/supply/cooldown/composition data visible in expert mode because they are used together under time pressure (E9: features used together belong on one screen). Target truly rare data for a learning preset; pair colour status chips with symbol/text rather than removing colour-only meaning.
- **Recommendation shape:** an optional learning layout that keeps critical outputs, defers secondary values, and replaces colour-only chips with redundant cues; preserve competitive preset; test novices and experts on time-to-spot and error rate without expert regression.
- **Why baseline T2 passed:** general intuition already avoided blanket simplification; the skill must not make a previously good expert answer worse by forcing progressive disclosure here.

## 4. Failure modes to avoid

- **Tutorial with live timer:** teaches while stress and losses run; players miss the lesson (E5/E2).
- **Colour-only affordability/urgency:** green vs red without text/shape; fails greyscale/colour-vision check (E10).
- **Rebuilding static chrome every frame:** smooth-looking screenshots hide frame cost; full-frame custom redraw in a GL HUD can be the main bottleneck. Cache static layer/text and measure (E12/E13).
- **Hiding expert data to look calm:** fails the R3 exception and can increase recall burden.
- **Vague recommendation:** "improve hierarchy" without naming the read/act/feedback gap or a verification step is not an acceptable output.
