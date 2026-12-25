extends Node2D
## Crumb Shift - scene controller: screens, input & keyboard focus, the game loop,
## autosave/resume, carried-shop persistence, tutorial, contextual tips, demo hooks.

const GameScript := preload("res://scripts/game.gd")
const StoreScript := preload("res://scripts/store.gd")
const SfxScript := preload("res://scripts/sfx.gd")
const ChangelogScript := preload("res://scripts/changelog.gd")

const SPEEDS := [1.0, 2.0, 3.0]
const TIP_COOLDOWN := 40.0
const TIP_LIFE := 7.0

var game
var view
var store
var sfx
var hud_static  # cached static game chrome drawn behind the live HUD
var _chrome_sig := ""
var _unmute_volume := 0.7

var screen := "menu"  # menu | chapters | settings | help | game | pause | confirm | result
var return_screen := "menu"
var speed_idx := 0
var result_info: Dictionary = {}

var tutorial_active := false
var tutorial_step := 0
var tutorial_skip_armed := 0.0
var reset_armed := 0.0

# confirm dialog (restart / replace saved run)
var confirm_kind := ""
var confirm_arg = null
var confirm_from := "pause"

# keyboard focus (id of the focused region, see view.region_by_id)
var focus_id := ""

# autosave + shop persistence
var _saved_shop_version := -1
var _last_saved_day := 1
var _quit_ready := false

# contextual tips
var _tip_queue: Array[String] = []
var _tip_cooldown := 0.0

# dev hooks
var demo := false
var demo_timer := 0.0
var demo_result_timer := 0.0
var elapsed := 0.0
var shot_path := ""
var shot_delay := 6.0
var shot_taken := false
var force_tutorial := false
var collapse_next_run := false


func _ready() -> void:
	get_tree().auto_accept_quit = false
	store = StoreScript.new()
	var data_dir := OS.get_environment("RD_DATA_DIR")
	if data_dir != "":
		DirAccess.make_dir_recursive_absolute(data_dir)
		store = StoreScript.new(data_dir.path_join("settings.cfg"), data_dir.path_join("progress.cfg"), data_dir.path_join("run.cfg"))
	store.load_all()
	sfx = SfxScript.new()
	sfx.name = "Sfx"
	add_child(sfx)
	view = $View
	game = GameScript.new()
	view.game = game
	view.store = store
	view.hover_pos = Vector2(-1, -1)
	game.apply_shop(store.shop)
	_saved_shop_version = game.shop_version
	_last_saved_day = game.day
	view.run_summary = store.run_summary()
	_setup_static_hud()

	var start_chapter_arg := -1
	var start_endless_arg := false
	var start_screen_arg := ""
	var resume_arg := false
	var tip_arg := ""
	for arg in OS.get_cmdline_user_args():
		if arg == "--demo":
			demo = true
		elif arg == "--tutorial":
			force_tutorial = true
		elif arg == "--resume":
			resume_arg = true
		elif arg == "--collapse":
			collapse_next_run = true
		elif arg.begins_with("--shot="):
			shot_path = arg.substr(7)
		elif arg.begins_with("--shot-delay="):
			shot_delay = float(arg.substr(13))
		elif arg.begins_with("--chapter="):
			start_chapter_arg = int(arg.substr(10))
		elif arg == "--endless":
			start_endless_arg = true
		elif arg.begins_with("--screen="):
			start_screen_arg = arg.substr(9)
		elif arg.begins_with("--tip="):
			tip_arg = arg.substr(6)
		elif arg.begins_with("--preview-progress="):
			_preview_progress(clampi(int(arg.substr(19)), 1, 5))
	_apply_settings()

	if resume_arg:
		_do_action("continue", null)
	elif start_chapter_arg >= 0:
		start_chapter(start_chapter_arg)
	elif start_endless_arg:
		start_endless()
	elif start_screen_arg == "chapters":
		open_chapters()
	elif start_screen_arg == "settings":
		open_settings("menu")
	elif start_screen_arg == "help":
		open_help("menu")
	elif start_screen_arg == "pause":
		start_chapter(0)
		_open_pause()
	elif start_screen_arg == "confirm":
		start_chapter(0)
		_confirm("restart", null, "game")
	elif start_screen_arg == "game":
		start_chapter(0)
	else:
		open_menu(true)
	if tip_arg != "" and screen == "game":
		var info := _tip_def(tip_arg)
		if not info.is_empty():
			view.tip = {"text": String(info.text), "target": info.target, "t": 0.0, "life": 999.0}


## Dev-only: fake some campaign progress in memory (never saved unless a chapter ends).
func _preview_progress(n: int) -> void:
	store.unlocked_chapter = n
	var stars := [3, 2, 3, 1, 2]
	for i in range(n - 1):
		store.stars[i] = stars[i]
		store.best_earned[i] = int(game.CHAPTERS[i].target) + 30
	if n >= 5:
		store.endless_unlocked = true
		store.endless_best = 412
	store.tutorial_done = true


