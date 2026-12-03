class_name GhostBossSystem
extends RefCounted

# 《데몬즈 소울》 '황금 옷 노인' 오마주 — 매 판 달라지는 인간형 영웅 보스 & 역할 역전 도전자 생성기
# 추후 Steam 비동기 멀티(user://ghost_snapshots/*.json) 드롭인 자동 연동 구조 포함!

const GHOST_DIR: String = "user://ghost_snapshots/"

const HERO_IDS: Array[String] = [
	"paladin", "berserker", "cleric", "elf", "mage", "necromancer", "druid"
]

const HERO_TITLES: Dictionary = {
	"paladin": "성기사 레온",
	"berserker": "드워프 광전사 토린",
	"cleric": "전투 성직자 세라",
	"elf": "엘프 궁수 카일",
	"mage": "대마법사 리아",
	"necromancer": "네크로맨서 릴리스",
	"druid": "대드루이드 노아"
}

const CALLSIGNS_NOVICE: Array[String] = [
	"방랑초보_01", "길을잃은기사", "첫트라이용사", "성화새내기", "떨리는검객", "물약없음"
]

const CALLSIGNS_VETERAN: Array[String] = [
	"여명의파수꾼", "잿빛칼날_K", "심연추적자", "검은성배기사", "백은의사냥꾼", "별빛순례자"
]

const CALLSIGNS_GRANDMASTER: Array[String] = [
	"노히트장인", "황금면사포의주인", "무명패링귀신", "심연의고인물", "일곱번째망령", "태양없는왕"
]

static func _load_external_ghost_profiles() -> Array[Dictionary]:
	# Steam 출시 단계에서 실제 유저 클리어 스냅샷(JSON)을 넣으면 자동으로 고스트 보스 풀에 합류!
	var out: Array[Dictionary] = []
	if not DirAccess.dir_exists_absolute(GHOST_DIR):
		return out
	var dir: DirAccess = DirAccess.open(GHOST_DIR)
	if dir == null:
		return out
	dir.list_dir_begin()
	var fname: String = dir.get_next()
	while fname != "":
		if not dir.current_is_dir() and fname.ends_with(".json"):
			var f: FileAccess = FileAccess.open(GHOST_DIR + fname, FileAccess.READ)
			if f != null:
				var parsed: Variant = JSON.parse_string(f.get_as_text())
				if parsed is Dictionary:
					out.append(parsed as Dictionary)
		fname = dir.get_next()
	dir.list_dir_end()
	return out

static func export_player_ghost_snapshot(player_name: String, hero_id: String, level: int, atk: float, max_hp: float, tier_hint: String = "veteran") -> void:
	# 클리어 시 현재 영웅 빌드를 비동기 고스트 스냅샷으로 저장 (추후 Steam Cloud 연동 기반)
	DirAccess.make_dir_recursive_absolute(GHOST_DIR)
	var snap: Dictionary = {
		"callsign": player_name,
		"hero_id": hero_id,
		"level": level,
		"atk_bonus": maxf(0.0, atk - 25.0),
		"hp_bonus": maxf(0.0, max_hp - 165.0),
		"tier": tier_hint
	}
	var f: FileAccess = FileAccess.open(GHOST_DIR + "latest_clear.json", FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(snap, "\t"))

static func generate_veil_boss_profile(stage_idx: int, fallen_corpses: Array[Dictionary], force_tier: String = "") -> Dictionary:
	# 1) 외부 스냅샷이 있으면 30% 확률로 실제 스냅샷 유저 고스트 소환
	var ext_list: Array[Dictionary] = _load_external_ghost_profiles()
	if force_tier == "" and not ext_list.is_empty() and randf() < 0.30:
		var ext: Dictionary = ext_list[randi() % ext_list.size()]
		var ehid: String = str(ext.get("hero_id", "paladin"))
		if not HERO_TITLES.has(ehid):
			ehid = "paladin"
		var etier: String = str(ext.get("tier", "veteran"))
		return _build_profile(ehid, etier, str(ext.get("callsign", "미지의 계승자")), stage_idx, true, false, int(ext.get("level", 5)))

	# 2) 직전 원정에서 전사한 플레이어 본인의 영웅 유해가 있으면 38% 확률로 '타락한 내 분신' 출현!
	if force_tier == "" and not fallen_corpses.is_empty() and randf() < 0.38:
		var c: Dictionary = fallen_corpses[fallen_corpses.size() - 1]
		var cname: String = str(c.get("hero_name", "성기사 레온"))
		var matched_id: String = "paladin"
		for hk_v: Variant in HERO_TITLES.keys():
			var hk: String = str(hk_v)
			if str(HERO_TITLES[hk]) == cname:
				matched_id = hk
				break
		var clv: int = maxi(1, int(c.get("level", 3)))
		var ctier: String = "grandmaster" if clv >= 6 else "veteran"
		return _build_profile(matched_id, ctier, "타락한 나의 유해 (%s Lv.%d)" % [cname, clv], stage_idx, false, true, clv)

	# 3) 기본: 7인 영웅 중 랜덤 선택 + 초심자(32%) / 숙련자(42%) / 심연의 고인물(26%) 성향 롤!
	var hid: String = HERO_IDS[randi() % HERO_IDS.size()]
	var tier: String = force_tier
	if tier == "":
		var roll: float = randf()
		if roll < 0.30:
			tier = "novice"
		elif roll < 0.72:
			tier = "veteran"
		else:
			tier = "grandmaster"
	var callsign: String = ""
	if tier == "novice":
		callsign = CALLSIGNS_NOVICE[randi() % CALLSIGNS_NOVICE.size()]
	elif tier == "veteran":
		callsign = CALLSIGNS_VETERAN[randi() % CALLSIGNS_VETERAN.size()]
	else:
		callsign = CALLSIGNS_GRANDMASTER[randi() % CALLSIGNS_GRANDMASTER.size()]
	return _build_profile(hid, tier, callsign, stage_idx, false, false, 2 + stage_idx * 2)

