class_name HadesHud
extends Control

# ==============================================================================
# 《일곱 번째 불씨》 Minimal Hades-Style HUD & Interactive Overlays
# - ZERO DNF/Arcade Clutter (No Combo Counter, No S-Rank, No Ring Menu, No Striker)
# - Bottom-Left Crisp Status Cluster (Portrait, HP, Death Defiance, Dash, Cast, Wrath)
# - Left Edge Active Boon Column, Top-Right Chamber/Gold/Darkness, Top-Center Boss Bar
# - Interactive Overlays: Title, Boon 3-Card Choice, Pom Upgrade, Ferryman Shop,
#   Mirror of Embers, Leon Armory Sheet, Controls, Pause, Run Summary
# ==============================================================================

signal start_game_pressed
signal quit_game_pressed
signal boon_selected(card: Dictionary)
signal pom_selected(boon_id: String)
signal shop_item_bought(item_id: String)
signal mirror_upgrade_bought(upg_id: String)
signal overlay_closed
signal return_to_hub_pressed
signal resume_pressed

var ui_font: Font = null
var title_font: Font = null
var title_art: Texture2D = null
var hero_portrait: Texture2D = null

var active_overlay: String = "title" # none, title, boon, pom, shop, mirror, armory, controls, pause, summary
var overlay_data: Dictionary = {}
var click_rects: Array[Dictionary] = [] # {"rect": Rect2, "action": String, "payload": Variant}
var hovered_idx: int = -1

# Live references updated by HadesMain
var run_state: HadesRunState = null
var player: HadesPlayer = null
var arena: HadesArena = null
var combat: HadesCombat = null
var toast_text: String = ""
var toast_timer: float = 0.0
var anim_t: float = 0.0

func setup(p_ui_font: Font, p_title_font: Font, p_run: HadesRunState, p_player: HadesPlayer, p_arena: HadesArena, p_combat: HadesCombat) -> void:
	ui_font = p_ui_font
	title_font = p_title_font
	run_state = p_run
	player = p_player
	arena = p_arena
	combat = p_combat
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_load_textures()

func _load_textures() -> void:
	for p: String in ["res://assets/art/title_clean.png", "res://assets/art/title_cover_clean.png", "res://assets/art/title_key_art.png"]:
		if ResourceLoader.exists(p):
			var r: Resource = load(p)
			if r is Texture2D:
				title_art = r as Texture2D
				break
	var hp_path: String = "res://assets/art/anim/paladin_4.png"
	if ResourceLoader.exists(hp_path):
		var r2: Resource = load(hp_path)
		if r2 is Texture2D:
			hero_portrait = r2 as Texture2D

func show_toast(msg: String, dur: float = 2.4) -> void:
	toast_text = msg
	toast_timer = dur

func open_overlay(kind: String, data: Dictionary = {}) -> void:
	active_overlay = kind
	overlay_data = data
	hovered_idx = -1
	mouse_filter = Control.MOUSE_FILTER_IGNORE if kind == "none" else Control.MOUSE_FILTER_STOP
	queue_redraw()

func is_blocking_gameplay() -> bool:
	return active_overlay != "none"

func _process(dt: float) -> void:
	anim_t += dt
	if toast_timer > 0.0:
		toast_timer = maxf(0.0, toast_timer - dt)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if active_overlay == "none":
		return
	if event is InputEventMouseMotion:
		var mp: Vector2 = (event as InputEventMouseMotion).position
		hovered_idx = -1
		for i: int in range(click_rects.size()):
			var r: Rect2 = click_rects[i]["rect"] as Rect2
			if r.has_point(mp):
				hovered_idx = i
				break
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var mp: Vector2 = mb.position
			for item: Dictionary in click_rects:
				var r: Rect2 = item["rect"] as Rect2
				if r.has_point(mp):
					_dispatch_click(str(item["action"]), item["payload"])
					accept_event()
					return

func handle_overlay_key(keycode: Key) -> bool:
	if active_overlay == "none":
		return false
	if keycode == KEY_ESCAPE:
		if active_overlay == "pause":
			resume_pressed.emit()
			return true
		if active_overlay == "controls":
			open_overlay("title" if not run_state.run_active and arena.is_hub and overlay_data.get("from_title", false) else "none")
			return true
		if active_overlay == "shop" or active_overlay == "mirror" or active_overlay == "armory":
			overlay_closed.emit()
			return true
	if active_overlay == "boon":
		var choices: Array = overlay_data.get("choices", []) as Array
		var pick_i: int = -1
		if keycode == KEY_1:
			pick_i = 0
		elif keycode == KEY_2:
			pick_i = 1
		elif keycode == KEY_3:
			pick_i = 2
		if pick_i >= 0 and pick_i < choices.size():
			boon_selected.emit(choices[pick_i] as Dictionary)
			return true
	elif active_overlay == "pom":
		var choices_p: Array = overlay_data.get("choices", []) as Array
		var pick_p: int = -1
		if keycode == KEY_1:
			pick_p = 0
		elif keycode == KEY_2:
			pick_p = 1
		elif keycode == KEY_3:
			pick_p = 2
		if pick_p >= 0 and pick_p < choices_p.size():
			var c: Dictionary = choices_p[pick_p] as Dictionary
			pom_selected.emit(str(c["boon_id"]))
			return true
	elif active_overlay == "title" and (keycode == KEY_ENTER or keycode == KEY_SPACE):
		start_game_pressed.emit()
		return true
	elif active_overlay == "ending" and (keycode == KEY_ENTER or keycode == KEY_SPACE):
		var beat: int = int(overlay_data.get("beat", 0))
		if beat < 2:
			overlay_data["beat"] = beat + 1
			queue_redraw()
		else:
			return_to_hub_pressed.emit()
		return true
	return false

