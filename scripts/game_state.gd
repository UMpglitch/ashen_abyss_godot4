extends Node

const SAVE_PATH: String = "user://save.json"
const SAVE_SLOT_COUNT: int = 3
const DEMO_MODE: bool = false # true 전환 시 스팀 넥스트 페스트 ST1 무료 데모 빌드 즉시 활성화!

var active_save_slot: int = 0
var boss_rush_best_sec: float = 0.0
var boss_rush_clears: int = 0
var seen_enemies: Dictionary = {} # enemy_kind -> {"name": String, "kills": int, "is_boss": bool}
var onboarding_done: Dictionary = {} # "attack", "parry", "dodge", "skill", "ember" -> bool

# heroes_sprites.png (4x2) 셀 0~6 순서와 정확히 일치하는 플레이어블 영웅 7인
# (셀 7은 선술집 NPC '정보상 섀도우'로 분리)
const HERO_ORDER: Array[String] = [
	"paladin", "berserker", "cleric", "elf",
	"mage", "druid", "necromancer"
]

const HEROES: Dictionary = {
	"paladin": {
		"name": "성기사 레온", "job": "성기사", "weapon": "성검과 방패",
		"color": "#58a6ff", "accent": "#ffd166", "style": "melee_sword",
		"hp": 180.0, "atk": 24.0, "spd": 225.0, "crit": 0.10, "def": 13.0,
		"atk_cd": 0.34, "atk_range": 98.0,
		"grow": {"hp": 22.0, "atk": 3.5, "def": 2.2, "spd": 3.0, "crit": 0.008},
		"q_name": "심판의 일격", "q_cd": 5.5,
		"desc": "스태미나 100 / 방패 돌진 · 가드·패링 · 심판의 일격"
	},
	"berserker": {
		"name": "드워프 광전사 토린", "job": "드워프 광전사", "weapon": "화염 전투도끼",
		"color": "#ef4444", "accent": "#fb923c", "style": "melee_axe",
		"hp": 170.0, "atk": 28.0, "spd": 220.0, "crit": 0.15, "def": 8.0,
		"atk_cd": 0.40, "atk_range": 108.0,
		"grow": {"hp": 24.0, "atk": 4.8, "def": 1.6, "spd": 2.5, "crit": 0.013},
		"q_name": "피의 회오리", "q_cd": 5.2,
		"desc": "분노 100+HP / 야수 도약 · 도끼 투척 · 피의 회오리(+20% 흡혈)"
	},
	"cleric": {
		"name": "전투 성직자 세라", "job": "전투 성직자", "weapon": "축복의 메이스",
		"color": "#fde047", "accent": "#ffffff", "style": "melee_mace",
		"hp": 160.0, "atk": 21.0, "spd": 225.0, "crit": 0.10, "def": 11.0,
		"atk_cd": 0.36, "atk_range": 88.0,
		"grow": {"hp": 18.0, "atk": 3.2, "def": 1.8, "spd": 4.0, "crit": 0.010},
		"q_name": "천벌의 빛기둥", "q_cd": 6.0,
		"desc": "마나 110 / 여명의 걸음 · 신성 파동 · 천벌의 빛기둥"
	},
	"elf": {
		"name": "엘프 궁수 카일", "job": "엘프 궁수", "weapon": "바람의 장궁",
		"color": "#4ade80", "accent": "#a7f3d0", "style": "ranged_bow",
		"hp": 125.0, "atk": 24.0, "spd": 245.0, "crit": 0.18, "def": 6.0,
		"atk_cd": 0.27, "atk_range": 420.0,
		"grow": {"hp": 12.0, "atk": 4.0, "def": 0.8, "spd": 5.5, "crit": 0.018},
		"q_name": "광휘 공명", "q_cd": 4.6,
		"desc": "스태미나 100 / 회피 사격 · 빛의 속박 · 광휘 공명"
	},
	"mage": {
		"name": "대마법사 리아", "job": "대마법사", "weapon": "심연의 지팡이",
		"color": "#38bdf8", "accent": "#f97316", "style": "ranged_magic",
		"hp": 115.0, "atk": 25.0, "spd": 225.0, "crit": 0.14, "def": 5.0,
		"atk_cd": 0.34, "atk_range": 390.0,
		"grow": {"hp": 10.0, "atk": 5.0, "def": 0.6, "spd": 3.5, "crit": 0.016},
		"q_name": "5원소 융합 토네이도", "q_cd": 5.8,
		"desc": "마나 140 / 비전 순간이동 · 토벽 방벽 · 5원소 마법 융합"
	},
	"druid": {
		"name": "대드루이드 노아", "job": "대드루이드", "weapon": "자연의 룬지팡이",
		"color": "#22c55e", "accent": "#fbbf24", "style": "druid_shift",
		"hp": 150.0, "atk": 22.0, "spd": 230.0, "crit": 0.12, "def": 9.0,
		"atk_cd": 0.32, "atk_range": 102.0,
		"grow": {"hp": 15.0, "atk": 3.6, "def": 1.4, "spd": 4.5, "crit": 0.014},
		"q_name": "야수의 포효", "q_cd": 5.0,
		"desc": "정령력 100 / 대지 곰+늑대 2마리 협동 ↔ ST4 서리 비룡 변신"
	},
	"necromancer": {
		"name": "네크로맨서 릴리스", "job": "네크로맨서", "weapon": "망자의 낫",
		"color": "#c084fc", "accent": "#34d399", "style": "ranged_necro",
		"hp": 120.0, "atk": 23.0, "spd": 225.0, "crit": 0.12, "def": 6.0,
		"atk_cd": 0.32, "atk_range": 340.0,
		"grow": {"hp": 12.0, "atk": 4.4, "def": 1.0, "spd": 4.0, "crit": 0.015},
		"q_name": "해골 군단 & 시체 폭발", "q_cd": 5.6,
		"desc": "마나 130 / 영혼 안개 · 언데드 지시 · 해골 군단 & 시체 폭발"
	}
}

const STAGES: Array[Dictionary] = [
	{
		"id": 1, "name": "황혼의 고블린 숲", "bgm": "stage1",
		"floor": "#1a261c", "wall": "#0e1710", "accent": "#4ade80",
		"boss_name": "고블린 대군주 그롬", "boss_title": "숲의 약탈왕",
		"boss_hp": 1750.0, "boss_color": "#65a30d",
		"normal_mat": "그롬의 부러진 대도끼 조각", "rare_mat": "고블린 왕의 피빛 인장"
	},
	{
		"id": 2, "name": "안개 낀 저주받은 묘지", "bgm": "stage2",
		"floor": "#1d1b2b", "wall": "#100e1a", "accent": "#a78bfa",
		"boss_name": "마안군주 리치 로드", "boss_title": "망자의 지배자",
		"boss_hp": 2450.0, "boss_color": "#9333ea",
		"normal_mat": "저주받은 영혼석", "rare_mat": "비홀더의 진안"
	},
	{
		"id": 3, "name": "불타는 흑요석 성채", "bgm": "stage3",
		"floor": "#291818", "wall": "#170c0c", "accent": "#f97316",
		"boss_name": "저주받은 흑기사 다크로드", "boss_title": "잿빛 기사단장",
		"boss_hp": 3350.0, "boss_color": "#dc2626",
		"normal_mat": "흑요석 갑주 파편", "rare_mat": "다크로드의 타락한 심장"
	},
	{
		"id": 4, "name": "설산의 얼어붙은 신전", "bgm": "stage4",
		"floor": "#182430", "wall": "#0c141d", "accent": "#38bdf8",
		"boss_name": "빙결룡 프로스트 와이번", "boss_title": "만년설의 폭군",
		"boss_hp": 4300.0, "boss_color": "#0284c7",
		"normal_mat": "만년빙 비늘", "rare_mat": "프로스트 와이번의 얼음 심장"
	},
	{
		"id": 5, "name": "화산 심장부 적룡의 둥지", "bgm": "stage5",
		"floor": "#2b1310", "wall": "#160806", "accent": "#ef4444",
		"boss_name": "고대 적룡왕 이그니스", "boss_title": "잿빛 심연의 봉인",
		"boss_hp": 5800.0, "boss_color": "#b91c1c",
		"normal_mat": "고대 적룡의 비늘", "rare_mat": "이그니스의 역린"
	}
]

const ARCANA_MAX_COST: int = 10

const ARCANA_CARDS: Array[Dictionary] = [
	{"id": "ember_oath", "name": "창공의 맹세", "cost": 3, "col": Color(1.0, 0.56, 0.20), "desc": "띄우기(↑+Z)·공중 콤보·급강하 피해 +30%\n공중 연격 치명타 확률 +10%"},
	{"id": "master_counter", "name": "검성의 반격", "cost": 3, "col": Color(1.0, 0.88, 0.36), "desc": "패링 판정 +0.08초\n달인의 일격 반격 피해 +40%"},
	{"id": "part_hunter", "name": "부위 사냥꾼", "cost": 2, "col": Color(0.96, 0.36, 0.42), "desc": "보스 부위 파괴 누적 +50%\n치명타 확률 +6%"},
	{"id": "leap_wind", "name": "도약의 바람", "cost": 2, "col": Color(0.45, 0.96, 0.68), "desc": "구르기 착지 시 지면 충격파 폭발\n주변 적 넉백 및 선딜 차단"},
	{"id": "blood_blessing", "name": "피의 축복", "cost": 3, "col": Color(0.88, 0.24, 0.34), "desc": "최대 체력 +25\n적 처치 시 생명력 +8 회복"},
	{"id": "twin_covenant", "name": "쌍둥이 성약", "cost": 4, "col": Color(0.68, 0.48, 1.0), "desc": "Q 비기 쿨타임 -20%\n원정 시작 시 랜덤 주술 1개 무료 보유"}
]

var current_hero_id: String = "paladin"
var current_stage: int = 1
var gold: int = 120
var total_kills: int = 0
var cleared_stages: int = 0
var doran_quest_stage: int = 0

var level: int = 1
var xp: int = 0
var xp_to_next: int = 180
var sp: int = 1

var hp: float = 165.0
var max_hp: float = 165.0
var atk: float = 25.0
var spd: float = 225.0
var crit: float = 0.14
var def: float = 11.0
var atk_cd: float = 0.34
var atk_range: float = 98.0

var potions: int = 3
var max_potions: int = 3
var druid_form: int = 0

var hero_progress: Dictionary = {}
var materials: Dictionary = {}
var shop_counts: Dictionary = {}
var forged_items: Array[String] = []
var collected_relics: Array[String] = []
var resistances: Dictionary = {"heat": 0, "cold": 0, "curse": 0}
var fallen_corpses: Array[Dictionary] = []
var lost_fairies_found: int = 0
var has_checkpoint: bool = false
var checkpoint_room: int = 0
var unlocked_shortcuts: Dictionary = {}
var equipped_arcana: Array[String] = ["ember_oath", "master_counter"]
var learned_skills: Array[String] = []
var skill_levels: Dictionary = {}
var mastery_rank: int = 0
var ng_plus_level: int = 0

const KHAZAN_SKILLS: Array[Dictionary] = [
	{"id": "swift_combo", "branch": "맹공", "name": "연격의 흐름", "cost": 1, "col": Color(1.0, 0.42, 0.28), "desc": "3타 피니시 피해 +28% · 검기 범위 확대"},
	{"id": "swift_pursuit", "branch": "맹공", "name": "질풍 추격", "cost": 1, "col": Color(1.0, 0.42, 0.28), "desc": "회피·슬라이드 직후 1.6초 내 첫 공격 돌진 베기(+38%)"},
	{"id": "swift_blood", "branch": "맹공", "name": "피의 갈증", "cost": 1, "col": Color(1.0, 0.42, 0.28), "desc": "브루탈 처형 성공 시 HP 18% 즉시 회복 · 오일/단검 보급"},
	{"id": "guard_brink", "branch": "간파", "name": "직전 가드 숙련", "cost": 1, "col": Color(1.0, 0.86, 0.36), "desc": "[C] 저스트 패링 판정 +0.08초 확대 · 적 기력 파괴 1.5배"},
	{"id": "guard_reflect", "branch": "간파", "name": "달인의 반격", "cost": 1, "col": Color(1.0, 0.86, 0.36), "desc": "패링 반격(달인의 일격) 피해 +45% · 슬로우 충격파 강화"},
	{"id": "guard_poise", "branch": "간파", "name": "불굴의 기개", "cost": 1, "col": Color(1.0, 0.86, 0.36), "desc": "가드 스태미나 소모 -35% · 가드 브레이크 회복 속도 2배"},
	{"id": "spirit_double", "branch": "전술", "name": "전술 링 극대화", "cost": 1, "col": Color(0.96, 0.44, 0.20), "desc": "[A/S] 전술 링 아이템·영창 마법 위력 +25% · 연금 폭발 범위 확대"},
	{"id": "spirit_brutal", "branch": "전술", "name": "공중 연격 · 처형 숙련", "cost": 1, "col": Color(0.96, 0.44, 0.20), "desc": "띄우기(↑+Z)·공중베기·급강하 피해 +30% · 탈진 [E] 처형 +50%"},
	{"id": "spirit_phantom", "branch": "전술", "name": "길드 협공 · 러시 극의", "cost": 1, "col": Color(0.96, 0.44, 0.20), "desc": "[Tab] 길드 동료 난입 쿨타임 -25% · 패링 불씨 러시 지속 +1.5초"}
]
const POE_KEYSTONE_SKILLS: Array[Dictionary] = [
	{"id": "ks_stormweaver", "branch": "키스톤", "name": "폭풍 연쇄", "cost": 1, "keystone": true, "col": Color(0.68, 0.44, 1.0), "desc": "[핵심 키스톤] 모든 공격 치명타 시 주변 적 3명에게 보랏빛 연쇄 전격(공격력 65%) 자동 발동"},
	{"id": "ks_solar_bastion", "branch": "키스톤", "name": "성화의 성채", "cost": 1, "keystone": true, "col": Color(1.0, 0.84, 0.34), "desc": "[핵심 키스톤] [C] 가드·패링 성공 시 사방으로 황금 태양 화염구 6발 방사 · 받는 피해 -15%"},
	{"id": "ks_ashen_nova", "branch": "키스톤", "name": "잿빛 초신성", "cost": 1, "keystone": true, "col": Color(1.0, 0.42, 0.18), "desc": "[핵심 키스톤] 적 처치 시 화염 시체 대폭발(공격력 95%) · 연금 화염 반응 즉시 점화"}
]

