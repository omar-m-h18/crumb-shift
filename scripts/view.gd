extends Node2D
## Crumb Shift - all visuals are drawn in code (flat pastel vector style).
## No sprites, no characters, no creatures: just machines, bread, orders and coins.
## Theme-aware (light / dark), draws every screen: menu, chapters, settings, help,
## game HUD, pause, results and the first-run tutorial card.

const W := 1152.0
const H := 648.0
const ON_ACCENT := Color("FFFDF8")
const DARK_ON_ACCENT := Color("231F1B")  # text on sage/coral fills (AA contrast in both themes)
const LOCK_SHADE := Color("8B7A68")
const ChangelogScript := preload("res://scripts/changelog.gd")

const TOP_RECT := Rect2(16, 12, 1120, 56)
const TICKETS_RECT := Rect2(20, 84, 272, 548)
const MIXER_RECT := Rect2(308, 84, 240, 172)
const TRAY_RECT := Rect2(560, 84, 232, 172)
const OVEN_RECT := Rect2(308, 268, 484, 196)
const RECIPE_ROW_X := 308.0
const RECIPE_ROW_Y := 476.0
const RECIPE_ROW_W := 484.0
const RECIPE_ROW_H := 156.0
const SHELF_RECT := Rect2(808, 84, 328, 258)
const SHOP_RECT := Rect2(808, 354, 328, 278)
const BACK_BTN := Rect2(W - 16 - 116, 16, 116, 36)
const COACH_RECT := Rect2(28, 534, 256, 90)

# ---- theme (set by apply_theme) ----
var dark := false
var reduce_motion := false
var bg: Color
var card: Color
var card_alt: Color
var card_deep: Color
var ink: Color
var muted: Color
var coral: Color
var coral_dark: Color
var gold: Color
var gold_dark: Color
var sage: Color
var sage_dark: Color
var line: Color
var bar_bg: Color
var empty_slot: Color
var slot_mix: Color
var slot_bar_bg: Color
var ready_bg: Color
var gold_soft: Color
var row_ok: Color
var fad_pill: Color
var fad_circle: Color
var dim: Color
var shadow_col: Color
var knob: Color
var plate: Color
var soft_circle: Color
var toggle_off: Color

var game
var store
var screen := "menu"  # menu | chapters | settings | help | game | pause | result
var hover_pos := Vector2(-1, -1)
var regions: Array[Dictionary] = []
var popups: Array[Dictionary] = []
var banner: Dictionary = {}
var toast_msg := ""
var toast_t := 999.0
var time := 0.0
var speed_idx := 0
var tutorial: Dictionary = {}
var result_info: Dictionary = {}
var settings_armed_reset := false
var focus_id := ""
var nav_ids: Array[String] = []
var run_summary: Dictionary = {}
var confirm_info: Dictionary = {}
var tip: Dictionary = {}
var _font: Font
var static_pass := false  # cached game chrome layer behind the live HUD
var _sb_cache: Dictionary = {}
var _tl_cache: Dictionary = {}
var _wrap_cache: Dictionary = {}
var _advice: Dictionary = {}
var _next_recipe := -1
var _next_upgrade := ""
var whats_new_filter := "All"
var whats_new_page := 0
var _vrng := RandomNumberGenerator.new()


func _ready() -> void:
	_font = ThemeDB.fallback_font
	_vrng.randomize()
	if static_pass:
		set_process(false)
	apply_theme(false, false)


func apply_theme(p_dark: bool, p_reduce_motion: bool) -> void:
	dark = p_dark
	reduce_motion = p_reduce_motion
	if dark:
		bg = Color("1F1A17")
		card = Color("2B2521")
		card_alt = Color("352E28")
		card_deep = Color("40372F")
		ink = Color("F4EADB")
		muted = Color("BBAE9C")
		coral = Color("F08461")
		coral_dark = Color("F29B7B")
		gold = Color("E9B33F")
		gold_dark = Color("F0C566")
		sage = Color("7FB392")
		sage_dark = Color("9AD0A8")
		line = Color("51463B")
		bar_bg = Color("423A33")
		empty_slot = Color("322B26")
		slot_mix = Color("3A332C")
		slot_bar_bg = Color("4A4038")
		ready_bg = Color("44391F")
		gold_soft = Color("42381F")
		row_ok = Color("26352C")
		fad_pill = Color("3A332C")
		fad_circle = Color("47403A")
		dim = Color(0, 0, 0, 0.62)
		shadow_col = Color(0, 0, 0, 0.38)
		knob = Color("F5EDE0")
		plate = Color("352E28")
		soft_circle = Color("2A2420")
		toggle_off = Color("594D41")
	else:
		bg = Color("FBF0DF")
		card = Color("FFFDF8")
		card_alt = Color("F5EBDD")
		card_deep = Color("EFE3D2")
		ink = Color("3E3229")
		muted = Color("786654")
		coral = Color("EF7D5A")
		coral_dark = Color("A8442C")
		gold = Color("E9B33F")
		gold_dark = Color("83601F")
		sage = Color("8FBF9F")
		sage_dark = Color("4F8062")
		line = Color("EADBC8")
		bar_bg = Color("F0E4D3")
		empty_slot = Color("F7EEE1")
		slot_mix = Color("F1E4D0")
		slot_bar_bg = Color("E5D3BA")
		ready_bg = Color("FFF4DA")
		gold_soft = Color("FFF1CC")
		row_ok = Color("EDF6EF")
		fad_pill = Color("EDE3D6")
		fad_circle = Color("FAF5EC")
		dim = Color(0.22, 0.17, 0.12, 0.55)
		shadow_col = Color(0.24, 0.19, 0.14, 0.13)
		knob = Color("FFFDF8")
		plate = Color("FFFDF8")
		soft_circle = Color(0.95, 0.89, 0.79, 0.5)
		toggle_off = Color("E0D0BA")
	_sb_cache.clear()


func reset_fx() -> void:
	popups.clear()
	banner = {}
	toast_msg = ""
	toast_t = 999.0
	regions.clear()
	nav_ids.clear()
	tip = {}


func _process(delta: float) -> void:
	time += delta
	toast_t += delta
	if not tip.is_empty():
		tip.t += delta
		if tip.t >= tip.life:
			tip = {}
	if not banner.is_empty():
		banner.t += delta
		if banner.t >= banner.life:
			banner = {}
	var i := popups.size() - 1
	while i >= 0:
		popups[i].t += delta
		if popups[i].t >= popups[i].life:
			popups.remove_at(i)
		i -= 1


func toast(msg: String) -> void:
	toast_msg = msg
	toast_t = 0.0


## True while a timed visual effect still needs repaints on otherwise static screens.
func has_transient_fx() -> bool:
	if not banner.is_empty() or not tip.is_empty() or not popups.is_empty():
		return true
	return toast_msg != "" and toast_t < 2.45


func on_event(ev: Dictionary) -> void:
	var kind: String = ev.type
	match kind:
		"sale":
			popups.append({
				"text": "+%d" % int(ev.payout),
				"pos": Vector2(90 + _vrng.randf_range(-12, 26), 64),
				"color": gold_dark,
				"size": 20,
				"t": 0.0,
				"life": 1.0,
			})
		"ticket_expired":
			var exp_name := _recipe_name(ev.recipe)
			var lost := int(ev.get("rep_lost", 1))
			if lost > 0:
				toast("%s order expired — lost %d reputation" % [exp_name, lost])
			else:
				toast("%s order expired" % exp_name)
		"wasted":
			popups.append({
				"text": "Stale!",
				"pos": Vector2(1030, 356),
				"color": coral_dark,
				"size": 15,
				"t": 0.0,
				"life": 1.0,
			})
		"new_day":
			if int(ev.day) > 1:
				banner = {
					"title": "DAY %d" % int(ev.day),
					"sub": DAY_SUBS[int(ev.day) % DAY_SUBS.size()],
					"t": 0.0,
					"life": 2.2,
				}
		"trend_shift":
			toast("Trend shift — HOT: %s" % _recipe_name(ev.craving))
		"unlock":
			toast("Unlocked %s! Click its card to bake.%s" % [_recipe_name(ev.recipe), _goal_scale_note()])
		"upgrade":
			match String(ev.kind):
				"oven":
					toast("Oven expanded — one more baking slot%s" % _goal_scale_note())
				"mixer":
					toast("Mixer upgraded — mixing is faster%s" % _goal_scale_note())
				"shelf":
					toast("Shelf expanded — two more display slots%s" % _goal_scale_note())


func _goal_scale_note() -> String:
	if game != null and game.mode == "campaign":
		return " · goal scale ×%.2f" % game.goal_scale()
	return ""


const DAY_SUBS := [
	"Orders are picking up.",
	"Tastes are shifting. Watch the trend bar.",
	"The ovens are humming.",
	"Fresh demand incoming.",
]


func _recipe_name(id: String) -> String:
	var i: int = game.recipe_index(id)
	return String(game.RECIPES[i].name) if i >= 0 else id


func region_at(pos: Vector2) -> Variant:
	for i in range(regions.size() - 1, -1, -1):
		if regions[i].rect.has_point(pos):
			return regions[i]
	return null


func _rid(action: String, arg = null) -> String:
	return action if arg == null else "%s:%s" % [action, arg]


func region_by_id(id: String) -> Variant:
	if id == "":
		return null
	for i in range(regions.size() - 1, -1, -1):
		if String(regions[i].get("id", "")) == id:
			return regions[i]
	return null


func recipe_card_rect(i: int) -> Rect2:
	var gap := 8.0
	var cw := (RECIPE_ROW_W - gap * 4.0) / 5.0
	return Rect2(RECIPE_ROW_X + i * (cw + gap), RECIPE_ROW_Y, cw, RECIPE_ROW_H)


# ---- drawing helpers ------------------------------------------------------

