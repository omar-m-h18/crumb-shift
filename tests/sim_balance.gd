extends SceneTree
## Balance simulator (diagnostic, not a pass/fail test).
## A greedy bot plays the campaign back-to-back, carrying its shop forward,
## so we can see whether the shop-scaled goals stay fair:
##   ./Godot --headless --path . --script res://tests/sim_balance.gd [seeds]

const GameScript := preload("res://scripts/game.gd")
const DT := 0.1
const BUY_PLAN := ["croissant", "oven", "mixer", "shelf", "muffin", "oven", "mixer", "oven", "cinnamon", "shelf", "mixer", "oven", "shelf", "mixer"]


func _initialize() -> void:
	var seeds := 6
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		seeds = int(args[0])
	print("=== Campaign: fresh shop, then carried shop (bot buys along BUY_PLAN) ===")
	var wins := 0
	var total := 0
	var per_chapter_wins := [0, 0, 0, 0, 0]
	var per_chapter_total := [0, 0, 0, 0, 0]
	var per_chapter_ratio := [0.0, 0.0, 0.0, 0.0, 0.0]
	for s in range(1, seeds + 1):
		var g = GameScript.new(1000 + s)
		g.apply_shop({"oven_level": 0, "mixer_level": 0, "shelf_level": 0, "unlocked": ["loaf", "cookie"]})
		var line := "seed %2d:" % s
		for c in range(5):
			var plan: Array = BUY_PLAN.duplicate()
			g.start_chapter(c)
			_play(g, plan)
			total += 1
			per_chapter_total[c] += 1
			var done: bool = g.level_complete
			if done:
				wins += 1
				per_chapter_wins[c] += 1
				per_chapter_ratio[c] += float(g.total_earned) / float(g.target)
			line += "  ch%d %s %d/%d d%d rep%d x%.2f" % [c + 1, "WIN " if done else "FAIL", g.total_earned, g.target, g.day, g.rep, g.goal_scale()]
			if not done:
				break
		print(line)
	print("overall: %d / %d chapter clears" % [wins, total])
	for c in range(5):
		var r := 0.0
		if per_chapter_wins[c] > 0:
			r = per_chapter_ratio[c] / float(per_chapter_wins[c])
		print("  chapter %d: %d/%d wins, avg goal reached %.2fx target" % [c + 1, per_chapter_wins[c], per_chapter_total[c], r])

	print("=== Same chapters with a FRESH starter stall (no carry) ===")
	for c in range(5):
		var w := 0
		var n := 0
		var earned_sum := 0
		var target_sum := 0
		for s in range(1, seeds + 1):
			var g2 = GameScript.new(2000 + s)
			g2.start_chapter(c, {"oven_level": 0, "mixer_level": 0, "shelf_level": 0, "unlocked": ["loaf", "cookie"]})
			var plan2: Array = []
			_play(g2, plan2)
			n += 1
			earned_sum += g2.total_earned
			target_sum += g2.target
			if g2.level_complete:
				w += 1
		print("  chapter %d fresh: %d/%d wins, avg earned %d vs target %d" % [c + 1, w, n, earned_sum / n, target_sum / n])

	print("=== Extreme: fully maxed shop starting chapter 1 ===")
	var wmax := 0
	var emax := 0
	var tmax := 0
	for s in range(1, seeds + 1):
		var g3 = GameScript.new(3000 + s)
		g3.start_chapter(0, {"oven_level": 4, "mixer_level": 4, "shelf_level": 3, "unlocked": ["loaf", "cookie", "croissant", "muffin", "cinnamon"]})
		_play(g3, [])
		emax += g3.total_earned
		tmax += g3.target
		if g3.level_complete:
			wmax += 1
		print("  seed %d: %s %d/%d day %d rep %d (goal x%.2f, demand x%.2f, flow x%.2f)" % [s, "WIN" if g3.level_complete else "FAIL", g3.total_earned, g3.target, g3.day, g3.rep, g3.goal_scale(), g3.demand_scale(), g3.flow_scale()])
	print("  maxed chapter 1: %d/%d wins, avg %d vs target %d" % [wmax, seeds, emax / seeds, tmax / seeds])
	quit(0)


func _play(g, plan: Array) -> void:
	var t := 0.0
	var drain := 0.0
	while not g.game_over and not g.level_complete and t < 2000.0:
		g.step(DT)
		_bot(g, plan)
		t += DT
		drain += DT
		if drain >= 1.0:
			drain = 0.0
			g.drain_events()
	g.drain_events()


func _best_unlocked(g) -> String:
	var best := "loaf"
	var price := -1.0
	for rec in g.RECIPES:
		if g.unlocked.has(rec.id) and float(rec.price) > price:
			price = float(rec.price)
			best = rec.id
	return best


func _bot(g, plan: Array) -> void:
	if g.game_over or g.level_complete:
		return
	# coverage = every item of a recipe already on the shelf, in the oven, on the
	# tray, mixing or queued; tickets beyond that coverage are "uncovered".
	var coverage := {}
	for rec in g.RECIPES:
		coverage[rec.id] = 0
	for sl in g.shelf:
		if sl != null:
			coverage[sl.recipe] = int(coverage[sl.recipe]) + 1
	for sl in g.oven_slots:
		if sl != null:
			coverage[sl.recipe] = int(coverage[sl.recipe]) + 1
	for x in g.tray:
		coverage[x] = int(coverage[x]) + 1
	if g.mix_active != "":
		coverage[g.mix_active] = int(coverage[g.mix_active]) + 1
	for x in g.mix_queue:
		coverage[x] = int(coverage[x]) + 1
	var sorted: Array = g.tickets.duplicate()
	sorted.sort_custom(func(a, b): return int(a.payout) > int(b.payout))
	var remaining := coverage.duplicate()
	var uncovered: Array = []
	for t in sorted:
		var r: String = t.recipe
		if int(remaining.get(r, 0)) > 0:
			remaining[r] = int(remaining[r]) - 1
		else:
			uncovered.append(t)
	uncovered.sort_custom(func(a, b): return float(a.patience) < float(b.patience))
	if not uncovered.is_empty():
		if g.mix_queue.size() < g.MIX_QUEUE_CAP:
			g.queue_recipe(g.recipe_index(String(uncovered[0].recipe)))
	elif g.mix_queue.size() < 2:
		var hot: String = g.craving
		if g.unlocked.has(hot) and int(coverage.get(hot, 0)) < 3:
			g.queue_recipe(g.recipe_index(hot))
		else:
			var best := _best_unlocked(g)
			if int(coverage.get(best, 0)) < 2:
				g.queue_recipe(g.recipe_index(best))
	if plan.is_empty() or g.coins < 25:
		return
	var want: String = plan[0]
	match want:
		"oven":
			if g.oven_cost() < 0:
				plan.pop_front()
			elif not g.buy_oven():
				return
			else:
				plan.pop_front()
			return
		"mixer":
			if g.mixer_cost() < 0:
				plan.pop_front()
			elif not g.buy_mixer():
				return
			else:
				plan.pop_front()
			return
		"shelf":
			if g.shelf_cost() < 0:
				plan.pop_front()
			elif not g.buy_shelf():
				return
			else:
				plan.pop_front()
			return
		_:
			if g.unlocked.has(want):
				plan.pop_front()
			elif g.buy_recipe(g.recipe_index(want)):
				plan.pop_front()
