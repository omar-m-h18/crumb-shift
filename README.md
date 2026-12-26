# Crumb Shift

![Crumb Shift](docs/screenshot.png)

A small Godot 4.7 bakery management game. You run a one-room bakery — no people, no
animals, no living creatures appear anywhere; orders arrive as tickets and the shop is
just machines, ovens, shelves, bread and coins.

**The twist:** customer tastes keep shifting. A recipe is always **HOT** (pays ×1.6, most
tickets) and another is **FADING** (pays ×0.8, rare tickets). Every 12–22 seconds the trend
moves, and every day orders come faster and pile up higher. You expand the oven, mixer,
shelf and recipe book to keep up before customers run out of patience.

**Status: work in progress.** This is an early playable build shared for friends to try and
give feedback on — not a finished release. There are no exported binaries or downloads yet;
you run it from Godot 4.7.x. Expect rough edges and changing balance.

## Campaign

Five chapters, each with a coin goal and a day limit. Finish with reputation to spare to
earn up to 3 stars. Clearing chapter 5 unlocks Endless mode (no goal, fresh starter stall).

**Your shop carries over between chapters.** Oven slots, mixer speed, shelf space and
unlocked recipes stay with you for the rest of the campaign, so you open each new chapter
with everything you built. To keep it from becoming too easy, each chapter's goal and
order flow scale with the shop you bring: a shop's demand is its throughput (oven slots,
mixer speed, shelf) times its average menu price, the coin goal becomes
`base × demand^0.9` (rounded to 10), and order flow follows shop capacity `^1.12`. Goals
still grow much faster from chapter to chapter than a stronger shop multiplies them, so
the late chapters stay demanding rather than turning into a victory lap. Endless always
starts from the fresh starter stall so scores stay comparable.

## Run

You need **Godot 4.7.x** (the project uses the GL Compatibility renderer).

- Open `project.godot` in the Godot editor and press **Play**, or
- run from the repo root:

```bash
./play.sh
```

`play.sh` uses `godot`/`godot4` from your `PATH` if present, or a local
`~/programming/godot/Godot_v4.*-stable_linux.x86_64` build. Otherwise point it at yours:

```bash
GODOT_BIN=/path/to/godot ./play.sh
```

On Windows or macOS, open the project in Godot and press Play. There is no exported binary.

## Screens & persistence

- **Main menu** — Continue resumes a saved run in place; chapters, carried-shop summary
  (ovens, shelf, mixer, recipes), quick Sound and Dark mode switches, and a guided-tutorial
  hint on a fresh shop. Rows: Chapters, Endless Mode (one click once unlocked), What's New
  (NEW badge until read), Settings, How to play, Quit.
- **What's New** — full changelog (also mirrored in `CHANGELOG.md`) with All / QoL / UI /
  Performance / Fixes filter buttons, paged entries, mouse-wheel / PageUp / PageDown scrolling.
- **Chapters** — five chapter cards (goal scaled to your carried shop, best stars, locked/unlocked).
- **Settings** — Dark mode, Fullscreen, Reduce motion, SFX volume, Replay tips, Reset progress
  (asks first). `T` toggles the theme from any screen; `M` mutes/unmutes. Your chosen game
  speed (1× / 2× / 3×) is remembered.
- **How to play** — always available from the menu or pause, with a Replay training button
  that starts the practice shift without touching chapters, stars or the carried shop.
- **HUD clarity** — the ORDERS panel keeps live counters (`Served today · Total`), labels
  `in queue`, `~expected today` and the next arrival (or `queue full`), and each ticket shows
  its patience in seconds. Top-bar labels distinguish `COINS TO SPEND` (balance) from
  `GOAL PROGRESS … coins earned` (cumulative) and show `~N more to serve` for pace. Recipe
  cards show `need N · have M`; shelf and tray call out FULL / stale-soon stock; day and
  trend shifts show numeric countdowns. Waiting orders covered by matching bread on the
  shelf or in the mixer, tray or oven glow with a ✓ check badge; uncovered orders stay
  plain, so you can see what your current bake is filling before you over-bake.
- **Ready to open** — a fresh chapter waits in the `Ready` state (banner + ORDERS hint) and
  starts its Day 1 clock and order arrivals only when you queue your first recipe.
- **NEXT STEP coach** — a persistent card at the bottom-left of the run suggests one
  concrete next move (bake an uncovered order, hold off when overstocked, buy an
  affordable upgrade, catch up on pace). When it names a recipe or upgrade it is
  clickable (`CLICK TO BAKE` / `CLICK TO BUY`), and the matching recipe card or EXPANSION
  row gets a matching accent ring (plus a pointer above a recipe card).
- **On-the-job training** — a separate protected practice shift: a 5-step checklist docked
  in the ORDERS rail (never covering the stations), untimed practice orders (Cookie first,
  then the HOT recipe, then three serve-5 practice orders), no clock, no goal, no reputation
  loss, and shop purchases/unlocks wait until the real shift. `Start shift` opens Chapter 1
  fresh on Day 1 with practice coins cleared and hands off to the NEXT STEP coach.
- **First-shift ramp** — Day 1 starts lighter (3 concurrent orders, slower arrivals,
  20–24 s patience); pressure rises on later days. Results show both `Orders expired` and
  `Items gone stale`, an expired order is named in a toast with the reputation loss, and
  the final day ends on the day limit (no Day 6/5).
- **Quality-of-life** — clickable mixer Undo button (`Q` also works), remembered game speed,
  clickable coach card, goal-scale disclosure in EXPANSION and purchase toasts, keyboard-first
  menus and autosave. Affordability shows a ✓ plus gold price on locked recipes and EXPANSION
  rows (not colour alone); unaffordable toasts name the item and show your current coins.