func _make_sb(bgc: Color, radius: int, shadow: int = 0, border: int = 0, border_col: Color = Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bgc
	sb.set_corner_radius_all(radius)
	sb.anti_aliasing = true
	if shadow > 0:
		sb.shadow_color = shadow_col
		sb.shadow_size = shadow
		sb.shadow_offset = Vector2(0, 3)
	if border > 0:
		sb.set_border_width_all(border)
		sb.border_color = border_col
	return sb


func _sb(bgc: Color, radius: int, shadow: int = 0, border: int = 0, border_col: Color = Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var key := "%s|%d|%d|%d|%s" % [bgc.to_html(), radius, shadow, border, border_col.to_html()]
	if not _sb_cache.has(key):
		_sb_cache[key] = _make_sb(bgc, radius, shadow, border, border_col)
	return _sb_cache[key]


func _panel(rect: Rect2, bgc: Color = Color(0, 0, 0, 0), radius: int = 16, shadow: int = 6) -> void:
	var c := card if bgc.a == 0.0 else bgc
	draw_style_box(_sb(c, radius, shadow), rect)
	if dark and bgc.a == 0.0:
		# Hairline edge so card panels stay readable against the dark backdrop.
		_outline(rect.grow(-0.5), Color(line, 0.55), radius, 1)


func _outline(rect: Rect2, color: Color, radius: int, width: int = 2) -> void:
	draw_style_box(_sb(Color(0, 0, 0, 0), radius, 0, width, color), rect)


## Recipe-tinted background that respects the active theme.
func _tint(c: Color, amt: float) -> Color:
	if dark:
		return card.lerp(c, clampf(amt * 0.5, 0.0, 0.5))
	return c.lightened(amt)


## Cache shaped text lines. Re-shaping every label every frame was the biggest
## cost in the live HUD redraw; TextLine caches shaping and glyph layout.
func _tl(text: String, size: int) -> TextLine:
	var key := "%d|%s" % [size, text]
	var tl: TextLine = _tl_cache.get(key)
	if tl == null:
		if _tl_cache.size() > 3000:
			_tl_cache.clear()
		tl = TextLine.new()
		tl.add_string(text, _font, size)
		_tl_cache[key] = tl
	return tl


func _tw(text: String, size: int) -> float:
	return _tl(text, size).get_line_width()


func _text(x: float, baseline_y: float, text: String, size: int = 14, color: Color = Color(0, 0, 0, 0)) -> void:
	var tl := _tl(text, size)
	tl.draw(get_canvas_item(), Vector2(x, baseline_y - tl.get_line_ascent()), ink if color.a == 0.0 else color)


func _text_c(cx: float, baseline_y: float, text: String, size: int = 14, color: Color = Color(0, 0, 0, 0)) -> void:
	var tl := _tl(text, size)
	tl.draw(get_canvas_item(), Vector2(cx - tl.get_line_width() * 0.5, baseline_y - tl.get_line_ascent()), ink if color.a == 0.0 else color)


func _text_r(right_x: float, baseline_y: float, text: String, size: int = 14, color: Color = Color(0, 0, 0, 0)) -> void:
	var tl := _tl(text, size)
	tl.draw(get_canvas_item(), Vector2(right_x - tl.get_line_width(), baseline_y - tl.get_line_ascent()), ink if color.a == 0.0 else color)


func _bar(rect: Rect2, frac: float, fill: Color, bgc: Color) -> void:
	var r := int(rect.size.y * 0.5)
	draw_style_box(_make_sb(bgc, r), rect)
	var f := clampf(frac, 0.0, 1.0)
	if f > 0.004:
		var w := clampf(rect.size.x * f, rect.size.y, rect.size.x)
		draw_style_box(_make_sb(fill, r), Rect2(rect.position, Vector2(w, rect.size.y)))


func _hovered(rect: Rect2) -> bool:
	return rect.has_point(hover_pos)


func _wrap(text: String, size: int, max_w: float) -> Array:
	var key := "%d|%.1f|%s" % [size, max_w, text]
	var hit = _wrap_cache.get(key)
	if hit != null:
		return hit
	var lines: Array = []
	var cur := ""
	for word in text.split(" "):
		var trial: String = word if cur == "" else cur + " " + word
		if _tw(trial, size) <= max_w or cur == "":
			cur = trial
		else:
			lines.append(cur)
			cur = word
	if cur != "":
		lines.append(cur)
	if _wrap_cache.size() > 400:
		_wrap_cache.clear()
	_wrap_cache[key] = lines
	return lines


func _button(r: Rect2, label: String, primary: bool, action: String, arg = null, size: int = 14, sub: String = "") -> void:
	var rad := int(min(22.0, r.size.y * 0.5))
	var bgc := sage if primary else card
	var fg := DARK_ON_ACCENT if primary else ink
	if not primary and _hovered(r):
		bgc = card_alt
	draw_style_box(_sb(bgc, rad, 4), r)
	if _hovered(r):
		_outline(r, sage_dark if primary else coral, rad, 2)
	var ty := r.get_center().y + float(size) * 0.36
	if sub != "":
		ty -= 8.0
	_text_c(r.get_center().x, ty, label, size, fg)
	if sub != "":
		var sub_col := Color(DARK_ON_ACCENT, 0.78) if primary else muted
		_text_c(r.get_center().x, r.get_center().y + 16.0, sub, 10, sub_col)
	regions.append({"action": action, "arg": arg, "rect": r, "id": _rid(action, arg)})


func _toggle(r: Rect2, on: bool) -> void:
	var rad := int(r.size.y * 0.5)
	draw_style_box(_sb(sage if on else toggle_off, rad), r)
	var kr := r.size.y * 0.5 - 3.0
	var kx := r.end.x - kr - 3.0 if on else r.position.x + kr + 3.0
	draw_circle(Vector2(kx, r.get_center().y), kr, knob)


func _star(c: Vector2, r: float, fill: Color, outline: Color, outline_w: float = 0.0) -> void:
	var pts := PackedVector2Array()
	for i in range(10):
		var ang := -PI * 0.5 + float(i) * PI / 5.0
		var rad := r if i % 2 == 0 else r * 0.45
		pts.append(c + Vector2(cos(ang), sin(ang)) * rad)
	draw_colored_polygon(pts, fill)
	if outline_w > 0.0:
		var loop := pts.duplicate()
		loop.append(pts[0])
		draw_polyline(loop, outline, outline_w, true)


func _back_button() -> void:
	var r := BACK_BTN
	draw_style_box(_sb(card, 12, 4), r)
	if _hovered(r):
		_outline(r, coral, 12, 2)
	_text_c(r.get_center().x, r.get_center().y + 4, "← Back", 12, ink)
	regions.append({"action": "back", "rect": r, "id": "back"})


# ---- main draw ------------------------------------------------------------

func _draw_backdrop() -> void:
	draw_rect(Rect2(0, 0, W, H), bg)
	draw_circle(Vector2(1100, 640), 190, soft_circle)
	draw_circle(Vector2(20, 20), 130, Color(soft_circle, soft_circle.a * 0.8))


func _draw() -> void:
	if static_pass:
		_draw_backdrop()
		_draw_game()
		return
	regions.clear()
	nav_ids.clear()
	if game == null:
		return
	if screen in ["menu", "chapters", "settings", "help", "whats_new"]:
		_draw_backdrop()
		match screen:
			"menu":
				_draw_menu()
			"chapters":
				_draw_chapters()
			"settings":
				_draw_settings()
			"help":
				_draw_help()
			"whats_new":
				_draw_changelog()
	else:
		# The static HUD layer sits behind this view and already holds the backdrop,
		# panel frames, static labels and card bases. Draw only live values here.
		_advice = game.advice()
		_refresh_next_cues()
		_draw_game()
		if screen == "confirm":
			_draw_confirm()
		elif screen == "pause":
			_draw_pause()
		elif screen == "result":
			_draw_result()
		if screen == "game":
			_draw_tutorial()
			_draw_tip()
	_draw_toast()
	for r in regions:
		nav_ids.append(String(r.get("id", "")))
	_draw_focus()


## Strong double ring on the keyboard-focused region (distinct from the thin hover outline).
func _draw_focus() -> void:
	if focus_id == "":
		return
	var reg = region_by_id(focus_id)
	if reg == null:
		return
	var r: Rect2 = reg.rect
	var rad := int(min(22.0, r.size.y * 0.5 + 3.0))
	var col := coral_dark if not dark else gold_dark
	draw_style_box(_make_sb(Color(col, 0.28), rad, 0, 0), r.grow(5.0))
	draw_style_box(_make_sb(Color(0, 0, 0, 0), rad, 0, 3, col), r.grow(2.5))


func _toast_y() -> float:
	if screen in ["game", "pause", "result"]:
		return 84.0
	return 20.0


func _draw_toast() -> void:
	if toast_t > 2.4 or toast_msg == "":
		return
	if screen in ["menu", "chapters", "settings", "help", "whats_new"] and toast_t > 2.0:
		return
	var a := 1.0
	if toast_t > 1.9:
		a = clampf((2.4 - toast_t) / 0.5, 0.0, 1.0)
	var w := _tw(toast_msg, 13) + 36.0
	var ty := _toast_y()
	var r := Rect2(W * 0.5 - w * 0.5, ty, w, 34.0)
	draw_style_box(_make_sb(Color(ink, 0.94 * a), 17, 6), r)
	_text_c(W * 0.5, ty + 22.0, toast_msg, 13, Color(card if dark else ON_ACCENT, a))


# ============================================================================
# MENU
# ============================================================================

func _menu_primary() -> Dictionary:
	var rs: Dictionary = run_summary
	if store == null:
		return {"label": "Play", "sub": ""}
	if not rs.is_empty():
		if String(rs.get("mode", "")) == "endless":
			return {"label": "Continue", "sub": "Endless — Day %d · %d coins" % [int(rs.get("day", 1)), int(rs.get("coins", 0))]}
		var ci := clampi(int(rs.get("chapter_index", 0)), 0, game.CHAPTERS.size() - 1)
		return {"label": "Continue", "sub": "Chapter %d · %s — Day %d, %d coins" % [ci + 1, String(game.CHAPTERS[ci].name), int(rs.get("day", 1)), int(rs.get("coins", 0))]}
	var ch := clampi(store.unlocked_chapter - 1, 0, game.CHAPTERS.size() - 1)
	if store.has_progress():
		return {
			"label": "Play Chapter %d" % (ch + 1),
			"sub": "%s — %d coins in %d days" % [String(game.CHAPTERS[ch].name), game.preview_target_for(ch, store.shop), int(game.CHAPTERS[ch].days)],
		}
	var sub := "Chapter 1 — %s" % String(game.CHAPTERS[0].name)
	if not store.tutorial_done:
		sub += " · guided tutorial"
	return {"label": "Play", "sub": sub}


func _menu_row(r: Rect2, label: String, meta: String, action: String, badge: String = "") -> void:
	draw_style_box(_sb(card_alt, 14), r)
	if _hovered(r):
		_outline(r, coral, 14, 2)
	_text(r.position.x + 22.0, r.get_center().y + 5.0, label, 14, ink)
	if badge != "":
		var bw := _tw(badge, 8) + 16.0
		var br := Rect2(r.end.x - 22.0 - bw, r.get_center().y - 10.0, bw, 20.0)
		draw_style_box(_sb(coral, 10), br)
		_text_c(br.get_center().x, br.get_center().y + 3.5, badge, 8, DARK_ON_ACCENT)
	elif meta != "":
		_text_r(r.end.x - 22.0, r.get_center().y + 5.0, meta, 11, muted)
	regions.append({"action": action, "rect": r, "id": action})


func _draw_menu() -> void:
	var has_progress: bool = store != null and store.has_progress()
	var stars: int = store.total_stars() if store != null else 0
	var cleared: int = clampi(store.unlocked_chapter - 1, 0, game.CHAPTERS.size()) if store != null else 0

	# ---- left: brand, pitch and shop status
	var lx := 104.0
	var plate_r := Rect2(lx, 92.0, 92.0, 92.0)
	_panel(plate_r, plate, 28, 10)
	_outline(plate_r, line, 28, 2)
	_icon(2, Vector2(plate_r.get_center().x, plate_r.get_center().y - 2.0), 31)
	_text(lx, 240.0, "CRUMB SHIFT", 40, ink)
	_text(lx + 2.0, 266.0, "A little bakery against shifting tastes.", 13, muted)

	var pitch := Rect2(lx, 294.0, 452.0, 140.0)
	_panel(pitch, card, 18, 5)
	_text(pitch.position.x + 22.0, pitch.position.y + 30.0, "THE TWIST", 9, muted)
	var twist_rows := [
		[coral, "A HOT flavour pays ×1.6 and is ordered most"],
		[gold, "Tastes shift mid-day — the FADING one pays ×0.8"],
		[sage, "Expand the shop and hit the coin goal before time runs out"],
	]
	var ry := pitch.position.y + 58.0
	for row in twist_rows:
		draw_circle(Vector2(pitch.position.x + 29.0, ry - 4.0), 4.0, row[0])
		_text(pitch.position.x + 44.0, ry, String(row[1]), 12, ink)
		ry += 26.0

	var stat := Rect2(lx, 450.0, 452.0, 124.0)
	_panel(stat, card, 18, 5)
	_text(stat.position.x + 22.0, stat.position.y + 28.0, "YOUR SHOP", 9, muted)
	_text(stat.position.x + 22.0, stat.position.y + 54.0, "★ %d / 15   ·   %d / 5 chapters cleared" % [stars, cleared], 14, gold_dark if stars > 0 else ink)
	if store != null:
		var sm: Dictionary = game.shop_summary(store.shop)
		var shop_line := "Ovens %d  ·  Shelf %d  ·  Mixer ×%.1f  ·  Recipes %d/%d" % [
			int(sm.oven_slots), int(sm.shelf_slots), float(sm.mixer_speed), int(sm.recipes), game.RECIPES.size(),
		]
		_text(stat.position.x + 22.0, stat.position.y + 77.0, shop_line, 10, muted)
	var status := "New shop — Play starts the guided tutorial"
	if store != null and store.tutorial_done:
		status = "New shop — pick Play to open chapter 1"
	if not run_summary.is_empty():
		if String(run_summary.get("mode", "")) == "endless":
			status = "Saved run · Endless, Day %d, %d coins" % [int(run_summary.get("day", 1)), int(run_summary.get("coins", 0))]
		else:
			status = "Saved run · Chapter %d, Day %d, %d coins" % [clampi(int(run_summary.get("chapter_index", 0)), 0, 4) + 1, int(run_summary.get("day", 1)), int(run_summary.get("coins", 0))]
	elif has_progress:
		status = "No run in progress — pick Play to continue the campaign"
	if store != null and store.endless_unlocked:
		status += "  ·  Endless best %d" % store.endless_best
	_text(stat.position.x + 22.0, stat.position.y + 99.0, status, 10, muted)

	# ---- right: actions (same focus order as before: continue first)
	var p := Rect2(596.0, 96.0, 452.0, 454.0)
	_panel(p, card, 24, 12)
	var bx := p.position.x + 36.0
	var bw := p.size.x - 72.0
	var by := p.position.y + 24.0
	var prim := _menu_primary()
	_button(Rect2(bx, by, bw, 58.0), String(prim.label), true, "continue", null, 16, String(prim.sub))
	by += 58.0 + 12.0
	var theme_txt := "Dark" if (store != null and store.dark_mode) else "Light"
	var unseen: bool = store != null and store.changelog_seen != ChangelogScript.latest_id()
	var endless_meta := "Locked · finish Chapter 5"
	if store != null and store.endless_unlocked:
		endless_meta = "Best %d coins" % store.endless_best
	var rows_meta := [
		["Chapters", "%d / 5 cleared" % cleared, "chapters", ""],
		["Endless Mode", endless_meta, "endless", ""],
		["What's New", "" if unseen else "Update %s" % ChangelogScript.latest_version(), "whats_new", "NEW" if unseen else ""],
		["Settings", theme_txt + " theme · sound", "settings", ""],
		["How to play", "Rules & keys", "help", ""],
		["Quit", "", "quit", ""],
	]
	for mr in rows_meta:
		_menu_row(Rect2(bx, by, bw, 46.0), String(mr[0]), String(mr[1]), String(mr[2]), String(mr[3]))
		by += 46.0 + 8.0
	_text_c(p.get_center().x, p.end.y - 18.0, "↑ ↓ / Tab  ·  Enter select  ·  T dark  ·  M mute", 10, muted)

	# quick sound + dark switches (drawn last so Continue stays the first keyboard control)
	if store != null:
		var snd := Rect2(W - 356.0, 28.0, 154.0, 38.0)
		draw_style_box(_sb(card_alt, 14), snd)
		if _hovered(snd):
			_outline(snd, coral, 14, 2)
		var on: bool = store.sfx_volume > 0.0
		_text(snd.position.x + 16.0, snd.position.y + 24.0, ("Sound %d%%" % int(round(store.sfx_volume * 100.0))) if on else "Sound muted", 12, ink)
		_toggle(Rect2(snd.end.x - 54.0, snd.position.y + 9.0, 40.0, 20.0), on)
		regions.append({"action": "toggle_mute", "rect": snd, "id": "toggle_mute"})
		var tr := Rect2(W - 192.0, 28.0, 154.0, 38.0)
		draw_style_box(_sb(card_alt, 14), tr)
		if _hovered(tr):
			_outline(tr, coral, 14, 2)
		_text(tr.position.x + 16.0, tr.position.y + 24.0, "Dark mode", 12, ink)
		_toggle(Rect2(tr.end.x - 54.0, tr.position.y + 9.0, 40.0, 20.0), store.dark_mode)
		regions.append({"action": "toggle", "arg": "dark_mode", "rect": tr, "id": "toggle:dark_mode"})


# ============================================================================
# WHAT'S NEW (CHANGELOG)
# ============================================================================

func _changelog_pages(filter: String, max_w: float) -> Array:
	var pages: Array = []
	var cur: Array = []
	var y := 0.0
	var page_h := 330.0
	var text_w := max_w - 96.0
	for entry in ChangelogScript.ENTRIES:
		var matched: Array = []
		for it in entry["items"]:
			if filter == "All" or String(it["cat"]) == filter:
				matched.append(it)
		if matched.is_empty():
			continue
		var header := {
			"kind": "header",
			"title": String(entry["title"]),
			"version": String(entry["version"]),
			"date": String(entry["date"]),
			"h": 48.0,
		}
		var items: Array = []
		for it in matched:
			var lines: Array = _wrap(String(it["text"]), 11, text_w)
			items.append({
				"kind": "item",
				"cat": String(it["cat"]),
				"lines": lines,
				"h": 10.0 + float(maxi(1, lines.size())) * 16.0,
			})
		var need_first := 48.0 + (float(items[0]["h"]) if not items.is_empty() else 0.0)
		if not cur.is_empty() and y + need_first > page_h:
			pages.append(cur)
			cur = []
			y = 0.0
		cur.append(header)
		y += 48.0
		for item in items:
			if y + float(item["h"]) > page_h and not cur.is_empty():
				pages.append(cur)
				cur = []
				y = 0.0
				cur.append(header)
				y = 48.0
			cur.append(item)
			y += float(item["h"])
	if not cur.is_empty():
		pages.append(cur)
	return pages


func _changelog_nav(r: Rect2, label: String, enabled: bool, action: String, arg: int) -> void:
	if enabled:
		_button(r, label, false, action, arg, 11)
	else:
		draw_style_box(_sb(card_deep, 16), r)
		_text_c(r.get_center().x, r.get_center().y + 4.0, label, 11, muted)


func _draw_changelog() -> void:
	_back_button()
	var p := Rect2(W * 0.5 - 410.0, 62.0, 820.0, 548.0)
	_panel(p, card, 20, 10)
	_text(p.position.x + 30, p.position.y + 48, "WHAT'S NEW", 26, ink)
	_text(p.position.x + 30, p.position.y + 70, "Every update in one place — filter by what changed, newest first.", 11, muted)
	_text_r(p.end.x - 30, p.position.y + 48, "Update %s" % ChangelogScript.latest_version(), 12, coral_dark)

	# category filter buttons
	var selected := whats_new_filter
	if not (selected in ChangelogScript.FILTERS):
		selected = "All"
	var fy := p.position.y + 86.0
	var fx := p.position.x + 30.0
	for f in ChangelogScript.FILTERS:
		var label := String(f)
		var cw := maxf(56.0, _tw(label, 12) + 26.0)
		var r := Rect2(fx, fy, cw, 30.0)
		var active := selected == label
		draw_style_box(_sb(sage if active else card_alt, 15), r)
		if active:
			_text_c(r.get_center().x, r.get_center().y + 4.0, label, 12, DARK_ON_ACCENT)
		else:
			if _hovered(r):
				_outline(r, coral, 15, 2)
			_text_c(r.get_center().x, r.get_center().y + 4.0, label, 12, ink)
		regions.append({"action": "whats_new_filter", "arg": label, "rect": r, "id": "filter:" + label})
		fx += cw + 8.0

	# paged entries inside a muted inset panel
	var cp := Rect2(p.position.x + 22.0, p.position.y + 128.0, p.size.x - 44.0, 358.0)
	_panel(cp, card_alt, 16, 4)
	var pages := _changelog_pages(selected, cp.size.x - 32.0)
	if pages.is_empty():
		whats_new_page = 0
		_text_c(cp.get_center().x, cp.position.y + 64.0, "No entries in this category yet.", 13, muted)
	else:
		whats_new_page = clampi(whats_new_page, 0, pages.size() - 1)
		var cy := cp.position.y + 16.0
		for row in pages[whats_new_page]:
			if String(row["kind"]) == "header":
				_text(cp.position.x + 24.0, cy + 16.0, String(row["title"]), 16, ink)
				_text_r(cp.end.x - 24.0, cy + 16.0, String(row["date"]), 10, muted)
				_text(cp.position.x + 24.0, cy + 34.0, "Update %s" % String(row["version"]), 10, coral_dark)
				cy += 48.0
			else:
				var cat := String(row["cat"])
				var tag_w := maxf(58.0, _tw(cat, 9) + 14.0)
				var tr := Rect2(cp.position.x + 24.0, cy + 1.0, tag_w, 18.0)
				draw_style_box(_sb(card_deep, 8), tr)
				var tag_col := muted
				match cat:
					"QoL":
						tag_col = sage_dark
					"UI":
						tag_col = coral_dark
					"Performance":
						tag_col = gold_dark
				_text_c(tr.get_center().x, tr.get_center().y + 3.5, cat, 9, tag_col)
				var tx := cp.position.x + 24.0 + tag_w + 12.0
				var ly := cy + 14.0
				for line in row["lines"]:
					_text(tx, ly, String(line), 11, ink)
					ly += 16.0
				cy += float(row["h"])

	# pager
	var nav_y := p.end.y - 46.0
	var has_prev := not pages.is_empty() and whats_new_page > 0
	var has_next := not pages.is_empty() and whats_new_page < pages.size() - 1
	_changelog_nav(Rect2(p.position.x + 30.0, nav_y, 116.0, 32.0), "← Newer", has_prev, "whats_new_page", -1)
	_changelog_nav(Rect2(p.end.x - 146.0, nav_y, 116.0, 32.0), "Older →", has_next, "whats_new_page", 1)
	if pages.is_empty():
		_text_c(p.get_center().x, nav_y + 21.0, "No entries", 10, muted)
	else:
		_text_c(p.get_center().x, nav_y + 21.0, "Page %d of %d" % [whats_new_page + 1, pages.size()], 10, muted)


# ============================================================================
# CHAPTER SELECT
# ============================================================================

func _chapter_card_rect(i: int) -> Rect2:
	return Rect2(42.0 + i * 216.0, 82.0, 204.0, 408.0)


func _endless_rect() -> Rect2:
	return Rect2(42.0, 504.0, 1068.0, 100.0)


func _draw_chapters() -> void:
	_text(42, 46, "CHAPTERS", 24, ink)
	_text(42, 66, "Your shop carries over — goals and orders scale with it. Earn stars by finishing with reputation to spare.", 11, muted)
	_back_button()
	var rs: Dictionary = run_summary
	for i in range(game.CHAPTERS.size()):
		var ch: Dictionary = game.CHAPTERS[i]
		var r := _chapter_card_rect(i)
		var unlocked: bool = i < store.unlocked_chapter
		var stars_earned: int = int(store.stars[i])
		var best: int = int(store.best_earned[i])
		var is_hot_spot: bool = store.unlocked_chapter == i + 1 and store.has_progress()
		var preview_target: int = int(ch.target)
		var goal_scale := 1.0
		if store != null:
			preview_target = game.preview_target_for(i, store.shop)
			goal_scale = game.goal_scale_for(store.shop)
		_panel(r, card if unlocked else card_alt, 16, 5)
		if unlocked and _hovered(r):
			_outline(r, coral, 16, 2)
		_text(r.position.x + 14, r.position.y + 24, "CHAPTER %d" % (i + 1), 9, muted)
		if not unlocked:
			_lock(Vector2(r.end.x - 24, r.position.y + 22), 12.0, muted)
		elif is_hot_spot:
			draw_style_box(_sb(gold_soft, 8), Rect2(r.end.x - 62, r.position.y + 10, 48, 18))
			_text_c(r.end.x - 38, r.position.y + 23, "NEXT", 8, gold_dark)
		_text(r.position.x + 14, r.position.y + 50, String(ch.name), 16, ink if unlocked else muted)
		# blurb
		var ly := r.position.y + 72.0
		for line in _wrap(String(ch.blurb), 11, r.size.x - 28.0):
			_text(r.position.x + 14, ly, String(line), 11, muted)
			ly += 15.0
		# goal block (previewed with the shop you carry in)
		var gy := r.position.y + 168.0
		draw_style_box(_sb(card_deep if unlocked else card_deep, 12), Rect2(r.position.x + 12, gy - 14, r.size.x - 24, 96))
		_text(r.position.x + 24, gy + 8, "GOAL", 9, muted)
		_text(r.position.x + 24, gy + 32, "%d coins" % preview_target, 18, ink if unlocked else muted)
		_text(r.position.x + 24, gy + 54, "within %d days" % int(ch.days), 11, muted)
		_text(r.position.x + 24, gy + 70, "base %d coins · carried shop goal ×%.2f" % [int(ch.target), goal_scale], 9, muted)
		# stars
		for s in range(3):
			var sc := Vector2(r.position.x + 44.0 + s * 42.0, r.position.y + 300.0)
			if s < stars_earned:
				_star(sc, 15.0, gold, gold_dark, 2.0)
			else:
				_star(sc, 15.0, card_deep, line, 2.0)
		if stars_earned == 0:
			_text_c(r.get_center().x, r.position.y + 334.0, "no stars yet" if unlocked else "clear chapter %d first" % i, 10, muted)
		else:
			_text_c(r.get_center().x, r.position.y + 334.0, "best: %d coins" % best, 10, muted)
		# action pill
		var pr := Rect2(r.position.x + 14, r.end.y - 50, r.size.x - 28, 36)
		if unlocked:
			var resume_this: bool = not rs.is_empty() and String(rs.get("mode", "")) == "campaign" and int(rs.get("chapter_index", -1)) == i
			_button(pr, "Resume" if resume_this else "Play", true, "start_chapter", i, 13)
		else:
			draw_style_box(_sb(card_deep, 18), pr)
			_text_c(pr.get_center().x, pr.get_center().y + 4, "Locked", 12, muted)

	# endless strip
	var e := _endless_rect()
	var e_open: bool = store.endless_unlocked
	_panel(e, card if e_open else card_alt, 16, 5)
	_text(e.position.x + 20, e.position.y + 26, "ENDLESS MODE", 9, muted)
	_text(e.position.x + 20, e.position.y + 52, "No goal — a fresh starter stall every run. Chase the shifting trends for a high score.", 15, ink if e_open else muted)
	if e_open:
		_text(e.position.x + 20, e.position.y + 74, "Best run: %d coins earned  ·  your campaign shop is not used here" % store.endless_best, 11, muted)
		var b := Rect2(e.end.x - 132, e.position.y + 30, 112, 40)
		var resume_endless: bool = not rs.is_empty() and String(rs.get("mode", "")) == "endless"
		_button(b, "Resume" if resume_endless else "Play", true, "endless", null, 13)
	else:
		_text(e.position.x + 20, e.position.y + 74, "Finish Chapter 5 to unlock.", 11, muted)
		_lock(Vector2(e.end.x - 44, e.position.y + 50), 16.0, muted)


# ============================================================================
# SETTINGS
# ============================================================================

func _settings_panel() -> Rect2:
	return Rect2(W * 0.5 - 330.0, 58.0, 660.0, 562.0)


func _draw_settings() -> void:
	_back_button()
	var p := _settings_panel()
	_panel(p, card, 20, 10)
	_text(p.position.x + 34, p.position.y + 46, "SETTINGS", 26, ink)
	_text(p.position.x + 34, p.position.y + 68, "Changes apply and save right away.", 11, muted)

	var rx := p.position.x + 28.0
	var rw := p.size.x - 56.0
	var ry := p.position.y + 90.0
	var rh := 64.0
	var gap := 7.0

	_draw_toggle_row(Rect2(rx, ry, rw, rh), "Dark mode", "Warm dark colours for night baking.", store.dark_mode, "dark_mode")
	ry += rh + gap
	_draw_toggle_row(Rect2(rx, ry, rw, rh), "Fullscreen", "Fill the display. F11 toggles it too.", store.fullscreen, "fullscreen")
	ry += rh + gap
	_draw_toggle_row(Rect2(rx, ry, rw, rh), "Reduce motion", "Calm pulses, pop-ups and bobbing.", store.reduce_motion, "reduce_motion")
	ry += rh + gap

	# sound row
	var sr := Rect2(rx, ry, rw, rh)
	draw_style_box(_sb(card_alt, 12), sr)
	_text(sr.position.x + 18, sr.position.y + 27, "Sound effects", 15, ink)
	_text(sr.position.x + 18, sr.position.y + 47, "Small baked blips (0% is silent).", 11, muted)
	var minus := Rect2(sr.end.x - 214, sr.position.y + 17, 32, 32)
	var plus := Rect2(sr.end.x - 50, sr.position.y + 17, 32, 32)
	draw_style_box(_sb(card_deep, 16), minus)
	draw_style_box(_sb(card_deep, 16), plus)
	if _hovered(minus):
		_outline(minus, coral, 16, 2)
	if _hovered(plus):
		_outline(plus, coral, 16, 2)
	_text_c(minus.get_center().x, minus.get_center().y + 5, "−", 18, ink)
	_text_c(plus.get_center().x, plus.get_center().y + 5, "+", 18, ink)
	_bar(Rect2(sr.end.x - 172, sr.position.y + 28, 112, 10), store.sfx_volume, sage, bar_bg)
	_text_c(sr.end.x - 116, sr.position.y + 54, "%d%%" % int(round(store.sfx_volume * 100.0)), 10, muted)
	regions.append({"action": "vol_down", "rect": minus, "id": "vol_down"})
	regions.append({"action": "vol_up", "rect": plus, "id": "vol_up"})
	ry += rh + gap

	# replay tips row
	var tp := Rect2(rx, ry, rw, rh)
	draw_style_box(_sb(card_alt, 12), tp)
	_text(tp.position.x + 18, tp.position.y + 26, "Replay tips", 15, ink)
	_text(tp.position.x + 18, tp.position.y + 45, "Show the one-time coaching tips again as you play.", 11, muted)
	var tipb := Rect2(tp.end.x - 126, tp.position.y + 15, 108, 34)
	draw_style_box(_sb(card_deep, 17), tipb)
	if _hovered(tipb):
		_outline(tipb, coral, 17, 2)
	_text_c(tipb.get_center().x, tipb.get_center().y + 4, "Replay", 12, ink)
	regions.append({"action": "replay_tips", "rect": tipb, "id": "replay_tips"})
	ry += rh + gap

	# reset row
	var rr := Rect2(rx, ry, rw, rh)
	draw_style_box(_sb(card_alt, 12), rr)
	_text(rr.position.x + 18, rr.position.y + 27, "Reset progress", 15, ink)
	_text(rr.position.x + 18, rr.position.y + 47, "Clears chapters, stars and best scores. Settings stay.", 11, muted)
	var rb := Rect2(rr.end.x - 126, rr.position.y + 16, 108, 34)
	var armed := settings_armed_reset
	if armed:
		draw_style_box(_sb(card_deep, 17), rb)
		_outline(rb, coral, 17, 2)
		_text_c(rb.get_center().x, rb.get_center().y + 4, "Sure? Click", 12, coral_dark)
	else:
		draw_style_box(_sb(card_deep, 17), rb)
		if _hovered(rb):
			_outline(rb, coral, 17, 2)
		_text_c(rb.get_center().x, rb.get_center().y + 4, "Reset", 12, ink)
	regions.append({"action": "reset_progress", "rect": rb, "id": "reset_progress"})

	_text_c(p.get_center().x, p.end.y - 16, "Esc or ← Back returns", 10, muted)


func _draw_toggle_row(r: Rect2, title: String, sub: String, on: bool, arg: String) -> void:
	draw_style_box(_sb(card_alt, 12), r)
	var tr := Rect2(r.end.x - 78, r.position.y + 17, 58, 32)
	_text(r.position.x + 18, r.position.y + 27, title, 15, ink)
	_text(r.position.x + 18, r.position.y + 47, sub, 11, muted)
	_toggle(tr, on)
	if _hovered(r):
		_outline(r, coral, 12, 2)
	regions.append({"action": "toggle", "arg": arg, "rect": r, "id": "toggle:" + arg})


# ============================================================================
# HOW TO PLAY
# ============================================================================

func _draw_help() -> void:
	_back_button()
	var p := Rect2(W * 0.5 - 400.0, 64.0, 800.0, 536.0)
	_panel(p, card, 20, 10)
	_text(p.position.x + 36, p.position.y + 48, "HOW TO PLAY", 26, ink)
	_text(p.position.x + 36, p.position.y + 70, "You run a one-room bakery. No people, no pets — just ovens, shelves and orders.", 11, muted)
	var sections := [
		["1 · Bake", "Click a recipe card (or press 1–5) to queue it on the mixer; the clock starts with your first bake. Dough moves by itself into a free oven slot, then onto the display shelf."],
		["2 · Sell", "Orders appear on the left. If the matching bread is on the shelf it sells at once for coins. An order that glows with a ✓ is already covered by matching bread on the shelf or in the mixer, tray or oven; orders without one still need baking. Bread left too long goes stale; an order that waits too long costs 1 reputation and its name is shown when it expires. Recipe cards show each recipe's demand vs stock (need / have)."],
		["3 · Chase the trend", "The top bar always shows a HOT recipe (pays ×1.6, ordered most) and a FADING one (pays ×0.8), plus a countdown to the next shift. Your NEXT STEP card (bottom-left) shows the best next move, marks its target card or upgrade row, and is clickable to bake or buy it."],
		["4 · Grow", "Spend coins in EXPANSION — extra oven slots, a faster mixer, a bigger shelf — and on locked recipe cards. Your shop carries into the next chapter, so its coin goal and order flow both scale up with what you've built (the goal scale is shown above). Each chapter has a day limit too. Training is a separate practice shift: no clock or goal, practice coins don't carry over."],
		["Keys", "1–5 bake · Q or the Undo button removes the last queued recipe · Space pause · F speed (remembered) · T dark mode · M mute or unmute · F11 fullscreen · Esc menu. Every menu works with arrows/Tab + Enter; What's New uses PageUp/PageDown or the mouse wheel. Your run autosaves when you pause, close the window or alt-tab."],
	]
	var y := p.position.y + 108.0
	for sec in sections:
		_text(p.position.x + 36, y, String(sec[0]), 14, coral_dark)
		y += 19.0
		for line in _wrap(String(sec[1]), 12, p.size.x - 76.0):
			_text(p.position.x + 36, y, String(line), 12, ink)
			y += 17.0
		y += 12.0
	_button(Rect2(p.end.x - 206.0, p.end.y - 54.0, 170.0, 36.0), "Replay training", false, "replay_training", null, 12)


# ============================================================================
# GAME HUD
# ============================================================================

func _draw_game() -> void:
	_draw_top()
	_draw_tickets()
	_draw_mixer()
	_draw_tray()
	_draw_oven()
	_draw_recipes()
	_draw_shelf()
	_draw_shop()
	if static_pass:
		_draw_coach()
		return
	_draw_popups()
	_draw_banner()
	_draw_coach()


func _draw_top() -> void:
	var clickable := screen == "game"
	var is_training := not tutorial.is_empty()
	var pr := Rect2(686, 21, 28, 30)
	var sr := Rect2(720, 21, 46, 30)
	if static_pass:
		_panel(TOP_RECT, card, 18, 8)
		_coin(Vector2(42, 42), 12)
		if tutorial.is_empty():
			_text(62, 31, "COINS TO SPEND", 9, muted)
			_text(296, 31, "DAY", 9, muted)
			if game.mode == "campaign" and game.target > 0:
				_text(432, 31, "GOAL PROGRESS", 9, muted)
			else:
				_text(432, 31, "ENDLESS MODE", 9, muted)
		_text(150, 31, "REPUTATION", 9, muted)
		draw_style_box(_sb(card_alt, 8), pr)
		draw_style_box(_sb(card_alt, 8), sr)
		draw_rect(Rect2(pr.position.x + 9, pr.position.y + 9, 3.5, 12), ink)
		draw_rect(Rect2(pr.position.x + 15.5, pr.position.y + 9, 3.5, 12), ink)
		return
	if is_training:
		_text(62, 31, "PRACTICE COINS", 9, muted)
	_text(62, 54, str(game.coins), 22, ink)
	# reputation dots
	for i in range(game.MAX_REP):
		var c := Vector2(158 + i * 20, 47)
		if i < game.rep:
			draw_circle(c, 8, coral)
			draw_circle(c, 3.5, Color(coral.lightened(0.55), 0.9) if not dark else Color(coral.lightened(0.45)))
		else:
			draw_circle(c, 8, bar_bg)
			draw_arc(c, 8, 0.0, TAU, 18, line, 2.0, true)
	# day + goal (training is a separate practice shift: no clock, no goal)
	if is_training:
		var tstep := clampi(int(tutorial.get("step", 0)), 0, 4)
		var tdone := bool(tutorial.get("done", false))
		_text(296, 31, "PRACTICE", 9, muted)
		_text(296, 54, "Complete" if tdone else "Step %d of 5" % (tstep + 1), 18, ink)
		_text(432, 31, "PRACTICE SHIFT", 9, muted)
		_text(432, 54, "No clock, no goal — just practice", 13, ink)
	else:
		var day_txt := str(game.day)
		if game.mode == "campaign" and game.day_limit > 0:
			day_txt = "%d/%d" % [game.day, game.day_limit]
		_text(296, 54, day_txt, 20, ink)
		_bar(Rect2(350, 48, 54, 6), game.day_time / game.DAY_LENGTH, gold, bar_bg)
		_text_r(404, 31, "%ds" % int(ceil(game.day_seconds_left())), 9, muted)
		if game.mode == "campaign" and game.target > 0:
			var proj: Dictionary = game.goal_projection()
			var state := String(proj.get("state", "behind"))
			var to_goal: int = int(proj.get("orders_to_goal", 0))
			var pace_txt := ""
			var pace_col := muted
			match state:
				"behind":
					pace_txt = "Behind · ~%d more to serve" % to_goal
					pace_col = coral_dark
				"on_track":
					pace_txt = "On track · ~%d more to serve" % to_goal
					pace_col = sage_dark
				"ahead":
					pace_txt = "Ahead · ~%d more to serve" % to_goal
					pace_col = sage_dark
				_:
					pace_txt = "Goal reached"
			_text_r(672, 31, pace_txt, 11, pace_col)
			_text(432, 54, "%d / %d coins earned" % [game.total_earned, game.target], 17, ink)
			_bar(Rect2(432, 59, 244, 5), game.goal_progress(), sage if state != "behind" else coral, bar_bg)
		else:
			_text(432, 54, "%d coins earned" % game.total_earned, 17, ink)
			if store != null and store.endless_best > 0:
				_text_r(672, 54, "best %d" % store.endless_best, 11, muted)

	# pause + speed buttons (static layer holds the faces; this draws values & hover)
	_text_c(sr.get_center().x, sr.get_center().y + 4, ["1×", "2×", "3×"][clampi(speed_idx, 0, 2)], 12, sage_dark if speed_idx > 0 else ink)
	if clickable:
		if _hovered(pr):
			_outline(pr, coral, 8, 2)
		if _hovered(sr):
			_outline(sr, coral, 8, 2)
		regions.append({"action": "pause", "rect": pr, "id": "pause"})
		regions.append({"action": "speed", "rect": sr, "id": "speed"})

	# trend pills (right aligned)
	var hot_idx: int = game.recipe_index(game.craving)
	var faded_idx: int = game.recipe_index(game.faded)
	if hot_idx < 0 or faded_idx < 0:
		return
	var hot_txt := "HOT  %s ×%.1f" % [String(game.RECIPES[hot_idx].name), game.trend_multiplier(game.craving)]
	var faded_txt := "FADING  %s" % String(game.RECIPES[faded_idx].name)
	var pad := 12.0
	var ic := 18.0
	var gap_ic := 6.0
	var w_hot := pad + ic + gap_ic + _tw(hot_txt, 13) + pad
	var w_fad := pad + ic + gap_ic + _tw(faded_txt, 13) + pad
	var right := TOP_RECT.end.x - 16.0
	var fad_x := right - w_fad
	var hot_x := fad_x - 8.0 - w_hot
	var py := TOP_RECT.position.y + 8.0
	_panel(Rect2(hot_x, py, w_hot, 28), coral, 14, 0)
	draw_circle(Vector2(hot_x + pad + ic * 0.5, py + 14), 10, ON_ACCENT)
	_icon(hot_idx, Vector2(hot_x + pad + ic * 0.5, py + 14), 7.5)
	_text(hot_x + pad + ic + gap_ic, py + 18, hot_txt, 13, DARK_ON_ACCENT)
	_panel(Rect2(fad_x, py, w_fad, 28), fad_pill, 14, 0)
	draw_circle(Vector2(fad_x + pad + ic * 0.5, py + 14), 10, fad_circle)
	_icon(faded_idx, Vector2(fad_x + pad + ic * 0.5, py + 14), 7.5, 0.4)
	_text(fad_x + pad + ic + gap_ic, py + 18, faded_txt, 13, muted)
	_bar(Rect2(right - 240.0, py + 33.0, 240.0, 5.0), game.trend_time / game.trend_period(), coral, bar_bg)
	_text_r(right - 248.0, py + 38.0, "Trend shifts in %ds" % int(ceil(game.trend_seconds_left())), 9, muted)


func _draw_tickets() -> void:
	var tx := TICKETS_RECT.position.x
	var ty := TICKETS_RECT.position.y
	if static_pass:
		_panel(TICKETS_RECT, card, 18, 6)
		_text(tx + 16, ty + 23, "ORDERS", 11, muted)
		return
	_text_r(TICKETS_RECT.end.x - 16, ty + 23, "Served today: %d  ·  Total: %d" % [game.served_today, game.served], 10, ink)
	var today_left: int = game.orders_remaining_today()
	var line2 := ""
	if game.awaiting_start:
		line2 = "Ready · first recipe starts the clock"
	elif game.training:
		line2 = "Practice orders only · never expire"
	else:
		line2 = "%d in queue · ~%d expected today" % [game.tickets.size(), today_left]
		if game.tickets.size() >= game.max_tickets():
			line2 += " · queue full"
		elif game.ticket_timer >= 0.0 and game.ticket_timer < 100.0:
			line2 += " · next %.1fs" % game.ticket_timer
	_text(tx + 16, ty + 41, line2, 10, muted)
	if game.tickets.is_empty():
		if game.awaiting_start:
			_text_c(TICKETS_RECT.get_center().x, ty + 160, "Shop is ready", 15, sage_dark)
			_text_c(TICKETS_RECT.get_center().x, ty + 182, "Bake a recipe to open — the clock starts then.", 11, muted)
		elif game.training:
			_text_c(TICKETS_RECT.get_center().x, ty + 160, "No practice orders waiting", 15, muted)
			_text_c(TICKETS_RECT.get_center().x, ty + 182, "Start shift opens Day 1 fresh.", 11, muted)
		else:
			_text_c(TICKETS_RECT.get_center().x, ty + 160, "No orders yet…", 15, muted)
			_text_c(TICKETS_RECT.get_center().x, ty + 182, "Orders arrive as the shop warms up.", 11, muted)
		return
	var sorted: Array = game.tickets.duplicate()
	sorted.sort_custom(func(a, b):
		if a.patience == b.patience:
			return int(a.id) < int(b.id)
		return a.patience < b.patience)
	var covered: Dictionary = game.covered_ticket_ids()
	var y := ty + 52.0
	var shown := 0
	for t in sorted:
		if shown >= 6:
			break
		_draw_ticket(t, Rect2(tx + 10, y, TICKETS_RECT.size.x - 20, 58), covered.has(int(t.id)))
		y += 64.0
		shown += 1


func _draw_ticket(t: Dictionary, r: Rect2, covered: bool = false) -> void:
	var idx: int = game.recipe_index(t.recipe)
	var rec = game.RECIPES[idx]
	var practice := bool(t.get("practice", false))
	var frac: float = clampf(float(t.patience) / float(t.patience_max), 0.0, 1.0)
	var glow := 0.85 if reduce_motion else 0.62 + 0.28 * sin(time * 4.2)
	if covered:
		# Soft sage halo + tinted ticket + check badge: shelf or production
		# already covers this waiting order. Kept inside the 6px row gap.
		draw_style_box(_sb(Color(sage, 0.16 + 0.16 * glow), 18), r.grow(3.0))
		_panel(r, row_ok, 14, 4)
		if practice:
			_outline(r, Color(sage, 0.6), 14, 2)
		elif frac < 0.25:
			var pulse_u := 0.95 if reduce_motion else 0.55 + 0.35 * sin(time * 9.0)
			_outline(r, Color(coral, pulse_u), 14, 2)
		else:
			_outline(r, Color(sage, 0.58 + 0.28 * glow), 14, 2)
	elif practice:
		_panel(r, card, 14, 4)
		_outline(r, Color(sage, 0.6), 14, 2)
	elif frac < 0.25:
		var pulse := 0.95 if reduce_motion else 0.55 + 0.35 * sin(time * 9.0)
		draw_style_box(_sb(card, 14, 4, 2, Color(coral, pulse)), r)
	else:
		_panel(r, card, 14, 4)
	draw_style_box(_sb(_tint(rec.color, 0.58), 12), Rect2(r.position.x + 8, r.position.y + 8, 44, 44))
	_icon(idx, Vector2(r.position.x + 30, r.position.y + 30), 15)
	if covered:
		# Shape + colour (not colour alone): a check badge on the order icon.
		var bp := Vector2(r.position.x + 47.0, r.position.y + 13.0)
		draw_circle(bp, 10.2, row_ok)
		draw_circle(bp, 8.4, sage)
		draw_polyline(PackedVector2Array([
			bp + Vector2(-3.6, 0.2), bp + Vector2(-1.0, 3.0), bp + Vector2(4.0, -3.0),
		]), DARK_ON_ACCENT, 2.2, true)
	_text(r.position.x + 62, r.position.y + 25, String(rec.name), 15, ink)
	_text_r(r.end.x - 12, r.position.y + 26, "+%d" % int(t.payout), 16, gold_dark)
	if practice:
		_text_r(r.end.x - 56, r.position.y + 25, "practice", 9, sage_dark)
		_bar(Rect2(r.position.x + 62, r.position.y + 37, r.size.x - 74, 7), 1.0, sage, bar_bg)
		return
	var sec_col := muted
	if frac < 0.25:
		sec_col = coral_dark
	elif frac < 0.5:
		sec_col = gold_dark
	_text_r(r.end.x - 58, r.position.y + 25, "%ds" % int(ceil(maxf(0.0, float(t.patience)))), 10, sec_col)
	var bar_col := sage
	if frac < 0.5:
		bar_col = gold
	if frac < 0.25:
		bar_col = coral
	_bar(Rect2(r.position.x + 62, r.position.y + 37, r.size.x - 74, 7), frac, bar_col, bar_bg)


func _draw_mixer() -> void:
	var x := MIXER_RECT.position.x
	var y := MIXER_RECT.position.y
	var bc := Vector2(x + 52, y + 84)
	if static_pass:
		_panel(MIXER_RECT, card, 16, 6)
		_text(x + 16, y + 24, "MIXER", 11, muted)
		if game.mixer_level > 0:
			_text_r(MIXER_RECT.end.x - 16, y + 24, "×%.1f" % game.mix_speed(), 11, sage_dark)
		draw_circle(bc, 32, card_deep)
		draw_arc(bc, 32, 0.0, TAU, 32, line, 3.0, true)
		draw_circle(bc, 18, bar_bg)
		_text(x + 16, y + 142, "NEXT", 9, muted)
		for i in range(game.MIX_QUEUE_CAP):
			draw_style_box(_sb(card_deep, 8), Rect2(x + 56 + i * 30, y + 126, 24, 24))
		return
	if game.mix_active != "":
		var aidx: int = game.recipe_index(game.mix_active)
		draw_circle(bc, 24, _tint(game.RECIPES[aidx].color, 0.15))
		var ang := 0.0 if reduce_motion else time * 5.0
		draw_line(bc + Vector2(0, -18).rotated(ang), bc + Vector2(0, 14).rotated(ang), Color(ink, 0.55), 3.0, true)
		draw_circle(bc, 5, card)
	var rx := x + 96.0
	if game.mix_active != "":
		var aidx2: int = game.recipe_index(game.mix_active)
		_text(rx, y + 70, String(game.RECIPES[aidx2].name), 14, ink)
		var need: float = game.mix_duration(game.mix_active)
		if game.mix_progress >= need and game.tray.size() >= game.TRAY_CAP:
			_text(rx, y + 88, "TRAY FULL", 10, coral)
		else:
			_text(rx, y + 88, "mixing…", 10, muted)
		_bar(Rect2(rx, y + 98, 126, 10), game.mix_progress / need, sage, bar_bg)
	else:
		if not game.mix_queue.is_empty():
			_text(rx, y + 70, "Blocked", 14, coral)
			_text(rx, y + 88, "tray is full", 10, muted)
		else:
			_text(rx, y + 70, "Idle", 14, muted)
			_text(rx, y + 88, "click a recipe", 10, muted)
		_bar(Rect2(rx, y + 98, 126, 10), 0.0, sage, bar_bg)
	for i in range(game.mix_queue.size()):
		var cr := Rect2(x + 56 + i * 30, y + 126, 24, 24)
		var qidx: int = game.recipe_index(game.mix_queue[i])
		draw_style_box(_sb(_tint(game.RECIPES[qidx].color, 0.45), 8), cr)
		_icon(qidx, cr.get_center(), 8)
	var can_undo: bool = game.mix_active != "" or not game.mix_queue.is_empty()
	var ur := Rect2(x + 177, y + 126, 48, 24)
	draw_style_box(_sb(card_deep if can_undo else card_alt, 8), ur)
	if can_undo and _hovered(ur) and screen == "game":
		_outline(ur, coral, 8, 2)
	_text_c(ur.get_center().x, ur.get_center().y + 3.5, "Undo Q", 9, ink if can_undo else muted)
	if can_undo and screen == "game":
		regions.append({"action": "undo", "rect": ur, "id": "undo"})


func _draw_tray() -> void:
	var x := TRAY_RECT.position.x
	var y := TRAY_RECT.position.y
	if static_pass:
		_panel(TRAY_RECT, card, 16, 6)
		_text(x + 16, y + 24, "DOUGH TRAY", 11, muted)
		for i in range(game.TRAY_CAP):
			var col := i % 2
			var row := i / 2
			draw_style_box(_sb(empty_slot, 12), Rect2(x + 16 + col * 104, y + 38 + row * 52, 96, 44))
		_text_c(TRAY_RECT.get_center().x, y + 160, "Dough waits for a free oven slot.", 10, muted)
		return
	var tray_full: bool = game.tray.size() >= game.TRAY_CAP
	var tray_head := "%d / %d" % [game.tray.size(), game.TRAY_CAP]
	if tray_full:
		tray_head += " · FULL"
	_text_r(TRAY_RECT.end.x - 16, y + 24, tray_head, 11, coral_dark if tray_full else muted)
	for i in range(game.tray.size()):
		var col := i % 2
		var row := i / 2
		var sr := Rect2(x + 16 + col * 104, y + 38 + row * 52, 96, 44)
		var idx: int = game.recipe_index(game.tray[i])
		draw_style_box(_sb(_tint(game.RECIPES[idx].color, 0.62), 12), sr)
		_icon(idx, Vector2(sr.position.x + 24, sr.position.y + 22), 13)
		_text(sr.position.x + 44, sr.position.y + 27, String(game.RECIPES[idx].name), 11, ink)


func _draw_oven() -> void:
	var x := OVEN_RECT.position.x
	var y := OVEN_RECT.position.y
	var sw := (OVEN_RECT.size.x - 28.0 - 16.0) / 3.0
	if static_pass:
		_panel(OVEN_RECT, card, 16, 6)
		_text(x + 16, y + 24, "OVEN", 11, muted)
		_text_r(OVEN_RECT.end.x - 16, y + 24, "%d / %d slots" % [game.oven_slots.size(), 6], 11, muted)
		for i in range(game.oven_slots.size()):
			var col := i % 3
			var row := i / 3
			var sr := Rect2(x + 14 + col * (sw + 8.0), y + 38 + row * 68.0, sw, 60.0)
			draw_style_box(_sb(empty_slot, 12), sr)
			_text_c(sr.get_center().x, sr.get_center().y + 4, "empty", 10, muted)
		return
	for i in range(game.oven_slots.size()):
		var slot = game.oven_slots[i]
		if slot == null:
			continue
		var col := i % 3
		var row := i / 3
		var sr := Rect2(x + 14 + col * (sw + 8.0), y + 38 + row * 68.0, sw, 60.0)
		var idx: int = game.recipe_index(slot.recipe)
		var rec = game.RECIPES[idx]
		if slot.done:
			draw_style_box(_sb(ready_bg, 12, 0, 2, gold), sr)
			_icon(idx, Vector2(sr.position.x + 26, sr.position.y + 30), 15)
			_text(sr.position.x + 48, sr.position.y + 25, String(rec.name), 12, ink)
			_text(sr.position.x + 48, sr.position.y + 42, "READY", 9, gold_dark)
		else:
			draw_style_box(_sb(slot_mix, 12), sr)
			_icon(idx, Vector2(sr.position.x + 26, sr.position.y + 30), 15)
			_text(sr.position.x + 48, sr.position.y + 24, String(rec.name), 12, ink)
			_bar(Rect2(sr.position.x + 48, sr.position.y + 36, sr.size.x - 60, 7), float(slot.progress) / float(rec.bake), coral, slot_bar_bg)


func _pending_count(id: String) -> int:
	var n := 0
	if game.mix_active == id:
		n += 1
	for q in game.mix_queue:
		if q == id:
			n += 1
	for t in game.tray:
		if t == id:
			n += 1
	for s in game.oven_slots:
		if s != null and s.recipe == id:
			n += 1
	return n


func _draw_recipes() -> void:
	var clickable := screen == "game"
	for i in range(game.RECIPES.size()):
		var r := recipe_card_rect(i)
		if game.unlocked.has(game.RECIPES[i].id):
			_draw_recipe_card(i, r)
		else:
			_draw_locked_card(i, r)
		if clickable and not static_pass:
			regions.append({"action": "recipe", "arg": i, "rect": r, "id": "recipe:%d" % i})


func _draw_recipe_card(i: int, r: Rect2) -> void:
	var rec = game.RECIPES[i]
	if static_pass:
		_panel(r, card, 16, 5)
		draw_style_box(_sb(card_alt, 6), Rect2(r.position.x + 8, r.position.y + 8, 18, 18))
		_text_c(r.position.x + 17, r.position.y + 21, str(i + 1), 10, muted)
		_icon(i, Vector2(r.get_center().x, r.position.y + 60), 24)
		_text_c(r.get_center().x, r.position.y + 106, String(rec.name), 12, ink)
		_text_c(r.get_center().x, r.position.y + 126, "%d coins" % int(rec.price), 11, gold_dark)
		return
	if rec.id == game.craving:
		draw_style_box(_sb(coral, 8), Rect2(r.end.x - 44, r.position.y + 8, 36, 17))
		_text_c(r.end.x - 26, r.position.y + 20, "HOT", 8, DARK_ON_ACCENT)
	elif rec.id == game.faded:
		draw_style_box(_sb(card_deep, 8), Rect2(r.end.x - 46, r.position.y + 8, 38, 17))
		_text_c(r.end.x - 27, r.position.y + 20, "FADE", 8, muted)
	var pending := _pending_count(rec.id)
	if pending > 0:
		var bc := Vector2(r.get_center().x + 22, r.position.y + 46)
		draw_circle(bc, 10, coral)
		_text_c(bc.x, bc.y + 4, "×%d" % pending, 10, DARK_ON_ACCENT)
	# demand vs stock: how many orders want this recipe and how many we have (shelf + in production)
	var waiting: int = game.tickets_for(rec.id)
	var stock: int = game.shelf_count(rec.id)
	var making: int = game.pipeline_count(rec.id)
	if waiting > 0:
		var have := stock + making
		var dcol := sage_dark if have >= waiting else coral_dark
		_text_c(r.get_center().x, r.position.y + 143, "need %d · have %d" % [waiting, have], 9, dcol)
	elif stock > 0:
		_text_c(r.get_center().x, r.position.y + 143, "shelf %d" % stock, 9, sage_dark)
	elif making > 0:
		_text_c(r.get_center().x, r.position.y + 143, "making %d" % making, 9, muted)
	if _next_recipe == i:
		var col := _advice_color(String(_advice.get("kind", "ok")))
		_outline(r, col, 16, 3)
		var cx := r.get_center().x
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 7.0, r.position.y - 12.0), Vector2(cx + 7.0, r.position.y - 12.0), Vector2(cx, r.position.y - 3.0),
		]), col)
	elif _hovered(r) and screen == "game":
		_outline(r, coral, 16, 2)