const POE_UNIQUE_ITEMS: Array[Dictionary] = [
	{"id": "u_behemoth_carapace", "name": "심연 베히모스의 가시 흉갑", "slot": "armor", "icon": "eq_armor", "atk": 4.0, "def": 18.0, "hp": 65.0, "spd": 0.0, "crit": 0.0, "rh": 20, "rc": 15, "rk": 10, "req": "all", "mod": "behemoth_thorns", "desc": "고유 효과: 피격 시 바위 가시 충격파 반사 (공격력 110%) · 거대 베히모스의 난공불락 갑주"},
	{"id": "u_storm_gauntlets", "name": "폭풍군주의 연쇄 건틀릿", "slot": "gloves", "icon": "eq_gloves", "atk": 12.0, "def": 4.0, "hp": 22.0, "spd": 8.0, "crit": 0.10, "rh": 0, "rc": 15, "rk": 10, "req": "all", "mod": "storm_chain", "desc": "고유 효과: 치명타 시 적들 사이로 보랏빛 연쇄 전격 3연쇄 발동"},
	{"id": "u_solar_ring", "name": "성화 거신의 태양 반지", "slot": "ring", "icon": "eq_ring", "atk": 14.0, "def": 3.0, "hp": 24.0, "spd": 0.0, "crit": 0.05, "rh": 25, "rc": 0, "rk": 0, "req": "all", "mod": "solar_q_orbs", "desc": "고유 효과: [Q] 비기 시전 시 불타는 황금 태양 화염구 6발 추가 방사"},
	{"id": "u_blood_eye_amulet", "name": "핏빛 심연의 눈 아뮬렛", "slot": "amulet", "icon": "eq_amulet", "atk": 11.0, "def": 2.0, "hp": 42.0, "spd": 0.0, "crit": 0.04, "rh": 10, "rc": 0, "rk": 25, "req": "all", "mod": "blood_corpse_nova", "desc": "고유 효과: 적 처치 시 화염 시체 대폭발 + 최대 체력 5% 즉시 흡혈"},
	{"id": "u_antler_crown", "name": "원시 사슴왕의 뿔관", "slot": "helm", "icon": "eq_helm", "atk": 8.0, "def": 9.0, "hp": 48.0, "spd": 26.0, "crit": 0.04, "rh": 10, "rc": 20, "rk": 15, "req": "all", "mod": "antler_haste", "desc": "고유 효과: [Q] 고유 비기 쿨타임 -20% · 초고속 기동 가속"},
	{"id": "u_seraph_helm", "name": "천공 날개의 성광 투구", "slot": "helm", "icon": "eq_helm", "atk": 6.0, "def": 14.0, "hp": 52.0, "spd": 6.0, "crit": 0.03, "rh": 20, "rc": 15, "rk": 20, "req": "all", "mod": "seraph_parry_orbs", "desc": "고유 효과: [C] 가드·패링 성공 시 황금 태양구체 4발 방사 + 성광 +25%"},
	{"id": "u_reaper_belt", "name": "사신의 뼈사슬 허리띠", "slot": "belt", "icon": "eq_belt", "atk": 10.0, "def": 6.0, "hp": 55.0, "spd": 6.0, "crit": 0.06, "rh": 0, "rc": 10, "rk": 30, "req": "all", "mod": "reaper_lowhp", "desc": "고유 효과: 체력 50% 이하 시 공격력 +30% · 치명타 +15% 광폭 발동"},
	{"id": "u_frostwing_boots", "name": "서리 날개의 장화", "slot": "boots", "icon": "eq_boots", "atk": 5.0, "def": 7.0, "hp": 28.0, "spd": 36.0, "crit": 0.04, "rh": 0, "rc": 30, "rk": 10, "req": "all", "mod": "frost_dash", "desc": "고유 효과: [SPACE] 회피 대시 시 빙결 충격파 폭발 · 스태미나 소모 -22%"}
]

var best_clear_sec: float = 0.0
var best_combo: int = 0
var finisher_kills: int = 0
var ss_rank_count: int = 0
var veil_boss_kills: int = 0
var lord_defenses: int = 0

# 리니지 클래식 스타일 10부위(11슬롯) 장비 장착 & 인벤토리 가방 & 강화(+0~+9) 시스템!
const EQUIP_SLOT_ORDER: Array[String] = [
	"amulet", "helm", "belt", "armor", "cloak", "ring1", "gloves", "shield", "weapon", "ring2", "boots"
]
const EQUIP_SLOT_NAMES: Dictionary = {
	"amulet": "목걸이", "helm": "투구", "belt": "허리띠", "armor": "갑옷",
	"cloak": "망토", "ring1": "반지 1", "gloves": "장갑", "shield": "방패",
	"weapon": "무기", "ring2": "반지 2", "boots": "부츠"
}
const HERO_CLASS_SHORT: Dictionary = {
	"paladin": "성기사", "berserker": "광전사", "cleric": "성직자",
	"elf": "궁수", "mage": "마법사", "druid": "드루이드", "necromancer": "네크로", "all": "공용"
}
var equipped_gear: Dictionary = {}
var hero_equipped_gear: Dictionary = {}
var inventory_items: Array[Dictionary] = []
var gear_uid_seq: int = 100
var seen_story_ids: Array[String] = []

func _ready() -> void:
	randomize()
	_reset_state_in_memory()

func _reset_state_in_memory() -> void:
	current_hero_id = "paladin"
	current_stage = 1
	gold = 120
	total_kills = 0
	cleared_stages = 0
	doran_quest_stage = 0
	max_potions = 3
	potions = max_potions
	druid_form = 0
	hero_progress.clear()
	materials.clear()
	shop_counts.clear()
	forged_items.clear()
	collected_relics.clear()
	resistances = {"heat": 0, "cold": 0, "curse": 0}
	fallen_corpses.clear()
	lost_fairies_found = 0
	has_checkpoint = false
	checkpoint_room = 0
	unlocked_shortcuts.clear()
	equipped_arcana = []
	seen_story_ids.clear()
	learned_skills.clear()
	skill_levels.clear()
	mastery_rank = 0
	ng_plus_level = 0
	best_clear_sec = 0.0
	best_combo = 0
	finisher_kills = 0
	ss_rank_count = 0
	veil_boss_kills = 0
	lord_defenses = 0
	equipped_gear.clear()
	hero_equipped_gear.clear()
	inventory_items.clear()
	gear_uid_seq = 100
	boss_rush_best_sec = 0.0
	boss_rush_clears = 0
	seen_enemies.clear()
	onboarding_done.clear()
	_init_starter_gear()
	_ensure_all_hero_progress()
	recalc_stats(true)

func get_slot_path(slot_idx: int = -1) -> String:
	var s: int = clampi(active_save_slot if slot_idx < 0 else slot_idx, 0, SAVE_SLOT_COUNT - 1)
	return "user://save_slot_%d.json" % s

func _migrate_legacy_save_if_needed() -> void:
	var slot0: String = get_slot_path(0)
	if not FileAccess.file_exists(slot0) and FileAccess.file_exists(SAVE_PATH):
		var src: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if src != null:
			var raw: String = src.get_as_text()
			var dst: FileAccess = FileAccess.open(slot0, FileAccess.WRITE)
			if dst != null:
				dst.store_string(raw)

func has_save_slot(slot_idx: int) -> bool:
	_migrate_legacy_save_if_needed()
	var p: String = get_slot_path(slot_idx)
	if FileAccess.file_exists(p):
		return true
	var sb: Node = get_node_or_null("/root/SteamBridge")
	if sb != null and sb.has_method("cloud_read_json"):
		var cloud_txt: String = str(sb.call("cloud_read_json", "save_slot_%d.json" % slot_idx))
		if cloud_txt != "":
			var dst: FileAccess = FileAccess.open(p, FileAccess.WRITE)
			if dst != null:
				dst.store_string(cloud_txt)
			return true
	return false

func has_save_file() -> bool:
	_migrate_legacy_save_if_needed()
	for si: int in range(SAVE_SLOT_COUNT):
		if has_save_slot(si):
			return true
	return false

func select_save_slot(slot_idx: int) -> void:
	active_save_slot = clampi(slot_idx, 0, SAVE_SLOT_COUNT - 1)

func delete_save_slot(slot_idx: int) -> void:
	var p: String = get_slot_path(slot_idx)
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

func get_slot_summary(slot_idx: int) -> String:
	_migrate_legacy_save_if_needed()
	var p: String = get_slot_path(slot_idx)
	if not FileAccess.file_exists(p):
		return ""
	var f: FileAccess = FileAccess.open(p, FileAccess.READ)
	if f == null:
		return ""
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return ""
	var data: Dictionary = parsed as Dictionary
	var hid: String = str(data.get("current_hero_id", "paladin"))
	if not HEROES.has(hid):
		hid = "paladin"
	var hero_name: String = str((HEROES[hid] as Dictionary).get("name", "성기사 레온"))
	var st: int = clampi(int(data.get("current_stage", 1)), 1, STAGES.size())
	var g: int = int(data.get("gold", 0))
	var lv: int = 1
	var hp_dict_v: Variant = data.get("hero_progress", {})
	if hp_dict_v is Dictionary:
		var hp_dict: Dictionary = hp_dict_v as Dictionary
		if hp_dict.has(hid) and hp_dict[hid] is Dictionary:
			lv = int((hp_dict[hid] as Dictionary).get("level", 1))
	var ng_lv: int = clampi(int(data.get("ng_plus_level", 0)), 0, 5)
	var ng_tag: String = " · 승천%d" % ng_lv if ng_lv > 0 else ""
	var br_c: int = maxi(0, int(data.get("boss_rush_clears", 0)))
	var br_tag: String = " · 연전" if br_c > 0 else ""
	return "%s Lv.%d · ST%d%s%s · %dG" % [hero_name, lv, st, ng_tag, br_tag, g]

func get_save_summary() -> String:
	return get_slot_summary(active_save_slot)

func record_enemy_kill_bestiary(kind_id: String, disp_name: String, is_boss: bool) -> void:
	if kind_id == "":
		return
	var entry: Dictionary = seen_enemies.get(kind_id, {"name": disp_name, "kills": 0, "is_boss": is_boss}) as Dictionary
	entry["name"] = disp_name
	entry["kills"] = int(entry.get("kills", 0)) + 1
	entry["is_boss"] = is_boss
	seen_enemies[kind_id] = entry

func mark_onboarding_step(step_id: String) -> void:
	if not bool(onboarding_done.get(step_id, false)):
		onboarding_done[step_id] = true

func get_ascension_hp_mult() -> float:
	return 1.0 + float(clampi(ng_plus_level, 0, 5)) * 0.28

func get_ascension_dmg_mult() -> float:
	return 1.0 + float(clampi(ng_plus_level, 0, 5)) * 0.20

func get_ascension_gold_mult() -> float:
	return 1.0 + float(clampi(ng_plus_level, 0, 5)) * 0.25

func reset_for_new_game() -> void:
	_reset_state_in_memory()
	save_game()

func _make_default_progress() -> Dictionary:
	return {
		"level": 1, "xp": 0, "xp_to_next": 180, "sp": 1,
		"bonus_hp": 0.0, "bonus_atk": 0.0, "bonus_spd": 0.0,
		"bonus_crit": 0.0, "bonus_def": 0.0
	}

func _ensure_all_hero_progress() -> void:
	for id: String in HERO_ORDER:
		if not hero_progress.has(id) or not (hero_progress[id] is Dictionary):
			hero_progress[id] = _make_default_progress()

func get_prog(id: String = "") -> Dictionary:
	var key: String = current_hero_id if id == "" else id
	if not HEROES.has(key):
		key = "paladin"
	if not hero_progress.has(key) or not (hero_progress[key] is Dictionary):
		hero_progress[key] = _make_default_progress()
	return hero_progress[key] as Dictionary

func get_hero(id: String = "") -> Dictionary:
	var key: String = current_hero_id if id == "" else id
	if not HEROES.has(key):
		key = "paladin"
	return HEROES[key] as Dictionary