- **Rendering performance** — the game HUD is split into a cached static chrome layer
  (backdrop, panel frames, section labels, recipe/shop card bases and costs) and a live layer
  that only redraws changing values and effects. Text layout is cached with `TextLine` and
  wrapped-line results are memoized. Static menus, settings, pause and loss screens repaint
  only on input or timed feedback; the live run still redraws for timers and progress.
- **Autosave** — the live run is saved on day rollover, on pause, when the window loses
  focus, and when closing the window. Closing mid-run and relaunching resumes the same
  day, coins, orders and shop. Losing focus pauses instead of letting timers run.
- **Confirmations** — R, Restart and replacing a saved run all ask first and name what
  will be lost; the safe choice is focused by default.
- **Keyboard** — every screen works without a mouse: arrows / WASD / Tab move focus,
  Enter or Space activates, Esc goes back. The focused control has a visible ring.
- **One-time tips** — after the chapter 1 tutorial, contextual hints appear once as they
  become relevant (Expansion, stale bread, Q undo, first day rollover).

## Controls

- **Click a recipe card** (or press `1`–`5`) to queue it on the mixer; click again to remove
  the last queued one (or use the mixer `Undo Q` button / `Q` key).
- **Click an Expansion row** or a locked recipe card to buy it.
- `Space` pauses, `F` cycles speed (1× / 2× / 3× — remembered), `T` toggles dark mode,
  `M` mutes/unmutes, `Esc` opens the menu, `F11` fullscreen. What's New pages with the
  mouse wheel or PageUp / PageDown.
- `R` restarts the chapter (asks first).
- Click the NEXT STEP coach card to bake the recipe or buy the upgrade it suggests.

## How the shop flows

1. **Mixer** mixes queued recipes into dough (queue holds 4 waiting; mixer pauses if the
   dough tray is full).
2. **Dough tray** holds up to 4 doughs waiting for a free **oven slot**.
3. **Oven** bakes in parallel (starts with 2 slots, expands to 6). Finished items go to the
   **display shelf**; if the shelf is full they wait in the oven slot ("READY").
4. **Display shelf** holds up to 10 items (starts at 4) for 26 s. A finished item sells
   instantly to the oldest matching ticket. Unsold items go stale and are wasted; the
   header warns when the shelf is FULL or stock is about to go stale.
5. **Orders** arrive on the left rail with a payout, numeric patience timer and bar. If
   patience runs out you lose 1 of 5 reputation. At 0 reputation the bakery closes.
6. Each new day (45 s) restores 1 reputation and raises the demand curve.

## Project layout

- `scripts/game.gd` — pure simulation logic, deterministic with a seed (no rendering).
- `scripts/view.gd` — every visual drawn procedurally (light + dark pastel palette).
- `scripts/main.gd` — input, keyboard focus, game loop, autosave, tutorial/tips, dev flags.
- `scripts/store.gd` — settings, progress, carried shop and run snapshot (atomic writes).
- `scripts/changelog.gd` — in-game What's New entries and category filters.
- `scripts/sfx.gd` — small procedural sound effects.
- `CHANGELOG.md` — release notes mirroring What's New.
- `AGENTS.md` — contributor/agent guide: setup, tests, architecture, conventions.
- `LICENSE` — MIT license for the game, docs and project skills.
- `play.sh` — portable launcher (finds Godot on PATH, via `GODOT_BIN`, or local build).
- `tests/test_game.gd`, `tests/test_store.gd`, `tests/test_scene.gd` — headless logic, store and real-scene tests.
- `skills/single-screen-game-ui-ux/` — reusable UI/UX audit skill (SKILL.md + evidence, examples, tests).
- `skills/adaptive-product-sense/` — reusable, project-agnostic product-sense skill (SKILL.md + evidence, examples, tests).
- `docs/skill-research/single-screen-game-ui-ux/` — research workbook, baseline/candidate records.
- `docs/skill-research/adaptive-product-sense/` — research workbook, source ledger, baseline/candidate transcripts.
- `docs/audits/` — identify-only product audit, product-sense review and earlier UI/review notes.
- `scenes/main.tscn` — the only scene.

## Tests

Set `GODOT_BIN` to your Godot 4.7 executable (or let it default to `godot`):

```bash
GODOT_BIN="${GODOT_BIN:-godot}"

"$GODOT_BIN" --headless --path . --script res://tests/test_game.gd
"$GODOT_BIN" --headless --path . --script res://tests/test_store.gd
"$GODOT_BIN" --headless --path . --script res://tests/test_scene.gd
```

`test_scene.gd` writes to its own temp save directory (via `RD_DATA_DIR`) and never
touches your real settings or progress. `tests/shot.gd` is an optional screenshot harness
that needs a real display; pass an output directory if you want a specific one.

## Dev flags (after `--`)

- `--preview-progress=N` — fake N-1 cleared chapters in memory (menu/chapters screenshots).
- `--screen=chapters|settings|help|game|pause|confirm` — open straight on that screen.
- `--chapter=N` / `--endless` — start that campaign chapter or Endless.
- `--resume` — press Continue on launch.
- `--tip=expansion|stale|undo|day` — force-show a contextual tip in game.
- `--tutorial` — force the chapter 1 tutorial even if already done.
- `--demo` — autopilot that queues recipes and buys upgrades.
- `--shot=/path.png --shot-delay=7` — save a viewport screenshot after N seconds and quit.
- `--collapse` — start with 1 reputation (for testing the game-over screen).


## License

MIT — see [LICENSE](LICENSE). The license covers the game source, documentation and the
project skills in this repository.