func _draw_locked_card(i: int, r: Rect2) -> void:
	var rec = game.RECIPES[i]
	var affordable: bool = game.coins >= int(rec.cost)
	if static_pass:
		draw_style_box(_sb(card_alt, 16, 5), r)
		draw_style_box(_sb(card_deep, 6), Rect2(r.position.x + 8, r.position.y + 8, 18, 18))
		_text_c(r.position.x + 17, r.position.y + 21, str(i + 1), 10, muted)
		_icon(i, Vector2(r.get_center().x, r.position.y + 58), 24, 0.28)
		_lock(Vector2(r.get_center().x, r.position.y + 58), 17.0, LOCK_SHADE if not dark else muted)
		_text_c(r.get_center().x, r.position.y + 100, String(rec.name), 11, muted)
		return
	var pill := Rect2(r.position.x + 10, r.position.y + 112, r.size.x - 20, 26)
	draw_style_box(_sb(gold_soft if affordable else card_deep, 13), pill)
	var unlock_txt := "Unlock %d" % int(rec.cost)
	if affordable:
		unlock_txt = "✓ " + unlock_txt
	_text_c(r.get_center().x, r.position.y + 129, unlock_txt, 10, gold_dark if affordable else muted)
	if _hovered(r) and affordable and screen == "game":
		_outline(r, gold, 16, 2)


