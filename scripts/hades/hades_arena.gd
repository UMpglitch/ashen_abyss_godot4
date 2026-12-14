class_name HadesArena
extends RefCounted

# ==============================================================================
# 《일곱 번째 불씨》 Hades-Style Isometric Chamber & Sanctuary Renderer
# - 2:1 Isometric Octagonal/Diamond Floating Stone Chamber over Abyss
# - Stone Pillars, Flickering Braziers, Center Rune Circle
# - Interactive Exit Doors with Floating Next-Chamber Reward Sigils
# - Center Reward Pedestal (Boon / Ember Heart / Pom / Gold / Shop Ferryman)
# - Sanctuary Courtyard (Hero Altar, Mirror of Embers, Skelly Dummy, Run Gate)
# ==============================================================================

const HALF_W: float = 760.0
const HALF_H: float = 440.0

var is_hub: bool = true
var region: Dictionary = {}
var chamber_kind: String = "combat" # hub, combat, shop, boss
var cleared: bool = true
var reward_claimed: bool = true

var poly: PackedVector2Array = PackedVector2Array()
var pillars: Array[Dictionary] = [] # {"pos": Vector2, "r": float}
var braziers: Array[Vector2] = []
var doors: Array[Dictionary] = [] # {"pos": Vector2, "normal": Vector2, "reward_type": String, "patron_id": String, "label": String, "col": Color, "unlocked": bool}
var hub_stations: Array[Dictionary] = [] # {"id": String, "pos": Vector2, "label": String, "sub": String, "col": Color, "r": float}
var reward_pedestal: Dictionary = {} # {"active": bool, "pos": Vector2, "type": String, "patron_id": String, "label": String, "col": Color}
var ferryman_npc: Dictionary = {} # {"active": bool, "pos": Vector2, "used": bool}

# Ambient drifting embers
var embers: Array[Dictionary] = []
var prop_tex: Dictionary = {}

func _init() -> void:
	_build_polygon()
	_load_props()
	_init_embers()

func _build_polygon() -> void:
	# Clean Hades-style chamfered isometric diamond/octagon arena
	var cx: float = HALF_W
	var cy: float = HALF_H
	poly = PackedVector2Array([
		Vector2(-cx * 0.48, -cy),
		Vector2(cx * 0.48, -cy),
		Vector2(cx, -cy * 0.36),
		Vector2(cx, cy * 0.36),
		Vector2(cx * 0.48, cy),
		Vector2(-cx * 0.48, cy),
		Vector2(-cx, cy * 0.36),
		Vector2(-cx, -cy * 0.36)
	])

func _load_props() -> void:
	var paths: Dictionary = {
		"pillar": "res://assets/art/props/rune_pillar.png",
		"brazier": "res://assets/art/props/iron_brazier.png",
		"monument": "res://assets/art/props/oath_monument.png",
		"dummy": "res://assets/art/props/training_dummy.png",
		"chalice": "res://assets/art/props/prop_chalice.png",
		"merchant": "res://assets/art/npc_merchant.png",
		"magic_circle": "res://assets/art/vfx/vfx_magic_circle.png"
	}
	for k_v: Variant in paths.keys():
		var k: String = str(k_v)
		var p: String = str(paths[k])
		if ResourceLoader.exists(p):
			var r: Resource = load(p)
			if r is Texture2D:
				prop_tex[k] = r as Texture2D

func _init_embers() -> void:
	embers.clear()
	for i: int in range(36):
		embers.append({
			"pos": Vector2(randf_range(-HALF_W - 180.0, HALF_W + 180.0), randf_range(-HALF_H - 120.0, HALF_H + 120.0)),
			"vel": Vector2(randf_range(-14.0, 14.0), randf_range(-42.0, -18.0)),
			"sz": randf_range(2.0, 4.5),
			"phase": randf_range(0.0, TAU)
		})

