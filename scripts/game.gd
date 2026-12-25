extends RefCounted
## Crumb Shift - pure game logic (no rendering, fully testable headless).

const RECIPES: Array[Dictionary] = [
	{"id": "loaf", "name": "Loaf", "mix": 1.1, "bake": 2.4, "price": 6, "cost": 0, "color": Color("D9A05B")},
	{"id": "cookie", "name": "Cookie", "mix": 0.8, "bake": 1.5, "price": 4, "cost": 0, "color": Color("C97B4A")},
	{"id": "croissant", "name": "Croissant", "mix": 1.4, "bake": 2.8, "price": 9, "cost": 30, "color": Color("E8B04B")},
	{"id": "muffin", "name": "Muffin", "mix": 1.5, "bake": 3.0, "price": 12, "cost": 55, "color": Color("8E6BB8")},
	{"id": "cinnamon", "name": "Cinnamon Roll", "mix": 1.9, "bake": 3.8, "price": 16, "cost": 90, "color": Color("A8643A")},
]

const CHAPTERS: Array[Dictionary] = [
	{
		"name": "Corner Stall",
		"blurb": "Prove the little stall can pay its way.",
		"target": 120,
		"days": 5,
		"pace": 0.0,
		"trend_scale": 1.0,
	},
	{
		"name": "Main Street",
		"blurb": "A real storefront draws a bigger crowd.",
		"target": 300,
		"days": 6,
		"pace": 0.15,
		"trend_scale": 1.0,
	},
	{
		"name": "Trend Spot",
		"blurb": "Tastes flip faster. Keep the case stocked.",
		"target": 620,
		"days": 7,
		"pace": 0.25,
		"trend_scale": 0.75,
	},
	{
		"name": "City Favorite",
		"blurb": "The whole city knows your name. Keep the line moving.",
		"target": 1150,
		"days": 8,
		"pace": 0.35,
		"trend_scale": 0.85,
	},
	{
		"name": "Sweet Legend",
		"blurb": "The city's appetite peaks. Bake like a legend.",
		"target": 2000,
		"days": 9,
		"pace": 0.5,
		"trend_scale": 0.75,
	},
]

const BASE_RECIPES: Array[String] = ["loaf", "cookie"]
const BASE_AVG_PRICE := 5.0
const OVEN_LEVEL_CAP := 4
const MIXER_LEVEL_CAP := 4
const SHELF_LEVEL_CAP := 3
const TARGET_ROUND := 10
const FLOW_EXP := 1.12  # how strongly order flow follows carried-shop throughput (tuned by tests/sim_balance.gd)
const TARGET_EXP := 0.9  # goals scale with shop demand^0.9: upgrades still pay off a little, never trivially
const SNAPSHOT_VERSION := 1

const MAX_REP := 5
const DAY_LENGTH := 45.0
const TRAY_CAP := 4
const MIX_QUEUE_CAP := 4
const FRESH_MAX := 26.0
const OVEN_COSTS := [35, 75, 160, 300]
const MIXER_COSTS := [30, 65, 130, 240]
const SHELF_COSTS := [25, 50, 90]
const START_OVEN_SLOTS := 2
const START_SHELF_SLOTS := 4
const TREND_HOT_MULT := 1.6
const TREND_FADED_MULT := 0.8
const PACE_BAND := 0.08  # goal progress may trail elapsed chapter time by this much and still be "on track"
const SHELF_TIGHT_FRAC := 0.8  # shelf this full without a waiting order counts as over-baked
const FRESH_TIGHT := 7.0  # seconds of shelf life left that count as "nearly stale"

var rng := RandomNumberGenerator.new()
var _seed_value := 0

var coins := 0
var total_earned := 0
var served := 0
var served_today := 0
var wasted := 0
var expired_orders := 0
var rep := MAX_REP
var day := 1
var day_time := 0.0
var trend_time := 0.0
var craving := ""
var faded := ""
var unlocked: Dictionary = {}

var mixer_level := 0
var mix_active := ""
var mix_progress := 0.0
var mix_queue: Array[String] = []
var tray: Array[String] = []

var oven_level := 0
var oven_slots: Array = []  # null or {"recipe": String, "progress": float, "done": bool}

var shelf_level := 0
var shelf: Array = []  # null or {"recipe": String, "fresh": float}

var tickets: Array[Dictionary] = []
var next_ticket_id := 1
var ticket_timer := 0.0
var _time_up := false
var calm := false  # tutorial mode: order expiries cost no reputation
var training := false  # practice shift: no clock, no random orders, no goal
var awaiting_start := false  # fresh shift: clock starts when the first recipe is queued

var game_over := false
var level_complete := false
var fail_reason := ""  # "rep" or "time"
var events: Array[Dictionary] = []

var mode := "campaign"  # "campaign" or "endless"
var chapter_index := 0
var target := 0  # coin goal (0 = endless / no goal)
var day_limit := 0  # 0 = no limit
var pace := 0.0
var trend_scale := 1.0
var market_scale := 1.0  # demand multiplier locked in when the chapter starts
var flow_base := 1.0  # shop through-put at chapter start (faster orders follow this)
var shop_version := 0  # bumped on every purchase so the scene can persist the shop