func _draw_shelf() -> void:
	var x := SHELF_RECT.position.x
	var y := SHELF_RECT.position.y
	if static_pass:
		_panel(SHELF_RECT, card, 16, 6)
		_text(x + 16, y + 24, "DISPLAY SHELF", 11, muted)
		for i in range(game.shelf.size()):
			var col := i % 2
			var row := i / 2
			draw_style_box(_sb(empty_slot, 10), Rect2(x + 14 + col * 154.0, y + 38 + row * 40.0, 146.0, 34.0))
		return
	var used := 0
	for it in game.shelf:
		if it != null:
			used += 1
	var stale_n: int = game.stale_soon_count()
	var shelf_head := "%d / %d" % [used, game.shelf.size()]
	var shelf_col := muted
	if used >= game.shelf.size():
		shelf_head += " · FULL"
		shelf_col = coral_dark
	elif stale_n > 0:
		shelf_head += " · %d stale soon" % stale_n
		shelf_col = coral_dark
	_text_r(SHELF_RECT.end.x - 16, y + 24, shelf_head, 11, shelf_col)
	for i in range(game.shelf.size()):
		var it = game.shelf[i]
		if it == null:
			continue
		var col := i % 2
		var row := i / 2
		var sr := Rect2(x + 14 + col * 154.0, y + 38 + row * 40.0, 146.0, 34.0)
		var idx: int = game.recipe_index(it.recipe)
		draw_style_box(_sb(_tint(game.RECIPES[idx].color, 0.62), 10), sr)
		_icon(idx, Vector2(sr.position.x + 20, sr.position.y + 17), 11)
		_text(sr.position.x + 38, sr.position.y + 15, String(game.RECIPES[idx].name), 11, ink)
		var frac: float = clampf(float(it.fresh) / game.FRESH_MAX, 0.0, 1.0)
		var fcol := sage
		if frac < 0.5:
			fcol = gold
		if frac < 0.25:
			fcol = coral
		_bar(Rect2(sr.position.x + 38, sr.position.y + 21, 100, 5), frac, fcol, bar_bg)


