class_name HadesCombat
extends RefCounted

# ==============================================================================
# 《일곱 번째 불씨》 Hades-Style Combat, Enemy AI, Boss & Clean VFX Engine
# - Crisp Directional Slash Arcs, Hitstop, Camera Shake Callbacks
# - Bloodstone Cast Lodging (+25% Boiling Blood) & Floor Retrieval Gems
# - Patron Curses (Scorch, Jolted, Chill, Weak, Exposed) + Privileged Status (+30%)
# - Solaris Deflect (Reflects Enemy Projectiles!)
# - Wave Spawner, Elite Armored Foes, 5 Multi-Phase Bosses & Hub Training Dummy
# ==============================================================================

var enemies: Array[Dictionary] = []
var player_projs: Array[Dictionary] = []
var enemy_projs: Array[Dictionary] = []
var bloodstones: Array[Dictionary] = [] # {"pos": Vector2, "life": float}
var telegraphs: Array[Dictionary] = [] # {"kind": "circle"|"line", ...}
var floor_zones: Array[Dictionary] = [] # {"pos": Vector2, "r": float, "life": float, "dps": float, "col": Color, "curse": String}

# Clean minimal Hades VFX pools
var slash_arcs: Array[Dictionary] = []
var burst_rings: Array[Dictionary] = []
var lightning_arcs: Array[Dictionary] = []
var sparks: Array[Dictionary] = []
var float_texts: Array[Dictionary] = []

# Wave management
var waves_remaining: int = 0
var wave_delay_t: float = 0.0
var is_boss_fight: bool = false
var active_boss_idx: int = -1

# Hub Skelly dummy
var dummy_active: bool = false
var dummy_pos: Vector2 = Vector2(270.0, 110.0)
var dummy_flash_t: float = 0.0
var dummy_shake: Vector2 = Vector2.ZERO

# Sprite cache & VFX frames
var sprite_cache: Dictionary = {} # prefix -> Array[Texture2D]
var slash_frames: Array[Texture2D] = []
var hit_frames: Array[Texture2D] = []
var flame_frames: Array[Texture2D] = []
var shield_tex: ImageTexture = null
var hit_flashes: Array[Dictionary] = []
var pending_decals: Array[Dictionary] = [] # {"pos": Vector2, "sc": float, "col": Color}

# Callbacks / Signals via event queue read by HadesMain
var pending_sfx: Array[String] = []
var pending_shake: float = 0.0
var pending_hitstop: float = 0.0
var pending_toast: String = ""
var player_died_flag: bool = false
var player_revived_flag: bool = false
var chamber_just_cleared: bool = false

var _next_uid: int = 1

func _init() -> void:
	_load_vfx_frames()
	shield_tex = HadesArtForge.create_sun_shield_texture()

func _load_vfx_frames() -> void:
	for i: int in range(4):
		var sp: String = "res://assets/art/vfx/vfx_slash_%d.png" % i
		if ResourceLoader.exists(sp):
			var r: Resource = load(sp)
			if r is Texture2D:
				slash_frames.append(r as Texture2D)
		var hp: String = "res://assets/art/vfx/vfx_hit_%d.png" % i
		if ResourceLoader.exists(hp):
			var r2: Resource = load(hp)
			if r2 is Texture2D:
				hit_frames.append(r2 as Texture2D)
		var fp: String = "res://assets/art/vfx/vfx_flame_%d.png" % i
		if ResourceLoader.exists(fp):
			var r3: Resource = load(fp)
			if r3 is Texture2D:
				flame_frames.append(r3 as Texture2D)

func _get_anim_frames(prefix: String, max_frames: int) -> Array[Texture2D]:
	if sprite_cache.has(prefix):
		return sprite_cache[prefix] as Array[Texture2D]
	var arr: Array[Texture2D] = []
	for i: int in range(max_frames):
		var p: String = "res://assets/art/anim/%s_%d.png" % [prefix, i]
		if ResourceLoader.exists(p):
			var res: Resource = load(p)
			if res is Texture2D:
				arr.append(res as Texture2D)
	sprite_cache[prefix] = arr
	return arr

func clear_all() -> void:
	enemies.clear()
	player_projs.clear()
	enemy_projs.clear()
	bloodstones.clear()
	telegraphs.clear()
	floor_zones.clear()
	slash_arcs.clear()
	burst_rings.clear()
	lightning_arcs.clear()
	sparks.clear()
	float_texts.clear()
	hit_flashes.clear()
	pending_decals.clear()
	waves_remaining = 0
	wave_delay_t = 0.0
	is_boss_fight = false
	active_boss_idx = -1
	dummy_active = false
	player_died_flag = false
	player_revived_flag = false
	chamber_just_cleared = false

func setup_hub_dummy() -> void:
	clear_all()
	dummy_active = true
	dummy_pos = Vector2(270.0, 110.0)

func start_chamber_encounter(reg: Dictionary, kind: String, region_idx: int, chamber_num: int, arena: HadesArena, player_pos: Vector2) -> void:
	clear_all()
	if kind == "shop":
		return
	if kind == "boss":
		is_boss_fight = true
		waves_remaining = 0
		_spawn_boss(reg, region_idx)
		pending_sfx.append("boss_horn")
		return

	# Standard Hades combat encounter: 2 crisp waves (fast pacing!)
	waves_remaining = 2
	wave_delay_t = 0.45
	_spawn_wave(reg, region_idx, chamber_num, arena, player_pos, false)
	waves_remaining -= 1

func _spawn_wave(reg: Dictionary, region_idx: int, chamber_num: int, arena: HadesArena, player_pos: Vector2, second_wave: bool) -> void:
	var pool: Array = reg.get("enemies", ["skeleton", "archer"]) as Array
	var archetypes: Dictionary = HadesData.get_enemy_archetypes()
	var count: int = clampi(4 + region_idx + (1 if second_wave else 0) + int(chamber_num / 4), 4, 9)
	var scale_hp: float = 1.0 + float(region_idx) * 0.36 + float(chamber_num) * 0.05
	var scale_dmg: float = 1.0 + float(region_idx) * 0.22

	for i: int in range(count):
		var key: String = str(pool[randi() % pool.size()])
		var arch: Dictionary = archetypes.get(key, archetypes["skeleton"]) as Dictionary
		var sp: Vector2 = arena.get_random_spawn_point(player_pos, 250.0)
		var is_elite: bool = (i == 0 and (second_wave or region_idx >= 1))
		var max_hp: float = roundf(float(arch["hp"]) * scale_hp * (1.75 if is_elite else 1.0))
		var armor: float = roundf(max_hp * 0.55) if is_elite else 0.0
		var en: Dictionary = {
			"uid": _next_uid,
			"id": key,
			"name": ("정예 " if is_elite else "") + str(arch["name"]),
			"is_boss": false,
			"is_elite": is_elite,
			"pos": sp,
			"vel": Vector2.ZERO,
			"kb": Vector2.ZERO,
			"r": float(arch["r"]) * (1.18 if is_elite else 1.0),
			"hp": max_hp,
			"max_hp": max_hp,
			"armor": armor,
			"max_armor": armor,
			"spd": float(arch["spd"]) * (1.08 if is_elite else 1.0),
			"dmg": roundf(float(arch["dmg"]) * scale_dmg),
			"ai": str(arch["ai"]),
			"prefix": str(arch["prefix"]),
			"frames": int(arch["frames"]),
			"col": arch["col"] as Color,
			"facing": 1.0,
			"cd": randf_range(0.55, 1.35),
			"windup": 0.0,
			"windup_max": 0.55,
			"windup_dir": Vector2.RIGHT,
			"charge_t": 0.0,
			"charge_dir": Vector2.RIGHT,
			"flash_t": 0.0,
			"spawn_t": 0.42,
			"lodged_casts": 0,
			"lodge_timer": 0.0,
			"curses": {} # curse_name -> duration
		}
		_next_uid += 1
		enemies.append(en)
		burst_rings.append({"pos": sp, "r": 12.0, "max_r": 46.0, "life": 0.36, "max_life": 0.36, "col": Color(0.95, 0.32, 0.28)})

func _spawn_boss(reg: Dictionary, region_idx: int) -> void:
	var max_hp: float = 1150.0 + float(region_idx) * 620.0
	var max_armor: float = 280.0 + float(region_idx) * 140.0
	var en: Dictionary = {
		"uid": _next_uid,
		"id": str(reg["boss_id"]),
		"name": str(reg["boss_name"]),
		"title": str(reg["boss_title"]),
		"is_boss": true,
		"is_elite": true,
		"phase": 1,
		"phase_invuln": 0.0,
		"pos": Vector2(0.0, -190.0),
		"vel": Vector2.ZERO,
		"kb": Vector2.ZERO,
		"r": 46.0,
		"hp": max_hp,
		"max_hp": max_hp,
		"armor": max_armor,
		"max_armor": max_armor,
		"spd": 158.0 + float(region_idx) * 11.0,
		"dmg": 18.0 + float(region_idx) * 4.0,
		"ai": "boss",
		"prefix": str(reg["boss_prefix"]),
		"frames": int(reg["boss_frames"]),
		"col": reg["accent"] as Color,
		"facing": 1.0,
		"cd": 1.00,
		"pattern_idx": 0,
		"windup": 0.0,
		"windup_max": 0.65,
		"windup_dir": Vector2.DOWN,
		"charge_t": 0.0,
		"charge_dir": Vector2.DOWN,
		"flash_t": 0.0,
		"spawn_t": 0.55,
		"lodged_casts": 0,
		"lodge_timer": 0.0,
		"curses": {}
	}
	_next_uid += 1
	enemies.append(en)
	active_boss_idx = 0

func get_boss_data() -> Dictionary:
	for en: Dictionary in enemies:
		if bool(en["is_boss"]):
			return en
	return {}

# ==============================================================================
# PLAYER ACTIONS -> COMBAT RESOLUTION
# ==============================================================================

func handle_player_dash(dash_ev: Dictionary, run_state: HadesRunState, player: HadesPlayer) -> void:
	var from_p: Vector2 = dash_ev["from"] as Vector2
	var ddir: Vector2 = dash_ev["dir"] as Vector2
	var dash_boon: Dictionary = dash_ev.get("dash_boon", {}) as Dictionary
	pending_sfx.append("dash")

	if dash_boon.is_empty():
		return
	var bid: String = str(dash_boon["id"])
	var val: float = float(dash_boon["val"]) * run_state.get_global_dmg_mult()

	if bid == "ignis_dash":
		floor_zones.append({"pos": from_p, "r": 58.0, "life": 2.4, "dps": val * 1.15, "col": Color(1.0, 0.42, 0.14), "curse": "scorch"})
		floor_zones.append({"pos": from_p + ddir * 75.0, "r": 54.0, "life": 2.4, "dps": val * 1.15, "col": Color(1.0, 0.42, 0.14), "curse": "scorch"})
		pending_sfx.append("fire_meteor")
	elif bid == "astra_dash":
		var struck: int = 0
		for i: int in range(enemies.size() - 1, -1, -1):
			if i >= enemies.size():
				continue
			var ep: Vector2 = enemies[i]["pos"] as Vector2
			if ep.distance_to(from_p) < 210.0 and struck < 3:
				struck += 1
				lightning_arcs.append({"a": ep + Vector2(0.0, -180.0), "b": ep, "life": 0.22, "col": Color(1.0, 0.90, 0.28)})
				_apply_curse(enemies[i], "jolted", 4.5)
				_damage_enemy(i, val, false, ddir, 90.0, run_state, player)
		if struck > 0:
			pending_sfx.append("lightning_strike")
	elif bid == "glacia_dash":
		burst_rings.append({"pos": from_p, "r": 16.0, "max_r": 120.0, "life": 0.26, "max_life": 0.26, "col": Color(0.42, 0.90, 1.0)})
		for i: int in range(enemies.size() - 1, -1, -1):
			if i >= enemies.size():
				continue
			if (enemies[i]["pos"] as Vector2).distance_to(from_p) < 120.0 + float(enemies[i]["r"]):
				_apply_curse(enemies[i], "chill", 4.5)
				_damage_enemy(i, val, false, ddir, 110.0, run_state, player)
		pending_sfx.append("ice_shatter")
	elif bid == "solaris_dash":
		burst_rings.append({"pos": from_p + ddir * 45.0, "r": 18.0, "max_r": 84.0, "life": 0.24, "max_life": 0.24, "col": Color(1.0, 0.94, 0.52)})
		_deflect_enemy_projectiles(from_p + ddir * 45.0, 96.0, val * 1.4, run_state)

