extends RefCounted
class_name StageGimmicks

# 《일곱 번째 불씨》 스테이지별 인터랙티브 전장 기믹(ST1~ST5) + 하데스식 선술집 동료 유대 대화 모듈

static func spawn_room_gimmicks(stage_idx: int, room_type: String, room_w: float, room_h: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if room_type == "start" or room_type == "well" or room_type == "camp" or room_type == "cartographer":
		return out
	var count: int = 2 if room_type == "boss" else 3
	var pts: Array[Vector2] = [
		Vector2(room_w * 0.28, room_h * 0.30),
		Vector2(room_w * 0.72, room_h * 0.68),
		Vector2(room_w * 0.52, room_h * 0.26)
	]
	var kinds: Array[String] = ["spore_pod", "soul_brazier", "lava_vent", "icicle_drop", "ember_crystal"]
	var gkind: String = kinds[clampi(stage_idx, 0, 4)]
	for i: int in range(mini(count, pts.size())):
		out.append({
			"kind": gkind,
			"pos": pts[i] + Vector2(randf_range(-28.0, 28.0), randf_range(-22.0, 22.0)),
			"active": true,
			"cooldown": 0.0,
			"cycle_t": randf_range(0.5, 2.2),
			"flash": 0.0,
			"r": 26.0
		})
	return out

static func update_gimmicks(gimmicks: Array[Dictionary], dt: float, enemies: Array[Dictionary], player_pos: Vector2, on_burst: Callable) -> void:
	for g: Dictionary in gimmicks:
		if float(g["flash"]) > 0.0:
			g["flash"] = maxf(0.0, float(g["flash"]) - dt * 4.0)
		if not bool(g["active"]):
			g["cooldown"] = maxf(0.0, float(g["cooldown"]) - dt)
			if float(g["cooldown"]) <= 0.0 and (str(g["kind"]) == "lava_vent" or str(g["kind"]) == "icicle_drop"):
				g["active"] = true
			continue
		var gkind: String = str(g["kind"])
		var gpos: Vector2 = g["pos"] as Vector2
		if gkind == "icicle_drop" or gkind == "lava_vent":
			# 주기적 또는 적이 가까이 들어오면 자동 예고 후 폭발!
			var enemy_near: bool = false
			for en: Dictionary in enemies:
				if (en["pos"] as Vector2).distance_to(gpos) < 88.0:
					enemy_near = true
					break
			if enemy_near or float(g["cycle_t"]) < 1.2:
				g["cycle_t"] = float(g["cycle_t"]) - dt
			if float(g["cycle_t"]) <= 0.0:
				g["active"] = false
				g["cooldown"] = 6.5
				g["cycle_t"] = 2.6
				var col: Color = Color(0.45, 0.94, 1.0) if gkind == "icicle_drop" else Color(1.0, 0.42, 0.14)
				var lbl: String = "❄ 고드름 붕괴!" if gkind == "icicle_drop" else "🔥 용암 분출!"
				on_burst.call(gpos, 118.0, 58.0, col, lbl, gkind)
		# 플레이어 근접 공격이나 투사체는 외부 trigger_gimmick_near로 즉시 격발!
		var _unused_p: Vector2 = player_pos

static func try_trigger_gimmicks(gimmicks: Array[Dictionary], hit_pos: Vector2, hit_r: float, on_burst: Callable) -> bool:
	var triggered: bool = false
	for g: Dictionary in gimmicks:
		if not bool(g["active"]):
			continue
		var gpos: Vector2 = g["pos"] as Vector2
		if gpos.distance_to(hit_pos) <= hit_r + float(g["r"]):
			var gkind: String = str(g["kind"])
			g["active"] = false
			g["cooldown"] = 8.0
			g["flash"] = 1.0
			triggered = true
			match gkind:
				"spore_pod":
					on_burst.call(gpos, 138.0, 62.0, Color(0.45, 0.96, 0.36), "☠ 독포자 연쇄 파열!", gkind)
				"soul_brazier":
					on_burst.call(gpos, 152.0, 55.0, Color(1.0, 0.88, 0.36), "🕯 성화 화로 점화! 망자 경직!", gkind)
				"lava_vent":
					on_burst.call(gpos, 136.0, 72.0, Color(1.0, 0.40, 0.14), "🔥 용암 분출구 격발!", gkind)
				"icicle_drop":
					on_burst.call(gpos, 132.0, 68.0, Color(0.48, 0.94, 1.0), "❄ 서리 고드름 파쇄!", gkind)
				_:
					on_burst.call(gpos, 156.0, 82.0, Color(1.0, 0.62, 0.20), "✦ 흑요석 불씨 핵 폭발!", gkind)
	return triggered

static func draw_gimmicks(canvas: CanvasItem, gimmicks: Array[Dictionary], anim_clock: float, _font: Font, prop_texs: Dictionary = {}) -> void:
	for g: Dictionary in gimmicks:
		if not bool(g["active"]):
			continue
		var gkind: String = str(g["kind"])
		var p: Vector2 = g["pos"] as Vector2
		var pulse: float = 0.88 + 0.12 * sin(anim_clock * 4.2 + p.x * 0.03)
		var bob: float = sin(anim_clock * 3.0 + p.x * 0.04) * 1.6
		# 접지 그림자 (타원형 소프트 섀도우)
		canvas.draw_set_transform(p + Vector2(0.0, 18.0), 0.0, Vector2(1.0, 0.42))
		canvas.draw_circle(Vector2.ZERO, 22.0, Color(0.0, 0.0, 0.0, 0.48))
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		match gkind:
			"spore_pod":
				if prop_texs.has("gimmick_spore_pod"):
					var tex_sp: Texture2D = prop_texs["gimmick_spore_pod"] as Texture2D
					var tint_sp: Color = Color(0.95 + 0.14 * pulse, 1.0 + 0.14 * pulse, 0.94, 1.0)
					canvas.draw_texture_rect(tex_sp, Rect2(p.x - 28.0, p.y - 38.0 + bob * 0.4, 56.0, 56.0), false, tint_sp)
				else:
					canvas.draw_circle(p, 14.0, Color(0.24, 0.56, 0.22, 0.96))
			"soul_brazier":
				if prop_texs.has("gimmick_soul_lantern"):
					var tex_sl: Texture2D = prop_texs["gimmick_soul_lantern"] as Texture2D
					var tint_sl: Color = Color(1.08 * pulse, 1.02 * pulse, 0.88, 1.0)
					canvas.draw_texture_rect(tex_sl, Rect2(p.x - 30.0, p.y - 44.0, 60.0, 62.0), false, tint_sl)
				else:
					canvas.draw_rect(Rect2(p.x - 12.0, p.y - 10.0, 24.0, 20.0), Color(0.22, 0.20, 0.26, 0.96))
			"lava_vent":
				var warn_v: bool = float(g["cycle_t"]) < 1.1
				if prop_texs.has("gimmick_ember_urn"):
					var tex_lv: Texture2D = prop_texs["gimmick_ember_urn"] as Texture2D
					var tint_lv: Color = Color(1.32, 0.88, 0.72, 1.0) if warn_v else Color(1.04, 0.94, 0.90, 1.0)
					var shk: float = sin(anim_clock * 32.0) * 2.0 if warn_v else 0.0
					canvas.draw_texture_rect(tex_lv, Rect2(p.x - 26.0 + shk, p.y - 36.0, 52.0, 54.0), false, tint_lv)
			"icicle_drop":
				var warn_i: bool = float(g["cycle_t"]) < 1.1
				if prop_texs.has("gimmick_soul_lantern"):
					var tex_ic: Texture2D = prop_texs["gimmick_soul_lantern"] as Texture2D
					var tint_ic: Color = Color(0.84, 1.18, 1.34, 1.0) if warn_i else Color(0.76, 0.98, 1.18, 1.0)
					canvas.draw_texture_rect(tex_ic, Rect2(p.x - 28.0, p.y - 42.0 + bob * 0.6, 56.0, 58.0), false, tint_ic)
			_:
				if prop_texs.has("gimmick_ember_urn"):
					var tex_ec: Texture2D = prop_texs["gimmick_ember_urn"] as Texture2D
					canvas.draw_texture_rect(tex_ec, Rect2(p.x - 28.0, p.y - 38.0 + bob * 0.3, 56.0, 56.0), false, Color(1.12 * pulse, 0.96 * pulse, 0.86, 1.0))

static func get_companion_bond(hero_id: String, cleared_stages: int) -> Dictionary:
	var quotes: Dictionary = {
		"paladin": {
			"name": "성기사 레온", "role": "여명의 방패", "col": Color(0.45, 0.78, 1.0),
			"buff_id": "bond_def", "buff_desc": "동지애 축복: 방어력 +4 · 패링 성광 +20%",
			"lines": [
				"방패는 흔들리지 않는다. 녀석의 첫 일격을 우클릭으로 받아내면 승기가 열릴 걸세.",
				"벌써 군주들을 꺾고 있군! 내가 곁에 없더라도 내 신념이 자네 방패를 지킬 거야.",
				"적룡왕의 불길 앞에서도 물러서지 마라. 여명은 반드시 돌아온다."
			]
		},
		"berserker": {
			"name": "드워프 광전사 토린", "role": "화염 전투도끼", "col": Color(1.0, 0.44, 0.22),
			"buff_id": "bond_atk", "buff_desc": "동지애 축복: 공격력 +6 · 출혈 강타",
			"lines": [
				"크하하! 겁먹고 뒤로 빠지면 지는 거다! 정면으로 도끼를 꽂아 넣어!",
				"제법 피 냄새가 진해졌군! 오늘 밤은 승리주 한 통 비워야겠어!",
				"이그니스 녀석 비늘쯤은 내 화염 도끼와 자네 실력이면 두 동강이다!"
			]
		},
		"cleric": {
			"name": "전투 성직자 세라", "role": "성화의 수호자", "col": Color(1.0, 0.92, 0.45),
			"buff_id": "bond_hp", "buff_desc": "동지애 축복: 최대 HP +35 · 포션 회복 +15%",
			"lines": [
				"출격 전에 축복을 내려드릴게요. 다치지 말고 꼭 살아 돌아오셔야 해요.",
				"어둠이 조금씩 걷히고 있어요. 당신의 불씨가 사람들의 희망이 되고 있습니다.",
				"마지막 결전이에요. 여명의 빛이 끝까지 당신을 감싸 안을 거예요."
			]
		},
		"elf": {
			"name": "엘프 궁수 카일", "role": "바람의 감시자", "col": Color(0.42, 0.95, 0.56),
			"buff_id": "bond_crit", "buff_desc": "동지애 축복: 치명타 +8% · 이동속도 +12",
			"lines": [
				"숲의 바람이 심상치 않아. 보스가 무기를 치켜들 때가 가장 큰 빈틈이야.",
				"움직임이 훨씬 날카로워졌군. 이 속도라면 어떤 탄막도 스쳐 지나갈 수 있어.",
				"바람이 화산 정상으로 불고 있어. 마지막 화살 한 발까지 집중해."
			]
		},
		"mage": {
			"name": "대마법사 리아", "role": "5원소 마도사", "col": Color(0.40, 0.82, 1.0),
			"buff_id": "bond_cd", "buff_desc": "동지애 축복: Q 비기 쿨타임 -12%",
			"lines": [
				"원소의 흐름을 읽으면 전투가 훨씬 쉬워져. [Q] 비기와 평타를 리듬감 있게 묶어봐.",
				"봉인이 풀릴 때마다 마력이 진동해... 이제 네 힘도 고대 영웅 못지않아.",
				"화산 심장부의 마력은 상상을 초월해. 내가 남긴 원소 가호가 도움이 될 거야."
			]
		},
		"druid": {
			"name": "대드루이드 노아", "role": "자연의 변신술사", "col": Color(0.32, 0.92, 0.48),
			"buff_id": "bond_spd", "buff_desc": "동지애 축복: 이동속도 +18 · 기력 회복 +15%",
			"lines": [
				"야수의 본능을 믿어. 늑대의 속도와 곰의 무게가 모두 자네 안에 있어.",
				"숲과 대지가 자네의 발걸음에 화답하고 있네. 자연의 가호를 나눠 주지.",
				"고대 용의 숨결마저 대자연의 순환 앞에서는 한낱 불꽃일 뿐이야."
			]
		},
		"necromancer": {
			"name": "네크로맨서 릴리스", "role": "영혼의 인도자", "col": Color(0.80, 0.52, 1.0),
			"buff_id": "bond_leech", "buff_desc": "동지애 축복: 처치 시 영혼 치유 +6",
			"lines": [
				"죽은 자들의 속삭임이 들려... 첫 관문 너머에 아직 풀리지 않은 원한이 가득해.",
				"군주가 쓰러질 때마다 묶여 있던 영혼들이 자유로워지고 있어. 고마워.",
				"이그니스의 심장이 멈추면 오백 년의 저주도 끝날 거야. 끝까지 지켜볼게."
			]
		}
	}
	var entry: Dictionary = quotes.get(hero_id, quotes["paladin"]) as Dictionary
	var ls: Array = entry["lines"] as Array
	var tier: int = 0 if cleared_stages <= 0 else (1 if cleared_stages <= 3 else 2)
	return {
		"speaker": str(entry["name"]),
		"role": str(entry["role"]),
		"col": entry["col"] as Color,
		"text": str(ls[clampi(tier, 0, ls.size() - 1)]) + "\n✦ " + str(entry["buff_desc"]),
		"buff_id": str(entry["buff_id"]),
		"buff_desc": str(entry["buff_desc"])
	}