func _draw_shop() -> void:
	var x := SHOP_RECT.position.x
	var y := SHOP_RECT.position.y
	var oc: int = game.oven_cost()
	var osub := "Baking slots %d → %d" % [game.oven_slots.size(), game.oven_slots.size() + 1]
	if oc < 0:
		osub = "All 6 slots built"
	var mc: int = game.mixer_cost()
	var msub := "Mix speed ×%.1f → ×%.1f" % [game.mix_speed(), game.mix_speed() + 0.3]
	if mc < 0:
		msub = "Top speed reached"
	var sc: int = game.shelf_cost()
	var ssub := "Display slots %d → %d" % [game.shelf.size(), game.shelf.size() + 2]
	if sc < 0:
		ssub = "Max shelf built"
	if static_pass:
		_panel(SHOP_RECT, card, 16, 6)
		_text(x + 16, y + 24, "EXPANSION", 11, muted)
		_draw_shop_row(0, "oven", "Extra oven slot", osub, oc, Rect2(x + 14, y + 36, 300, 60))
		_draw_shop_row(1, "mixer", "Faster mixer", msub, mc, Rect2(x + 14, y + 104, 300, 60))
		_draw_shop_row(2, "shelf", "Bigger shelf", ssub, sc, Rect2(x + 14, y + 172, 300, 60))
		_text_c(SHOP_RECT.get_center().x, y + 260, "Click a locked recipe card to unlock it.", 10, muted)
		return
	if game.mode == "campaign" and tutorial.is_empty():
		_text_r(SHOP_RECT.end.x - 16, y + 24, "goal scale ×%.2f" % game.goal_scale(), 9, muted)
	_draw_shop_row(0, "oven", "Extra oven slot", osub, oc, Rect2(x + 14, y + 36, 300, 60))
	_draw_shop_row(1, "mixer", "Faster mixer", msub, mc, Rect2(x + 14, y + 104, 300, 60))
	_draw_shop_row(2, "shelf", "Bigger shelf", ssub, sc, Rect2(x + 14, y + 172, 300, 60))