func handle_player_attack(ev: Dictionary, player: HadesPlayer, run_state: HadesRunState) -> void:
	var dir: Vector2 = ev["dir"] as Vector2
	var dmg: float = float(ev["dmg"])
	var crit_ch: float = float(ev["crit_chance"])
	var boon: Dictionary = ev.get("boon", {}) as Dictionary
	var col: Color = _boon_color(boon, player.hero.get("col", Color(1.0, 0.85, 0.45)) as Color)
	var is_dash_st: bool = bool(ev["is_dash_strike"])
	var step: int = int(ev["combo_step"])

	if bool(ev["ranged"]):
		pending_sfx.append("arrow_volley" if str(player.hero["id"]) == "elf" else "magic")
		var is_crit: bool = randf() < crit_ch
		var spd: float = 880.0 if str(player.hero["id"]) == "elf" else 740.0
		player_projs.append({
			"pos": player.pos + dir * 24.0,
			"vel": dir * spd,
			"dmg": dmg,
			"crit": is_crit,
			"r": 11.0 if is_dash_st else 9.0,
			"col": col,
			"life": 0.72,
			"pierce": 2 if (is_dash_st or step == 3) else 0,
			"boon": boon,
			"is_cast": false,
			"homing": false,
			"hit_ids": {}
		})
		return

	# Crisp Melee Directional Slash Arc!
	pending_sfx.append("sword_heavy" if (step == 3 or is_dash_st) else "slash")
	var rng: float = float(ev["range"])
	var arc: float = float(ev["arc"])
	var ang: float = dir.angle()
	slash_arcs.append({
		"pos": player.pos + dir * 20.0,
		"ang": ang,
		"arc": arc,
		"r": rng,
		"col": col,
		"life": 0.16,
		"max_life": 0.16,
		"flip": (step == 2)
	})

	# Solaris Attack Boon: Deflect enemy projectiles inside the slash arc!
	if str(boon.get("id", "")) == "solaris_attack":
		_deflect_enemy_projectiles(player.pos + dir * (rng * 0.5), rng * 0.72, dmg * 1.25, run_state)

	# Hit enemies in directional cone
	var hit_any: bool = false
	for i: int in range(enemies.size() - 1, -1, -1):
		if i >= enemies.size():
			continue
		var en: Dictionary = enemies[i]
		var to_e: Vector2 = (en["pos"] as Vector2) - player.pos
		var dist: float = to_e.length()
		if dist > rng + float(en["r"]):
			continue
		var ang_diff: float = absf(wrapf(to_e.angle() - ang, -PI, PI))
		if ang_diff > arc * 0.55 and dist > 34.0:
			continue
		hit_any = true
		var is_crit: bool = randf() < crit_ch
		var kb_force: float = 290.0 if (step == 3 or is_dash_st) else 155.0
		_apply_boon_on_hit(en, boon, run_state, player, dir)
		if is_dash_st and run_state.has_boon("umbra_dash"):
			_apply_curse(en, "weak", 4.5)
		_damage_enemy(i, dmg, is_crit, dir, kb_force, run_state, player)

	# Hub Training Dummy
	if dummy_active and player.pos.distance_to(dummy_pos) <= rng + 34.0:
		var is_crit_d: bool = randf() < crit_ch
		_hit_dummy(dmg, is_crit_d, dir, col)
		hit_any = true

	# Hit breakable Explosive Ember Urns & Supply Barrels in melee swing!
	_hit_breakables_in_area(player.pos + dir * (rng * 0.45), rng * 0.72, run_state, player, null)

	if hit_any and (step == 3 or is_dash_st):
		pending_shake = maxf(pending_shake, 6.0 if step == 3 else 4.5)
		if step == 3:
			var slam_p: Vector2 = player.pos + dir * (rng * 0.55)
			burst_rings.append({"pos": slam_p, "r": 16.0, "max_r": 96.0, "life": 0.22, "max_life": 0.22, "col": col})
			pending_decals.append({"pos": slam_p, "sc": 0.72, "col": Color(0.85, 0.80, 0.78, 0.48)})
			pending_hitstop = maxf(pending_hitstop, 0.045)

func handle_player_special(ev: Dictionary, player: HadesPlayer, run_state: HadesRunState) -> void:
	var kind: String = str(ev["kind"])
	var dir: Vector2 = ev["dir"] as Vector2
	var dmg: float = float(ev["dmg"])
	var crit_ch: float = float(ev["crit_chance"])
	var boon: Dictionary = ev.get("boon", {}) as Dictionary
	var col: Color = _boon_color(boon, player.hero.get("col", Color(1.0, 0.85, 0.45)) as Color)
	var is_solaris_sp: bool = str(boon.get("id", "")) == "solaris_special"

	if kind == "shield_throw":
		pending_sfx.append("parry")
		player_projs.append({
			"pos": player.pos + dir * 26.0,
			"vel": dir * 940.0,
			"dmg": dmg,
			"crit": randf() < crit_ch,
			"r": 21.0,
			"col": col,
			"life": 1.85,
			"pierce": 8,
			"boomerang": true,
			"state": "outbound",
			"outbound_t": 0.0,
			"bounces_left": 4,
			"spin": 0.0,
			"trail": [],
			"boon": boon,
			"is_cast": false,
			"homing": false,
			"hit_ids": {}
		})
		if is_solaris_sp:
			_deflect_enemy_projectiles(player.pos + dir * 52.0, 120.0, dmg, run_state)
	elif kind == "fan_volley":
		pending_sfx.append("arrow_volley")
		for k: int in range(-2, 3):
			var vdir: Vector2 = dir.rotated(float(k) * 0.14)
			player_projs.append({
				"pos": player.pos + vdir * 20.0,
				"vel": vdir * 860.0,
				"dmg": dmg,
				"crit": randf() < crit_ch,
				"r": 10.0,
				"col": col,
				"life": 0.68,
				"pierce": 1,
				"boon": boon,
				"is_cast": false,
				"homing": false,
				"hit_ids": {}
			})
	elif kind == "arcane_blast":
		var tp: Vector2 = ev["target_pos"] as Vector2
		if tp.distance_to(player.pos) > 360.0:
			tp = player.pos + (tp - player.pos).normalized() * 360.0
		pending_sfx.append("fire_meteor")
		_detonate_aoe(tp, 138.0, dmg, crit_ch, col, boon, run_state, player)
	else:
		# Radial hero specials (whirl_slam, holy_nova, thorn_ring, soul_nova)
		var rad: float = 158.0 if kind == "whirl_slam" else 148.0
		pending_sfx.append("holy_pillar" if kind == "holy_nova" else ("dark_explode" if kind == "soul_nova" else "brutal"))
		_detonate_aoe(player.pos, rad, dmg, crit_ch, col, boon, run_state, player)
		if is_solaris_sp:
			_deflect_enemy_projectiles(player.pos, rad, dmg, run_state)

func handle_player_cast(ev: Dictionary, player: HadesPlayer, _run_state: HadesRunState) -> void:
	var dir: Vector2 = ev["dir"] as Vector2
	var dmg: float = float(ev["dmg"])
	var boon: Dictionary = ev.get("boon", {}) as Dictionary
	var bid: String = str(boon.get("id", ""))
	var col: Color = _boon_color(boon, Color(1.0, 0.24, 0.34))

	pending_sfx.append("magic")
	player_projs.append({
		"pos": player.pos + dir * 24.0,
		"vel": dir * (900.0 if bid == "glacia_cast" else 720.0),
		"dmg": dmg,
		"crit": (bid == "umbra_cast" and randf() < 0.35),
		"r": 13.0,
		"col": col,
		"life": 0.95,
		"pierce": 3 if bid == "glacia_cast" else 0,
		"boon": boon,
		"is_cast": true,
		"homing": (bid == "umbra_cast"),
		"explode_r": 115.0 if bid == "ignis_cast" else 0.0,
		"chain_count": 3 if bid == "astra_cast" else 0,
		"hit_ids": {}
	})

func handle_player_wrath(ev: Dictionary, player: HadesPlayer, run_state: HadesRunState) -> void:
	var pat_id: String = str(ev["patron_id"])
	var greater: bool = bool(ev["greater"])
	var pats: Dictionary = HadesData.get_patrons()
	var col: Color = (pats[pat_id] as Dictionary)["col"] as Color if pats.has(pat_id) else Color(1.0, 0.58, 0.18)
	pending_sfx.append("mega_evolve")
	pending_shake = maxf(pending_shake, 11.0 if greater else 7.0)
	pending_toast = "불씨의 분노 해방! (완전 각성)" if greater else "불씨의 가호 발동!"
	var rad: float = 340.0 if greater else 230.0
	var dmg: float = (120.0 if greater else 68.0) * run_state.get_global_dmg_mult()
	burst_rings.append({"pos": player.pos, "r": 20.0, "max_r": rad, "life": 0.42, "max_life": 0.42, "col": col})
	for i: int in range(enemies.size() - 1, -1, -1):
		if i >= enemies.size():
			continue
		if (enemies[i]["pos"] as Vector2).distance_to(player.pos) <= rad + float(enemies[i]["r"]):
			var dd: Vector2 = ((enemies[i]["pos"] as Vector2) - player.pos).normalized()
			_damage_enemy(i, dmg, true, dd, 280.0, run_state, player)

func _detonate_aoe(center: Vector2, rad: float, dmg: float, crit_ch: float, col: Color, boon: Dictionary, run_state: HadesRunState, player: HadesPlayer) -> void:
	burst_rings.append({"pos": center, "r": 16.0, "max_r": rad, "life": 0.28, "max_life": 0.28, "col": col})
	pending_shake = maxf(pending_shake, 5.5)
	for i: int in range(enemies.size() - 1, -1, -1):
		if i >= enemies.size():
			continue
		var ep: Vector2 = enemies[i]["pos"] as Vector2
		if ep.distance_to(center) <= rad + float(enemies[i]["r"]):
			var dd: Vector2 = (ep - center).normalized() if ep.distance_to(center) > 2.0 else Vector2.RIGHT
			_apply_boon_on_hit(enemies[i], boon, run_state, player, dd)
			_damage_enemy(i, dmg, randf() < crit_ch, dd, 240.0, run_state, player)
	if dummy_active and dummy_pos.distance_to(center) <= rad + 34.0:
		_hit_dummy(dmg, randf() < crit_ch, Vector2.RIGHT, col)

func _boon_color(boon: Dictionary, fallback: Color) -> Color:
	if boon.is_empty():
		return fallback
	var pats: Dictionary = HadesData.get_patrons()
	var pid: String = str(boon.get("patron", ""))
	if pats.has(pid):
		return (pats[pid] as Dictionary)["col"] as Color
	return fallback

func _apply_curse(en: Dictionary, curse_name: String, dur: float) -> void:
	var curses: Dictionary = en["curses"] as Dictionary
	curses[curse_name] = maxf(float(curses.get(curse_name, 0.0)), dur)