func _init(seed_value: int = 0) -> void:
	_seed_value = seed_value
	reset_shop_fresh()
	reset()


## ---- shop state (carries over between chapters) ---------------------------

func reset_shop_fresh() -> void:
	oven_level = 0
	mixer_level = 0
	shelf_level = 0
	unlocked = {}
	for id in BASE_RECIPES:
		unlocked[id] = true
	shop_version += 1


## Load a saved shop (from the store or a snapshot). Unknown ids are ignored.
func apply_shop(d: Dictionary) -> void:
	oven_level = clampi(int(d.get("oven_level", 0)), 0, OVEN_LEVEL_CAP)
	mixer_level = clampi(int(d.get("mixer_level", 0)), 0, MIXER_LEVEL_CAP)
	shelf_level = clampi(int(d.get("shelf_level", 0)), 0, SHELF_LEVEL_CAP)
	unlocked = {}
	for id in BASE_RECIPES:
		unlocked[id] = true
	var ids: Array = d.get("unlocked", [])
	for rec in RECIPES:
		if rec.id in ids:
			unlocked[rec.id] = true
	shop_version += 1


func export_shop() -> Dictionary:
	var ids: Array = []
	for rec in RECIPES:
		if unlocked.has(rec.id):
			ids.append(rec.id)
	return {
		"oven_level": oven_level,
		"mixer_level": mixer_level,
		"shelf_level": shelf_level,
		"unlocked": ids,
	}


## Human-facing totals for a carried shop dict (store.shop or export_shop()).
func shop_summary(shop: Dictionary) -> Dictionary:
	var ol := clampi(int(shop.get("oven_level", 0)), 0, OVEN_LEVEL_CAP)
	var ml := clampi(int(shop.get("mixer_level", 0)), 0, MIXER_LEVEL_CAP)
	var sl := clampi(int(shop.get("shelf_level", 0)), 0, SHELF_LEVEL_CAP)
	var ids: Array = shop.get("unlocked", [])
	var recipes := 0
	for rec in RECIPES:
		if rec.id in BASE_RECIPES or rec.id in ids:
			recipes += 1
	return {
		"oven_slots": START_OVEN_SLOTS + ol,
		"mixer_speed": 1.0 + 0.3 * float(ml),
		"shelf_slots": START_SHELF_SLOTS + 2 * sl,
		"recipes": recipes,
	}


## Throughput rating of the shop vs the starting stall (1.0 at base).
## Uses real mix/bake durations of the unlocked menu: better recipes take longer,
## so a richer menu does not inflate this rating — only speed, slots and shelf do.
func capacity_index() -> float:
	var ids: Array = []
	for rec in RECIPES:
		if unlocked.has(rec.id):
			ids.append(rec.id)
	return _capacity_for(oven_level, mixer_level, shelf_level, ids)


func _capacity_for(oven: int, mixer: int, shelf: int, ids: Array) -> float:
	var mix_t := 0.0
	var bake_t := 0.0
	var n := 0
	for rec in RECIPES:
		if rec.id in ids:
			mix_t += float(rec.mix)
			bake_t += float(rec.bake)
			n += 1
	if n == 0:
		return 1.0
	mix_t /= float(n)
	bake_t /= float(n)
	var base_mix_t := 0.0
	var base_bake_t := 0.0
	for rec in RECIPES:
		if rec.id in BASE_RECIPES:
			base_mix_t += float(rec.mix)
			base_bake_t += float(rec.bake)
	base_mix_t /= float(BASE_RECIPES.size())
	base_bake_t /= float(BASE_RECIPES.size())
	var base_cap := minf(float(START_OVEN_SLOTS) / base_bake_t, 1.0 / base_mix_t)
	var mix_cap := (1.0 + 0.3 * float(mixer)) / mix_t
	var bake_cap := float(START_OVEN_SLOTS + oven) / bake_t
	var shelf_f := float(START_SHELF_SLOTS + 2 * shelf) / float(START_SHELF_SLOTS)
	return minf(mix_cap, bake_cap) / base_cap * pow(shelf_f, 0.25)


## Average menu price vs the starter menu (1.0 with loaf + cookie only).
func menu_value() -> float:
	var ids: Array = []
	for rec in RECIPES:
		if unlocked.has(rec.id):
			ids.append(rec.id)
	return _menu_value_for(ids)


func _menu_value_for(ids: Array) -> float:
	var total := 0.0
	var n := 0
	for rec in RECIPES:
		if rec.id in ids:
			total += float(rec.price)
			n += 1
	if n == 0:
		return 1.0
	return (total / float(n)) / BASE_AVG_PRICE


## Demand the carried shop pulls in: goal and order flow both follow this.
func demand_scale() -> float:
	return capacity_index() * menu_value()


## Same demand figure for a shop export dict (store.shop or Game.export_shop()).
func demand_scale_for(shop: Dictionary) -> float:
	var ids: Array = shop.get("unlocked", [])
	return _capacity_for(int(shop.get("oven_level", 0)), int(shop.get("mixer_level", 0)), int(shop.get("shelf_level", 0)), ids) * _menu_value_for(ids)


## What chapter `index` would pay out under the shop as it stands right now.
func preview_target(index: int) -> int:
	return preview_target_for(index, export_shop())


