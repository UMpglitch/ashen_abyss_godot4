class_name HadesPlayer
extends RefCounted

# ==============================================================================
# 《일곱 번째 불씨》 Hades-Style 360° Player Controller
# - Snappy WASD 360° movement (zero belt-scroll Y limits, zero air juggling!)
# - 2+ Charge Invincible Dash with Ghost Afterimages & Dash-Strike Lunge
# - 3-Hit Aimed Directional Attack Combo (Mouse Cursor Aim)
# - Hero-Unique Special Attack (Right Click)
# - 3-Ammo Bloodstone / Ember Cast (Q) that lodges in enemies & drops for pickup
# - Patron Wrath Call (F)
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

# Dash state
var dash_charges: int = 2
var max_dash_charges: int = 2
var dash_recharge_t: float = 0.0
var dash_timer: float = 0.0
var dash_dir: Vector2 = Vector2.RIGHT
var dash_strike_t: float = 0.0
var afterimages: Array[Dictionary] = [] # {"pos": Vector2, "facing": float, "life": float, "col": Color}

# Attack / Special / Cast state
var atk_cd: float = 0.0
var combo_step: int = 0
var combo_reset_t: float = 0.0
var spec_cd: float = 0.0
var cast_ammo: int = 3
var max_cast_ammo: int = 3
var cast_cd: float = 0.0

# Wrath & Invulnerability
var invuln_t: float = 0.0
var hit_flash_t: float = 0.0
var wrath_active_t: float = 0.0
var wrath_tick_t: float = 0.0
var atk_anim_t: float = 0.0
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
	afterimages.clear()

func is_dashing() -> bool:
	return dash_timer > 0.0

func is_invulnerable() -> bool:
	return dash_timer > 0.0 or invuln_t > 0.0 or wrath_active_t > 0.0

func try_dash(move_input: Vector2, run_state: HadesRunState) -> Dictionary:
	# Returns {"dashed": bool, "from": Vector2, "dir": Vector2, "dash_boon": Dictionary}
	if dash_charges <= 0 or dash_timer > 0.0:
		return {"dashed": false}
	dash_charges -= 1
	dash_timer = DASH_DURATION
	dash_strike_t = DASH_DURATION + DASH_STRIKE_WINDOW
	dash_dir = move_input.normalized() if move_input.length() > 0.1 else aim_dir
	if absf(dash_dir.x) > 0.1:
		facing_x = 1.0 if dash_dir.x >= 0.0 else -1.0
	var dash_boon: Dictionary = run_state.get_slot_boon("dash")
	return {
		"dashed": true,
		"from": pos,
		"dir": dash_dir,
		"dash_boon": dash_boon
	}

func try_attack(run_state: HadesRunState) -> Dictionary:
	# Returns {"fired": bool, ...}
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
	atk_anim_t = 0.18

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

	# Crisp Hades forward micro-lunge on melee swings
	if not bool(hero["ranged_basic"]):
		lunge_vel = aim_dir * (380.0 if is_dash_strike else (260.0 if combo_step == 3 else 170.0))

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
	atk_anim_t = 0.24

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
	atk_anim_t = 0.16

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
	if wrath_active_t > 0.0:
		wrath_active_t = maxf(0.0, wrath_active_t - dt)
	if combo_reset_t > 0.0:
		combo_reset_t = maxf(0.0, combo_reset_t - dt)
		if combo_reset_t <= 0.0:
			combo_step = 0

	# Recharge Dash Charges smoothly
	if dash_charges < max_dash_charges:
		dash_recharge_t += dt
		if dash_recharge_t >= DASH_RECHARGE:
			dash_recharge_t = 0.0
			dash_charges += 1

	# Mouse cursor aim
	var to_mouse: Vector2 = mouse_world - pos
	if to_mouse.length() > 4.0:
		aim_dir = to_mouse.normalized()
		if absf(aim_dir.x) > 0.08:
			facing_x = 1.0 if aim_dir.x >= 0.0 else -1.0

	# Movement vs Dash physics
	if dash_timer > 0.0:
		dash_timer = maxf(0.0, dash_timer - dt)
		vel = dash_dir * DASH_SPEED
		var dash_col: Color = hero.get("col", Color(1.0, 0.8, 0.4)) as Color
		var db: Dictionary = run_state.get_slot_boon("dash")
		if not db.is_empty():
			var pats: Dictionary = HadesData.get_patrons()
			if pats.has(str(db["patron"])):
				dash_col = (pats[str(db["patron"])] as Dictionary)["col"] as Color
		afterimages.append({"pos": pos, "facing": facing_x, "life": 0.16, "col": dash_col})
	else:
		var spd: float = float(hero.get("speed", 315.0))
		if wrath_active_t > 0.0:
			spd *= 1.25
		var target_vel: Vector2 = move_input.normalized() * spd if move_input.length() > 0.05 else Vector2.ZERO
		vel = vel.lerp(target_vel, clampf(dt * 18.0, 0.0, 1.0)) + lunge_vel
		lunge_vel = lunge_vel.lerp(Vector2.ZERO, clampf(dt * 14.0, 0.0, 1.0))

	pos = arena.clamp_inside_arena(pos + vel * dt, RADIUS)

	# Update afterimages
	for i: int in range(afterimages.size() - 1, -1, -1):
		var af: Dictionary = afterimages[i]
		af["life"] = float(af["life"]) - dt
		if float(af["life"]) <= 0.0:
			afterimages.remove_at(i)