func _draw_shop_row(i: int, kind: String, title: String, sub: String, cost: int, r: Rect2) -> void:
	var affordable: bool = cost >= 0 and game.coins >= cost
	var maxed := cost < 0
	if static_pass:
		draw_style_box(_sb(card_deep, 12), r)
		_text(r.position.x + 14, r.position.y + 25, title, 14, ink if not maxed else muted)
		_text(r.position.x + 14, r.position.y + 45, sub, 10, muted)
		if maxed:
			_text_r(r.end.x - 14, r.position.y + 35, "MAX", 11, muted)
		return
	if affordable:
		draw_style_box(_sb(sage, 2), Rect2(r.position.x + 5, r.position.y + 12, 4, r.size.y - 24))
	var is_next := not maxed and kind == _next_upgrade
	if is_next:
		_outline(r, _advice_color("shop"), 12, 3)
	elif affordable and _hovered(r) and screen == "game":
		_outline(r, sage, 12, 2)
	if not maxed:
		var ctxt := str(cost)
		var cw := _tw(ctxt, 14)
		var tx := r.end.x - 14 - cw
		_coin(Vector2(tx - 12, r.position.y + 30), 7)
		if affordable:
			_text(tx - 30, r.position.y + 35, "✓", 12, sage_dark)
		_text(tx, r.position.y + 35, ctxt, 14, gold_dark if affordable else muted)
	if screen == "game":
		regions.append({"action": "upgrade", "arg": kind, "rect": r, "id": "upgrade:" + kind})