func setup_hub() -> void:
	is_hub = true
	chamber_kind = "hub"
	cleared = true
	reward_claimed = true
	region = {
		"idx": -1,
		"name": "잿빛 안식처",
		"floor_a": Color(0.12, 0.10, 0.12),
		"floor_b": Color(0.16, 0.13, 0.15),
		"border": Color(0.46, 0.32, 0.22),
		"abyss": Color(0.05, 0.03, 0.05),
		"accent": Color(1.0, 0.56, 0.22)
	}
	pillars = [
		{"pos": Vector2(-420.0, -140.0), "r": 34.0},
		{"pos": Vector2(420.0, -140.0), "r": 34.0},
		{"pos": Vector2(-420.0, 180.0), "r": 34.0},
		{"pos": Vector2(420.0, 180.0), "r": 34.0}
	]
	braziers = [
		Vector2(-240.0, -340.0), Vector2(240.0, -340.0),
		Vector2(-580.0, 0.0), Vector2(580.0, 0.0),
		Vector2(-240.0, 340.0), Vector2(240.0, 340.0)
	]
	doors.clear()
	reward_pedestal = {"active": false}
	ferryman_npc = {"active": false}

	hub_stations = [
		{"id": "heroes", "pos": Vector2(-280.0, -120.0), "label": "레온의 무기고", "sub": "[E] 대검·방패 기술 및 빌드 정보", "col": Color(1.0, 0.84, 0.38), "r": 64.0},
		{"id": "mirror", "pos": Vector2(-280.0, 130.0), "label": "불씨의 거울", "sub": "[E] 잿빛 정수 영구 강화", "col": Color(0.74, 0.44, 1.0), "r": 64.0},
		{"id": "dummy", "pos": Vector2(270.0, 110.0), "label": "훈련 허수아비", "sub": "대검 3연격·방패·혈석 연습", "col": Color(0.86, 0.80, 0.72), "r": 32.0},
		{"id": "start_run", "pos": Vector2(0.0, -370.0), "label": "심연으로 출발", "sub": "[E] 원정 시작", "col": Color(1.0, 0.42, 0.16), "r": 84.0}
	]

func setup_chamber(reg: Dictionary, kind: String, reward_type: String, reward_patron: String, next_is_boss: bool, next_is_shop: bool, run_state: HadesRunState) -> void:
	is_hub = false
	region = reg
	chamber_kind = kind
	hub_stations.clear()
	doors.clear()
	ferryman_npc = {"active": false}

	# Distinct pillar layout per chamber for tactical Hades positioning
	pillars.clear()
	if kind == "boss":
		pillars = [
			{"pos": Vector2(-360.0, -170.0), "r": 38.0},
			{"pos": Vector2(360.0, -170.0), "r": 38.0},
			{"pos": Vector2(-360.0, 170.0), "r": 38.0},
			{"pos": Vector2(360.0, 170.0), "r": 38.0}
		]
	elif kind == "shop":
		pillars = [
			{"pos": Vector2(-430.0, 0.0), "r": 34.0},
			{"pos": Vector2(430.0, 0.0), "r": 34.0}
		]
	else:
		var layout_id: int = randi() % 3
		if layout_id == 0:
			pillars = [
				{"pos": Vector2(-260.0, -130.0), "r": 34.0},
				{"pos": Vector2(260.0, -130.0), "r": 34.0},
				{"pos": Vector2(-260.0, 130.0), "r": 34.0},
				{"pos": Vector2(260.0, 130.0), "r": 34.0}
			]
		elif layout_id == 1:
			pillars = [
				{"pos": Vector2(0.0, -160.0), "r": 36.0},
				{"pos": Vector2(0.0, 160.0), "r": 36.0},
				{"pos": Vector2(-420.0, 0.0), "r": 34.0},
				{"pos": Vector2(420.0, 0.0), "r": 34.0}
			]
		else:
			pillars = [
				{"pos": Vector2(-320.0, -40.0), "r": 36.0},
				{"pos": Vector2(320.0, 40.0), "r": 36.0}
			]

	braziers = [
		Vector2(-320.0, -355.0), Vector2(320.0, -355.0),
		Vector2(-630.0, -120.0), Vector2(630.0, -120.0),
		Vector2(-630.0, 120.0), Vector2(630.0, 120.0)
	]

	if kind == "shop":
		cleared = true
		reward_claimed = true
		reward_pedestal = {"active": false}
		ferryman_npc = {"active": true, "pos": Vector2(0.0, -110.0), "used": false}
		_build_exit_doors(next_is_boss, next_is_shop, run_state, true)
	else:
		cleared = false
		reward_claimed = false
		reward_pedestal = {
			"active": false,
			"pos": Vector2(0.0, -20.0),
			"type": reward_type,
			"patron_id": reward_patron,
			"label": _reward_label(reward_type, reward_patron),
			"col": _reward_color(reward_type, reward_patron)
		}
		_build_exit_doors(next_is_boss, next_is_shop, run_state, false)