func _dispatch_click(action: String, payload: Variant) -> void:
	match action:
		"start_game":
			start_game_pressed.emit()
		"open_controls":
			open_overlay("controls", {"from_title": active_overlay == "title"})
		"quit_game":
			quit_game_pressed.emit()
		"close_controls":
			if bool(overlay_data.get("from_title", false)):
				open_overlay("title")
			else:
				overlay_closed.emit()
		"pick_boon":
			boon_selected.emit(payload as Dictionary)
		"pick_pom":
			pom_selected.emit(str(payload))
		"buy_shop":
			shop_item_bought.emit(str(payload))
		"buy_mirror":
			mirror_upgrade_bought.emit(str(payload))
		"close_overlay":
			overlay_closed.emit()
		"resume":
			resume_pressed.emit()
		"return_hub":
			return_to_hub_pressed.emit()
		"next_ending_beat":
			var b_cur: int = int(overlay_data.get("beat", 0))
			if b_cur < 2:
				overlay_data["beat"] = b_cur + 1
				queue_redraw()
			else:
				return_to_hub_pressed.emit()

func _draw() -> void:
	click_rects.clear()
	var vs: Vector2 = get_viewport_rect().size
	if active_overlay == "title":
		_draw_title(vs)
		return
	if run_state != null and player != null and arena != null and combat != null:
		_draw_gameplay_hud(vs)
	match active_overlay:
		"boon":
			_draw_boon_overlay(vs)
		"pom":
			_draw_pom_overlay(vs)
		"shop":
			_draw_shop_overlay(vs)
		"mirror":
			_draw_mirror_overlay(vs)
		"armory":
			_draw_armory_overlay(vs)
		"controls":
			_draw_controls_overlay(vs)
		"pause":
			_draw_pause_overlay(vs)
		"summary":
			_draw_summary_overlay(vs)
		"ending":
			_draw_ending_overlay(vs)

func _add_button(rect: Rect2, label: String, action: String, payload: Variant, accent: Color, sub_text: String = "") -> void:
	var idx: int = click_rects.size()
	click_rects.append({"rect": rect, "action": action, "payload": payload})
	var is_hov: bool = (idx == hovered_idx)
	var bg: Color = Color(0.13, 0.10, 0.12, 0.96) if is_hov else Color(0.07, 0.06, 0.08, 0.92)
	var bd: Color = Color(accent.r * 1.1, accent.g * 1.1, accent.b * 1.1, 0.95) if is_hov else Color(accent.r, accent.g, accent.b, 0.45)
	draw_rect(Rect2(rect.position + Vector2(3.0, 4.0), rect.size), Color(0.0, 0.0, 0.0, 0.48))
	draw_rect(rect, bg)
	draw_rect(rect, bd, false, 2.0 if is_hov else 1.2)
	var inner: Rect2 = Rect2(rect.position + Vector2(4.0, 4.0), rect.size - Vector2(8.0, 8.0))
	draw_rect(inner, Color(accent.r, accent.g, accent.b, 0.24 if is_hov else 0.12), false, 1.0)
	if is_hov:
		draw_rect(Rect2(rect.position.x, rect.position.y + 6.0, 4.0, rect.size.y - 12.0), accent)
	if ui_font != null:
		var ly: float = rect.position.y + rect.size.y * (0.46 if sub_text != "" else 0.62)
		draw_string(ui_font, Vector2(rect.position.x + 12.0, ly), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 24.0, 17, Color(1.0, 0.95, 0.86) if is_hov else Color(0.88, 0.85, 0.80))
		if sub_text != "":
			draw_string(ui_font, Vector2(rect.position.x + 12.0, ly + 22.0), sub_text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 24.0, 13, accent)

# ==============================================================================
# TITLE SCREEN
# ==============================================================================

func _draw_title(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.04, 0.03, 0.05))
	if title_art != null:
		draw_texture_rect(title_art, Rect2(Vector2.ZERO, vs), false, Color(0.92, 0.88, 0.86, 0.86))
	# Smooth horizontal gradient fade from left menu panel into the pixel key art (no sharp seam!)
	var slices: int = 16
	for s_i: int in range(slices):
		var u: float = float(s_i) / float(slices)
		var x0: float = vs.x * 0.58 * u
		var sw: float = (vs.x * 0.58) / float(slices) + 1.0
		var a_g: float = pow(1.0 - u, 1.45) * 0.90
		draw_rect(Rect2(x0, 0.0, sw, vs.y), Color(0.03, 0.02, 0.04, a_g))
	for ei: int in range(18):
		var ex: float = fmod(float(ei) * 97.0 + anim_t * (18.0 + float(ei % 4) * 7.0), vs.x)
		var ey: float = vs.y - fmod(float(ei) * 61.0 + anim_t * (28.0 + float(ei % 5) * 9.0), vs.y)
		var ea: float = 0.25 + 0.25 * sin(anim_t * 3.0 + float(ei))
		draw_rect(Rect2(ex, ey, 3.0, 3.0), Color(1.0, 0.62, 0.22, ea))

	var tf: Font = title_font if title_font != null else ui_font
	if tf != null:
		draw_string(tf, Vector2(76.0, 210.0), "일곱 번째 불씨", HORIZONTAL_ALIGNMENT_LEFT, 540.0, 56, Color(0.98, 0.88, 0.66))
	if ui_font != null:
		draw_string(ui_font, Vector2(80.0, 248.0), "THE SEVENTH EMBER", HORIZONTAL_ALIGNMENT_LEFT, 420.0, 15, Color(0.88, 0.48, 0.24))
		draw_line(Vector2(80.0, 266.0), Vector2(360.0, 266.0), Color(0.88, 0.52, 0.24, 0.45), 1.5)
		draw_string(ui_font, Vector2(80.0, 302.0), "성기사 레온  —  태양의 대검", HORIZONTAL_ALIGNMENT_LEFT, 420.0, 16, Color(0.84, 0.80, 0.76))

	_add_button(Rect2(76.0, 364.0, 300.0, 54.0), "안식처로", "start_game", null, Color(0.96, 0.54, 0.22))
	_add_button(Rect2(76.0, 432.0, 300.0, 46.0), "조작법", "open_controls", null, Color(0.72, 0.70, 0.68))
	_add_button(Rect2(76.0, 492.0, 300.0, 46.0), "종료", "quit_game", null, Color(0.72, 0.34, 0.32))

	if ui_font != null and run_state != null:
		var stat_str: String = "원정 %d회   ·   최고 %d번 방   ·   잿빛 정수 %d" % [run_state.runs_attempted, run_state.best_chamber, run_state.darkness]
		draw_string(ui_font, Vector2(78.0, vs.y - 40.0), stat_str, HORIZONTAL_ALIGNMENT_LEFT, 520.0, 13, Color(0.62, 0.58, 0.62))

