class_name HadesPlayer
extends RefCounted

# ==============================================================================
# 《일곱 번째 불씨》 Handcrafted Paladin Leon 360° Controller
# - Proper Animation Mapping: Idle(4) · Run(0..3) · Sword Slash(6) · Shield(7)
#   (Zero broken frames, zero running-in-place!)
# - Footstep Dust Puffs, Dash Afterimages, Squash & Stretch Combat Weight
# - 2+ Charge Invincible Dash + Dash-Strike Lunge + 3-Hit Greatsword + Shield
# ==============================================================================

const RADIUS: float = 20.0
const DASH_DURATION: float = 0.16
const DASH_SPEED: float = 1040.0
const DASH_RECHARGE: float = 0.62
const DASH_STRIKE_WINDOW: float = 0.24
const INVULN_ON_HIT: float = 0.58

var pos: Vector2 = Vector2(0.0, 220.0)
var vel: Vector2 = Vector2.ZERO
var aim_dir: Vector2 = Vector2.UP
var facing_x: float = 1.0

var hero: Dictionary = {}
var anim_frames: Array[Texture2D] = []
var anim_t: float = 0.0
var step_dust_t: float = 0.0

# Dash state
var dash_charges: int = 2
var max_dash_charges: int = 2
var dash_recharge_t: float = 0.0
var dash_timer: float = 0.0
var dash_dir: Vector2 = Vector2.RIGHT
var dash_strike_t: float = 0.0
var afterimages: Array[Dictionary] = []
var dust_puffs: Array[Dictionary] = []

# Attack / Special / Cast state
var atk_cd: float = 0.0
var combo_step: int = 0
var combo_reset_t: float = 0.0
var spec_cd: float = 0.0
var cast_ammo: int = 3
var max_cast_ammo: int = 3
var cast_cd: float = 0.0

# Visual poses & feel
var invuln_t: float = 0.0
var hit_flash_t: float = 0.0
var wrath_active_t: float = 0.0
var wrath_tick_t: float = 0.0
var atk_anim_t: float = 0.0
var spec_anim_t: float = 0.0
var lunge_vel: Vector2 = Vector2.ZERO

func configure_hero(hero_id: String, max_dashes: int) -> void:
	hero = HadesData.get_hero(hero_id)
	max_dash_charges = max_dashes
	dash_charges = max_dash_charges
	dash_recharge_t = 0.0
	cast_ammo = max_cast_ammo
	_load_hero_frames(str(hero["anim_prefix"]))

func _load_hero_frames(prefix: String) -> void:
	anim_frames.clear()
	for i: int in range(8):
		var p: String = "res://assets/art/anim/%s_%d.png" % [prefix, i]
		if ResourceLoader.exists(p):
			var r: Resource = load(p)
			if r is Texture2D:
				anim_frames.append(r as Texture2D)

func reset_for_chamber(spawn_pos: Vector2, max_dashes: int) -> void:
	pos = spawn_pos
	vel = Vector2.ZERO
	lunge_vel = Vector2.ZERO
	max_dash_charges = max_dashes
	dash_charges = max_dash_charges
	dash_recharge_t = 0.0
	dash_timer = 0.0
	dash_strike_t = 0.0
	cast_ammo = max_cast_ammo
	atk_cd = 0.0
	spec_cd = 0.0
	cast_cd = 0.0
	combo_step = 0
	invuln_t = 0.40
	wrath_active_t = 0.0
	atk_anim_t = 0.0
	spec_anim_t = 0.0
	afterimages.clear()
	dust_puffs.clear()

func is_dashing() -> bool:
	return dash_timer > 0.0

func is_invulnerable() -> bool:
	return dash_timer > 0.0 or invuln_t > 0.0 or wrath_active_t > 0.0

func _spawn_dust(origin: Vector2, count: int, col: Color = Color(0.62, 0.58, 0.56, 0.55)) -> void:
	for _i: int in range(count):
		dust_puffs.append({
			"pos": origin + Vector2(randf_range(-8.0, 8.0), randf_range(-4.0, 6.0)),
			"vel": Vector2(randf_range(-28.0, 28.0), randf_range(-22.0, -6.0)),
			"r": randf_range(4.0, 8.0),
			"life": randf_range(0.22, 0.36),
			"max_life": 0.36,
			"col": col
		})