func _build_exit_doors(next_is_boss: bool, next_is_shop: bool, run_state: HadesRunState, unlocked: bool) -> void:
	doors.clear()
	if next_is_boss:
		doors.append({
			"pos": Vector2(0.0, -HALF_H + 14.0),
			"kind": "boss",
			"reward_type": "boon",
			"patron_id": _random_patron_id(),
			"label": "군주의 방 (BOSS)",
			"col": Color(1.0, 0.24, 0.20),
			"unlocked": unlocked
		})
		return

	if next_is_shop:
		var pat_a: String = _random_patron_id()
		doors.append({
			"pos": Vector2(-240.0, -HALF_H + 18.0),
			"kind": "shop",
			"reward_type": "shop",
			"patron_id": "",
			"label": "뱃사공의 상점",
			"col": Color(1.0, 0.82, 0.26),
			"unlocked": unlocked
		})
		doors.append({
			"pos": Vector2(240.0, -HALF_H + 18.0),
			"kind": "combat",
			"reward_type": "boon",
			"patron_id": pat_a,
			"label": _reward_label("boon", pat_a),
			"col": _reward_color("boon", pat_a),
			"unlocked": unlocked
		})
		return

	# Standard Hades 2-door reward choice!
	var opt_types: Array[String] = ["boon", "boon", "heart", "gold"]
	if not run_state.boons.is_empty():
		opt_types.append("pom")
	opt_types.shuffle()
	var t1: String = opt_types[0]
	var t2: String = opt_types[1]
	var p1: String = _random_patron_id() if t1 == "boon" else ""
	var p2: String = _random_patron_id(p1) if t2 == "boon" else ""
	doors.append({
		"pos": Vector2(-240.0, -HALF_H + 18.0),
		"kind": "combat",
		"reward_type": t1,
		"patron_id": p1,
		"label": _reward_label(t1, p1),
		"col": _reward_color(t1, p1),
		"unlocked": unlocked
	})
	doors.append({
		"pos": Vector2(240.0, -HALF_H + 18.0),
		"kind": "combat",
		"reward_type": t2,
		"patron_id": p2,
		"label": _reward_label(t2, p2),
		"col": _reward_color(t2, p2),
		"unlocked": unlocked
	})

func _random_patron_id(exclude: String = "") -> String:
	var pats: Array[String] = ["ignis", "astra", "glacia", "umbra", "solaris"]
	if exclude != "":
		pats.erase(exclude)
	return pats[randi() % pats.size()]

func _reward_label(rtype: String, patron_id: String) -> String:
	if rtype == "boon":
		var pats: Dictionary = HadesData.get_patrons()
		if pats.has(patron_id):
			var p: Dictionary = pats[patron_id] as Dictionary
			return str(p["name"]) + "의 은혜"
		return "수호신의 은혜"
	if rtype == "heart":
		return "불씨의 심장 (최대HP+25)"
	if rtype == "pom":
		return "힘의 석류 (은혜 강화)"
	if rtype == "gold":
		return "황금 보물 (+85G & 회복)"
	if rtype == "shop":
		return "뱃사공의 상점"
	return "다음 방"

func _reward_color(rtype: String, patron_id: String) -> Color:
	if rtype == "boon":
		var pats: Dictionary = HadesData.get_patrons()
		if pats.has(patron_id):
			var p: Dictionary = pats[patron_id] as Dictionary
			return p["col"] as Color
		return Color(1.0, 0.85, 0.36)
	if rtype == "heart":
		return Color(1.0, 0.32, 0.42)
	if rtype == "pom":
		return Color(0.96, 0.24, 0.32)
	if rtype == "gold":
		return Color(1.0, 0.84, 0.24)
	return Color(0.84, 0.86, 0.94)