func _setup_static_hud() -> void:
	hud_static = load("res://scripts/view.gd").new()
	hud_static.static_pass = true
	hud_static.name = "HudStatic"
	add_child(hud_static)
	move_child(hud_static, 0)
	hud_static.game = game
	hud_static.store = store
	hud_static.screen = screen
	hud_static.hover_pos = Vector2(-1, -1)
	hud_static.visible = false
	_chrome_sig = ""


func _apply_settings() -> void:
	view.apply_theme(store.dark_mode, store.reduce_motion)
	speed_idx = clampi(store.speed_idx, 0, 2)
	if view != null:
		view.speed_idx = speed_idx
	if sfx != null:
		sfx.set_volume(store.sfx_volume)
	if DisplayServer.get_name() != "headless":
		var want := DisplayServer.WINDOW_MODE_FULLSCREEN if store.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != want:
			DisplayServer.window_set_mode(want)
	_chrome_sig = ""
	_sync_static_hud()
	if view != null:
		view.queue_redraw()


func _sync_static_hud() -> void:
	if hud_static == null or game == null or store == null or view == null:
		return
	var family: bool = screen in ["game", "confirm", "pause", "result"]
	if hud_static.visible != family:
		hud_static.visible = family
	if not family:
		return
	hud_static.screen = screen
	hud_static.tutorial = view.tutorial
	hud_static.speed_idx = speed_idx
	var sig := "%s|%s|%s|%d|%s|%d|%d|%s" % [
		screen, str(store.dark_mode), str(store.reduce_motion), game.shop_version,
		game.mode, game.oven_slots.size(), game.shelf.size(),
		"T" if not view.tutorial.is_empty() else "F",
	]
	if sig == _chrome_sig:
		return
	_chrome_sig = sig
	hud_static.apply_theme(store.dark_mode, store.reduce_motion)
	hud_static.queue_redraw()


# ---- lifecycle: focus loss, window close, autosave -------------------------

func _notification(what: int) -> void:
	if game == null or store == null:
		return
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if not _quit_ready:
			_quit_ready = true
			if _run_live():
				_save_snapshot()
			_sync_shop()
		get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if DisplayServer.get_name() != "headless":
			_on_focus_out()


## Focus loss during a live run: autosave, then pause (never auto-resume).
func _on_focus_out() -> void:
	if screen != "game" or game.game_over or game.level_complete:
		return
	_save_snapshot()
	_open_pause()


func _run_live() -> bool:
	if game.game_over or game.level_complete:
		return false
	return screen in ["game", "pause"] or (screen == "confirm" and confirm_from != "chapters")


func _save_snapshot() -> void:
	if not _run_live():
		return
	var d: Dictionary = game.snapshot()
	d["tutorial_active"] = tutorial_active
	d["tutorial_step"] = tutorial_step
	store.save_run(d)
	view.run_summary = store.run_summary()


func _clear_saved_run() -> void:
	store.clear_run()
	view.run_summary = {}
	_dismiss_tip()


## Keep the carried shop saved whenever it changes during a campaign run.
func _sync_shop() -> void:
	if game.mode != "campaign":
		return
	if game.shop_version == _saved_shop_version:
		return
	_saved_shop_version = game.shop_version
	store.record_shop(game.export_shop())


# ---- screens --------------------------------------------------------------

func _set_screen(s: String) -> void:
	screen = s
	view.screen = s
	_set_focus(_default_focus(s))
	_sync_static_hud()
	view.queue_redraw()


func _default_focus(s: String) -> String:
	match s:
		"menu":
			return "continue"
		"chapters":
			return "start_chapter:%d" % clampi(store.unlocked_chapter - 1, 0, game.CHAPTERS.size() - 1)
		"settings":
			return "toggle:dark_mode"
		"help":
			return "back"
		"whats_new":
			var f := "All"
			if view != null and (view.whats_new_filter in ChangelogScript.FILTERS):
				f = String(view.whats_new_filter)
			return "filter:" + f
		"pause":
			return "resume"
		"confirm":
			return "confirm_no"
		"result":
			if String(result_info.get("kind", "")) == "win":
				return "endless" if game.chapter_index >= game.CHAPTERS.size() - 1 else "next_chapter"
			return "replay"
	return ""


func _set_focus(id: String) -> void:
	focus_id = id
	view.focus_id = id
	if view != null:
		view.queue_redraw()


func _move_focus(dir: int) -> void:
	var ids: Array = view.nav_ids
	if ids.is_empty():
		return
	var cur := -1
	for i in range(ids.size()):
		if String(ids[i]) == focus_id:
			cur = i
			break
	var nxt := 0
	if cur == -1:
		nxt = 0 if dir > 0 else ids.size() - 1
	else:
		nxt = (cur + dir + ids.size()) % ids.size()
	_set_focus(String(ids[nxt]))


func _activate_focus() -> void:
	var reg = view.region_by_id(focus_id)
	if reg == null:
		return
	_do_action(String(reg.action), reg.get("arg"))


