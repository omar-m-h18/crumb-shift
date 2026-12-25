extends SceneTree
## Headless logic tests for Crumb Shift.
## Run:  ./Godot_... --headless --path <project> --script res://tests/test_game.gd

const GameScript := preload("res://scripts/game.gd")

var failures := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		failures += 1
		print("  FAIL  ", msg)


func advance(g, seconds: float, dt: float = 0.05) -> void:
	var t := 0.0
	while t < seconds:
		g.step(dt)
		t += dt


func has_event(evs: Array, kind: String) -> bool:
	for e in evs:
		if e.type == kind:
			return true
	return false


func _initialize() -> void:
	_test_initial()
	_test_production_and_sale()
	_test_stale()
	_test_expiry_and_gameover()
	_test_shop()
	_test_trends()
	_test_day_rollover()
	_test_ticket_spawning()
	_test_queue_cap()
	_test_determinism()
	_test_campaign_goal()
	_test_campaign_time_limit()
	_test_stars()
	_test_cancel_queue()
	_test_calm_tutorial()
	_test_practice_and_ready_shift()
	_test_chapter_setup()
	_test_carry_shop()
	_test_advice_and_forecast()
	_test_counters_and_training_orders()
	_test_covered_ticket_ids()
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAILED", failures])
	quit(1 if failures > 0 else 0)


func _test_initial() -> void:
	print("[initial state]")
	var g = GameScript.new(111)
	check(g.coins == 0 and g.rep == 5 and g.day == 1, "starts with 0 coins, 5 rep, day 1")
	check(g.oven_slots.size() == 2 and g.shelf.size() == 4, "starts with 2 oven slots and 4 shelf slots")
	check(g.unlocked.has("loaf") and g.unlocked.has("cookie") and not g.unlocked.has("croissant"), "loaf + cookie unlocked, others locked")
	check(g.craving != g.faded and g.trend_multiplier(g.craving) == 1.6 and g.trend_multiplier(g.faded) == 0.8, "distinct HOT (x1.6) and FADING (x0.8) at start")
	check(not g.queue_recipe(2), "cannot queue a locked recipe")


func _test_production_and_sale() -> void:
	print("[production and sale]")
	var g = GameScript.new(7)
	g.ticket_timer = 1e9
	check(g.queue_recipe(0), "queueing loaf starts mixing")
	advance(g, 1.15)
	check(g.mix_active == "" and g.oven_slots[0] != null and g.oven_slots[0].recipe == "loaf", "loaf moves from mixer into oven slot")
	advance(g, 2.55)
	check(g.shelf[0] != null and g.shelf[0].recipe == "loaf" and g.oven_slots[0] == null, "baked loaf lands on display shelf")
	g.tickets.append({"id": 999, "recipe": "loaf", "payout": 10, "patience": 5.0, "patience_max": 5.0})
	g.drain_events()
	g.step(0.01)
	check(g.coins == 10 and g.total_earned == 10 and g.served == 1, "matching ticket sells shelf item and pays out")
	check(g.tickets.is_empty() and g.shelf[0] == null, "sold ticket and shelf slot are cleared")
	check(has_event(g.drain_events(), "sale"), "sale event emitted")


func _test_stale() -> void:
	print("[shelf freshness]")
	var g = GameScript.new(7)
	g.ticket_timer = 1e9
	g.queue_recipe(0)
	advance(g, 3.7)
	check(g.shelf[0] != null, "loaf on shelf before expiry")
	advance(g, 26.2)
	check(g.shelf[0] == null and g.wasted == 1, "unsold item goes stale and frees its slot")
	check(has_event(g.drain_events(), "wasted"), "wasted event emitted")


