# Agent and contributor guide — Crumb Shift

Crumb Shift is a work-in-progress single-screen bakery management game built with Godot 4.7
(GL Compatibility renderer). It is shared for friends to play and give feedback. It is **not a
finished release**: expect changing balance, rough edges and incomplete content.

## Quick start

- Install **Godot 4.7.x**.
- Open `project.godot` in the editor and press Play, or run from the repo root:
  ```bash
  ./play.sh
  GODOT_BIN=/path/to/godot ./play.sh   # if Godot is not found automatically
  ```
- `play.sh` looks for `godot`/`godot4` on `PATH`, then a local
  `~/programming/godot/Godot_v4.*-stable_linux.x86_64` on Linux. On Windows/macOS, open the
  project in the Godot editor.

## Tests (headless, fast)

```bash
GODOT_BIN="${GODOT_BIN:-godot}"
"$GODOT_BIN" --headless --path . --script res://tests/test_game.gd
"$GODOT_BIN" --headless --path . --script res://tests/test_store.gd
"$GODOT_BIN" --headless --path . --script res://tests/test_scene.gd
```

- Each suite prints PASS lines and ends with `RESULT: OK (0 failures)` or `RESULT: FAILED`.
- `test_scene.gd` boots the real scene and sets `RD_DATA_DIR` to a temp directory; it never
  touches real player settings/progress. Do the same for any new scene/integration test.
- `tests/sim_balance.gd` is a diagnostic campaign-balance simulator, not a pass/fail test.
- `tests/shot.gd` writes PNG screenshots of every screen/state and needs a real display
  (not `--headless`). Pass an output directory after `--` or use the default temp folder.

## Architecture

- `scripts/game.gd` — pure simulation and rules (seeded/deterministic, no rendering):
  recipes, chapters, trends, mixer/tray/oven/shelf pipeline, tickets, shop upgrades, goals,
  order coverage, snapshots. Prefer changing rules here and adding headless checks.
- `scripts/view.gd` — everything visual is custom-drawn in code (light/dark theme, all
  screens, HUD, coach, tutorial, changelog). No sprite assets. The game HUD has a cached
  static chrome layer (`static_pass`) behind a live layer; keep both branches in sync and
  include structural state in `main.gd`'s `_sync_static_hud` signature.
- `scripts/main.gd` — scene controller: screen flow, input/keyboard focus, game loop,
  autosave/resume, carried-shop persistence, tutorial (`ON-THE-JOB TRAINING` practice shift),
  contextual tips, dev flags (`--demo`, `--shot=`, `--tutorial`, `--collapse`, etc.).
- `scripts/store.gd` — local persistence (`ConfigFile` in `user://` or `RD_DATA_DIR`):
  settings, chapter stars/bests, Endless best, carried shop, tips, tutorial flags, run
  snapshot. Atomic temp-file saves.
- `scripts/changelog.gd` — in-game What's New entries/category filters; keep in sync with
  `CHANGELOG.md` when player-visible behavior changes.
- `scripts/sfx.gd` — tiny procedural sound effects (no audio assets).
- `scenes/main.tscn` — the only scene; `project.godot` — Godot config.
- `skills/`, `docs/audits/`, `docs/skill-research/` — project skills and design/audit notes;
  not loaded by the game at runtime.

## Conventions and rules

- GDScript uses tabs, explicit types where practical, `snake_case`; keep the pure simulation
  in `game.gd` free of view/input dependencies.
- Update `README.md` for player-visible changes and add a `CHANGELOG.md` + `scripts/changelog.gd`
  entry under the next version. Bump `changelog.gd` newest entry/version together.
- Preserve accessibility choices already in place: written labels/check badges alongside
  colour, light/dark parity, reduce-motion handling, keyboard/WASD focus navigation.
- Don't commit generated `.godot/`, `*.import` files, export presets (`export_presets.cfg` is
  ignored), screenshots from test runs, local `.desktop` launchers, or real player saves.
- Keep game data local: there is no network/accounts/telemetry. Any optional dev tooling must
  default to a temp/throwaway `RD_DATA_DIR`.
- Tests must stay hermetic and pass; don't weaken or remove existing checks to make a new
  change pass. Verify real GL screenshots for visual changes when possible.
- For product/pricing or UX decisions, consult the notes in `docs/audits/` and the local
  skills in `skills/` before adding features; this is a work-in-progress game, not a release.

## Project layout

See the `Project layout` section of `README.md` for the full file map.