func preview_target_for(index: int, shop: Dictionary) -> int:
	var ch: Dictionary = CHAPTERS[clampi(index, 0, CHAPTERS.size() - 1)]
	return _scale_target(int(ch.target), demand_scale_for(shop))


## Visible goal multiplier for a carried shop: demand^TARGET_EXP, rounded like the target.
func goal_scale() -> float:
	return pow(maxf(0.01, demand_scale()), TARGET_EXP)


func goal_scale_for(shop: Dictionary) -> float:
	return pow(maxf(0.01, demand_scale_for(shop)), TARGET_EXP)


## Goals scale with demand slightly sub-linearly (TARGET_EXP < 1): carrying a
## stronger shop still makes you a little faster to the goal, never trivially so.
func _scale_target(base_target: int, scale: float) -> int:
	return maxi(TARGET_ROUND, int(round(float(base_target) * pow(maxf(0.01, scale), TARGET_EXP) / float(TARGET_ROUND))) * TARGET_ROUND)


func flow_scale() -> float:
	return pow(maxf(1.0, flow_base), FLOW_EXP)


func start_chapter(index: int, shop: Dictionary = {}) -> void:
	mode = "campaign"
	chapter_index = clampi(index, 0, CHAPTERS.size() - 1)
	if not shop.is_empty():
		apply_shop(shop)
	reset()


## Endless always runs the fresh starter stall, so scores stay comparable.
func start_endless() -> void:
	mode = "endless"
	reset_shop_fresh()
	reset()


func chapter() -> Dictionary:
	return CHAPTERS[clampi(chapter_index, 0, CHAPTERS.size() - 1)]


## Resets the run only. The shop (levels + unlocked recipes) is kept.
func reset() -> void:
	if _seed_value > 0:
		rng.seed = _seed_value
	else:
		rng.randomize()
	coins = 0
	total_earned = 0
	served = 0
	served_today = 0
	wasted = 0
	expired_orders = 0
	training = false
	awaiting_start = false
	calm = false
	rep = MAX_REP
	day = 1
	day_time = 0.0
	trend_time = 0.0
	if mode == "campaign":
		var ch := chapter()
		flow_base = capacity_index()
		market_scale = demand_scale()
		target = _scale_target(int(ch.target), market_scale)
		day_limit = int(ch.days)
		pace = float(ch.pace)
		trend_scale = float(ch.trend_scale)
	else:
		market_scale = 1.0
		flow_base = 1.0
		target = 0
		day_limit = 0
		pace = 0.0
		trend_scale = 1.0
	mix_active = ""
	mix_progress = 0.0
	mix_queue = []
	tray = []
	oven_slots = []
	for i in range(START_OVEN_SLOTS + oven_level):
		oven_slots.append(null)
	shelf = []
	for i in range(START_SHELF_SLOTS + 2 * shelf_level):
		shelf.append(null)
	tickets = []
	next_ticket_id = 1
	ticket_timer = 1.4
	_time_up = false
	game_over = false
	level_complete = false
	fail_reason = ""
	events = []
	_pick_initial_trends()


func _pick_initial_trends() -> void:
	var pool: Array = []
	for rec in RECIPES:
		if unlocked.has(rec.id):
			pool.append(rec.id)
	craving = pool[rng.randi_range(0, pool.size() - 1)]
	for id in pool:
		if id != craving:
			faded = id
			break


func recipe_index(id: String) -> int:
	for i in range(RECIPES.size()):
		if RECIPES[i].id == id:
			return i
	return -1


func drain_events() -> Array:
	var out := events.duplicate()
	events.clear()
	return out


## ---- tuning curves -------------------------------------------------------

func mix_speed() -> float:
	return 1.0 + 0.3 * mixer_level


func mix_duration(id: String) -> float:
	return float(RECIPES[recipe_index(id)].mix) / mix_speed()


func spawn_interval() -> float:
	# Friendlier Day 1, converging to the old late-day pressure.
	var base := maxf(0.85, 3.4 - (0.27 + pace) * float(day - 1))
	return maxf(0.18, base / flow_scale())


func max_tickets() -> int:
	return mini(6, 2 + day)


func trend_period() -> float:
	return maxf(9.0, 22.0 - 1.5 * float(day - 1)) * trend_scale


## Seconds left in the current day before the day rolls over.
func day_seconds_left() -> float:
	if game_over or level_complete:
		return 0.0
	return maxf(0.0, DAY_LENGTH - day_time)


## Seconds until the HOT / FADING tastes shift again.
func trend_seconds_left() -> float:
	if game_over or level_complete:
		return 0.0
	return maxf(0.0, trend_period() - trend_time)


func ticket_patience() -> float:
	return maxf(12.0, 20.0 - 0.8 * float(day - 1)) + rng.randf_range(0.0, 4.0)


func trend_multiplier(id: String) -> float:
	if id == craving:
		return TREND_HOT_MULT
	if id == faded:
		return TREND_FADED_MULT
	return 1.0


## ---- shop ----------------------------------------------------------------

func oven_cost() -> int:
	if oven_level >= OVEN_COSTS.size():
		return -1
	return int(OVEN_COSTS[oven_level])