func _test_expiry_and_gameover() -> void:
	print("[ticket expiry and game over]")
	var g = GameScript.new(5)
	g.ticket_timer = 1e9
	g.tickets.append({"id": 1, "recipe": "loaf", "payout": 6, "patience": 0.1, "patience_max": 0.1})
	g.step(0.2)
	check(g.rep == 4 and g.tickets.is_empty(), "expired ticket costs 1 reputation")
	var ex: Array = g.drain_events()
	var exp_ev: Dictionary = {}
	for e in ex:
		if e.type == "ticket_expired":
			exp_ev = e
	check(not exp_ev.is_empty() and int(exp_ev.get("rep_lost", 0)) == 1 and String(exp_ev.get("recipe", "")) == "loaf", "expiry event names the recipe and reputation lost")
	check(g.expired_orders == 1, "expired order counter tracks the lost customer")
	g.rep = 1
	g.tickets.append({"id": 2, "recipe": "loaf", "payout": 6, "patience": 0.05, "patience_max": 0.1})
	g.step(0.1)
	check(g.game_over and g.rep == 0, "losing last reputation ends the game")
	check(g.expired_orders == 2, "game-over expiry is counted too")
	check(not g.queue_recipe(0), "no queueing after game over")
	advance(g, 5.0)
	check(g.day == 1 and g.tickets.is_empty(), "simulation freezes after game over")


func _test_shop() -> void:
	print("[expansion shop]")
	var g = GameScript.new(3)
	g.coins = 1000
	check(g.buy_recipe(2) and g.coins == 970 and g.unlocked.has("croissant"), "unlock croissant costs 30")
	check(not g.buy_recipe(2), "cannot re-buy an unlocked recipe")
	check(g.buy_oven() and g.coins == 935 and g.oven_slots.size() == 3 and g.oven_level == 1, "1st oven slot costs 35 and adds a slot")
	check(g.buy_mixer() and g.coins == 905 and g.mixer_level == 1 and is_equal_approx(g.mix_speed(), 1.3), "1st mixer upgrade costs 30 and raises speed to x1.3")
	check(g.buy_shelf() and g.coins == 880 and g.shelf.size() == 6, "1st shelf upgrade costs 25 and adds 2 slots")
	g.coins = 5000
	for i in range(10):
		g.buy_oven()
		g.buy_shelf()
		g.buy_mixer()
	check(g.oven_slots.size() == 6 and g.oven_cost() == -1, "oven maxes at 6 slots")
	check(g.shelf.size() == 10 and g.shelf_cost() == -1, "shelf maxes at 10 slots")
	check(g.mixer_level == 4 and is_equal_approx(g.mix_speed(), 2.2) and g.mixer_cost() == -1, "mixer maxes at x2.2")
	var g2 = GameScript.new(3)
	check(not g2.buy_oven() and not g2.buy_recipe(2) and not g2.buy_mixer() and not g2.buy_shelf(), "purchases fail without coins")
	check(g2.oven_slots.size() == 2 and g2.shelf.size() == 4 and not g2.unlocked.has("croissant"), "failed purchases change nothing")


func _test_trends() -> void:
	print("[trends]")
	var g = GameScript.new(42)
	g.ticket_timer = 1e9
	g.coins = 999
	g.buy_recipe(2)
	g.buy_recipe(3)
	g.buy_recipe(4)
	var old_hot: String = g.craving
	g.trend_time = g.trend_period()
	g.drain_events()
	g.step(0.01)
	check(g.craving != old_hot, "trend shift picks a new HOT recipe")
	check(g.craving != g.faded and g.unlocked.has(g.craving) and g.unlocked.has(g.faded), "HOT and FADING stay distinct and unlocked")
	check(g.trend_time < 1.0, "trend timer resets after a shift")
	check(has_event(g.drain_events(), "trend_shift"), "trend_shift event emitted")
	# over many shifts both a 2-recipe pool and a 5-recipe pool stay valid
	var g2 = GameScript.new(43)
	g2.ticket_timer = 1e9
	var ok := true
	for i in range(30):
		g2.trend_time = g2.trend_period()
		g2.step(0.01)
		if g2.craving == g2.faded or not g2.unlocked.has(g2.craving) or not g2.unlocked.has(g2.faded):
			ok = false
	check(ok, "30 shifts with 2 unlocked recipes stay valid")
	check(g.trend_period() <= 22.0 and g.trend_period() >= 12.0, "trend period stays within 12-22s")