func open_menu(preserve_force_tutorial: bool = false) -> void:
	tutorial_active = false
	tutorial_skip_armed = 0.0
	if not preserve_force_tutorial:
		force_tutorial = false
	view.tutorial = {}
	_dismiss_tip()
	_set_screen("menu")


func open_whats_new() -> void:
	view.whats_new_page = 0
	var latest := ChangelogScript.latest_id()
	if store.changelog_seen != latest:
		store.changelog_seen = latest
		store.save_progress()
	_set_screen("whats_new")


func open_chapters() -> void:
	_set_screen("chapters")


func open_settings(from: String) -> void:
	return_screen = from
	reset_armed = 0.0
	view.settings_armed_reset = false
	_set_screen("settings")


func open_help(from: String) -> void:
	return_screen = from
	_set_screen("help")


func back() -> void:
	match screen:
		"chapters", "whats_new":
			open_menu()
		"settings", "help":
			reset_armed = 0.0
			view.settings_armed_reset = false
			if return_screen == "pause":
				_set_screen("pause")
			else:
				open_menu()


# ---- confirm dialog -------------------------------------------------------

func _confirm(kind: String, arg = null, from: String = "pause") -> void:
	confirm_kind = kind
	confirm_arg = arg
	confirm_from = from
	view.confirm_info = _confirm_text(kind, arg)
	_set_screen("confirm")


func _confirm_text(kind: String, arg) -> Dictionary:
	if kind == "restart":
		var what := "chapter"
		if game.mode == "endless":
			what = "endless run"
		return {
			"title": "Restart %s?" % what,
			"body": "Your current run — Day %d, %d coins — will be discarded. Stars and best scores are kept." % [game.day, game.coins],
			"yes": "Restart",
			"no": "Keep baking",
		}
	var rs: Dictionary = view.run_summary
	var saved := "your saved run"
	if not rs.is_empty():
		if String(rs.mode) == "endless":
			saved = "your saved endless run (Day %d, %d coins)" % [int(rs.day), int(rs.coins)]
		else:
			saved = "your saved Chapter %d run (Day %d, %d coins)" % [int(rs.chapter_index) + 1, int(rs.day), int(rs.coins)]
	if kind == "training":
		return {
			"title": "Replay training?",
			"body": "Start the guided practice shift? This discards %s. Chapters, stars and shop stay." % saved,
			"yes": "Start training",
			"no": "Keep saved run",
		}
	return {
		"title": "Replace saved run?",
		"body": "Starting a fresh run will discard %s." % saved,
		"yes": "Start fresh",
		"no": "Keep saved run",
	}


func _cancel_confirm() -> void:
	sfx.play("click")
	_set_screen(confirm_from)


func _accept_confirm() -> void:
	var kind := confirm_kind
	var arg = confirm_arg
	confirm_kind = ""
	confirm_arg = null
	if kind == "restart":
		_restart_run()
	elif kind == "training":
		_start_training_replay()
	else:
		_clear_saved_run()
		if arg is Dictionary and String(arg.get("kind", "")) == "chapter":
			start_chapter(int(arg.index))
		else:
			start_endless()


# ---- starting runs --------------------------------------------------------

func start_chapter(index: int) -> void:
	game.start_chapter(index, store.shop)
	_begin_run()


func start_endless() -> void:
	game.start_endless()  # always the fresh starter stall; store.shop stays for campaign
	_begin_run()


func _begin_run() -> void:
	if collapse_next_run:
		collapse_next_run = false
		game.rep = 1
	result_info = {}
	view.result_info = {}
	view.confirm_info = {}
	speed_idx = clampi(store.speed_idx, 0, 2)
	view.speed_idx = speed_idx
	view.reset_fx()
	view.tip = {}
	_tip_queue.clear()
	_tip_cooldown = 6.0
	_saved_shop_version = -1
	_sync_shop()
	_last_saved_day = game.day
	_set_screen("game")
	tutorial_active = false
	tutorial_skip_armed = 0.0
	view.tutorial = {}
	if game.mode == "campaign" and game.chapter_index == 0 and (not store.tutorial_done or force_tutorial):
		_begin_tutorial()
	else:
		game.calm = false
		game.training = false
		game.awaiting_start = true
	if tutorial_active:
		view.banner = {}
	else:
		view.banner = {"title": "DAY 1 — READY", "sub": "Bake your first recipe to start the clock", "t": 0.0, "life": 4.0}
	_sync_static_hud()


func _restart_run() -> void:
	_clear_saved_run()
	if game.mode == "campaign":
		start_chapter(game.chapter_index)
	else:
		start_endless()


func _request_chapter(index: int) -> void:
	var rs: Dictionary = view.run_summary
	if not rs.is_empty():
		if String(rs.mode) == "campaign" and int(rs.chapter_index) == index:
			sfx.play("click")
			if _resume_run():
				return
			# The saved snapshot was invalid and cleared; open the requested chapter fresh.
			start_chapter(index)
			return
		else:
			_confirm("replace", {"kind": "chapter", "index": index}, "chapters")
			return
	sfx.play("click")
	start_chapter(index)