# ==============================================================================
# MINIMAL HADES IN-GAME HUD
# ==============================================================================

func _draw_gameplay_hud(vs: Vector2) -> void:
	# 1) BOTTOM-LEFT: Hero Portrait, HP, Death Defiance, Dash, Cast Bloodstones, Wrath
	var bx: float = 24.0
	var by: float = vs.y - 126.0
	draw_rect(Rect2(bx, by, 354.0, 102.0), Color(0.05, 0.04, 0.07, 0.82))
	draw_rect(Rect2(bx, by, 354.0, 102.0), Color(0.85, 0.62, 0.30, 0.55), false, 1.5)

	# Portrait cropped cleanly on Leon's face & upper armor (from paladin_4.png)
	var port_r: Rect2 = Rect2(bx + 10.0, by + 10.0, 68.0, 68.0)
	draw_rect(port_r, Color(0.11, 0.09, 0.14))
	if hero_portrait != null:
		var ts: Vector2 = hero_portrait.get_size()
		var src_r: Rect2 = Rect2(ts.x * 0.22, ts.y * 0.02, ts.x * 0.58, ts.y * 0.58)
		draw_texture_rect_region(hero_portrait, port_r, src_r)
	draw_rect(port_r, Color(1.0, 0.84, 0.40, 0.90), false, 2.0)

	# HP Bar
	var bar_x: float = bx + 90.0
	var bar_w: float = 248.0
	var hp_ratio: float = clampf(run_state.hp / maxf(1.0, run_state.max_hp), 0.0, 1.0)
	draw_rect(Rect2(bar_x, by + 12.0, bar_w, 22.0), Color(0.12, 0.05, 0.07))
	draw_rect(Rect2(bar_x, by + 12.0, bar_w * hp_ratio, 22.0), Color(0.88, 0.18, 0.24))
	draw_rect(Rect2(bar_x, by + 12.0, bar_w, 22.0), Color(1.0, 0.78, 0.52, 0.45), false, 1.2)
	if ui_font != null:
		draw_string(ui_font, Vector2(bar_x + 8.0, by + 29.0), "%d / %d" % [int(ceilf(run_state.hp)), int(roundf(run_state.max_hp))], HORIZONTAL_ALIGNMENT_LEFT, 140.0, 14, Color.WHITE)

	# Death Defiance golden pips (right side of HP bar)
	for dd: int in range(run_state.death_defiances_max):
		var px: float = bar_x + bar_w - 14.0 - float(dd) * 20.0
		var py: float = by + 23.0
		var alive_pip: bool = dd < run_state.death_defiances_left
		draw_circle(Vector2(px, py), 6.5, Color(1.0, 0.84, 0.28) if alive_pip else Color(0.24, 0.20, 0.22))
		draw_arc(Vector2(px, py), 6.5, 0.0, TAU, 16, Color(1.0, 0.96, 0.80, 0.8), 1.2)

	# Dash Charges (Cyan/Gold diamonds) + Cast Bloodstones (Ruby diamonds)
	var row_y: float = by + 48.0
	if ui_font != null:
		draw_string(ui_font, Vector2(bar_x, row_y + 5.0), "대시", HORIZONTAL_ALIGNMENT_LEFT, 40.0, 12, Color(0.86, 0.88, 0.94))
	for di: int in range(player.max_dash_charges):
		var dp: Vector2 = Vector2(bar_x + 44.0 + float(di) * 20.0, row_y)
		var filled: bool = di < player.dash_charges
		var col_d: Color = Color(0.45, 0.92, 1.0) if filled else Color(0.24, 0.26, 0.32)
		draw_colored_polygon(PackedVector2Array([
			dp + Vector2(0.0, -7.0), dp + Vector2(7.0, 0.0), dp + Vector2(0.0, 7.0), dp + Vector2(-7.0, 0.0)
		]), col_d)

	var cast_x: float = bar_x + 132.0
	if ui_font != null:
		draw_string(ui_font, Vector2(cast_x, row_y + 5.0), "혈석", HORIZONTAL_ALIGNMENT_LEFT, 40.0, 12, Color(1.0, 0.72, 0.76))
	for ci: int in range(player.max_cast_ammo):
		var cp: Vector2 = Vector2(cast_x + 44.0 + float(ci) * 20.0, row_y)
		var filled_c: bool = ci < player.cast_ammo
		var col_c: Color = Color(1.0, 0.26, 0.38) if filled_c else Color(0.28, 0.18, 0.22)
		draw_colored_polygon(PackedVector2Array([
			cp + Vector2(0.0, -7.0), cp + Vector2(6.5, 0.0), cp + Vector2(0.0, 7.0), cp + Vector2(-6.5, 0.0)
		]), col_c)

	# Wrath Gauge (F)
	var wy: float = by + 68.0
	var wr_ratio: float = clampf(run_state.wrath / maxf(1.0, run_state.max_wrath), 0.0, 1.0)
	draw_rect(Rect2(bar_x, wy, bar_w, 12.0), Color(0.12, 0.10, 0.14))
	var wr_col: Color = Color(1.0, 0.80, 0.24) if run_state.wrath >= 50.0 else Color(0.84, 0.48, 0.20)
	draw_rect(Rect2(bar_x, wy, bar_w * wr_ratio, 12.0), wr_col)
	draw_line(Vector2(bar_x + bar_w * 0.5, wy), Vector2(bar_x + bar_w * 0.5, wy + 12.0), Color(0.05, 0.04, 0.06), 2.0)
	if ui_font != null:
		var wr_lbl: String = "[F] 분노 해방 준비" if run_state.wrath >= 50.0 else "불씨 게이지 %d%%" % int(run_state.wrath)
		draw_string(ui_font, Vector2(bar_x, wy + 26.0), wr_lbl, HORIZONTAL_ALIGNMENT_LEFT, 240.0, 12, Color(1.0, 0.90, 0.44) if run_state.wrath >= 50.0 else Color(0.84, 0.82, 0.88))
		draw_string(ui_font, Vector2(bx + 10.0, by + 95.0), "성기사 레온", HORIZONTAL_ALIGNMENT_LEFT, 82.0, 12, Color(1.0, 0.90, 0.54))

	# 2) LEFT EDGE: Clean Vertical Column of Active Boons
	var by_boon: float = 110.0
	var pats: Dictionary = HadesData.get_patrons()
	for i: int in range(mini(6, run_state.boons.size())):
		var b: Dictionary = run_state.boons[i]
		var pid: String = str(b["patron"])
		var pcol: Color = (pats[pid] as Dictionary)["col"] as Color if pats.has(pid) else Color(1.0, 0.82, 0.36)
		var r: Rect2 = Rect2(20.0, by_boon + float(i) * 44.0, 178.0, 36.0)
		draw_rect(r, Color(0.06, 0.05, 0.09, 0.78))
		draw_rect(Rect2(r.position.x, r.position.y, 4.0, r.size.y), pcol)
		draw_rect(r, Color(pcol.r, pcol.g, pcol.b, 0.42), false, 1.0)
		if ui_font != null:
			draw_string(ui_font, Vector2(r.position.x + 12.0, r.position.y + 15.0), str(b["name"]), HORIZONTAL_ALIGNMENT_LEFT, 130.0, 13, b["rarity_col"] as Color)
			draw_string(ui_font, Vector2(r.position.x + 12.0, r.position.y + 30.0), "%s · Lv.%d" % [_slot_kr(str(b["slot"])), int(b["level"])], HORIZONTAL_ALIGNMENT_LEFT, 150.0, 11, Color(0.76, 0.75, 0.80))

	# 3) TOP-RIGHT: Chamber Indicator, Region Progress Track (●─●─◈─☠) & Currencies
	var tr_w: float = 296.0
	var tr_h: float = 64.0 if arena.is_hub else 86.0
	var tr_r: Rect2 = Rect2(vs.x - tr_w - 20.0, 18.0, tr_w, tr_h)
	draw_rect(tr_r, Color(0.05, 0.04, 0.08, 0.84))
	draw_rect(tr_r, Color(0.85, 0.62, 0.30, 0.50), false, 1.2)
	if ui_font != null:
		var loc_txt: String = "잿빛 안식처 (거점)" if arena.is_hub else "%d-%d · %s" % [run_state.region_idx + 1, run_state.chamber_in_region, str(arena.region.get("name", ""))]
		draw_string(ui_font, Vector2(tr_r.position.x + 14.0, tr_r.position.y + 24.0), loc_txt, HORIZONTAL_ALIGNMENT_LEFT, tr_w - 24.0, 15, Color(1.0, 0.90, 0.68))
		var cur_txt: String = "금화 %dG    |    잿빛 정수 %d" % [run_state.gold, run_state.darkness]
		draw_string(ui_font, Vector2(tr_r.position.x + 14.0, tr_r.position.y + 48.0), cur_txt, HORIZONTAL_ALIGNMENT_LEFT, tr_w - 24.0, 13, Color(1.0, 0.84, 0.34))
		if not arena.is_hub:
			var ch_tot: int = int(arena.region.get("chambers", 4))
			var ny: float = tr_r.position.y + 70.0
			var nx0: float = tr_r.position.x + 26.0
			var step_x: float = 52.0
			for ci: int in range(ch_tot):
				var nx: float = nx0 + float(ci) * step_x
				if ci < ch_tot - 1:
					var line_c: Color = Color(1.0, 0.78, 0.32, 0.85) if (ci + 1 < run_state.chamber_in_region) else Color(0.36, 0.34, 0.42, 0.75)
					draw_line(Vector2(nx + 7.0, ny), Vector2(nx + step_x - 7.0, ny), line_c, 2.0)
				var is_cur: bool = (ci + 1 == run_state.chamber_in_region)
				var is_done: bool = (ci + 1 < run_state.chamber_in_region)
				var is_boss_n: bool = (ci == ch_tot - 1)
				var ncol: Color = Color(1.0, 0.32, 0.24) if is_boss_n else (Color(1.0, 0.84, 0.34) if is_cur else (Color(0.56, 0.88, 0.56) if is_done else Color(0.38, 0.36, 0.44)))
				var nr: float = 7.5 if is_cur else 5.5
				draw_circle(Vector2(nx, ny), nr, ncol)
				if is_cur:
					draw_arc(Vector2(nx, ny), nr + 3.0, 0.0, TAU, 16, Color(1.0, 0.94, 0.72), 1.5)
			draw_string(ui_font, Vector2(nx0 + float(ch_tot - 1) * step_x + 14.0, ny + 4.0), "군주", HORIZONTAL_ALIGNMENT_LEFT, 48.0, 11, Color(1.0, 0.46, 0.36))

	# 4) TOP-CENTER: Boss Health Bar (only during Boss encounters)
	var boss: Dictionary = combat.get_boss_data()
	if not boss.is_empty():
		var bw: float = 540.0
		var bx_b: float = (vs.x - bw) * 0.5
		var by_b: float = 22.0
		draw_rect(Rect2(bx_b - 12.0, by_b - 8.0, bw + 24.0, 62.0), Color(0.05, 0.03, 0.06, 0.86))
		draw_rect(Rect2(bx_b - 12.0, by_b - 8.0, bw + 24.0, 62.0), Color(1.0, 0.34, 0.22, 0.65), false, 1.5)
		if ui_font != null:
			var p2_tag: String = "  [2페이즈]" if int(boss["phase"]) >= 2 else ""
			draw_string(ui_font, Vector2(bx_b, by_b + 14.0), str(boss["name"]) + p2_tag, HORIZONTAL_ALIGNMENT_CENTER, bw, 17, Color(1.0, 0.88, 0.64))
		var hp_b: float = clampf(float(boss["hp"]) / maxf(1.0, float(boss["max_hp"])), 0.0, 1.0)
		draw_rect(Rect2(bx_b, by_b + 24.0, bw, 16.0), Color(0.12, 0.05, 0.06))
		draw_rect(Rect2(bx_b, by_b + 24.0, bw * hp_b, 16.0), Color(0.92, 0.18, 0.20))
		if float(boss["armor"]) > 0.0:
			var ar_b: float = clampf(float(boss["armor"]) / maxf(1.0, float(boss["max_armor"])), 0.0, 1.0)
			draw_rect(Rect2(bx_b, by_b + 42.0, bw * ar_b, 6.0), Color(1.0, 0.84, 0.22))

	# 5) BOTTOM-RIGHT: Minimal Key Hint Strip
	if ui_font != null:
		var hint: String = "WASD 이동 · 좌클릭 3연격 · 우클릭 방패 도탄 / 홀드 패링·돌진 · Space 대시 · Q 혈석 · F 분노 · E"
		draw_string(ui_font, Vector2(vs.x - 680.0, vs.y - 16.0), hint, HORIZONTAL_ALIGNMENT_RIGHT, 658.0, 12, Color(0.86, 0.84, 0.90, 0.92))

	# 6) CENTER-TOP: Subtle Toast Banner
	if toast_timer > 0.0 and ui_font != null:
		var ta: float = clampf(toast_timer * 1.4, 0.0, 1.0)
		var ty: float = 104.0 if not boss.is_empty() else 36.0
		draw_rect(Rect2((vs.x - 460.0) * 0.5, ty - 22.0, 460.0, 34.0), Color(0.06, 0.04, 0.08, 0.82 * ta))
		draw_string(ui_font, Vector2((vs.x - 440.0) * 0.5, ty), toast_text, HORIZONTAL_ALIGNMENT_CENTER, 440.0, 16, Color(1.0, 0.90, 0.58, ta))