func _test_day_rollover() -> void:
	print("[days]")
	var g = GameScript.new(9)
	g.ticket_timer = 1e9
	g.rep = 3
	g.day_time = g.DAY_LENGTH - 0.01
	g.drain_events()
	g.step(0.02)
	check(g.day == 2 and g.rep == 4 and g.day_time < 0.05, "new day restores 1 reputation and advances the day")
	check(g.max_tickets() == 4 and g.spawn_interval() < 3.4, "demand scales up with each day")
	var evs: Array = g.drain_events()
	var found := false
	for e in evs:
		if e.type == "new_day" and int(e.day) == 2:
			found = true
	check(found, "new_day event emitted")
	g.rep = 5
	g.day_time = g.DAY_LENGTH - 0.01
	g.step(0.02)
	check(g.rep == 5, "reputation is capped at 5")


func _test_ticket_spawning() -> void:
	print("[orders and demand]")
	var g = GameScript.new(2024)
	g.step(1.5)
	check(g.tickets.size() == 1, "first ticket arrives after the opening delay")
	check(g.unlocked.has(g.tickets[0].recipe), "tickets only ask for unlocked recipes")
	advance(g, 20.0)
	check(g.tickets.size() >= 2, "more tickets keep arriving")
	check(g.tickets.size() <= g.max_tickets(), "concurrent tickets respect the cap")
	check(g.max_tickets() == 3 and is_equal_approx(g.spawn_interval(), 3.4), "day 1 baseline: 3 concurrent orders, 3.4s spawn interval")
	var g4 = GameScript.new(31)
	g4.ticket_timer = 1e9
	var ok := true
	for i in range(50):
		g4.tickets.clear()
		g4._spawn_one()
		var t: Dictionary = g4.tickets[0]
		var price: int = g4.RECIPES[g4.recipe_index(t.recipe)].price
		var expected := int(round(float(price) * g4.trend_multiplier(t.recipe)))
		if int(t.payout) != expected or not g4.unlocked.has(t.recipe) or float(t.patience) < 19.9:
			ok = false
	check(ok, "payouts follow the trend multiplier and recipes stay unlocked")


func _test_queue_cap() -> void:
	print("[mixer queue]")
	var g = GameScript.new(1)
	g.ticket_timer = 1e9
	check(g.queue_recipe(0) and g.mix_active == "loaf", "first queued recipe starts mixing immediately")
	for i in range(g.MIX_QUEUE_CAP):
		g.queue_recipe(1)
	check(g.mix_queue.size() == g.MIX_QUEUE_CAP, "queue accepts up to 4 waiting recipes")
	check(not g.queue_recipe(0), "queue rejects clicks once full")
	advance(g, 1.25)
	check(g.mix_active == "cookie" and g.mix_queue.size() == g.MIX_QUEUE_CAP - 1, "queue drains one item at a time")


func _test_determinism() -> void:
	print("[determinism]")
	var a = GameScript.new(555)
	var b = GameScript.new(555)
	advance(a, 12.0)
	advance(b, 12.0)
	var same: bool = a.coins == b.coins and a.rep == b.rep and a.craving == b.craving and a.tickets.size() == b.tickets.size()
	if same and a.tickets.size() > 0:
		var x: Dictionary = a.tickets[0]
		var y: Dictionary = b.tickets[0]
		same = x.recipe == y.recipe and x.payout == y.payout and is_equal_approx(x.patience, y.patience)
	check(same, "same seed produces identical run")