func get_current_hero() -> Dictionary:
	var h: Dictionary = get_hero()
	return {
		"id": current_hero_id,
		"name": str(h["name"]),
		"job": str(h["job"]),
		"weapon": str(h["weapon"]),
		"style": str(h["style"]),
		"q_name": str(h["q_name"]),
		"q_cd": float(h["q_cd"]) * get_q_cd_multiplier(),
		"desc": str(h["desc"]),
		"level": level,
		"xp": xp,
		"xp_to_next": xp_to_next,
		"sp": sp,
		"hp": hp,
		"max_hp": max_hp,
		"atk": atk,
		"def": def,
		"spd": spd,
		"crit": crit,
		"atk_cd": atk_cd,
		"atk_range": atk_range
	}

func get_stage_data(stage_num: int = -1) -> Dictionary:
	var idx: int = clampi((current_stage if stage_num < 0 else stage_num) - 1, 0, STAGES.size() - 1)
	return STAGES[idx]

func is_hero_unlocked(id: String) -> bool:
	return HEROES.has(id)

func select_hero(id: String) -> bool:
	if not HEROES.has(id):
		return false
	if current_hero_id != "" and HEROES.has(current_hero_id):
		hero_equipped_gear[current_hero_id] = equipped_gear.duplicate(true)
	current_hero_id = id
	if not hero_equipped_gear.has(id) or not (hero_equipped_gear[id] is Dictionary):
		hero_equipped_gear[id] = _build_class_starter_gear(id)
	equipped_gear = (hero_equipped_gear[id] as Dictionary).duplicate(true)
	druid_form = 0
	recalc_stats(true)
	save_game()
	return true

func set_druid_form(form_idx: int) -> void:
	if current_hero_id != "druid":
		return
	druid_form = clampi(form_idx, 0, 6)
	recalc_stats(false)

func full_restore_in_tavern() -> void:
	potions = max_potions
	recalc_stats(true)
	save_game()

func apply_damage(amount: float) -> bool:
	hp = maxf(0.0, hp - maxf(1.0, amount))
	return hp <= 0.0

func heal_hp(amount: float) -> void:
	hp = minf(max_hp, hp + maxf(0.0, amount))

func add_gold(amount: int) -> void:
	gold = maxi(0, gold + amount)
	save_game()

func add_kill(is_boss: bool, stage_num: int = 0) -> bool:
	total_kills += 1
	if is_boss and stage_num > cleared_stages:
		cleared_stages = stage_num
	# 하드코어 성장 곡선: 보스/일반 처치 XP 대폭 절제 (체감 성장 속도 정상화!)
	var xp_gain: int = 80 + stage_num * 28 if is_boss else 10 + stage_num * 4
	var leveled: bool = gain_xp(xp_gain)
	save_game()
	return leveled

func use_potion() -> bool:
	if potions <= 0 or hp >= max_hp:
		return false
	potions -= 1
	var heal_amt: float = maxf(48.0, roundf(max_hp * 0.34))
	heal_hp(heal_amt)
	return true

func add_permanent_bonus(atk_add: float, hp_add: float, def_add: float, crit_add: float) -> void:
	var p: Dictionary = get_prog()
	p["bonus_atk"] = float(p.get("bonus_atk", 0.0)) + atk_add
	p["bonus_hp"] = float(p.get("bonus_hp", 0.0)) + hp_add
	p["bonus_def"] = float(p.get("bonus_def", 0.0)) + def_add
	p["bonus_crit"] = float(p.get("bonus_crit", 0.0)) + crit_add
	recalc_stats(false)
	if hp_add > 0.0:
		heal_hp(hp_add)
	save_game()

func get_resistance(rtype: String) -> int:
	var base_r: int = int(resistances.get(rtype, 0))
	var gear_r: int = 0
	var rkey: String = "res_" + rtype
	for sk_v: Variant in equipped_gear.keys():
		var iv: Variant = equipped_gear[sk_v]
		if iv is Dictionary:
			gear_r += int((iv as Dictionary).get(rkey, 0))
	return clampi(base_r + gear_r, 0, 100)

func add_resistance(rtype: String, amount: int) -> void:
	if rtype == "all":
		for k: String in ["heat", "cold", "curse"]:
			resistances[k] = clampi(int(resistances.get(k, 0)) + amount, 0, 100)
	elif rtype != "":
		resistances[rtype] = clampi(int(resistances.get(rtype, 0)) + amount, 0, 100)

func get_q_cd_multiplier() -> float:
	var count: int = int(shop_counts.get("book_cd", 0))
	return maxf(0.55, 1.0 - float(count) * 0.18)

func get_q_dmg_multiplier() -> float:
	var count: int = int(shop_counts.get("book_dmg", 0))
	return 1.0 + float(count) * 0.35

func buy_shop_item(item: Dictionary) -> String:
	var item_id: String = str(item.get("id", ""))
	var item_name: String = str(item.get("name", "보급품"))
	var cost: int = int(item.get("gold", 0))
	var max_cnt: int = int(item.get("max", 1))
	var cur_cnt: int = int(shop_counts.get(item_id, 0))
	if cur_cnt >= max_cnt:
		return "[%s] 이미 최대치(%d/%d)까지 구매했습니다." % [item_name, cur_cnt, max_cnt]
	if gold < cost:
		return "골드가 부족합니다! (필요: %dG / 보유: %dG)" % [cost, gold]

	gold -= cost
	shop_counts[item_id] = cur_cnt + 1

	match item_id:
		"potion_bag":
			max_potions += 1
			potions = max_potions
		"res_heat":
			add_resistance("heat", 50)
		"res_cold":
			add_resistance("cold", 50)
		"res_curse":
			add_resistance("curse", 50)
		"charm_def":
			add_permanent_bonus(0.0, 30.0, 3.0, 0.0)
		"manual_crit":
			add_permanent_bonus(5.0, 0.0, 0.0, 0.05)
		_:
			pass

	recalc_stats(false)
	save_game()
	return "구매 완료: [%s] (%d/%d)" % [item_name, cur_cnt + 1, max_cnt]

func can_craft_recipe(recipe: Dictionary) -> Dictionary:
	var r_name: String = str(recipe.get("name", "전설 장비"))
	var mat_name: String = str(recipe.get("mat", ""))
	var mat_cost: int = int(recipe.get("cost", 1))
	var gold_cost: int = int(recipe.get("gold", 0))
	var have_mat: int = int(materials.get(mat_name, 0))
	if gold < gold_cost:
		return {"ok": false, "msg": "골드가 부족합니다! (%dG 필요 / 보유 %dG)" % [gold_cost, gold]}
	if mat_name != "" and have_mat < mat_cost:
		return {"ok": false, "msg": "소재 [%s]가 부족합니다! (%d/%d)" % [mat_name, have_mat, mat_cost]}
	return {"ok": true, "msg": "[%s] 단조 준비 완료!" % r_name}

func craft_recipe(recipe: Dictionary) -> String:
	var chk: Dictionary = can_craft_recipe(recipe)
	if not bool(chk.get("ok", false)):
		return str(chk.get("msg", "단조할 수 없습니다."))
	var r_name: String = str(recipe.get("name", "전설 장비"))
	var mat_name: String = str(recipe.get("mat", ""))
	var mat_cost: int = int(recipe.get("cost", 1))
	var gold_cost: int = int(recipe.get("gold", 0))
	gold -= gold_cost
	if mat_name != "":
		materials[mat_name] = maxi(0, int(materials.get(mat_name, 0)) - mat_cost)
	add_permanent_bonus(
		float(recipe.get("atk", 0.0)),
		float(recipe.get("hp", 0.0)),
		float(recipe.get("def", 0.0)),
		float(recipe.get("crit", 0.0))
	)
	var res_type: String = str(recipe.get("res_type", ""))
	var res_val: int = int(recipe.get("res_val", 0))
	if res_type != "" and res_val > 0:
		add_resistance(res_type, res_val)
	if not forged_items.has(r_name):
		forged_items.append(r_name)
	recalc_stats(true)
	save_game()
	return "신화가 벼려졌습니다! [%s] 단조 완료!" % r_name

func recalc_stats(heal_full: bool = false) -> void:
	var h: Dictionary = get_hero()
	var p: Dictionary = get_prog()
	var g: Dictionary = h["grow"] as Dictionary
	level = int(p.get("level", 1))
	xp = int(p.get("xp", 0))
	xp_to_next = int(p.get("xp_to_next", 100))
	sp = int(p.get("sp", 2))
	var lv: float = float(level - 1)
	var fairy_hp: float = float(lost_fairies_found) * 10.0
	var fairy_atk: float = float(lost_fairies_found) * 2.0

	max_hp = roundf(float(h["hp"]) + lv * float(g["hp"]) + float(p.get("bonus_hp", 0.0)) + fairy_hp)
	atk = roundf(float(h["atk"]) + lv * float(g["atk"]) + float(p.get("bonus_atk", 0.0)) + fairy_atk)
	spd = float(h["spd"]) + lv * float(g["spd"]) + float(p.get("bonus_spd", 0.0))
	crit = clampf(float(h["crit"]) + lv * float(g["crit"]) + float(p.get("bonus_crit", 0.0)), 0.05, 0.85)
	def = roundf(float(h["def"]) + lv * float(g["def"]) + float(p.get("bonus_def", 0.0)))
	atk_cd = float(h["atk_cd"])
	atk_range = float(h["atk_range"])

	if current_hero_id == "druid":
		if druid_form == 1:
			spd += 75.0
			crit = minf(0.85, crit + 0.16)
			atk_cd = 0.23
			atk_range = 78.0
		elif druid_form == 2:
			max_hp += 75.0
			def += 10.0
			atk += 12.0
			spd -= 18.0
			atk_cd = 0.42
			atk_range = 104.0
		elif druid_form == 3:
			spd += 45.0
			atk += 16.0
			atk_cd = 0.30
			atk_range = 340.0
		elif druid_form == 4: # 심해 거신 리바이어던 (가이오가 모티브)
			max_hp += 95.0
			def += 12.0
			atk += 18.0
			atk_cd = 0.34
			atk_range = 320.0
		elif druid_form == 5: # 천공의 비취 용신 (레쿠쟈 모티브)
			spd += 85.0
			atk += 24.0
			crit = minf(0.85, crit + 0.18)
			atk_cd = 0.25
			atk_range = 360.0
		elif druid_form == 6: # 불사의 태양 불사조 (칠색조 모티브)
			max_hp += 65.0
			spd += 60.0
			atk += 20.0
			crit = minf(0.85, crit + 0.14)
			atk_cd = 0.28
			atk_range = 340.0

	if has_arcana("blood_blessing"):
		max_hp += 25.0
	if has_arcana("part_hunter"):
		crit = minf(0.85, crit + 0.06)
	if collected_relics.has("황금 면사포의 왕관"):
		max_hp += 28.0
		atk += 10.0
		crit = minf(0.85, crit + 0.06)
	if collected_relics.has("군주의 황금 두건"):
		max_hp += 36.0
		def += 6.0

	# 장착 중인 11슬롯 리니지식 장비 능력치 + 강화(+N) 보너스 실시간 합산!
	for sk_v: Variant in equipped_gear.keys():
		var item_v: Variant = equipped_gear[sk_v]
		if item_v is Dictionary:
			var it: Dictionary = item_v as Dictionary
			var st_g: Dictionary = get_gear_effective_stats(it)
			atk += float(st_g["atk"])
			def += float(st_g["def"])
			max_hp += float(st_g["hp"])
			spd += float(st_g["spd"])
			crit = minf(0.88, crit + float(st_g["crit"]))

	if heal_full or hp > max_hp:
		hp = max_hp

func has_arcana(_aid: String) -> bool:
	# 중복 덱 시스템(아르카나) 제거 — 스킬 트리[U]·장비[I]·던전 주술로 빌드 집중!
	return false

func has_seen_story(sid: String) -> bool:
	return seen_story_ids.has(sid)

func mark_story_seen(sid: String) -> void:
	if sid != "" and not seen_story_ids.has(sid):
		seen_story_ids.append(sid)
		save_game()

func has_khazan_skill(sid: String) -> bool:
	return get_khazan_skill_level(sid) > 0

func get_khazan_skill_level(sid: String) -> int:
	if skill_levels.has(sid):
		return clampi(int(skill_levels[sid]), 0, 3)
	return 1 if learned_skills.has(sid) else 0

func get_khazan_skill_power(sid: String) -> float:
	var lv: int = get_khazan_skill_level(sid)
	if lv <= 0:
		return 0.0
	if lv == 1:
		return 1.0
	if lv == 2:
		return 1.38
	return 1.80

func get_total_skill_levels() -> int:
	var total: int = 0
	for sk: Dictionary in KHAZAN_SKILLS:
		total += get_khazan_skill_level(str(sk["id"]))
	for ks: Dictionary in POE_KEYSTONE_SKILLS:
		total += get_khazan_skill_level(str(ks["id"]))
	return total

