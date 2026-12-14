class_name HadesArena
extends RefCounted

# ==============================================================================
# 《일곱 번째 불씨》 Handcrafted Pixel-Art Isometric Chamber & Sanctuary
# - Textured Pixel Stone Flagstone Floor (UV-mapped polygon, zero flat rects!)
# - Layered Masonry Cliff Drop, Carved Archway Doors, Soft Radial Torchlight
# - True Y-Sorted Props (Pillars, Braziers, Altars, Dummy, Ferryman)
# - Clean Proximity-Only [E] Prompts (No floating label clutter!)
# ==============================================================================

const HALF_W: float = 760.0
const HALF_H: float = 440.0

var is_hub: bool = true
var region: Dictionary = {}
var chamber_kind: String = "combat" # hub, combat, shop, boss
var cleared: bool = true
var reward_claimed: bool = true

var poly: PackedVector2Array = PackedVector2Array()
var poly_uvs: PackedVector2Array = PackedVector2Array()
var pillars: Array[Dictionary] = []
var braziers: Array[Vector2] = []
var breakables: Array[Dictionary] = [] # {"uid": int, "pos": Vector2, "kind": "urn"|"barrel", "hp": float, "r": float, "flash_t": float}
var doors: Array[Dictionary] = []
var hub_stations: Array[Dictionary] = []
var reward_pedestal: Dictionary = {}
var ferryman_npc: Dictionary = {}
var floor_decals: Array[Dictionary] = [] # Persistent battle scorch marks / ash
var biome_scatter: Array[Dictionary] = [] # Organic biome floor tufts, pebbles, runes, snow/magma flecks

var embers: Array[Dictionary] = []
var prop_tex: Dictionary = {}

# Procedural pixel-art textures
var floor_tex: ImageTexture = null
var arch_tex: ImageTexture = null
var glow_tex: ImageTexture = null
var shadow_tex: ImageTexture = null
var scorch_tex: ImageTexture = null

func _init() -> void:
	_build_polygon()
	_load_props()
	glow_tex = HadesArtForge.create_glow_texture(128)
	shadow_tex = HadesArtForge.create_shadow_texture(64, 32)
	scorch_tex = HadesArtForge.create_scorch_texture(64)
	_init_embers()

func _build_polygon() -> void:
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
	poly_uvs = PackedVector2Array()
	for v: Vector2 in poly:
		poly_uvs.append(Vector2(v.x / 512.0, v.y / 512.0))