func mixer_cost() -> int:
	if mixer_level >= MIXER_COSTS.size():
		return -1
	return int(MIXER_COSTS[mixer_level])


func shelf_cost() -> int:
	if shelf_level >= SHELF_COSTS.size():
		return -1
	return int(SHELF_COSTS[shelf_level])


func buy_oven() -> bool:
	var c := oven_cost()
	if c < 0 or coins < c:
		return false
	coins -= c
	oven_level += 1
	oven_slots.append(null)
	shop_version += 1
	events.append({"type": "upgrade", "kind": "oven"})
	return true


func buy_mixer() -> bool:
	var c := mixer_cost()
	if c < 0 or coins < c:
		return false
	coins -= c
	mixer_level += 1
	shop_version += 1
	events.append({"type": "upgrade", "kind": "mixer"})
	return true


func buy_shelf() -> bool:
	var c := shelf_cost()
	if c < 0 or coins < c:
		return false
	coins -= c
	shelf_level += 1
	shelf.append(null)
	shelf.append(null)
	shop_version += 1
	events.append({"type": "upgrade", "kind": "shelf"})
	return true


func buy_recipe(index: int) -> bool:
	if index < 0 or index >= RECIPES.size():
		return false
	var rec = RECIPES[index]
	if unlocked.has(rec.id):
		return false
	var c := int(rec.cost)
	if coins < c:
		return false
	coins -= c
	unlocked[rec.id] = true
	shop_version += 1
	events.append({"type": "unlock", "recipe": rec.id})
	return true


## ---- player actions ------------------------------------------------------

func queue_recipe(index: int) -> bool:
	if game_over or level_complete or index < 0 or index >= RECIPES.size():
		return false
	var id: String = RECIPES[index].id
	if not unlocked.has(id):
		return false
	awaiting_start = false
	if mix_active == "" and mix_queue.is_empty():
		mix_active = id
		mix_progress = 0.0
		events.append({"type": "queued", "recipe": id})
		return true
	if mix_queue.size() >= MIX_QUEUE_CAP:
		return false
	mix_queue.append(id)
	events.append({"type": "queued", "recipe": id})
	return true


## Opens a fresh shift: the Day 1 clock and order arrivals begin.
func begin_shift() -> void:
	awaiting_start = false


## Mouse-misclick insurance: undo the most recent recipe queued.
func cancel_last_queued() -> bool:
	if game_over or level_complete:
		return false
	if not mix_queue.is_empty():
		var id: String = mix_queue.pop_back()
		events.append({"type": "cancelled", "recipe": id})
		return true
	if mix_active != "":
		var id2 := mix_active
		mix_active = ""
		mix_progress = 0.0
		events.append({"type": "cancelled", "recipe": id2})
		return true
	return false


# ---- demand forecast, stock counts and next-step coaching -----------------

## Spawn weight of a recipe on an incoming ticket under the current trends.
func order_weight(id: String) -> float:
	if id == craving:
		return 5.0
	if id == faded:
		return 0.35
	return 1.2


## Average coins a served order pays under the current menu and trend odds.
func expected_payout() -> float:
	var total_w := 0.0
	var total_v := 0.0
	for rec in RECIPES:
		if not unlocked.has(rec.id):
			continue
		var w := order_weight(rec.id)
		total_w += w
		total_v += w * float(int(round(float(rec.price) * trend_multiplier(rec.id))))
	if total_w <= 0.0:
		return 0.0
	return total_v / total_w


## Orders today's spawn rate can still send before closing time (estimate).
func orders_remaining_today() -> int:
	if game_over or level_complete:
		return 0
	var iv := spawn_interval()
	if iv <= 0.0:
		return 0
	return maxi(0, int(floor(maxf(0.0, DAY_LENGTH - day_time) / iv)))


## How many more orders (at today's menu and trend odds) reach the goal.
func orders_to_goal() -> int:
	if target <= 0:
		return 0
	var remaining := target - total_earned
	if remaining <= 0:
		return 0
	var avg := expected_payout()
	if avg <= 0.0:
		return 0
	return int(ceil(float(remaining) / avg))


## Time spent in this chapter as a 0..1 fraction (0 in endless).
func chapter_time_frac() -> float:
	if mode != "campaign" or day_limit <= 0:
		return 0.0
	var total := float(day_limit) * DAY_LENGTH
	return clampf((float(day - 1) * DAY_LENGTH + day_time) / total, 0.0, 1.0)


## Pace read-out: goal progress vs elapsed chapter time, plus orders still needed.
## state: "none" (endless) | "done" | "ahead" | "on_track" | "behind"
func goal_projection() -> Dictionary:
	if target <= 0:
		return {"state": "none", "orders_to_goal": 0, "progress": 0.0, "expected": 0.0, "gap": 0.0}
	var progress := clampf(float(total_earned) / float(target), 0.0, 1.0)
	var expected := chapter_time_frac()
	var gap := progress - expected
	var state := "behind"
	if total_earned >= target:
		state = "done"
	elif gap >= PACE_BAND:
		state = "ahead"
	elif gap >= -PACE_BAND:
		state = "on_track"
	return {
		"state": state,
		"orders_to_goal": orders_to_goal(),
		"progress": progress,
		"expected": expected,
		"gap": gap,
	}