func _apply_boon_on_hit(en: Dictionary, boon: Dictionary, run_state: HadesRunState, player: HadesPlayer, dir: Vector2) -> void:
	if boon.is_empty():
		return
	var bid: String = str(boon["id"])
	var ep: Vector2 = en["pos"] as Vector2
	if bid.begins_with("ignis_"):
		_apply_curse(en, "scorch", 4.5)
		if bid == "ignis_special":
			burst_rings.append({"pos": ep, "r": 12.0, "max_r": 84.0, "life": 0.22, "max_life": 0.22, "col": Color(1.0, 0.44, 0.16)})
	elif bid.begins_with("astra_"):
		_apply_curse(en, "jolted", 4.5)
		if bid == "astra_attack" or bid == "astra_special":
			var zap_dmg: float = float(boon["val"]) * (0.45 if bid == "astra_special" else 1.0) * run_state.get_global_dmg_mult()
			_chain_lightning_from(ep, int(en["uid"]), zap_dmg, 3, run_state, player)
	elif bid.begins_with("glacia_"):
		_apply_curse(en, "chill", 5.0)
	elif bid.begins_with("umbra_"):
		if bid == "umbra_special":
			_apply_curse(en, "weak", 5.0)
	elif bid.begins_with("solaris_"):
		_apply_curse(en, "exposed", 5.0)
	if dir.length() > 0.0:
		pass

func _chain_lightning_from(origin: Vector2, exclude_uid: int, dmg: float, bounces: int, run_state: HadesRunState, player: HadesPlayer) -> void:
	var cur: Vector2 = origin
	var visited: Dictionary = {exclude_uid: true}
	for _b: int in range(bounces):
		var best_i: int = -1
		var best_d: float = 210.0
		for i: int in range(enemies.size()):
			var uid: int = int(enemies[i]["uid"])
			if visited.has(uid):
				continue
			var d: float = (enemies[i]["pos"] as Vector2).distance_to(cur)
			if d < best_d:
				best_d = d
				best_i = i
		if best_i == -1:
			break
		var target_pos: Vector2 = enemies[best_i]["pos"] as Vector2
		visited[int(enemies[best_i]["uid"])] = true
		lightning_arcs.append({"a": cur, "b": target_pos, "life": 0.18, "col": Color(1.0, 0.90, 0.28)})
		_apply_curse(enemies[best_i], "jolted", 4.0)
		_damage_enemy(best_i, dmg, false, (target_pos - cur).normalized(), 40.0, run_state, player)
		cur = target_pos

func _deflect_enemy_projectiles(center: Vector2, rad: float, bonus_dmg: float, run_state: HadesRunState) -> void:
	var deflected: bool = false
	for i: int in range(enemy_projs.size() - 1, -1, -1):
		var ep: Dictionary = enemy_projs[i]
		var epos: Vector2 = ep["pos"] as Vector2
		if epos.distance_to(center) <= rad + float(ep["r"]):
			var rv: Vector2 = -(ep["vel"] as Vector2).normalized() * 760.0
			player_projs.append({
				"pos": epos,
				"vel": rv,
				"dmg": maxf(bonus_dmg, float(ep["dmg"]) * 2.4) * run_state.get_global_dmg_mult(),
				"crit": true,
				"r": float(ep["r"]) + 4.0,
				"col": Color(1.0, 0.94, 0.48),
				"life": 1.1,
				"pierce": 1,
				"boon": {},
				"is_cast": false,
				"homing": false,
				"hit_ids": {}
			})
			enemy_projs.remove_at(i)
			deflected = true
			float_texts.append({"pos": epos + Vector2(0.0, -24.0), "vel": Vector2(0.0, -68.0), "txt": "반사!", "col": Color(1.0, 0.94, 0.48), "life": 0.72, "size": 18})
	if deflected:
		pending_sfx.append("parry")
		pending_hitstop = maxf(pending_hitstop, 0.045)

func _damage_enemy(idx: int, raw_dmg: float, is_crit: bool, knock_dir: Vector2, kb_force: float, run_state: HadesRunState, player: HadesPlayer) -> void:
	if idx < 0 or idx >= enemies.size():
		return
	var en: Dictionary = enemies[idx]
	if float(en.get("phase_invuln", 0.0)) > 0.0:
		return
	var ep: Vector2 = en["pos"] as Vector2
	var curses: Dictionary = en["curses"] as Dictionary

	var mult: float = 1.0
	# Boiling Blood: +25% damage when a Bloodstone Cast is lodged in the enemy!
	if int(en["lodged_casts"]) > 0:
		mult += 0.25
	# Privileged Status: +30% damage when 2+ Patron curses are active!
	if curses.size() >= 2:
		mult += 0.30
	if curses.has("exposed"):
		mult += 0.22
	if curses.has("scorch") and run_state.has_boon("ignis_passive"):
		mult += run_state.get_boon_value("ignis_passive") / 100.0
	if is_crit:
		var crit_m: float = 1.75 + (run_state.get_boon_value("umbra_passive") / 100.0)
		mult *= crit_m

	var dmg: float = maxf(1.0, roundf(raw_dmg * mult))
	var armor: float = float(en["armor"])
	var hit_armor: bool = false
	if armor > 0.0:
		hit_armor = true
		armor = maxf(0.0, armor - dmg)
		en["armor"] = armor
		if armor <= 0.0:
			float_texts.append({"pos": ep + Vector2(0.0, -48.0), "vel": Vector2(0.0, -56.0), "txt": "방어막 파괴!", "col": Color(1.0, 0.86, 0.32), "life": 0.90, "size": 17})
			pending_sfx.append("parry")
	else:
		en["hp"] = float(en["hp"]) - dmg
		if not bool(en["is_boss"]):
			en["kb"] = knock_dir * kb_force
		else:
			en["kb"] = knock_dir * (kb_force * 0.14)

	en["flash_t"] = 0.10
	var wrath_gain: float = (2.8 if not bool(en["is_boss"]) else 1.8) * (1.35 if run_state.has_boon("astra_passive") else 1.0)
	run_state.wrath = minf(run_state.max_wrath, run_state.wrath + wrath_gain)

	# Crisp hit sparks & damage number
	var txt_col: Color = Color(1.0, 0.86, 0.22) if is_crit else (Color(0.98, 0.84, 0.38) if hit_armor else Color(0.98, 0.96, 0.94))
	float_texts.append({
		"pos": ep + Vector2(randf_range(-16.0, 16.0), -34.0),
		"vel": Vector2(randf_range(-28.0, 28.0), -82.0),
		"txt": str(int(dmg)) + ("!" if is_crit else ""),
		"col": txt_col,
		"life": 0.68,
		"size": 21 if is_crit else 15
	})
	_spawn_sparks(ep, knock_dir, 6 if is_crit else 3, txt_col)
	hit_flashes.append({"pos": ep + Vector2(0.0, -18.0), "life": 0.16, "max_life": 0.16, "sz": 74.0 if is_crit else 52.0, "rot": randf_range(0.0, TAU), "col": txt_col})
	pending_sfx.append("crit" if is_crit else "hit")
	if is_crit:
		pending_hitstop = maxf(pending_hitstop, 0.032)

	# Boss Phase 2 transition at 50% HP (brief dramatic invulnerable roar + armor refresh!)
	if bool(en["is_boss"]) and int(en["phase"]) == 1 and float(en["hp"]) <= float(en["max_hp"]) * 0.50 and float(en["hp"]) > 0.0:
		en["phase"] = 2
		en["phase_invuln"] = 0.70
		en["armor"] = float(en["max_armor"]) * 0.75
		en["cd"] = 0.75
		burst_rings.append({"pos": ep, "r": 24.0, "max_r": 290.0, "life": 0.50, "max_life": 0.50, "col": Color(1.0, 0.26, 0.18)})
		pending_sfx.append("boss_roar")
		pending_shake = maxf(pending_shake, 13.0)
		pending_toast = str(en["name"]) + " — 2페이즈 각성!"

	# Death handling
	if float(en["hp"]) <= 0.0:
		_on_enemy_killed(idx, run_state, player)

func _on_enemy_killed(idx: int, run_state: HadesRunState, player: HadesPlayer) -> void:
	var en: Dictionary = enemies[idx]
	if float(en.get("phase_invuln", 0.0)) > 0.0:
		return
	var ep: Vector2 = en["pos"] as Vector2
	var lodged: int = int(en["lodged_casts"])
	var curses: Dictionary = en["curses"] as Dictionary
	var was_boss: bool = bool(en["is_boss"])

	# Drop any lodged Bloodstones cleanly on the floor for retrieval!
	for _k: int in range(lodged):
		bloodstones.append({"pos": ep + Vector2(randf_range(-22.0, 22.0), randf_range(-16.0, 16.0)), "life": 12.0})

	# Glacia Passive: Frost Shatter explosion on chilled kill
	if curses.has("chill") and run_state.has_boon("glacia_passive"):
		var sh_dmg: float = run_state.get_boon_value("glacia_passive") * run_state.get_global_dmg_mult()
		burst_rings.append({"pos": ep, "r": 14.0, "max_r": 120.0, "life": 0.28, "max_life": 0.28, "col": Color(0.42, 0.92, 1.0)})
		enemies.remove_at(idx)
		for j: int in range(enemies.size() - 1, -1, -1):
			if j < enemies.size() and (enemies[j]["pos"] as Vector2).distance_to(ep) <= 125.0:
				_damage_enemy(j, sh_dmg, false, ((enemies[j]["pos"] as Vector2) - ep).normalized(), 120.0, run_state, player)
	else:
		enemies.remove_at(idx)

	run_state.kills_in_run += 1
	run_state.gold += 35 if was_boss else (12 if bool(en["is_elite"]) else 5)
	run_state.add_darkness(35 if was_boss else (4 if bool(en["is_elite"]) else 1))

	burst_rings.append({"pos": ep, "r": 10.0, "max_r": 120.0 if was_boss else 52.0, "life": 0.34, "max_life": 0.34, "col": en["col"] as Color})
	pending_decals.append({"pos": ep + Vector2(0.0, 6.0), "sc": 1.6 if was_boss else 0.95, "col": Color(0.9, 0.85, 0.88, 0.72)})
	_spawn_sparks(ep, Vector2.UP, 16 if was_boss else 8, en["col"] as Color)
	var is_final_boss: bool = was_boss and str(en["id"]) == "ignis"
	pending_hitstop = maxf(pending_hitstop, 0.22 if is_final_boss else (0.095 if was_boss else 0.025))
	pending_shake = maxf(pending_shake, 18.0 if is_final_boss else (14.0 if was_boss else 3.5))
	if was_boss:
		enemy_projs.clear()
		telegraphs.clear()
		if is_final_boss:
			burst_rings.append({"pos": ep, "r": 20.0, "max_r": 360.0, "life": 0.65, "max_life": 0.65, "col": Color(1.0, 0.84, 0.34)})
		pending_sfx.append("stage_clear")

func _hit_dummy(dmg: float, is_crit: bool, dir: Vector2, col: Color) -> void:
	dummy_flash_t = 0.12
	dummy_shake = dir * 10.0
	var final_d: int = int(roundf(dmg * (1.75 if is_crit else 1.0)))
	float_texts.append({
		"pos": dummy_pos + Vector2(randf_range(-16.0, 16.0), -42.0),
		"vel": Vector2(randf_range(-20.0, 20.0), -78.0),
		"txt": str(final_d) + ("!" if is_crit else ""),
		"col": Color(1.0, 0.88, 0.24) if is_crit else col,
		"life": 0.72,
		"size": 21 if is_crit else 16
	})
	_spawn_sparks(dummy_pos, dir, 6, col)
	pending_sfx.append("crit" if is_crit else "hit")

func _spawn_sparks(origin: Vector2, dir: Vector2, count: int, col: Color) -> void:
	for _i: int in range(count):
		var ang: float = dir.angle() + randf_range(-1.1, 1.1)
		var spd: float = randf_range(120.0, 340.0)
		sparks.append({
			"pos": origin,
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"life": randf_range(0.14, 0.28),
			"max_life": 0.28,
			"col": col
		})

# ==============================================================================
# PER-FRAME SIMULATION UPDATE
# ==============================================================================

var _active_arena: HadesArena = null