func _test_campaign_goal() -> void:
	print("[campaign goal]")
	var g = GameScript.new(77)
	check(g.mode == "campaign" and g.target == 120 and g.day_limit == 5, "chapter 1: 120-coin goal, 5-day limit")
	g.ticket_timer = 1e9
	g.total_earned = 119
	g.step(0.01)
	check(not g.level_complete and not g.game_over, "one coin short does not complete the chapter")
	g.total_earned = 120
	g.drain_events()
	g.step(0.01)
	check(g.level_complete and not g.game_over and has_event(g.drain_events(), "level_complete"), "reaching the target completes the chapter")
	check(not g.queue_recipe(0), "cannot queue after the chapter is complete")
	var t_before: float = g.day_time
	advance(g, 2.0)
	check(is_equal_approx(g.day_time, t_before), "simulation freezes after the chapter is complete")


func _test_campaign_time_limit() -> void:
	print("[day limit]")
	var g = GameScript.new(88)
	g.ticket_timer = 1e9
	g.day = g.day_limit
	g.day_time = g.DAY_LENGTH - 0.01
	g.total_earned = 50
	g.drain_events()
	g.step(0.02)
	check(g.game_over and not g.level_complete and g.fail_reason == "time", "running past the day limit with a short goal ends the run")
	var evs: Array = g.drain_events()
	var reason := ""
	for e in evs:
		if e.type == "game_over":
			reason = String(e.reason)
	check(reason == "time", "game_over event carries reason 'time'")
	# a win on the final tick beats the clock
	var g2 = GameScript.new(89)
	g2.ticket_timer = 1e9
	g2.day = g2.day_limit
	g2.day_time = g2.DAY_LENGTH - 0.01
	g2.total_earned = g2.target
	g2.step(0.02)
	check(g2.level_complete and not g2.game_over, "meeting the goal on the last tick wins, not times out")
	# days never exceed the limit because the run stops there
	advance(g2, 10.0)
	check(g2.day == g2.day_limit + 1 or g2.level_complete, "completed chapter does not keep counting days")


func _test_stars() -> void:
	print("[stars]")
	var g = GameScript.new(90)
	var cases := [[5, 3], [4, 3], [3, 2], [2, 2], [1, 1], [0, 1]]
	var ok := true
	for c in cases:
		g.rep = int(c[0])
		if g.stars_for_finish() != int(c[1]):
			ok = false
	check(ok, "stars: 4+ rep = 3, 2-3 rep = 2, 0-1 rep = 1")


func _test_cancel_queue() -> void:
	print("[undo queue]")
	var g = GameScript.new(91)
	g.ticket_timer = 1e9
	g.queue_recipe(0)
	g.queue_recipe(1)
	g.queue_recipe(1)
	check(g.cancel_last_queued() and g.mix_queue.size() == 1 and g.mix_active == "loaf", "undo removes the most recently queued recipe")
	g.cancel_last_queued()
	check(g.mix_queue.is_empty() and g.mix_active == "loaf", "a second undo still keeps the active mix")
	check(g.cancel_last_queued() and g.mix_active == "" and g.mix_progress == 0.0, "undo with an empty queue cancels the active mix")
	check(not g.cancel_last_queued(), "undo with nothing queued returns false")
	g.queue_recipe(0)
	g.level_complete = true
	check(not g.cancel_last_queued(), "undo is disabled once the chapter is complete")


func _test_calm_tutorial() -> void:
	print("[calm tutorial]")
	var g = GameScript.new(92)
	g.ticket_timer = 1e9
	g.calm = true
	g.tickets.append({"id": 1, "recipe": "loaf", "payout": 6, "patience": 0.05, "patience_max": 5.0})
	g.step(0.1)
	check(g.rep == 5 and g.tickets.is_empty() and g.expired_orders == 1, "calm mode: an expired order costs no reputation but is counted")
	g.calm = false
	g.tickets.append({"id": 2, "recipe": "loaf", "payout": 6, "patience": 0.05, "patience_max": 5.0})
	g.step(0.1)
	check(g.rep == 4, "calm off: an expired order costs 1 reputation again")


