class_name HadesPlayer
extends RefCounted

# ==============================================================================
# 《일곱 번째 불씨》 Handcrafted Paladin Leon 360° Controller (Overhauled Feel)
# - Zero Moonwalking: faces movement direction when running, snaps cleanly to
#   mouse cursor during attacks / shield throw / bloodstone cast!
# - Crisp Acceleration & Instant Stop Friction (zero ice-skating lunge drift!)
# - Input Buffering (0.14s) for Attack, Dash, Special & Cast
# - Explosive Ease-Out Dash Curve + Instant Attack-Cancel into Dash
# - Dynamic Stride Lean, Squash/Stretch, Footstep Dust & Shield-Catch Glow
# ==============================================================================

const RADIUS: float = 20.0
const DASH_DURATION: float = 0.17
const DASH_PEAK_SPEED: float = 1280.0
const DASH_RECHARGE: float = 0.58
const DASH_STRIKE_WINDOW: float = 0.26
const INVULN_ON_HIT: float = 0.60

var pos: Vector2 = Vector2(0.0, 220.0)
var vel: Vector2 = Vector2.ZERO
var lunge_vel: Vector2 = Vector2.ZERO
var aim_dir: Vector2 = Vector2.UP
var facing_x: float = 1.0
var aim_lock_t: float = 0.0 # Locks facing toward mouse only briefly after combat actions

var hero: Dictionary = {}
var anim_frames: Array[Texture2D] = []
var anim_t: float = 0.0
var step_dust_t: float = 0.0
var lean_angle: float = 0.0

# Dash state
var dash_charges: int = 2
var max_dash_charges: int = 2
var dash_recharge_t: float = 0.0
var dash_timer: float = 0.0
var dash_dir: Vector2 = Vector2.RIGHT
var dash_strike_t: float = 0.0
var afterimages: Array[Dictionary] = []
var dust_puffs: Array[Dictionary] = []

# Attack / Special / Cast state + Input Buffers
var atk_cd: float = 0.0
var combo_step: int = 0
var combo_reset_t: float = 0.0
var spec_cd: float = 0.0
var shield_in_flight: bool = false
var shield_catch_flash: float = 0.0
var is_holding_shield: bool = false
var guard_hold_t: float = 0.0
var parry_window_t: float = 0.0
var bull_rush_t: float = 0.0
var bull_rush_dir: Vector2 = Vector2.RIGHT
var bull_rush_dmg: float = 0.0
var bull_rush_hits: Dictionary = {}
var cast_ammo: int = 3
var max_cast_ammo: int = 3
var cast_cd: float = 0.0

var buf_atk_t: float = 0.0
var buf_dash_t: float = 0.0
var buf_spec_t: float = 0.0
var buf_cast_t: float = 0.0

# Visual poses & combat feedback
var invuln_t: float = 0.0
var hit_flash_t: float = 0.0
var wrath_active_t: float = 0.0
var wrath_tick_t: float = 0.0
var atk_anim_t: float = 0.0
var atk_anim_dur: float = 0.22
var spec_anim_t: float = 0.0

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
	aim_lock_t = 0.0
	lean_angle = 0.0
	max_dash_charges = max_dashes
	dash_charges = max_dash_charges
	dash_recharge_t = 0.0
	dash_timer = 0.0
	dash_strike_t = 0.0
	cast_ammo = max_cast_ammo
	atk_cd = 0.0
	spec_cd = 0.0
	shield_in_flight = false
	shield_catch_flash = 0.0
	is_holding_shield = false
	guard_hold_t = 0.0
	parry_window_t = 0.0
	bull_rush_t = 0.0
	bull_rush_hits.clear()
	cast_cd = 0.0
	buf_atk_t = 0.0
	buf_dash_t = 0.0
	buf_spec_t = 0.0
	buf_cast_t = 0.0
	combo_step = 0
	invuln_t = 0.40
	wrath_active_t = 0.0
	atk_anim_t = 0.0
	spec_anim_t = 0.0
	afterimages.clear()
	dust_puffs.clear()