func tickets_for(id: String) -> int:
	var n := 0
	for t in tickets:
		if String(t.recipe) == id:
			n += 1
	return n


func shelf_count(id: String) -> int:
	var n := 0
	for s in shelf:
		if s is Dictionary and String(s.recipe) == id:
			n += 1
	return n


## Items of `id` not yet sellable: mixing, queued, in the tray, in any oven slot.
func pipeline_count(id: String) -> int:
	var n := 1 if mix_active == id else 0
	for q in mix_queue:
		if q == id:
			n += 1
	for q in tray:
		if q == id:
			n += 1
	for slot in oven_slots:
		if slot is Dictionary and String(slot.recipe) == id:
			n += 1
	return n


func shelf_used() -> int:
	var n := 0
	for s in shelf:
		if s != null:
			n += 1
	return n


func shelf_free() -> int:
	return shelf.size() - shelf_used()


func ready_oven_count() -> int:
	var n := 0
	for slot in oven_slots:
		if slot is Dictionary and bool(slot.done):
			n += 1
	return n


func stale_soon_count() -> int:
	var n := 0
	for s in shelf:
		if s is Dictionary and float(s.fresh) <= FRESH_TIGHT:
			n += 1
	return n


## Tickets a recipe has nothing (on the shelf or in production) to cover.
## Returns {recipe_id: missing_count}; larger means further behind.
func uncovered_demand() -> Dictionary:
	var out := {}
	for rec in RECIPES:
		if not unlocked.has(rec.id):
			continue
		var waiting := tickets_for(rec.id)
		if waiting <= 0:
			continue
		var covered := shelf_count(rec.id) + pipeline_count(rec.id)
		if waiting > covered:
			out[rec.id] = waiting - covered
	return out


## Ticket IDs whose matching bread is already on the shelf or in production
## (mixer, queue, tray, oven). Limited supply is claimed by the most urgent
## ticket first — the same order the ORDERS rail displays — so one loaf never
## marks two tickets as covered.
func covered_ticket_ids() -> Dictionary:
	var supply := {}
	for rec in RECIPES:
		if unlocked.has(rec.id):
			supply[rec.id] = shelf_count(rec.id) + pipeline_count(rec.id)
	var ordered: Array = tickets.duplicate()
	ordered.sort_custom(func(a, b):
		if float(a.patience) == float(b.patience):
			return int(a.id) < int(b.id)
		return float(a.patience) < float(b.patience))
	var out := {}
	for t in ordered:
		var rid := String(t.recipe)
		var left := int(supply.get(rid, 0))
		if left > 0:
			out[int(t.id)] = true
			supply[rid] = left - 1
	return out


func cheapest_affordable_upgrade() -> Dictionary:
	var best := {}
	for kind in ["shelf", "mixer", "oven"]:
		var c := -1
		match kind:
			"shelf":
				c = shelf_cost()
			"mixer":
				c = mixer_cost()
			"oven":
				c = oven_cost()
		if c < 0 or coins < c:
			continue
		if best.is_empty() or c < int(best.cost):
			best = {"kind": kind, "cost": c}
	return best


func _min_ticket_patience(id: String) -> float:
	var best := 1e9
	for t in tickets:
		if String(t.recipe) == id:
			best = minf(best, float(t.patience))
	return best