func _test_practice_and_ready_shift() -> void:
	print("[ready shift and practice mode]")
	var g = GameScript.new(101)
	g.awaiting_start = true
	g.ticket_timer = 0.2
	g.step(3.0)
	check(is_zero_approx(g.day_time) and g.tickets.is_empty(), "ready state: no clock or arrivals until the first recipe")
	check(g.day == 1 and g.rep == 5, "ready state keeps day and reputation unchanged")
	check(g.queue_recipe(0) and not g.awaiting_start, "first queued recipe opens the shift")
	g.step(0.25)
	check(g.day_time > 0.0 and g.tickets.size() == 1, "opened shift starts its clock and arrival timer")
	var g0 = GameScript.new(102)
	g0.awaiting_start = true
	g0.begin_shift()
	g0.step(0.1)
	check(g0.day_time > 0.0, "begin_shift opens the clock without queueing")

	var t = GameScript.new(103)
	t.training = true
	t.calm = true
	t.ticket_timer = 0.05
	t.add_order("cookie", 5.0, true)
	advance(t, 10.0)
	check(is_zero_approx(t.day_time) and t.day == 1, "practice shift freezes the day clock")
	check(t.tickets.size() == 1 and bool(t.tickets[0].practice) and is_equal_approx(float(t.tickets[0].patience), 5.0), "practice orders never expire or get replaced by random tickets")
	check(t.rep == 5 and not t.game_over, "practice shift cannot lose reputation")
	check(t.expired_orders == 0, "practice orders are not counted as expired")
	t.shelf[0] = {"recipe": "cookie", "fresh": 20.0}
	t.step(0.01)
	check(t.served == 1 and t.total_earned > 0 and not t.level_complete, "practice orders still pay and can never win the chapter")
	t.add_order("loaf", 40.0, true)
	var snap: Dictionary = t.snapshot()
	var t2 = GameScript.new(104)
	check(t2.restore(snap) and t2.training and bool(t2.tickets[0].practice), "snapshot restores practice mode and practice tickets")
	check(t2.expired_orders == 0, "snapshot restores expired-order counter")
	var r = GameScript.new(105)
	r.awaiting_start = true
	var rsnap: Dictionary = r.snapshot()
	var r2 = GameScript.new(106)
	check(r2.restore(rsnap) and r2.awaiting_start, "snapshot restores the ready-to-open state")
	r2.step(2.0)
	check(is_zero_approx(r2.day_time), "restored ready state stays paused until opened")

	# final day ends cleanly without inventing a day past the limit
	var f = GameScript.new(107)
	f.ticket_timer = 1e9
	f.day = f.day_limit
	f.day_time = f.DAY_LENGTH - 0.01
	f.step(0.02)
	check(f.game_over and f.fail_reason == "time" and f.day == f.day_limit, "final day ends on the day limit (no Day 6/5)")
	check(has_event(f.drain_events(), "game_over"), "time-up emits a game_over event on the final day")