func mark_chamber_cleared() -> void:
	if cleared:
		return
	cleared = true
	if chamber_kind == "boss":
		reward_pedestal = {
			"active": true,
			"pos": Vector2(0.0, -20.0),
			"type": "boss_clear",
			"patron_id": _random_patron_id(),
			"label": "군주의 불씨 수확 (회복 + 은혜)",
			"col": Color(1.0, 0.78, 0.26)
		}
	else:
		reward_pedestal["active"] = true

func unlock_doors() -> void:
	reward_claimed = true
	reward_pedestal["active"] = false
	for d: Dictionary in doors:
		d["unlocked"] = true

func update(dt: float) -> void:
	for em: Dictionary in embers:
		var pos: Vector2 = (em["pos"] as Vector2) + (em["vel"] as Vector2) * dt
		if pos.y < -HALF_H - 140.0:
			pos.y = HALF_H + 140.0
			pos.x = randf_range(-HALF_W - 180.0, HALF_W + 180.0)
		em["pos"] = pos

func clamp_inside_arena(pos: Vector2, radius: float) -> Vector2:
	var p: Vector2 = pos
	var max_x: float = HALF_W - radius - 16.0
	var max_y: float = HALF_H - radius - 16.0
	p.x = clampf(p.x, -max_x, max_x)
	p.y = clampf(p.y, -max_y, max_y)

	# Chamfer corners (isometric diamond diagonals)
	var diag_limit: float = 1.48
	var nx: float = absf(p.x) / max_x
	var ny: float = absf(p.y) / max_y
	if nx + ny > diag_limit:
		var excess: float = (nx + ny - diag_limit) * 0.5
		p.x = signf(p.x) * maxf(0.0, (nx - excess) * max_x)
		p.y = signf(p.y) * maxf(0.0, (ny - excess) * max_y)

	# Resolve stone pillars
	for pl: Dictionary in pillars:
		var pp: Vector2 = pl["pos"] as Vector2
		var min_d: float = float(pl["r"]) + radius
		var diff: Vector2 = p - pp
		var dist: float = diff.length()
		if dist < min_d:
			var push_dir: Vector2 = diff.normalized() if dist > 0.01 else Vector2.DOWN
			p = pp + push_dir * min_d
	return p

func hits_pillar(pos: Vector2, radius: float) -> bool:
	for pl: Dictionary in pillars:
		if pos.distance_to(pl["pos"] as Vector2) < float(pl["r"]) + radius:
			return true
	return false

func get_random_spawn_point(player_pos: Vector2, min_dist_from_player: float = 240.0) -> Vector2:
	for _attempt: int in range(24):
		var pt: Vector2 = Vector2(randf_range(-HALF_W * 0.72, HALF_W * 0.72), randf_range(-HALF_H * 0.68, HALF_H * 0.68))
		pt = clamp_inside_arena(pt, 36.0)
		if pt.distance_to(player_pos) >= min_dist_from_player and not hits_pillar(pt, 32.0):
			return pt
	return Vector2(0.0, -200.0)