func draw_player(canvas: CanvasItem, run_state: HadesRunState) -> void:
	var hcol: Color = hero.get("col", Color(1.0, 0.84, 0.40)) as Color

	# 1) Crisp Dash Ghost Afterimages
	for af: Dictionary in afterimages:
		var ap: Vector2 = af["pos"] as Vector2
		var al: float = clampf(float(af["life"]) / 0.16, 0.0, 1.0) * 0.55
		var ac: Color = af["col"] as Color
		if not anim_frames.is_empty():
			var tex_a: Texture2D = anim_frames[0]
			var fx: float = float(af["facing"])
			canvas.draw_set_transform(ap + Vector2(0.0, -24.0), 0.0, Vector2(fx, 1.0))
			canvas.draw_texture_rect(tex_a, Rect2(-44.0, -48.0, 88.0, 88.0), false, Color(ac.r, ac.g, ac.b, al))
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			canvas.draw_circle(ap, RADIUS, Color(ac.r, ac.g, ac.b, al))

	# 2) Crisp Hades Ground Aim Indicator Ring & Directional Chevron
	canvas.draw_circle(pos + Vector2(0.0, 8.0), RADIUS * 1.15, Color(0.0, 0.0, 0.0, 0.46))
	canvas.draw_arc(pos + Vector2(0.0, 4.0), RADIUS + 6.0, 0.0, TAU, 28, Color(hcol.r, hcol.g, hcol.b, 0.42), 2.0)
	var tip: Vector2 = pos + aim_dir * (RADIUS + 20.0)
	var side: Vector2 = aim_dir.orthogonal() * 7.0
	var base_p: Vector2 = pos + aim_dir * (RADIUS + 9.0)
	canvas.draw_colored_polygon(PackedVector2Array([tip, base_p + side, base_p - side]), Color(hcol.r, hcol.g, hcol.b, 0.88))

	# 3) Wrath Aura
	if wrath_active_t > 0.0:
		var wr: float = 52.0 + 10.0 * sin(anim_t * 16.0)
		canvas.draw_circle(pos, wr, Color(1.0, 0.58, 0.18, 0.20))
		canvas.draw_arc(pos, wr, 0.0, TAU, 32, Color(1.0, 0.84, 0.34, 0.85), 3.0)

	# 4) Solaris Deflect Dash Halo
	if dash_timer > 0.0 and run_state.has_boon("solaris_dash"):
		canvas.draw_arc(pos, 56.0, 0.0, TAU, 28, Color(1.0, 0.94, 0.52, 0.92), 4.0)

	# 5) Hero Sprite (with clean bob & flash)
	var moving: bool = vel.length() > 35.0
	var bob: float = absf(sin(anim_t * 12.0)) * -4.0 if moving else sin(anim_t * 3.0) * 1.5
	var fidx: int = 0
	if not anim_frames.is_empty():
		if atk_anim_t > 0.0 and anim_frames.size() >= 6:
			fidx = 5
		elif moving:
			fidx = int(floor(anim_t * 10.0)) % mini(4, anim_frames.size())
		else:
			fidx = int(floor(anim_t * 3.5)) % mini(2, anim_frames.size())
		var tex: Texture2D = anim_frames[fidx]
		var mod: Color = Color(1.8, 1.8, 1.8, 1.0) if hit_flash_t > 0.0 else (Color(1.25, 1.25, 1.35, 0.72) if dash_timer > 0.0 else Color.WHITE)
		var sx: float = facing_x * (1.12 if atk_anim_t > 0.0 else 1.0)
		var sy: float = 0.94 if atk_anim_t > 0.0 else 1.0
		canvas.draw_set_transform(pos + Vector2(0.0, -24.0 + bob), 0.0, Vector2(sx, sy))
		canvas.draw_texture_rect(tex, Rect2(-44.0, -48.0, 88.0, 88.0), false, mod)
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		canvas.draw_circle(pos + Vector2(0.0, bob), RADIUS, hcol)