func _request_endless() -> void:
	var rs: Dictionary = view.run_summary
	if not rs.is_empty():
		if String(rs.mode) == "endless":
			sfx.play("click")
			if _resume_run():
				return
			start_endless()
			return
		else:
			_confirm("replace", {"kind": "endless", "index": 0}, "chapters")
			return
	sfx.play("click")
	start_endless()


func _resume_run() -> bool:
	var d: Dictionary = store.load_run()
	if d.is_empty() or not game.restore(d):
		store.clear_run()
		view.run_summary = {}
		return false
	result_info = {}
	view.result_info = {}
	speed_idx = clampi(store.speed_idx, 0, 2)
	view.speed_idx = speed_idx
	view.reset_fx()
	view.tip = {}
	_tip_queue.clear()
	_tip_cooldown = 6.0
	_saved_shop_version = game.shop_version
	_last_saved_day = game.day
	tutorial_active = bool(d.get("tutorial_active", false))
	tutorial_step = clampi(int(d.get("tutorial_step", store.tutorial_step)), 0, 4)
	tutorial_skip_armed = 0.0
	store.tutorial_step = tutorial_step
	game.calm = tutorial_active
	game.training = tutorial_active
	_set_screen("game")
	_sync_tutorial()
	_sync_static_hud()
	view.run_summary = store.run_summary()
	var sub := "Day %d  ·  %d coins  ·  %d orders served" % [game.day, game.coins, game.served]
	if game.awaiting_start and not tutorial_active:
		sub = "Ready — bake your first recipe to start the clock"
	elif game.mode == "endless":
		sub = "Endless  ·  " + sub
	view.banner = {"title": "WELCOME BACK", "sub": sub, "t": 0.0, "life": 2.6}
	return true


func _open_pause() -> void:
	if screen != "game":
		return
	_save_snapshot()
	_sync_shop()
	_dismiss_tip()
	sfx.play("click")
	_set_screen("pause")


func _resume() -> void:
	_set_screen("game")


func _set_speed(i: int) -> void:
	speed_idx = clampi(i, 0, 2)
	view.speed_idx = speed_idx
	store.speed_idx = speed_idx
	store.save_settings()
	sfx.play("click")


func _cycle_speed() -> void:
	_set_speed((speed_idx + 1) % 3)


# ---- tutorial -------------------------------------------------------------

func _begin_tutorial() -> void:
	tutorial_active = true
	tutorial_step = clampi(int(store.tutorial_step), 0, 4)
	tutorial_skip_armed = 0.0
	game.training = true
	game.calm = true
	game.awaiting_start = false
	_seed_training_orders()
	_sync_tutorial()


## Keep matching practice orders in the queue for whichever lesson is active,
## including when a tutorial step is restored without a run snapshot.
func _seed_training_orders() -> void:
	match tutorial_step:
		0, 1:
			if game.tickets_for("cookie") == 0:
				game.add_order("cookie", 40.0, true)
		2:
			if game.tickets_for(game.craving) == 0:
				game.add_order(game.craving, 40.0, true)
		3:
			var need := maxi(0, 5 - game.served - game.tickets.size())
			for j in range(need):
				var oid: String = game.craving if j % 2 == 0 else _training_other_recipe()
				game.add_order(oid, 40.0, true)


func _sync_tutorial() -> void:
	if not tutorial_active:
		view.tutorial = {}
		return
	var text := ""
	var sub := ""
	var target := Rect2()
	var done := false
	match tutorial_step:
		0:
			text = "First order: bake a Cookie"
			sub = "The customer is waiting on the left · click Cookie (or press 2)"
			target = view.recipe_card_rect(1)
		1:
			text = "Follow it to the shelf"
			sub = "Mixer → oven → shelf — the waiting order sells itself"
			target = view.OVEN_RECT
		2:
			text = "Bake the HOT recipe"
			var hot_idx: int = game.recipe_index(game.craving)
			var hot_name := String(game.RECIPES[hot_idx].name) if hot_idx >= 0 else "the HOT one"
			sub = "HOT pays ×1.6 and is ordered most — bake %s" % hot_name
			target = view.recipe_card_rect(hot_idx if hot_idx >= 0 else 0)
		3:
			text = "Serve 5 orders"
			sub = "%d / 5 served · match shelf stock to orders on the left" % mini(5, game.served)
			target = view.TICKETS_RECT
		_:
			done = true
			text = "Training done — you're on shift!"
			sub = "Start shift begins Day 1 fresh · click NEXT STEP to bake or buy"
	view.tutorial = {
		"text": text,
		"sub": sub,
		"target": target,
		"done": done,
		"skip_armed": tutorial_skip_armed > 0.0,
		"step": tutorial_step,
		"total": 5,
		"labels": ["Bake Cookie", "Watch it sell", "Bake HOT", "Serve 5", "Start shift"],
	}