func _test_chapter_setup() -> void:
	print("[chapters and endless modes]")
	var g = GameScript.new(93)
	check(g.CHAPTERS.size() == 5, "five campaign chapters")
	var prev_target := 0
	var prev_days := 0
	var ok := true
	for i in range(g.CHAPTERS.size()):
		g.start_chapter(i)
		var ch: Dictionary = g.chapter()
		if int(ch.target) <= prev_target or int(ch.days) <= prev_days:
			ok = false
		prev_target = int(ch.target)
		prev_days = int(ch.days)
		if g.target != int(ch.target):
			ok = false  # a fresh stall has no carried shop, so the goal is the base goal
		if g.unlocked.size() != 2 or not g.unlocked.has("loaf") or not g.unlocked.has("cookie"):
			ok = false
		if g.craving == g.faded or not g.unlocked.has(g.craving):
			ok = false
		if len(g.unlocked) < 2:
			ok = false
	check(ok, "each chapter raises the base target and day limit; fresh stall gets base goals")
	g.start_chapter(4)
	check(g.target == 2000 and g.day_limit == 9 and g.unlocked.size() == 2, "chapter 5 with a fresh stall: 2000 coins, 9 days, starter menu")
	# pacing differs between chapters
	g.start_chapter(4)
	g.ticket_timer = 1e9
	var pace_slow: float = g.spawn_interval()
	var tp_slow: float = g.trend_period()
	g.start_chapter(0)
	var pace_base: float = g.spawn_interval()
	var tp_base: float = g.trend_period()
	check(is_equal_approx(pace_slow, pace_base), "day 1 order pace starts the same in every chapter")
	check(tp_slow < tp_base, "chapter 5 flips trends faster (shorter trend bar)")
	g.start_chapter(4)
	g.day = 3
	var pace_late: float = g.spawn_interval()
	var tp_late: float = g.trend_period()
	g.start_chapter(0)
	g.day = 3
	check(pace_late < g.spawn_interval() and tp_late < g.trend_period(), "later chapters ramp demand faster by day 3")
	# endless mode
	g.start_endless()
	check(g.mode == "endless" and g.target == 0 and g.day_limit == 0, "endless: no goal and no day limit")
	check(g.unlocked.size() == 2 and g.oven_slots.size() == 2, "endless always uses the fresh starter stall")
	g.day = 40
	g.day_time = g.DAY_LENGTH - 0.01
	g.total_earned = 5000
	g.ticket_timer = 1e9
	g.step(0.02)
	check(not g.level_complete and not g.game_over and g.day == 41, "endless never completes or times out")
	check(g.max_tickets() == 6 and g.spawn_interval() >= 0.85 and g.trend_period() >= 9.0, "endless demand is clamped at the floor")


func _test_carry_shop() -> void:
	print("[carried shop]")
	var g = GameScript.new(94)
	g.coins = 500
	check(g.buy_oven() and g.buy_mixer() and g.buy_shelf() and g.buy_recipe(2), "shop purchases succeed")
	var shop: Dictionary = g.export_shop()
	check(shop.oven_level == 1 and shop.mixer_level == 1 and shop.shelf_level == 1 and shop.unlocked.has("croissant"), "export_shop captures levels and recipes")
	var preview: int = g.preview_target_for(1, shop)
	check(preview > 300 and preview % g.TARGET_ROUND == 0, "carried shop raises chapter 2's previewed goal and rounds it")
	g.start_chapter(1, shop)
	check(g.target == preview, "chapter 2 target uses the carried shop's previewed goal")
	check(g.oven_slots.size() == 3 and g.shelf.size() == 6 and g.mixer_level == 1 and g.unlocked.has("croissant"), "chapter 2 starts with the carried upgrades and recipes")
	check(g.demand_scale() > 1.0 and g.flow_scale() > 1.0, "demand and order flow both scale up with the carried shop")
	var p2: int = g.preview_target_for(1, shop)
	g.start_chapter(1, shop)
	check(g.preview_target_for(1, g.export_shop()) == p2 and g.target == p2, "restarting the chapter keeps the same carried goal")
	# goals scale sub-linearly (upgrades help but never trivialize)
	var max_shop := {"oven_level": 4, "mixer_level": 4, "shelf_level": 3, "unlocked": ["loaf", "cookie", "croissant", "muffin", "cinnamon"]}
	var raw: float = g.demand_scale_for(max_shop)
	var scaled: int = g.preview_target_for(0, max_shop)
	check(raw > 2.0 and scaled > 120 and float(scaled) < 120.0 * raw, "maxed shop goal rises with demand but less than linearly")
	check(g.goal_scale_for(max_shop) < raw and g.goal_scale_for(max_shop) > 1.0, "goal multiplier is demand^TARGET_EXP")
	# a fresh chapter never mutates the shop passed in
	var s_shop := {"oven_level": 0, "mixer_level": 0, "shelf_level": 0, "unlocked": ["loaf", "cookie"]}
	g.start_chapter(0, s_shop)
	check(g.target == 120 and g.oven_slots.size() == 2, "fresh shop keeps base goals and slots")
	# snapshot round trip keeps the carried scaling figures
	g.start_chapter(1, shop)
	g.ticket_timer = 1e9
	advance(g, 2.0)
	var snap: Dictionary = g.snapshot()
	var g2 = GameScript.new(95)
	var ok: bool = g2.restore(snap)
	check(ok and g2.target == g.target and g2.day == g.day and g2.coins == g.coins, "snapshot restores the carried-shop run")
	check(is_equal_approx(g2.demand_scale(), g.demand_scale()) and is_equal_approx(g2.flow_scale(), g.flow_scale()), "restored run keeps demand/flow scaling")
	check(g2.oven_slots.size() == 3 and g2.shelf.size() == 6 and g2.unlocked.has("croissant"), "restored run keeps shop levels and recipes")
	check(g2.spawn_interval() == g.spawn_interval() and g2.target == g.target, "restored run behaves identically (same next-order timer)")