## One plain next step for the coach card, and what it refers to.
## kind: "queue_full" | "under" | "over" | "idle" | "shop" | "pace" | "ok"
func advice() -> Dictionary:
	if game_over or level_complete:
		return {"kind": "ok", "text": "", "recipe": "", "upgrade": ""}
	if mix_active != "" and mix_queue.size() >= MIX_QUEUE_CAP:
		return {"kind": "queue_full", "text": "Mix queue is full — wait, or press Q to undo the last recipe", "recipe": "", "upgrade": ""}
	# an order is uncovered: bake that recipe next
	var unc := uncovered_demand()
	if not unc.is_empty():
		var pick := ""
		var worst := -1
		var worst_patience := 1e9
		for id in unc.keys():
			var deficit := int(unc[id])
			var pat := _min_ticket_patience(String(id))
			if deficit > worst or (deficit == worst and pat < worst_patience):
				pick = String(id)
				worst = deficit
				worst_patience = pat
		if pick != "":
			var idx := recipe_index(pick)
			var ready := shelf_count(pick)
			var wait := tickets_for(pick)
			var tail := ("%d ready" % ready) if ready > 0 else "none ready"
			return {
				"kind": "under",
				"text": "Bake %s (press %d) — %d waiting, %s" % [String(RECIPES[idx].name), idx + 1, wait, tail],
				"recipe": pick,
				"upgrade": "",
			}
	# too much stock: tray full, oven blocked, or shelf nearly full
	if tray.size() >= TRAY_CAP:
		return {"kind": "over", "text": "Dough tray full — stop baking until an oven slot empties", "recipe": "", "upgrade": ""}
	if ready_oven_count() > 0 and shelf_free() <= 0:
		return {"kind": "over", "text": "Shelf full — the oven is blocked. Serve orders before baking more", "recipe": "", "upgrade": ""}
	var used := shelf_used()
	var shelf_n := shelf.size()
	if shelf_n > 0 and float(used) / float(shelf_n) >= SHELF_TIGHT_FRAC:
		var stale := stale_soon_count()
		if stale > 0:
			return {"kind": "over", "text": "Too much stock — shelf %d/%d, %d going stale. Hold off baking" % [used, shelf_n, stale], "recipe": "", "upgrade": ""}
		return {"kind": "over", "text": "Shelf %d/%d full — plenty baked. Wait for orders to clear it" % [used, shelf_n], "recipe": "", "upgrade": ""}
	# mixer idle: start something useful
	if mix_active == "" and mix_queue.is_empty():
		var hid := recipe_index(craving)
		if hid >= 0 and shelf_count(craving) + pipeline_count(craving) <= 0:
			return {"kind": "idle", "text": "Mixer idle — bake %s (press %d); it is HOT (×1.6)" % [String(RECIPES[hid].name), hid + 1], "recipe": craving, "upgrade": ""}
		if hid >= 0 and shelf_free() > 0:
			return {"kind": "idle", "text": "Mixer idle — queue %s (press %d) to get ahead of the next orders" % [String(RECIPES[hid].name), hid + 1], "recipe": craving, "upgrade": ""}
	# coins sitting idle
	var up := cheapest_affordable_upgrade()
	if not up.is_empty():
		var up_names := {"oven": "an extra oven slot", "mixer": "the faster mixer", "shelf": "a bigger shelf"}
		return {"kind": "shop", "text": "You can afford %s (%dc) in EXPANSION" % [String(up_names[up.kind]), int(up.cost)], "recipe": "", "upgrade": String(up.kind)}
	# goal pace
	if mode == "campaign" and target > 0:
		var proj := goal_projection()
		if String(proj.state) == "behind":
			return {"kind": "pace", "text": "Behind pace — ~%d more orders to serve for the goal. Keep the shelf moving" % int(proj.orders_to_goal), "recipe": "", "upgrade": ""}
		if String(proj.state) == "on_track":
			return {"kind": "ok", "text": "On track — ~%d more orders to serve. Keep orders covered" % int(proj.orders_to_goal), "recipe": "", "upgrade": ""}
		return {"kind": "ok", "text": "Ahead of pace — ~%d more orders to serve. Keep steady" % int(proj.orders_to_goal), "recipe": "", "upgrade": ""}
	return {"kind": "ok", "text": "Orders covered — keep the shelf fresh and chase the HOT trend", "recipe": "", "upgrade": ""}


# ---- progress helpers ------------------------------------------------------

func stars_for_finish() -> int:
	if rep >= 4:
		return 3
	if rep >= 2:
		return 2
	return 1


func goal_progress() -> float:
	if target <= 0:
		return 0.0
	return clampf(float(total_earned) / float(target), 0.0, 1.0)


## ---- simulation ----------------------------------------------------------

func step(delta: float) -> void:
	if game_over or level_complete:
		return
	if not training and not awaiting_start:
		_tick_clock(delta)
		_spawn_tickets(delta)
	_tick_mixer(delta)
	_tick_oven(delta)
	_try_sell()
	_tick_tickets(delta)
	if not training:
		_tick_shelf(delta)
	if training:
		return
	if mode == "campaign" and target > 0 and total_earned >= target:
		level_complete = true
		events.append({"type": "level_complete", "target": target, "day": day})
	elif rep <= 0 and not game_over:
		rep = 0
		game_over = true
		fail_reason = "rep"
		events.append({"type": "game_over", "reason": "rep"})
	elif _time_up and not game_over:
		game_over = true
		fail_reason = "time"
		events.append({"type": "game_over", "reason": "time"})


func _tick_clock(delta: float) -> void:
	day_time += delta
	if day_time >= DAY_LENGTH:
		# The last day ends the run without inventing an extra Day N+1.
		if day_limit > 0 and day >= day_limit:
			day_time = DAY_LENGTH
			_time_up = true
			return
		day_time -= DAY_LENGTH
		day += 1
		served_today = 0
		rep = mini(MAX_REP, rep + 1)
		events.append({"type": "new_day", "day": day})
	trend_time += delta
	if trend_time >= trend_period():
		trend_time = 0.0
		_shift_trend()


func _shift_trend() -> void:
	var pool: Array = []
	for rec in RECIPES:
		if unlocked.has(rec.id):
			pool.append(rec.id)
	if pool.size() < 2:
		return
	var cands: Array = []
	for id in pool:
		if id != craving and id != faded:
			cands.append(id)
	if cands.is_empty():
		for id in pool:
			if id != craving:
				cands.append(id)
	var new_hot: String = cands[rng.randi_range(0, cands.size() - 1)]
	var f_cands: Array = []
	for id in pool:
		if id != new_hot:
			f_cands.append(id)
	craving = new_hot
	faded = f_cands[rng.randi_range(0, f_cands.size() - 1)]
	events.append({"type": "trend_shift", "craving": craving, "faded": faded})


func _tick_mixer(delta: float) -> void:
	if mix_active == "" and not mix_queue.is_empty() and tray.size() < TRAY_CAP:
		mix_active = mix_queue.pop_front()
		mix_progress = 0.0
	if mix_active == "":
		return
	mix_progress += delta
	if mix_progress >= mix_duration(mix_active):
		if tray.size() < TRAY_CAP:
			tray.append(mix_active)
			mix_active = ""
			mix_progress = 0.0
		else:
			mix_progress = mix_duration(mix_active)