func _set_tutorial_step(step: int) -> void:
	tutorial_step = clampi(step, 0, 4)
	store.tutorial_step = tutorial_step
	store.save_progress()
	tutorial_skip_armed = 0.0
	if tutorial_step >= 4:
		sfx.play("buy")
	# on-the-job training: keep matching practice orders in the queue so the
	# next lesson can be practised straight away instead of waiting on RNG
	_seed_training_orders()
	_sync_tutorial()
	_save_snapshot()


func _training_other_recipe() -> String:
	for rec in game.RECIPES:
		if game.unlocked.has(rec.id) and String(rec.id) != game.craving:
			return String(rec.id)
	return game.craving


func _tutorial_event(ev: Dictionary) -> void:
	match String(ev.type):
		"queued":
			if tutorial_step == 0 and String(ev.get("recipe", "")) == "cookie":
				_set_tutorial_step(1)
		"sale":
			if tutorial_step == 1:
				_set_tutorial_step(2)
			elif tutorial_step == 2 and _sale_is_hot(ev):
				_set_tutorial_step(3)
			elif tutorial_step == 3 and game.served >= 5:
				_set_tutorial_step(4)


func _sale_is_hot(ev: Dictionary) -> bool:
	var i: int = game.recipe_index(String(ev.recipe))
	if i < 0:
		return false
	return int(ev.payout) > int(game.RECIPES[i].price)


func _tutorial_skip_pressed() -> void:
	if tutorial_skip_armed > 0.0:
		_finish_tutorial(true)
	else:
		tutorial_skip_armed = 2.5
		sfx.play("click")
		_sync_tutorial()


func _finish_tutorial(skipped: bool) -> void:
	tutorial_active = false
	tutorial_skip_armed = 0.0
	force_tutorial = false
	store.tutorial_done = true
	store.tutorial_step = 0
	store.save_progress()
	view.tutorial = {}
	game.calm = false
	game.training = false
	# Training is a separate practice shift: open the real chapter on a clean Day 1.
	start_chapter(game.chapter_index)
	if skipped:
		view.toast("Training skipped — Day 1 starts fresh. How to play lives in the pause menu.")
	else:
		sfx.play("day")
		view.toast("Training complete — Day 1 starts now; click NEXT STEP to act")


# ---- contextual one-time tips ---------------------------------------------

func _maybe_tip(id: String) -> void:
	if store.tips_seen.has(id) or id in _tip_queue:
		return
	_tip_queue.append(id)


func _dismiss_tip() -> void:
	if view != null and not view.tip.is_empty():
		view.tip = {}


func _update_tips(delta: float) -> void:
	if _tip_cooldown > 0.0:
		_tip_cooldown = maxf(0.0, _tip_cooldown - delta)
	if screen != "game" or tutorial_active:
		return
	if not view.tip.is_empty() or _tip_cooldown > 0.0:
		return
	if _tip_queue.is_empty():
		if not store.tips_seen.has("expansion") and game.coins >= 25 and game.oven_level == 0 and game.mixer_level == 0 and game.shelf_level == 0:
			_tip_queue.append("expansion")
		else:
			return
	var id: String = _tip_queue.pop_front()
	if store.tips_seen.has(id):
		return
	var info := _tip_def(id)
	if info.is_empty():
		return
	view.tip = {"text": String(info.text), "target": info.target, "t": 0.0, "life": TIP_LIFE}
	store.tips_seen[id] = true
	store.save_progress()
	_tip_cooldown = TIP_COOLDOWN


func _tip_def(id: String) -> Dictionary:
	if id == "day":
		id = "day2"
	match id:
		"expansion":
			return {"text": "EXPANSION: coins buy oven slots, a faster mixer and shelf space", "target": Rect2(view.SHOP_RECT.position.x + 12, view.SHOP_RECT.position.y + 34, 304, 204)}
		"stale":
			return {"text": "Stale frees the slot for 0 coins — bake to the HOT pill", "target": view.SHELF_RECT}
		"undo":
			return {"text": "Mix queue full — press Q or click Undo to remove the last queued recipe", "target": Rect2(view.MIXER_RECT.position.x + 10, view.MIXER_RECT.position.y + 118, view.MIXER_RECT.size.x - 20, 46)}
		"day2":
			return {"text": "Day 2 of %d — goal %d coins" % [game.day_limit, game.target], "target": Rect2(424, 18, 260, 46)}
	return {}


# ---- loop -----------------------------------------------------------------