func try_dash(move_input: Vector2, run_state: HadesRunState) -> Dictionary:
	if dash_charges <= 0 or dash_timer > 0.0:
		return {"dashed": false}
	dash_charges -= 1
	dash_timer = DASH_DURATION
	dash_strike_t = DASH_DURATION + DASH_STRIKE_WINDOW
	dash_dir = move_input.normalized() if move_input.length() > 0.1 else aim_dir
	if absf(dash_dir.x) > 0.1:
		facing_x = 1.0 if dash_dir.x >= 0.0 else -1.0
	_spawn_dust(pos + Vector2(0.0, 6.0), 5, Color(0.75, 0.72, 0.68, 0.65))
	var dash_boon: Dictionary = run_state.get_slot_boon("dash")
	return {
		"dashed": true,
		"from": pos,
		"dir": dash_dir,
		"dash_boon": dash_boon
	}

func try_attack(run_state: HadesRunState) -> Dictionary:
	if atk_cd > 0.0:
		return {"fired": false}
	var is_dash_strike: bool = dash_strike_t > 0.0
	var spd_bonus: float = 1.0 + run_state.get_boon_value("astra_passive") / 100.0
	var base_cd: float = float(hero["atk_cd"]) / spd_bonus
	if is_dash_strike:
		dash_strike_t = 0.0
		atk_cd = base_cd * 0.82
		combo_step = 1
	else:
		combo_step = (combo_step % 3) + 1
		atk_cd = base_cd * (1.24 if combo_step == 3 else 1.0)
	combo_reset_t = 0.72
	atk_anim_t = 0.22

	var dmg_mult: float = run_state.get_global_dmg_mult()
	var atk_boon: Dictionary = run_state.get_slot_boon("attack")
	if not atk_boon.is_empty() and str(atk_boon["unit"]) == "%":
		dmg_mult += float(atk_boon["val"]) / 100.0
	if is_dash_strike:
		dmg_mult += 0.30
		if run_state.has_boon("umbra_dash"):
			dmg_mult += run_state.get_boon_value("umbra_dash") / 100.0
	if combo_step == 3:
		dmg_mult *= 1.38

	var dmg: float = float(hero["atk_dmg"]) * dmg_mult
	var crit_chance: float = 0.08
	if run_state.has_boon("umbra_attack"):
		crit_chance += 0.18
	if is_dash_strike:
		crit_chance += 0.10

	if not bool(hero["ranged_basic"]):
		lunge_vel = aim_dir * (380.0 if is_dash_strike else (260.0 if combo_step == 3 else 165.0))
		_spawn_dust(pos + Vector2(0.0, 8.0), 3)

	return {
		"fired": true,
		"is_dash_strike": is_dash_strike,
		"combo_step": combo_step,
		"dmg": dmg,
		"crit_chance": crit_chance,
		"dir": aim_dir,
		"range": float(hero["atk_range"]) * (1.18 if is_dash_strike else (1.14 if combo_step == 3 else 1.0)),
		"arc": float(hero["atk_arc"]) * (1.16 if is_dash_strike else 1.0),
		"ranged": bool(hero["ranged_basic"]),
		"boon": atk_boon
	}

func try_special(run_state: HadesRunState, mouse_world: Vector2) -> Dictionary:
	if spec_cd > 0.0:
		return {"fired": false}
	spec_cd = float(hero["spec_cd"])
	spec_anim_t = 0.28

	var dmg_mult: float = run_state.get_global_dmg_mult()
	var sp_boon: Dictionary = run_state.get_slot_boon("special")
	if not sp_boon.is_empty() and str(sp_boon["unit"]) == "%":
		dmg_mult += float(sp_boon["val"]) / 100.0
	var dmg: float = float(hero["spec_dmg"]) * dmg_mult
	var crit_chance: float = 0.12
	if run_state.has_boon("umbra_special"):
		crit_chance += 0.25

	return {
		"fired": true,
		"kind": str(hero["spec_kind"]),
		"dmg": dmg,
		"crit_chance": crit_chance,
		"dir": aim_dir,
		"target_pos": mouse_world,
		"boon": sp_boon
	}

func try_cast(run_state: HadesRunState) -> Dictionary:
	if cast_cd > 0.0 or cast_ammo <= 0:
		return {"fired": false}
	cast_ammo -= 1
	cast_cd = 0.24
	spec_anim_t = 0.18

	var cast_boon: Dictionary = run_state.get_slot_boon("cast")
	var dmg: float = 42.0
	if not cast_boon.is_empty():
		dmg = float(cast_boon["val"])
	dmg *= run_state.get_global_dmg_mult()

	return {
		"fired": true,
		"dmg": dmg,
		"dir": aim_dir,
		"boon": cast_boon
	}

