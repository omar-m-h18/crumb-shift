extends RefCounted
## Persistent settings, campaign progress, the carried shop and the autosaved run.
## Config files are written to a temp file and renamed over the real one, so a
## crash mid-save never leaves a half-written file.

const CHAPTER_COUNT := 5
const SETTINGS_DEFAULT := "user://settings.cfg"
const PROGRESS_DEFAULT := "user://progress.cfg"
const RUN_DEFAULT := "user://run.cfg"
const SAVE_VERSION := 2
const BASE_RECIPES := ["loaf", "cookie"]
const LEVEL_CAPS := {"oven_level": 4, "mixer_level": 4, "shelf_level": 3}

var settings_path := SETTINGS_DEFAULT
var progress_path := PROGRESS_DEFAULT
var run_path := RUN_DEFAULT

# settings
var dark_mode := false
var fullscreen := false
var reduce_motion := false
var sfx_volume := 0.7
var speed_idx := 0  # remembered game speed: 0 = 1x, 1 = 2x, 2 = 3x

# progress
var unlocked_chapter := 1  # 1-based highest chapter available
var stars: Array[int] = [0, 0, 0, 0, 0]
var best_earned: Array[int] = [0, 0, 0, 0, 0]
var endless_unlocked := false
var endless_best := 0
var tutorial_done := false
var tutorial_step := 0  # 0..4
var changelog_seen := ""  # id of the newest changelog entry the player has opened
var shop := {}  # shop carried between chapters (see default_shop)
var tips_seen := {}  # one-time tip id -> true


func _init(settings_p: String = SETTINGS_DEFAULT, progress_p: String = PROGRESS_DEFAULT, run_p: String = RUN_DEFAULT) -> void:
	settings_path = settings_p
	progress_path = progress_p
	run_path = run_p
	shop = default_shop()


static func default_shop() -> Dictionary:
	return {"oven_level": 0, "mixer_level": 0, "shelf_level": 0, "unlocked": BASE_RECIPES.duplicate()}


func _atomic_save(cfg: ConfigFile, path: String) -> void:
	var tmp := path + ".tmp"
	if cfg.save(tmp) != OK:
		cfg.save(path)
		return
	var abs_tmp := ProjectSettings.globalize_path(tmp)
	var abs_path := ProjectSettings.globalize_path(path)
	if DirAccess.rename_absolute(abs_tmp, abs_path) != OK:
		# some platforms refuse to rename over an existing file
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(abs_path)
		if DirAccess.rename_absolute(abs_tmp, abs_path) != OK:
			cfg.save(path)
			DirAccess.remove_absolute(abs_tmp)


func load_all() -> void:
	load_settings()
	load_progress()


# ---- settings --------------------------------------------------------------

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(settings_path) != OK:
		return
	dark_mode = bool(cfg.get_value("visual", "dark_mode", dark_mode))
	fullscreen = bool(cfg.get_value("visual", "fullscreen", fullscreen))
	reduce_motion = bool(cfg.get_value("visual", "reduce_motion", reduce_motion))
	sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", sfx_volume)), 0.0, 1.0)
	speed_idx = clampi(int(cfg.get_value("gameplay", "speed_idx", speed_idx)), 0, 2)


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(settings_path)  # keep any unknown keys
	cfg.set_value("meta", "version", SAVE_VERSION)
	cfg.set_value("visual", "dark_mode", dark_mode)
	cfg.set_value("visual", "fullscreen", fullscreen)
	cfg.set_value("visual", "reduce_motion", reduce_motion)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("gameplay", "speed_idx", speed_idx)
	_atomic_save(cfg, settings_path)


# ---- progress --------------------------------------------------------------

func load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(progress_path) != OK:
		return
	unlocked_chapter = clampi(int(cfg.get_value("campaign", "unlocked_chapter", 1)), 1, CHAPTER_COUNT)
	endless_unlocked = bool(cfg.get_value("campaign", "endless_unlocked", false))
	endless_best = maxi(0, int(cfg.get_value("endless", "best", 0)))
	tutorial_done = bool(cfg.get_value("campaign", "tutorial_done", false))
	tutorial_step = clampi(int(cfg.get_value("campaign", "tutorial_step", 0)), 0, 4)
	changelog_seen = String(cfg.get_value("campaign", "changelog_seen", ""))
	for i in range(CHAPTER_COUNT):
		stars[i] = clampi(int(cfg.get_value("chapter_%d" % (i + 1), "stars", 0)), 0, 3)
		best_earned[i] = maxi(0, int(cfg.get_value("chapter_%d" % (i + 1), "best_earned", 0)))
	# shop (missing in older saves -> fresh starter stall)
	shop = default_shop()
	if cfg.has_section("shop"):
		for key in LEVEL_CAPS:
			shop[key] = clampi(int(cfg.get_value("shop", key, 0)), 0, int(LEVEL_CAPS[key]))
		var ids = cfg.get_value("shop", "unlocked", BASE_RECIPES)
		if ids is Array or ids is PackedStringArray:
			var clean: Array = []
			for id in ids:
				if not (id in clean):
					clean.append(String(id))
			shop.unlocked = clean
	# tips
	tips_seen = {}
	if cfg.has_section("tips"):
		for key in cfg.get_section_keys("tips"):
			if bool(cfg.get_value("tips", key, false)):
				tips_seen[key] = true