func queue_attack() -> void:
	buf_atk_t = 0.14

func queue_dash() -> void:
	buf_dash_t = 0.14

func queue_special() -> void:
	buf_spec_t = 0.16

func queue_cast() -> void:
	buf_cast_t = 0.14

func on_shield_caught() -> void:
	shield_in_flight = false
	shield_catch_flash = 0.24
	spec_cd = maxf(0.18, spec_cd - 0.35)
	_spawn_dust(pos + Vector2(0.0, 6.0), 4, Color(1.0, 0.90, 0.48, 0.72))

func start_shield_hold() -> bool:
	if shield_in_flight or bull_rush_t > 0.0:
		return false
	is_holding_shield = true
	guard_hold_t = 0.0
	parry_window_t = 0.20 # Crisp 200ms Perfect Parry window on right-click press!
	if absf(aim_dir.x) > 0.05:
		facing_x = 1.0 if aim_dir.x >= 0.0 else -1.0
	aim_lock_t = 0.24
	return true

func release_shield_hold(run_state: HadesRunState, mouse_world: Vector2) -> Dictionary:
	# Short tap (<0.22s) -> Ricochet Sun Shield Throw; Hold (>=0.22s) -> Charged Bull-Rush Bash!
	if not is_holding_shield:
		return {"kind": "none"}
	var held: float = guard_hold_t
	is_holding_shield = false
	guard_hold_t = 0.0
	parry_window_t = 0.0
	if held < 0.22:
		var ev: Dictionary = try_special(run_state, mouse_world)
		if bool(ev.get("fired", false)):
			return {"kind": "throw", "ev": ev}
		queue_special()
		return {"kind": "none"}
	# Charged Bull-Rush Shield Slam!
	var charge_ratio: float = clampf((held - 0.22) / 0.58, 0.25, 1.0)
	bull_rush_dir = aim_dir
	bull_rush_t = 0.20 + 0.10 * charge_ratio
	bull_rush_hits.clear()
	var dmg_m: float = run_state.get_global_dmg_mult()
	var sp_boon: Dictionary = run_state.get_slot_boon("special")
	if not sp_boon.is_empty() and str(sp_boon["unit"]) == "%":
		dmg_m += float(sp_boon["val"]) / 100.0
	bull_rush_dmg = (42.0 + 48.0 * charge_ratio) * dmg_m
	spec_cd = 0.65
	spec_anim_t = bull_rush_t + 0.08
	if absf(bull_rush_dir.x) > 0.05:
		facing_x = 1.0 if bull_rush_dir.x >= 0.0 else -1.0
	aim_lock_t = 0.34
	_spawn_dust(pos + Vector2(0.0, 8.0), 8, Color(1.0, 0.88, 0.44, 0.72))
	return {"kind": "bull_rush", "dir": bull_rush_dir, "charge": charge_ratio, "boon": sp_boon}

func is_guarding() -> bool:
	return is_holding_shield and guard_hold_t >= 0.04 and not shield_in_flight

func is_parry_active() -> bool:
	return is_holding_shield and parry_window_t > 0.0 and not shield_in_flight

func is_dashing() -> bool:
	return dash_timer > 0.0

func is_invulnerable() -> bool:
	return dash_timer > 0.0 or bull_rush_t > 0.0 or invuln_t > 0.0 or wrath_active_t > 0.0

func _spawn_dust(origin: Vector2, count: int, col: Color = Color(0.62, 0.58, 0.56, 0.55)) -> void:
	for _i: int in range(count):
		dust_puffs.append({
			"pos": origin + Vector2(randf_range(-8.0, 8.0), randf_range(-4.0, 6.0)),
			"vel": Vector2(randf_range(-34.0, 34.0), randf_range(-24.0, -6.0)),
			"r": randf_range(4.0, 8.0),
			"life": randf_range(0.20, 0.34),
			"max_life": 0.34,
			"col": col
		})

