extends RefCounted
class_name CameraDirector

# 《일곱 번째 불씨》 스테이지별 · 방 크기/형태별 · 보스전 다이내믹 시네마틱 카메라 디렉터
# (하데스 II · 할로우 나이트 · 블라스퍼머스 II · 디아블로 IV 카메라 구도 기법 적용)

static func compute_dungeon_camera_plan(
	stage_idx: int,
	room: Dictionary,
	player_pos: Vector2,
	player_vel: Vector2,
	mouse_world_pos: Vector2,
	enemies: Array[Dictionary],
	boss_intro_timer: float,
	boss_intro_max: float,
	user_zoom_offset: float,
	anim_clock: float,
	room_w: float,
	room_h: float
) -> Dictionary:
	var rtype: String = str(room.get("type", "combat"))
	var rlay: String = str(room.get("layout", "plaza"))

	# 1) 2.5D 사이드뷰 벨트스크롤 전용 시네마틱 카메라 구도 (던드2 × 드래곤즈 크라운 프레이밍!)
	# 상단 고딕 건축/절경과 하단 보행 도로를 한 화면에 웅장하게 담으며 좌우로 부드럽게 스크롤!
	var stage_zoom: float = 0.88
	var stage_y_bias: float = 0.0
	var stage_look_w: float = 0.14
	var stage_base_tilt: float = 0.0
	var stage_bank_gain: float = 0.005
	var stage_follow_spd: float = 9.0
	match stage_idx:
		0: # ST1 황혼의 고블린 숲
			stage_zoom = 0.88
			stage_follow_spd = 9.4
		1: # ST2 저주받은 고딕 대성당 묘지
			stage_zoom = 0.88
			stage_follow_spd = 8.4
		2: # ST3 불타는 흑요석 성채
			stage_zoom = 0.86
			stage_follow_spd = 8.8
		3: # ST4 설산 고룡 신전 회랑
			stage_zoom = 0.86
			stage_follow_spd = 8.6
		_: # ST5 화산 심장부 적룡의 둥지 (압도적 와이드 결전 구도)
			stage_zoom = 0.84
			stage_follow_spd = 9.0

	# 2) 방 타입별 미세 구도 보정
	var layout_zoom_delta: float = 0.0
	if rtype == "well" or rtype == "camp" or rtype == "altar" or rtype == "secret" or rtype == "cartographer":
		layout_zoom_delta += 0.06
		stage_look_w = 0.08
	elif rtype == "elite":
		layout_zoom_delta += 0.03

	var target_zoom: float = stage_zoom + layout_zoom_delta + user_zoom_offset
	# 2.5D 벨트스크롤 핵심: 수평 X는 영웅 추적, 수직 Y는 배경 절경+바닥이 모두 보이도록 565px 부근 부드럽게 안정화!
	var belt_y: float = 568.0 + clampf((player_pos.y - 825.0) * 0.22, -36.0, 42.0)
	var focus_pos: Vector2 = Vector2(player_pos.x, belt_y)
	var look_off: Vector2 = Vector2(clampf((mouse_world_pos.x - player_pos.x) * stage_look_w, -70.0, 70.0), 0.0)
	var target_rot: float = stage_base_tilt + clampf(player_vel.x / 280.0, -1.0, 1.0) * stage_bank_gain

	# 3) 보스전 다이내믹 2인 프레이밍 & 거리 반응형 확대/축소 구도!
	var boss_en: Dictionary = {}
	for en_c: Dictionary in enemies:
		if bool(en_c.get("is_boss", false)):
			boss_en = en_c
			break

	if not boss_en.is_empty():
		var bpos: Vector2 = boss_en["pos"] as Vector2
		var bdraw: float = float(boss_en.get("draw", 110.0))
		var bdist: float = player_pos.distance_to(bpos)
		var is_giant_boss: bool = (bdraw >= 140.0 or int(boss_en.get("boss_idx", 0)) >= 3)
		var size_corr: float = -0.10 if is_giant_boss else 0.0

		if boss_intro_timer > 0.0:
			# 보스 조우 시네마틱: 보스 쪽으로 2.5D 줌인 -> 영웅으로 자연 회귀
			var bi_p: float = clampf(1.0 - boss_intro_timer / maxf(0.1, boss_intro_max), 0.0, 1.0)
			var pan_w: float = sin(bi_p * PI)
			focus_pos = Vector2(lerpf(player_pos.x, bpos.x, pan_w * 0.80), belt_y - 20.0 * pan_w)
			target_zoom = lerpf(0.92, 1.06, pan_w) + user_zoom_offset * 0.5
			look_off = Vector2.ZERO
			target_rot = (1.0 if bpos.x >= player_pos.x else -1.0) * 0.010 * pan_w
		else:
			# 2.5D 벨트스크롤 보스전: 보스와 웅장한 배경(용암/성당/신전)을 함께 담는 와이드 듀얼 프레이밍!
			var dist_t: float = clampf((bdist - 210.0) / 480.0, 0.0, 1.0)
			var combat_boss_zoom: float = lerpf(0.96, 0.84, dist_t) + (size_corr * 0.4)
			var b_wind: float = float(boss_en.get("windup", 0.0))
			var b_burst: float = float(boss_en.get("burst_t", 0.0))
			if b_wind > 0.0 or b_burst > 0.0:
				combat_boss_zoom += 0.04
			target_zoom = combat_boss_zoom + user_zoom_offset
			var dual_w: float = lerpf(0.38, 0.28, dist_t)
			focus_pos = Vector2(lerpf(player_pos.x, bpos.x, dual_w), belt_y - 12.0)
			look_off = Vector2.ZERO
			var rel_x: float = clampf((bpos.x - player_pos.x) / 480.0, -1.0, 1.0)
			target_rot = rel_x * 0.008 + clampf(player_vel.x / 280.0, -1.0, 1.0) * 0.005
			stage_y_bias = 0.0
			stage_follow_spd = 8.2

	var desired_focus: Vector2 = focus_pos + look_off + Vector2(0.0, stage_y_bias)
	return {
		"focus": desired_focus,
		"zoom": clampf(target_zoom, 0.82, 1.46),
		"rot": clampf(target_rot, -0.022, 0.022),
		"follow_spd": stage_follow_spd
	}