# ==============================================================================
# OVERLAYS: BOON 3-CARD CHOICE, POM, SHOP, MIRROR, ARMORY, PAUSE, SUMMARY
# ==============================================================================

func _draw_boon_overlay(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.03, 0.02, 0.05, 0.78))
	var patron_id: String = str(overlay_data.get("patron_id", "ignis"))
	var pats: Dictionary = HadesData.get_patrons()
	var pat: Dictionary = pats.get(patron_id, {"name": "수호신", "title": "불씨의 축복", "col": Color(1.0, 0.78, 0.30)}) as Dictionary
	var pcol: Color = pat["col"] as Color

	var tf: Font = title_font if title_font != null else ui_font
	if tf != null:
		draw_string(tf, Vector2(0.0, 112.0), str(pat["name"]) + "의 은혜", HORIZONTAL_ALIGNMENT_CENTER, vs.x, 38, pcol)
	if ui_font != null:
		draw_string(ui_font, Vector2(0.0, 144.0), str(pat["title"]) + " — 아래 은혜 중 하나를 선택하세요 (클릭 또는 1 / 2 / 3)", HORIZONTAL_ALIGNMENT_CENTER, vs.x, 15, Color(0.88, 0.86, 0.90))

	var choices: Array = overlay_data.get("choices", []) as Array
	var cw: float = 310.0
	var ch: float = 360.0
	var gap: float = 28.0
	var total_w: float = float(choices.size()) * cw + float(maxi(0, choices.size() - 1)) * gap
	var sx: float = (vs.x - total_w) * 0.5
	var sy: float = 186.0

	for i: int in range(choices.size()):
		var c: Dictionary = choices[i] as Dictionary
		var r: Rect2 = Rect2(sx + float(i) * (cw + gap), sy, cw, ch)
		var rcol: Color = c["rarity_col"] as Color
		var idx: int = click_rects.size()
		click_rects.append({"rect": r, "action": "pick_boon", "payload": c})
		var hov: bool = (idx == hovered_idx)

		draw_rect(r, Color(0.11, 0.09, 0.14, 0.96) if hov else Color(0.07, 0.06, 0.10, 0.94))
		draw_rect(Rect2(r.position.x, r.position.y, cw, 6.0), rcol)
		draw_rect(r, rcol if hov else Color(rcol.r, rcol.g, rcol.b, 0.55), false, 3.0 if hov else 1.5)

		if ui_font != null:
			draw_string(ui_font, Vector2(r.position.x + 18.0, r.position.y + 36.0), "[%d]  %s · %s" % [i + 1, str(c["rarity_name"]), _slot_kr(str(c["slot"]))], HORIZONTAL_ALIGNMENT_LEFT, cw - 36.0, 14, rcol)
			draw_string(ui_font, Vector2(r.position.x + 18.0, r.position.y + 78.0), str(c["name"]), HORIZONTAL_ALIGNMENT_LEFT, cw - 36.0, 23, Color(1.0, 0.96, 0.88))
			draw_line(Vector2(r.position.x + 18.0, r.position.y + 96.0), Vector2(r.position.x + cw - 18.0, r.position.y + 96.0), Color(rcol.r, rcol.g, rcol.b, 0.35), 1.5)
			draw_multiline_string(ui_font, Vector2(r.position.x + 18.0, r.position.y + 132.0), str(c["desc"]), HORIZONTAL_ALIGNMENT_LEFT, cw - 36.0, 16, 4, Color(0.90, 0.89, 0.92))
			var rep: String = str(c.get("replaces", ""))
			if rep != "":
				draw_string(ui_font, Vector2(r.position.x + 18.0, r.position.y + ch - 56.0), "교체: 기존 [" + rep + "] 대체", HORIZONTAL_ALIGNMENT_LEFT, cw - 36.0, 13, Color(1.0, 0.62, 0.36))
			draw_string(ui_font, Vector2(r.position.x + 18.0, r.position.y + ch - 22.0), "클릭하여 은혜 수락", HORIZONTAL_ALIGNMENT_CENTER, cw - 36.0, 14, rcol if hov else Color(0.70, 0.68, 0.76))