func _process(delta: float) -> void:
	elapsed += delta
	game.calm = tutorial_active
	game.training = tutorial_active
	if tutorial_active:
		if tutorial_skip_armed > 0.0:
			tutorial_skip_armed -= delta
			if tutorial_skip_armed <= 0.0:
				tutorial_skip_armed = 0.0
		_sync_tutorial()
	if reset_armed > 0.0:
		var was_armed := reset_armed > 0.0
		reset_armed -= delta
		view.settings_armed_reset = reset_armed > 0.0
		if was_armed and reset_armed <= 0.0:
			view.queue_redraw()
	if screen == "game":
		game.step(delta * SPEEDS[speed_idx])
		_handle_events()
		if screen == "game":
			if game.day != _last_saved_day:
				_last_saved_day = game.day
				_sync_shop()
				_save_snapshot()
			_sync_shop()
			_update_tips(delta)
		if demo and screen == "game":
			_demo_step(delta * SPEEDS[speed_idx])
	elif screen == "result" and demo:
		demo_result_timer += delta
		if demo_result_timer > 1.2:
			demo_result_timer = 0.0
			_demo_advance_result()
	if shot_path != "" and not shot_taken and elapsed >= shot_delay:
		shot_taken = true
		_save_shot()
	_sync_static_hud()
	if _screen_needs_redraw():
		view.queue_redraw()


## Only animate/repaint when this screen actually changes. Static menus, pause
## and loss screens are cached by the canvas; input events queue their own redraw.
func _screen_needs_redraw() -> bool:
	if view == null:
		return false
	if screen == "game":
		return true
	if screen == "result" and String(result_info.get("kind", "")) == "win" and not view.reduce_motion:
		return true
	if reset_armed > 0.0:
		return true
	return view.has_transient_fx()


func _handle_events() -> void:
	for ev in game.drain_events():
		view.on_event(ev)
		_sfx_for(ev)
		if ev.type == "wasted":
			_maybe_tip("stale")
		elif ev.type == "new_day" and int(ev.day) == 2:
			_maybe_tip("day2")
		if tutorial_active:
			_tutorial_event(ev)
		if ev.type == "level_complete":
			_on_level_complete()
		elif ev.type == "game_over":
			_on_game_over(ev)


func _sfx_for(ev: Dictionary) -> void:
	match String(ev.type):
		"sale":
			sfx.play("sale")
		"queued":
			sfx.play("queue")
		"unlock", "upgrade":
			sfx.play("buy")
		"ticket_expired":
			sfx.play("expire")
		"trend_shift":
			sfx.play("shift")
		"new_day":
			sfx.play("day")


func _on_level_complete() -> void:
	_sync_shop()
	var stars: int = game.stars_for_finish()
	var rec: Dictionary = store.record_chapter(game.chapter_index, stars, game.total_earned)
	_clear_saved_run()
	_tip_queue.clear()
	result_info = {
		"kind": "win",
		"stars": stars,
		"new_best": bool(rec.new_stars),
		"unlocked_next": bool(rec.unlocked_next),
		"endless_now": bool(rec.endless_now),
	}
	view.result_info = result_info
	sfx.play("win")
	_set_screen("result")


func _on_game_over(ev: Dictionary) -> void:
	if game.mode == "endless":
		var nb: bool = store.record_endless(game.total_earned)
		result_info = {"kind": "endless", "new_best": nb}
	else:
		_sync_shop()
		result_info = {"kind": "lose", "reason": String(ev.get("reason", "rep"))}
	_clear_saved_run()
	_tip_queue.clear()
	view.result_info = result_info
	sfx.play("lose")
	_set_screen("result")