func _load_props() -> void:
	var paths: Dictionary = {
		"pillar": "res://assets/art/props/rune_pillar.png",
		"brazier": "res://assets/art/props/iron_brazier.png",
		"monument": "res://assets/art/props/oath_monument.png",
		"dummy": "res://assets/art/props/training_dummy.png",
		"chalice": "res://assets/art/props/prop_chalice.png",
		"urn": "res://assets/art/props/gimmick_ember_urn.png",
		"barrel": "res://assets/art/props/prop_barrel.png",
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

func _rebuild_biome_textures(seed_v: int) -> void:
	var fl_a: Color = region.get("floor_a", Color(0.14, 0.13, 0.16)) as Color
	var fl_b: Color = region.get("floor_b", Color(0.18, 0.16, 0.20)) as Color
	var mortar: Color = fl_a.darkened(0.55)
	var border_col: Color = region.get("border", Color(0.36, 0.32, 0.30)) as Color
	var acc: Color = region.get("accent", Color(1.0, 0.52, 0.20)) as Color
	var bidx: int = int(region.get("idx", -1))
	floor_tex = HadesArtForge.create_stone_floor_texture(fl_a, fl_b, mortar, acc, seed_v, bidx)
	arch_tex = HadesArtForge.create_archway_texture(border_col, acc)
	_build_biome_scatter(bidx)

func _build_biome_scatter(bidx: int) -> void:
	biome_scatter.clear()
	for _i: int in range(42):
		var pt: Vector2 = Vector2(randf_range(-HALF_W * 0.84, HALF_W * 0.84), randf_range(-HALF_H * 0.78, HALF_H * 0.78))
		if (absf(pt.x) / HALF_W) + (absf(pt.y) / HALF_H) > 1.34:
			continue
		var kind: int = randi() % 3
		biome_scatter.append({
			"pos": pt,
			"kind": kind,
			"sz": randf_range(5.0, 12.0),
			"bidx": bidx
		})

func _init_embers() -> void:
	embers.clear()
	for _i: int in range(32):
		embers.append({
			"pos": Vector2(randf_range(-HALF_W - 180.0, HALF_W + 180.0), randf_range(-HALF_H - 120.0, HALF_H + 120.0)),
			"vel": Vector2(randf_range(-10.0, 10.0), randf_range(-34.0, -14.0)),
			"sz": randf_range(2.0, 3.5),
			"phase": randf_range(0.0, TAU)
		})

func add_floor_decal(pos: Vector2, scale_v: float, tint: Color = Color(1.0, 1.0, 1.0, 0.72)) -> void:
	if floor_decals.size() >= 40:
		floor_decals.remove_at(0)
	floor_decals.append({"pos": pos, "sc": scale_v, "col": tint, "rot": randf_range(0.0, TAU)})

func setup_hub() -> void:
	is_hub = true
	chamber_kind = "hub"
	cleared = true
	reward_claimed = true
	floor_decals.clear()
	region = {
		"idx": -1,
		"name": "잿빛 안식처",
		"floor_a": Color(0.15, 0.13, 0.14),
		"floor_b": Color(0.20, 0.17, 0.18),
		"border": Color(0.42, 0.32, 0.25),
		"abyss": Color(0.04, 0.03, 0.05),
		"accent": Color(1.0, 0.56, 0.22)
	}
	_rebuild_biome_textures(101)
	pillars = [
		{"pos": Vector2(-430.0, -150.0), "r": 32.0},
		{"pos": Vector2(430.0, -150.0), "r": 32.0},
		{"pos": Vector2(-430.0, 180.0), "r": 32.0},
		{"pos": Vector2(430.0, 180.0), "r": 32.0}
	]
	braziers = [
		Vector2(-220.0, -340.0), Vector2(220.0, -340.0),
		Vector2(-580.0, 0.0), Vector2(580.0, 0.0),
		Vector2(-240.0, 340.0), Vector2(240.0, 340.0)
	]
	doors.clear()
	breakables.clear()
	reward_pedestal = {"active": false}
	ferryman_npc = {"active": false}

	hub_stations = [
		{"id": "heroes", "pos": Vector2(-280.0, -110.0), "label": "무기고", "col": Color(1.0, 0.84, 0.42), "r": 64.0},
		{"id": "mirror", "pos": Vector2(-280.0, 130.0), "label": "불씨의 거울", "col": Color(0.76, 0.46, 1.0), "r": 64.0},
		{"id": "dummy", "pos": Vector2(270.0, 110.0), "label": "훈련 허수아비", "col": Color(0.86, 0.80, 0.72), "r": 32.0},
		{"id": "start_run", "pos": Vector2(0.0, -385.0), "label": "심연으로 출발", "col": Color(1.0, 0.44, 0.18), "r": 84.0}
	]

func setup_chamber(reg: Dictionary, kind: String, reward_type: String, reward_patron: String, next_is_boss: bool, next_is_shop: bool, run_state: HadesRunState) -> void:
	is_hub = false
	region = reg
	chamber_kind = kind
	hub_stations.clear()
	doors.clear()
	breakables.clear()
	floor_decals.clear()
	ferryman_npc = {"active": false}
	_rebuild_biome_textures(200 + int(reg.get("idx", 0)) * 31 + run_state.total_chamber)

	pillars.clear()
	if kind == "boss":
		pillars = [
			{"pos": Vector2(-360.0, -170.0), "r": 34.0},
			{"pos": Vector2(360.0, -170.0), "r": 34.0},
			{"pos": Vector2(-360.0, 170.0), "r": 34.0},
			{"pos": Vector2(360.0, 170.0), "r": 34.0}
		]
	elif kind == "shop":
		pillars = [
			{"pos": Vector2(-430.0, 0.0), "r": 32.0},
			{"pos": Vector2(430.0, 0.0), "r": 32.0}
		]
	else:
		var layout_id: int = randi() % 3
		if layout_id == 0:
			pillars = [
				{"pos": Vector2(-260.0, -130.0), "r": 32.0},
				{"pos": Vector2(260.0, -130.0), "r": 32.0},
				{"pos": Vector2(-260.0, 130.0), "r": 32.0},
				{"pos": Vector2(260.0, 130.0), "r": 32.0}
			]
		elif layout_id == 1:
			pillars = [
				{"pos": Vector2(0.0, -160.0), "r": 34.0},
				{"pos": Vector2(0.0, 160.0), "r": 34.0},
				{"pos": Vector2(-420.0, 0.0), "r": 32.0},
				{"pos": Vector2(420.0, 0.0), "r": 32.0}
			]
		else:
			pillars = [
				{"pos": Vector2(-320.0, -40.0), "r": 34.0},
				{"pos": Vector2(320.0, 40.0), "r": 34.0}
			]

	braziers = [
		Vector2(-340.0, -350.0), Vector2(340.0, -350.0),
		Vector2(-630.0, -120.0), Vector2(630.0, -120.0),
		Vector2(-630.0, 120.0), Vector2(630.0, 120.0)
	]

	# Spawn interactive Explosive Ember Urns & Breakable Supply Barrels inside combat/boss chambers!
	if kind == "combat" or kind == "boss":
		var prop_count: int = 5 if kind == "combat" else 4
		var b_uid: int = 9000
		for bi: int in range(prop_count):
			var bp: Vector2 = get_random_spawn_point(Vector2(0.0, 290.0), 170.0)
			var is_urn: bool = (bi % 2 == 0)
			breakables.append({
				"uid": b_uid + bi,
				"pos": bp,
				"kind": "urn" if is_urn else "barrel",
				"hp": 1.0,
				"r": 22.0,
				"flash_t": 0.0
			})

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
			"pos": Vector2(0.0, -HALF_H + 12.0),
			"kind": "boss",
			"reward_type": "boon",
			"patron_id": _random_patron_id(),
			"label": "군주의 방",
			"col": Color(1.0, 0.24, 0.20),
			"unlocked": unlocked
		})
		return

	if next_is_shop:
		var pat_a: String = _random_patron_id()
		doors.append({
			"pos": Vector2(-240.0, -HALF_H + 16.0),
			"kind": "shop",
			"reward_type": "shop",
			"patron_id": "",
			"label": "뱃사공의 상점",
			"col": Color(1.0, 0.82, 0.26),
			"unlocked": unlocked
		})
		doors.append({
			"pos": Vector2(240.0, -HALF_H + 16.0),
			"kind": "combat",
			"reward_type": "boon",
			"patron_id": pat_a,
			"label": _reward_label("boon", pat_a),
			"col": _reward_color("boon", pat_a),
			"unlocked": unlocked
		})
		return

	var opt_types: Array[String] = ["boon", "boon", "heart", "gold"]
	if not run_state.boons.is_empty():
		opt_types.append("pom")
	opt_types.shuffle()
	var t1: String = opt_types[0]
	var t2: String = opt_types[1]
	var p1: String = _random_patron_id() if t1 == "boon" else ""
	var p2: String = _random_patron_id(p1) if t2 == "boon" else ""
	doors.append({
		"pos": Vector2(-240.0, -HALF_H + 16.0),
		"kind": "combat",
		"reward_type": t1,
		"patron_id": p1,
		"label": _reward_label(t1, p1),
		"col": _reward_color(t1, p1),
		"unlocked": unlocked
	})
	doors.append({
		"pos": Vector2(240.0, -HALF_H + 16.0),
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
			return str((pats[patron_id] as Dictionary)["name"]) + "의 은혜"
		return "수호신의 은혜"
	if rtype == "heart":
		return "불씨의 심장"
	if rtype == "pom":
		return "힘의 석류"
	if rtype == "gold":
		return "황금 보물"
	if rtype == "shop":
		return "뱃사공의 상점"
	return "다음 방"

func _reward_color(rtype: String, patron_id: String) -> Color:
	if rtype == "boon":
		var pats: Dictionary = HadesData.get_patrons()
		if pats.has(patron_id):
			return (pats[patron_id] as Dictionary)["col"] as Color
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
			"label": "군주의 불씨",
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

	var diag_limit: float = 1.48
	var nx: float = absf(p.x) / max_x
	var ny: float = absf(p.y) / max_y
	if nx + ny > diag_limit:
		var excess: float = (nx + ny - diag_limit) * 0.5
		p.x = signf(p.x) * maxf(0.0, (nx - excess) * max_x)
		p.y = signf(p.y) * maxf(0.0, (ny - excess) * max_y)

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

# ==============================================================================
# LAYER 1: FLOOR, CLIFF MASONRY, DECALS & CARVED ARCHWAYS
# ==============================================================================

func draw_floor_layer(canvas: CanvasItem, anim_t: float) -> void:
	var abyss: Color = region.get("abyss", Color(0.04, 0.03, 0.05)) as Color
	var border_col: Color = region.get("border", Color(0.35, 0.30, 0.28)) as Color
	var acc: Color = region.get("accent", Color(1.0, 0.52, 0.20)) as Color

	# 1) Deep Abyss Void + Subtle Warm Chasm Glow Underneath
	canvas.draw_rect(Rect2(-2400.0, -1600.0, 4800.0, 3200.0), abyss)
	if glow_tex != null:
		canvas.draw_texture_rect(glow_tex, Rect2(-980.0, -640.0, 1960.0, 1280.0), false, Color(acc.r, acc.g, acc.b, 0.10))

	# 2) Stepped Masonry Cliff Drop beneath the floating chamber
	var wall_col: Color = border_col.darkened(0.52)
	var wall_hi: Color = border_col.darkened(0.32)
	var depth_poly: PackedVector2Array = PackedVector2Array()
	for v: Vector2 in poly:
		depth_poly.append(v + Vector2(0.0, 56.0))
	canvas.draw_colored_polygon(depth_poly, wall_col)
	# Vertical masonry seams along front cliff faces
	for i: int in range(2, 6):
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % poly.size()]
		var steps: int = 8
		for s: int in range(1, steps):
			var pt: Vector2 = a.lerp(b, float(s) / float(steps))
			canvas.draw_line(pt, pt + Vector2(0.0, 54.0), abyss, 2.0)
		canvas.draw_line(a + Vector2(0.0, 26.0), b + Vector2(0.0, 26.0), wall_hi, 1.5)

	# 3) UV-Mapped Handcrafted Pixel-Art Stone Flagstone Floor!
	if floor_tex != null:
		var cols: PackedColorArray = PackedColorArray()
		for _i: int in range(poly.size()):
			cols.append(Color.WHITE)
		canvas.draw_polygon(poly, cols, poly_uvs, floor_tex)
	else:
		canvas.draw_colored_polygon(poly, region.get("floor_a", Color(0.14, 0.13, 0.16)) as Color)

	# 4) Organic Biome Floor Details (forest moss/leaves, crypt pebbles, snow drifts, volcanic embers)
	for sc_d: Dictionary in biome_scatter:
		var sp_b: Vector2 = sc_d["pos"] as Vector2
		var b_i: int = int(sc_d["bidx"])
		var s_sz: float = float(sc_d["sz"])
		var k_i: int = int(sc_d["kind"])
		if b_i == 0:
			# Whispering Forest: moss clusters & fallen amber/emerald leaves
			if k_i == 0:
				canvas.draw_rect(Rect2(sp_b.x - s_sz, sp_b.y - s_sz * 0.5, s_sz * 2.0, s_sz), Color(0.15, 0.30, 0.14, 0.55))
				canvas.draw_rect(Rect2(sp_b.x - s_sz * 0.5, sp_b.y - s_sz * 0.8, s_sz, s_sz * 0.6), Color(0.24, 0.44, 0.20, 0.52))
			elif k_i == 1:
				canvas.draw_rect(Rect2(sp_b.x, sp_b.y, 4.0, 3.0), Color(0.46, 0.64, 0.26, 0.62))
				canvas.draw_rect(Rect2(sp_b.x + 7.0, sp_b.y - 4.0, 3.0, 3.0), Color(0.68, 0.48, 0.22, 0.55))
			else:
				canvas.draw_rect(Rect2(sp_b.x - 4.0, sp_b.y - 2.0, 8.0, 4.0), Color(0.22, 0.26, 0.22, 0.52))
		elif b_i == 1:
			# Ashen Graveyard: pale pebbles & faint violet rune dust
			canvas.draw_rect(Rect2(sp_b.x, sp_b.y, s_sz * 0.8, s_sz * 0.4), Color(0.32, 0.30, 0.38, 0.45) if k_i != 2 else Color(0.58, 0.38, 0.88, 0.30))
		elif b_i == 3:
			# Snow Temple: crisp snow patch drifts
			canvas.draw_rect(Rect2(sp_b.x - s_sz, sp_b.y - s_sz * 0.4, s_sz * 2.2, s_sz * 0.8), Color(0.56, 0.72, 0.84, 0.26))
		elif b_i == 4:
			# Dragon's Heart: glowing magma fissure flecks
			canvas.draw_rect(Rect2(sp_b.x, sp_b.y, s_sz * 1.1, 3.0), Color(0.95, 0.32, 0.10, 0.42) if k_i == 0 else Color(0.28, 0.14, 0.12, 0.50))
		else:
			# Sanctuary & Fortress: weathered stone rubble & ember specks
			canvas.draw_rect(Rect2(sp_b.x, sp_b.y, s_sz * 0.7, s_sz * 0.4), Color(0.28, 0.24, 0.24, 0.42))

	# 4b) Subtle Center Stone Engravings
	if prop_tex.has("magic_circle"):
		var mc: Texture2D = prop_tex["magic_circle"] as Texture2D
		canvas.draw_texture_rect(mc, Rect2(-128.0, -76.0, 256.0, 152.0), false, Color(acc.r, acc.g, acc.b, 0.14 + 0.03 * sin(anim_t * 1.8)))

	# 5) Persistent Floor Battle Decals (Scorch / Cracks / Ash)
	if scorch_tex != null:
		for dc: Dictionary in floor_decals:
			var dp: Vector2 = dc["pos"] as Vector2
			var dsz: float = 72.0 * float(dc["sc"])
			canvas.draw_set_transform(dp, float(dc["rot"]), Vector2.ONE)
			canvas.draw_texture_rect(scorch_tex, Rect2(-dsz * 0.5, -dsz * 0.5, dsz, dsz), false, dc["col"] as Color)
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 6) Chiseled Stone Coping Border
	var closed: PackedVector2Array = PackedVector2Array(poly)
	closed.append(poly[0])
	canvas.draw_polyline(closed, border_col.darkened(0.28), 8.0, false)
	canvas.draw_polyline(closed, border_col.lightened(0.12), 2.0, false)

	# 7) Carved Pixel-Art Stone Archway Exit Doors
	for d: Dictionary in doors:
		_draw_door(canvas, d, anim_t)

	# 8) Hub Start Gate Archway at North Edge
	if is_hub:
		for st: Dictionary in hub_stations:
			if str(st["id"]) == "start_run":
				_draw_hub_gate(canvas, st, anim_t)