func try_dash(move_input: Vector2, run_state: HadesRunState) -> Dictionary:
	if dash_charges <= 0 or dash_timer > 0.0:
		return {"dashed": false}
	buf_dash_t = 0.0
	dash_charges -= 1
	dash_timer = DASH_DURATION
	dash_strike_t = DASH_DURATION + DASH_STRIKE_WINDOW
	# Dash cancels lingering attack recovery & lunge immediately (Hades responsiveness!)
	atk_cd = minf(atk_cd, 0.06)
	lunge_vel = Vector2.ZERO
	dash_dir = move_input.normalized() if move_input.length() > 0.1 else aim_dir
	if absf(dash_dir.x) > 0.1:
		facing_x = 1.0 if dash_dir.x >= 0.0 else -1.0
	aim_lock_t = 0.0
	_spawn_dust(pos + Vector2(0.0, 8.0), 6, Color(0.78, 0.76, 0.72, 0.68))
	var dash_boon: Dictionary = run_state.get_slot_boon("dash")
	return {
		"dashed": true,
		"from": pos,
		"dir": dash_dir,
		"dash_boon": dash_boon
	}

func try_attack(run_state: HadesRunState) -> Dictionary:
	if atk_cd > 0.0 or dash_timer > 0.07:
		return {"fired": false}
	buf_atk_t = 0.0
	var is_dash_strike: bool = dash_strike_t > 0.0
	var spd_bonus: float = 1.0 + run_state.get_boon_value("astra_passive") / 100.0
	var base_cd: float = float(hero["atk_cd"]) / spd_bonus
	if is_dash_strike:
		dash_strike_t = 0.0
		dash_timer = 0.0 # Snap cleanly from dash into lunge strike
		atk_cd = base_cd * 0.78
		combo_step = 1
	else:
		combo_step = (combo_step % 3) + 1
		atk_cd = base_cd * (1.28 if combo_step == 3 else 0.94)
	combo_reset_t = 0.76
	atk_anim_dur = 0.24 if combo_step == 3 else 0.18
	atk_anim_t = atk_anim_dur

	# Snap facing toward aim direction for combat strike
	if absf(aim_dir.x) > 0.05:
		facing_x = 1.0 if aim_dir.x >= 0.0 else -1.0
	aim_lock_t = 0.28

	var dmg_mult: float = run_state.get_global_dmg_mult()
	var atk_boon: Dictionary = run_state.get_slot_boon("attack")
	if not atk_boon.is_empty() and str(atk_boon["unit"]) == "%":
		dmg_mult += float(atk_boon["val"]) / 100.0
	if is_dash_strike:
		dmg_mult += 0.32
		if run_state.has_boon("umbra_dash"):
			dmg_mult += run_state.get_boon_value("umbra_dash") / 100.0
	if combo_step == 3:
		dmg_mult *= 1.45

	var dmg: float = float(hero["atk_dmg"]) * dmg_mult
	var crit_chance: float = 0.08
	if run_state.has_boon("umbra_attack"):
		crit_chance += 0.18
	if is_dash_strike:
		crit_chance += 0.12

	# Crisp controlled melee step-in (separate from vel — ZERO ice-skating accumulation!)
	if not bool(hero["ranged_basic"]):
		lunge_vel = aim_dir * (440.0 if is_dash_strike else (330.0 if combo_step == 3 else 210.0))
		_spawn_dust(pos + Vector2(0.0, 8.0), 4 if combo_step == 3 else 2)

	return {
		"fired": true,
		"is_dash_strike": is_dash_strike,
		"combo_step": combo_step,
		"dmg": dmg,
		"crit_chance": crit_chance,
		"dir": aim_dir,
		"range": float(hero["atk_range"]) * (1.22 if is_dash_strike else (1.18 if combo_step == 3 else 1.0)),
		"arc": float(hero["atk_arc"]) * (1.18 if is_dash_strike else 1.0),
		"ranged": bool(hero["ranged_basic"]),
		"boon": atk_boon
	}