func draw_arena(canvas: CanvasItem, anim_t: float, ui_font: Font) -> void:
	var abyss: Color = region.get("abyss", Color(0.04, 0.04, 0.06)) as Color
	var fl_a: Color = region.get("floor_a", Color(0.12, 0.12, 0.15)) as Color
	var fl_b: Color = region.get("floor_b", Color(0.15, 0.15, 0.19)) as Color
	var border_col: Color = region.get("border", Color(0.35, 0.30, 0.28)) as Color
	var acc: Color = region.get("accent", Color(1.0, 0.52, 0.20)) as Color

	# 1) Deep Abyss Void Backdrop
	canvas.draw_rect(Rect2(-2400.0, -1600.0, 4800.0, 3200.0), abyss)

	# 2) Floating Chasm Drop-Edge (Gives 2.5D Isometric Depth!)
	var depth_poly: PackedVector2Array = PackedVector2Array()
	for v: Vector2 in poly:
		depth_poly.append(v + Vector2(0.0, 46.0))
	canvas.draw_colored_polygon(depth_poly, Color(abyss.r * 0.6 + border_col.r * 0.22, abyss.g * 0.6 + border_col.g * 0.22, abyss.b * 0.6 + border_col.b * 0.22, 1.0))

	# 3) Main Stone Chamber Floor Polygon
	canvas.draw_colored_polygon(poly, fl_a)

	# 4) Crisp 2:1 Isometric Diamond Stone Tile Pattern
	var tile_w: float = 112.0
	var tile_h: float = 56.0
	for gx: int in range(-9, 10):
		for gy: int in range(-9, 10):
			var tx: float = (float(gx) - float(gy)) * (tile_w * 0.5)
			var ty: float = (float(gx) + float(gy)) * (tile_h * 0.5)
			if absf(tx) > HALF_W - 44.0 or absf(ty) > HALF_H - 36.0:
				continue
			if (absf(tx) / HALF_W) + (absf(ty) / HALF_H) > 1.38:
				continue
			if ((gx + gy) & 1) == 0:
				var dp: PackedVector2Array = PackedVector2Array([
					Vector2(tx, ty - tile_h * 0.46),
					Vector2(tx + tile_w * 0.46, ty),
					Vector2(tx, ty + tile_h * 0.46),
					Vector2(tx - tile_w * 0.46, ty)
				])
				canvas.draw_colored_polygon(dp, fl_b)

	# 5) Center Ornamental Rune Circle
	if prop_tex.has("magic_circle"):
		var mc: Texture2D = prop_tex["magic_circle"] as Texture2D
		canvas.draw_texture_rect(mc, Rect2(-130.0, -78.0, 260.0, 156.0), false, Color(acc.r, acc.g, acc.b, 0.16 + 0.05 * sin(anim_t * 2.0)))
	else:
		canvas.draw_arc(Vector2.ZERO, 92.0, 0.0, TAU, 48, Color(acc.r, acc.g, acc.b, 0.22), 2.0)

	# 6) Ornate Stone Trim Outline
	var closed: PackedVector2Array = PackedVector2Array(poly)
	closed.append(poly[0])
	canvas.draw_polyline(closed, border_col, 6.0, true)
	var inner_poly: PackedVector2Array = PackedVector2Array()
	for v: Vector2 in poly:
		inner_poly.append(v * 0.965)
	inner_poly.append(inner_poly[0])
	canvas.draw_polyline(inner_poly, Color(acc.r, acc.g, acc.b, 0.28), 2.0, true)

	# 7) Flickering Braziers around perimeter
	for bz: Vector2 in braziers:
		var flk: float = 0.85 + 0.15 * sin(anim_t * 9.0 + bz.x * 0.05)
		canvas.draw_circle(bz, 42.0 * flk, Color(acc.r, acc.g, acc.b, 0.14))
		canvas.draw_circle(bz, 16.0 * flk, Color(1.0, 0.72, 0.28, 0.34))
		if prop_tex.has("brazier"):
			var btex: Texture2D = prop_tex["brazier"] as Texture2D
			canvas.draw_texture_rect(btex, Rect2(bz.x - 24.0, bz.y - 34.0, 48.0, 52.0), false)
		else:
			canvas.draw_circle(bz, 10.0, Color(1.0, 0.54, 0.16))

	# 8) Stone Cover Pillars (with Ground Contact Shadow)
	for pl: Dictionary in pillars:
		var pp: Vector2 = pl["pos"] as Vector2
		var pr: float = float(pl["r"])
		canvas.draw_circle(pp + Vector2(0.0, 10.0), pr * 1.15, Color(0.0, 0.0, 0.0, 0.42))
		if prop_tex.has("pillar"):
			var ptex: Texture2D = prop_tex["pillar"] as Texture2D
			canvas.draw_texture_rect(ptex, Rect2(pp.x - pr * 1.25, pp.y - pr * 2.1, pr * 2.5, pr * 2.9), false)
		else:
			canvas.draw_circle(pp, pr, border_col)
			canvas.draw_arc(pp, pr, 0.0, TAU, 24, acc, 2.5)

	# 9) Exit Doors & Floating Hades Reward Sigils
	for d: Dictionary in doors:
		_draw_door(canvas, d, anim_t, ui_font)

	# 10) Center Reward Pedestal (when chamber cleared)
	if bool(reward_pedestal.get("active", false)):
		var rp: Vector2 = reward_pedestal["pos"] as Vector2
		var rc: Color = reward_pedestal["col"] as Color
		var bob: float = sin(anim_t * 4.2) * 7.0
		canvas.draw_circle(rp, 56.0, Color(rc.r, rc.g, rc.b, 0.16 + 0.07 * sin(anim_t * 5.0)))
		canvas.draw_arc(rp, 38.0, 0.0, TAU, 36, Color(rc.r, rc.g, rc.b, 0.85), 2.5)
		# Floating diamond orb
		var orb_p: Vector2 = rp + Vector2(0.0, -24.0 + bob)
		var dp2: PackedVector2Array = PackedVector2Array([
			orb_p + Vector2(0.0, -22.0),
			orb_p + Vector2(18.0, 0.0),
			orb_p + Vector2(0.0, 22.0),
			orb_p + Vector2(-18.0, 0.0)
		])
		canvas.draw_colored_polygon(dp2, rc)
		canvas.draw_colored_polygon(PackedVector2Array([
			orb_p + Vector2(0.0, -11.0),
			orb_p + Vector2(9.0, 0.0),
			orb_p + Vector2(0.0, 11.0),
			orb_p + Vector2(-9.0, 0.0)
		]), Color(1.0, 0.98, 0.92, 0.90))
		if ui_font != null:
			var lbl: String = "[E] " + str(reward_pedestal["label"])
			canvas.draw_string(ui_font, rp + Vector2(-115.0, -56.0 + bob * 0.5), lbl, HORIZONTAL_ALIGNMENT_CENTER, 230.0, 15, Color(1.0, 0.96, 0.86))

	# 11) Ferryman Shop NPC
	if bool(ferryman_npc.get("active", false)):
		var fp: Vector2 = ferryman_npc["pos"] as Vector2
		canvas.draw_circle(fp + Vector2(0.0, 18.0), 34.0, Color(0.0, 0.0, 0.0, 0.42))
		canvas.draw_arc(fp + Vector2(0.0, 14.0), 48.0, 0.0, TAU, 32, Color(1.0, 0.82, 0.28, 0.55), 2.0)
		if prop_tex.has("merchant"):
			var mtex: Texture2D = prop_tex["merchant"] as Texture2D
			canvas.draw_texture_rect(mtex, Rect2(fp.x - 42.0, fp.y - 68.0, 84.0, 96.0), false)
		if ui_font != null:
			canvas.draw_string(ui_font, fp + Vector2(-110.0, -78.0), "[E] 뱃사공의 상점 (보급품 구매)", HORIZONTAL_ALIGNMENT_CENTER, 220.0, 15, Color(1.0, 0.88, 0.42))

	# 12) Sanctuary Hub Interactive Stations
	if is_hub:
		for st: Dictionary in hub_stations:
			_draw_hub_station(canvas, st, anim_t, ui_font)

	# 13) Ambient Embers
	for em: Dictionary in embers:
		var ep: Vector2 = em["pos"] as Vector2
		var esz: float = float(em["sz"])
		var alpha: float = 0.25 + 0.22 * sin(anim_t * 3.0 + float(em["phase"]))
		canvas.draw_circle(ep, esz, Color(acc.r, acc.g, acc.b, alpha))

