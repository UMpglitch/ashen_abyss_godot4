extends RefCounted
class_name DndActionSystem

# ==============================================================================
# 《일곱 번째 불씨》 × D&D 2: Shadow over Mystara 2026 AAA 벨트스크롤 액션 물리 엔진
# - 진짜 Z축 점프(Jump) · 공중 베기 · 급강하 찍기(Plunge / Cannonball)
# - 아래+점프 슬라이딩(Slide: 하단 무적 + 적 발걸기 넘어뜨림)
# - 방향키 더블탭 질주(Dash Run) + 질주 돌진 강타(Dash Attack)
# - 위+공격 승룡 어퍼컷(Rising Launcher) + 적 공중 띄우기(Air Juggle)
# - 비상 포위 탈출 메가 크러시(Mega-Crush: D 또는 Z+X)
# ==============================================================================

const GRAVITY: float = 1620.0
const JUMP_VEL: float = 590.0
const SLIDE_DUR: float = 0.34
const SLIDE_SPEED: float = 470.0
const DOUBLE_TAP_WINDOW: float = 0.24

var z: float = 0.0
var vz: float = 0.0
var jump_count: int = 0
var is_diving: bool = false
var air_attack_cd: float = 0.0

var slide_timer: float = 0.0
var slide_cd: float = 0.0
var slide_dir: Vector2 = Vector2.RIGHT
var slide_hit_ids: Dictionary = {}

var is_dash_running: bool = false
var dash_run_dir_x: float = 0.0
var _last_tap_dir: int = 0
var _last_tap_t: float = 0.0

var mega_crush_cd: float = 0.0
var launcher_cd: float = 0.0

func reset_room() -> void:
	z = 0.0
	vz = 0.0
	jump_count = 0
	is_diving = false
	slide_timer = 0.0
	slide_hit_ids.clear()
	is_dash_running = false
	dash_run_dir_x = 0.0

func is_airborne() -> bool:
	return z > 2.0 or vz > 10.0

func is_sliding() -> bool:
	return slide_timer > 0.0

func is_invulnerable_from_dnd() -> bool:
	# 슬라이딩 초반(0.24초) 또는 점프 정점(높이 34px 이상)은 바닥 함정·하단 장판 완전 회피!
	return slide_timer > 0.10 or z >= 34.0

func register_horiz_tap(dir_x: int, now_sec: float) -> bool:
	if dir_x == 0:
		return false
	if _last_tap_dir == dir_x and (now_sec - _last_tap_t) <= DOUBLE_TAP_WINDOW:
		is_dash_running = true
		dash_run_dir_x = float(dir_x)
		_last_tap_dir = 0
		return true
	_last_tap_dir = dir_x
	_last_tap_t = now_sec
	return false

func stop_dash_run_if_needed(move_x: float) -> void:
	if is_dash_running:
		if absf(move_x) < 0.1 or signf(move_x) != signf(dash_run_dir_x):
			is_dash_running = false

func try_jump_or_slide(move_dir: Vector2, facing_sign: float) -> String:
	# ↓ + 점프(X) = D&D 2 상징 슬라이딩! (지상에서만 발동)
	if not is_airborne() and move_dir.y > 0.45 and slide_cd <= 0.0 and slide_timer <= 0.0:
		slide_timer = SLIDE_DUR
		slide_cd = 0.52
		slide_hit_ids.clear()
		var sx: float = move_dir.x if absf(move_dir.x) > 0.15 else facing_sign
		slide_dir = Vector2(signf(sx) if absf(sx) > 0.01 else facing_sign, move_dir.y * 0.22).normalized()
		is_dash_running = false
		return "slide"

	# 지상 점프 또는 2단 공중 도약(도적/엘프/마법사 포함 전 영웅 경쾌한 2단 점프 지원!)
	if not is_airborne():
		z = 1.0
		vz = JUMP_VEL
		jump_count = 1
		is_diving = false
		return "jump"
	elif jump_count < 2 and z > 12.0:
		vz = JUMP_VEL * 0.86
		jump_count = 2
		is_diving = false
		return "double_jump"
	return ""

func start_plunge_dive() -> void:
	if is_airborne() and not is_diving:
		is_diving = true
		vz = minf(vz, -640.0)

func update_player_physics(dt: float) -> Dictionary:
	# Returns {"landed": bool, "plunge_impact": bool, "slide_vel": Vector2}
	var landed: bool = false
	var plunge_impact: bool = false
	var slide_vel: Vector2 = Vector2.ZERO

	if air_attack_cd > 0.0:
		air_attack_cd = maxf(0.0, air_attack_cd - dt)
	if slide_cd > 0.0:
		slide_cd = maxf(0.0, slide_cd - dt)
	if mega_crush_cd > 0.0:
		mega_crush_cd = maxf(0.0, mega_crush_cd - dt)
	if launcher_cd > 0.0:
		launcher_cd = maxf(0.0, launcher_cd - dt)

	if slide_timer > 0.0:
		slide_timer = maxf(0.0, slide_timer - dt)
		var sp_curve: float = 0.55 + 0.65 * clampf(slide_timer / SLIDE_DUR, 0.0, 1.0)
		slide_vel = slide_dir * (SLIDE_SPEED * sp_curve)

	if z > 0.0 or vz > 0.0:
		var g_mult: float = 1.65 if is_diving else 1.0
		z += vz * dt
		vz -= GRAVITY * g_mult * dt
		if z <= 0.0:
			z = 0.0
			vz = 0.0
			jump_count = 0
			landed = true
			if is_diving:
				is_diving = false
				plunge_impact = true

	return {
		"landed": landed,
		"plunge_impact": plunge_impact,
		"slide_vel": slide_vel
	}

static func launch_enemy(en: Dictionary, launch_vz: float = 420.0, knockdown_sec: float = 0.85) -> void:
	var is_boss: bool = bool(en.get("is_boss", false))
	var mult: float = 0.35 if is_boss else 1.0
	en["z"] = maxf(float(en.get("z", 0.0)), 2.0)
	en["vz"] = maxf(float(en.get("vz", 0.0)), launch_vz * mult)
	if not is_boss:
		en["knockdown_t"] = maxf(float(en.get("knockdown_t", 0.0)), knockdown_sec)

static func update_enemy_vertical(en: Dictionary, dt: float) -> bool:
	# Returns true if enemy bounced on ground
	var bounced: bool = false
	var ez: float = float(en.get("z", 0.0))
	var evz: float = float(en.get("vz", 0.0))
	if ez > 0.0 or evz > 0.0:
		ez += evz * dt
		evz -= 1420.0 * dt
		if ez <= 0.0:
			ez = 0.0
			if evz < -220.0:
				evz = -evz * 0.28
				bounced = true
			else:
				evz = 0.0
		en["z"] = ez
		en["vz"] = evz
	var kd: float = float(en.get("knockdown_t", 0.0))
	if kd > 0.0:
		en["knockdown_t"] = maxf(0.0, kd - dt)
	return bounced