func try_wrath(run_state: HadesRunState) -> Dictionary:
	if run_state.wrath < 50.0 or wrath_active_t > 0.0:
		return {"fired": false}
	var greater: bool = run_state.wrath >= 99.0
	run_state.wrath = 0.0
	wrath_active_t = 3.0 if greater else 1.7
	wrath_tick_t = 0.0
	spec_anim_t = 0.35
	var pat_id: String = "ignis"
	if not run_state.boons.is_empty():
		pat_id = str(run_state.boons[0]["patron"])
	return {
		"fired": true,
		"greater": greater,
		"patron_id": pat_id
	}

func update(dt: float, move_input: Vector2, mouse_world: Vector2, arena: HadesArena, run_state: HadesRunState) -> void:
	anim_t += dt
	if atk_cd > 0.0:
		atk_cd = maxf(0.0, atk_cd - dt)
	if spec_cd > 0.0:
		spec_cd = maxf(0.0, spec_cd - dt)
	if cast_cd > 0.0:
		cast_cd = maxf(0.0, cast_cd - dt)
	if dash_strike_t > 0.0:
		dash_strike_t = maxf(0.0, dash_strike_t - dt)
	if invuln_t > 0.0:
		invuln_t = maxf(0.0, invuln_t - dt)
	if hit_flash_t > 0.0:
		hit_flash_t = maxf(0.0, hit_flash_t - dt)
	if atk_anim_t > 0.0:
		atk_anim_t = maxf(0.0, atk_anim_t - dt)
	if spec_anim_t > 0.0:
		spec_anim_t = maxf(0.0, spec_anim_t - dt)
	if wrath_active_t > 0.0:
		wrath_active_t = maxf(0.0, wrath_active_t - dt)
	if combo_reset_t > 0.0:
		combo_reset_t = maxf(0.0, combo_reset_t - dt)
		if combo_reset_t <= 0.0:
			combo_step = 0

	if dash_charges < max_dash_charges:
		dash_recharge_t += dt
		if dash_recharge_t >= DASH_RECHARGE:
			dash_recharge_t = 0.0
			dash_charges += 1

	var to_mouse: Vector2 = mouse_world - pos
	if to_mouse.length() > 4.0:
		aim_dir = to_mouse.normalized()
		if absf(aim_dir.x) > 0.08:
			facing_x = 1.0 if aim_dir.x >= 0.0 else -1.0

	if dash_timer > 0.0:
		dash_timer = maxf(0.0, dash_timer - dt)
		vel = dash_dir * DASH_SPEED
		var dash_col: Color = hero.get("col", Color(1.0, 0.84, 0.42)) as Color
		var db: Dictionary = run_state.get_slot_boon("dash")
		if not db.is_empty():
			var pats: Dictionary = HadesData.get_patrons()
			if pats.has(str(db["patron"])):
				dash_col = (pats[str(db["patron"])] as Dictionary)["col"] as Color
		afterimages.append({"pos": pos, "facing": facing_x, "life": 0.16, "col": dash_col, "frame": 2})
	else:
		var spd: float = float(hero.get("speed", 315.0))
		if wrath_active_t > 0.0:
			spd *= 1.25
		var target_vel: Vector2 = move_input.normalized() * spd if move_input.length() > 0.05 else Vector2.ZERO
		vel = vel.lerp(target_vel, clampf(dt * 18.0, 0.0, 1.0)) + lunge_vel
		lunge_vel = lunge_vel.lerp(Vector2.ZERO, clampf(dt * 14.0, 0.0, 1.0))
		if move_input.length() > 0.15:
			step_dust_t += dt
			if step_dust_t >= 0.22:
				step_dust_t = 0.0
				_spawn_dust(pos + Vector2(0.0, 8.0), 2)

	pos = arena.clamp_inside_arena(pos + vel * dt, RADIUS)

	for i: int in range(afterimages.size() - 1, -1, -1):
		afterimages[i]["life"] = float(afterimages[i]["life"]) - dt
		if float(afterimages[i]["life"]) <= 0.0:
			afterimages.remove_at(i)

	for j: int in range(dust_puffs.size() - 1, -1, -1):
		var d: Dictionary = dust_puffs[j]
		d["life"] = float(d["life"]) - dt
		d["pos"] = (d["pos"] as Vector2) + (d["vel"] as Vector2) * dt
		if float(d["life"]) <= 0.0:
			dust_puffs.remove_at(j)