func _draw_door(canvas: CanvasItem, d: Dictionary, anim_t: float, ui_font: Font) -> void:
	var dp: Vector2 = d["pos"] as Vector2
	var dc: Color = d["col"] as Color
	var unlocked: bool = bool(d["unlocked"])
	var gate_col: Color = dc if unlocked else Color(0.32, 0.30, 0.34)

	# Arch frame
	canvas.draw_rect(Rect2(dp.x - 54.0, dp.y - 36.0, 108.0, 44.0), Color(0.08, 0.07, 0.10))
	canvas.draw_rect(Rect2(dp.x - 54.0, dp.y - 36.0, 108.0, 44.0), gate_col, false, 3.0)
	if unlocked:
		var pulse: float = 0.26 + 0.16 * sin(anim_t * 4.5)
		canvas.draw_rect(Rect2(dp.x - 46.0, dp.y - 30.0, 92.0, 34.0), Color(dc.r, dc.g, dc.b, pulse))
	else:
		# Sealed iron bars
		for bx: int in range(-32, 33, 16):
			canvas.draw_line(Vector2(dp.x + float(bx), dp.y - 34.0), Vector2(dp.x + float(bx), dp.y + 6.0), Color(0.45, 0.42, 0.48), 2.5)

	# Floating Reward Sigil above door
	var bob: float = sin(anim_t * 3.2 + dp.x * 0.01) * 5.0
	var sig_p: Vector2 = dp + Vector2(0.0, -64.0 + bob)
	canvas.draw_circle(sig_p, 22.0, Color(0.06, 0.05, 0.08, 0.88))
	canvas.draw_arc(sig_p, 22.0, 0.0, TAU, 24, dc, 2.5)
	canvas.draw_circle(sig_p, 11.0, Color(dc.r, dc.g, dc.b, 0.92 if unlocked else 0.45))
	if ui_font != null:
		var prefix: String = "[E] " if unlocked else "(봉인) "
		canvas.draw_string(ui_font, dp + Vector2(-120.0, -94.0 + bob * 0.4), prefix + str(d["label"]), HORIZONTAL_ALIGNMENT_CENTER, 240.0, 14, Color(1.0, 0.96, 0.88) if unlocked else Color(0.62, 0.60, 0.66))