func _tick_oven(delta: float) -> void:
	for i in range(oven_slots.size()):
		var slot = oven_slots[i]
		if slot == null:
			if not tray.is_empty():
				slot = {"recipe": tray.pop_front(), "progress": 0.0, "done": false}
				oven_slots[i] = slot
			else:
				continue
		if not slot.done:
			slot.progress += delta
			var need: float = RECIPES[recipe_index(slot.recipe)].bake
			if slot.progress >= need:
				slot.done = true
		if slot.done:
			var k := _free_shelf_index()
			if k != -1:
				shelf[k] = {"recipe": slot.recipe, "fresh": FRESH_MAX}
				oven_slots[i] = null


func _free_shelf_index() -> int:
	for i in range(shelf.size()):
		if shelf[i] == null:
			return i
	return -1


func _shelf_index_of(id: String) -> int:
	for i in range(shelf.size()):
		if shelf[i] != null and shelf[i].recipe == id:
			return i
	return -1


func _spawn_tickets(delta: float) -> void:
	ticket_timer -= delta
	if tickets.size() >= max_tickets():
		ticket_timer = maxf(ticket_timer, 0.0)
		return
	if ticket_timer <= 0.0:
		_spawn_one()
		ticket_timer = spawn_interval() * rng.randf_range(0.75, 1.25)


func _spawn_one() -> void:
	var ids: Array = []
	var weights: Array = []
	var total := 0.0
	for rec in RECIPES:
		if not unlocked.has(rec.id):
			continue
		var w := 1.2
		if rec.id == craving:
			w = 5.0
		elif rec.id == faded:
			w = 0.35
		ids.append(rec.id)
		weights.append(w)
		total += w
	var r := rng.randf() * total
	var pick: String = ids[ids.size() - 1]
	for j in range(ids.size()):
		r -= weights[j]
		if r <= 0.0:
			pick = ids[j]
			break
	var base_price: int = RECIPES[recipe_index(pick)].price
	var payout := int(round(float(base_price) * trend_multiplier(pick)))
	var pmax := ticket_patience()
	tickets.append({"id": next_ticket_id, "recipe": pick, "payout": payout, "patience": pmax, "patience_max": pmax, "practice": false})
	next_ticket_id += 1


## Adds a customer order for a specific unlocked recipe. Used by the training
## shift (and tests) to guarantee a matching order is waiting. Practice orders
## never expire.
func add_order(id: String, patience_override: float = -1.0, practice: bool = false) -> int:
	if game_over or level_complete or not unlocked.has(id):
		return -1
	var base_price: int = RECIPES[recipe_index(id)].price
	var payout := int(round(float(base_price) * trend_multiplier(id)))
	var pmax := ticket_patience() if patience_override < 0.0 else maxf(1.0, patience_override)
	var tid := next_ticket_id
	next_ticket_id += 1
	tickets.append({"id": tid, "recipe": id, "payout": payout, "patience": pmax, "patience_max": pmax, "practice": practice})
	return tid


func _try_sell() -> void:
	var sold_ids := {}
	for t in tickets:
		if sold_ids.has(int(t.id)):
			continue
		var k := _shelf_index_of(t.recipe)
		if k != -1:
			shelf[k] = null
			coins += int(t.payout)
			total_earned += int(t.payout)
			served += 1
			served_today += 1
			sold_ids[int(t.id)] = true
			events.append({"type": "sale", "recipe": t.recipe, "payout": int(t.payout)})
	if not sold_ids.is_empty():
		var kept: Array[Dictionary] = []
		for t in tickets:
			if not sold_ids.has(int(t.id)):
				kept.append(t)
		tickets = kept


func _tick_tickets(delta: float) -> void:
	var kept: Array[Dictionary] = []
	for t in tickets:
		if bool(t.get("practice", false)):
			kept.append(t)
			continue
		t.patience -= delta
		if t.patience <= 0.0:
			expired_orders += 1
			var lost := 0 if calm else 1
			if lost > 0:
				rep -= 1
			events.append({"type": "ticket_expired", "recipe": t.recipe, "id": t.id, "rep_lost": lost})
		else:
			kept.append(t)
	tickets = kept


func _tick_shelf(delta: float) -> void:
	for i in range(shelf.size()):
		var it = shelf[i]
		if it == null:
			continue
		it.fresh -= delta
		if it.fresh <= 0.0:
			shelf[i] = null
			wasted += 1
			events.append({"type": "wasted", "recipe": it.recipe})


## ---- mid-run save / load ------------------------------------------------