func _draw_pom_overlay(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.03, 0.02, 0.05, 0.78))
	var tf: Font = title_font if title_font != null else ui_font
	if tf != null:
		draw_string(tf, Vector2(0.0, 124.0), "힘의 석류 — 은혜 강화", HORIZONTAL_ALIGNMENT_CENTER, vs.x, 36, Color(1.0, 0.32, 0.38))
	var choices: Array = overlay_data.get("choices", []) as Array
	var sy: float = 200.0
	for i: int in range(choices.size()):
		var c: Dictionary = choices[i] as Dictionary
		var r: Rect2 = Rect2((vs.x - 520.0) * 0.5, sy + float(i) * 92.0, 520.0, 76.0)
		var lbl: String = "[%d] %s  (Lv.%d → Lv.%d)" % [i + 1, str(c["name"]), int(c["cur_lv"]), int(c["next_lv"])]
		var sub: String = "효과 수치: %d%s → %d%s" % [int(c["cur_val"]), str(c["unit"]), int(c["next_val"]), str(c["unit"])]
		_add_button(r, lbl, "pick_pom", str(c["boon_id"]), c["rarity_col"] as Color, sub)

func _draw_shop_overlay(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.03, 0.02, 0.05, 0.80))
	var pr: Rect2 = Rect2((vs.x - 620.0) * 0.5, 110.0, 620.0, 480.0)
	draw_rect(pr, Color(0.07, 0.06, 0.10, 0.96))
	draw_rect(pr, Color(1.0, 0.82, 0.28, 0.70), false, 2.0)
	if ui_font != null:
		draw_string(ui_font, Vector2(pr.position.x, pr.position.y + 42.0), "뱃사공의 상점  (보유 금화: %dG)" % run_state.gold, HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, 22, Color(1.0, 0.86, 0.36))

	var items: Array[Dictionary] = [
		{"id": "heal", "name": "성배 회복 (+45% 체력)", "cost": 45},
		{"id": "heart", "name": "불씨의 심장 (최대 체력 +25)", "cost": 75},
		{"id": "boon", "name": "수호신의 은혜 소환 (3지선다)", "cost": 95},
		{"id": "pom", "name": "힘의 석류 (보유 은혜 +1 Lv)", "cost": 65},
		{"id": "revive", "name": "불씨의 서약 (죽음 저항 +1 회복)", "cost": 160}
	]
	for i: int in range(items.size()):
		var it: Dictionary = items[i]
		var iid: String = str(it["id"])
		var cost: int = int(it["cost"])
		var can_buy: bool = run_state.gold >= cost and (iid != "pom" or not run_state.boons.is_empty()) and (iid != "revive" or run_state.death_defiances_left < run_state.death_defiances_max)
		var r: Rect2 = Rect2(pr.position.x + 40.0, pr.position.y + 72.0 + float(i) * 66.0, pr.size.x - 80.0, 56.0)
		var sub_txt: String = "이미 최대치" if (iid == "revive" and run_state.death_defiances_left >= run_state.death_defiances_max) else ("%dG" % cost)
		_add_button(r, str(it["name"]), "buy_shop", iid, Color(1.0, 0.84, 0.30) if can_buy else Color(0.42, 0.40, 0.46), sub_txt)

	_add_button(Rect2(pr.position.x + 190.0, pr.position.y + pr.size.y - 68.0, 240.0, 46.0), "상점 닫기 (ESC)", "close_overlay", null, Color(0.72, 0.72, 0.80))