func update(dt: float, player: HadesPlayer, arena: HadesArena, run_state: HadesRunState) -> void:
	_active_arena = arena
	if dummy_flash_t > 0.0:
		dummy_flash_t = maxf(0.0, dummy_flash_t - dt)
	dummy_shake = dummy_shake.lerp(Vector2.ZERO, clampf(dt * 18.0, 0.0, 1.0))

	# Bull-Rush Shield Bash collision (smashes enemies, breaks armor & shatters urns!)
	if player.bull_rush_t > 0.0:
		_hit_breakables_in_area(player.pos, 48.0, run_state, player, arena)
		var sp_b: Dictionary = run_state.get_slot_boon("special")
		for bi: int in range(enemies.size() - 1, -1, -1):
			if bi >= enemies.size():
				continue
			var en_b: Dictionary = enemies[bi]
			var buid: int = int(en_b["uid"])
			if player.bull_rush_hits.has(buid):
				continue
			if (en_b["pos"] as Vector2).distance_to(player.pos) <= float(en_b["r"]) + 38.0:
				player.bull_rush_hits[buid] = true
				_apply_boon_on_hit(en_b, sp_b, run_state, player, player.bull_rush_dir)
				_damage_enemy(bi, player.bull_rush_dmg, true, player.bull_rush_dir, 420.0, run_state, player)
				burst_rings.append({"pos": en_b["pos"] as Vector2, "r": 14.0, "max_r": 74.0, "life": 0.20, "max_life": 0.20, "col": Color(1.0, 0.86, 0.34)})
				pending_shake = maxf(pending_shake, 6.5)
				pending_hitstop = maxf(pending_hitstop, 0.04)
		if dummy_active and player.pos.distance_to(dummy_pos) <= 58.0 and not player.bull_rush_hits.has(-999):
			player.bull_rush_hits[-999] = true
			_hit_dummy(player.bull_rush_dmg, true, player.bull_rush_dir, Color(1.0, 0.88, 0.38))

	# Active Wrath periodic pulses
	if player.wrath_active_t > 0.0:
		player.wrath_tick_t -= dt
		if player.wrath_tick_t <= 0.0:
			player.wrath_tick_t = 0.28
			var w_dmg: float = 28.0 * run_state.get_global_dmg_mult()
			burst_rings.append({"pos": player.pos, "r": 24.0, "max_r": 165.0, "life": 0.22, "max_life": 0.22, "col": Color(1.0, 0.72, 0.24)})
			for i: int in range(enemies.size() - 1, -1, -1):
				if i < enemies.size() and (enemies[i]["pos"] as Vector2).distance_to(player.pos) <= 170.0:
					_damage_enemy(i, w_dmg, false, ((enemies[i]["pos"] as Vector2) - player.pos).normalized(), 120.0, run_state, player)

	# Solaris Dash continuous deflect while dashing
	if player.is_dashing() and run_state.has_boon("solaris_dash"):
		_deflect_enemy_projectiles(player.pos, 64.0, run_state.get_boon_value("solaris_dash"), run_state)

	_update_floor_zones(dt, run_state, player)
	_update_player_projectiles(dt, arena, run_state, player)
	_update_enemies(dt, player, arena, run_state)
	_update_enemy_projectiles(dt, player, arena, run_state)
	_update_telegraphs(dt, player, run_state)
	_update_bloodstones(dt, player)
	_update_vfx(dt)

	# Wave & Chamber Clear progression
	if not arena.is_hub and not arena.cleared:
		if enemies.is_empty():
			if waves_remaining > 0:
				wave_delay_t -= dt
				if wave_delay_t <= 0.0:
					waves_remaining -= 1
					_spawn_wave(arena.region, run_state.region_idx, run_state.total_chamber, arena, player.pos, true)
			else:
				arena.mark_chamber_cleared()
				chamber_just_cleared = true
				# Auto-retrieve all Bloodstones on clear
				bloodstones.clear()
				player.cast_ammo = player.max_cast_ammo
				if run_state.has_boon("solaris_passive"):
					run_state.heal(8.0)
				pending_sfx.append("fairy")

func _hit_breakables_in_area(center: Vector2, rad: float, run_state: HadesRunState, player: HadesPlayer, arena_in: HadesArena) -> void:
	var ar: HadesArena = arena_in if arena_in != null else _active_arena
	if ar == null or ar.breakables.is_empty():
		return
	for i: int in range(ar.breakables.size() - 1, -1, -1):
		if i >= ar.breakables.size():
			continue
		var bk: Dictionary = ar.breakables[i]
		var bp: Vector2 = bk["pos"] as Vector2
		if bp.distance_to(center) <= rad + float(bk["r"]):
			var kind: String = str(bk["kind"])
			ar.breakables.remove_at(i)
			if kind == "urn":
				# Explosive Ember Urn! Blasts nearby foes & chain-detonates adjacent urns!
				burst_rings.append({"pos": bp, "r": 18.0, "max_r": 170.0, "life": 0.36, "max_life": 0.36, "col": Color(1.0, 0.42, 0.14)})
				pending_decals.append({"pos": bp, "sc": 1.45, "col": Color(0.95, 0.85, 0.80, 0.78)})
				_spawn_sparks(bp, Vector2.UP, 14, Color(1.0, 0.62, 0.20))
				pending_sfx.append("fire_meteor")
				pending_shake = maxf(pending_shake, 8.0)
				pending_hitstop = maxf(pending_hitstop, 0.035)
				var urn_dmg: float = 95.0 * run_state.get_global_dmg_mult()
				for ej: int in range(enemies.size() - 1, -1, -1):
					if ej < enemies.size() and (enemies[ej]["pos"] as Vector2).distance_to(bp) <= 170.0 + float(enemies[ej]["r"]):
						_apply_curse(enemies[ej], "scorch", 4.5)
						_damage_enemy(ej, urn_dmg, true, ((enemies[ej]["pos"] as Vector2) - bp).normalized(), 260.0, run_state, player)
				_hit_breakables_in_area(bp, 155.0, run_state, player, ar)
			else:
				# Supply Barrel: drops gold or healing ember!
				_spawn_sparks(bp, Vector2.UP, 8, Color(0.76, 0.58, 0.34))
				pending_sfx.append("hit")
				if run_state.hp < run_state.max_hp * 0.85 and randf() < 0.45:
					var h_amt: float = run_state.heal(14.0)
					float_texts.append({"pos": bp + Vector2(0.0, -24.0), "vel": Vector2(0.0, -56.0), "txt": "+%d HP" % int(roundf(h_amt)), "col": Color(0.45, 0.96, 0.55), "life": 0.85, "size": 15})
				else:
					run_state.gold += 14
					float_texts.append({"pos": bp + Vector2(0.0, -24.0), "vel": Vector2(0.0, -56.0), "txt": "+14G", "col": Color(1.0, 0.86, 0.30), "life": 0.85, "size": 15})

func _update_floor_zones(dt: float, run_state: HadesRunState, player: HadesPlayer) -> void:
	for i: int in range(floor_zones.size() - 1, -1, -1):
		var z: Dictionary = floor_zones[i]
		z["life"] = float(z["life"]) - dt
		var tick_acc: float = float(z.get("tick", 0.0)) + dt
		if tick_acc >= 0.35:
			tick_acc = 0.0
			var zp: Vector2 = z["pos"] as Vector2
			var zr: float = float(z["r"])
			var zdmg: float = float(z["dps"]) * 0.35
			var zcurse: String = str(z.get("curse", ""))
			for j: int in range(enemies.size() - 1, -1, -1):
				if j < enemies.size() and (enemies[j]["pos"] as Vector2).distance_to(zp) <= zr + float(enemies[j]["r"]):
					if zcurse != "":
						_apply_curse(enemies[j], zcurse, 3.0)
					_damage_enemy(j, zdmg, false, Vector2.ZERO, 0.0, run_state, player)
		z["tick"] = tick_acc
		if float(z["life"]) <= 0.0:
			floor_zones.remove_at(i)