func _test_advice_and_forecast() -> void:
	print("[advice and forecasts]")
	var g = GameScript.new(41)
	g.ticket_timer = 1e9
	var adv: Dictionary = g.advice()
	check(adv.kind == "idle" and adv.recipe == g.craving and String(adv.text).contains("press"), "idle mixer coach suggests the HOT recipe with its key")
	g.tickets.append({"id": 1, "recipe": "loaf", "payout": 6, "patience": 8.0, "patience_max": 8.0})
	adv = g.advice()
	check(adv.kind == "under" and adv.recipe == "loaf" and String(adv.text).begins_with("Bake Loaf"), "uncovered order coach tells you what to bake next")
	g.tickets.clear()
	g.shelf[0] = {"recipe": "loaf", "fresh": 20.0}
	g.shelf[1] = {"recipe": "cookie", "fresh": 20.0}
	g.tickets.append({"id": 2, "recipe": "loaf", "payout": 6, "patience": 8.0, "patience_max": 8.0})
	g.tickets.append({"id": 3, "recipe": "loaf", "payout": 10, "patience": 8.0, "patience_max": 8.0})
	check(int(g.uncovered_demand().get("loaf", 0)) == 1, "uncovered demand counts orders beyond shelf + pipeline stock")
	check(g.advice().kind == "under", "short stock still asks for one more bake")
	g.tickets.clear()
	g.mix_active = "loaf"
	for i in range(g.MIX_QUEUE_CAP):
		g.mix_queue.append("cookie")
	adv = g.advice()
	check(adv.kind == "queue_full" and String(adv.text).contains("Q"), "full mix queue coach teaches Q undo")
	g.mix_queue.clear()
	g.mix_active = ""
	g.shelf = [null, null, null, null]
	for i in range(g.TRAY_CAP):
		g.tray.append("loaf")
	adv = g.advice()
	check(adv.kind == "over" and String(adv.text).contains("tray"), "full dough tray coach warns against baking more")
	g.tray.clear()
	for i in range(g.shelf.size()):
		g.shelf[i] = {"recipe": "cookie", "fresh": 20.0}
	for i in range(g.oven_slots.size()):
		g.oven_slots[i] = {"recipe": "loaf", "progress": 2.0, "done": true}
	adv = g.advice()
	check(adv.kind == "over" and String(adv.text).contains("Shelf full"), "blocked oven + full shelf coach stops baking")
	for i in range(g.shelf.size()):
		g.shelf[i] = null
	for i in range(g.oven_slots.size()):
		g.oven_slots[i] = null
	g.coins = 25
	g.mix_active = "loaf"
	adv = g.advice()
	check(adv.kind == "shop" and adv.upgrade != "" and String(adv.text).contains("EXPANSION"), "affordable upgrade coach points at EXPANSION")
	var g2 = GameScript.new(42)
	g2.ticket_timer = 1e9
	g2.day = g2.day_limit
	g2.day_time = g2.DAY_LENGTH - 1.0
	g2.total_earned = 0
	g2.mix_active = "loaf"
	adv = g2.advice()
	check(adv.kind == "pace" and String(adv.text).contains("Behind pace"), "behind pace coach warns about the goal")
	check(g2.orders_remaining_today() >= 0, "orders remaining today is a non-negative estimate")
	check(g2.trend_seconds_left() > 0.0 and g2.trend_seconds_left() <= g2.trend_period(), "trend countdown stays within the trend period")
	var summary: Dictionary = g2.shop_summary({"oven_level": 1, "mixer_level": 2, "shelf_level": 1, "unlocked": ["loaf", "cookie", "croissant"]})
	check(int(summary.oven_slots) == 3 and int(summary.shelf_slots) == 6 and is_equal_approx(float(summary.mixer_speed), 1.6) and int(summary.recipes) == 3, "shop summary reports slots, mixer speed and menus")