func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.load(progress_path)  # keep any unknown keys
	cfg.set_value("meta", "version", SAVE_VERSION)
	cfg.set_value("campaign", "unlocked_chapter", unlocked_chapter)
	cfg.set_value("campaign", "endless_unlocked", endless_unlocked)
	cfg.set_value("campaign", "tutorial_done", tutorial_done)
	cfg.set_value("campaign", "tutorial_step", tutorial_step)
	cfg.set_value("campaign", "changelog_seen", changelog_seen)
	cfg.set_value("endless", "best", endless_best)
	for i in range(CHAPTER_COUNT):
		cfg.set_value("chapter_%d" % (i + 1), "stars", stars[i])
		cfg.set_value("chapter_%d" % (i + 1), "best_earned", best_earned[i])
	for key in LEVEL_CAPS:
		cfg.set_value("shop", key, int(shop.get(key, 0)))
	cfg.set_value("shop", "unlocked", shop.get("unlocked", BASE_RECIPES))
	if cfg.has_section("tips"):
		for key in cfg.get_section_keys("tips"):
			cfg.erase_section_key("tips", key)
	for key in tips_seen:
		if bool(tips_seen[key]):
			cfg.set_value("tips", key, true)
	_atomic_save(cfg, progress_path)


## Record the current shop so it carries over to the next chapter / next launch.
func record_shop(shop_state: Dictionary) -> void:
	shop = {
		"oven_level": int(shop_state.get("oven_level", 0)),
		"mixer_level": int(shop_state.get("mixer_level", 0)),
		"shelf_level": int(shop_state.get("shelf_level", 0)),
		"unlocked": Array(shop_state.get("unlocked", BASE_RECIPES)).duplicate(),
	}
	save_progress()


## Record a finished chapter (0-based index). Keeps the best stars/earned.
## Returns {"new_stars": bool, "unlocked_next": bool, "endless_now": bool}.
func record_chapter(index: int, earned_stars: int, earned_coins: int) -> Dictionary:
	var result := {"new_stars": false, "unlocked_next": false, "endless_now": false}
	if index < 0 or index >= CHAPTER_COUNT:
		return result
	if earned_stars > stars[index]:
		stars[index] = earned_stars
		result.new_stars = true
	if earned_coins > best_earned[index]:
		best_earned[index] = earned_coins
	var next_unlocked := mini(CHAPTER_COUNT, index + 2)
	if next_unlocked > unlocked_chapter:
		unlocked_chapter = next_unlocked
		result.unlocked_next = true
	if index == CHAPTER_COUNT - 1 and not endless_unlocked:
		endless_unlocked = true
		result.endless_now = true
	save_progress()
	return result


func record_endless(coins_earned: int) -> bool:
	if coins_earned > endless_best:
		endless_best = coins_earned
		save_progress()
		return true
	return false


func total_stars() -> int:
	var n := 0
	for s in stars:
		n += s
	return n


func has_progress() -> bool:
	return unlocked_chapter > 1 or total_stars() > 0 or endless_unlocked


func reset_progress() -> void:
	unlocked_chapter = 1
	stars = [0, 0, 0, 0, 0]
	best_earned = [0, 0, 0, 0, 0]
	endless_unlocked = false
	endless_best = 0
	tutorial_step = 0
	shop = default_shop()
	tips_seen = {}
	changelog_seen = ""
	clear_run()
	save_progress()


# ---- mid-run autosave ------------------------------------------------------

## Save a run snapshot (see Game.snapshot). Overwrites any earlier snapshot.
func save_run(snapshot: Dictionary) -> void:
	if snapshot.is_empty():
		return
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "version", SAVE_VERSION)
	for key in snapshot:
		cfg.set_value("run", key, snapshot[key])
	_atomic_save(cfg, run_path)


## Returns {} when there is no snapshot.
func load_run() -> Dictionary:
	var cfg := ConfigFile.new()
	if cfg.load(run_path) != OK or not cfg.has_section("run"):
		return {}
	var out := {}
	for key in cfg.get_section_keys("run"):
		out[key] = cfg.get_value("run", key)
	return out


func has_run() -> bool:
	return FileAccess.file_exists(run_path)


## Small summary for the menu button, without needing the game module.
func run_summary() -> Dictionary:
	var d := load_run()
	if d.is_empty():
		return {}
	var m := String(d.get("mode", ""))
	if m != "campaign" and m != "endless":
		return {}
	return {
		"mode": m,
		"chapter_index": int(d.get("chapter_index", 0)),
		"day": int(d.get("day", 1)),
		"coins": int(d.get("coins", 0)),
	}


func clear_run() -> void:
	if FileAccess.file_exists(run_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(run_path))
	var tmp := run_path + ".tmp"
	if FileAccess.file_exists(tmp):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