func _update_player_projectiles(dt: float, arena: HadesArena, run_state: HadesRunState, player: HadesPlayer) -> void:
	for i: int in range(player_projs.size() - 1, -1, -1):
		if i >= player_projs.size():
			continue
		var pr: Dictionary = player_projs[i]
		pr["life"] = float(pr["life"]) - dt
		var pos: Vector2 = pr["pos"] as Vector2
		var vel: Vector2 = pr["vel"] as Vector2

		# True Captain America / Hades Shield of Chaos Ricochet + Homing Catch Physics!
		var is_shield: bool = bool(pr.get("boomerang", false))
		if is_shield:
			pr["spin"] = float(pr.get("spin", 0.0)) + dt * 22.0
			var trail: Array = pr.get("trail", []) as Array
			trail.append(pos)
			if trail.size() > 10:
				trail.remove_at(0)
			pr["trail"] = trail

			# Flying Sun Shield blocks/shatters enemy projectiles in its path!
			var s_boon: Dictionary = pr.get("boon", {}) as Dictionary
			if str(s_boon.get("id", "")) == "solaris_special":
				_deflect_enemy_projectiles(pos, float(pr["r"]) + 24.0, float(pr["dmg"]), run_state)
			else:
				for epi: int in range(enemy_projs.size() - 1, -1, -1):
					if (enemy_projs[epi]["pos"] as Vector2).distance_to(pos) <= float(pr["r"]) + float(enemy_projs[epi]["r"]) + 8.0:
						_spawn_sparks(enemy_projs[epi]["pos"] as Vector2, vel.normalized(), 5, Color(1.0, 0.92, 0.52))
						enemy_projs.remove_at(epi)
						pending_sfx.append("guard_block")

			var st_s: String = str(pr.get("state", "outbound"))
			if st_s == "outbound":
				pr["outbound_t"] = float(pr.get("outbound_t", 0.0)) + dt
				var clamped_p: Vector2 = arena.clamp_inside_arena(pos + vel * dt, float(pr["r"]) * 0.6)
				var hit_wall_or_pillar: bool = (clamped_p.distance_to(pos + vel * dt) > 2.5)
				if hit_wall_or_pillar or float(pr["outbound_t"]) >= 0.42:
					if hit_wall_or_pillar:
						_spawn_sparks(pos, -vel.normalized(), 8, Color(1.0, 0.92, 0.56))
						pending_sfx.append("parry")
					pr["state"] = "returning"
					(pr["hit_ids"] as Dictionary).clear() # Allow crisp return-path hit!
					vel = (player.pos - pos).normalized() * 1080.0
			else:
				# Crisp accelerating homing return straight into Leon's hand!
				var to_p_s: Vector2 = player.pos - pos
				var dist_p_s: float = to_p_s.length()
				if dist_p_s < 42.0 or float(pr["life"]) <= 0.05:
					player.on_shield_caught()
					pending_sfx.append("guard_up")
					player_projs.remove_at(i)
					continue
				vel = vel.lerp(to_p_s.normalized() * 1160.0, clampf(dt * 18.0, 0.0, 1.0))

		# Umbra Homing Cast
		if bool(pr.get("homing", false)) and not enemies.is_empty():
			var best_p: Vector2 = enemies[0]["pos"] as Vector2
			var best_d: float = pos.distance_to(best_p)
			for en: Dictionary in enemies:
				var d: float = pos.distance_to(en["pos"] as Vector2)
				if d < best_d:
					best_d = d
					best_p = en["pos"] as Vector2
			var desired: Vector2 = (best_p - pos).normalized() * vel.length()
			vel = vel.lerp(desired, clampf(dt * 9.0, 0.0, 1.0))

		pos += vel * dt
		pr["pos"] = pos
		pr["vel"] = vel

		var remove_me: bool = false
		if arena.hits_pillar(pos, float(pr["r"]) * 0.5) and not is_shield:
			remove_me = true
		if not remove_me:
			# Flying projectiles & Ricochet Sun Shield can also detonate Ember Urns & Barrels!
			_hit_breakables_in_area(pos, float(pr["r"]) + 8.0, run_state, player, arena)
			var hit_ids: Dictionary = pr["hit_ids"] as Dictionary
			for j: int in range(enemies.size() - 1, -1, -1):
				if j >= enemies.size():
					continue
				var en: Dictionary = enemies[j]
				var uid: int = int(en["uid"])
				if hit_ids.has(uid):
					continue
				if pos.distance_to(en["pos"] as Vector2) <= float(en["r"]) + float(pr["r"]):
					hit_ids[uid] = true
					var pdir: Vector2 = vel.normalized()
					var boon: Dictionary = pr.get("boon", {}) as Dictionary
					_apply_boon_on_hit(en, boon, run_state, player, pdir)
					var is_cast: bool = bool(pr.get("is_cast", false))
					if is_cast:
						en["lodged_casts"] = int(en["lodged_casts"]) + 1
						en["lodge_timer"] = 8.0
						var er: float = float(pr.get("explode_r", 0.0))
						if er > 0.0:
							_detonate_aoe(pos, er, float(pr["dmg"]) * 0.75, 0.1, pr["col"] as Color, boon, run_state, player)
						var cc: int = int(pr.get("chain_count", 0))
						if cc > 0:
							_chain_lightning_from(pos, uid, float(pr["dmg"]) * 0.65, cc, run_state, player)
					var dmg_here: float = float(pr["dmg"]) * (0.78 if (is_shield and str(pr.get("state", "")) == "returning") else 1.0)
					_damage_enemy(j, dmg_here, bool(pr["crit"]), pdir, 210.0 if is_shield else 140.0, run_state, player)

					if is_shield:
						pending_sfx.append("parry")
						pending_hitstop = maxf(pending_hitstop, 0.026)
						burst_rings.append({"pos": pos, "r": 12.0, "max_r": 58.0, "life": 0.16, "max_life": 0.16, "col": pr["col"] as Color})
						if str(pr.get("state", "outbound")) == "outbound":
							var b_left: int = int(pr.get("bounces_left", 0))
							var next_pos: Vector2 = Vector2.ZERO
							var found_next: bool = false
							if b_left > 0:
								var best_bd: float = 340.0
								for en_n: Dictionary in enemies:
									var nuid: int = int(en_n["uid"])
									if hit_ids.has(nuid):
										continue
									var bd: float = pos.distance_to(en_n["pos"] as Vector2)
									if bd < best_bd:
										best_bd = bd
										next_pos = en_n["pos"] as Vector2
										found_next = true
							if found_next:
								pr["bounces_left"] = b_left - 1
								pr["outbound_t"] = 0.05
								vel = (next_pos - pos).normalized() * minf(1180.0, vel.length() * 1.06)
								pr["vel"] = vel
								break
							else:
								pr["state"] = "returning"
								hit_ids.clear()
								vel = (player.pos - pos).normalized() * 1080.0
								pr["vel"] = vel
								break
					else:
						var pierce: int = int(pr.get("pierce", 0))
						if pierce > 0:
							pr["pierce"] = pierce - 1
						else:
							remove_me = true
							break
		if not remove_me and dummy_active and pos.distance_to(dummy_pos) <= 32.0 + float(pr["r"]):
			var hit_ids_d: Dictionary = pr["hit_ids"] as Dictionary
			if not hit_ids_d.has(-999):
				hit_ids_d[-999] = true
				_hit_dummy(float(pr["dmg"]), bool(pr["crit"]), vel.normalized(), pr["col"] as Color)
				if is_shield:
					pending_sfx.append("parry")
					burst_rings.append({"pos": pos, "r": 12.0, "max_r": 56.0, "life": 0.16, "max_life": 0.16, "col": pr["col"] as Color})
					if str(pr.get("state", "outbound")) == "outbound":
						pr["state"] = "returning"
						vel = (player.pos - pos).normalized() * 1080.0
						pr["vel"] = vel
				else:
					if bool(pr.get("is_cast", false)):
						bloodstones.append({"pos": dummy_pos + Vector2(randf_range(-28.0, 28.0), 28.0), "life": 12.0})
					remove_me = true

		if remove_me or float(pr["life"]) <= 0.0:
			if is_shield:
				player.on_shield_caught()
			if bool(pr.get("is_cast", false)) and (pr["hit_ids"] as Dictionary).is_empty() and not (dummy_active and pos.distance_to(dummy_pos) <= 45.0):
				bloodstones.append({"pos": arena.clamp_inside_arena(pos, 18.0), "life": 12.0})
			player_projs.remove_at(i)

func _update_enemies(dt: float, player: HadesPlayer, arena: HadesArena, run_state: HadesRunState) -> void:
	for i: int in range(enemies.size() - 1, -1, -1):
		if i >= enemies.size():
			continue
		var en: Dictionary = enemies[i]
		if float(en["flash_t"]) > 0.0:
			en["flash_t"] = maxf(0.0, float(en["flash_t"]) - dt)
		if float(en.get("phase_invuln", 0.0)) > 0.0:
			en["phase_invuln"] = maxf(0.0, float(en["phase_invuln"]) - dt)
		if float(en["spawn_t"]) > 0.0:
			en["spawn_t"] = maxf(0.0, float(en["spawn_t"]) - dt)
			continue

		# Update curses (Scorch DoT, Chill slow, Weak, Jolted)
		var curses: Dictionary = en["curses"] as Dictionary
		var spd_mult: float = 1.0
		if curses.has("chill"):
			spd_mult = 0.65
		var scorch_tick: bool = false
		for ck_v: Variant in curses.keys():
			var ck: String = str(ck_v)
			var rem: float = float(curses[ck]) - dt
			if rem <= 0.0:
				curses.erase(ck)
			else:
				curses[ck] = rem
				if ck == "scorch":
					scorch_tick = true
		if scorch_tick:
			var sc_acc: float = float(en.get("scorch_acc", 0.0)) + dt
			if sc_acc >= 0.45:
				sc_acc = 0.0
				_damage_enemy(i, 9.0 * run_state.get_global_dmg_mult(), false, Vector2.ZERO, 0.0, run_state, player)
				if i >= enemies.size():
					continue
			en["scorch_acc"] = sc_acc

		# Pop lodged Bloodstones after 8s so ammo is never stuck on bosses!
		if int(en["lodged_casts"]) > 0:
			en["lodge_timer"] = float(en["lodge_timer"]) - dt
			if float(en["lodge_timer"]) <= 0.0:
				var drop_n: int = int(en["lodged_casts"])
				en["lodged_casts"] = 0
				for _d: int in range(drop_n):
					bloodstones.append({"pos": arena.clamp_inside_arena((en["pos"] as Vector2) + Vector2(randf_range(-34.0, 34.0), randf_range(-34.0, 34.0)), 18.0), "life": 12.0})

		var pos: Vector2 = en["pos"] as Vector2
		var to_p: Vector2 = player.pos - pos
		var dist: float = to_p.length()
		var dir_p: Vector2 = to_p.normalized() if dist > 1.0 else Vector2.DOWN
		if absf(dir_p.x) > 0.1:
			en["facing"] = 1.0 if dir_p.x >= 0.0 else -1.0

		var kb: Vector2 = en["kb"] as Vector2
		kb = kb.lerp(Vector2.ZERO, clampf(dt * 12.0, 0.0, 1.0))
		en["kb"] = kb

		if bool(en["is_boss"]):
			_step_boss_ai(en, dt, player, arena, dir_p, dist, spd_mult, run_state)
		else:
			_step_enemy_ai(en, dt, player, arena, dir_p, dist, spd_mult, run_state)

		# Apply knockback & clamp
		en["pos"] = arena.clamp_inside_arena((en["pos"] as Vector2) + kb * dt, float(en["r"]))

func _step_enemy_ai(en: Dictionary, dt: float, player: HadesPlayer, arena: HadesArena, dir_p: Vector2, dist: float, spd_mult: float, run_state: HadesRunState) -> void:
	var pos: Vector2 = en["pos"] as Vector2
	var ai: String = str(en["ai"])
	var spd: float = float(en["spd"]) * spd_mult
	var atk_dmg: float = float(en["dmg"]) * (0.70 if (en["curses"] as Dictionary).has("weak") else 1.0)

	# Active charge motion
	if float(en["charge_t"]) > 0.0:
		en["charge_t"] = maxf(0.0, float(en["charge_t"]) - dt)
		var cdir: Vector2 = en["charge_dir"] as Vector2
		pos = arena.clamp_inside_arena(pos + cdir * (spd * 3.1) * dt, float(en["r"]))
		en["pos"] = pos
		if pos.distance_to(player.pos) < float(en["r"]) + HadesPlayer.RADIUS + 4.0:
			_hurt_player(atk_dmg, player, run_state)
			en["charge_t"] = 0.0
		return

	# Active windup telegraph before strike
	if float(en["windup"]) > 0.0:
		en["windup"] = maxf(0.0, float(en["windup"]) - dt)
		if float(en["windup"]) <= 0.0:
			var wdir: Vector2 = en["windup_dir"] as Vector2
			if ai == "melee":
				slash_arcs.append({"pos": pos + wdir * 22.0, "ang": wdir.angle(), "arc": 1.35, "r": 62.0, "col": Color(1.0, 0.30, 0.24), "life": 0.16, "max_life": 0.16, "flip": false})
				if pos.distance_to(player.pos) < float(en["r"]) + 56.0:
					_hurt_player(atk_dmg, player, run_state)
			elif ai == "charger" or ai == "lunge":
				en["charge_dir"] = wdir
				en["charge_t"] = 0.36
				pending_sfx.append("dash")
			elif ai == "sniper":
				enemy_projs.append({"pos": pos + wdir * 18.0, "vel": wdir * 460.0, "dmg": atk_dmg, "r": 9.0, "col": Color(1.0, 0.34, 0.28), "life": 2.4})
				pending_sfx.append("arrow_volley")
			elif ai == "caster":
				for k: int in range(-1, 2):
					var sd: Vector2 = wdir.rotated(float(k) * 0.22)
					enemy_projs.append({"pos": pos + sd * 18.0, "vel": sd * 310.0, "dmg": atk_dmg, "r": 10.0, "col": Color(0.76, 0.42, 1.0), "life": 2.8})
				pending_sfx.append("magic")
			en["cd"] = randf_range(1.15, 1.85) / spd_mult
		return

	en["cd"] = maxf(0.0, float(en["cd"]) - dt)
	var pref_dist: float = 290.0 if (ai == "sniper" or ai == "caster") else (160.0 if ai == "charger" else 52.0)

	# Separation from other enemies so they don't clump on one pixel
	var sep: Vector2 = Vector2.ZERO
	for other: Dictionary in enemies:
		if int(other["uid"]) == int(en["uid"]):
			continue
		var diff: Vector2 = pos - (other["pos"] as Vector2)
		var d2: float = diff.length()
		if d2 > 0.1 and d2 < 46.0:
			sep += diff.normalized() * (46.0 - d2) * 2.2

	var move_v: Vector2 = Vector2.ZERO
	if dist > pref_dist:
		move_v = dir_p * spd
	elif (ai == "sniper" or ai == "caster") and dist < 170.0:
		move_v = -dir_p * (spd * 0.78)
	en["pos"] = arena.clamp_inside_arena(pos + (move_v + sep) * dt, float(en["r"]))

	if float(en["cd"]) <= 0.0 and dist < (460.0 if (ai == "sniper" or ai == "caster") else (280.0 if (ai == "charger" or ai == "lunge") else 84.0)):
		en["windup_max"] = 0.56 if (ai == "sniper" or ai == "charger") else 0.44
		en["windup"] = float(en["windup_max"])
		en["windup_dir"] = dir_p
		pending_sfx.append("warn")