func _draw_door(canvas: CanvasItem, d: Dictionary, anim_t: float) -> void:
	var dp: Vector2 = d["pos"] as Vector2
	var dc: Color = d["col"] as Color
	var unlocked: bool = bool(d["unlocked"])

	if unlocked and glow_tex != null:
		var pulse: float = 0.28 + 0.10 * sin(anim_t * 3.8)
		canvas.draw_texture_rect(glow_tex, Rect2(dp.x - 108.0, dp.y - 96.0, 216.0, 176.0), false, Color(dc.r, dc.g, dc.b, pulse))

	if arch_tex != null:
		canvas.draw_texture_rect(arch_tex, Rect2(dp.x - 72.0, dp.y - 88.0, 144.0, 108.0), false)
	if unlocked:
		# Glowing portal interior
		canvas.draw_rect(Rect2(dp.x - 42.0, dp.y - 54.0, 84.0, 68.0), Color(dc.r, dc.g, dc.b, 0.24 + 0.12 * sin(anim_t * 4.5)))
	else:
		# Wrought-iron sealed portcullis bars
		for bx: int in range(-32, 33, 16):
			canvas.draw_line(Vector2(dp.x + float(bx), dp.y - 56.0), Vector2(dp.x + float(bx), dp.y + 12.0), Color(0.32, 0.30, 0.36), 3.0)
		canvas.draw_line(Vector2(dp.x - 38.0, dp.y - 24.0), Vector2(dp.x + 38.0, dp.y - 24.0), Color(0.28, 0.26, 0.32), 3.0)

	# Clean floating patron/reward crest gem above archway (NO noisy text unless close!)
	var bob: float = sin(anim_t * 2.8 + dp.x * 0.01) * 4.0
	var sig_p: Vector2 = dp + Vector2(0.0, -104.0 + bob)
	if glow_tex != null:
		canvas.draw_texture_rect(glow_tex, Rect2(sig_p.x - 32.0, sig_p.y - 32.0, 64.0, 64.0), false, Color(dc.r, dc.g, dc.b, 0.45 if unlocked else 0.18))
	canvas.draw_colored_polygon(PackedVector2Array([
		sig_p + Vector2(0.0, -15.0), sig_p + Vector2(12.0, 0.0), sig_p + Vector2(0.0, 15.0), sig_p + Vector2(-12.0, 0.0)
	]), dc if unlocked else dc.darkened(0.45))
	canvas.draw_colored_polygon(PackedVector2Array([
		sig_p + Vector2(0.0, -7.0), sig_p + Vector2(6.0, 0.0), sig_p + Vector2(0.0, 7.0), sig_p + Vector2(-6.0, 0.0)
	]), Color(1.0, 0.96, 0.90, 0.90 if unlocked else 0.40))