func _draw_mirror_overlay(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.03, 0.02, 0.05, 0.82))
	var pr: Rect2 = Rect2((vs.x - 680.0) * 0.5, 86.0, 680.0, 540.0)
	draw_rect(pr, Color(0.07, 0.05, 0.11, 0.96))
	draw_rect(pr, Color(0.76, 0.44, 1.0, 0.75), false, 2.0)
	if ui_font != null:
		draw_string(ui_font, Vector2(pr.position.x, pr.position.y + 42.0), "불씨의 거울 — 영구 강화 (보유 잿빛 정수: %d)" % run_state.darkness, HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, 21, Color(0.84, 0.58, 1.0))

	var upgs: Array[Dictionary] = HadesData.get_mirror_upgrades()
	for i: int in range(upgs.size()):
		var u: Dictionary = upgs[i]
		var uid: String = str(u["id"])
		var lv: int = run_state.get_mirror_level(uid)
		var mx: int = int(u["max_lv"])
		var cost: int = run_state.get_mirror_cost(u)
		var maxed: bool = lv >= mx
		var sub: String = "최대 강화 완료" if maxed else ("%s  |  비용: 잿빛 정수 %d" % [str(u["desc"]), cost])
		var r: Rect2 = Rect2(pr.position.x + 36.0, pr.position.y + 76.0 + float(i) * 76.0, pr.size.x - 72.0, 64.0)
		var col: Color = Color(0.55, 0.90, 0.55) if maxed else (Color(0.80, 0.52, 1.0) if run_state.darkness >= cost else Color(0.44, 0.42, 0.48))
		_add_button(r, "%s  (Lv.%d / %d)" % [str(u["name"]), lv, mx], "buy_mirror", uid, col, sub)

	_add_button(Rect2(pr.position.x + 220.0, pr.position.y + pr.size.y - 64.0, 240.0, 44.0), "닫기 (ESC)", "close_overlay", null, Color(0.76, 0.74, 0.82))

func _draw_armory_overlay(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.03, 0.02, 0.05, 0.82))
	var pr: Rect2 = Rect2((vs.x - 660.0) * 0.5, 100.0, 660.0, 500.0)
	draw_rect(pr, Color(0.08, 0.06, 0.09, 0.96))
	draw_rect(pr, Color(1.0, 0.82, 0.36, 0.75), false, 2.0)
	if ui_font != null:
		draw_string(ui_font, Vector2(pr.position.x, pr.position.y + 44.0), "성기사 레온 — 무장 기록", HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, 22, Color(0.96, 0.84, 0.52))
		var lines: Array[String] = [
			"대검 3연격 [좌클릭]  —  3타 강타 및 대시 직후 돌진 베기",
			"방패 투척 [우클릭]  —  전방 관통 후 되돌아오는 성광 방패",
			"회피 대시 [Space]   —  짧은 무적 및 적 투사체 돌파",
			"혈석 시전 [Q]       —  적에게 박혀 피해 +25%, 처치 시 회수",
			"불씨 해방 [F]       —  게이지 50% 이상 시 수호신 가호 발동",
			"저주 공명           —  서로 다른 저주 2종 중첩 시 피해 +30%"
		]
		for i: int in range(lines.size()):
			draw_string(ui_font, Vector2(pr.position.x + 42.0, pr.position.y + 108.0 + float(i) * 44.0), lines[i], HORIZONTAL_ALIGNMENT_LEFT, pr.size.x - 84.0, 15, Color(0.88, 0.86, 0.84))
	_add_button(Rect2(pr.position.x + 210.0, pr.position.y + pr.size.y - 68.0, 240.0, 46.0), "닫기", "close_overlay", null, Color(0.92, 0.76, 0.38))