func _step_boss_ai(en: Dictionary, dt: float, player: HadesPlayer, arena: HadesArena, dir_p: Vector2, dist: float, spd_mult: float, run_state: HadesRunState) -> void:
	var pos: Vector2 = en["pos"] as Vector2
	var p2: bool = int(en["phase"]) >= 2
	var spd: float = float(en["spd"]) * spd_mult * (1.18 if p2 else 1.0)
	var atk_dmg: float = float(en["dmg"]) * (0.72 if (en["curses"] as Dictionary).has("weak") else 1.0)

	if float(en["charge_t"]) > 0.0:
		en["charge_t"] = maxf(0.0, float(en["charge_t"]) - dt)
		var cdir: Vector2 = en["charge_dir"] as Vector2
		pos = arena.clamp_inside_arena(pos + cdir * (spd * 3.6) * dt, float(en["r"]))
		en["pos"] = pos
		if pos.distance_to(player.pos) < float(en["r"]) + HadesPlayer.RADIUS + 8.0:
			_hurt_player(atk_dmg * 1.15, player, run_state)
			en["charge_t"] = 0.0
		return

	if float(en["windup"]) > 0.0:
		en["windup"] = maxf(0.0, float(en["windup"]) - dt)
		if float(en["windup"]) <= 0.0:
			var bid: String = str(en["id"])
			var pat: int = int(en["pattern_idx"]) % 3
			var wdir: Vector2 = en["windup_dir"] as Vector2
			if bid == "lich":
				# Region 2 Boss: Blink Teleport, Twin Spiral Barrage, Summon Skeletons
				if pat == 0:
					var tp_l: Vector2 = arena.get_random_spawn_point(player.pos, 260.0)
					burst_rings.append({"pos": pos, "r": 16.0, "max_r": 76.0, "life": 0.28, "max_life": 0.28, "col": Color(0.72, 0.42, 1.0)})
					en["pos"] = tp_l
					burst_rings.append({"pos": tp_l, "r": 16.0, "max_r": 96.0, "life": 0.30, "max_life": 0.30, "col": Color(0.72, 0.42, 1.0)})
					for k_l: int in range(-2, 3):
						var ld: Vector2 = (player.pos - tp_l).normalized().rotated(float(k_l) * 0.18)
						enemy_projs.append({"pos": tp_l + ld * 28.0, "vel": ld * (350.0 if p2 else 290.0), "dmg": atk_dmg * 0.85, "r": 10.0, "col": Color(0.76, 0.44, 1.0), "life": 3.0})
					pending_sfx.append("portal")
				elif pat == 1:
					var n_s: int = 16 if p2 else 12
					for k2: int in range(n_s):
						var a2: float = wdir.angle() + float(k2) * (TAU / float(n_s))
						var od2: Vector2 = Vector2(cos(a2), sin(a2))
						enemy_projs.append({"pos": pos + od2 * 34.0, "vel": od2 * (300.0 if p2 else 250.0), "dmg": atk_dmg * 0.80, "r": 10.0, "col": Color(0.72, 0.40, 1.0), "life": 3.4})
					pending_sfx.append("magic")
				else:
					if enemies.size() < 4:
						_spawn_minion(arena.get_random_spawn_point(player.pos, 180.0), "skeleton")
						if p2 and enemies.size() < 4:
							_spawn_minion(arena.get_random_spawn_point(player.pos, 180.0), "archer")
						pending_sfx.append("dark_explode")
					else:
						telegraphs.append({"pos": player.pos, "r": 92.0, "t": 0.72, "max_t": 0.72, "dmg": atk_dmg * 1.2, "col": Color(0.74, 0.42, 1.0)})
			elif bid == "wyvern":
				# Region 4 Boss: Frost Breath Cone, Icicle Rain, Cryo Ring
				if pat == 0:
					var n_b: int = 9 if p2 else 7
					for kb: int in range(n_b):
						var off_a: float = (float(kb) - float(n_b - 1) * 0.5) * 0.14
						var bd: Vector2 = wdir.rotated(off_a)
						enemy_projs.append({"pos": pos + bd * 34.0, "vel": bd * (380.0 if p2 else 320.0), "dmg": atk_dmg * 0.82, "r": 11.0, "col": Color(0.42, 0.88, 1.0), "life": 2.6})
					pending_sfx.append("ice_shatter")
				elif pat == 1:
					en["charge_dir"] = wdir
					en["charge_t"] = 0.46
					pending_sfx.append("boss_roar")
				else:
					var ice_n: int = 5 if p2 else 4
					for si: int in range(ice_n):
						var off_i: Vector2 = Vector2.ZERO if si == 0 else Vector2(randf_range(-200.0, 200.0), randf_range(-140.0, 140.0))
						telegraphs.append({"pos": arena.clamp_inside_arena(player.pos + off_i, 64.0), "r": 80.0, "t": 0.70 + float(si) * 0.14, "max_t": 0.70 + float(si) * 0.14, "dmg": atk_dmg * 1.15, "col": Color(0.42, 0.88, 1.0)})
					pending_sfx.append("warn")
			elif bid == "ignis":
				# Region 5 Final Boss: Sweeping Dragonfire, 16-Way Solar Nova, Magma Meteor Rain!
				if pat == 0:
					var n_f: int = 11 if p2 else 8
					for kf: int in range(n_f):
						var fa: float = (float(kf) - float(n_f - 1) * 0.5) * 0.13
						var fd: Vector2 = wdir.rotated(fa)
						enemy_projs.append({"pos": pos + fd * 38.0, "vel": fd * (390.0 if p2 else 330.0), "dmg": atk_dmg * 0.90, "r": 12.0, "col": Color(1.0, 0.36, 0.14), "life": 2.8})
					pending_sfx.append("fire_meteor")
				elif pat == 1:
					var n_orb_i: int = 18 if p2 else 12
					for ki: int in range(n_orb_i):
						var ai: float = wdir.angle() + float(ki) * (TAU / float(n_orb_i))
						var odi: Vector2 = Vector2(cos(ai), sin(ai))
						enemy_projs.append({"pos": pos + odi * 38.0, "vel": odi * (340.0 if p2 else 280.0), "dmg": atk_dmg * 0.85, "r": 11.0, "col": Color(1.0, 0.56, 0.16), "life": 3.4})
					en["charge_dir"] = wdir
					en["charge_t"] = 0.38
					pending_sfx.append("boss_roar")
				else:
					var met_n: int = 6 if p2 else 4
					for sm: int in range(met_n):
						var off_m: Vector2 = Vector2.ZERO if sm == 0 else Vector2(randf_range(-210.0, 210.0), randf_range(-150.0, 150.0))
						telegraphs.append({"pos": arena.clamp_inside_arena(player.pos + off_m, 68.0), "r": 90.0 if p2 else 78.0, "t": 0.72 + float(sm) * 0.15, "max_t": 0.72 + float(sm) * 0.15, "dmg": atk_dmg * 1.25, "col": Color(1.0, 0.32, 0.14)})
					pending_sfx.append("warn")
			else:
				# Grom (Region 1) & Darklord (Region 3): Heavy Charge / Radial Shockwave / Triple Slams
				if pat == 0:
					en["charge_dir"] = wdir
					en["charge_t"] = 0.44
					pending_sfx.append("boss_roar")
				elif pat == 1:
					var n_orbs: int = 14 if p2 else 10
					var base_a: float = wdir.angle()
					for k: int in range(n_orbs):
						var a: float = base_a + float(k) * (TAU / float(n_orbs))
						var od: Vector2 = Vector2(cos(a), sin(a))
						enemy_projs.append({"pos": pos + od * 36.0, "vel": od * (330.0 if p2 else 270.0), "dmg": atk_dmg * 0.85, "r": 11.0, "col": en["col"] as Color, "life": 3.4})
					pending_sfx.append("fire_meteor")
				else:
					var slams: int = 4 if p2 else 3
					for s: int in range(slams):
						var off: Vector2 = Vector2.ZERO if s == 0 else Vector2(randf_range(-170.0, 170.0), randf_range(-130.0, 130.0))
						var tp: Vector2 = arena.clamp_inside_arena(player.pos + off, 64.0)
						telegraphs.append({"pos": tp, "r": 84.0 if p2 else 74.0, "t": 0.78 + float(s) * 0.16, "max_t": 0.78 + float(s) * 0.16, "dmg": atk_dmg * 1.2, "col": en["col"] as Color})
					pending_sfx.append("warn")
			en["pattern_idx"] = int(en["pattern_idx"]) + 1
			en["cd"] = 1.05 if p2 else 1.45
		return

	en["cd"] = maxf(0.0, float(en["cd"]) - dt)
	if dist > 150.0:
		en["pos"] = arena.clamp_inside_arena(pos + dir_p * spd * dt, float(en["r"]))
	if float(en["cd"]) <= 0.0:
		en["windup_max"] = 0.50 if p2 else 0.64
		en["windup"] = float(en["windup_max"])
		en["windup_dir"] = dir_p
		pending_sfx.append("warn")

func _spawn_minion(sp: Vector2, key: String) -> void:
	var archetypes: Dictionary = HadesData.get_enemy_archetypes()
	var arch: Dictionary = archetypes.get(key, archetypes["skeleton"]) as Dictionary
	var mhp: float = float(arch["hp"]) * 0.85
	var en: Dictionary = {
		"uid": _next_uid, "id": key, "name": str(arch["name"]),
		"is_boss": false, "is_elite": false, "pos": sp, "vel": Vector2.ZERO, "kb": Vector2.ZERO,
		"r": float(arch["r"]), "hp": mhp, "max_hp": mhp, "armor": 0.0, "max_armor": 0.0,
		"spd": float(arch["spd"]), "dmg": float(arch["dmg"]), "ai": str(arch["ai"]),
		"prefix": str(arch["prefix"]), "frames": int(arch["frames"]), "col": arch["col"] as Color,
		"facing": 1.0, "cd": 0.8, "windup": 0.0, "windup_max": 0.5, "windup_dir": Vector2.RIGHT,
		"charge_t": 0.0, "charge_dir": Vector2.RIGHT, "flash_t": 0.0, "spawn_t": 0.35,
		"lodged_casts": 0, "lodge_timer": 0.0, "curses": {}
	}
	_next_uid += 1
	enemies.append(en)
	burst_rings.append({"pos": sp, "r": 10.0, "max_r": 46.0, "life": 0.32, "max_life": 0.32, "col": Color(0.76, 0.42, 1.0)})

func _update_enemy_projectiles(dt: float, player: HadesPlayer, arena: HadesArena, run_state: HadesRunState) -> void:
	for i: int in range(enemy_projs.size() - 1, -1, -1):
		var ep: Dictionary = enemy_projs[i]
		ep["life"] = float(ep["life"]) - dt
		var pos: Vector2 = (ep["pos"] as Vector2) + (ep["vel"] as Vector2) * dt
		ep["pos"] = pos
		if arena.hits_pillar(pos, float(ep["r"]) * 0.5) or float(ep["life"]) <= 0.0:
			enemy_projs.remove_at(i)
			continue
		if pos.distance_to(player.pos) <= float(ep["r"]) + HadesPlayer.RADIUS + (16.0 if player.is_guarding() else 0.0):
			if player.is_parry_active():
				# PERFECT PARRY REFLECT!
				_trigger_perfect_parry(player, run_state)
				player_projs.append({
					"pos": pos, "vel": -(ep["vel"] as Vector2).normalized() * 880.0,
					"dmg": float(ep["dmg"]) * 2.8 * run_state.get_global_dmg_mult(),
					"crit": true, "r": float(ep["r"]) + 4.0, "col": Color(1.0, 0.94, 0.48),
					"life": 1.2, "pierce": 2, "boon": {}, "is_cast": false, "homing": false, "hit_ids": {}
				})
				enemy_projs.remove_at(i)
				continue
			if player.is_guarding():
				_spawn_sparks(pos, -(ep["vel"] as Vector2).normalized(), 6, Color(1.0, 0.90, 0.48))
				pending_sfx.append("guard_block")
				enemy_projs.remove_at(i)
				continue
			if not player.is_invulnerable():
				_hurt_player(float(ep["dmg"]), player, run_state)
				enemy_projs.remove_at(i)