func draw_player(canvas: CanvasItem, run_state: HadesRunState, arena: HadesArena) -> void:
	# 1) Grounded Dust Puffs
	for dp: Dictionary in dust_puffs:
		var p: Vector2 = dp["pos"] as Vector2
		var a: float = clampf(float(dp["life"]) / maxf(0.01, float(dp["max_life"])), 0.0, 1.0) * 0.55
		var dc: Color = dp["col"] as Color
		var sz: float = float(dp["r"]) * (1.2 - a * 0.4)
		canvas.draw_rect(Rect2(p.x - sz * 0.5, p.y - sz * 0.5, sz, sz), Color(dc.r, dc.g, dc.b, a))

	# 2) Dash Ghost Afterimages
	for af: Dictionary in afterimages:
		var ap: Vector2 = af["pos"] as Vector2
		var al: float = clampf(float(af["life"]) / 0.16, 0.0, 1.0) * 0.52
		var ac: Color = af["col"] as Color
		var fi: int = mini(int(af.get("frame", 2)), anim_frames.size() - 1)
		if fi >= 0:
			var tex_a: Texture2D = anim_frames[fi]
			var fx: float = float(af["facing"])
			canvas.draw_set_transform(ap + Vector2(0.0, -32.0), 0.0, Vector2(fx, 1.0))
			canvas.draw_texture_rect(tex_a, Rect2(-48.0, -48.0, 96.0, 96.0), false, Color(ac.r, ac.g, ac.b, al))
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 3) Soft Grounded Elliptical Shadow + Subtle Warm Character Light
	if arena.shadow_tex != null:
		canvas.draw_texture_rect(arena.shadow_tex, Rect2(pos.x - 30.0, pos.y - 6.0, 60.0, 26.0), false)
	if arena.glow_tex != null:
		var gl_col: Color = Color(1.0, 0.64, 0.22, 0.34) if wrath_active_t > 0.0 else Color(1.0, 0.82, 0.48, 0.14)
		var gsz: float = 176.0 if wrath_active_t > 0.0 else 124.0
		canvas.draw_texture_rect(arena.glow_tex, Rect2(pos.x - gsz * 0.5, pos.y - gsz * 0.5 - 12.0, gsz, gsz), false, gl_col)

	# 4) Solaris Deflect Dash Barrier
	if dash_timer > 0.0 and run_state.has_boon("solaris_dash") and arena.glow_tex != null:
		canvas.draw_texture_rect(arena.glow_tex, Rect2(pos.x - 68.0, pos.y - 80.0, 136.0, 136.0), false, Color(1.0, 0.94, 0.52, 0.55))

	# 5) Hero Sprite with Proper Hand-Mapped Frames (Idle=4, Run=0..3, Attack=6, Shield=7)
	var moving: bool = vel.length() > 38.0
	var fidx: int = 4
	var sx: float = facing_x
	var sy: float = 1.0
	var y_off: float = -32.0

	if not anim_frames.is_empty():
		if spec_anim_t > 0.0 and anim_frames.size() >= 8:
			fidx = 7
			sx = facing_x * 1.06
			sy = 0.96
		elif atk_anim_t > 0.0 and anim_frames.size() >= 7:
			fidx = 6
			var punch: float = atk_anim_t / 0.22
			sx = facing_x * (1.0 + 0.12 * punch)
			sy = 1.0 - 0.06 * punch
		elif moving:
			fidx = int(floor(anim_t * 10.5)) % mini(4, anim_frames.size())
			y_off -= absf(sin(anim_t * 10.5)) * 2.5
		else:
			fidx = 4 if anim_frames.size() >= 5 else 0
			# Subtle breathing squash-stretch (no running in place!)
			var breath: float = sin(anim_t * 2.8) * 0.022
			sy = 1.0 + breath
			sx = facing_x * (1.0 - breath * 0.6)

		var tex: Texture2D = anim_frames[clampi(fidx, 0, anim_frames.size() - 1)]
		var mod: Color = Color(1.85, 1.85, 1.85, 1.0) if hit_flash_t > 0.0 else (Color(1.2, 1.2, 1.3, 0.72) if dash_timer > 0.0 else Color.WHITE)
		canvas.draw_set_transform(pos + Vector2(0.0, y_off), 0.0, Vector2(sx, sy))
		canvas.draw_texture_rect(tex, Rect2(-48.0, -48.0, 96.0, 96.0), false, mod)
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
