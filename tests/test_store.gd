extends SceneTree
## Headless tests for settings + progress persistence.
## Run with a throwaway XDG_DATA_HOME so real settings/progress aren't touched.

const StoreScript := preload("res://scripts/store.gd")

var failures := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		failures += 1
		print("  FAIL  ", msg)


func _initialize() -> void:
	var sp := "user://test_settings.cfg"
	var pp := "user://test_progress.cfg"
	for p in [sp, pp]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

	print("[defaults]")
	var s = StoreScript.new(sp, pp)
	s.load_all()
	check(not s.dark_mode and not s.fullscreen and not s.reduce_motion, "settings default to light, windowed, motion on")
	check(is_equal_approx(s.sfx_volume, 0.7), "sound defaults to 70%")
	check(s.speed_idx == 0, "speed preference defaults to 1x")
	check(s.unlocked_chapter == 1 and not s.has_progress() and not s.endless_unlocked, "fresh progress starts with chapter 1 only")
	check(s.stars == [0, 0, 0, 0, 0] and s.best_earned == [0, 0, 0, 0, 0], "stars and bests start at zero")
	check(not s.tutorial_done and s.tutorial_step == 0, "tutorial starts unseen at step 0")
	check(s.changelog_seen == "", "What's New starts unseen")

	print("[settings round trip]")
	s.dark_mode = true
	s.fullscreen = true
	s.reduce_motion = true
	s.sfx_volume = 0.4
	s.speed_idx = 2
	s.save_settings()
	var s2 = StoreScript.new(sp, pp)
	s2.load_all()
	check(s2.dark_mode and s2.fullscreen and s2.reduce_motion and is_equal_approx(s2.sfx_volume, 0.4), "settings survive a reload")
	check(s2.speed_idx == 2, "remembered game speed survives a reload")
	s2.sfx_volume = 5.0
	s2.speed_idx = 9
	s2.save_settings()
	var s3 = StoreScript.new(sp, pp)
	s3.load_all()
	check(is_equal_approx(s3.sfx_volume, 1.0), "saved volume is clamped to 0..1")
	check(s3.speed_idx == 2, "saved speed is clamped to 1x..3x")

	print("[chapter records]")
	check(not s3.has_progress(), "settings alone do not count as progress")
	var r1: Dictionary = s3.record_chapter(0, 2, 150)
	check(r1.new_stars and r1.unlocked_next and not r1.endless_now, "first clear records stars and unlocks chapter 2")
	check(s3.stars[0] == 2 and s3.best_earned[0] == 150 and s3.unlocked_chapter == 2, "chapter 1 stored: 2 stars, 150 best")
	check(s3.total_stars() == 2 and s3.has_progress(), "totals and has_progress reflect the clear")
	var r2: Dictionary = s3.record_chapter(0, 1, 200)
	check(not r2.new_stars and not r2.unlocked_next, "worse star run is not a new best and un-locks nothing")
	check(s3.stars[0] == 2 and s3.best_earned[0] == 200, "best stars kept, best coins updated when higher")
	var r3: Dictionary = s3.record_chapter(0, 2, 100)
	check(not r3.new_stars and s3.best_earned[0] == 200, "equal stars are not a new best; lower coins don't overwrite")
	var r4: Dictionary = s3.record_chapter(1, 3, 350)
	check(r4.unlocked_next and s3.unlocked_chapter == 3, "chapter 2 clear unlocks chapter 3")
	s3.record_chapter(4, 3, 2010)
	check(s3.unlocked_chapter == 5, "unlock never passes chapter 5")
	check(s3.endless_unlocked and not s3.record_chapter(4, 3, 2200).endless_now, "chapter 5 unlocks endless once")
	check(s3.stars[4] == 3 and s3.best_earned[4] == 2200, "chapter 5 stars/best recorded")
	var loaded = StoreScript.new(sp, pp)
	loaded.load_all()
	check(loaded.stars == s3.stars and loaded.best_earned == s3.best_earned and loaded.unlocked_chapter == 5, "progress survives a reload")
	check(loaded.endless_unlocked, "endless unlock survives a reload")

	print("[endless]")
	check(loaded.record_endless(120) and loaded.endless_best == 120, "first endless score is a new best")
	check(not loaded.record_endless(80) and loaded.endless_best == 120, "lower endless score doesn't replace the best")
	var loaded2 = StoreScript.new(sp, pp)
	loaded2.load_all()
	check(loaded2.endless_best == 120, "endless best survives a reload")

	print("[tutorial + reset]")
	loaded2.tutorial_done = true
	loaded2.tutorial_step = 0
	loaded2.changelog_seen = "2026-12-25-qol"
	loaded2.save_progress()
	var loaded3 = StoreScript.new(sp, pp)
	loaded3.load_all()
	check(loaded3.tutorial_done and loaded3.tutorial_step == 0, "tutorial flag survives a reload")
	check(loaded3.changelog_seen == "2026-12-25-qol", "changelog seen version survives a reload")
	loaded3.tutorial_step = 99
	loaded3.save_progress()
	var loaded4 = StoreScript.new(sp, pp)
	loaded4.load_all()
	check(loaded4.tutorial_step == 4, "tutorial step is clamped to 0..4")
	loaded4.reset_progress()
	check(loaded4.unlocked_chapter == 1 and loaded4.stars == [0, 0, 0, 0, 0] and loaded4.best_earned == [0, 0, 0, 0, 0], "reset clears chapters, stars and bests")
	check(not loaded4.endless_unlocked and loaded4.endless_best == 0, "reset clears endless")
	check(not loaded4.has_progress() and loaded4.total_stars() == 0, "reset leaves no campaign progress")
	check(loaded4.tutorial_done, "reset keeps tutorial seen")
	check(loaded4.tutorial_step == 0, "reset clears any stale in-progress tutorial step")
	check(loaded4.changelog_seen == "", "reset clears What's New seen so the badge returns")
	var loaded5 = StoreScript.new(sp, pp)
	loaded5.load_all()
	check(loaded5.unlocked_chapter == 1 and loaded5.stars == [0, 0, 0, 0, 0] and loaded5.tutorial_done, "reset is persisted")
	check(loaded5.dark_mode and is_equal_approx(loaded5.sfx_volume, 1.0), "reset progress leaves settings untouched")
	check(loaded5.changelog_seen == "", "cleared What's New seen flag is persisted")

	print("[carried shop + tips persist]")
	var s6 = StoreScript.new(sp, pp)
	s6.load_all()
	check(s6.shop.oven_level == 0 and s6.shop.unlocked == ["loaf", "cookie"], "fresh progress has the starter shop")
	s6.record_shop({"oven_level": 2, "mixer_level": 1, "shelf_level": 1, "unlocked": ["loaf", "cookie", "croissant", "muffin"]})
	s6.tips_seen["expansion"] = true
	s6.save_progress()
	var s7 = StoreScript.new(sp, pp)
	s7.load_all()
	check(s7.shop.oven_level == 2 and s7.shop.mixer_level == 1 and s7.shop.shelf_level == 1, "carried shop levels survive a reload")
	check(s7.shop.unlocked == ["loaf", "cookie", "croissant", "muffin"], "carried unlocked recipes survive a reload")
	check(s7.tips_seen.has("expansion"), "seen tips survive a reload")
	var raw := ConfigFile.new()
	raw.load(pp)
	raw.set_value("shop", "oven_level", 99)
	raw.set_value("shop", "shelf_level", -5)
	raw.set_value("meta", "version", 1)
	raw.save(pp)
	var s8 = StoreScript.new(sp, pp)
	s8.load_all()
	check(s8.shop.oven_level == 4 and s8.shop.shelf_level == 0, "hand-edited shop levels are clamped on load")
	s8.reset_progress()
	check(s8.shop.oven_level == 0 and s8.shop.unlocked.size() == 2 and s8.tips_seen.is_empty(), "reset progress clears the carried shop and tips")

	print("[mid-run autosave]")
	var rp := "user://test_run.cfg"
	var s9 = StoreScript.new(sp, pp, rp)
	s9.clear_run()
	check(not s9.has_run() and s9.run_summary().is_empty() and s9.load_run().is_empty(), "no snapshot initially")
	s9.save_run({"mode": "campaign", "chapter_index": 2, "day": 3, "coins": 88, "target": 620})
	check(s9.has_run(), "snapshot file exists after save_run")
	var rs: Dictionary = s9.run_summary()
	check(String(rs.get("mode", "")) == "campaign" and int(rs.get("chapter_index", -1)) == 2 and int(rs.get("day", 0)) == 3 and int(rs.get("coins", 0)) == 88, "run summary reads the saved run")
	var d: Dictionary = s9.load_run()
	check(int(d.get("target", 0)) == 620, "load_run returns every saved key")
	# a leftover tmp from a crash must not corrupt the real snapshot
	var tmp := FileAccess.open(rp + ".tmp", FileAccess.WRITE)
	tmp.store_string("half-written garbage")
	tmp = null
	var s10 = StoreScript.new(sp, pp, rp)
	check(s10.has_run() and int(s10.load_run().get("day", 0)) == 3, "leftover .tmp does not replace the good snapshot")
	s10.save_run({"mode": "endless", "day": 5, "coins": 12})
	check(int(s10.run_summary().get("day", 0)) == 5 and not FileAccess.file_exists(rp + ".tmp"), "a new save replaces the snapshot atomically and removes .tmp")
	s10.clear_run()
	check(not s10.has_run() and not FileAccess.file_exists(rp + ".tmp"), "clear_run removes the snapshot")
	s10.save_run({"mode": "bogus"})
	check(s10.run_summary().is_empty(), "a snapshot with an unknown mode yields an empty summary")
	s10.clear_run()

	for p in [sp, pp, rp, rp + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("RESULT: %s (%d failures)" % ["OK" if failures == 0 else "FAILED", failures])
	quit(1 if failures > 0 else 0)