func _update_telegraphs(dt: float, player: HadesPlayer, run_state: HadesRunState) -> void:
	for i: int in range(telegraphs.size() - 1, -1, -1):
		var tg: Dictionary = telegraphs[i]
		tg["t"] = float(tg["t"]) - dt
		if float(tg["t"]) <= 0.0:
			var tp: Vector2 = tg["pos"] as Vector2
			var tr: float = float(tg["r"])
			var td: float = float(tg["dmg"])
			var tc: Color = tg["col"] as Color
			telegraphs.remove_at(i)
			burst_rings.append({"pos": tp, "r": 14.0, "max_r": tr, "life": 0.30, "max_life": 0.30, "col": tc})
			pending_sfx.append("brutal")
			pending_shake = maxf(pending_shake, 6.0)
			if tp.distance_to(player.pos) <= tr + HadesPlayer.RADIUS * 0.7:
				_hurt_player(td, player, run_state)

func _trigger_perfect_parry(player: HadesPlayer, run_state: HadesRunState) -> void:
	player.invuln_t = maxf(player.invuln_t, 0.45)
	player.dash_charges = mini(player.max_dash_charges, player.dash_charges + 1)
	run_state.wrath = minf(run_state.max_wrath, run_state.wrath + 20.0)
	burst_rings.append({"pos": player.pos, "r": 18.0, "max_r": 150.0, "life": 0.28, "max_life": 0.28, "col": Color(1.0, 0.94, 0.46)})
	float_texts.append({"pos": player.pos + Vector2(0.0, -48.0), "vel": Vector2(0.0, -72.0), "txt": "저스트 패링!", "col": Color(1.0, 0.94, 0.46), "life": 0.85, "size": 20})
	pending_sfx.append("parry")
	pending_hitstop = maxf(pending_hitstop, 0.075)
	pending_shake = maxf(pending_shake, 7.5)
	# Stagger & push back nearby melee attackers
	for i: int in range(enemies.size() - 1, -1, -1):
		if i < enemies.size() and (enemies[i]["pos"] as Vector2).distance_to(player.pos) < 165.0:
			enemies[i]["windup"] = 0.0
			enemies[i]["charge_t"] = 0.0
			enemies[i]["cd"] = maxf(float(enemies[i]["cd"]), 1.15)
			var dd: Vector2 = ((enemies[i]["pos"] as Vector2) - player.pos).normalized()
			_damage_enemy(i, 36.0 * run_state.get_global_dmg_mult(), true, dd, 360.0, run_state, player)

func _hurt_player(raw_dmg: float, player: HadesPlayer, run_state: HadesRunState) -> void:
	if player.is_invulnerable():
		return
	if player.is_parry_active():
		_trigger_perfect_parry(player, run_state)
		return
	var dmg_in: float = raw_dmg
	if player.is_guarding():
		dmg_in = maxf(1.0, roundf(raw_dmg * 0.25))
		pending_sfx.append("guard_block")
		_spawn_sparks(player.pos + player.aim_dir * 20.0, -player.aim_dir, 6, Color(1.0, 0.90, 0.48))
		float_texts.append({"pos": player.pos + Vector2(0.0, -42.0), "vel": Vector2(0.0, -56.0), "txt": "가드 -" + str(int(dmg_in)), "col": Color(0.86, 0.92, 1.0), "life": 0.65, "size": 14})
	var res: Dictionary = run_state.take_damage(dmg_in)
	player.invuln_t = HadesPlayer.INVULN_ON_HIT
	player.hit_flash_t = 0.16
	pending_sfx.append("hurt")
	pending_shake = maxf(pending_shake, 8.0)
	pending_hitstop = maxf(pending_hitstop, 0.045)
	float_texts.append({
		"pos": player.pos + Vector2(0.0, -38.0),
		"vel": Vector2(0.0, -64.0),
		"txt": "-" + str(int(float(res["dmg"]))),
		"col": Color(1.0, 0.28, 0.28),
		"life": 0.78,
		"size": 19
	})
	if bool(res["revived"]):
		player_revived_flag = true
		player.invuln_t = 1.8
		enemy_projs.clear()
		burst_rings.append({"pos": player.pos, "r": 18.0, "max_r": 240.0, "life": 0.48, "max_life": 0.48, "col": Color(1.0, 0.88, 0.36)})
		pending_sfx.append("level_up")
		pending_toast = "죽음 저항 발동! 불씨가 당신을 되살립니다!"
	elif bool(res["dead"]):
		player_died_flag = true

func _update_bloodstones(dt: float, player: HadesPlayer) -> void:
	for i: int in range(bloodstones.size() - 1, -1, -1):
		var bs: Dictionary = bloodstones[i]
		bs["life"] = float(bs["life"]) - dt
		var bp: Vector2 = bs["pos"] as Vector2
		var dist: float = bp.distance_to(player.pos)
		# Crisp magnetic pull when player gets close
		if dist < 110.0:
			bp = bp.lerp(player.pos, clampf(dt * 14.0, 0.0, 1.0))
			bs["pos"] = bp
		if dist < 34.0 or float(bs["life"]) <= 0.0:
			player.cast_ammo = mini(player.max_cast_ammo, player.cast_ammo + 1)
			bloodstones.remove_at(i)
			pending_sfx.append("gem_pick")

func _update_vfx(dt: float) -> void:
	for i: int in range(slash_arcs.size() - 1, -1, -1):
		slash_arcs[i]["life"] = float(slash_arcs[i]["life"]) - dt
		if float(slash_arcs[i]["life"]) <= 0.0:
			slash_arcs.remove_at(i)
	for i: int in range(burst_rings.size() - 1, -1, -1):
		burst_rings[i]["life"] = float(burst_rings[i]["life"]) - dt
		if float(burst_rings[i]["life"]) <= 0.0:
			burst_rings.remove_at(i)
	for i: int in range(lightning_arcs.size() - 1, -1, -1):
		lightning_arcs[i]["life"] = float(lightning_arcs[i]["life"]) - dt
		if float(lightning_arcs[i]["life"]) <= 0.0:
			lightning_arcs.remove_at(i)
	for i: int in range(sparks.size() - 1, -1, -1):
		var s: Dictionary = sparks[i]
		s["life"] = float(s["life"]) - dt
		s["pos"] = (s["pos"] as Vector2) + (s["vel"] as Vector2) * dt
		s["vel"] = (s["vel"] as Vector2) * 0.90
		if float(s["life"]) <= 0.0:
			sparks.remove_at(i)
	for i: int in range(float_texts.size() - 1, -1, -1):
		var ft: Dictionary = float_texts[i]
		ft["life"] = float(ft["life"]) - dt
		ft["pos"] = (ft["pos"] as Vector2) + (ft["vel"] as Vector2) * dt
		ft["vel"] = (ft["vel"] as Vector2) * 0.92
		if float(ft["life"]) <= 0.0:
			float_texts.remove_at(i)
	for i: int in range(hit_flashes.size() - 1, -1, -1):
		hit_flashes[i]["life"] = float(hit_flashes[i]["life"]) - dt
		if float(hit_flashes[i]["life"]) <= 0.0:
			hit_flashes.remove_at(i)

# ==============================================================================
# CLEAN HADES COMBAT RENDERING
# ==============================================================================

func draw_ground_layer(canvas: CanvasItem, anim_t: float, arena: HadesArena) -> void:
	# Floor fire/hazard zones with pixel-art flame sprites & warm glow
	for z: Dictionary in floor_zones:
		var zp: Vector2 = z["pos"] as Vector2
		var zr: float = float(z["r"])
		var zc: Color = z["col"] as Color
		var a: float = clampf(float(z["life"]) * 0.5, 0.0, 0.42)
		if arena.glow_tex != null:
			canvas.draw_texture_rect(arena.glow_tex, Rect2(zp.x - zr * 1.2, zp.y - zr * 1.2, zr * 2.4, zr * 2.4), false, Color(zc.r, zc.g, zc.b, a))
		if not flame_frames.is_empty():
			var fi: int = int(floor(anim_t * 10.0 + zp.x)) % flame_frames.size()
			canvas.draw_texture_rect(flame_frames[fi], Rect2(zp.x - zr * 0.65, zp.y - zr * 0.85, zr * 1.3, zr * 1.3), false, Color(1.0, 0.92, 0.80, a * 1.8))

	# Crisp Boss/Enemy Ground Telegraphs
	for tg: Dictionary in telegraphs:
		var tp: Vector2 = tg["pos"] as Vector2
		var tr: float = float(tg["r"])
		var frac: float = 1.0 - clampf(float(tg["t"]) / maxf(0.01, float(tg["max_t"])), 0.0, 1.0)
		if arena.glow_tex != null:
			canvas.draw_texture_rect(arena.glow_tex, Rect2(tp.x - tr, tp.y - tr, tr * 2.0, tr * 2.0), false, Color(1.0, 0.16, 0.14, 0.24 + 0.18 * frac))
		canvas.draw_arc(tp, tr * frac, 0.0, TAU, 32, Color(1.0, 0.34, 0.22, 0.68), 2.5)
		canvas.draw_arc(tp, tr, 0.0, TAU, 36, Color(1.0, 0.28, 0.20, 0.88), 2.5)

	# Retrievable Bloodstone Crystals on Floor
	for bs: Dictionary in bloodstones:
		var bp: Vector2 = bs["pos"] as Vector2
		var bob: float = sin(anim_t * 6.0 + bp.x) * 3.5
		if arena.glow_tex != null:
			canvas.draw_texture_rect(arena.glow_tex, Rect2(bp.x - 28.0, bp.y - 28.0, 56.0, 56.0), false, Color(1.0, 0.20, 0.32, 0.42))
		var p: Vector2 = bp + Vector2(0.0, bob)
		canvas.draw_colored_polygon(PackedVector2Array([
			p + Vector2(0.0, -11.0), p + Vector2(8.0, 0.0), p + Vector2(0.0, 11.0), p + Vector2(-8.0, 0.0)
		]), Color(1.0, 0.24, 0.36))
		canvas.draw_colored_polygon(PackedVector2Array([
			p + Vector2(0.0, -5.0), p + Vector2(4.0, 0.0), p + Vector2(0.0, 5.0), p + Vector2(-4.0, 0.0)
		]), Color(1.0, 0.88, 0.90))