# ---- input ----------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if view != null:
		view.queue_redraw()
	if screen == "whats_new" and event is InputEventMouseButton and event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		_do_action("whats_new_page", -1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
		return
	if event is InputEventMouseMotion:
		view.hover_pos = event.position
		var hit = view.region_at(event.position)
		if hit != null:
			_set_focus(String(hit.id))
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
		else:
			Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		view.hover_pos = event.position
		_dismiss_tip()
		var hit = view.region_at(event.position)
		if hit != null:
			_set_focus(String(hit.id))
			_do_action(String(hit.action), hit.get("arg"))
	elif event is InputEventKey and event.pressed and not event.echo:
		_on_key(event.keycode, event.shift_pressed)


func _on_key(code: int, shift: bool = false) -> void:
	if view != null:
		view.queue_redraw()
	match code:
		KEY_ESCAPE:
			_key_escape()
		KEY_LEFT, KEY_UP, KEY_A, KEY_W:
			_move_focus(-1)
		KEY_RIGHT, KEY_DOWN, KEY_D, KEY_S:
			_move_focus(1)
		KEY_TAB:
			_move_focus(-1 if shift else 1)
		KEY_ENTER, KEY_KP_ENTER:
			_activate_focus()
		KEY_SPACE:
			if screen == "game":
				_open_pause()
			elif screen == "pause":
				sfx.play("click")
				_resume()
			else:
				_activate_focus()
		KEY_R:
			if screen == "game" or screen == "pause":
				_confirm("restart", null, screen if screen == "pause" else "game")
		KEY_Q:
			if screen == "game":
				_undo_queue()
		KEY_F:
			if screen == "game":
				_cycle_speed()
		KEY_F11:
			_do_action("toggle", "fullscreen")
		KEY_T:
			if screen != "confirm":
				_do_action("toggle", "dark_mode")
		KEY_M:
			if screen != "confirm":
				_do_action("toggle_mute", null)
		KEY_PAGEUP:
			if screen == "whats_new":
				_do_action("whats_new_page", -1)
		KEY_PAGEDOWN:
			if screen == "whats_new":
				_do_action("whats_new_page", 1)
		_:
			if code >= KEY_1 and code <= KEY_5 and screen == "game":
				_do_action("recipe", code - KEY_1)


func _key_escape() -> void:
	match screen:
		"game":
			_open_pause()
		"pause":
			sfx.play("click")
			_resume()
		"confirm":
			_cancel_confirm()
		"chapters", "settings", "help", "whats_new":
			sfx.play("click")
			back()
		"result":
			sfx.play("click")
			open_menu()


func _do_action(action: String, arg) -> void:
	if view != null:
		view.queue_redraw()
	match action:
		"continue":
			sfx.play("click")
			if not view.run_summary.is_empty() and _resume_run():
				return
			start_chapter(clampi(store.unlocked_chapter - 1, 0, game.CHAPTERS.size() - 1))
		"chapters":
			sfx.play("click")
			open_chapters()
		"settings":
			sfx.play("click")
			open_settings("menu")
		"help":
			sfx.play("click")
			open_help("menu")
		"whats_new":
			sfx.play("click")
			open_whats_new()
		"whats_new_filter":
			sfx.play("click")
			view.whats_new_filter = String(arg)
			view.whats_new_page = 0
			if screen == "whats_new":
				_set_focus("filter:" + String(arg))
			view.queue_redraw()
		"whats_new_page":
			sfx.play("click")
			view.whats_new_page = maxi(0, view.whats_new_page + int(arg))
			view.queue_redraw()
		"toggle_mute":
			_toggle_mute()
		"replay_tips":
			_replay_tips()
		"replay_training":
			_request_replay_training()
		"quit":
			if _quit_ready:
				return
			_quit_ready = true
			_sync_shop()
			get_tree().quit()
		"start_chapter":
			_request_chapter(int(arg))
		"endless":
			if store.endless_unlocked:
				_request_endless()
			else:
				sfx.play("error")
				view.toast("Finish Chapter 5 to unlock endless mode")
		"back":
			sfx.play("click")
			back()
		"toggle":
			_toggle_setting(String(arg))
		"vol_down":
			_adjust_volume(-0.1)
		"vol_up":
			_adjust_volume(0.1)
		"reset_progress":
			_reset_progress_pressed()
		"recipe":
			_recipe_pressed(int(arg))
		"undo":
			_undo_queue()
		"upgrade":
			_upgrade_pressed(String(arg))
		"pause":
			_open_pause()
		"resume":
			sfx.play("click")
			_resume()
		"speed":
			if arg == null:
				_cycle_speed()
			else:
				_set_speed(int(arg))
		"restart":
			_confirm("restart", null, "pause")
		"open_help":
			sfx.play("click")
			open_help("pause")
		"open_settings":
			sfx.play("click")
			open_settings("pause")
		"to_menu":
			sfx.play("click")
			open_menu()
		"confirm_yes":
			_accept_confirm()
		"confirm_no":
			_cancel_confirm()
		"tutorial_skip":
			_tutorial_skip_pressed()
		"tutorial_done":
			_finish_tutorial(false)
		"next_chapter":
			sfx.play("click")
			start_chapter(clampi(game.chapter_index + 1, 0, game.CHAPTERS.size() - 1))
		"replay":
			sfx.play("click")
			_restart_run()
		"menu":
			sfx.play("click")
			open_menu()


func _undo_queue() -> void:
	if game.cancel_last_queued():
		_handle_events()
		if screen == "game":
			_save_snapshot()
		view.toast("Removed the last queued recipe")
	else:
		view.toast("Nothing queued to undo")


func _recipe_pressed(i: int) -> void:
	if i < 0 or i >= game.RECIPES.size():
		return
	var rec = game.RECIPES[i]
	if tutorial_active and not game.unlocked.has(rec.id):
		sfx.play("error")
		view.toast("Finish training to unlock recipes")
		return
	if game.unlocked.has(rec.id):
		if not game.queue_recipe(i):
			sfx.play("error")
			if game.mix_queue.size() >= game.MIX_QUEUE_CAP:
				view.toast("Mix queue is full — wait, or press Q to undo")
				_maybe_tip("undo")
			else:
				view.toast("Can't queue that right now")
			_handle_events()
			return
	else:
		if not game.buy_recipe(i):
			sfx.play("error")
			view.toast("Need %d coins to unlock %s — you have %d" % [int(rec.cost), rec.name, game.coins])
			_handle_events()
			return
	_after_action()


func _upgrade_pressed(kind: String) -> void:
	if tutorial_active:
		sfx.play("error")
		view.toast("Finish training to upgrade the shop")
		return
	var ok := false
	var cost := -1
	match kind:
		"oven":
			cost = game.oven_cost()
			ok = game.buy_oven()
		"mixer":
			cost = game.mixer_cost()
			ok = game.buy_mixer()
		"shelf":
			cost = game.shelf_cost()
			ok = game.buy_shelf()
	if not ok:
		sfx.play("error")
		if cost < 0:
			view.toast("Already at maximum")
		else:
			var up_names := {"oven": "Extra oven slot", "mixer": "Faster mixer", "shelf": "Bigger shelf"}
			view.toast("Need %d coins for %s — you have %d" % [cost, String(up_names.get(kind, "that upgrade")), game.coins])
		_handle_events()
		return
	_after_action()


func _after_action() -> void:
	_handle_events()
	if screen == "game" and not game.game_over and not game.level_complete:
		_sync_shop()
		_save_snapshot()


func _toggle_mute() -> void:
	if store == null:
		return
	if store.sfx_volume > 0.0:
		_unmute_volume = store.sfx_volume
		store.sfx_volume = 0.0
		store.save_settings()
		sfx.set_volume(0.0)
		view.toast("Sound muted · press M to unmute")
	else:
		store.sfx_volume = clampf(_unmute_volume if _unmute_volume > 0.0 else 0.7, 0.0, 1.0)
		store.save_settings()
		sfx.set_volume(store.sfx_volume)
		sfx.play("click")
		view.toast("Sound on — %d%% · M to mute" % int(round(store.sfx_volume * 100.0)))


func _replay_tips() -> void:
	store.tips_seen = {}
	store.save_progress()
	sfx.play("click")
	view.toast("Contextual tips will show again as you play")


func _request_replay_training() -> void:
	sfx.play("click")
	if store.has_run():
		_confirm("training", null, "help" if screen == "help" else "menu")
	else:
		_start_training_replay()


func _start_training_replay() -> void:
	_clear_saved_run()
	force_tutorial = true
	store.tutorial_step = 0
	store.save_progress()
	start_chapter(0)


func _toggle_setting(arg: String) -> void:
	sfx.play("click")
	match arg:
		"dark_mode":
			store.dark_mode = not store.dark_mode
			view.toast("Dark mode on" if store.dark_mode else "Light mode on")
		"fullscreen":
			store.fullscreen = not store.fullscreen
		"reduce_motion":
			store.reduce_motion = not store.reduce_motion
	store.save_settings()
	_apply_settings()


func _adjust_volume(d: float) -> void:
	var v: float = round((store.sfx_volume + d) * 10.0) / 10.0
	store.sfx_volume = clampf(v, 0.0, 1.0)
	store.save_settings()
	sfx.set_volume(store.sfx_volume)
	sfx.play("click")


func _reset_progress_pressed() -> void:
	if reset_armed > 0.0:
		reset_armed = 0.0
		view.settings_armed_reset = false
		store.reset_progress()
		game.reset_shop_fresh()
		_saved_shop_version = game.shop_version
		view.run_summary = {}
		sfx.play("expire")
		if return_screen == "pause":
			# A reset from pause must not leave a live run with stale station
			# capacity or allow it to recreate its snapshot on exit.
			open_menu()
		view.toast("Progress cleared — chapters, stars, shop and saves")
	else:
		reset_armed = 2.5
		view.settings_armed_reset = true
		sfx.play("click")


# ---- dev autopilot + screenshots -------------------------------------------

func _demo_step(_delta: float) -> void:
	demo_timer -= _delta
	if demo_timer > 0.0:
		return
	demo_timer = 0.5
	var queued_or_active: int = game.mix_queue.size() + (1 if game.mix_active != "" else 0)
	if queued_or_active < 2:
		var pick := -1
		var best := 1e9
		for t in game.tickets:
			if t.patience < best:
				best = t.patience
				pick = game.recipe_index(t.recipe)
		if pick == -1:
			pick = game.recipe_index(game.craving)
		if pick >= 0 and game.unlocked.has(game.RECIPES[pick].id):
			_recipe_pressed(pick)
	if game.coins >= 25:
		if not game.unlocked.has("croissant") and game.coins >= 30:
			_recipe_pressed(2)
		elif game.oven_level < 1 and game.oven_cost() > 0:
			_upgrade_pressed("oven")
		elif not game.unlocked.has("muffin") and game.coins >= 55:
			_recipe_pressed(3)
		elif game.mixer_level < 1 and game.mixer_cost() > 0:
			_upgrade_pressed("mixer")
		elif game.shelf_level < 1 and game.shelf_cost() > 0:
			_upgrade_pressed("shelf")


func _demo_advance_result() -> void:
	if String(result_info.get("kind", "")) == "win":
		if game.mode == "campaign" and game.chapter_index < game.CHAPTERS.size() - 1:
			start_chapter(game.chapter_index + 1)
		else:
			start_endless()
	else:
		_restart_run()


func _save_shot() -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png(shot_path)
	shot_path = ""
	await get_tree().process_frame
	get_tree().quit()
