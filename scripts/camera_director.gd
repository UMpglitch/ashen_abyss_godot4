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

	# 1) 5개 스테이지별 고유 카메라 앵글 & 구도 프로필
	var stage_zoom: float = 1.16
	var stage_y_bias: float = -14.0
	var stage_look_w: float = 0.22
	var stage_base_tilt: float = 0.0
	var stage_bank_gain: float = 0.008
	var stage_follow_spd: float = 9.2
	match stage_idx:
		0: # ST1 황혼의 고블린 숲: 밀착 숲속 탐색 구도
			stage_zoom = 1.18
			stage_y_bias = -14.0
			stage_look_w = 0.24
			stage_base_tilt = sin(anim_clock * 0.55) * 0.004
			stage_bank_gain = 0.008
			stage_follow_spd = 9.6
		1: # ST2 안개 낀 저주받은 묘지: 긴장감 있는 고딕 근접 + 은은한 서스펜스 틸트
			stage_zoom = 1.24
			stage_y_bias = -10.0
			stage_look_w = 0.20
			stage_base_tilt = 0.011 + sin(anim_clock * 0.42) * 0.004
			stage_bank_gain = 0.010
			stage_follow_spd = 7.8
		2: # ST3 불타는 흑요석 성채: 웅장한 요새 중거리 전술 하이앵글
			stage_zoom = 1.06
			stage_y_bias = -26.0
			stage_look_w = 0.25
			stage_base_tilt = -0.007
			stage_bank_gain = 0.009
			stage_follow_spd = 8.8
		3: # ST4 설산의 얼어붙은 신전: 광활한 설원 파노라마 와이드 구도
			stage_zoom = 0.98
			stage_y_bias = -32.0
			stage_look_w = 0.30
			stage_base_tilt = sin(anim_clock * 0.72) * 0.006
			stage_bank_gain = 0.011
			stage_follow_spd = 8.4
		_: # ST5 화산 심장부 적룡의 둥지: 압도적 스케일 시네마틱 와이드 결전 구도
			stage_zoom = 0.94
			stage_y_bias = -36.0
			stage_look_w = 0.26
			stage_base_tilt = sin(anim_clock * 0.85) * 0.008
			stage_bank_gain = 0.013
			stage_follow_spd = 9.0

	# 2) 방 크기·형태(layout & type)에 따른 자동 카메라 구도 보정
	var layout_zoom_delta: float = 0.0
	var y_center_pull: float = 0.0
	var focus_center_pull: float = 0.0
	if rlay == "bridge":
		# 좁은 석교·지하 통로: 데드셀식 밀착 확대 + 세로 중앙 안정화!
		layout_zoom_delta += 0.14
		y_center_pull = 0.36
		stage_look_w += 0.06
	elif rlay == "crossroads":
		# 사방 개방 석주 교차로: 사방 시야 확보를 위해 살짝 넓게!
		layout_zoom_delta -= 0.05
		stage_look_w += 0.04

	if rtype == "well" or rtype == "camp" or rtype == "altar" or rtype == "secret" or rtype == "cartographer":
		# 휴식·화로·제단·비밀 비경: 감성적 클로즈업 + 방 중앙 오브젝트 프레이밍
		layout_zoom_delta += 0.16
		focus_center_pull = 0.24
		stage_look_w = 0.14
	elif rtype == "elite":
		# 정예 오염 회랑: 긴박한 접전 확대
		layout_zoom_delta += 0.08
		stage_bank_gain += 0.005

	var target_zoom: float = stage_zoom + layout_zoom_delta + user_zoom_offset
	var focus_pos: Vector2 = player_pos
	var look_off: Vector2 = (mouse_world_pos - player_pos).limit_length(150.0) * stage_look_w
	var target_rot: float = stage_base_tilt + clampf(player_vel.x / 260.0, -1.0, 1.0) * stage_bank_gain

	if focus_center_pull > 0.0:
		focus_pos = focus_pos.lerp(Vector2(room_w * 0.5, room_h * 0.5), focus_center_pull)
	if y_center_pull > 0.0:
		focus_pos.y = lerpf(focus_pos.y, room_h * 0.5, y_center_pull)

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
			# 보스 조우 시네마틱: 보스 쪽으로 강렬하게 줌인 + 미세 경사 -> 영웅으로 자연 회귀
			var bi_p: float = clampf(1.0 - boss_intro_timer / maxf(0.1, boss_intro_max), 0.0, 1.0)
			var pan_w: float = sin(bi_p * PI)
			focus_pos = player_pos.lerp(bpos, pan_w * 0.80)
			target_zoom = lerpf(1.18 + size_corr, 1.34 + size_corr, pan_w) + user_zoom_offset * 0.5
			look_off = Vector2.ZERO
			target_rot = (1.0 if bpos.x >= player_pos.x else -1.0) * 0.014 * pan_w
		else:
			# 실시간 전투 거리 기반 자동 줌: 근접 난타전엔 확 확대(1.26~1.30), 원거리 회피 시 넓게(0.98~1.04)!
			var dist_t: float = clampf((bdist - 210.0) / 420.0, 0.0, 1.0)
			var combat_boss_zoom: float = lerpf(1.28, 1.00, dist_t) + size_corr
			# 보스 공격 선딜·버스트·2페이즈 광폭화 중엔 긴박감 확대!
			var b_wind: float = float(boss_en.get("windup", 0.0))
			var b_burst: float = float(boss_en.get("burst_t", 0.0))
			if b_wind > 0.0 or b_burst > 0.0:
				combat_boss_zoom += 0.06
			target_zoom = combat_boss_zoom + user_zoom_offset
			# 영웅 64% + 보스 36% 듀얼 프레이밍 (두 캐릭터가 늘 황금 비율로 함께 담김!)
			var dual_w: float = lerpf(0.38, 0.28, dist_t)
			focus_pos = player_pos.lerp(bpos, dual_w)
			look_off = (mouse_world_pos - player_pos).limit_length(95.0) * 0.14
			# 보스전 역동적 미세 뱅킹 틸트
			var rel_x: float = clampf((bpos.x - player_pos.x) / 480.0, -1.0, 1.0)
			target_rot = rel_x * 0.010 + clampf(player_vel.x / 260.0, -1.0, 1.0) * 0.008
			stage_y_bias = -26.0 if is_giant_boss else -14.0
			stage_follow_spd = 8.0

	var desired_focus: Vector2 = focus_pos + look_off + Vector2(0.0, stage_y_bias)
	return {
		"focus": desired_focus,
		"zoom": clampf(target_zoom, 0.82, 1.46),
		"rot": clampf(target_rot, -0.022, 0.022),
		"follow_spd": stage_follow_spd
	}