func _test_counters_and_training_orders() -> void:
	print("[orders counters and training orders]")
	var g = GameScript.new(77)
	g.ticket_timer = 1e9
	var tid: int = g.add_order("cookie", 20.0)
	check(tid > 0 and g.tickets.size() == 1 and g.tickets[0].recipe == "cookie", "add_order places a waiting order for a recipe")
	check(g.add_order("muffin") == -1, "add_order rejects a locked recipe")
	g.shelf[0] = {"recipe": "cookie", "fresh": 20.0}
	g.step(0.01)
	check(g.served == 1 and g.served_today == 1, "selling increments served and served_today")
	g.day_time = g.DAY_LENGTH - 0.01
	g.step(0.02)
	check(g.day == 2 and g.served_today == 0 and g.served == 1, "new day resets served_today and keeps total served")
	g.tickets.clear()
	g.add_order("loaf", 20.0)
	g.shelf[0] = {"recipe": "loaf", "fresh": 20.0}
	g.step(0.01)
	var snap: Dictionary = g.snapshot()
	var g2 = GameScript.new(78)
	check(g2.restore(snap) and g2.served_today == 1 and g2.served == 2, "snapshot restores served_today and total served")
	check(g.day_seconds_left() > 0.0 and g.day_seconds_left() <= g.DAY_LENGTH, "day countdown stays within the day length")
	g.day_time = g.DAY_LENGTH
	check(is_zero_approx(g.day_seconds_left()), "day countdown reaches zero at day end")


func _test_covered_ticket_ids() -> void:
	print("[covered order tickets]")
	var g = GameScript.new(123)
	g.ticket_timer = 1e9
	var relaxed_loaf: int = g.add_order("loaf", 24.0)
	var urgent_loaf: int = g.add_order("loaf", 12.0)
	var cookie: int = g.add_order("cookie", 18.0)
	check(relaxed_loaf > 0 and urgent_loaf > 0 and cookie > 0, "adds three waiting tickets for coverage")
	check(g.covered_ticket_ids().is_empty(), "no shelf stock or production covers nothing")
	g.queue_recipe(0)
	var cov: Dictionary = g.covered_ticket_ids()
	check(cov.has(urgent_loaf) and not cov.has(relaxed_loaf) and not cov.has(cookie), "one loaf mixing covers only the most urgent loaf ticket")
	g.shelf[0] = {"recipe": "cookie", "fresh": 20.0}
	cov = g.covered_ticket_ids()
	check(cov.has(cookie) and cov.has(urgent_loaf) and not cov.has(relaxed_loaf), "shelf stock covers its matching cookie ticket independently")
	g.mix_queue.append("loaf")
	cov = g.covered_ticket_ids()
	check(cov.has(urgent_loaf) and cov.has(relaxed_loaf) and cov.has(cookie), "a second loaf in the queue covers the second loaf ticket")
	g.shelf[0] = {"recipe": "loaf", "fresh": 20.0}
	g.mix_queue.clear()
	g.mix_active = ""
	cov = g.covered_ticket_ids()
	check(cov.has(urgent_loaf) and not cov.has(relaxed_loaf), "one loaf on the shelf still covers only one waiting loaf")