func _draw_controls_overlay(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.03, 0.02, 0.05, 0.84))
	var pr: Rect2 = Rect2((vs.x - 620.0) * 0.5, 110.0, 620.0, 470.0)
	draw_rect(pr, Color(0.07, 0.06, 0.10, 0.96))
	draw_rect(pr, Color(0.66, 0.78, 0.96, 0.70), false, 2.0)
	if ui_font != null:
		draw_string(ui_font, Vector2(pr.position.x, pr.position.y + 44.0), "조작법 및 하데스 전투 가이드", HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, 22, Color(0.86, 0.92, 1.0))
		var rows: Array[String] = [
			"WASD : 360° 자유 이동",
			"마우스 이동 : 공격·방패·혈석 조준",
			"좌클릭 : 대검 3연격 (대시 직후 입력 시 대시 공격!)",
			"우클릭 : 부메랑 방패 투척 (관통 후 복귀)",
			"Space / Shift : 무적 대시 (연속 2회 충전)",
			"Q : 혈석 시전 (박힌 적 피해 +25%, 처치 시 회수)",
			"F : 불씨의 분노 (게이지 50% 이상)",
			"E : 은혜 수령 / 방 이동 문 열기 / 안식처 제단·거울",
			"1 / 2 / 3 : 은혜·석류 카드 빠른 선택   |   ESC : 일시정지"
		]
		for i: int in range(rows.size()):
			draw_string(ui_font, Vector2(pr.position.x + 42.0, pr.position.y + 96.0 + float(i) * 34.0), rows[i], HORIZONTAL_ALIGNMENT_LEFT, pr.size.x - 84.0, 15, Color(0.90, 0.90, 0.94))
	_add_button(Rect2(pr.position.x + 190.0, pr.position.y + pr.size.y - 68.0, 240.0, 46.0), "돌아가기", "close_controls", null, Color(0.66, 0.78, 0.96))

func _draw_pause_overlay(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.02, 0.04, 0.76))
	var pr: Rect2 = Rect2((vs.x - 360.0) * 0.5, 200.0, 360.0, 300.0)
	draw_rect(pr, Color(0.08, 0.06, 0.10, 0.96))
	draw_rect(pr, Color(1.0, 0.78, 0.34, 0.65), false, 2.0)
	if ui_font != null:
		draw_string(ui_font, Vector2(pr.position.x, pr.position.y + 46.0), "일시정지", HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, 24, Color(1.0, 0.90, 0.64))
	_add_button(Rect2(pr.position.x + 40.0, pr.position.y + 84.0, 280.0, 48.0), "계속하기 (ESC)", "resume", null, Color(1.0, 0.78, 0.34))
	_add_button(Rect2(pr.position.x + 40.0, pr.position.y + 148.0, 280.0, 48.0), "안식처로 귀환", "return_hub", null, Color(0.76, 0.48, 1.0))
	_add_button(Rect2(pr.position.x + 40.0, pr.position.y + 212.0, 280.0, 48.0), "게임 종료", "quit_game", null, Color(0.84, 0.32, 0.32))

func _draw_summary_overlay(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.01, 0.03, 0.84))
	var victory: bool = bool(overlay_data.get("victory", false))
	var col: Color = Color(1.0, 0.82, 0.30) if victory else Color(0.95, 0.28, 0.28)
	var pr: Rect2 = Rect2((vs.x - 560.0) * 0.5, 130.0, 560.0, 440.0)
	draw_rect(pr, Color(0.07, 0.05, 0.09, 0.96))
	draw_rect(pr, col, false, 2.5)
	var tf: Font = title_font if title_font != null else ui_font
	if tf != null:
		draw_string(tf, Vector2(pr.position.x, pr.position.y + 56.0), "심연 정복 완료!" if victory else "불씨가 꺼졌습니다", HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, 34, col)
	if ui_font != null:
		var mins: int = int(run_state.run_time_sec / 60.0)
		var secs: int = int(run_state.run_time_sec) % 60
		var stats: Array[String] = [
			"도달 방: %d번 방 (%s)" % [run_state.total_chamber, str(arena.region.get("name", ""))],
			"처치한 적: %d체" % run_state.kills_in_run,
			"원정 시간: %02d분 %02d초" % [mins, secs],
			"획득한 잿빛 정수: +%d (불씨의 거울에서 영구 강화!)" % run_state.run_darkness_earned,
			"보유한 수호신의 은혜: %d종" % run_state.boons.size()
		]
		for i: int in range(stats.size()):
			draw_string(ui_font, Vector2(pr.position.x + 48.0, pr.position.y + 118.0 + float(i) * 38.0), stats[i], HORIZONTAL_ALIGNMENT_LEFT, pr.size.x - 96.0, 16, Color(0.92, 0.90, 0.94))
	_add_button(Rect2(pr.position.x + 140.0, pr.position.y + pr.size.y - 78.0, 280.0, 52.0), "안식처로 귀환", "return_hub", null, col)