func _draw_hub_gate(canvas: CanvasItem, st: Dictionary, anim_t: float) -> void:
	var sp: Vector2 = st["pos"] as Vector2
	var sc: Color = st["col"] as Color
	if glow_tex != null:
		var pulse: float = 0.34 + 0.12 * sin(anim_t * 3.2)
		canvas.draw_texture_rect(glow_tex, Rect2(sp.x - 140.0, sp.y - 110.0, 280.0, 210.0), false, Color(sc.r, sc.g, sc.b, pulse))
	if arch_tex != null:
		canvas.draw_texture_rect(arch_tex, Rect2(sp.x - 86.0, sp.y - 102.0, 172.0, 128.0), false)
	canvas.draw_rect(Rect2(sp.x - 50.0, sp.y - 62.0, 100.0, 80.0), Color(sc.r, sc.g, sc.b, 0.28 + 0.10 * sin(anim_t * 4.0)))

# ==============================================================================
# LAYER 2: Y-SORTABLE PROPS & LIGHT OVERLAY + PROXIMITY PROMPT
# ==============================================================================

func get_y_sort_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for pl: Dictionary in pillars:
		var pp: Vector2 = pl["pos"] as Vector2
		items.append({"y": pp.y, "kind": "pillar", "data": pl})
	for bz: Vector2 in braziers:
		items.append({"y": bz.y, "kind": "brazier", "data": bz})
	for bk: Dictionary in breakables:
		items.append({"y": (bk["pos"] as Vector2).y, "kind": "breakable", "data": bk})
	if bool(reward_pedestal.get("active", false)):
		items.append({"y": (reward_pedestal["pos"] as Vector2).y, "kind": "pedestal", "data": reward_pedestal})
	if bool(ferryman_npc.get("active", false)):
		items.append({"y": (ferryman_npc["pos"] as Vector2).y, "kind": "ferryman", "data": ferryman_npc})
	if is_hub:
		for st: Dictionary in hub_stations:
			if str(st["id"]) != "start_run":
				items.append({"y": (st["pos"] as Vector2).y, "kind": "hub_station", "data": st})
	return items