func get_hero_skill_defs(hid: String = "") -> Array[Dictionary]:
	# 7인 영웅 각자의 무기·전투 스타일에 맞춘 고유 스킬 명칭·색감·설명 반환! (이모지 제거 · 계통명 중복 해소)
	var key: String = current_hero_id if hid == "" else hid
	var h_map: Dictionary = {
		"paladin": [
			{"id": "swift_combo", "branch": "성검", "name": "성검 3연참", "col": Color(1.0, 0.86, 0.40), "desc": "3타 성검 심판 관통 피해 +28% · 성광 범위 확대"},
			{"id": "swift_pursuit", "branch": "성검", "name": "방패 돌진 추격", "col": Color(1.0, 0.86, 0.40), "desc": "회피·슬라이드 직후 1.6초 내 첫 공격 성검 돌진(+38%)"},
			{"id": "swift_blood", "branch": "성검", "name": "성광의 치유", "col": Color(1.0, 0.86, 0.40), "desc": "처형 성공 시 성광으로 HP 18% 추가 회복 · 보급 탄약 확보"},
			{"id": "guard_brink", "branch": "방패", "name": "직전 방패 패링", "col": Color(0.76, 0.84, 0.96), "desc": "[C] 저스트 패링 판정 +0.08초 · 적 기력 파괴 1.5배"},
			{"id": "guard_reflect", "branch": "방패", "name": "심판의 반격", "col": Color(0.76, 0.84, 0.96), "desc": "패링 직후 달인의 일격 피해 +45% · 황금 슬로우 충격파"},
			{"id": "guard_poise", "branch": "방패", "name": "철벽의 서약", "col": Color(0.76, 0.84, 0.96), "desc": "방패 가드 기력 소모 -35% · 가드 브레이크 회복 2배"},
			{"id": "spirit_double", "branch": "전술", "name": "성광 전술 링", "col": Color(1.0, 0.72, 0.28), "desc": "[A/S] 전술 링 투척·영창 마법 위력 +25% · 폭발 범위 확대"},
			{"id": "spirit_brutal", "branch": "전술", "name": "창공 심판 처형", "col": Color(1.0, 0.72, 0.28), "desc": "띄우기(↑+Z)·공중베기·급강하 +30% · 탈진 적 [E] 처형 +50%"},
			{"id": "spirit_phantom", "branch": "전술", "name": "여명의 길드 서약", "col": Color(1.0, 0.72, 0.28), "desc": "[Tab] 길드 동료 난입 쿨타임 -25% · 패링 러시 지속 +1.5초"}
		],
		"berserker": [
			{"id": "swift_combo", "branch": "광폭", "name": "용암 쌍도끼 쇄도", "col": Color(1.0, 0.42, 0.24), "desc": "3타 쌍도끼 지면 분쇄 피해 +28% · 화염 충격파 범위 확대"},
			{"id": "swift_pursuit", "branch": "광폭", "name": "야수 도약 추격", "col": Color(1.0, 0.42, 0.24), "desc": "회피·슬라이드 직후 1.6초 내 첫 공격 도약 강타(+38%)"},
			{"id": "swift_blood", "branch": "광폭", "name": "피의 갈증", "col": Color(1.0, 0.42, 0.24), "desc": "처형 성공 시 HP 18% 추가 흡혈 · 투척 물자 보급"},
			{"id": "guard_brink", "branch": "투쟁", "name": "쌍도끼 직전 받아치기", "col": Color(1.0, 0.78, 0.34), "desc": "[C] 쌍도끼 패링 판정 +0.08초 · 적 기력 파괴 1.5배"},
			{"id": "guard_reflect", "branch": "투쟁", "name": "분노의 역습", "col": Color(1.0, 0.78, 0.34), "desc": "패링 반격 피해 +45% · 붉은 화염 슬로우 충격파"},
			{"id": "guard_poise", "branch": "투쟁", "name": "강철 광전사", "col": Color(1.0, 0.78, 0.34), "desc": "막기 기력 소모 -35% · 가드 브레이크 회복 2배"},
			{"id": "spirit_double", "branch": "전술", "name": "화염 폭파 전술", "col": Color(0.96, 0.28, 0.26), "desc": "[A/S] 전술 링 화염 오일·영창 마법 위력 +25% · 연쇄 폭발 확대"},
			{"id": "spirit_brutal", "branch": "전술", "name": "공중 도끼 분쇄", "col": Color(0.96, 0.28, 0.26), "desc": "띄우기(↑+Z)·급강하(↓+Z) 피해 +30% · 탈진 적 [E] 처형 +50%"},
			{"id": "spirit_phantom", "branch": "전술", "name": "전우의 함성 극의", "col": Color(0.96, 0.28, 0.26), "desc": "[Tab] 길드 동료 난입 쿨타임 -25% · 패링 러시 지속 +1.5초"}
		],
		"cleric": [
			{"id": "swift_combo", "branch": "성광", "name": "축복의 철퇴 강타", "col": Color(1.0, 0.88, 0.44), "desc": "3타 성광 링 파동 피해 +28% · 성광 범위·자힐 강화"},
			{"id": "swift_pursuit", "branch": "성광", "name": "여명의 성광 돌진", "col": Color(1.0, 0.88, 0.44), "desc": "회피·슬라이드 직후 1.6초 내 첫 공격 도약 강타(+38%)"},
			{"id": "swift_blood", "branch": "성광", "name": "신성 치유 처형", "col": Color(1.0, 0.88, 0.44), "desc": "처형 성공 시 HP 18% 추가 회복 · 성수 보급"},
			{"id": "guard_brink", "branch": "축복", "name": "성광 방벽 패링", "col": Color(0.98, 0.90, 0.62), "desc": "[C] 패링 판정 +0.08초 · 패링 시 적 기력 파괴 1.5배"},
			{"id": "guard_reflect", "branch": "축복", "name": "천벌의 반격", "col": Color(0.98, 0.90, 0.62), "desc": "패링 반격 피해 +45% · 황금 성광 충격파 강화"},
			{"id": "guard_poise", "branch": "축복", "name": "흔들리지 않는 믿음", "col": Color(0.98, 0.90, 0.62), "desc": "가드 기력 소모 -35% · 가드 브레이크 회복 2배"},
			{"id": "spirit_double", "branch": "전술", "name": "축복 영창 숙련", "col": Color(1.0, 0.78, 0.30), "desc": "[A/S] 전술 링 성수·영창 마법 위력 +25% · 범위 확대"},
			{"id": "spirit_brutal", "branch": "전술", "name": "심판의 낙인 처형", "col": Color(1.0, 0.78, 0.30), "desc": "띄우기(↑+Z)·공중 콤보 피해 +30% · 탈진 적 [E] 처형 +50%"},
			{"id": "spirit_phantom", "branch": "전술", "name": "성단의 유대 극의", "col": Color(1.0, 0.78, 0.30), "desc": "[Tab] 길드 동료 난입 쿨타임 -25% · 패링 러시 지속 +1.5초"}
		],
		"elf": [
			{"id": "swift_combo", "branch": "궁술", "name": "바람 3연사 강화", "col": Color(0.42, 0.92, 0.60), "desc": "3타 부채꼴 3발 관통 연사 피해 +28% · 화살 관통력 강화"},
			{"id": "swift_pursuit", "branch": "궁술", "name": "회피 속사 추격", "col": Color(0.42, 0.92, 0.60), "desc": "회피·슬라이드 직후 1.6초 내 첫 사격 급소 관통(+38%)"},
			{"id": "swift_blood", "branch": "궁술", "name": "사냥꾼의 수확", "col": Color(0.42, 0.92, 0.60), "desc": "처형 성공 시 HP 18% 추가 회복 · 투척 단검 보급"},
			{"id": "guard_brink", "branch": "질풍", "name": "바람 막기 패링", "col": Color(0.62, 0.92, 0.78), "desc": "[C] 패링 판정 +0.08초 · 패링 시 적 기력 파괴 1.5배"},
			{"id": "guard_reflect", "branch": "질풍", "name": "질풍 카운터 샷", "col": Color(0.62, 0.92, 0.78), "desc": "패링 직후 반격 피해 +45% · 슬로우 충격파 강화"},
			{"id": "guard_poise", "branch": "질풍", "name": "숲의 민첩함", "col": Color(0.62, 0.92, 0.78), "desc": "가드 기력 소모 -35% · 가드 브레이크 회복 2배"},
			{"id": "spirit_double", "branch": "전술", "name": "정밀 투척 · 마법 링", "col": Color(0.36, 0.90, 0.68), "desc": "[A/S] 전술 링 투척·영창 마법 위력 +25% · 연쇄 효과 강화"},
			{"id": "spirit_brutal", "branch": "전술", "name": "공중 급소 사격", "col": Color(0.36, 0.90, 0.68), "desc": "띄우기(↑+Z)·공중 사격 피해 +30% · 탈진 적 [E] 처형 +50%"},
			{"id": "spirit_phantom", "branch": "전술", "name": "숲의 협공 극의", "col": Color(0.36, 0.90, 0.68), "desc": "[Tab] 길드 동료 난입 쿨타임 -25% · 패링 러시 지속 +1.5초"}
		],
		"mage": [
			{"id": "swift_combo", "branch": "원소", "name": "원소 3단 공명", "col": Color(0.42, 0.82, 0.98), "desc": "3타 대형 원소 공명구 피해 +28% · 3갈래 확산탄 추가"},
			{"id": "swift_pursuit", "branch": "원소", "name": "비전 점멸 폭격", "col": Color(0.42, 0.82, 0.98), "desc": "회피·슬라이드 직후 1.6초 내 첫 마법 고위력 관통(+38%)"},
			{"id": "swift_blood", "branch": "원소", "name": "마력 흡수 처형", "col": Color(0.42, 0.82, 0.98), "desc": "처형 성공 시 HP 18% 추가 회복 · 전술 물자 보급"},
			{"id": "guard_brink", "branch": "결계", "name": "비전 방벽 패링", "col": Color(0.76, 0.62, 0.98), "desc": "[C] 결계 패링 판정 +0.08초 · 적 기력 파괴 1.5배"},
			{"id": "guard_reflect", "branch": "결계", "name": "원소 역류 반격", "col": Color(0.76, 0.62, 0.98), "desc": "패링 반격 피해 +45% · 비전 충격파 강화"},
			{"id": "guard_poise", "branch": "결계", "name": "대마법사의 결계", "col": Color(0.76, 0.62, 0.98), "desc": "방벽 기력 소모 -35% · 가드 브레이크 회복 2배"},
			{"id": "spirit_double", "branch": "전술", "name": "대현자의 영창 링", "col": Color(0.98, 0.56, 0.28), "desc": "[A/S] 전술 링 아이템·메테오/뇌전 마법 위력 +25%"},
			{"id": "spirit_brutal", "branch": "전술", "name": "비전 공중 폭격", "col": Color(0.98, 0.56, 0.28), "desc": "띄우기(↑+Z)·공중 연격 피해 +30% · 탈진 적 [E] 처형 +50%"},
			{"id": "spirit_phantom", "branch": "전술", "name": "원소 공명 협공", "col": Color(0.98, 0.56, 0.28), "desc": "[Tab] 길드 동료 난입 쿨타임 -25% · 패링 러시 지속 +1.5초"}
		],
		"druid": [
			{"id": "swift_combo", "branch": "야성", "name": "야수 3단 할퀴기", "col": Color(0.40, 0.90, 0.54), "desc": "3타 야수 발톱/서리 브레스 피해 +28% · 공격 범위 확대"},
			{"id": "swift_pursuit", "branch": "야성", "name": "포식자 도약 추격", "col": Color(0.40, 0.90, 0.54), "desc": "회피·슬라이드 직후 1.6초 내 첫 공격 도약 강타(+38%)"},
			{"id": "swift_blood", "branch": "야성", "name": "자연의 포식", "col": Color(0.40, 0.90, 0.54), "desc": "처형 성공 시 HP 18% 추가 회복 · 전술 물자 보급"},
			{"id": "guard_brink", "branch": "대지", "name": "대지 껍질 패링", "col": Color(0.86, 0.76, 0.42), "desc": "[C] 패링 판정 +0.08초 · 패링 시 적 기력 파괴 1.5배"},
			{"id": "guard_reflect", "branch": "대지", "name": "야성의 반격", "col": Color(0.86, 0.76, 0.42), "desc": "패링 반격 피해 +45% · 자연 충격파 강화"},
			{"id": "guard_poise", "branch": "대지", "name": "고대수의 강인함", "col": Color(0.86, 0.76, 0.42), "desc": "가드 기력 소모 -35% · 가드 브레이크 회복 2배"},
			{"id": "spirit_double", "branch": "전술", "name": "원시 자연 링 숙련", "col": Color(0.46, 0.90, 0.86), "desc": "[A/S] 전술 링 투척·영창 마법 위력 +25% · 연금 폭발 강화"},
			{"id": "spirit_brutal", "branch": "전술", "name": "야수 도약 처형", "col": Color(0.46, 0.90, 0.86), "desc": "띄우기(↑+Z)·급강하(↓+Z) 피해 +30% · 탈진 적 [E] 처형 +50%"},
			{"id": "spirit_phantom", "branch": "전술", "name": "무리의 협공 극의", "col": Color(0.46, 0.90, 0.86), "desc": "[Tab] 길드 동료 난입 쿨타임 -25% · 패링 러시 지속 +1.5초"}
		],
		"necromancer": [
			{"id": "swift_combo", "branch": "수확", "name": "망자의 낫 수확", "col": Color(0.76, 0.46, 0.98), "desc": "3타 사령 낫 회전 수확 피해 +28% · 영혼 칼날 확대"},
			{"id": "swift_pursuit", "branch": "수확", "name": "영혼 안개 추격", "col": Color(0.76, 0.46, 0.98), "desc": "회피·슬라이드 직후 1.6초 내 첫 공격 영혼 관통(+38%)"},
			{"id": "swift_blood", "branch": "수확", "name": "영혼 수확 흡혈", "col": Color(0.76, 0.46, 0.98), "desc": "처형 성공 시 HP 18% 추가 흡혈 · 전술 물자 보급"},
			{"id": "guard_brink", "branch": "사령", "name": "사령 방벽 패링", "col": Color(0.44, 0.88, 0.76), "desc": "[C] 패링 판정 +0.08초 · 패링 시 적 기력 파괴 1.5배"},
			{"id": "guard_reflect", "branch": "사령", "name": "저주 역류 반격", "col": Color(0.44, 0.88, 0.76), "desc": "패링 반격 피해 +45% · 영혼 충격파 강화"},
			{"id": "guard_poise", "branch": "사령", "name": "불사의 외투", "col": Color(0.44, 0.88, 0.76), "desc": "가드 기력 소모 -35% · 가드 브레이크 회복 2배"},
			{"id": "spirit_double", "branch": "전술", "name": "사령 비술 링", "col": Color(0.86, 0.36, 0.98), "desc": "[A/S] 전술 링 아이템·영창 마법 위력 +25% · 폭발 강화"},
			{"id": "spirit_brutal", "branch": "전술", "name": "영혼 절단 처형", "col": Color(0.86, 0.36, 0.98), "desc": "띄우기(↑+Z)·공중 콤보 피해 +30% · 탈진 적 [E] 처형 +50%"},
			{"id": "spirit_phantom", "branch": "전술", "name": "망령 협공 극의", "col": Color(0.86, 0.36, 0.98), "desc": "[Tab] 길드 동료 난입 쿨타임 -25% · 패링 러시 지속 +1.5초"}
		]
	}
	var raw_list: Array = h_map.get(key, KHAZAN_SKILLS) as Array
	var out: Array[Dictionary] = []
	for item_v: Variant in raw_list:
		if item_v is Dictionary:
			var d: Dictionary = (item_v as Dictionary).duplicate()
			d["cost"] = 1
			out.append(d)
	for ks_d: Dictionary in POE_KEYSTONE_SKILLS:
		out.append(ks_d.duplicate())
	return out