func draw_single_enemy(canvas: CanvasItem, en: Dictionary, anim_t: float, arena: HadesArena) -> void:
	var ep: Vector2 = en["pos"] as Vector2
	var er: float = float(en["r"])
	var is_boss: bool = bool(en["is_boss"])
	var spawn_t: float = float(en["spawn_t"])

	if spawn_t > 0.0:
		var sc: float = 1.0 - (spawn_t / 0.45)
		if arena.glow_tex != null:
			canvas.draw_texture_rect(arena.glow_tex, Rect2(ep.x - er * 1.8, ep.y - er * 1.8, er * 3.6, er * 3.6), false, Color(1.0, 0.28, 0.22, 0.45 * (1.0 - sc)))
		canvas.draw_arc(ep, er * (1.5 - sc * 0.5), 0.0, TAU, 24, Color(1.0, 0.34, 0.26, 0.85), 2.5)
		return

	# Soft Ground Contact Shadow + Elite Subtle Rim Glow
	if arena.shadow_tex != null:
		var sw: float = er * 3.2
		var sh: float = er * 1.4
		canvas.draw_texture_rect(arena.shadow_tex, Rect2(ep.x - sw * 0.5, ep.y - sh * 0.12, sw, sh), false)
	if bool(en["is_elite"]) and not is_boss and arena.glow_tex != null:
		canvas.draw_texture_rect(arena.glow_tex, Rect2(ep.x - er * 2.1, ep.y - er * 2.1, er * 4.2, er * 4.2), false, Color(1.0, 0.80, 0.26, 0.24))

	if float(en["windup"]) > 0.0:
		var wdir: Vector2 = en["windup_dir"] as Vector2
		var wfrac: float = 1.0 - clampf(float(en["windup"]) / maxf(0.01, float(en["windup_max"])), 0.0, 1.0)
		var line_len: float = 280.0 if (str(en["ai"]) == "sniper" or is_boss) else 150.0
		canvas.draw_line(ep, ep + wdir * line_len, Color(1.0, 0.22, 0.18, 0.30 + 0.55 * wfrac), 2.5 + 2.5 * wfrac)

	var frames: Array[Texture2D] = _get_anim_frames(str(en["prefix"]), int(en["frames"]))
	var mod: Color = Color(1.9, 1.9, 1.9, 1.0) if float(en["flash_t"]) > 0.0 else (Color(0.68, 0.90, 1.15, 1.0) if (en["curses"] as Dictionary).has("chill") else Color.WHITE)
	if float(en["windup"]) > 0.0:
		mod = Color(1.22, 0.88, 0.88, 1.0)
	if float(en.get("phase_invuln", 0.0)) > 0.0:
		mod = Color(1.6, 1.35, 0.72, 1.0)
	var spr_sz: float = 152.0 if is_boss else (96.0 if bool(en["is_elite"]) else 82.0)
	if not frames.is_empty():
		var fi: int = int(floor(anim_t * 6.0 + float(int(en["uid"])))) % frames.size()
		var tex: Texture2D = frames[fi]
		canvas.draw_set_transform(ep + Vector2(0.0, -spr_sz * 0.32), 0.0, Vector2(float(en["facing"]), 1.0))
		canvas.draw_texture_rect(tex, Rect2(-spr_sz * 0.5, -spr_sz * 0.5, spr_sz, spr_sz), false, mod)
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		canvas.draw_circle(ep, er, en["col"] as Color)

	if not is_boss:
		var bw: float = 50.0 if bool(en["is_elite"]) else 42.0
		var by: float = ep.y - spr_sz * 0.70
		canvas.draw_rect(Rect2(ep.x - bw * 0.5 - 1.0, by - 1.0, bw + 2.0, 7.0), Color(0.04, 0.03, 0.06, 0.95))
		canvas.draw_rect(Rect2(ep.x - bw * 0.5, by, bw, 5.0), Color(0.18, 0.08, 0.10, 0.92))
		var hp_r: float = clampf(float(en["hp"]) / maxf(1.0, float(en["max_hp"])), 0.0, 1.0)
		canvas.draw_rect(Rect2(ep.x - bw * 0.5, by, bw * hp_r, 5.0), Color(0.94, 0.24, 0.24))
		canvas.draw_rect(Rect2(ep.x - bw * 0.5 - 1.0, by - 1.0, bw + 2.0, 7.0), Color(0.45, 0.38, 0.44, 0.75), false, 1.0)
		if float(en["armor"]) > 0.0:
			var ar_r: float = clampf(float(en["armor"]) / maxf(1.0, float(en["max_armor"])), 0.0, 1.0)
			canvas.draw_rect(Rect2(ep.x - bw * 0.5, by - 6.0, bw, 4.0), Color(0.14, 0.12, 0.06, 0.90))
			canvas.draw_rect(Rect2(ep.x - bw * 0.5, by - 6.0, bw * ar_r, 4.0), Color(1.0, 0.86, 0.24))

	var lc: int = int(en["lodged_casts"])
	for k: int in range(lc):
		var lp: Vector2 = ep + Vector2(-10.0 * float(lc - 1) + float(k) * 20.0, -spr_sz * 0.80)
		canvas.draw_colored_polygon(PackedVector2Array([
			lp + Vector2(0.0, -6.0), lp + Vector2(5.0, 0.0), lp + Vector2(0.0, 6.0), lp + Vector2(-5.0, 0.0)
		]), Color(1.0, 0.24, 0.36))

func draw_vfx_layer(canvas: CanvasItem, anim_t: float, ui_font: Font, arena: HadesArena) -> void:
	# 1) Player Projectiles & Bloodstone Casts
	for pr: Dictionary in player_projs:
		var pp: Vector2 = pr["pos"] as Vector2
		var pc: Color = pr["col"] as Color
		var r: float = float(pr["r"])
		if arena.glow_tex != null:
			canvas.draw_texture_rect(arena.glow_tex, Rect2(pp.x - r * 2.2, pp.y - r * 2.2, r * 4.4, r * 4.4), false, Color(pc.r, pc.g, pc.b, 0.35))
		if bool(pr.get("is_cast", false)):
			var d: Vector2 = (pr["vel"] as Vector2).normalized()
			var o: Vector2 = d.orthogonal()
			canvas.draw_colored_polygon(PackedVector2Array([
				pp + d * (r * 1.4), pp + o * (r * 0.7), pp - d * (r * 1.1), pp - o * (r * 0.7)
			]), pc)
			canvas.draw_circle(pp, r * 0.42, Color(1.0, 0.96, 0.92))
		elif bool(pr.get("boomerang", false)):
			# Tapered golden ribbon trail + airborne shadow + spinning pixel-art Sun Shield sprite!
			var trail_pts: Array = pr.get("trail", []) as Array
			for ti: int in range(1, trail_pts.size()):
				var u_t: float = float(ti) / float(trail_pts.size())
				var ta: Vector2 = trail_pts[ti - 1] as Vector2
				var tb: Vector2 = trail_pts[ti] as Vector2
				canvas.draw_line(ta + Vector2(0.0, -20.0), tb + Vector2(0.0, -20.0), Color(pc.r, pc.g, pc.b, u_t * 0.62), 2.0 + u_t * 10.0)
			if arena.shadow_tex != null:
				canvas.draw_texture_rect(arena.shadow_tex, Rect2(pp.x - 20.0, pp.y + 4.0, 40.0, 16.0), false)
			var air_p: Vector2 = pp + Vector2(0.0, -20.0)
			var spin_a: float = float(pr.get("spin", anim_t * 22.0))
			if shield_tex != null:
				canvas.draw_set_transform(air_p, spin_a, Vector2(1.45, 1.45))
				canvas.draw_texture_rect(shield_tex, Rect2(-16.0, -16.0, 32.0, 32.0), false)
				canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			# Crisp golden spinning rim streak
			canvas.draw_arc(air_p, r + 5.0, spin_a, spin_a + PI * 0.85, 12, Color(1.0, 0.96, 0.78, 0.85), 2.5)
		else:
			var vel_n: Vector2 = (pr["vel"] as Vector2).normalized()
			canvas.draw_line(pp - vel_n * 20.0, pp + vel_n * 8.0, Color(pc.r, pc.g, pc.b, 0.88), 3.5)
			canvas.draw_circle(pp, r * 0.55, Color(1.0, 0.98, 0.92))

	# 2) Enemy Projectiles (Soft radial glow + hot pixel core)
	for ep_o: Dictionary in enemy_projs:
		var pos: Vector2 = ep_o["pos"] as Vector2
		var r: float = float(ep_o["r"])
		var col: Color = ep_o["col"] as Color
		if arena.glow_tex != null:
			canvas.draw_texture_rect(arena.glow_tex, Rect2(pos.x - r * 2.4, pos.y - r * 2.4, r * 4.8, r * 4.8), false, Color(col.r, col.g, col.b, 0.45))
		canvas.draw_circle(pos, r * 0.82, col)
		canvas.draw_circle(pos, r * 0.40, Color(1.0, 0.96, 0.94))

	# 3) Actual Pixel-Art Sword Slash Sprites (vfx_slash_0..3.png!)
	for sa: Dictionary in slash_arcs:
		var p_frac: float = 1.0 - clampf(float(sa["life"]) / maxf(0.01, float(sa["max_life"])), 0.0, 1.0)
		var alpha: float = (1.0 - p_frac) * 0.96
		var sp: Vector2 = sa["pos"] as Vector2
		var ang: float = float(sa["ang"])
		var sr: float = float(sa["r"])
		var sc: Color = sa["col"] as Color
		var flip_y: float = -1.0 if bool(sa.get("flip", false)) else 1.0
		if not slash_frames.is_empty():
			var fi: int = clampi(int(floor(p_frac * float(slash_frames.size()))), 0, slash_frames.size() - 1)
			var stex: Texture2D = slash_frames[fi]
			var sz: float = sr * 1.95
			canvas.draw_set_transform(sp + Vector2(cos(ang), sin(ang)) * (sr * 0.25), ang, Vector2(1.0, flip_y))
			canvas.draw_texture_rect(stex, Rect2(-sz * 0.5, -sz * 0.5, sz, sz), false, Color(sc.r * 1.15, sc.g * 1.15, sc.b * 1.15, alpha))
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 4) Pixel-Art Hit Impact Flashes (vfx_hit_0..3.png!)
	if not hit_frames.is_empty():
		for hf: Dictionary in hit_flashes:
			var frac: float = 1.0 - clampf(float(hf["life"]) / maxf(0.01, float(hf["max_life"])), 0.0, 1.0)
			var fi: int = clampi(int(floor(frac * float(hit_frames.size()))), 0, hit_frames.size() - 1)
			var sz: float = float(hf["sz"]) * (0.85 + 0.30 * frac)
			var hc: Color = hf["col"] as Color
			canvas.draw_set_transform(hf["pos"] as Vector2, float(hf["rot"]), Vector2.ONE)
			canvas.draw_texture_rect(hit_frames[fi], Rect2(-sz * 0.5, -sz * 0.5, sz, sz), false, Color(hc.r, hc.g, hc.b, (1.0 - frac) * 0.92))
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 5) Clean Burst Rings
	for br: Dictionary in burst_rings:
		var frac: float = 1.0 - clampf(float(br["life"]) / maxf(0.01, float(br["max_life"])), 0.0, 1.0)
		var r_now: float = lerpf(float(br["r"]), float(br["max_r"]), frac)
		var bc: Color = br["col"] as Color
		var a: float = (1.0 - frac) * 0.82
		canvas.draw_arc(br["pos"] as Vector2, r_now, 0.0, TAU, 32, Color(bc.r, bc.g, bc.b, a), 3.0 * (1.0 - frac * 0.5))

	# 6) Chain Lightning Arcs
	for la: Dictionary in lightning_arcs:
		var a_pt: Vector2 = la["a"] as Vector2
		var b_pt: Vector2 = la["b"] as Vector2
		var mid: Vector2 = (a_pt + b_pt) * 0.5 + (b_pt - a_pt).normalized().orthogonal() * randf_range(-18.0, 18.0)
		var lc: Color = la["col"] as Color
		canvas.draw_line(a_pt, mid, lc, 3.0)
		canvas.draw_line(mid, b_pt, lc, 3.0)
		canvas.draw_line(a_pt, mid, Color(1.0, 1.0, 0.96), 1.4)
		canvas.draw_line(mid, b_pt, Color(1.0, 1.0, 0.96), 1.4)

	# 7) Pixel Sparks
	for spk: Dictionary in sparks:
		var p: Vector2 = spk["pos"] as Vector2
		var v: Vector2 = spk["vel"] as Vector2
		var sc: Color = spk["col"] as Color
		var a: float = clampf(float(spk["life"]) / maxf(0.01, float(spk["max_life"])), 0.0, 1.0)
		canvas.draw_line(p, p - v * 0.032, Color(sc.r, sc.g, sc.b, a), 2.0)

	# 8) Crisp Floating Damage Numbers
	if ui_font != null:
		for ft: Dictionary in float_texts:
			var a: float = clampf(float(ft["life"]) / 0.35, 0.0, 1.0)
			var fc: Color = ft["col"] as Color
			canvas.draw_string(ui_font, ft["pos"] as Vector2, str(ft["txt"]), HORIZONTAL_ALIGNMENT_CENTER, 90.0, int(ft["size"]), Color(fc.r, fc.g, fc.b, a))