func draw_y_sort_item(canvas: CanvasItem, item: Dictionary, anim_t: float, dummy_shake: Vector2, dummy_flash: float) -> void:
	var k: String = str(item["kind"])
	if k == "pillar":
		var pl: Dictionary = item["data"] as Dictionary
		var pp: Vector2 = pl["pos"] as Vector2
		var pr: float = float(pl["r"])
		if shadow_tex != null:
			canvas.draw_texture_rect(shadow_tex, Rect2(pp.x - pr * 1.45, pp.y - pr * 0.35, pr * 2.9, pr * 1.35), false)
		if prop_tex.has("pillar"):
			var ptex: Texture2D = prop_tex["pillar"] as Texture2D
			canvas.draw_texture_rect(ptex, Rect2(pp.x - pr * 1.45, pp.y - pr * 3.1, pr * 2.9, pr * 3.6), false)
	elif k == "brazier":
		var bz: Vector2 = item["data"] as Vector2
		if shadow_tex != null:
			canvas.draw_texture_rect(shadow_tex, Rect2(bz.x - 28.0, bz.y - 6.0, 56.0, 26.0), false)
		if prop_tex.has("brazier"):
			var btex: Texture2D = prop_tex["brazier"] as Texture2D
			canvas.draw_texture_rect(btex, Rect2(bz.x - 26.0, bz.y - 44.0, 52.0, 58.0), false)
	elif k == "breakable":
		var bk: Dictionary = item["data"] as Dictionary
		var bp: Vector2 = bk["pos"] as Vector2
		var bkind: String = str(bk["kind"])
		if shadow_tex != null:
			canvas.draw_texture_rect(shadow_tex, Rect2(bp.x - 22.0, bp.y - 4.0, 44.0, 20.0), false)
		if bkind == "urn" and glow_tex != null:
			var pul: float = 0.24 + 0.08 * sin(anim_t * 5.0 + bp.x)
			canvas.draw_texture_rect(glow_tex, Rect2(bp.x - 42.0, bp.y - 52.0, 84.0, 84.0), false, Color(1.0, 0.42, 0.14, pul))
		if prop_tex.has(bkind):
			var t_bk: Texture2D = prop_tex[bkind] as Texture2D
			canvas.draw_texture_rect(t_bk, Rect2(bp.x - 24.0, bp.y - 44.0, 48.0, 52.0), false)
	elif k == "pedestal":
		var rp: Vector2 = reward_pedestal["pos"] as Vector2
		var rc: Color = reward_pedestal["col"] as Color
		var bob: float = sin(anim_t * 3.8) * 6.0
		if glow_tex != null:
			canvas.draw_texture_rect(glow_tex, Rect2(rp.x - 90.0, rp.y - 90.0, 180.0, 160.0), false, Color(rc.r, rc.g, rc.b, 0.34 + 0.10 * sin(anim_t * 4.5)))
		if shadow_tex != null:
			canvas.draw_texture_rect(shadow_tex, Rect2(rp.x - 32.0, rp.y - 8.0, 64.0, 28.0), false)
		var orb_p: Vector2 = rp + Vector2(0.0, -28.0 + bob)
		canvas.draw_colored_polygon(PackedVector2Array([
			orb_p + Vector2(0.0, -20.0), orb_p + Vector2(15.0, 0.0), orb_p + Vector2(0.0, 20.0), orb_p + Vector2(-15.0, 0.0)
		]), rc)
		canvas.draw_colored_polygon(PackedVector2Array([
			orb_p + Vector2(0.0, -10.0), orb_p + Vector2(7.0, 0.0), orb_p + Vector2(0.0, 10.0), orb_p + Vector2(-7.0, 0.0)
		]), Color(1.0, 0.98, 0.92, 0.92))
	elif k == "ferryman":
		var fp: Vector2 = ferryman_npc["pos"] as Vector2
		if shadow_tex != null:
			canvas.draw_texture_rect(shadow_tex, Rect2(fp.x - 36.0, fp.y - 4.0, 72.0, 30.0), false)
		if prop_tex.has("merchant"):
			var mtex: Texture2D = prop_tex["merchant"] as Texture2D
			canvas.draw_texture_rect(mtex, Rect2(fp.x - 42.0, fp.y - 78.0, 84.0, 96.0), false)
	elif k == "hub_station":
		var st: Dictionary = item["data"] as Dictionary
		var sp: Vector2 = st["pos"] as Vector2
		var sc: Color = st["col"] as Color
		var sid: String = str(st["id"])
		if shadow_tex != null:
			canvas.draw_texture_rect(shadow_tex, Rect2(sp.x - 34.0, sp.y - 6.0, 68.0, 28.0), false)
		if sid == "dummy":
			var dp: Vector2 = sp + dummy_shake
			var mod: Color = Color(1.8, 1.8, 1.8, 1.0) if dummy_flash > 0.0 else Color.WHITE
			if prop_tex.has("dummy"):
				var dtex: Texture2D = prop_tex["dummy"] as Texture2D
				canvas.draw_texture_rect(dtex, Rect2(dp.x - 38.0, dp.y - 68.0, 76.0, 84.0), false, mod)
		else:
			if glow_tex != null:
				canvas.draw_texture_rect(glow_tex, Rect2(sp.x - 68.0, sp.y - 78.0, 136.0, 128.0), false, Color(sc.r, sc.g, sc.b, 0.24 + 0.08 * sin(anim_t * 2.8)))
			if prop_tex.has("monument"):
				var mtex: Texture2D = prop_tex["monument"] as Texture2D
				canvas.draw_texture_rect(mtex, Rect2(sp.x - 34.0, sp.y - 66.0, 68.0, 80.0), false)