func learn_khazan_skill(sid: String) -> Dictionary:
	var cur_lv: int = get_khazan_skill_level(sid)
	if cur_lv >= 3:
		return {"ok": false, "msg": "이미 최고 단계(Lv.3 극의)에 도달한 무술입니다! 우측 [초월 수련]으로 남은 SP를 단련하세요."}
	var found_s: Dictionary = {}
	for sk: Dictionary in get_hero_skill_defs():
		if str(sk["id"]) == sid:
			found_s = sk
			break
	if found_s.is_empty():
		return {"ok": false, "msg": "알 수 없는 스킬입니다."}
	var cost: int = int(found_s.get("cost", 1))
	var p: Dictionary = get_prog()
	var cur_sp: int = int(p.get("sp", 0))
	if cur_sp < cost:
		return {"ok": false, "msg": "스킬 포인트(SP)가 부족합니다! (보유 %d / 필요 %d)" % [cur_sp, cost]}
	p["sp"] = cur_sp - cost
	sp = cur_sp - cost
	var next_lv: int = cur_lv + 1
	skill_levels[sid] = next_lv
	if not learned_skills.has(sid):
		learned_skills.append(sid)
	var bonus_txt: String = ""
	if next_lv >= 2:
		if sid.begins_with("swift_"):
			p["bonus_atk"] = float(p.get("bonus_atk", 0.0)) + 4.0
			p["bonus_crit"] = float(p.get("bonus_crit", 0.0)) + 0.015
			bonus_txt = " (공격+4 · 치명+1.5%)"
		elif sid.begins_with("guard_"):
			p["bonus_hp"] = float(p.get("bonus_hp", 0.0)) + 18.0
			p["bonus_def"] = float(p.get("bonus_def", 0.0)) + 1.5
			bonus_txt = " (체력+18 · 방어+1.5)"
		else:
			p["bonus_atk"] = float(p.get("bonus_atk", 0.0)) + 5.0
			p["bonus_hp"] = float(p.get("bonus_hp", 0.0)) + 12.0
			bonus_txt = " (공격+5 · 체력+12)"
	recalc_stats(false)
	if next_lv >= 2 and (sid.begins_with("guard_") or sid.begins_with("spirit_")):
		heal_hp(16.0)
	save_game()
	if next_lv == 1:
		return {"ok": true, "msg": "무술 습득 Lv.1 — [%s · %s]" % [str(found_s["branch"]), str(found_s["name"])]}
	var lv_lbl: String = "Lv.3 극의 완성" if next_lv >= 3 else "Lv.2 심화 강화"
	return {"ok": true, "msg": "%s — [%s]%s" % [lv_lbl, str(found_s["name"]), bonus_txt]}

func train_transcendence_mastery() -> Dictionary:
	var p: Dictionary = get_prog()
	var cur_sp: int = int(p.get("sp", 0))
	if cur_sp < 1:
		return {"ok": false, "msg": "SP가 부족합니다! (적 토벌 및 레벨업으로 SP 획득)"}
	p["sp"] = cur_sp - 1
	sp = cur_sp - 1
	mastery_rank += 1
	p["bonus_atk"] = float(p.get("bonus_atk", 0.0)) + 6.0
	p["bonus_hp"] = float(p.get("bonus_hp", 0.0)) + 22.0
	p["bonus_def"] = float(p.get("bonus_def", 0.0)) + 1.0
	p["bonus_crit"] = float(p.get("bonus_crit", 0.0)) + 0.015
	recalc_stats(false)
	heal_hp(22.0)
	save_game()
	return {"ok": true, "msg": "잿빛 초월 단련 +%d 달성 (공격+6 · 체력+22 · 방어+1 · 치명+1.5%%)" % mastery_rank}

func get_arcana_used_cost() -> int:
	var total: int = 0
	for card: Dictionary in ARCANA_CARDS:
		if equipped_arcana.has(str(card["id"])):
			total += int(card["cost"])
	return total

func toggle_arcana(aid: String) -> Dictionary:
	var found_card: Dictionary = {}
	for card: Dictionary in ARCANA_CARDS:
		if str(card["id"]) == aid:
			found_card = card
			break
	if found_card.is_empty():
		return {"ok": false, "msg": "알 수 없는 아르카나 카드입니다."}
	if equipped_arcana.has(aid):
		equipped_arcana.erase(aid)
		recalc_stats(false)
		save_game()
		return {"ok": true, "msg": "아르카나 해제: [%s] (코스트 %d/%d)" % [str(found_card["name"]), get_arcana_used_cost(), ARCANA_MAX_COST]}
	var need: int = int(found_card["cost"])
	if get_arcana_used_cost() + need > ARCANA_MAX_COST:
		return {"ok": false, "msg": "아르카나 코스트 부족! (%d/%d, 필요 %d)" % [get_arcana_used_cost(), ARCANA_MAX_COST, need]}
	equipped_arcana.append(aid)
	recalc_stats(false)
	save_game()
	return {"ok": true, "msg": "아르카나 장착: [%s] (코스트 %d/%d)" % [str(found_card["name"]), get_arcana_used_cost(), ARCANA_MAX_COST]}

var _save_dirty: bool = false
var _save_cooldown: float = 0.0

func _process(delta: float) -> void:
	if _save_cooldown > 0.0:
		_save_cooldown = maxf(0.0, _save_cooldown - minf(delta, 0.05))
	if _save_dirty and _save_cooldown <= 0.0:
		_flush_save_to_disk()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _save_dirty:
		_flush_save_to_disk()

func gain_xp(amount: int) -> bool:
	var p: Dictionary = get_prog()
	p["xp"] = maxi(0, int(p.get("xp", 0)) + maxi(0, amount))
	if int(p.get("xp_to_next", 0)) < 100:
		p["xp_to_next"] = 180
	var leveled: bool = false
	var loop_guard: int = 0
	while int(p["xp"]) >= maxi(100, int(p["xp_to_next"])) and loop_guard < 25:
		loop_guard += 1
		var req_xp: int = maxi(100, int(p["xp_to_next"]))
		p["xp"] = int(p["xp"]) - req_xp
		p["level"] = int(p["level"]) + 1
		p["sp"] = int(p["sp"]) + 1
		p["xp_to_next"] = maxi(120, int(roundf(float(req_xp) * 1.48)))
		leveled = true
	recalc_stats(leveled)
	if leveled:
		save_game()
	return leveled

func rest_at_fairy_well(room_idx: int) -> void:
	has_checkpoint = true
	checkpoint_room = room_idx
	unlocked_shortcuts[str(current_stage)] = true
	potions = max_potions
	recalc_stats(true)
	save_game()

func has_stage_shortcut(stage_num: int) -> bool:
	return bool(unlocked_shortcuts.get(str(stage_num), false))

func roll_fairy_stat_upgrade() -> Dictionary:
	var p: Dictionary = get_prog()
	if int(p.get("sp", 0)) <= 0:
		return {"ok": false, "msg": "SP가 부족합니다! (레벨업으로 SP 획득)"}
	p["sp"] = int(p["sp"]) - 1
	var jackpot: bool = randf() < 0.18
	var mult: float = 2.0 if jackpot else 1.0
	var pool: Array[String] = ["hp", "atk", "spd", "crit", "def"]
	pool.shuffle()
	var chosen: Array[String] = pool.slice(0, 3)
	var parts: Array[String] = []
	for stat_key: String in chosen:
		match stat_key:
			"hp":
				var v: float = roundf(18.0 * mult)
				p["bonus_hp"] = float(p.get("bonus_hp", 0.0)) + v
				parts.append("체력 +%d" % int(v))
			"atk":
				var v: float = roundf(4.0 * mult)
				p["bonus_atk"] = float(p.get("bonus_atk", 0.0)) + v
				parts.append("공격 +%d" % int(v))
			"spd":
				var v: float = roundf(9.0 * mult)
				p["bonus_spd"] = float(p.get("bonus_spd", 0.0)) + v
				parts.append("이속 +%d" % int(v))
			"crit":
				var v: float = 0.025 * mult
				p["bonus_crit"] = float(p.get("bonus_crit", 0.0)) + v
				parts.append("치명 +%.1f%%" % (v * 100.0))
			"def":
				var v: float = roundf(2.0 * mult)
				p["bonus_def"] = float(p.get("bonus_def", 0.0)) + v
				parts.append("방어 +%d" % int(v))
	recalc_stats(true)
	save_game()
	var prefix: String = "[대성공] 요정의 2배 축복: " if jackpot else "요정의 축복: "
	return {"ok": true, "jackpot": jackpot, "msg": prefix + ", ".join(parts)}

func collect_lost_fairy() -> String:
	lost_fairies_found += 1
	recalc_stats(false)
	heal_hp(35.0)
	save_game()
	return "길 잃은 요정 구출! (전 영웅 체력+10, 공격+2 / 총 %d마리)" % lost_fairies_found

func add_material(mat_name: String, count: int = 1) -> void:
	materials[mat_name] = int(materials.get(mat_name, 0)) + count
	save_game()

func collect_relic(r_name: String, atk_b: float, hp_b: float, def_b: float, crit_b: float, spd_b: float = 0.0, res_type: String = "", res_val: int = 0) -> void:
	collected_relics.append(r_name)
	var p: Dictionary = get_prog()
	p["bonus_atk"] = float(p.get("bonus_atk", 0.0)) + atk_b
	p["bonus_hp"] = float(p.get("bonus_hp", 0.0)) + hp_b
	p["bonus_def"] = float(p.get("bonus_def", 0.0)) + def_b
	p["bonus_crit"] = float(p.get("bonus_crit", 0.0)) + crit_b
	p["bonus_spd"] = float(p.get("bonus_spd", 0.0)) + spd_b
	if res_type != "" and res_val > 0:
		add_resistance(res_type, res_val)
	recalc_stats(false)
	if hp_b > 0.0:
		heal_hp(hp_b)
	save_game()

func carve_boss_material(stage_num: int) -> Dictionary:
	var st: Dictionary = get_stage_data(stage_num)
	var is_rare: bool = randf() < 0.28
	var mat_name: String = str(st["rare_mat"]) if is_rare else str(st["normal_mat"])
	add_material(mat_name, 1)
	return {"name": mat_name, "rare": is_rare}

func record_fallen_hero(stage_num: int, pos: Vector2) -> String:
	var h: Dictionary = get_hero()
	var p: Dictionary = get_prog()
	var drop_gold: int = int(floor(float(gold) * 0.45))
	gold -= drop_gold
	var drop_mat: String = ""
	for k_v: Variant in materials.keys():
		var k: String = str(k_v)
		if int(materials[k]) > 0:
			drop_mat = k
			materials[k] = int(materials[k]) - 1
			break
	var legacy_atk: float = roundf(float(p.get("bonus_atk", 0.0)) * 0.5 + float(level) * 1.5)
	var legacy_hp: float = roundf(float(p.get("bonus_hp", 0.0)) * 0.5 + float(level) * 5.0)
	fallen_corpses.append({
		"stage": stage_num,
		"hero_name": str(h["name"]),
		"level": level,
		"x": pos.x, "y": pos.y,
		"gold": drop_gold,
		"mat": drop_mat,
		"legacy_atk": legacy_atk,
		"legacy_hp": legacy_hp
	})
	hero_progress[current_hero_id] = _make_default_progress()
	recalc_stats(true)
	save_game()
	return "%s Lv.%d 전사 — 죽은 자리에 백골 유해가 남았습니다." % [str(h["name"]), level]

