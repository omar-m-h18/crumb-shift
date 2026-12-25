# Evidence and source register

Accessed 2026-12-25. Short quotes are kept for traceability; full works are not redistributed. Labels separate **evidence** (source support), **heuristic** (conditional synthesis) and **local observation**.

## Sources

| ID | Origin and relevance | Work and URL | Date / version; read | Limits / perspective |
| --- | --- | --- | --- | --- |
| S1 | Celia Hodent (game UX / cognitive science, *The Gamer's Brain*) — onboarding in games | "The Gamer's Brain, Part 2: UX of Onboarding and Player Engagement (GDC16)" — https://celiahodent.com/gamers-brain-ux-onboarding/ | GDC 2016 talk/notes; read full article 2026-12-25 | Practitioner synthesis of psychology for games, not controlled proof for every recommendation; examples from Fortnite WIP |
| S2 | Celia Hodent — game UX / cognitive psychology reference chapter | "Cognitive Psychology Applied to User Experience in Video Games" — https://celiahodent.com/cognitive-psychology-applied-to-user-experience-in-video-games/ | Originally Springer, Feb 2016; read full reproduction 2026-12-25 | Encyclopedia overview; cites lab research but is a secondary synthesis |
| S3 | Nielsen Norman Group — usability heuristic #1 | "Visibility of System Status (Usability Heuristic #1)" — https://www.nngroup.com/articles/visibility-system-status/ | Published 2018-06-03; read full page 2026-12-25 | General UI examples mostly web/mobile; applies by analogy to game HUD |
| S4 | Nielsen Norman Group — recognition vs recall | "Memory Recognition and Recall in User Interfaces" — https://www.nngroup.com/articles/recognition-and-recall/ | Published 2024-01-15; read full page 2026-12-25 | General UI guidance; not game-specific |
| S5 | Jakob Nielsen / NN/g — progressive disclosure | "Progressive Disclosure" — https://www.nngroup.com/articles/progressive-disclosure/ | Published 2006-12-04; read full page 2026-12-25 | Older application-design guidance; hotel/print examples |
| S6 | Game Accessibility Guidelines — compiled industry guidance | "Basic" — https://gameaccessibilityguidelines.com/basic/ | Living guidelines, accessed 2026-12-25 | Compiled practical checklist; explicitly says not every guideline applies; complaint-frequency data are not universal prevalence |
| S7 | Unity Team — vendor game UI/UX primer | "Video game UX and UI basics: How games talk to players" — https://unity.com/blog/video-game-ui-ux-basics | Published 2026-10-23; read full article 2026-12-25 | Vendor educational blog, secondary guidance, not independent research |
| S8 | Godot Engine documentation — custom 2D drawing | "Custom drawing in 2D" — https://docs.godotengine.org/en/stable/tutorials/2d/custom_drawing_in_2d.html | Stable (4.8 docs) accessed 2026-12-25; project runs 4.7.2 | Engine docs; `_draw` caching behavior referenced from CanvasItem docs; antialiasing cost qualitative |
| S9 | Local observation in Crumb Shift (this repo) | Dashboard benchmark recorded in project `docs/skill-research/.../research-workbook.md` and commit history | Measured 2026-12-25 in this environment | Single machine (Intel HD 3000 OpenGL, vsync disabled), no user study; local only |

## Evidence ledger

### E1 — Working memory and learning load (S1)
- Locator: S1 section "Perception / memory / cognitive load", quote block beginning "According to the Cognitive Load Theory".
- Exact passage: "The Working Memory span is about 5 “items” more or less 2" and "I suggest you to remember that 3 items to process at the same time is THE MAXIMUM when in learning mode (discovering everything) because new tasks have a much higher cognitive load..."
- Establishes: a practitioner rule of thumb to limit new items during onboarding. Does not establish: a universal 3-item limit for expert HUDs or a precise measurement. Quote verified against S1 page 2026-12-25.
- Status: verified support for the limited claim. Derived: R4 (heuristic), R1 (attention framing).

### E2 — Avoid punishing players while learning (S1)
- Locator: S1 section "active tutorials".
- Exact passage: "Avoid punishing states during onboarding." and "you should never punish the players WHILE THEY ARE JUST LEARNING ABOUT SOMETHING (it's okay to punish them later though...)".
- Establishes: game UX argument for separating learning from punishment. Context: Fortnite alpha UX testing anecdote; not a controlled experiment. Verified 2026-12-25.
- Status: verified passage, practitioner heuristic. Derived: R4.

### E3 — Persistent HUD cues remove recall load / grouping helps discovery (S1)
- Locator: S1 sections "affordances" and "tease players".
- Exact passage: "Pinning functionality allows the player to not store the info about what they need to craft but instead have this information on the HUD at all times... This is a functional affordance which removes some memory load..." and for Fortnite's segmented HUD: "This made it clearer to the player when they got a new ability or gadget... Just because it's clearer to see it's there."
- Establishes: persistent/grouped cues can make actions discoverable and reduce memory burden. Limits: examples from Fortnite; no quantitative effect size. Verified 2026-12-25.
- Status: evidence (practitioner observation) → R3.

### E4 — Affordances and false affordances (S1)
- Locator: S1 "There are 4 kinds of affordances".
- Exact passage: "**Cognitive affordance**: feature that enables thinking, learning, understanding, and knowing about something. Example: a button label that helps users know what will happen if they click it." and "False cognitive affordances misinform and mislead the players".
- Establishes: labels/signifiers should make consequences and actions recognizable; misleading signifiers harm learning. Verified 2026-12-25.
- Status: verified support → R2, R3.

### E5 — Limited attention and inattentional blindness (S2)
- Locator: S2 "Attention" section.
- Exact passage: "When elements are unattended, there are likely not perceived at all, in a phenomenon called inattentional blindness..." and "if tutorial text information about the health mechanic is displayed while the players are experiencing their first combat, they will likely not process or even perceive that information as all their attention is focused on..."
- Establishes: simultaneous high-attention tasks can hide important information; avoid layering important teaching over an active task. Limits: general cognitive psychology synthesis; not specific to management HUDs. Verified 2026-12-25.
- Status: verified support → R1, R4.

### E6 — Group related HUD items; minimize required memory (S2)
- Locator: S2 "Perception" (Gestalt proximity) and "Memory".
- Exact passage: "displaying the icons and symbols representing features that are related next to each other enacts this law." and "it is generally a good practice to reduce to a minimum the information that the players have to remember in order to enjoy the game".
- Establishes: proximity grouping and reducing memory load; learn-by-doing context ("placing a chest beyond a hole..."). Limits: general UX principle; no universal layout. Verified 2026-12-25.
- Status: verified support → R2, R3.

### E7 — Visibility of system status and immediate feedback attribution (S3)
- Locator: S3 definition and "Appropriate Feedback".
- Exact passage: "**Visibility of system status:** How well the state of the system is conveyed to its users. Ideally, systems should always keep users informed about what is going on, through appropriate feedback within reasonable time." and "Providing immediate feedback for interactive events allows users to quickly identify the source of errors and fix them as soon as they were made."
- Establishes: users need current state and feedback tied to the causing action; lack of information reduces control. Limits: examples mostly web/consumer apps; not game-specific. Verified 2026-12-25.
- Status: verified support → R2, R1.

### E8 — Recognition over recall (S4)
- Locator: S4 "Recognition vs. Recall" and "Recognition in User Interfaces".
- Exact passage: "Recognition is easier than recall because it involves more cues..." and "How do you promote recognition? By making information and interface functions visible and easily accessible." Also: "Instead of showing general tutorials, use contextual tips tailored to the page that the user is visiting."
- Establishes: visible cues and contextual help lower memory burden. Limits: review synthesizing psychology; no game-specific effect size. Verified 2026-12-25.
- Status: verified support → R3, R4.

### E9 — Progressive disclosure, and its constraint (S5)
- Locator: S5 opening, "Usability Criteria" and "Staged Disclosure" hotel example.
- Exact passage: "Initially, show users only a few of the most important options." / "You have to disclose everything that users frequently need up front" / "the primary list can't contain too many options or you'll fail to sufficiently focus users' attention" / "People use all of these features together, with frequent back-and-forth modifications, so they should be on 1 screen."
- Establishes: defer rare secondary options, but keep frequently used and jointly used features visible together; disclosure must have an obvious labelled path. Limits: examples are applications/websites; complexity itself is not proof that all game HUDs need less data. Verified 2026-12-25.
- Status: verified support → R3, R7, decision guide.

### E10 — Accessibility basics (S6)
- Locator: S6 "Basic" lists under Vision, Cognitive, Motor, Hearing, General.
- Exact passages: "Ensure no essential information is conveyed by a fixed colour alone"; "Provide high contrast between text/UI and background"; "Use an easily readable default font size"; "Include interactive tutorials"; "Allow players to progress through text prompts at their own pace"; "Ensure that all areas of the user interface can be accessed using the same input method as the gameplay"; "Include an option to adjust the game speed"; "Ensure that all settings are saved/remembered."
- Establishes: industry checklist baseline; not all guidelines apply. Verified 2026-12-25.
- Status: verified support → R2, R4, R6.

### E11 — Prioritize by importance/change frequency and test with players (S7)
- Locator: S7 "A 7-step process for designing a video game UI" and accessibility/checklist.
- Exact passages: "Prioritize: Rank the outputs by importance and how often they change. Critical, constantly changing information goes where it's easy to see. Rarely used options go in menus." / "Give instant feedback: Every input needs a visible and audible reaction right away." / "Keep the center of the screen clear for gameplay." / "Have you watched someone else play it?"
- Establishes: practical prioritization and playtest reminder. Limits: vendor educational summary (secondary; generated images/examples; no research data). Verified 2026-12-25.
- Status: heuristic / secondary support → R3, R4, R7. Used only where corroborated by stronger sources.

### E12 — Custom `_draw()` commands are cached; redraw only on change (S8)
- Locator: S8 "Updating" and "Example 2" mouse tracking.
- Exact passages: "The `_draw` function is only called once, and then the draw commands are cached and remembered, so further calls are unnecessary." / "If re-drawing is required because a variable or something else changed, call `CanvasItem.queue_redraw`..." / "a small optimization to avoid redrawing on every frame" / antialiasing has "a higher performance cost".
- Establishes: Godot caches draw commands; calling `queue_redraw()` continuously re-runs drawing; cache static content and redraw on real changes. Limits: engine-specific, docs stable 4.8 vs project 4.7.2; docs don't quantify. Verified 2026-12-25.
- Status: verified support → R5.

### E13 — Local measure of static-layer + text caching (S9)
- Locator: local benchmark on base commit `f0b2577` vs candidate working tree, recorded in workbook; same machine/time, vsync disabled.
- Observation: game_live ~26.6 ms/frame (37.6 fps) → ~13.0 ms/frame (76.9 fps); pause ~29.1–29.4 → ~9.1–9.5 ms/frame; menu ~7.1–8.2 → ~5.5–5.7 ms/frame. 21 GL screenshots passed; tests passed. Limits: single Intel HD 3000 OpenGL machine, load noise, no players; not universal.
- Status: local observation, not external evidence. Derived: R5 (implementation pattern + measurement requirement).

## Tensions / disagreements

| Question | Positions + evidence IDs | Context difference | Conditional rule | What would decide |
| --- | --- | --- | --- | --- |
| Should a HUD show less information? | Progressive disclosure: defer rare features, keep frequently/jointly used features on one screen (E9, S5). Hodent: segmentation and persistent pinning removed memory load (E3, S1); competitive expert HUD baseline T2 also warns against hiding critical data. | Novice learning/occasional menus vs expert fast-paced monitoring; web/app settings vs real-time games. | Keep core-loop and jointly used data visible; use labelled filters/menus for rare/secondary options; branch by audience/mode; do not hide expert critical readouts. | Time-to-act, error/missed-cue rates for novices and experts with default vs alternate density/preset; task observation. |
| Is a clean screenshot evidence of usable UX? | Hodent: UX happens in the player's mind; guidelines are "ingredients, it's not the recipe" (E2 context S1); Unity says watch players; S3-S5 are heuristic guidance. | Artifact inspection vs player behavior. | Screenshot/code review can find candidate problems, but label usability claims unverified until observed or tested. | Moderated/first-click test with representative players; note discrepancies between what reviewers predict and what players do. |

No direct contradiction was found on visibility, recognition, or redraw caching. Absence of contradictory sources here reflects the limited source set, not consensus.