static func _build_profile(hid: String, tier: String, callsign: String, stage_idx: int, is_snapshot: bool, is_self_ghost: bool, lv: int) -> Dictionary:
	var h_title: String = str(HERO_TITLES.get(hid, "성기사 레온"))
	var is_ranged: bool = (hid == "elf" or hid == "mage" or hid == "necromancer" or hid == "druid")
	var tier_label: String = "초심자"
	var tier_col: Color = Color(0.46, 0.94, 0.62)
	var hp_mult: float = 0.82
	var atk_mult: float = 0.85
	var spd_val: float = 112.0
	var dodge_chance: float = 0.08
	var parry_chance: float = 0.0
	var flasks: int = 0
	var wait_kneel: bool = false
	var intro_hint: String = "안개 문 앞에서 성급하게 달려듭니다... (초심자 침입자)"

	if tier == "veteran":
		tier_label = "숙련 원정대"
		tier_col = Color(1.0, 0.84, 0.34)
		hp_mult = 1.05
		atk_mult = 1.05
		spd_val = 136.0
		dodge_chance = 0.28
		parry_chance = 0.14
		flasks = 1
		wait_kneel = false
		intro_hint = "거리를 재며 비기와 회피를 섞어 공격합니다! (숙련 계승자)"
	elif tier == "grandmaster":
		tier_label = "심연의 고인물"
		tier_col = Color(1.0, 0.28, 0.24)
		hp_mult = 1.28
		atk_mult = 1.24
		spd_val = 156.0
		dodge_chance = 0.44
		parry_chance = 0.34
		flasks = 1
		wait_kneel = true
		intro_hint = "...방 중앙에 무릎 꿇고 미동도 없이 기다리고 있다... (⚠ 심연의 고인물!)"

	var base_hp: float = (440.0 + float(stage_idx) * 230.0) * hp_mult
	var base_atk: float = (18.0 + float(stage_idx) * 7.5) * atk_mult
	var display_name: String = "황금 면사포 [%s] · %s" % [callsign, h_title]
	if is_self_ghost:
		display_name = "황금 면사포 — %s" % callsign
		intro_hint = "과거 당신이 쓰러진 자리에서 깨어난 타락한 분신입니다!"

	return {
		"hero_id": hid,
		"hero_title": h_title,
		"callsign": callsign,
		"display_name": display_name,
		"tier": tier,
		"tier_label": tier_label,
		"tier_col": tier_col,
		"is_ranged": is_ranged,
		"is_snapshot": is_snapshot,
		"is_self_ghost": is_self_ghost,
		"level": lv,
		"hp": roundf(base_hp),
		"atk": roundf(base_atk),
		"spd": spd_val,
		"dodge_chance": dodge_chance,
		"parry_chance": parry_chance,
		"flasks": flasks,
		"wait_kneel": wait_kneel,
		"intro_hint": intro_hint
	}

static func generate_challenger_wave(defense_round: int, stage_idx: int) -> Array[Dictionary]:
	# 역할 역전 '내가 보스가 되는 잿빛 군주 소환전'에서 안개 문으로 침입하는 도전자(1~2인) 생성!
	var out: Array[Dictionary] = []
	var count: int = 2 if defense_round >= 3 else 1
	for i: int in range(count):
		var tier: String = "novice"
		if defense_round == 1:
			tier = "novice" if randf() < 0.55 else "veteran"
		elif defense_round == 2:
			tier = "veteran" if randf() < 0.65 else "grandmaster"
		else:
			tier = "grandmaster" if i == 0 else "veteran"
		var prof: Dictionary = generate_veil_boss_profile(maxi(1, stage_idx), [], tier)
		prof["wait_kneel"] = false
		prof["hp"] = roundf(float(prof["hp"]) * (0.72 if count == 2 else 0.92))
		prof["atk"] = roundf(float(prof["atk"]) * (0.82 if count == 2 else 0.95))
		prof["display_name"] = "도전자 [%s] (%s)" % [str(prof["callsign"]), str(prof["hero_title"])]
		out.append(prof)
	return out