func _draw_ending_overlay(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.03, 0.02, 0.04, 0.94))
	# Warm sunrise ember wash across top & drifting embers
	for ei: int in range(28):
		var ex: float = fmod(float(ei) * 83.0 + anim_t * (14.0 + float(ei % 4) * 5.0), vs.x)
		var ey: float = vs.y - fmod(float(ei) * 53.0 + anim_t * (26.0 + float(ei % 5) * 8.0), vs.y)
		var ea: float = 0.25 + 0.25 * sin(anim_t * 2.5 + float(ei))
		draw_rect(Rect2(ex, ey, 3.0, 3.0), Color(1.0, 0.72, 0.28, ea))

	var beat: int = int(overlay_data.get("beat", 0))
	var tf: Font = title_font if title_font != null else ui_font
	var gold_c: Color = Color(1.0, 0.86, 0.42)

	if beat == 0:
		if tf != null:
			draw_string(tf, Vector2(0.0, vs.y * 0.34), "적룡왕 이그니스가 무너졌습니다", HORIZONTAL_ALIGNMENT_CENTER, vs.x, 40, gold_c)
		if ui_font != null:
			draw_string(ui_font, Vector2(0.0, vs.y * 0.44), "용암의 심장이 서서히 식어가며, 꺼져가던 일곱 번째 불씨가 다시 숨을 쉬기 시작합니다.", HORIZONTAL_ALIGNMENT_CENTER, vs.x, 18, Color(0.92, 0.89, 0.84))
		_add_button(Rect2((vs.x - 240.0) * 0.5, vs.y * 0.62, 240.0, 48.0), "계속  [Space]", "next_ending_beat", null, gold_c)
	elif beat == 1:
		if tf != null:
			draw_string(tf, Vector2(0.0, vs.y * 0.34), "잿빛 심연에 새벽이 옵니다", HORIZONTAL_ALIGNMENT_CENTER, vs.x, 40, Color(1.0, 0.92, 0.64))
		if ui_font != null:
			draw_string(ui_font, Vector2(0.0, vs.y * 0.44), "성기사 레온은 태양의 대검을 거두고, 다시 깨어난 안식처를 향해 발걸음을 돌립니다.", HORIZONTAL_ALIGNMENT_CENTER, vs.x, 18, Color(0.92, 0.89, 0.84))
			draw_string(ui_font, Vector2(0.0, vs.y * 0.50), "누적 심연 정복: %d회   ·   보상: 잿빛 정수 +120" % run_state.runs_cleared, HORIZONTAL_ALIGNMENT_CENTER, vs.x, 15, gold_c)
		_add_button(Rect2((vs.x - 240.0) * 0.5, vs.y * 0.62, 240.0, 48.0), "원정 기록 보기  [Space]", "next_ending_beat", null, gold_c)
	else:
		# Victory Hall-of-Fame Card with Full Active Boon Build Strip!
		var pr: Rect2 = Rect2((vs.x - 760.0) * 0.5, 78.0, 760.0, 560.0)
		draw_rect(pr, Color(0.07, 0.05, 0.09, 0.96))
		draw_rect(pr, gold_c, false, 2.2)
		if tf != null:
			draw_string(tf, Vector2(pr.position.x, pr.position.y + 52.0), "일곱 번째 불씨 수복 — 원정 정복", HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, 32, gold_c)
		if ui_font != null:
			var mins: int = int(run_state.run_time_sec / 60.0)
			var secs: int = int(run_state.run_time_sec) % 60
			var summary_row: String = "성기사 레온   |   클리어 시간 %02d:%02d   |   처치 %d체   |   남은 죽음 저항 %d/%d" % [
				mins, secs, run_state.kills_in_run, run_state.death_defiances_left, run_state.death_defiances_max
			]
			draw_string(ui_font, Vector2(pr.position.x, pr.position.y + 92.0), summary_row, HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, 15, Color(0.94, 0.91, 0.86))
			draw_line(Vector2(pr.position.x + 36.0, pr.position.y + 114.0), Vector2(pr.position.x + pr.size.x - 36.0, pr.position.y + 114.0), Color(gold_c.r, gold_c.g, gold_c.b, 0.35), 1.5)
			draw_string(ui_font, Vector2(pr.position.x + 40.0, pr.position.y + 144.0), "정복을 이끈 수호신의 은혜 빌드 (%d종)" % run_state.boons.size(), HORIZONTAL_ALIGNMENT_LEFT, 480.0, 16, gold_c)

			var pats: Dictionary = HadesData.get_patrons()
			var cols_n: int = 2
			for i: int in range(mini(8, run_state.boons.size())):
				var b: Dictionary = run_state.boons[i]
				var pid: String = str(b["patron"])
				var pc: Color = (pats[pid] as Dictionary)["col"] as Color if pats.has(pid) else gold_c
				var col_i: int = i % cols_n
				var row_i: int = int(i / cols_n)
				var br: Rect2 = Rect2(pr.position.x + 40.0 + float(col_i) * 348.0, pr.position.y + 162.0 + float(row_i) * 72.0, 332.0, 60.0)
				draw_rect(br, Color(0.10, 0.08, 0.13, 0.92))
				draw_rect(Rect2(br.position.x, br.position.y, 4.0, br.size.y), pc)
				draw_rect(br, Color(pc.r, pc.g, pc.b, 0.45), false, 1.0)
				draw_string(ui_font, Vector2(br.position.x + 14.0, br.position.y + 24.0), "%s  (Lv.%d · %s)" % [str(b["name"]), int(b["level"]), str(b["rarity_name"])], HORIZONTAL_ALIGNMENT_LEFT, br.size.x - 24.0, 14, b["rarity_col"] as Color)
				draw_string(ui_font, Vector2(br.position.x + 14.0, br.position.y + 46.0), _slot_kr(str(b["slot"])), HORIZONTAL_ALIGNMENT_LEFT, br.size.x - 24.0, 12, Color(0.80, 0.78, 0.84))

		_add_button(Rect2(pr.position.x + (pr.size.x - 280.0) * 0.5, pr.position.y + pr.size.y - 72.0, 280.0, 50.0), "안식처로 귀환", "return_hub", null, gold_c)

func _slot_kr(slot: String) -> String:
	match slot:
		"attack":
			return "기본 공격"
		"special":
			return "방패 특수기"
		"dash":
			return "대시"
		"cast":
			return "혈석 시전"
		_:
			return "패시브"