func _draw_popups() -> void:
	for p in popups:
		var k: float = float(p.t) / float(p.life)
		var a: float = clampf(1.0 - k * k, 0.0, 1.0)
		var rise := 0.0 if reduce_motion else float(p.t) * 26.0
		_text_c(p.pos.x, p.pos.y - rise, p.text, int(p.size), Color(p.color, a))


func _draw_banner() -> void:
	if banner.is_empty():
		return
	var t: float = banner.t
	var life: float = banner.life
	var a := 1.0
	if t > life - 0.6:
		a = clampf((life - t) / 0.6, 0.0, 1.0)
	var title := String(banner.title)
	var sub := String(banner.sub)
	var w := maxf(360.0, maxf(_tw(title, 30), _tw(sub, 13)) + 80.0)
	var r := Rect2(W * 0.5 - w * 0.5, 236.0, w, 96.0)
	if not reduce_motion:
		var slide := (1.0 - clampf(t / 0.25, 0.0, 1.0)) * -12.0
		r.position.y += slide
	draw_style_box(_make_sb(Color(card, a), 22, 10), r)
	_text_c(W * 0.5, r.position.y + 44, title, 30, Color(ink, a))
	_text_c(W * 0.5, r.position.y + 72, sub, 13, Color(muted, a))


# ============================================================================
# NEXT-STEP COACH CARD
# ============================================================================

func _refresh_next_cues() -> void:
	_next_recipe = -1
	_next_upgrade = ""
	if not tutorial.is_empty() or _advice.is_empty():
		return
	var kind := String(_advice.get("kind", ""))
	if (kind == "under" or kind == "idle") and String(_advice.get("recipe", "")) != "":
		_next_recipe = game.recipe_index(String(_advice.recipe))
	elif kind == "shop" and String(_advice.get("upgrade", "")) != "":
		_next_upgrade = String(_advice.upgrade)


func next_recipe_idx() -> int:
	if not tutorial.is_empty():
		return -1
	var adv: Dictionary = game.advice()
	var kind := String(adv.get("kind", ""))
	if (kind == "under" or kind == "idle") and String(adv.get("recipe", "")) != "":
		return game.recipe_index(String(adv.recipe))
	return -1


func next_upgrade_kind() -> String:
	if not tutorial.is_empty():
		return ""
	var adv: Dictionary = game.advice()
	if String(adv.get("kind", "")) == "shop":
		return String(adv.get("upgrade", ""))
	return ""


func _advice_color(kind: String) -> Color:
	match kind:
		"under", "idle", "queue_full", "pace":
			return coral_dark
		"over":
			return gold_dark
		_:
			return sage_dark


func _draw_coach() -> void:
	if not tutorial.is_empty():
		return
	var r := COACH_RECT
	if static_pass:
		draw_style_box(_sb(card_alt, 12), r)
		return
	var adv: Dictionary = _advice if not _advice.is_empty() else game.advice()
	var text := String(adv.get("text", ""))
	if text == "":
		return
	var kind := String(adv.get("kind", "ok"))
	var col := _advice_color(kind)
	var act := ""
	var arg = null
	if screen == "game":
		if (kind == "under" or kind == "idle") and String(adv.get("recipe", "")) != "":
			var idx: int = game.recipe_index(String(adv.recipe))
			if idx >= 0:
				act = "recipe"
				arg = idx
		elif kind == "shop" and String(adv.get("upgrade", "")) != "":
			act = "upgrade"
			arg = String(adv.upgrade)
	if act != "":
		if _hovered(r):
			_outline(r, col, 12, 2)
		else:
			_outline(r, Color(col, 0.4), 12, 1)
		regions.append({"action": act, "arg": arg, "rect": r, "id": "coach"})
	_text(r.position.x + 14, r.position.y + 21, "NEXT STEP", 9, col)
	if act != "":
		_text_r(r.end.x - 14, r.position.y + 21, "CLICK TO BAKE" if act == "recipe" else "CLICK TO BUY", 9, col)
	var lines: Array = _wrap(text, 11, r.size.x - 28)
	if lines.size() > 3:
		lines = lines.slice(0, 3)
		var last := String(lines[2])
		lines[2] = last.substr(0, maxi(1, last.length() - 1)) + "…"
	var ly := r.position.y + 40.0
	for line in lines:
		_text(r.position.x + 14, ly, String(line), 11, ink)
		ly += 15.0


# ============================================================================
# TUTORIAL CARD
# ============================================================================

func _draw_tutorial() -> void:
	if tutorial.is_empty():
		return
	var text := String(tutorial.get("text", ""))
	var sub := String(tutorial.get("sub", ""))
	var done: bool = bool(tutorial.get("done", false))
	var armed: bool = bool(tutorial.get("skip_armed", false))
	var step := clampi(int(tutorial.get("step", 0)), 0, 4)
	var labels: Array = tutorial.get("labels", [])

	# Dock the training card inside the ORDERS rail so it never covers the
	# stations it is explaining (mixer, tray, oven, shelf, recipe cards).
	var width := TICKETS_RECT.size.x - 20.0
	var inner := width - 28.0
	var sub_lines: Array = _wrap(sub, 10, inner)
	var rows: Array = []
	var row: Array = []
	var row_w := 0.0
	for i in range(labels.size()):
		var mark := "○"
		var lcol := muted
		if done or i < step:
			mark = "✓"
			lcol = sage_dark
		elif i == step:
			mark = "●"
			lcol = coral_dark
		var item := "%s %s" % [mark, String(labels[i])]
		var iw := _tw(item, 9)
		if not row.is_empty() and row_w + iw > inner:
			rows.append(row)
			row = []
			row_w = 0.0
		row.append({"text": item, "w": iw, "col": lcol})
		row_w += iw + 8.0
	if not row.is_empty():
		rows.append(row)
	var h := 66.0 + float(sub_lines.size()) * 14.0 + float(rows.size()) * 15.0
	if done:
		h += 42.0
	var r := Rect2(TICKETS_RECT.position.x + 10.0, TICKETS_RECT.end.y - 10.0 - h, width, h)
	_panel(r, card, 16, 8)
	if done:
		_outline(r, sage, 16, 2)
	var x0 := r.position.x + 14.0
	_text(x0, r.position.y + 18.0, "TRAINING COMPLETE" if done else "ON-THE-JOB TRAINING", 9, sage_dark if done else coral_dark)
	if not done:
		var sr := Rect2(r.end.x - 14.0 - 46.0, r.position.y + 8.0, 46.0, 22.0)
		draw_style_box(_sb(card_deep, 11), sr)
		if armed:
			_outline(sr, coral, 11, 2)
			_text_c(sr.get_center().x, sr.get_center().y + 3.5, "Sure?", 9, coral_dark)
		else:
			if _hovered(sr):
				_outline(sr, coral, 11, 2)
			_text_c(sr.get_center().x, sr.get_center().y + 3.5, "Skip", 9, muted)
		regions.append({"action": "tutorial_skip", "rect": sr, "id": "tutorial_skip"})
	var ty := r.position.y + 42.0
	var tsize := 14
	while tsize > 10 and _tw(text, tsize) > inner:
		tsize -= 1
	_text(x0, ty, text, tsize, ink)
	var sy := ty + 16.0
	for line in sub_lines:
		_text(x0, sy, String(line), 10, muted)
		sy += 14.0
	var cy := sy + 10.0
	for row_items in rows:
		var cx := x0
		for it in row_items:
			_text(cx, cy, String(it.text), 9, it.col)
			cx += float(it.w) + 8.0
		cy += 15.0
	if done:
		_button(Rect2(x0, r.end.y - 46.0, inner, 32.0), "Start shift", true, "tutorial_done", null, 12)

	# pointer ring + arrow on the exact target
	var target: Rect2 = tutorial.get("target", Rect2())
	if target.size.x <= 0.0:
		return
	var pulse := 0.92
	if not reduce_motion:
		pulse = 0.62 + 0.3 * sin(time * 5.0)
	var grow := 5.0
	var ring := Rect2(target.position - Vector2(grow, grow), target.size + Vector2(grow * 2.0, grow * 2.0))
	_outline(ring, Color(coral, pulse), 20, 4)
	if target.position.y > 96.0:
		var bob := 0.0 if reduce_motion else sin(time * 5.0) * 4.0
		var cx := target.get_center().x
		var ay := target.position.y - 16.0 + bob
		var pts := PackedVector2Array([
			Vector2(cx - 9.0, ay - 8.0), Vector2(cx + 9.0, ay - 8.0), Vector2(cx, ay + 6.0),
		])
		draw_colored_polygon(pts, Color(coral, pulse))


# ============================================================================
# CONTEXTUAL TIP (one-time callout on the element it explains)
# ============================================================================

func _draw_tip() -> void:
	if tip.is_empty():
		return
	var text := String(tip.get("text", ""))
	if text == "":
		return
	var t: float = float(tip.get("t", 0.0))
	var life: float = float(tip.get("life", 7.0))
	if t >= life:
		return
	var a := 1.0
	if t < 0.2:
		a = clampf(t / 0.2, 0.0, 1.0)
	elif t > life - 0.5:
		a = clampf((life - t) / 0.5, 0.0, 1.0)
	var target: Rect2 = tip.get("target", Rect2())
	var pulse := 0.9 if reduce_motion else 0.6 + 0.3 * sin(time * 4.0)
	_outline(target.grow(5.0), Color(sage_dark, pulse * a), 18, 3)
	var pw := _tw(text, 12) + 36.0
	var ph := 36.0
	var px := clampf(target.get_center().x - pw * 0.5, 12.0, W - 12.0 - pw)
	var py := target.position.y - ph - 26.0
	if py < 8.0:
		py = target.end.y + 26.0
	var pr := Rect2(px, py, pw, ph)
	draw_style_box(_make_sb(Color(card, a), 14, 8, 2, Color(sage_dark, a)), pr)
	_text_c(pr.get_center().x, pr.get_center().y + 4.5, text, 12, Color(ink, a))


# ============================================================================
# CONFIRM DIALOG (destructive actions)
# ============================================================================