func scavenge_corpse(idx: int) -> String:
	if idx < 0 or idx >= fallen_corpses.size():
		return ""
	var c: Dictionary = fallen_corpses[idx]
	fallen_corpses.remove_at(idx)
	var found: Array[String] = []
	var g_amt: int = int(c.get("gold", 0))
	if g_amt > 0 and randf() < 0.85:
		gold += g_amt
		found.append("%dG" % g_amt)
	var mat_name: String = str(c.get("mat", ""))
	if mat_name != "" and randf() < 0.65:
		add_material(mat_name, 1)
		found.append("[%s]" % mat_name)
	if randf() < 0.70:
		var p: Dictionary = get_prog()
		var la: float = float(c.get("legacy_atk", 0.0))
		var lh: float = float(c.get("legacy_hp", 0.0))
		p["bonus_atk"] = float(p.get("bonus_atk", 0.0)) + la
		p["bonus_hp"] = float(p.get("bonus_hp", 0.0)) + lh
		found.append("유산(공+%d, 체+%d)" % [int(la), int(lh)])
	recalc_stats(false)
	save_game()
	if found.is_empty():
		return "%s의 유해에서 부서진 파편만 발견했습니다." % str(c.get("hero_name", "영웅"))
	return "%s의 유품 회수: %s" % [str(c.get("hero_name", "영웅")), ", ".join(found)]

func get_ng_enemy_hp_mult() -> float:
	return 1.0 + float(ng_plus_level) * 0.35

func get_ng_enemy_atk_mult() -> float:
	return 1.0 + float(ng_plus_level) * 0.22

func get_ng_reward_mult() -> float:
	return 1.0 + float(ng_plus_level) * 0.40

func record_combo(c: int) -> void:
	if c > best_combo:
		best_combo = c

func record_finisher(is_ss: bool) -> void:
	finisher_kills += 1
	if is_ss:
		ss_rank_count += 1
	save_game()

func record_clear_time(sec: float) -> void:
	if sec <= 1.0:
		return
	if best_clear_sec <= 0.0 or sec < best_clear_sec:
		best_clear_sec = sec
	save_game()

func record_veil_boss_kill() -> bool:
	veil_boss_kills += 1
	var first_unlock: bool = false
	if not collected_relics.has("황금 면사포의 왕관"):
		collected_relics.append("황금 면사포의 왕관")
		recalc_stats(false)
		first_unlock = true
	save_game()
	return first_unlock

func record_lord_defense() -> bool:
	lord_defenses += 1
	var first_unlock: bool = false
	if not collected_relics.has("군주의 황금 두건"):
		collected_relics.append("군주의 황금 두건")
		recalc_stats(false)
		first_unlock = true
	save_game()
	return first_unlock

func set_ng_plus_level(lv: int) -> bool:
	var target: int = clampi(lv, 0, 5)
	if target > 0 and cleared_stages < 5:
		return false
	if target == ng_plus_level:
		return false
	ng_plus_level = target
	save_game()
	return true

func save_game(force_now: bool = false) -> void:
	# 전투 중 매 킬/골드마다 디스크 동기 쓰기로 프레임이 멈추는 프리징 방지 -> 2.5초 디바운스 저장!
	if force_now or _save_cooldown <= 0.0:
		_flush_save_to_disk()
	else:
		_save_dirty = true

func _flush_save_to_disk() -> void:
	_save_dirty = false
	_save_cooldown = 2.5
	var data: Dictionary = {
		"version": 2,
		"current_hero_id": current_hero_id,
		"current_stage": current_stage,
		"gold": gold,
		"total_kills": total_kills,
		"cleared_stages": cleared_stages,
		"doran_quest_stage": doran_quest_stage,
		"potions": potions,
		"max_potions": max_potions,
		"hero_progress": hero_progress,
		"materials": materials,
		"shop_counts": shop_counts,
		"forged_items": forged_items,
		"collected_relics": collected_relics,
		"resistances": resistances,
		"fallen_corpses": fallen_corpses,
		"lost_fairies_found": lost_fairies_found,
		"unlocked_shortcuts": unlocked_shortcuts,
		"equipped_arcana": equipped_arcana,
		"learned_skills": learned_skills,
		"skill_levels": skill_levels,
		"mastery_rank": mastery_rank,
		"ng_plus_level": ng_plus_level,
		"best_clear_sec": best_clear_sec,
		"best_combo": best_combo,
		"finisher_kills": finisher_kills,
		"ss_rank_count": ss_rank_count,
		"veil_boss_kills": veil_boss_kills,
		"lord_defenses": lord_defenses,
		"equipped_gear": equipped_gear,
		"hero_equipped_gear": hero_equipped_gear,
		"inventory_items": inventory_items,
		"gear_uid_seq": gear_uid_seq,
		"seen_story_ids": seen_story_ids,
		"boss_rush_best_sec": boss_rush_best_sec,
		"boss_rush_clears": boss_rush_clears,
		"seen_enemies": seen_enemies,
		"onboarding_done": onboarding_done
	}
	var json_str: String = JSON.stringify(data, "\t")
	var slot_path: String = get_slot_path(active_save_slot)
	var f: FileAccess = FileAccess.open(slot_path, FileAccess.WRITE)
	if f != null:
		f.store_string(json_str)
	# Steam Cloud 자동 미러 동기화!
	var sb: Node = get_node_or_null("/root/SteamBridge")
	if sb != null and sb.has_method("cloud_write_json"):
		sb.call("cloud_write_json", "save_slot_%d.json" % active_save_slot, json_str)

