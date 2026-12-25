# gstack codebase review — 2026-12-25

Scope: full modules (`scripts/game.gd`, `scripts/store.gd`, `scripts/main.gd`, `scripts/sfx.gd`, `scripts/view.gd`, `scripts/changelog.gd`) with independent reviewer passes over game/store, main/sfx/scene and view/changelog, plus caller/doc checks. Findings below were reproduced or traced before fixing; no style-only changes.

## Verified bugs fixed

1. **Reset progress from Pause left a live run and stale station capacity** — `scripts/main.gd:1227-1230` (`_reset_progress_pressed`), `scripts/game.gd:142-149/355-360`.
   - Trigger: start a run, buy upgrades, Esc → Settings → Reset progress twice → Back → Resume. `store.reset_progress()` cleared the save, but `game.reset_shop_fresh()` did not rebuild `oven_slots`/`shelf`; the active run kept old capacity and could recreate a snapshot on exit/resume.
   - Fix: when settings were opened from Pause, return to the main menu after reset (discarding the live run); the next run starts from the fresh starter shop. Regression tested in `tests/test_scene.gd` (`[review regressions]`).

2. **Tutorial could softlock when resumed without a snapshot** — `scripts/store.gd:210` (`reset_progress` kept `tutorial_step`), `scripts/main.gd:582-591` (`_begin_tutorial` seeded only step 0).
   - Trigger: during training, queue Cookie (step 1), pause, reset progress, then start Chapter 1 again. Store kept `tutorial_step=1` but the run was cleared; training disables random arrivals and step 1 advances on a sale, so with no seeded order the lesson could not complete.
   - Fix: reset `tutorial_step` in `Store.reset_progress()` (keeps `tutorial_done`); factor practice-order seeding into `_seed_training_orders()` and run it for every restored tutorial step (`0/1` Cookie, `2` HOT, `3` enough orders to reach 5 served). Regression tested for steps 2 and 3 and in `tests/test_store.gd`.

3. **Tutorial step 0 advanced on any queued recipe** — `scripts/main.gd:665-670` (`_tutorial_event`).
   - Trigger: at step 0 "bake a Cookie", press `1` (Loaf) instead of Cookie; `queued` advanced to "Follow it to the shelf" even though no Loaf order existed.
   - Fix: step 0 advances only on a `cookie` queued event. Regression tested: Loaf stays at step 0; queueing Cookie advances.

4. **Unreadable saved run made Chapters/Endless click do nothing** — `scripts/main.gd:491-516` (`_request_chapter`, `_request_endless`).
   - Trigger: a saved run whose summary is valid but snapshot is rejected by `Game.restore()` (wrong version/missing fields); `_resume_run()` cleared it and returned false, then the request handler returned without starting anything.
   - Fix: after a failed resume, start the requested chapter / Endless fresh. Regression tested for both paths.

5. **WASD focus navigation was documented but not implemented** — `scripts/main.gd:912-923`; documented in `README.md:89`.
   - Trigger: on the menu press `D`, `S`, `A` or `W`; only arrow keys and Tab moved focus.
   - Fix: route `A/W` to previous focus and `D/S` to next focus alongside arrows. Regression tested.

6. **Documented dev flags were broken** — `scripts/main.gd:131/331/769`.
   - `--tutorial` set `force_tutorial` before startup, then default `open_menu()` cleared it; now `open_menu(true)` preserves the startup override (normal navigation still clears it).
   - `--collapse` was documented but unparsed; now parsed and applies 1 reputation to the launched run.
   - `--tip=day` was documented but `_tip_def` only knew `day2`; added the alias.

## Not fixed / notes

- `Game.restore()` can still mutate partially before returning false for a crafted snapshot that passes version/mode/chapter but fails later checks; all app callers now reset/start fresh after failure, so there is no user-facing broken state from the app paths reviewed.
- No defects were verified in `scripts/view.gd`, `scripts/changelog.gd`, `scripts/sfx.gd`, `store._atomic_save`, or the snapshot round-trip paths beyond the reset/tutorial issues above.
- View reviewer found no rendered-control/region/static-layer mismatch in the inspected code; no visual changes were made in this pass.

## Verification

- `test_game.gd`, `test_store.gd`, `test_scene.gd`: `RESULT: OK (0 failures)` (new regression checks in `[review regressions]` and `test_store`).
- GL screenshot harness: 28 shots, exit 0, no script errors (state unchanged visually except existing screens).