func _draw_confirm() -> void:
	draw_rect(Rect2(0, 0, W, H), dim)
	var title := String(confirm_info.get("title", "Are you sure?"))
	var body := String(confirm_info.get("body", ""))
	var yes := String(confirm_info.get("yes", "Confirm"))
	var no := String(confirm_info.get("no", "Cancel"))
	var w := 540.0
	var lines := _wrap(body, 13, w - 88.0)
	var h := 178.0 + float(lines.size()) * 20.0
	if h < 236.0:
		h = 236.0
	var p := Rect2(W * 0.5 - w * 0.5, H * 0.5 - h * 0.5, w, h)
	_panel(p, card, 22, 18)
	_text_c(W * 0.5, p.position.y + 50.0, title, 24, coral_dark)
	var y := p.position.y + 86.0
	for line in lines:
		_text_c(W * 0.5, y, String(line), 13, ink)
		y += 20.0
	var bw := 220.0
	var by := p.end.y - 68.0
	# "No" first so keyboard focus/nav starts on the safe choice.
	_button(Rect2(W * 0.5 - bw - 8.0, by, bw, 44.0), no, false, "confirm_no")
	var yr := Rect2(W * 0.5 + 8.0, by, bw, 44.0)
	draw_style_box(_sb(coral, 22, 4), yr)
	if _hovered(yr):
		_outline(yr, coral_dark, 22, 2)
	_text_c(yr.get_center().x, yr.get_center().y + 5.0, yes, 14, DARK_ON_ACCENT)
	regions.append({"action": "confirm_yes", "arg": null, "rect": yr, "id": "confirm_yes"})


# ============================================================================
# PAUSE OVERLAY
# ============================================================================

func _draw_pause() -> void:
	draw_rect(Rect2(0, 0, W, H), dim)
	var p := Rect2(W * 0.5 - 200.0, 78.0, 400.0, 492.0)
	_panel(p, card, 24, 18)
	_text_c(W * 0.5, p.position.y + 56.0, "PAUSED", 30, ink)
	var sub := "Endless mode"
	if not tutorial.is_empty():
		sub = "Practice shift — no clock or goal"
	elif game.mode == "campaign":
		sub = "Chapter %d — %s" % [game.chapter_index + 1, String(game.chapter().name)]
	_text_c(W * 0.5, p.position.y + 80.0, sub, 11, muted)
	# goal status
	if not tutorial.is_empty():
		_text_c(W * 0.5, p.position.y + 116.0, "Practice coins reset when the real shift opens", 12, ink)
	elif game.mode == "campaign" and game.target > 0:
		_text(p.position.x + 50, p.position.y + 112.0, "%d / %d coins earned" % [game.total_earned, game.target], 12, ink)
		_text_r(p.end.x - 50, p.position.y + 112.0, "Day %d / %d" % [game.day, game.day_limit], 12, muted)
		_bar(Rect2(p.position.x + 50, p.position.y + 120.0, p.size.x - 100.0, 8), game.goal_progress(), sage, bar_bg)
	else:
		_text_c(W * 0.5, p.position.y + 116.0, "%d coins earned this run" % game.total_earned, 12, ink)
	# speed chips
	_text_c(W * 0.5, p.position.y + 154.0, "SPEED", 9, muted)
	for i in range(3):
		var cr := Rect2(W * 0.5 - 119.0 + i * 82.0, p.position.y + 162.0, 74.0, 30.0)
		var active := i == speed_idx
		draw_style_box(_sb(sage if active else card_alt, 15), cr)
		if active:
			_text_c(cr.get_center().x, cr.get_center().y + 4, ["1×", "2×", "3×"][i], 12, DARK_ON_ACCENT)
		else:
			if _hovered(cr):
				_outline(cr, coral, 15, 2)
			_text_c(cr.get_center().x, cr.get_center().y + 4, ["1×", "2×", "3×"][i], 12, ink)
		regions.append({"action": "speed", "arg": i, "rect": cr, "id": "speed:%d" % i})
	var bx := W * 0.5 - 150.0
	var bw := 300.0
	var bh := 44.0
	var by := p.position.y + 212.0
	_button(Rect2(bx, by, bw, bh), "Resume", true, "resume")
	by += bh + 10.0
	_button(Rect2(bx, by, bw, bh), "Restart", false, "restart")
	by += bh + 10.0
	_button(Rect2(bx, by, bw, bh), "How to play", false, "open_help")
	by += bh + 10.0
	_button(Rect2(bx, by, bw, bh), "Settings", false, "open_settings")
	by += bh + 10.0
	_button(Rect2(bx, by, bw, bh), "Main menu", false, "to_menu")


# ============================================================================
# RESULT OVERLAY (chapter complete / out of business / endless over)
# ============================================================================

func _draw_result() -> void:
	draw_rect(Rect2(0, 0, W, H), dim)
	var p := Rect2(W * 0.5 - 250.0, 92.0, 500.0, 464.0)
	_panel(p, card, 24, 18)
	var kind := String(result_info.get("kind", "lose"))
	var cx := W * 0.5

	if kind == "win":
		var stars := int(result_info.get("stars", 0))
		var is_last: bool = game.chapter_index >= game.CHAPTERS.size() - 1
		_text_c(cx, p.position.y + 54.0, "CHAPTER COMPLETE", 28, sage_dark)
		_text_c(cx, p.position.y + 78.0, "Chapter %d — %s" % [game.chapter_index + 1, String(game.chapter().name)], 12, muted)
		for s in range(3):
			var sc := Vector2(cx + (s - 1) * 68.0, p.position.y + 128.0)
			if s < stars:
				var pop := 1.0
				if not reduce_motion:
					pop = 1.0 + 0.06 * sin(time * 4.0 + s * 0.7)
				_star(sc, 23.0 * pop, gold, gold_dark, 2.5)
			else:
				_star(sc, 23.0, card_deep, line, 2.5)
		var star_note := "3 stars: finish with 4+ reputation   ·   2 stars: 2+ reputation"
		if bool(result_info.get("new_best", false)):
			star_note = "New best!  " + star_note
		_text_c(cx, p.position.y + 172.0, star_note, 10, coral_dark if bool(result_info.get("new_best", false)) else muted)
		var rows := [
			["Coins earned", "%d / %d" % [game.total_earned, game.target]],
			["Orders served", str(game.served)],
			["Orders expired", str(game.expired_orders)],
			["Days used", "%d / %d" % [game.day, game.day_limit]],
			["Items gone stale", str(game.wasted)],
		]
		var y := p.position.y + 200.0
		for row in rows:
			_text(p.position.x + 64.0, y, row[0], 13, muted)
			_text_r(p.end.x - 64.0, y, row[1], 14, ink)
			y += 25.0
		var primary_label := "Next chapter →"
		var primary_action := "next_chapter"
		if is_last:
			primary_label = "Play endless mode"
			primary_action = "endless"
		_button(Rect2(cx - 150.0, p.position.y + 332.0, 300.0, 46.0), primary_label, true, primary_action, null, 15)
		_button(Rect2(cx - 150.0, p.position.y + 390.0, 142.0, 40.0), "Replay", false, "replay", null, 13)
		_button(Rect2(cx + 8.0, p.position.y + 390.0, 142.0, 40.0), "Menu", false, "menu", null, 13)
		return

	var title := "OUT OF BUSINESS"
	var sub := "Reputation hit zero — the orders stopped trusting you."
	if kind == "endless":
		title = "SHOP CLOSED"
		sub = "Endless run over. Best: %d coins." % store.endless_best
		if bool(result_info.get("new_best", false)):
			sub = "New endless best: %d coins!" % store.endless_best
	elif String(result_info.get("reason", "rep")) == "time":
		title = "TIME'S UP"
		sub = "The day limit arrived — %d of %d coins earned." % [game.total_earned, game.target]
	_text_c(cx, p.position.y + 58.0, title, 28, coral_dark)
	_text_c(cx, p.position.y + 86.0, sub, 12, muted)
	var rows2 := [
		["Coins earned", "%d / %d" % [game.total_earned, game.target] if game.target > 0 else str(game.total_earned)],
		["Orders served", str(game.served)],
		["Orders expired", str(game.expired_orders)],
		["Days survived", str(game.day)],
		["Items gone stale", str(game.wasted)],
	]
	var y2 := p.position.y + 134.0
	for row in rows2:
		_text(p.position.x + 64.0, y2, row[0], 13, muted)
		_text_r(p.end.x - 64.0, y2, row[1], 14, ink)
		y2 += 25.0
	var p_label := "Try again"
	if kind == "endless":
		p_label = "Play again"
	_button(Rect2(cx - 150.0, p.position.y + 290.0, 300.0, 46.0), p_label, true, "replay", null, 15)
	_button(Rect2(cx - 150.0, p.position.y + 348.0, 300.0, 40.0), "Main menu", false, "menu", null, 13)


# ---- little vector icons --------------------------------------------------

func _coin(c: Vector2, r: float) -> void:
	draw_circle(c, r, gold)
	draw_circle(c, r * 0.74, gold.lightened(0.22))
	draw_arc(c, r * 0.74, 0.0, TAU, 24, gold_dark, maxf(1.2, r * 0.16), true)


func _lock(c: Vector2, s: float, col: Color) -> void:
	draw_arc(c + Vector2(0, -s * 0.2), s * 0.34, PI, TAU, 18, col, maxf(2.0, s * 0.16), true)
	draw_style_box(_sb(col, int(s * 0.24)), Rect2(c.x - s * 0.48, c.y - s * 0.12, s * 0.96, s * 0.8))


func _icon(idx: int, c: Vector2, r: float, alpha: float = 1.0) -> void:
	var rec = game.RECIPES[idx]
	var col: Color = Color(rec.color, alpha)
	var idark: Color = Color(rec.color.darkened(0.3), alpha)
	var light: Color = Color(rec.color.lightened(0.35), alpha)
	match String(rec.id):
		"loaf":
			draw_set_transform(c, 0.0, Vector2(1.22, 0.86))
			draw_circle(Vector2.ZERO, r * 0.82, col)
			draw_circle(Vector2(-r * 0.18, -r * 0.22), r * 0.42, light)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for i in range(-1, 2):
				var lx := c.x + i * r * 0.36
				draw_line(Vector2(lx - r * 0.12, c.y - r * 0.2), Vector2(lx + r * 0.12, c.y + r * 0.1), idark, maxf(1.4, r * 0.11), true)
		"cookie":
			draw_circle(c, r * 0.86, col)
			draw_circle(c + Vector2(-r * 0.3, -r * 0.24), r * 0.14, idark)
			draw_circle(c + Vector2(r * 0.28, -r * 0.1), r * 0.15, idark)
			draw_circle(c + Vector2(-r * 0.04, r * 0.3), r * 0.14, idark)
			draw_circle(c + Vector2(r * 0.32, r * 0.32), r * 0.1, idark)
		"croissant":
			draw_set_transform(c + Vector2(0, r * 0.1), deg_to_rad(-35.0), Vector2.ONE)
			draw_arc(Vector2.ZERO, r * 0.52, deg_to_rad(35.0), deg_to_rad(325.0), 24, col, r * 0.6, true)
			for a in [75.0, 115.0, 155.0, 205.0, 245.0, 285.0]:
				var d := Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a)))
				draw_line(d * r * 0.34, d * r * 0.74, idark, maxf(1.2, r * 0.09), true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"muffin":
			var pts := PackedVector2Array([
				c + Vector2(-r * 0.52, r * 0.02), c + Vector2(r * 0.52, r * 0.02),
				c + Vector2(r * 0.36, r * 0.8), c + Vector2(-r * 0.36, r * 0.8)])
			draw_colored_polygon(pts, Color(0.7, 0.53, 0.37, alpha))
			draw_circle(c + Vector2(0, -r * 0.18), r * 0.6, col)
			draw_circle(c + Vector2(-r * 0.26, r * 0.02), r * 0.34, col)
			draw_circle(c + Vector2(r * 0.26, r * 0.02), r * 0.34, col)
			draw_circle(c + Vector2(-r * 0.18, -r * 0.28), r * 0.1, idark)
			draw_circle(c + Vector2(r * 0.22, -r * 0.12), r * 0.1, idark)
			draw_circle(c + Vector2(0, r * 0.06), r * 0.09, idark)
		"cinnamon":
			draw_circle(c, r * 0.9, light)
			draw_arc(c, r * 0.9, 0.0, TAU, 32, idark, maxf(1.5, r * 0.13), true)
			draw_arc(c, r * 0.58, 0.4, 4.4, 24, idark, maxf(1.5, r * 0.13), true)
			draw_arc(c, r * 0.28, 1.5, 5.6, 16, idark, maxf(1.5, r * 0.13), true)
		_:
			draw_circle(c, r * 0.85, col)