func try_special(run_state: HadesRunState, mouse_world: Vector2) -> Dictionary:
	if spec_cd > 0.0 or shield_in_flight:
		return {"fired": false}
	buf_spec_t = 0.0
	spec_cd = float(hero["spec_cd"])
	spec_anim_t = 0.24
	if str(hero["spec_kind"]) == "shield_throw":
		shield_in_flight = true
	if absf(aim_dir.x) > 0.05:
		facing_x = 1.0 if aim_dir.x >= 0.0 else -1.0
	aim_lock_t = 0.30
	# Crisp forward throw recoil step
	lunge_vel = aim_dir * 160.0
	_spawn_dust(pos + Vector2(0.0, 8.0), 3, Color(1.0, 0.88, 0.52, 0.58))

	var dmg_mult: float = run_state.get_global_dmg_mult()
	var sp_boon: Dictionary = run_state.get_slot_boon("special")
	if not sp_boon.is_empty() and str(sp_boon["unit"]) == "%":
		dmg_mult += float(sp_boon["val"]) / 100.0
	var dmg: float = float(hero["spec_dmg"]) * dmg_mult
	var crit_chance: float = 0.14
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
	buf_cast_t = 0.0
	cast_ammo -= 1
	cast_cd = 0.22
	spec_anim_t = 0.16
	if absf(aim_dir.x) > 0.05:
		facing_x = 1.0 if aim_dir.x >= 0.0 else -1.0
	aim_lock_t = 0.24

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
	if buf_atk_t > 0.0:
		buf_atk_t = maxf(0.0, buf_atk_t - dt)
	if buf_dash_t > 0.0:
		buf_dash_t = maxf(0.0, buf_dash_t - dt)
	if buf_spec_t > 0.0:
		buf_spec_t = maxf(0.0, buf_spec_t - dt)
	if buf_cast_t > 0.0:
		buf_cast_t = maxf(0.0, buf_cast_t - dt)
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
	if shield_catch_flash > 0.0:
		shield_catch_flash = maxf(0.0, shield_catch_flash - dt)
	if parry_window_t > 0.0:
		parry_window_t = maxf(0.0, parry_window_t - dt)
	if is_holding_shield:
		guard_hold_t += dt
		if absf(aim_dir.x) > 0.05:
			facing_x = 1.0 if aim_dir.x >= 0.0 else -1.0
	if aim_lock_t > 0.0:
		aim_lock_t = maxf(0.0, aim_lock_t - dt)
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

	# Always track mouse cursor for aim_dir, but ONLY rotate sprite facing to mouse during combat (NO moonwalking!)
	var to_mouse: Vector2 = mouse_world - pos
	if to_mouse.length() > 4.0:
		aim_dir = to_mouse.normalized()

	var step_vel: Vector2 = Vector2.ZERO
	if bull_rush_t > 0.0:
		bull_rush_t = maxf(0.0, bull_rush_t - dt)
		vel = bull_rush_dir * 1080.0
		step_vel = vel
		afterimages.append({"pos": pos, "facing": facing_x, "life": 0.16, "col": Color(1.0, 0.86, 0.36), "frame": 7})
	elif dash_timer > 0.0:
		dash_timer = maxf(0.0, dash_timer - dt)
		# Explosive start -> crisp ease-out stop curve (feels snappy like Hades!)
		var rem: float = clampf(dash_timer / DASH_DURATION, 0.0, 1.0)
		var curve: float = 0.42 + 0.92 * rem
		vel = dash_dir * (DASH_PEAK_SPEED * curve)
		step_vel = vel
		var dash_col: Color = hero.get("col", Color(1.0, 0.84, 0.42)) as Color
		var db: Dictionary = run_state.get_slot_boon("dash")
		if not db.is_empty():
			var pats: Dictionary = HadesData.get_patrons()
			if pats.has(str(db["patron"])):
				dash_col = (pats[str(db["patron"])] as Dictionary)["col"] as Color
		afterimages.append({"pos": pos, "facing": facing_x, "life": 0.16, "col": dash_col, "frame": 2})
	else:
		var spd: float = float(hero.get("speed", 325.0))
		if is_holding_shield:
			spd *= 0.42
		if wrath_active_t > 0.0:
			spd *= 1.22
		if move_input.length() > 0.05:
			var target_vel: Vector2 = move_input.normalized() * spd
			# Crisp acceleration into run
			vel = vel.lerp(target_vel, clampf(dt * 24.0, 0.0, 1.0))
			if aim_lock_t <= 0.0 and absf(move_input.x) > 0.05:
				facing_x = 1.0 if move_input.x >= 0.0 else -1.0
			step_dust_t += dt
			if step_dust_t >= 0.19:
				step_dust_t = 0.0
				_spawn_dust(pos + Vector2(0.0, 8.0), 2)
		else:
			# Ultra-snappy stop friction (ZERO ice-skating!)
			vel = vel.lerp(Vector2.ZERO, clampf(dt * 32.0, 0.0, 1.0))
			if vel.length() < 8.0:
				vel = Vector2.ZERO
		lunge_vel = lunge_vel.lerp(Vector2.ZERO, clampf(dt * 18.0, 0.0, 1.0))
		if lunge_vel.length() < 6.0:
			lunge_vel = Vector2.ZERO
		step_vel = vel + lunge_vel

	# Subtle organic body forward lean matching horizontal velocity
	var target_lean: float = clampf(step_vel.x * 0.00018, -0.10, 0.10)
	lean_angle = lerpf(lean_angle, target_lean, clampf(dt * 16.0, 0.0, 1.0))

	pos = arena.clamp_inside_arena(pos + step_vel * dt, RADIUS)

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
		var a: float = clampf(float(dp["life"]) / maxf(0.01, float(dp["max_life"])), 0.0, 1.0) * 0.58
		var dc: Color = dp["col"] as Color
		var sz: float = float(dp["r"]) * (1.25 - a * 0.35)
		canvas.draw_rect(Rect2(p.x - sz * 0.5, p.y - sz * 0.5, sz, sz), Color(dc.r, dc.g, dc.b, a))

	# 2) Dash Ghost Afterimages
	for af: Dictionary in afterimages:
		var ap: Vector2 = af["pos"] as Vector2
		var al: float = clampf(float(af["life"]) / 0.16, 0.0, 1.0) * 0.50
		var ac: Color = af["col"] as Color
		var fi: int = mini(int(af.get("frame", 2)), anim_frames.size() - 1)
		if fi >= 0:
			var tex_a: Texture2D = anim_frames[fi]
			var fx: float = float(af["facing"])
			canvas.draw_set_transform(ap + Vector2(0.0, -32.0), lean_angle * 1.4, Vector2(fx * 1.08, 0.92))
			canvas.draw_texture_rect(tex_a, Rect2(-48.0, -48.0, 96.0, 96.0), false, Color(ac.r, ac.g, ac.b, al))
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 3) Deep Grounded Contact Shadow + Subtle Character Light
	if arena.shadow_tex != null:
		canvas.draw_texture_rect(arena.shadow_tex, Rect2(pos.x - 32.0, pos.y - 4.0, 64.0, 28.0), false)
	if arena.glow_tex != null:
		var gl_col: Color = Color(1.0, 0.64, 0.22, 0.34) if wrath_active_t > 0.0 else Color(1.0, 0.84, 0.50, 0.14)
		var gsz: float = 176.0 if wrath_active_t > 0.0 else 124.0
		canvas.draw_texture_rect(arena.glow_tex, Rect2(pos.x - gsz * 0.5, pos.y - gsz * 0.5 - 12.0, gsz, gsz), false, gl_col)

	# 4) Shield Catch Golden Ring Flash (satisfying catch feedback!)
	if shield_catch_flash > 0.0:
		var cf: float = shield_catch_flash / 0.24
		canvas.draw_arc(pos + Vector2(0.0, -24.0), 26.0 + (1.0 - cf) * 28.0, 0.0, TAU, 24, Color(1.0, 0.92, 0.46, cf * 0.90), 3.0)

	# 4b) Active Aegis Guard / Charged Bull-Rush Frontal Arc
	if is_holding_shield and not shield_in_flight:
		var ch_f: float = clampf((guard_hold_t - 0.18) / 0.55, 0.0, 1.0)
		var g_col: Color = Color(1.0, 0.96, 0.60, 0.95) if parry_window_t > 0.0 else Color(1.0, 0.82 - 0.25 * ch_f, 0.32, 0.82)
		var g_ang: float = aim_dir.angle()
		canvas.draw_arc(pos + Vector2(0.0, -24.0), 34.0 + ch_f * 8.0, g_ang - 0.85, g_ang + 0.85, 16, g_col, 4.0 + ch_f * 3.0)
		if ch_f > 0.05:
			# Subtle forward bull-rush aim guide
			canvas.draw_line(pos + aim_dir * 28.0, pos + aim_dir * (90.0 + ch_f * 130.0), Color(1.0, 0.86, 0.38, 0.35 + ch_f * 0.35), 2.5)

	# 5) Solaris Deflect Dash Barrier
	if dash_timer > 0.0 and run_state.has_boon("solaris_dash") and arena.glow_tex != null:
		canvas.draw_texture_rect(arena.glow_tex, Rect2(pos.x - 68.0, pos.y - 80.0, 136.0, 136.0), false, Color(1.0, 0.94, 0.52, 0.55))

	# 6) Hero Sprite with Expressive Motion (Lean, Squash/Stretch, True Run Cycle)
	var moving: bool = vel.length() > 42.0
	var fidx: int = 4
	var sx: float = facing_x
	var sy: float = 1.0
	var rot: float = lean_angle
	var y_off: float = -32.0

	if not anim_frames.is_empty():
		if dash_timer > 0.0:
			fidx = 2 if anim_frames.size() >= 3 else 0
			sx = facing_x * 1.14
			sy = 0.88
			rot = facing_x * 0.14
		elif bull_rush_t > 0.0 or (is_holding_shield and anim_frames.size() >= 8):
			fidx = 7
			sx = facing_x * (1.16 if bull_rush_t > 0.0 else 1.04)
			sy = 0.90 if bull_rush_t > 0.0 else 0.98
			rot = facing_x * (0.14 if bull_rush_t > 0.0 else 0.04)
		elif spec_anim_t > 0.0 and anim_frames.size() >= 8:
			fidx = 7
			var sp_p: float = spec_anim_t / 0.24
			sx = facing_x * (1.0 + 0.10 * sp_p)
			sy = 1.0 - 0.05 * sp_p
			rot = facing_x * 0.09 * sp_p
		elif atk_anim_t > 0.0 and anim_frames.size() >= 7:
			fidx = 6
			var punch: float = atk_anim_t / maxf(0.01, atk_anim_dur)
			var heavy_boost: float = 1.18 if combo_step == 3 else 1.08
			sx = facing_x * lerpf(1.0, heavy_boost, punch)
			sy = lerpf(1.0, 0.90 if combo_step == 3 else 0.95, punch)
			rot = facing_x * (0.12 if combo_step != 2 else -0.07) * punch
		elif moving:
			var run_spd: float = clampf(vel.length() / 28.0, 8.0, 13.5)
			fidx = int(floor(anim_t * run_spd)) % mini(4, anim_frames.size())
			y_off -= absf(sin(anim_t * run_spd)) * 3.5
		else:
			fidx = 4 if anim_frames.size() >= 5 else 0
			var breath: float = sin(anim_t * 2.8) * 0.020
			sy = 1.0 + breath
			sx = facing_x * (1.0 - breath * 0.5)

		var tex: Texture2D = anim_frames[clampi(fidx, 0, anim_frames.size() - 1)]
		var mod: Color = Color(1.85, 1.85, 1.85, 1.0) if hit_flash_t > 0.0 else (Color(1.35, 1.28, 0.96, 1.0) if shield_catch_flash > 0.0 else (Color(1.2, 1.2, 1.3, 0.72) if dash_timer > 0.0 else Color.WHITE))
		canvas.draw_set_transform(pos + Vector2(0.0, y_off), rot, Vector2(sx, sy))
		canvas.draw_texture_rect(tex, Rect2(-48.0, -48.0, 96.0, 96.0), false, mod)
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