func load_game(slot_override: int = -1) -> bool:
	_migrate_legacy_save_if_needed()
	if slot_override >= 0:
		active_save_slot = clampi(slot_override, 0, SAVE_SLOT_COUNT - 1)
	if not has_save_slot(active_save_slot):
		return false
	var f: FileAccess = FileAccess.open(get_slot_path(active_save_slot), FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return false
	var data: Dictionary = parsed as Dictionary
	_reset_state_in_memory()

	var loaded_hero: String = str(data.get("current_hero_id", "paladin"))
	current_hero_id = loaded_hero if HEROES.has(loaded_hero) else "paladin"
	current_stage = clampi(int(data.get("current_stage", 1)), 1, STAGES.size())
	gold = maxi(0, int(data.get("gold", 120)))
	total_kills = maxi(0, int(data.get("total_kills", 0)))
	cleared_stages = clampi(int(data.get("cleared_stages", 0)), 0, STAGES.size())
	doran_quest_stage = clampi(int(data.get("doran_quest_stage", 0)), 0, 3)
	max_potions = maxi(3, int(data.get("max_potions", 3)))
	potions = clampi(int(data.get("potions", max_potions)), 0, max_potions)

	var hp_v: Variant = data.get("hero_progress", {})
	if hp_v is Dictionary:
		var hp_dict: Dictionary = hp_v as Dictionary
		for k_v: Variant in hp_dict.keys():
			var k: String = str(k_v)
			if HEROES.has(k) and hp_dict[k] is Dictionary:
				hero_progress[k] = (hp_dict[k] as Dictionary).duplicate(true)

	var mat_v: Variant = data.get("materials", {})
	if mat_v is Dictionary:
		materials = (mat_v as Dictionary).duplicate(true)

	var sc_v: Variant = data.get("shop_counts", {})
	if sc_v is Dictionary:
		shop_counts = (sc_v as Dictionary).duplicate(true)

	var fi_v: Variant = data.get("forged_items", [])
	if fi_v is Array:
		forged_items.clear()
		for item_v: Variant in (fi_v as Array):
			forged_items.append(str(item_v))

	var cr_v: Variant = data.get("collected_relics", [])
	if cr_v is Array:
		collected_relics.clear()
		for rel_v: Variant in (cr_v as Array):
			collected_relics.append(str(rel_v))

	var res_v: Variant = data.get("resistances", {})
	if res_v is Dictionary:
		var res_dict: Dictionary = res_v as Dictionary
		for rk: String in ["heat", "cold", "curse"]:
			resistances[rk] = clampi(int(res_dict.get(rk, 0)), 0, 100)

	var fc_v: Variant = data.get("fallen_corpses", [])
	if fc_v is Array:
		fallen_corpses.clear()
		for c_v: Variant in (fc_v as Array):
			if c_v is Dictionary:
				fallen_corpses.append((c_v as Dictionary).duplicate(true))

	lost_fairies_found = maxi(0, int(data.get("lost_fairies_found", 0)))
	var ss_v: Variant = data.get("seen_story_ids", [])
	if ss_v is Array:
		seen_story_ids.clear()
		for st_v: Variant in (ss_v as Array):
			seen_story_ids.append(str(st_v))
	var us_v: Variant = data.get("unlocked_shortcuts", {})
	if us_v is Dictionary:
		unlocked_shortcuts = (us_v as Dictionary).duplicate(true)
	var ea_v: Variant = data.get("equipped_arcana", ["ember_oath", "master_counter"])
	if ea_v is Array:
		equipped_arcana.clear()
		for a_v: Variant in (ea_v as Array):
			equipped_arcana.append(str(a_v))
	var ls_v: Variant = data.get("learned_skills", [])
	if ls_v is Array:
		learned_skills.clear()
		for s_v: Variant in (ls_v as Array):
			learned_skills.append(str(s_v))
	var sl_v: Variant = data.get("skill_levels", {})
	skill_levels.clear()
	if sl_v is Dictionary:
		for sk_k: Variant in (sl_v as Dictionary).keys():
			skill_levels[str(sk_k)] = clampi(int((sl_v as Dictionary)[sk_k]), 0, 3)
	for legacy_sid: String in learned_skills:
		if not skill_levels.has(legacy_sid):
			skill_levels[legacy_sid] = 1
	mastery_rank = maxi(0, int(data.get("mastery_rank", 0)))
	ng_plus_level = clampi(int(data.get("ng_plus_level", 0)), 0, 5)
	best_clear_sec = maxf(0.0, float(data.get("best_clear_sec", 0.0)))
	best_combo = maxi(0, int(data.get("best_combo", 0)))
	finisher_kills = maxi(0, int(data.get("finisher_kills", 0)))
	boss_rush_best_sec = maxf(0.0, float(data.get("boss_rush_best_sec", 0.0)))
	boss_rush_clears = maxi(0, int(data.get("boss_rush_clears", 0)))
	var se_v: Variant = data.get("seen_enemies", {})
	seen_enemies = (se_v as Dictionary).duplicate(true) if (se_v is Dictionary) else {}
	var ob_v: Variant = data.get("onboarding_done", {})
	onboarding_done = (ob_v as Dictionary).duplicate(true) if (ob_v is Dictionary) else {}
	ss_rank_count = maxi(0, int(data.get("ss_rank_count", 0)))
	veil_boss_kills = maxi(0, int(data.get("veil_boss_kills", 0)))
	lord_defenses = maxi(0, int(data.get("lord_defenses", 0)))
	gear_uid_seq = maxi(100, int(data.get("gear_uid_seq", 100)))
	var heg_v: Variant = data.get("hero_equipped_gear", {})
	if heg_v is Dictionary:
		hero_equipped_gear = (heg_v as Dictionary).duplicate(true)
	var eg_v: Variant = data.get("equipped_gear", {})
	if eg_v is Dictionary and not (eg_v as Dictionary).is_empty():
		equipped_gear = (eg_v as Dictionary).duplicate(true)
		hero_equipped_gear[current_hero_id] = equipped_gear.duplicate(true)
	elif hero_equipped_gear.has(current_hero_id) and hero_equipped_gear[current_hero_id] is Dictionary:
		equipped_gear = (hero_equipped_gear[current_hero_id] as Dictionary).duplicate(true)
	var inv_v: Variant = data.get("inventory_items", [])
	if inv_v is Array:
		inventory_items.clear()
		for iv_i: Variant in (inv_v as Array):
			if iv_i is Dictionary:
				inventory_items.append((iv_i as Dictionary).duplicate(true))
	_ensure_all_hero_progress()
	recalc_stats(true)
	return true

func _is_accessory_slot(slot: String) -> bool:
	return slot == "amulet" or slot == "ring" or slot == "ring1" or slot == "ring2" or slot == "belt"

func _make_gear(gid: String, gname: String, slot: String, icon_k: String, rarity: String, enchant: int, g_atk: float, g_def: float, g_hp: float, g_spd: float, g_crit: float, desc: String, r_heat: int = 0, r_cold: int = 0, r_curse: int = 0, req_hero: String = "all") -> Dictionary:
	gear_uid_seq += 1
	var final_req: String = "all" if _is_accessory_slot(slot) else req_hero
	return {
		"uid": gear_uid_seq, "id": gid, "name": gname, "slot": slot, "icon": icon_k,
		"rarity": rarity, "enchant": enchant, "req_hero": final_req,
		"atk": g_atk, "def": g_def, "hp": g_hp, "spd": g_spd, "crit": g_crit,
		"res_heat": r_heat, "res_cold": r_cold, "res_curse": r_curse, "desc": desc
	}

func can_hero_equip_item(it: Dictionary, hid: String = "") -> bool:
	var h_chk: String = current_hero_id if hid == "" else hid
	var sl: String = str(it.get("slot", "weapon"))
	if _is_accessory_slot(sl):
		return true
	var req: String = str(it.get("req_hero", "all"))
	return req == "all" or req == "" or req == h_chk

func get_gear_req_short(it: Dictionary) -> String:
	var sl: String = str(it.get("slot", "weapon"))
	if _is_accessory_slot(sl):
		return "공용"
	var req: String = str(it.get("req_hero", "all"))
	return str(HERO_CLASS_SHORT.get(req, "공용"))

func get_gear_req_label(it: Dictionary) -> String:
	var sl: String = str(it.get("slot", "weapon"))
	if _is_accessory_slot(sl):
		return "전 클래스 공용 (악세사리)"
	var req: String = str(it.get("req_hero", "all"))
	if req == "all" or req == "" or not HEROES.has(req):
		return "전 클래스 공용"
	return "%s 전용" % str((HEROES[req] as Dictionary).get("name", req))

func _build_class_starter_gear(hid: String) -> Dictionary:
	# 7인 영웅 클래스별 고유 기본 장비 (디아블로/POE식 점진 성장 시작점!)
	match hid:
		"berserker":
			return {
				"weapon": _make_gear("st_ber_w", "광전사의 무쇠 쌍도끼", "weapon", "eq_weapon", "일반", 0, 4.0, 0.0, 0.0, 0.0, 0.02, "드워프 광전사 전용 무쇠 쌍도끼.", 0, 0, 0, "berserker"),
				"helm": _make_gear("st_ber_h", "야만 뿔 철투구", "helm", "eq_helm", "일반", 0, 0.0, 1.0, 10.0, 0.0, 0.0, "드워프 광전사 전용 뿔 투구.", 0, 0, 0, "berserker"),
				"armor": _make_gear("st_ber_a", "거친 사슬 전투갑", "armor", "eq_armor", "일반", 0, 0.0, 2.0, 14.0, 0.0, 0.0, "드워프 광전사 전용 사슬 갑옷.", 0, 0, 0, "berserker")
			}
		"cleric":
			return {
				"weapon": _make_gear("st_cle_w", "수습 사제의 철제 메이스", "weapon", "eq_weapon", "일반", 0, 3.0, 0.0, 4.0, 0.0, 0.01, "전투 성직자 전용 축복의 메이스.", 0, 0, 0, "cleric"),
				"armor": _make_gear("st_cle_a", "여명 성직자 법의", "armor", "eq_armor", "일반", 0, 0.0, 2.0, 14.0, 0.0, 0.0, "전투 성직자 전용 신성 법의.", 0, 0, 8, "cleric"),
				"shield": _make_gear("st_cle_s", "신성 원형 방패", "shield", "eq_shield", "일반", 0, 0.0, 2.0, 10.0, 0.0, 0.0, "전투 성직자 전용 소형 방패.", 0, 0, 0, "cleric")
			}
		"elf":
			return {
				"weapon": _make_gear("st_elf_w", "숲 정찰병의 물푸레 활", "weapon", "eq_weapon", "일반", 0, 4.0, 0.0, 0.0, 4.0, 0.02, "엘프 궁수 전용 경량 장궁.", 0, 0, 0, "elf"),
				"cloak": _make_gear("st_elf_c", "나뭇잎 위장 망토", "cloak", "eq_cloak", "일반", 0, 0.0, 1.0, 8.0, 6.0, 0.01, "엘프 궁수 전용 정찰 망토.", 0, 0, 0, "elf"),
				"boots": _make_gear("st_elf_b", "바람걸음 가죽 부츠", "boots", "eq_boots", "일반", 0, 0.0, 1.0, 6.0, 8.0, 0.0, "엘프 궁수 전용 사냥 부츠.", 0, 0, 0, "elf")
			}
		"mage":
			return {
				"weapon": _make_gear("st_mag_w", "견습 마도사의 수정 지팡이", "weapon", "eq_weapon", "일반", 0, 4.0, 0.0, 0.0, 0.0, 0.02, "대마법사 전용 비전 지팡이.", 0, 0, 0, "mage"),
				"helm": _make_gear("st_mag_h", "별빛 고깔 모자", "helm", "eq_helm", "일반", 0, 1.0, 1.0, 6.0, 0.0, 0.01, "대마법사 전용 마법 모자.", 0, 0, 8, "mage"),
				"armor": _make_gear("st_mag_a", "비전 견습 로브", "armor", "eq_armor", "일반", 0, 1.0, 1.0, 10.0, 0.0, 0.0, "대마법사 전용 마력 로브.", 6, 6, 0, "mage")
			}
		"druid":
			return {
				"weapon": _make_gear("st_dru_w", "참나무 룬 지팡이", "weapon", "eq_weapon", "일반", 0, 3.0, 0.0, 6.0, 0.0, 0.01, "대드루이드 전용 자연 룬지팡이.", 0, 0, 0, "druid"),
				"armor": _make_gear("st_dru_a", "이끼 엮은 가죽 갑옷", "armor", "eq_armor", "일반", 0, 0.0, 2.0, 12.0, 4.0, 0.0, "대드루이드 전용 숲 가죽갑옷.", 0, 8, 0, "druid"),
				"cloak": _make_gear("st_dru_c", "야수의 모피 망토", "cloak", "eq_cloak", "일반", 0, 0.0, 1.0, 10.0, 4.0, 0.0, "대드루이드 전용 모피 망토.", 0, 8, 0, "druid")
			}
		"necromancer":
			return {
				"weapon": _make_gear("st_nec_w", "창백한 망자의 낫", "weapon", "eq_weapon", "일반", 0, 4.0, 0.0, 0.0, 0.0, 0.02, "네크로맨서 전용 영혼 수확 낫.", 0, 0, 10, "necromancer"),
				"helm": _make_gear("st_nec_h", "사령술사의 검은 두건", "helm", "eq_helm", "일반", 0, 1.0, 1.0, 6.0, 0.0, 0.01, "네크로맨서 전용 저주 두건.", 0, 0, 12, "necromancer"),
				"armor": _make_gear("st_nec_a", "뼈 장식 흑요 로브", "armor", "eq_armor", "일반", 0, 1.0, 1.0, 10.0, 0.0, 0.0, "네크로맨서 전용 사령 로브.", 0, 0, 12, "necromancer")
			}
		_:
			return {
				"weapon": _make_gear("st_pal_w", "여명 기사단의 철검", "weapon", "eq_weapon", "일반", 0, 3.0, 0.0, 0.0, 0.0, 0.01, "성기사 전용 기사단 제식 장검.", 0, 0, 0, "paladin"),
				"helm": _make_gear("st_pal_h", "수습 기사 철투구", "helm", "eq_helm", "일반", 0, 0.0, 1.0, 8.0, 0.0, 0.0, "성기사 전용 강철 투구.", 0, 0, 0, "paladin"),
				"armor": _make_gear("st_pal_a", "흑철 수습 경갑", "armor", "eq_armor", "일반", 0, 0.0, 2.0, 14.0, 0.0, 0.0, "성기사 전용 흑철 판금 경갑.", 0, 0, 0, "paladin"),
				"shield": _make_gear("st_pal_s", "기사단 원형 방패", "shield", "eq_shield", "일반", 0, 0.0, 2.0, 10.0, 0.0, 0.0, "성기사 전용 방패.", 0, 0, 0, "paladin")
			}

func _init_starter_gear() -> void:
	hero_equipped_gear.clear()
	for hid_s: String in HERO_ORDER:
		hero_equipped_gear[hid_s] = _build_class_starter_gear(hid_s)
	equipped_gear = (hero_equipped_gear[current_hero_id] as Dictionary).duplicate(true)
	inventory_items = [
		_make_gear("starter_ring", "낡은 청동 반지", "ring", "eq_ring", "일반", 0, 2.0, 0.0, 6.0, 0.0, 0.01, "전 클래스 공용으로 착용 가능한 기본 반지.", 0, 0, 5, "all")
	]

func populate_sample_lineage_gear() -> void:
	# 샘플 모드: 디아블로식 점진 성장 감각 + 클래스 전용/타클래스 드랍/전클래스 공용 악세사리 모두 체험!
	equipped_gear = {
		"weapon": _make_gear("samp_sword", "성기사의 불꽃 장검", "weapon", "eq_weapon", "영웅", 3, 8.0, 0.0, 8.0, 0.0, 0.03, "성기사 전용 정예 장검. 주문서로 점진 강화 가능!", 10, 0, 0, "paladin"),
		"helm": _make_gear("samp_helm", "기사단 강철 투구", "helm", "eq_helm", "희귀", 2, 0.0, 3.0, 16.0, 0.0, 0.01, "성기사 전용 정예 투구.", 0, 0, 10, "paladin"),
		"armor": _make_gear("samp_armor", "흑요석 성기사 판금갑", "armor", "eq_armor", "영웅", 2, 0.0, 4.0, 24.0, 0.0, 0.0, "성기사 전용 판금 갑옷.", 15, 10, 0, "paladin"),
		"cloak": _make_gear("samp_cloak", "여명 기사 망토", "cloak", "eq_cloak", "희귀", 1, 0.0, 2.0, 12.0, 6.0, 0.0, "성기사 전용 수호 망토.", 10, 10, 10, "paladin"),
		"shield": _make_gear("samp_shield", "태양 가시 방패", "shield", "eq_shield", "희귀", 2, 1.0, 3.0, 16.0, 0.0, 0.0, "성기사 전용 원형 가시 방패.", 0, 0, 0, "paladin"),
		"gloves": _make_gear("samp_gloves", "강철 기사 건틀릿", "gloves", "eq_gloves", "일반", 1, 2.0, 1.0, 8.0, 0.0, 0.02, "성기사 전용 강철 건틀릿.", 0, 0, 0, "paladin"),
		"ring1": _make_gear("samp_ring1", "푸른 마력의 반지", "ring", "eq_ring", "희귀", 1, 3.0, 1.0, 10.0, 0.0, 0.02, "전 클래스 공용 악세사리 반지.", 0, 10, 10, "all"),
		"boots": _make_gear("samp_boots", "기사단 철제 부츠", "boots", "eq_boots", "일반", 1, 0.0, 1.0, 8.0, 8.0, 0.0, "성기사 전용 철제 부츠.", 0, 0, 0, "paladin")
	}
	hero_equipped_gear[current_hero_id] = equipped_gear.duplicate(true)
	inventory_items = [
		_make_gear("bag_amulet", "불씨의 진홍 목걸이", "amulet", "eq_amulet", "영웅", 0, 5.0, 1.0, 18.0, 0.0, 0.03, "전 클래스 누구나 착용 가능한 악세사리 목걸이!", 15, 0, 10, "all"),
		_make_gear("bag_belt", "강철 전사의 허리띠", "belt", "eq_belt", "희귀", 0, 2.0, 2.0, 18.0, 0.0, 0.01, "전 클래스 공용 악세사리 허리띠.", 0, 0, 0, "all"),
		_make_gear("bag_mage_w", "성운 대마법사의 지팡이", "weapon", "eq_weapon", "전설", 0, 11.0, 0.0, 12.0, 0.0, 0.05, "대마법사 리아 전용 전설 무기! (타 클래스 드랍 예시)", 15, 15, 0, "mage"),
		_make_gear("bag_ber_a", "용혈 광전사의 전투갑", "armor", "eq_armor", "영웅", 0, 2.0, 4.0, 28.0, 0.0, 0.02, "드워프 광전사 토린 전용 영웅 갑옷! (타 클래스 드랍 예시)", 20, 0, 0, "berserker"),
		_make_gear("bag_pal_w2", "서리 성기사의 은검", "weapon", "eq_weapon", "희귀", 1, 6.0, 1.0, 6.0, 4.0, 0.03, "성기사 레온 전용 설산의 은검.", 0, 15, 0, "paladin")
	]
	recalc_stats(true)

func get_gear_effective_stats(it: Dictionary) -> Dictionary:
	# 디아블로/POE식 점진적 강화 곡선 (+1당 과도한 폭증 방지 -> 천천히 체감되는 성장!)
	var enc: int = maxi(0, int(it.get("enchant", 0)))
	var sl: String = str(it.get("slot", "weapon"))
	var e_atk: float = float(it.get("atk", 0.0))
	var e_def: float = float(it.get("def", 0.0))
	var e_hp: float = float(it.get("hp", 0.0))
	var e_spd: float = float(it.get("spd", 0.0))
	var e_crit: float = float(it.get("crit", 0.0))
	if sl == "weapon":
		e_atk += float(enc) * 1.5
		e_crit += float(enc) * 0.005
	elif _is_accessory_slot(sl):
		e_atk += float(enc) * 1.0
		e_hp += float(enc) * 4.0
		e_crit += float(enc) * 0.005
	else:
		e_def += float(enc) * 1.0
		e_hp += float(enc) * 5.0
	return {"atk": e_atk, "def": e_def, "hp": e_hp, "spd": e_spd, "crit": e_crit}

func get_gear_display_name(it: Dictionary) -> String:
	var enc: int = int(it.get("enchant", 0))
	return ("+%d " % enc if enc > 0 else "") + str(it.get("name", "장비"))

func equip_inventory_item(inv_idx: int) -> Dictionary:
	if inv_idx < 0 or inv_idx >= inventory_items.size():
		return {"ok": false, "msg": "잘못된 아이템입니다."}
	var item: Dictionary = inventory_items[inv_idx]
	if not can_hero_equip_item(item, current_hero_id):
		return {"ok": false, "msg": "[%s] 전용 장비입니다. 선술집에서 영웅 교체 후 장착하세요." % get_gear_req_label(item)}
	var raw_slot: String = str(item.get("slot", "weapon"))
	var target_slot: String = raw_slot
	if raw_slot == "ring":
		if not equipped_gear.has("ring1"):
			target_slot = "ring1"
		elif not equipped_gear.has("ring2"):
			target_slot = "ring2"
		else:
			target_slot = "ring1"
	inventory_items.remove_at(inv_idx)
	if equipped_gear.has(target_slot) and equipped_gear[target_slot] is Dictionary:
		inventory_items.append(equipped_gear[target_slot] as Dictionary)
	equipped_gear[target_slot] = item
	hero_equipped_gear[current_hero_id] = equipped_gear.duplicate(true)
	recalc_stats(false)
	save_game()
	return {"ok": true, "slot": target_slot, "msg": "[%s] 장착 완료" % get_gear_display_name(item)}

func unequip_slot(slot_key: String) -> Dictionary:
	if not equipped_gear.has(slot_key) or not (equipped_gear[slot_key] is Dictionary):
		return {"ok": false, "msg": "비어 있는 슬롯입니다."}
	if inventory_items.size() >= 16:
		return {"ok": false, "msg": "가방이 가득 찼습니다! (최대 16칸)"}
	var item: Dictionary = equipped_gear[slot_key] as Dictionary
	equipped_gear.erase(slot_key)
	hero_equipped_gear[current_hero_id] = equipped_gear.duplicate(true)
	inventory_items.append(item)
	recalc_stats(false)
	save_game()
	return {"ok": true, "msg": "[%s] 장착을 해제했습니다." % get_gear_display_name(item)}

func enchant_equipped_slot(slot_key: String) -> Dictionary:
	if not equipped_gear.has(slot_key) or not (equipped_gear[slot_key] is Dictionary):
		return {"ok": false, "msg": "강화할 장비가 장착되어 있지 않습니다."}
	var item: Dictionary = equipped_gear[slot_key] as Dictionary
	var enc: int = int(item.get("enchant", 0))
	if enc >= 9:
		return {"ok": false, "msg": "이미 최고 강화(+9)에 도달한 신화 장비입니다!"}
	var cost: int = 90 + enc * 75
	if gold < cost:
		return {"ok": false, "msg": "강화 주문서 골드가 부족합니다! (필요: %dG / 보유: %dG)" % [cost, gold]}
	gold -= cost
	var rate: float = 1.0 if enc < 4 else (0.72 if enc < 6 else (0.50 if enc < 8 else 0.34))
	var ok_roll: bool = randf() <= rate
	if ok_roll:
		item["enchant"] = enc + 1
		hero_equipped_gear[current_hero_id] = equipped_gear.duplicate(true)
		recalc_stats(false)
		save_game()
		return {"ok": true, "success": true, "msg": "강화 성공 — [%s] 달성" % get_gear_display_name(item)}
	save_game()
	return {"ok": true, "success": false, "msg": "주문서 빛이 흩어졌습니다... (장비 보호 유지 · 현재 +%d)" % enc}

func has_unique_mod(mod_id: String) -> bool:
	for sl_v: Variant in equipped_gear.keys():
		var it_v: Variant = equipped_gear[sl_v]
		if it_v is Dictionary and str((it_v as Dictionary).get("unique_mod", "")) == mod_id:
			return true
	return false

func roll_poe_unique_item(forced_idx: int = -1) -> Dictionary:
	var idx: int = forced_idx if (forced_idx >= 0 and forced_idx < POE_UNIQUE_ITEMS.size()) else (randi() % POE_UNIQUE_ITEMS.size())
	var u: Dictionary = POE_UNIQUE_ITEMS[idx]
	var g: Dictionary = _make_gear(
		"uniq_" + str(gear_uid_seq) + "_" + str(u["id"]),
		str(u["name"]), str(u["slot"]), str(u["icon"]), "고유", 0,
		float(u["atk"]), float(u["def"]), float(u["hp"]), float(u["spd"]), float(u["crit"]),
		str(u["desc"]), int(u["rh"]), int(u["rc"]), int(u["rk"]), str(u["req"])
	)
	g["unique_mod"] = str(u["mod"])
	return g

func roll_diablo_gear_drop(stage_num: int, source: String = "mob") -> Dictionary:
	# 디아블로 / POE 2 스타일 크로스 클래스 랜덤 장비 + 고유(Unique) 신화 아이템 드랍!
	var u_chance: float = 0.18 if source == "boss" else (0.09 if source == "elite" else 0.025)
	if randf() < u_chance:
		return roll_poe_unique_item()
	var r_roll: float = randf()
	var rarity: String = "일반"
	if source == "boss":
		rarity = "전설" if r_roll < 0.09 else ("영웅" if r_roll < 0.35 else ("희귀" if r_roll < 0.80 else "일반"))
	elif source == "elite":
		rarity = "전설" if r_roll < 0.05 else ("영웅" if r_roll < 0.21 else ("희귀" if r_roll < 0.60 else "일반"))
	else:
		rarity = "전설" if r_roll < 0.025 else ("영웅" if r_roll < 0.12 else ("희귀" if r_roll < 0.40 else "일반"))

	var is_acc: bool = randf() < 0.28
	var slot: String = "ring"
	var icon_k: String = "eq_ring"
	var req_h: String = "all"
	if is_acc:
		var acc_slots: Array[String] = ["ring", "amulet", "belt"]
		slot = acc_slots[randi() % acc_slots.size()]
		icon_k = "eq_" + slot
		req_h = "all"
	else:
		var gear_slots: Array[String] = ["weapon", "helm", "armor", "cloak", "shield", "gloves", "boots"]
		slot = gear_slots[randi() % gear_slots.size()]
		icon_k = "eq_" + slot
		req_h = HERO_ORDER[randi() % HERO_ORDER.size()]

	var r_mult: float = 1.0 if rarity == "일반" else (1.55 if rarity == "희귀" else (2.25 if rarity == "영웅" else 3.15))
	var st_bonus: float = float(maxi(0, stage_num - 1)) * 0.22
	var tier_sc: float = r_mult * (1.0 + st_bonus)

	var g_atk: float = 0.0
	var g_def: float = 0.0
	var g_hp: float = 0.0
	var g_spd: float = 0.0
	var g_crit: float = 0.0
	var r_heat: int = 0
	var r_cold: int = 0
	var r_curse: int = 0
	match slot:
		"weapon":
			g_atk = roundf(randf_range(3.0, 4.5) * tier_sc)
			g_crit = snappedf(0.01 * r_mult, 0.01)
		"armor":
			g_def = roundf(randf_range(1.6, 2.5) * tier_sc)
			g_hp = roundf(randf_range(10.0, 15.0) * tier_sc)
		"helm":
			g_def = roundf(randf_range(1.0, 1.8) * tier_sc)
			g_hp = roundf(randf_range(7.0, 11.0) * tier_sc)
		"shield":
			g_def = roundf(randf_range(1.5, 2.3) * tier_sc)
			g_hp = roundf(randf_range(8.0, 12.0) * tier_sc)
		"cloak":
			g_def = roundf(randf_range(1.0, 1.6) * tier_sc)
			g_spd = roundf(randf_range(3.0, 6.0) * r_mult)
			r_heat = int(roundf(5.0 * r_mult))
			r_cold = int(roundf(5.0 * r_mult))
		"gloves":
			g_atk = roundf(randf_range(1.5, 2.6) * tier_sc)
			g_crit = snappedf(0.01 * r_mult, 0.01)
		"boots":
			g_def = roundf(randf_range(0.8, 1.4) * tier_sc)
			g_spd = roundf(randf_range(5.0, 8.0) * r_mult)
		"amulet":
			g_atk = roundf(randf_range(1.8, 3.0) * tier_sc)
			g_hp = roundf(randf_range(8.0, 13.0) * tier_sc)
			r_curse = int(roundf(6.0 * r_mult))
		"belt":
			g_def = roundf(randf_range(1.0, 1.8) * tier_sc)
			g_hp = roundf(randf_range(10.0, 16.0) * tier_sc)
		_:
			g_atk = roundf(randf_range(1.6, 2.6) * tier_sc)
			g_crit = snappedf(0.01 * r_mult, 0.01)

	var prefix_map: Dictionary = {
		"일반": ["낡은", "수습", "철제", "무쇠"],
		"희귀": ["정예", "서리", "화염", "비전"],
		"영웅": ["군주의", "흑요석", "성광의", "심연의"],
		"전설": ["고대 적룡의", "일곱 번째 불씨의", "불멸 군주의"]
	}
	var p_arr: Array = prefix_map.get(rarity, ["철제"]) as Array
	var pref: String = str(p_arr[randi() % p_arr.size()])
	var base_n: String = str(EQUIP_SLOT_NAMES.get(slot, "장비"))
	if slot == "weapon":
		var w_map: Dictionary = {
			"paladin": "성검", "berserker": "쌍도끼", "cleric": "성광 메이스",
			"elf": "장궁", "mage": "비전 지팡이", "druid": "룬 지팡이", "necromancer": "망자의 낫"
		}
		base_n = str(w_map.get(req_h, "무기"))
	elif slot == "armor":
		var a_map: Dictionary = {
			"paladin": "판금갑옷", "berserker": "야만 전투갑", "cleric": "신성 법의",
			"elf": "정찰 경갑", "mage": "마도사 로브", "druid": "자연 가죽갑", "necromancer": "사령 로브"
		}
		base_n = str(a_map.get(req_h, "갑옷"))
	var cls_tag: String = str(HERO_CLASS_SHORT.get(req_h, ""))
	var full_name: String = ("%s %s %s" % [pref, cls_tag, base_n]) if (not is_acc and cls_tag != "") else ("%s %s" % [pref, base_n])
	var desc_s: String = "전 클래스 공용 악세사리입니다." if is_acc else ("%s 전용 [%s] 등급 장비입니다." % [str((HEROES[req_h] as Dictionary).get("name", req_h)), rarity])
	return _make_gear("drop_" + str(gear_uid_seq), full_name, slot, icon_k, rarity, 0, g_atk, g_def, g_hp, g_spd, g_crit, desc_s, r_heat, r_cold, r_curse, req_h)

func add_gear_drop_from_relic(r_name: String, rarity: String, g_atk: float, g_hp: float, g_def: float, g_crit: float, req_h: String = "") -> Dictionary:
	if inventory_items.size() >= 16:
		return {}
	var slot: String = "ring"
	var icon_k: String = "eq_ring"
	if r_name.find("검") >= 0 or r_name.find("도끼") >= 0 or r_name.find("창") >= 0 or r_name.find("활") >= 0 or r_name.find("지팡이") >= 0 or r_name.find("낫") >= 0 or r_name.find("메이스") >= 0:
		slot = "weapon"; icon_k = "eq_weapon"
	elif r_name.find("투구") >= 0 or r_name.find("왕관") >= 0 or r_name.find("두건") >= 0:
		slot = "helm"; icon_k = "eq_helm"
	elif r_name.find("갑") >= 0 or r_name.find("흉갑") >= 0 or r_name.find("비늘") >= 0 or r_name.find("로브") >= 0 or r_name.find("법의") >= 0:
		slot = "armor"; icon_k = "eq_armor"
	elif r_name.find("망토") >= 0 or r_name.find("외투") >= 0:
		slot = "cloak"; icon_k = "eq_cloak"
	elif r_name.find("방패") >= 0 or r_name.find("성배") >= 0:
		slot = "shield"; icon_k = "eq_shield"
	elif r_name.find("장갑") >= 0 or r_name.find("건틀릿") >= 0 or r_name.find("팔찌") >= 0:
		slot = "gloves"; icon_k = "eq_gloves"
	elif r_name.find("부츠") >= 0 or r_name.find("신발") >= 0 or r_name.find("각반") >= 0:
		slot = "boots"; icon_k = "eq_boots"
	elif r_name.find("목걸이") >= 0 or r_name.find("부적") >= 0 or r_name.find("인장") >= 0 or r_name.find("심장") >= 0:
		slot = "amulet"; icon_k = "eq_amulet"
	elif r_name.find("허리띠") >= 0 or r_name.find("벨트") >= 0:
		slot = "belt"; icon_k = "eq_belt"
	var final_req: String = "all" if _is_accessory_slot(slot) else (req_h if req_h != "" else HERO_ORDER[randi() % HERO_ORDER.size()])
	var item: Dictionary = _make_gear("drop_" + str(gear_uid_seq), r_name, slot, icon_k, rarity, 0, maxf(0.0, g_atk * 0.55), maxf(0.0, g_def * 0.55), maxf(0.0, g_hp * 0.55), 0.0, maxf(0.0, g_crit * 0.6), "심연에서 획득한 [%s] 등급 장비입니다." % rarity, 0, 0, 0, final_req)
	inventory_items.append(item)
	return item