func _draw_hub_station(canvas: CanvasItem, st: Dictionary, anim_t: float, ui_font: Font) -> void:
	var sp: Vector2 = st["pos"] as Vector2
	var sc: Color = st["col"] as Color
	var sid: String = str(st["id"])
	var pulse: float = 0.65 + 0.25 * sin(anim_t * 3.0)

	if sid == "start_run":
		canvas.draw_rect(Rect2(sp.x - 86.0, sp.y - 44.0, 172.0, 56.0), Color(0.09, 0.05, 0.06))
		canvas.draw_rect(Rect2(sp.x - 86.0, sp.y - 44.0, 172.0, 56.0), sc, false, 3.5)
		canvas.draw_rect(Rect2(sp.x - 76.0, sp.y - 36.0, 152.0, 42.0), Color(sc.r, sc.g, sc.b, 0.22 * pulse))
	elif sid == "dummy":
		canvas.draw_circle(sp + Vector2(0.0, 12.0), 26.0, Color(0.0, 0.0, 0.0, 0.40))
		if prop_tex.has("dummy"):
			var dtex: Texture2D = prop_tex["dummy"] as Texture2D
			canvas.draw_texture_rect(dtex, Rect2(sp.x - 36.0, sp.y - 56.0, 72.0, 82.0), false)
		else:
			canvas.draw_circle(sp, 22.0, sc)
	else:
		canvas.draw_circle(sp, 44.0, Color(sc.r, sc.g, sc.b, 0.14 * pulse))
		canvas.draw_arc(sp, 44.0, 0.0, TAU, 32, Color(sc.r, sc.g, sc.b, 0.72), 2.5)
		if prop_tex.has("monument"):
			var mtex: Texture2D = prop_tex["monument"] as Texture2D
			canvas.draw_texture_rect(mtex, Rect2(sp.x - 32.0, sp.y - 56.0, 64.0, 76.0), false)

	if ui_font != null:
		canvas.draw_string(ui_font, sp + Vector2(-120.0, -78.0), str(st["label"]), HORIZONTAL_ALIGNMENT_CENTER, 240.0, 16, sc)
		canvas.draw_string(ui_font, sp + Vector2(-120.0, -58.0), str(st["sub"]), HORIZONTAL_ALIGNMENT_CENTER, 240.0, 12, Color(0.86, 0.84, 0.88))