func draw_lighting_and_prompts(canvas: CanvasItem, player_pos: Vector2, anim_t: float, ui_font: Font) -> void:
	var acc: Color = region.get("accent", Color(1.0, 0.56, 0.22)) as Color

	# Warm radial torchlight pools over braziers & drifting ambient embers
	if glow_tex != null:
		for bz: Vector2 in braziers:
			var flk: float = 0.90 + 0.10 * sin(anim_t * 8.5 + bz.x * 0.05)
			var gs: float = 210.0 * flk
			canvas.draw_texture_rect(glow_tex, Rect2(bz.x - gs * 0.5, bz.y - gs * 0.5 - 16.0, gs, gs), false, Color(1.0, 0.62, 0.24, 0.22))

	for em: Dictionary in embers:
		var ep: Vector2 = em["pos"] as Vector2
		var esz: float = float(em["sz"])
		var alpha: float = 0.20 + 0.18 * sin(anim_t * 2.8 + float(em["phase"]))
		canvas.draw_rect(Rect2(ep.x, ep.y, esz, esz), Color(acc.r, acc.g, acc.b, alpha))

	# CLEAN PROXIMITY-ONLY [E] PROMPT (only for the nearest interactable within 148px!)
	if ui_font == null:
		return
	var best_pos: Vector2 = Vector2.ZERO
	var best_lbl: String = ""
	var best_col: Color = Color(1.0, 0.88, 0.56)
	var best_d: float = 152.0

	if is_hub:
		for st: Dictionary in hub_stations:
			if str(st["id"]) == "dummy":
				continue
			var sp: Vector2 = st["pos"] as Vector2
			var d: float = player_pos.distance_to(sp)
			if d < best_d:
				best_d = d
				best_pos = sp + Vector2(0.0, -90.0)
				best_lbl = str(st["label"])
				best_col = st["col"] as Color
	if bool(ferryman_npc.get("active", false)):
		var fp: Vector2 = ferryman_npc["pos"] as Vector2
		var df: float = player_pos.distance_to(fp)
		if df < best_d:
			best_d = df
			best_pos = fp + Vector2(0.0, -96.0)
			best_lbl = "뱃사공의 상점"
			best_col = Color(1.0, 0.84, 0.34)
	if bool(reward_pedestal.get("active", false)):
		var rp: Vector2 = reward_pedestal["pos"] as Vector2
		var dr: float = player_pos.distance_to(rp)
		if dr < best_d:
			best_d = dr
			best_pos = rp + Vector2(0.0, -68.0)
			best_lbl = str(reward_pedestal["label"])
			best_col = reward_pedestal["col"] as Color
	for dr_item: Dictionary in doors:
		var dp: Vector2 = dr_item["pos"] as Vector2
		var dd: float = player_pos.distance_to(dp)
		if dd < best_d:
			best_d = dd
			best_pos = dp + Vector2(0.0, -124.0)
			best_lbl = str(dr_item["label"]) if bool(dr_item["unlocked"]) else (str(dr_item["label"]) + " (봉인)")
			best_col = dr_item["col"] as Color if bool(dr_item["unlocked"]) else Color(0.62, 0.60, 0.66)

	if best_lbl != "":
		var pw: float = 166.0
		var pr: Rect2 = Rect2(best_pos.x - pw * 0.5, best_pos.y - 20.0, pw, 30.0)
		canvas.draw_rect(pr, Color(0.05, 0.04, 0.07, 0.90))
		canvas.draw_rect(pr, Color(best_col.r, best_col.g, best_col.b, 0.72), false, 1.5)
		canvas.draw_string(ui_font, Vector2(pr.position.x + 8.0, pr.position.y + 20.0), "[E] " + best_lbl, HORIZONTAL_ALIGNMENT_CENTER, pw - 16.0, 14, Color(0.98, 0.95, 0.88))
