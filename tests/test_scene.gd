extends SceneTree
## Headless smoke test for the real scene: menus, settings, tutorial, campaign, results.
## Run with a throwaway XDG_DATA_HOME so real settings/progress aren't touched:
##   XDG_DATA_HOME=/tmp/rd-test ./Godot --headless --path . --script res://tests/test_scene.gd

const ChangelogScript := preload("res://scripts/changelog.gd")

var failures := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		failures += 1
		print("  FAIL  ", msg)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# Hermetic save dir: never touch the player's real settings/progress.
	var data_dir := OS.get_temp_dir().path_join("crumb-shift-test-scene")
	for f in ["settings.cfg", "progress.cfg", "run.cfg"]:
		var p := data_dir.path_join(f)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	OS.set_environment("RD_DATA_DIR", data_dir)
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame
	var g = scene.game
	var store = scene.store

	# ---- menu & navigation
	check(scene.screen == "menu", "starts on the main menu")
	check(scene.hud_static != null and scene.hud_static.static_pass and not scene.hud_static.visible, "cached static HUD layer exists and stays hidden behind menus")
	check(String(scene.view._menu_primary().get("sub", "")).contains("guided tutorial"), "fresh shop menu advertises the guided tutorial")
	check(store != null and scene.view.store == store, "store is wired into the view")
	scene._do_action("chapters", null)
	check(scene.screen == "chapters", "chapters screen opens")
	scene._do_action("back", null)
	check(scene.screen == "menu", "back returns to the menu")
	scene._do_action("settings", null)
	check(scene.screen == "settings", "settings screen opens")
	await process_frame
	check("replay_tips" in scene.view.nav_ids and scene.view.region_by_id("replay_tips") != null, "settings exposes a Replay tips button")
	store.tips_seen["expansion"] = true
	scene._do_action("replay_tips", null)
	check(store.tips_seen.is_empty() and scene.view.toast_msg.contains("tips"), "Replay tips clears seen tips so they show again")
	var dark_before: bool = store.dark_mode
	scene._do_action("toggle", "dark_mode")
	check(scene.view.dark == (not dark_before) and store.dark_mode == (not dark_before), "dark mode toggles and applies to the view")
	scene._do_action("toggle", "dark_mode")
	scene._do_action("toggle", "reduce_motion")
	check(scene.view.reduce_motion == store.reduce_motion, "reduce motion toggles and applies")
	scene._do_action("toggle", "reduce_motion")
	var vol_before: float = store.sfx_volume
	scene._do_action("vol_down", null)
	check(store.sfx_volume < vol_before, "volume minus lowers the sound level")
	scene._do_action("vol_up", null)
	scene._do_action("back", null)
	check(scene.screen == "menu", "settings back returns to the menu")
	scene._do_action("help", null)
	check(scene.screen == "help", "help screen opens")
	await process_frame
	check(scene.view.region_by_id("replay_training") != null, "How to play exposes a Replay training button")
	check(String(scene._confirm_text("training", null).get("title", "")) == "Replay training?", "training replay asks before replacing a saved run")
	scene._do_action("back", null)
	check(scene.screen == "menu", "help back returns to the menu")
	await process_frame

	print("[whats new, mute and menu buttons]")
	var mids: Array = scene.view.nav_ids
	check("whats_new" in mids and "endless" in mids and "toggle_mute" in mids, "main menu exposes What's New, Endless and quick mute buttons")
	check(store.changelog_seen == "", "What's New starts unseen on fresh progress")
	var vol0: float = store.sfx_volume
	scene._do_action("toggle_mute", null)
	check(is_zero_approx(store.sfx_volume) and scene.view.toast_msg.contains("muted"), "quick mute silences sound")
	scene._do_action("toggle_mute", null)
	check(is_equal_approx(store.sfx_volume, vol0), "second quick mute restores the volume")
	scene._do_action("whats_new", null)
	check(scene.screen == "whats_new" and store.changelog_seen == ChangelogScript.latest_id(), "What's New opens and records the latest update as seen")
	await process_frame
	check(scene.view.region_by_id("filter:QoL") != null and scene.focus_id == "filter:All", "changelog shows category filter buttons and focuses All")
	scene._do_action("whats_new_filter", "QoL")
	check(scene.view.whats_new_filter == "QoL" and scene.focus_id == "filter:QoL", "QoL filter selects and focuses QoL entries")
	scene._do_action("whats_new_page", 1)
	check(scene.view.whats_new_page == 1, "changelog pager moves to older entries")
	scene._do_action("back", null)
	check(scene.screen == "menu", "Back returns from What's New to the menu")

	# ---- start chapter 1 with fresh tutorial
	scene._do_action("continue", null)
	check(scene.screen == "game" and g.mode == "campaign" and g.chapter_index == 0, "Continue starts chapter 1")
	check(scene.hud_static.visible and scene.hud_static.screen == "game", "starting a run shows the static HUD layer behind the live layer")
	check(scene._screen_needs_redraw(), "live game screen requests continuous redraws")
	check(g.target == 120 and g.day_limit == 5, "chapter 1 has the 120-coin / 5-day goal")
	check(scene.tutorial_active and scene.tutorial_step == 0 and g.calm and g.training and not g.awaiting_start, "first run shows training step 0 and freezes the chapter world")
	check(String(scene.view.tutorial.get("text", "")) == "First order: bake a Cookie", "training step 0 names the first action")
	check(int(scene.view.tutorial.get("step", -1)) == 0 and int(scene.view.tutorial.get("total", 0)) == 5, "training card tracks step 1 of 5")
	check(scene.view.tutorial.get("labels", []).size() == 5, "training card lists the on-the-job checklist")
	check(scene.view.banner.is_empty(), "tutorial card is not covered by a welcome banner")
	check(g.tickets_for("cookie") == 1 and bool(g.tickets[0].get("practice", false)), "training starts with a real untimed Cookie practice order")

	# training protects the shop economy and resets it on Start shift
	g.coins = 100
	scene._do_action("upgrade", "oven")
	check(g.oven_slots.size() == 2 and scene.view.toast_msg.contains("Finish training"), "training blocks shop upgrades")
	scene._do_action("recipe", 2)
	check(not g.unlocked.has("croissant") and scene.view.toast_msg.contains("Finish training"), "training blocks recipe unlocks")
	g.coins = 0

	scene._do_action("recipe", 1)
	check(g.mix_active == "cookie", "clicking Cookie starts mixing it")
	check(g.covered_ticket_ids().has(int(g.tickets[0].id)), "the practice order glows once its Cookie starts mixing")
	check(scene.tutorial_step == 1, "training advances after the first queue")

	# step 1: bake the Cookie for the waiting training order
	for i in range(60):
		g.step(0.05)
	scene._handle_events()
	check(g.served == 1 and scene.tutorial_step == 2, "baking the Cookie fulfils the training order and reaches the HOT step")
	check(g.tickets_for(g.craving) >= 1, "a HOT order is seeded for the next lesson")
	check(is_zero_approx(g.day_time) and g.day == 1 and bool(g.tickets[0].get("practice", false)), "training freezes the chapter clock; waiting orders are untimed practice")

	# step 2: bake & sell the HOT recipe
	var hot: String = g.craving
	var hot_idx: int = g.recipe_index(hot)
	scene._do_action("recipe", hot_idx)
	for i in range(80):
		g.step(0.05)
	scene._handle_events()
	check(g.served == 2 and scene.tutorial_step == 3, "a HOT-priced sale advances the training to serve 5")
	check(int(scene.view.tutorial.get("step", -1)) == 3 and String(scene.view.tutorial.get("text", "")) == "Serve 5 orders", "training card explains the current step")
	check(g.tickets.size() == 3 and is_zero_approx(g.day_time), "serve-5 step seeds three practice orders with no clock pressure")

	# step 3: queue all three practice orders and let them bake & sell
	for t in g.tickets:
		scene._do_action("recipe", g.recipe_index(String(t.recipe)))
	for i in range(300):
		g.step(0.05)
	scene._handle_events()
	check(g.served == 5 and scene.tutorial_step == 4 and bool(scene.view.tutorial.get("done", false)), "5th served practice order shows the training complete card")
	check(String(scene.view.tutorial.get("text", "")).begins_with("Training done"), "training complete copy hands off to the shift")
	check(String(scene.view.tutorial.get("sub", "")).contains("NEXT STEP"), "complete card points at the next-step coach")

	scene._do_action("tutorial_done", null)
	check(not scene.tutorial_active and store.tutorial_done and not g.calm and not g.training, "Start shift finishes the training")
	check(scene.screen == "game" and g.day == 1 and is_zero_approx(g.day_time) and g.coins == 0 and g.served == 0 and g.total_earned == 0, "Start shift resets to a clean Day 1")
	check(g.awaiting_start and g.target == 120, "real shift opens ready; the clock waits for the first recipe")
	check(scene.view.toast_msg.contains("NEXT STEP"), "finishing the training explains the coach card")
	# the persistent coach card appears once the tutorial is over and acts on click
	g.mix_active = ""
	g.mix_queue.clear()
	g.tray.clear()
	g.tickets.clear()
	g.ticket_timer = 1e9
	g.coins = 0
	await process_frame
	await process_frame
	var coach = scene.view.region_by_id("coach")
	check(coach != null and String(coach.action) == "recipe", "NEXT STEP coach exposes a click action for its suggested bake")
	if coach != null:
		check(scene.view.next_recipe_idx() == int(coach.arg), "decision cue targets the same recipe the coach suggests")
		scene._do_action(String(coach.action), coach.arg)
		check(g.mix_active != "" or not g.mix_queue.is_empty(), "clicking the coach card queues the suggested recipe")
		check(not g.awaiting_start, "first queued recipe opens the shift and starts the clock")
		g.mix_active = ""
		g.mix_queue.clear()
	g.coins = 25
	g.mix_active = "loaf"
	check(scene.view.next_upgrade_kind() == "shelf", "affordable upgrade row is identified for the decision cue")
	g.mix_active = ""
	g.coins = 0

	# ---- pause, speed, undo
	scene._on_key(KEY_ESCAPE)
	check(scene.screen == "pause", "Esc pauses the game")
	scene._on_key(KEY_SPACE)
	check(scene.screen == "game", "Space resumes from pause")
	scene._on_key(KEY_SPACE)
	check(scene.screen == "pause", "Space pauses the game")
	scene._do_action("open_settings", null)
	check(scene.screen == "settings", "settings opens from pause")
	scene._do_action("back", null)
	check(scene.screen == "pause", "settings back returns to pause")
	scene._do_action("resume", null)
	check(scene.screen == "game", "Resume returns to the game")
	scene._do_action("speed", 2)
	check(scene.speed_idx == 2 and scene.view.speed_idx == 2, "speed chip sets 3×")
	check(store.speed_idx == 2, "speed choice is remembered in settings")

	# Q undo last queued recipe
	g.mix_active = ""
	g.mix_queue.clear()
	g.mix_queue.append("loaf")
	scene._on_key(KEY_Q)
	check(g.mix_queue.is_empty(), "Q removes the last queued recipe")
	# mixer Undo button is the mouse-accessible equivalent
	g.mix_queue.append("loaf")
	await process_frame
	await process_frame
	var undo_reg = scene.view.region_by_id("undo")
	check(undo_reg != null and String(undo_reg.get("action", "")) == "undo", "mixer exposes a clickable Undo button while recipes are queued")
	if undo_reg != null:
		scene._do_action(String(undo_reg.get("action", "")), undo_reg.get("arg"))
		check(g.mix_queue.is_empty(), "clicking Undo removes the last queued recipe")

	# ---- shop actions
	g.coins = 100
	scene._do_action("upgrade", "oven")
	check(g.oven_slots.size() == 3 and g.coins == 65, "oven upgrade adds a slot for 35 coins")
	scene._do_action("recipe", 2)
	check(g.unlocked.has("croissant") and g.coins == 35, "clicking a locked card unlocks it for 30")
	scene._do_action("recipe", 4)
	check(not g.unlocked.has("cinnamon") and scene.view.toast_msg.begins_with("Need 90"), "unaffordable unlock shows a coin toast")
	check(scene.view.toast_msg.contains("you have 35"), "unaffordable unlock toast reports current coins")
	scene._do_action("upgrade", "oven")
	check(g.coins == 35 and g.oven_slots.size() == 3, "unaffordable upgrade does not charge")
	check(scene.view.toast_msg.contains("Extra oven slot") and scene.view.toast_msg.contains("you have 35"), "unaffordable upgrade toast names the item and reports current coins")
	scene._do_action("upgrade", "shelf")
	check(g.coins == 10 and g.shelf.size() == 6, "affordable shelf upgrade adds 2 slots")
	check(scene.view.toast_msg.contains("goal scale"), "upgrade toast discloses the future goal scale")

	# ---- completing the chapter
	g.rep = 5
	g.total_earned = g.target
	g.step(0.01)
	scene._handle_events()
	check(scene.screen == "result" and String(scene.result_info.get("kind", "")) == "win", "reaching the goal completes the chapter")
	check(int(scene.result_info.get("stars", 0)) == 3, "finishing with 5 reputation earns 3 stars")
	check(store.stars[0] == 3 and store.unlocked_chapter == 2, "chapter result is saved and chapter 2 unlocks")
	check(store.shop.oven_level == 1 and store.shop.shelf_level == 1 and store.shop.unlocked.has("croissant"), "the shop built in chapter 1 is saved for carrying over")
	var exp2: int = g.preview_target_for(1, g.export_shop())
	check(exp2 > 300 and exp2 % g.TARGET_ROUND == 0, "chapter 2 previews a scaled goal for that shop")
	check(scene.view.run_summary.is_empty(), "finishing the chapter clears the autosave")
	scene._do_action("next_chapter", null)
	check(scene.screen == "game" and g.chapter_index == 1 and g.target == exp2, "Next chapter starts chapter 2 at the carried-shop goal")
	check(g.oven_slots.size() == 3 and g.shelf.size() == 6 and g.unlocked.has("croissant"), "chapter 2 keeps the carried ovens, shelf and recipes")
	check(not scene.tutorial_active, "tutorial does not repeat in later chapters")

	# ---- losing by reputation
	g.rep = 1
	g.tickets.append({"id": 950, "recipe": "loaf", "payout": 6, "patience": 0.05, "patience_max": 5.0})
	g.step(0.1)
	scene._handle_events()
	check(scene.screen == "result" and String(scene.result_info.get("kind", "")) == "lose" and String(scene.result_info.get("reason", "")) == "rep", "losing all reputation ends the run")
	check(scene.view.toast_msg.contains("Loaf order expired") and g.expired_orders == 1, "expiry names the expired order and shows the reputation loss")
	scene._do_action("replay", null)
	check(scene.screen == "game" and g.chapter_index == 1 and g.rep == 5 and g.total_earned == 0, "Try again replays the chapter fresh")
	check(g.oven_slots.size() == 3 and g.target == exp2, "Try again keeps the carried shop and its goal")
	check(g.awaiting_start, "Try again opens the fresh shift in the ready state")

	# ---- losing by day limit
	g.begin_shift()
	g.day = g.day_limit
	g.day_time = g.DAY_LENGTH - 0.01
	g.total_earned = 100
	g.step(0.02)
	scene._handle_events()
	check(scene.screen == "result" and String(scene.result_info.get("reason", "")) == "time", "running out of days ends the run with TIME'S UP")
	check(g.day == g.day_limit, "time-up keeps the final day number (no Day 6/5)")
	scene._do_action("menu", null)
	check(scene.screen == "menu", "Main menu returns to the menu")

	# ---- chapters screen reflects progress and endless locks
	scene._do_action("chapters", null)
	check(scene.screen == "chapters", "chapters screen reopens")
	scene._do_action("endless", null)
	check(scene.screen == "chapters" and g.chapter_index == 1, "endless is locked until chapter 5 is done")
	scene._do_action("start_chapter", 0)
	check(scene.screen == "game" and g.chapter_index == 0, "chapter 1 can be replayed from the chapter list")

	# ---- reset progress (two-step)
	scene._do_action("pause", null)
	scene._do_action("to_menu", null)
	scene._do_action("settings", null)
	scene._do_action("reset_progress", null)
	check(store.unlocked_chapter == 2 and scene.view.settings_armed_reset, "first reset click only arms the button")
	scene._do_action("reset_progress", null)
	check(store.unlocked_chapter == 1 and store.stars == [0, 0, 0, 0, 0] and not store.has_progress() and not scene.view.settings_armed_reset, "second reset click clears progress")
	check(store.tutorial_done, "reset keeps the tutorial marked as seen")
	check(store.shop.oven_level == 0 and store.shop.unlocked.size() == 2 and scene.view.run_summary.is_empty(), "reset clears the carried shop and the saved run")
	scene._do_action("back", null)
	check(scene.screen == "menu", "back to menu after reset")
	check(not scene.hud_static.visible, "static HUD layer hides again on the menu")

	# ---- endless run
	store.unlocked_chapter = 5
	store.endless_unlocked = true
	scene._do_action("endless", null)
	check(scene.screen == "game" and g.mode == "endless" and g.target == 0, "endless mode starts with no goal")
	g.rep = 1
	g.tickets.append({"id": 960, "recipe": "loaf", "payout": 6, "patience": 0.05, "patience_max": 5.0})
	g.step(0.1)
	scene._handle_events()
	check(scene.screen == "result" and String(scene.result_info.get("kind", "")) == "endless" and store.endless_best == 0, "endless run ends on reputation loss")
	scene._do_action("replay", null)
	check(scene.screen == "game" and g.mode == "endless", "endless Try again restarts endless mode")

	# =====================================================================
	# Focus, confirmations, autosave/resume, carried-shop preview, tips
	# =====================================================================
	scene.open_menu()
	store.reset_progress()
	g.reset_shop_fresh()
	scene._saved_shop_version = g.shop_version
	scene.view.run_summary = {}
	store.tutorial_done = true
	await process_frame

	print("[keyboard focus]")
	check(scene.focus_id == "continue" and "continue" in scene.view.nav_ids, "menu focuses Continue and exposes nav regions")
	var ids: Array = scene.view.nav_ids
	check(ids.size() >= 5 and ids[0] == "continue", "movement keys walk every menu control in order (Continue first)")
	check("toggle:dark_mode" in ids, "menu offers a quick dark mode switch to keyboard nav")
	var dark_was: bool = store.dark_mode
	scene._on_key(KEY_T)
	check(store.dark_mode == (not dark_was) and scene.view.dark == store.dark_mode, "T toggles the theme from the menu")
	scene._on_key(KEY_T)
	check(store.dark_mode == dark_was and scene.view.dark == dark_was, "T toggles the theme back")
	scene._on_key(KEY_RIGHT)
	check(scene.focus_id == String(ids[1]), "Right moves focus to the next control")
	scene._on_key(KEY_LEFT)
	check(scene.focus_id == "continue", "Left moves focus back")
	scene._on_key(KEY_D)
	check(scene.focus_id == String(ids[1]), "D moves focus forward like Right")
	scene._on_key(KEY_A)
	check(scene.focus_id == "continue", "A moves focus back like Left")
	scene._on_key(KEY_S)
	check(scene.focus_id == String(ids[1]), "S moves focus forward like Down")
	scene._on_key(KEY_W)
	check(scene.focus_id == "continue", "W moves focus back like Up")
	scene._on_key(KEY_LEFT)
	check(scene.focus_id == String(ids[ids.size() - 1]), "Left from the first control wraps to the last")
	scene._on_key(KEY_TAB)
	check(scene.focus_id == "continue", "Tab wraps forward back to the first")
	scene._on_key(KEY_TAB, true)
	check(scene.focus_id == String(ids[ids.size() - 1]), "Shift+Tab wraps backwards")
	var reg = scene.view.region_by_id("settings")
	check(reg != null, "controls carry stable ids for keyboard focus")
	if reg != null:
		var motion := InputEventMouseMotion.new()
		motion.position = reg.rect.get_center()
		scene._unhandled_input(motion)
		check(scene.focus_id == "settings", "hovering a control moves keyboard focus onto it")
	scene._set_focus("settings")
	scene._on_key(KEY_ENTER)
	await process_frame
	check(scene.screen == "settings" and scene.focus_id == "toggle:dark_mode", "Enter activates the focused control; settings focuses its first toggle")
	check("toggle:fullscreen" in scene.view.nav_ids and "reset_progress" in scene.view.nav_ids, "settings exposes all controls to keyboard nav")
	scene._on_key(KEY_ESCAPE)
	check(scene.screen == "menu", "Esc backs out of settings")
	scene._do_action("chapters", null)
	await process_frame
	check(scene.screen == "chapters" and scene.focus_id == "start_chapter:0", "chapters screen focuses the next playable chapter")
	check("endless" not in scene.view.nav_ids, "locked endless mode is not in the keyboard nav path")
	scene._on_key(KEY_ESCAPE)
	check(scene.screen == "menu", "Esc backs out of chapters")

	print("[autosave and resume]")
	scene._do_action("continue", null)
	check(scene.screen == "game" and g.mode == "campaign" and g.chapter_index == 0 and not scene.tutorial_active, "Continue starts a fresh chapter 1")
	check(g.awaiting_start, "a fresh chapter waits in the ready state")
	g.begin_shift()
	g.ticket_timer = 1e9
	g.coins = 17
	g.total_earned = 17
	g.day_time = 12.5
	g.step(0.5)
	scene._on_focus_out()
	await process_frame
	check(scene.screen == "pause" and store.has_run(), "losing window focus pauses and autosaves the run")
	check(scene.focus_id == "resume", "pause overlay focuses Resume first")
	check("resume" in scene.view.nav_ids and "restart" in scene.view.nav_ids, "pause overlay controls are keyboard reachable")
	var saved_day_time: float = g.day_time
	var saved_coins: int = g.coins
	scene._do_action("to_menu", null)
	check(scene.screen == "menu" and String(scene.view.run_summary.get("mode", "")) == "campaign" and int(scene.view.run_summary.get("coins", -1)) == saved_coins, "leaving to the menu keeps the run and the menu can summarize it")
	scene._do_action("continue", null)
	check(scene.screen == "game" and g.chapter_index == 0 and g.coins == saved_coins and is_equal_approx(g.day_time, saved_day_time), "Continue resumes the saved run in place (same coins, same day clock)")
	check(scene.view.banner.get("title", "") == "WELCOME BACK", "resuming shows a welcome-back banner")
	# mid-run purchases are saved too
	g.coins = 100
	scene._do_action("upgrade", "oven")
	check(g.oven_slots.size() == 3 and g.coins == 65, "oven purchased mid-run")
	check(store.shop.oven_level == 1 and store.has_run(), "shop change is persisted with the run snapshot")
	var loaded_run: Dictionary = store.load_run()
	check(int(loaded_run.get("oven_level", 0)) == 1 and int(loaded_run.get("coins", 0)) == 65, "snapshot holds the mid-run shop and coins")
	# day rollover also autosaves
	g.day_time = g.DAY_LENGTH - 0.02
	g.ticket_timer = 1e9
	g.step(0.05)
	scene._handle_events()
	scene._process(0.0)
	check(int(store.load_run().get("day", 0)) == 2, "rolling into a new day autosaves the run")
	scene._open_pause()
	scene._do_action("resume", null)

	print("[destructive-action confirmations]")
	scene._on_key(KEY_R)
	await process_frame
	check(scene.screen == "confirm" and scene.focus_id == "confirm_no", "R asks first; focus starts on Keep baking")
	check(String(scene.view.confirm_info.get("title", "")) == "Restart chapter?", "confirm names what will be lost")
	check("confirm_no" in scene.view.nav_ids and "confirm_yes" in scene.view.nav_ids, "confirm dialog is keyboard operable")
	scene._on_key(KEY_ESCAPE)
	check(scene.screen == "game" and g.day == 2 and g.coins == 65, "Esc cancels the confirm and keeps the run")
	scene._on_key(KEY_R)
	await process_frame
	scene._on_key(KEY_ENTER)
	check(scene.screen == "game" and g.day == 2 and g.coins == 65, "Enter on the focused safe choice cancels")
	scene._on_key(KEY_R)
	await process_frame
	scene._set_focus("confirm_yes")
	scene._on_key(KEY_ENTER)
	check(scene.screen == "game" and g.day == 1 and g.coins == 0 and g.total_earned == 0, "confirming restarts the chapter fresh")
	check(g.oven_slots.size() == 3, "restart keeps the shop built in this chapter")
	scene._open_pause()
	scene._do_action("restart", null)
	check(scene.screen == "confirm", "pause Restart also asks first")
	scene._do_action("confirm_no", null)
	check(scene.screen == "pause", "Cancel returns to pause")
	scene._do_action("resume", null)

	print("[resume vs replace saved run]")
	scene.start_chapter(1)
	check(g.awaiting_start, "chapter 2 also opens in the ready state")
	g.begin_shift()
	g.ticket_timer = 1e9
	g.step(3.0)
	scene._open_pause()
	check(store.has_run() and String(store.run_summary().get("mode", "")) == "campaign", "pausing saves the chapter 2 run")
	scene._do_action("to_menu", null)
	store.unlocked_chapter = 2  # chapter 2 is cleared content; the saved run is what matters here
	scene._do_action("chapters", null)
	await process_frame
	check("start_chapter:1" in scene.view.nav_ids, "the saved chapter stays playable from the chapters screen")
	scene._do_action("start_chapter", 0)
	check(scene.screen == "confirm" and String(scene.view.confirm_info.get("title", "")) == "Replace saved run?", "starting another chapter warns before replacing the saved run")
	scene._do_action("confirm_no", null)
	check(scene.screen == "chapters" and String(store.run_summary().get("mode", "")) == "campaign", "cancelling keeps the saved run")
	scene._do_action("start_chapter", 1)
	check(scene.screen == "game" and g.chapter_index == 1 and g.day_time > 2.0, "picking the saved chapter resumes it without a dialog")
	scene._open_pause()
	scene._do_action("to_menu", null)
	check(not scene.view.run_summary.is_empty() and int(scene.view.run_summary.get("chapter_index", -1)) == 1, "menu keeps the summary for the saved run")

	print("[contextual one-time tips]")
	scene._clear_saved_run()
	store.shop = store.default_shop()
	store.save_progress()
	g.reset_shop_fresh()
	scene.start_chapter(0)
	store.tutorial_done = false
	store.tips_seen = {}
	scene._begin_tutorial()
	g.coins = 30
	scene._tip_cooldown = 0.0
	scene._update_tips(0.0)
	check(scene.view.tip.is_empty() and not store.tips_seen.has("expansion"), "no tips while the tutorial is live")
	scene._finish_tutorial(false)
	check(g.awaiting_start and g.coins == 0 and g.day == 1, "finishing training resets practice coins and opens a ready Day 1")
	g.coins = 30
	g.begin_shift()
	scene._tip_cooldown = 0.0
	scene._update_tips(0.0)
	check(String(scene.view.tip.get("text", "")).begins_with("EXPANSION") and store.tips_seen.has("expansion"), "first tip points at EXPANSION once 25+ coins are held")
	check(Rect2(0, 0, 1280, 720).encloses(scene.view.tip.get("target", Rect2())), "tip target is a real on-screen rect")
	scene._dismiss_tip()
	scene._maybe_tip("stale")
	scene._update_tips(0.01)
	check(scene.view.tip.is_empty(), "cooldown blocks an immediate second tip")
	scene._tip_cooldown = 0.0
	scene._update_tips(0.0)
	check(String(scene.view.tip.get("text", "")).begins_with("Stale"), "queued stale tip shows once the cooldown clears")
	scene._tip_cooldown = 0.0
	scene._dismiss_tip()
	# fill the mix queue, then one more click teaches undo
	g.mix_active = "cookie"
	g.mix_queue.clear()
	g.tray.clear()
	for i in range(g.MIX_QUEUE_CAP):
		g.mix_queue.append("cookie")
	scene._do_action("recipe", 1)
	scene._tip_cooldown = 0.0
	scene._dismiss_tip()
	scene._update_tips(0.0)
	check(String(scene.view.tip.get("text", "")).begins_with("Mix queue full"), "a full mix queue teaches the Q undo key")
	check(store.tips_seen.has("undo") and store.tips_seen.has("stale"), "seen tips are recorded")
	scene._tip_cooldown = 0.0
	scene._dismiss_tip()
	g.day = 1
	g.day_time = g.DAY_LENGTH - 0.01
	g.step(0.02)
	scene._handle_events()
	scene._tip_cooldown = 0.0
	scene._update_tips(0.0)
	check(String(scene.view.tip.get("text", "")).begins_with("Day 2 of"), "the first day rollover announces the new day's goal")
	scene.view._process(float(scene.TIP_LIFE) + 0.1)
	check(scene.view.tip.is_empty(), "a tip dismisses itself after its lifetime")
	var seen_cfg := ConfigFile.new()
	seen_cfg.load(store.progress_path)
	check(bool(seen_cfg.get_value("tips", "expansion", false)) and bool(seen_cfg.get_value("tips", "day2", false)), "seen tips persist to disk so they never repeat")
	# second run: no tips at all
	scene.open_menu()
	scene.start_chapter(0)
	g.coins = 30
	scene._tip_cooldown = 0.0
	scene._update_tips(0.0)
	check(scene.view.tip.is_empty(), "a replay shows none of the tips again")

	print("[replay training]")
	scene._clear_saved_run()
	scene._do_action("help", null)
	check(scene.screen == "help", "help opens before starting replay training")
	scene._do_action("replay_training", null)
	check(scene.screen == "game" and scene.tutorial_active and scene.force_tutorial, "Replay training starts the guided practice shift from Help")
	check(store.tutorial_done, "Replay training does not erase the tutorial-seen flag")
	scene._finish_tutorial(true)
	check(scene.screen == "game" and not scene.tutorial_active and not scene.force_tutorial, "finishing replay training returns to normal play")

	print("[review regressions]")
	check(not scene._tip_def("day").is_empty(), "documented --tip=day alias resolves to the day-2 tip")
	scene.collapse_next_run = true
	scene.start_chapter(0)
	check(g.rep == 1 and not scene.collapse_next_run, "documented --collapse starts the next run with 1 reputation")

	# invalid saved run: clicking the saved chapter/endless should fall back to a fresh run
	scene.open_menu()
	store.reset_progress()
	g.reset_shop_fresh()
	scene._saved_shop_version = g.shop_version
	scene.view.run_summary = {}
	store.unlocked_chapter = 2
	store.tutorial_done = true
	store.save_progress()
	store.save_run({"version": 999, "mode": "campaign", "chapter_index": 1, "day": 2, "coins": 40})
	scene.view.run_summary = store.run_summary()
	scene.open_chapters()
	scene._request_chapter(1)
	check(scene.screen == "game" and g.chapter_index == 1 and not scene.tutorial_active and not store.has_run(), "an invalid saved chapter snapshot is cleared and the requested chapter starts fresh")
	scene.open_menu()
	store.save_run({"version": 999, "mode": "endless", "chapter_index": 0, "day": 2, "coins": 40})
	scene.view.run_summary = store.run_summary()
	scene.open_chapters()
	scene._request_endless()
	check(scene.screen == "game" and g.mode == "endless" and not store.has_run(), "an invalid saved endless snapshot starts Endless fresh instead of doing nothing")

	# resetting from pause must discard the live run, not leave stale slots
	scene.open_menu()
	store.reset_progress()
	g.reset_shop_fresh()
	scene._saved_shop_version = g.shop_version
	scene.view.run_summary = {}
	store.unlocked_chapter = 2
	store.tutorial_done = true
	store.save_progress()
	scene.start_chapter(1)
	g.coins = 100
	scene._do_action("upgrade", "oven")
	check(g.oven_level == 1 and g.oven_slots.size() == 3, "pause-reset setup buys an oven slot")
	scene._open_pause()
	scene._do_action("open_settings", null)
	check(scene.screen == "settings" and scene.return_screen == "pause", "settings opens from pause")
	scene._do_action("reset_progress", null)
	scene._do_action("reset_progress", null)
	check(scene.screen == "menu" and store.shop.oven_level == 0 and g.oven_level == 0 and not store.has_run(), "reset from pause clears progress, live shop state and the saved run, and returns to the menu")
	scene._do_action("continue", null)
	check(scene.screen == "game" and g.chapter_index == 0 and g.oven_slots.size() == 2 and g.coins == 0, "after a pause reset the next run starts with fresh starter capacity")

	# tutorial targeting and restoring a later step without a snapshot
	store.tutorial_done = false
	store.tutorial_step = 0
	store.clear_run()
	scene.open_menu()
	scene.start_chapter(0)
	check(scene.tutorial_active and scene.tutorial_step == 0 and g.tickets_for("cookie") == 1, "training starts at step 0 with a Cookie practice order")
	scene._do_action("recipe", 0)
	check(scene.tutorial_step == 0 and g.mix_active == "loaf", "baking Loaf does not advance the step 0 Cookie lesson")
	scene._do_action("recipe", 1)
	check(scene.tutorial_step == 1 and g.mix_active == "loaf" and "cookie" in g.mix_queue, "queueing Cookie advances the step 0 lesson even with Loaf mixing")
	store.tutorial_step = 2
	store.clear_run()
	scene.start_chapter(0)
	check(scene.tutorial_active and scene.tutorial_step == 2 and g.tickets_for(g.craving) >= 1, "resuming tutorial step 2 without a snapshot seeds a HOT practice order")
	store.tutorial_step = 3
	store.clear_run()
	scene.start_chapter(0)
	check(scene.tutorial_active and scene.tutorial_step == 3 and g.tickets.size() + g.served >= 5, "resuming tutorial step 3 without a snapshot seeds enough practice orders to serve 5")
	store.tutorial_done = true
	store.tutorial_step = 0
	scene.force_tutorial = true
	scene.open_menu(true)
	scene.start_chapter(0)
	check(scene.screen == "game" and scene.tutorial_active and scene.force_tutorial, "--tutorial force survives the startup menu")

	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAILED", failures])
	quit(1 if failures > 0 else 0)