## Everything needed to continue this run exactly (shop is stored as run state).
func snapshot() -> Dictionary:
	var ids: Array = []
	for rec in RECIPES:
		if unlocked.has(rec.id):
			ids.append(rec.id)
	return {
		"version": SNAPSHOT_VERSION,
		"mode": mode,
		"chapter_index": chapter_index,
		"target": target,
		"day_limit": day_limit,
		"pace": pace,
		"trend_scale": trend_scale,
		"market_scale": market_scale,
		"flow_base": flow_base,
		"coins": coins,
		"total_earned": total_earned,
		"served": served,
		"served_today": served_today,
		"wasted": wasted,
		"expired_orders": expired_orders,
		"training": training,
		"awaiting_start": awaiting_start,
		"rep": rep,
		"day": day,
		"day_time": day_time,
		"trend_time": trend_time,
		"craving": craving,
		"faded": faded,
		"unlocked": ids,
		"mixer_level": mixer_level,
		"mix_active": mix_active,
		"mix_progress": mix_progress,
		"mix_queue": mix_queue.duplicate(),
		"tray": tray.duplicate(),
		"oven_level": oven_level,
		"oven_slots": oven_slots.duplicate(true),
		"shelf_level": shelf_level,
		"shelf": shelf.duplicate(true),
		"tickets": tickets.duplicate(true),
		"next_ticket_id": next_ticket_id,
		"ticket_timer": ticket_timer,
		"time_up": _time_up,
		"rng_seed": rng.seed,
		"rng_state": rng.state,
	}


## Returns true if the snapshot was valid and fully applied.
func restore(d: Dictionary) -> bool:
	if int(d.get("version", 0)) != SNAPSHOT_VERSION:
		return false
	var m := String(d.get("mode", ""))
	if m != "campaign" and m != "endless":
		return false
	var ch_i := int(d.get("chapter_index", 0))
	if m == "campaign" and (ch_i < 0 or ch_i >= CHAPTERS.size()):
		return false
	mode = m
	chapter_index = clampi(ch_i, 0, CHAPTERS.size() - 1)
	target = int(d.get("target", 0))
	day_limit = int(d.get("day_limit", 0))
	pace = float(d.get("pace", 0.0))
	trend_scale = float(d.get("trend_scale", 1.0))
	market_scale = maxf(0.01, float(d.get("market_scale", 1.0)))
	flow_base = maxf(0.01, float(d.get("flow_base", 1.0)))
	coins = int(d.get("coins", 0))
	total_earned = int(d.get("total_earned", 0))
	served = int(d.get("served", 0))
	served_today = int(d.get("served_today", 0))
	wasted = int(d.get("wasted", 0))
	expired_orders = int(d.get("expired_orders", 0))
	training = bool(d.get("training", false))
	awaiting_start = bool(d.get("awaiting_start", false))
	rep = int(d.get("rep", MAX_REP))
	day = maxi(1, int(d.get("day", 1)))
	day_time = float(d.get("day_time", 0.0))
	trend_time = float(d.get("trend_time", 0.0))
	craving = String(d.get("craving", ""))
	faded = String(d.get("faded", ""))
	mixer_level = clampi(int(d.get("mixer_level", 0)), 0, MIXER_LEVEL_CAP)
	oven_level = clampi(int(d.get("oven_level", 0)), 0, OVEN_LEVEL_CAP)
	shelf_level = clampi(int(d.get("shelf_level", 0)), 0, SHELF_LEVEL_CAP)
	unlocked = {}
	for id in BASE_RECIPES:
		unlocked[id] = true
	var ids: Array = d.get("unlocked", [])
	for rec in RECIPES:
		if rec.id in ids:
			unlocked[rec.id] = true
	if not unlocked.has(craving) or craving == "" or not unlocked.has(faded) or faded == "":
		return false
	mix_active = String(d.get("mix_active", ""))
	mix_progress = float(d.get("mix_progress", 0.0))
	mix_queue = []
	for q in d.get("mix_queue", []):
		mix_queue.append(String(q))
	tray = []
	for q in d.get("tray", []):
		tray.append(String(q))
	oven_slots = _restore_slots(d.get("oven_slots", []), START_OVEN_SLOTS + oven_level, true)
	shelf = _restore_slots(d.get("shelf", []), START_SHELF_SLOTS + 2 * shelf_level, false)
	tickets = []
	for t in d.get("tickets", []):
		if t is Dictionary and t.has("recipe") and t.has("payout") and t.has("patience"):
			tickets.append({
				"id": int(t.get("id", 0)),
				"recipe": String(t.recipe),
				"payout": int(t.payout),
				"patience": float(t.patience),
				"patience_max": float(t.get("patience_max", t.patience)),
				"practice": bool(t.get("practice", false)),
			})
	next_ticket_id = maxi(1, int(d.get("next_ticket_id", 1)))
	ticket_timer = float(d.get("ticket_timer", 0.0))
	_time_up = bool(d.get("time_up", false))
	game_over = false
	level_complete = false
	fail_reason = ""
	events = []
	shop_version += 1
	rng.seed = int(d.get("rng_seed", 0))
	rng.state = int(d.get("rng_state", 0))
	return true


func _restore_slots(raw, size: int, is_oven: bool) -> Array:
	var out: Array = []
	for i in range(size):
		out.append(null)
	if not (raw is Array):
		return out
	for i in range(mini(raw.size(), size)):
		var s = raw[i]
		if s is Dictionary and unlocked.has(String(s.get("recipe", ""))):
			if is_oven:
				out[i] = {"recipe": String(s.recipe), "progress": float(s.get("progress", 0.0)), "done": bool(s.get("done", false))}
			else:
				out[i] = {"recipe": String(s.recipe), "fresh": float(s.get("fresh", 1.0))}
	return out

