extends SceneTree
## Dev-only screenshot harness (needs a display, not --headless).
## Usage: Godot --path . --script res://tests/shot.gd -- /tmp/out_dir
## Writes PNGs of every screen state into the given directory.

const StoreScript := preload("res://scripts/store.gd")

var scene
var out_dir := OS.get_temp_dir().path_join("crumb-shift-shots")


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _frames(n: int = 3) -> void:
	for i in range(n):
		await process_frame


func _grab(name: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	print("SHOT ", name)


func _run() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await _frames(4)
	var sp := "user://shot_settings.cfg"
	var pp := "user://shot_progress.cfg"
	var rp := "user://shot_run.cfg"
	scene.store = StoreScript.new(sp, pp, rp)
	scene.store.load_all()
	scene.store.reset_progress()
	scene.store.dark_mode = false
	scene.store.reduce_motion = false
	scene.store.tutorial_done = false
	scene.store.tutorial_step = 0
	scene.view.store = scene.store
	scene._apply_settings()
	scene.open_menu()
	await _grab("01_menu_light")

	scene.store.dark_mode = true
	scene._apply_settings()
	scene.open_menu()
	await _grab("02_menu_dark")

	# What's New changelog (dark, then light QoL filter with paging)
	scene._do_action("whats_new", null)
	await _grab("22_whats_new_dark")
	scene.store.dark_mode = false
	scene._apply_settings()
	scene._do_action("whats_new_filter", "QoL")
	await _grab("23_whats_new_qol_light")
	scene._do_action("whats_new_page", 1)
	await _grab("24_whats_new_qol_page2_light")
	scene._do_action("back", null)
	await _grab("25_menu_after_news_light")

	scene.store.dark_mode = false
	scene._apply_settings()
	scene.store.unlocked_chapter = 3
	scene.store.stars[0] = 3
	scene.store.stars[1] = 2
	scene.store.best_earned[0] = 150
	scene.store.best_earned[1] = 330
	scene.open_chapters()
	await _grab("03_chapters_light")

	scene.store.dark_mode = true
	scene._apply_settings()
	scene.open_chapters()
	await _grab("04_chapters_dark")

	scene.open_settings("menu")
	await _grab("05_settings_dark")

	scene.store.dark_mode = false
	scene._apply_settings()
	scene.open_settings("menu")
	await _grab("06_settings_light")

	scene.store.dark_mode = true
	scene._apply_settings()
	scene.open_help("menu")
	await _grab("07_help_dark")

	scene.store.dark_mode = false
	scene._apply_settings()
	scene.open_help("menu")
	await _grab("08_help_light")

	# ready-to-open fresh shift (light)
	scene.store.tutorial_done = true
	scene.start_chapter(0)
	await _grab("18_game_ready_light")
	scene.store.tutorial_done = false

	# tutorial step 0 (light)
	scene.store.tutorial_step = 0
	scene.start_chapter(0)
	await _grab("09_tutorial_light")

	# tutorial step 2 (dark)
	scene.store.dark_mode = true
	scene._apply_settings()
	scene.store.tutorial_step = 0
	scene.start_chapter(0)
	scene.game.tickets.clear()
	scene.game.served = 1
	scene.tutorial_step = 2
	scene._set_tutorial_step(2)
	await _grab("10_tutorial_dark_hot")

	# tutorial serve-5 step with three practice orders (light)
	scene.store.dark_mode = false
	scene._apply_settings()
	scene.store.tutorial_step = 0
	scene.start_chapter(0)
	scene.game.tickets.clear()
	scene.game.served = 2
	scene.tutorial_step = 3
	scene._set_tutorial_step(3)
	await _grab("20_tutorial_serve5_light")
	scene.tutorial_step = 4
	scene.game.served = 5
	scene._set_tutorial_step(4)
	await _grab("19_tutorial_complete_light")

	# running game, dark, chapter 3, with demo autopilot for a few seconds
	scene.store.dark_mode = true
	scene._apply_settings()
	scene.store.tutorial_done = true
	scene.start_chapter(2)
	scene.demo = true
	scene.demo_timer = 0.0
	scene._set_speed(1)
	await create_timer(9.0).timeout
	scene.demo = false
	await _grab("11_game_dark_running")

	# pause overlay (dark)
	scene._open_pause()
	await _grab("12_pause_dark")

	# running game, light
	scene.store.dark_mode = false
	scene._apply_settings()
	scene._resume()
	scene._set_speed(0)
	scene.demo = true
	scene.demo_timer = 0.0
	await create_timer(7.0).timeout
	scene.demo = false
	await _grab("13_game_light_running")

	# covered orders glow: two loaves waiting + one cookie; Loaf mixing, Cookie queued
	scene.game.awaiting_start = false
	scene.game.tickets.clear()
	scene.game.ticket_timer = 1e9
	scene.game.mix_queue.clear()
	scene.game.mix_queue.append("cookie")
	scene.game.tray.clear()
	for i in range(scene.game.shelf.size()):
		scene.game.shelf[i] = null
	for i in range(scene.game.oven_slots.size()):
		scene.game.oven_slots[i] = null
	scene.game.mix_active = "loaf"
	scene.game.mix_progress = 0.3
	scene.game.add_order("loaf", 24.0)
	scene.game.add_order("loaf", 12.0)
	scene.game.add_order("cookie", 16.0)
	scene.store.dark_mode = false
	scene._apply_settings()
	await _grab("26_covered_orders_light")
	scene.store.dark_mode = true
	scene._apply_settings()
	await _grab("27_covered_orders_dark")
	# covered + urgent: coral patience border stays visible with the glow and check
	for t in scene.game.tickets:
		if String(t.recipe) == "cookie":
			t.patience = 3.0
	scene.store.dark_mode = false
	scene._apply_settings()
	await _grab("28_covered_urgent_light")

	# affordable expansion rows + decision cue (light)
	scene.game.tickets.clear()
	scene.game.mix_active = "loaf"
	scene.game.mix_queue.clear()
	scene.game.tray.clear()
	for i in range(scene.game.shelf.size()):
		scene.game.shelf[i] = null
	for i in range(scene.game.oven_slots.size()):
		scene.game.oven_slots[i] = null
	scene.game.ticket_timer = 1e9
	scene.game.coins = 100
	await _grab("21_shop_afford_light")

	# win result (chapter 3)
	scene.store.dark_mode = true
	scene._apply_settings()
	scene.start_chapter(2)
	scene.game.begin_shift()
	scene.game.tickets.clear()
	scene.game.ticket_timer = 1e9
	scene.game.served = 14
	scene.game.expired_orders = 2
	scene.game.wasted = 2
	scene.game.rep = 5
	scene.game.day = 4
	scene.game.total_earned = scene.game.target
	scene.game.step(0.01)
	scene._handle_events()
	await _grab("14_result_win_dark")

	scene.store.dark_mode = false
	scene._apply_settings()
	scene.start_chapter(2)
	scene.game.begin_shift()
	scene.game.tickets.clear()
	scene.game.ticket_timer = 1e9
	scene.game.served = 14
	scene.game.expired_orders = 2
	scene.game.wasted = 2
	scene.game.rep = 5
	scene.game.day = 4
	scene.game.total_earned = scene.game.target
	scene.game.step(0.01)
	scene._handle_events()
	await _grab("15_result_win_light")

	# lose by reputation
	scene.start_chapter(1)
	scene.game.begin_shift()
	scene.game.tickets.clear()
	scene.game.ticket_timer = 1e9
	scene.game.served = 6
	scene.game.wasted = 3
	scene.game.rep = 1
	scene.game.day = 3
	scene.game.total_earned = 84
	scene.game.tickets.append({"id": 77, "recipe": "loaf", "payout": 6, "patience": 0.05, "patience_max": 5.0})
	scene.game.step(0.1)
	scene._handle_events()
	await _grab("16_result_lose_light")

	# lose by time limit (dark, chapter 1: 5 days)
	scene.store.dark_mode = true
	scene._apply_settings()
	scene.start_chapter(0)
	scene.game.begin_shift()
	scene.game.tickets.clear()
	scene.game.ticket_timer = 1e9
	scene.game.served = 9
	scene.game.expired_orders = 1
	scene.game.wasted = 1
	scene.game.day = scene.game.day_limit
	scene.game.day_time = scene.game.DAY_LENGTH - 0.01
	scene.game.total_earned = 100
	scene.game.step(0.02)
	scene._handle_events()
	await _grab("17_result_time_dark")

	for p in [sp, pp, rp]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	quit(0)
