class_name HadesData
extends RefCounted

# ==============================================================================
# 《일곱 번째 불씨》 Hades-Style Roguelite Core Data Registry
# - 7 Heroes with distinct Attack / Special / Cast / Speed profiles
# - 5 Patron Gods (Ignis, Astra, Glacia, Umbra, Solaris) & 25 Boons
# - 5 Isometric Regions & 5 Multi-phase Bosses
# - Mirror of Embers Meta Upgrades
# ==============================================================================

const RARITIES: Array[Dictionary] = [
	{"id": "common", "name": "일반", "mult": 1.0, "col": Color(0.84, 0.86, 0.90), "weight": 58},
	{"id": "rare", "name": "희귀", "mult": 1.32, "col": Color(0.32, 0.72, 1.0), "weight": 28},
	{"id": "epic", "name": "영웅", "mult": 1.65, "col": Color(0.76, 0.42, 1.0), "weight": 11},
	{"id": "heroic", "name": "신화", "mult": 2.05, "col": Color(1.0, 0.56, 0.20), "weight": 3}
]

static func get_heroes() -> Array[Dictionary]:
	return [
		{
			"id": "paladin",
			"name": "성기사 레온",
			"title": "태양의 대검",
			"desc": "넓은 대검 3연격과 방패 돌진 특수기를 갖춘 균형형 근접 전사",
			"hp": 115,
			"speed": 310.0,
			"atk_dmg": 24.0,
			"atk_range": 106.0,
			"atk_arc": 1.65,
			"atk_cd": 0.28,
			"spec_dmg": 44.0,
			"spec_cd": 1.15,
			"spec_kind": "shield_throw",
			"spec_name": "방패 투척",
			"ranged_basic": false,
			"col": Color(1.0, 0.84, 0.38),
			"anim_prefix": "paladin",
			"icon": "res://assets/art/icons/hero_paladin.png"
		},
		{
			"id": "berserker",
			"name": "광전사 토린",
			"title": "잿빛 쌍도끼",
			"desc": "묵직한 파괴력과 회전 베기 특수기로 적진을 찢는 고화력 전사",
			"hp": 125,
			"speed": 300.0,
			"atk_dmg": 30.0,
			"atk_range": 98.0,
			"atk_arc": 1.90,
			"atk_cd": 0.34,
			"spec_dmg": 58.0,
			"spec_cd": 1.35,
			"spec_kind": "whirl_slam",
			"spec_name": "대지 분쇄",
			"ranged_basic": false,
			"col": Color(1.0, 0.38, 0.22),
			"anim_prefix": "berserker",
			"icon": "res://assets/art/icons/hero_berserker.png"
		},
		{
			"id": "cleric",
			"name": "전투 성직자 세라",
			"title": "심판의 철퇴",
			"desc": "성광 충격파 특수기로 주변 적을 밀어내고 안정적인 전투를 이끄는 성직자",
			"hp": 110,
			"speed": 315.0,
			"atk_dmg": 22.0,
			"atk_range": 102.0,
			"atk_arc": 1.75,
			"atk_cd": 0.29,
			"spec_dmg": 42.0,
			"spec_cd": 1.25,
			"spec_kind": "holy_nova",
			"spec_name": "성광 파동",
			"ranged_basic": false,
			"col": Color(1.0, 0.94, 0.62),
			"anim_prefix": "cleric",
			"icon": "res://assets/art/icons/hero_cleric.png"
		},
		{
			"id": "elf",
			"name": "엘프 궁수 카일",
			"title": "질풍의 장궁",
			"desc": "빠른 기동력과 관통 화살·부채꼴 연사로 거리를 지배하는 원거리 사수",
			"hp": 90,
			"speed": 345.0,
			"atk_dmg": 20.0,
			"atk_range": 480.0,
			"atk_arc": 0.40,
			"atk_cd": 0.24,
			"spec_dmg": 26.0,
			"spec_cd": 1.05,
			"spec_kind": "fan_volley",
			"spec_name": "5연 부채 사격",
			"ranged_basic": true,
			"col": Color(0.45, 0.96, 0.62),
			"anim_prefix": "elf",
			"icon": "res://assets/art/icons/hero_elf.png"
		},
		{
			"id": "mage",
			"name": "대마법사 리아",
			"title": "별빛의 지팡이",
			"desc": "비전 탄환과 지정 위치 원소 폭발 특수기로 광역 제압에 특화된 마도사",
			"hp": 85,
			"speed": 330.0,
			"atk_dmg": 22.0,
			"atk_range": 460.0,
			"atk_arc": 0.45,
			"atk_cd": 0.27,
			"spec_dmg": 54.0,
			"spec_cd": 1.30,
			"spec_kind": "arcane_blast",
			"spec_name": "성운 폭격",
			"ranged_basic": true,
			"col": Color(0.42, 0.82, 1.0),
			"anim_prefix": "mage",
			"icon": "res://assets/art/icons/hero_mage.png"
		},
		{
			"id": "druid",
			"name": "대드루이드 노아",
			"title": "원시의 갈퀴",
			"desc": "민첩한 근접 연타와 대지 가시 폭발 특수기를 연계하는 야수술사",
			"hp": 105,
			"speed": 340.0,
			"atk_dmg": 21.0,
			"atk_range": 96.0,
			"atk_arc": 1.85,
			"atk_cd": 0.24,
			"spec_dmg": 46.0,
			"spec_cd": 1.15,
			"spec_kind": "thorn_ring",
			"spec_name": "야생의 고리",
			"ranged_basic": false,
			"col": Color(0.46, 0.90, 0.44),
			"anim_prefix": "druid",
			"icon": "res://assets/art/icons/hero_druid.png"
		},
		{
			"id": "necromancer",
			"name": "네크로맨서 릴리스",
			"title": "망령의 대낫",
			"desc": "긴 사거리의 대낫 베기와 영혼 수확 파동으로 적을 약화시키는 사령술사",
			"hp": 95,
			"speed": 325.0,
			"atk_dmg": 25.0,
			"atk_range": 122.0,
			"atk_arc": 1.95,
			"atk_cd": 0.30,
			"spec_dmg": 48.0,
			"spec_cd": 1.25,
			"spec_kind": "soul_nova",
			"spec_name": "영혼 수확",
			"ranged_basic": false,
			"col": Color(0.76, 0.44, 1.0),
			"anim_prefix": "necromancer",
			"icon": "res://assets/art/icons/hero_necromancer.png"
		}
	]

static func get_hero(hero_id: String) -> Dictionary:
	var list: Array[Dictionary] = get_heroes()
	for h: Dictionary in list:
		if str(h["id"]) == hero_id:
			return h
	return list[0]

static func get_patrons() -> Dictionary:
	return {
		"ignis": {
			"id": "ignis",
			"name": "이그니스",
			"title": "화염의 군주",
			"col": Color(1.0, 0.42, 0.16),
			"curse": "scorch",
			"curse_name": "화상"
		},
		"astra": {
			"id": "astra",
			"name": "아스트라",
			"title": "천둥의 여신",
			"col": Color(1.0, 0.88, 0.24),
			"curse": "jolted",
			"curse_name": "감전"
		},
		"glacia": {
			"id": "glacia",
			"name": "글라키아",
			"title": "서리의 감시자",
			"col": Color(0.38, 0.88, 1.0),
			"curse": "chill",
			"curse_name": "빙결"
		},
		"umbra": {
			"id": "umbra",
			"name": "움브라",
			"title": "심연의 사냥꾼",
			"col": Color(0.78, 0.36, 1.0),
			"curse": "weak",
			"curse_name": "약화"
		},
		"solaris": {
			"id": "solaris",
			"name": "솔라리스",
			"title": "성광의 수호자",
			"col": Color(1.0, 0.94, 0.56),
			"curse": "exposed",
			"curse_name": "낙인"
		}
	}

static func get_boons() -> Array[Dictionary]:
	return [
		# --- IGNIS (Fire / Scorch / Burst) ---
		{"id": "ignis_attack", "patron": "ignis", "slot": "attack", "name": "잿불의 일격", "base": 35.0, "unit": "%", "desc": "기본 공격 피해 +{val}% 및 적에게 화상(지속 화염 피해) 부여"},
		{"id": "ignis_special", "patron": "ignis", "slot": "special", "name": "용암의 폭발", "base": 50.0, "unit": "%", "desc": "특수 공격 피해 +{val}% 및 착탄 시 화염 충격파 생성"},
		{"id": "ignis_dash", "patron": "ignis", "slot": "dash", "name": "불꽃 질주", "base": 26.0, "unit": "", "desc": "대시 경로에 불꽃 궤적을 남겨 적에게 {val} 화염 피해 + 화상"},
		{"id": "ignis_cast", "patron": "ignis", "slot": "cast", "name": "폭열 불씨탄", "base": 58.0, "unit": "", "desc": "혈석 시전이 적중 시 폭발하며 {val} 광역 화염 피해 + 화상"},
		{"id": "ignis_passive", "patron": "ignis", "slot": "passive", "name": "타오르는 복수", "base": 28.0, "unit": "%", "desc": "화상 상태인 적에게 가하는 모든 피해 +{val}%"},

		# --- ASTRA (Lightning / Chain / Jolted) ---
		{"id": "astra_attack", "patron": "astra", "slot": "attack", "name": "낙뢰의 연격", "base": 16.0, "unit": "", "desc": "기본 공격 적중 시 주변 적 3체에게 {val} 연쇄 번개 방출"},
		{"id": "astra_special", "patron": "astra", "slot": "special", "name": "폭풍의 강타", "base": 40.0, "unit": "%", "desc": "특수 공격 피해 +{val}% 및 낙뢰 소환 + 감전 부여"},
		{"id": "astra_dash", "patron": "astra", "slot": "dash", "name": "전광석화", "base": 30.0, "unit": "", "desc": "대시 시 주변 적에게 낙뢰를 떨어뜨려 {val} 피해 + 감전"},
		{"id": "astra_cast", "patron": "astra", "slot": "cast", "name": "전격 구슬", "base": 46.0, "unit": "", "desc": "혈석 시전이 3체에게 튕기는 전격 탄환으로 변화 ({val} 피해)"},
		{"id": "astra_passive", "patron": "astra", "slot": "passive", "name": "정전기 과부하", "base": 18.0, "unit": "%", "desc": "공격 속도 +{val}% 및 신의 분노(F) 게이지 충전 +35%"},

		# --- GLACIA (Frost / Chill / Shatter) ---
		{"id": "glacia_attack", "patron": "glacia", "slot": "attack", "name": "서리의 칼날", "base": 32.0, "unit": "%", "desc": "기본 공격 피해 +{val}% 및 적 이동/공격 속도 감소(빙결)"},
		{"id": "glacia_special", "patron": "glacia", "slot": "special", "name": "혹한의 쇄도", "base": 48.0, "unit": "%", "desc": "특수 공격 피해 +{val}% 및 광역 빙결 부여"},
		{"id": "glacia_dash", "patron": "glacia", "slot": "dash", "name": "빙결 회피", "base": 24.0, "unit": "", "desc": "대시 시 서리 파동을 방출해 {val} 피해 및 적 둔화"},
		{"id": "glacia_cast", "patron": "glacia", "slot": "cast", "name": "서리 결정창", "base": 54.0, "unit": "", "desc": "혈석 시전이 고속 관통 서리창으로 변화 ({val} 피해 + 빙결)"},
		{"id": "glacia_passive", "patron": "glacia", "slot": "passive", "name": "동상 파열", "base": 42.0, "unit": "", "desc": "빙결된 적이 처치될 때 폭발하여 주변에 {val} 서리 피해"},

		# --- UMBRA (Shadow / Crit / Weak) ---
		{"id": "umbra_attack", "patron": "umbra", "slot": "attack", "name": "치명적 그림자", "base": 24.0, "unit": "%", "desc": "기본 공격 피해 +{val}% 및 치명타 확률 +18%"},
		{"id": "umbra_special", "patron": "umbra", "slot": "special", "name": "심연의 급소", "base": 42.0, "unit": "%", "desc": "특수 공격 피해 +{val}% 및 치명타 확률 +25% + 약화 부여"},
		{"id": "umbra_dash", "patron": "umbra", "slot": "dash", "name": "망령 도약", "base": 34.0, "unit": "%", "desc": "대시 직후 대시 공격 피해 +{val}% 및 적에게 약화 부여"},
		{"id": "umbra_cast", "patron": "umbra", "slot": "cast", "name": "추적 영혼탄", "base": 52.0, "unit": "", "desc": "혈석 시전이 적을 자동 추적하며 {val} 피해 (높은 치명타)"},
		{"id": "umbra_passive", "patron": "umbra", "slot": "passive", "name": "사냥꾼의 표식", "base": 40.0, "unit": "%", "desc": "치명타 배율 +{val}% 및 적 등 뒤 공격 시 백스탭 +25%"},

		# --- SOLARIS (Light / Deflect / Sustain) ---
		{"id": "solaris_attack", "patron": "solaris", "slot": "attack", "name": "성광의 참격", "base": 30.0, "unit": "%", "desc": "기본 공격 피해 +{val}% 및 적 투사체를 베어 반사(Deflect)!"},
		{"id": "solaris_special", "patron": "solaris", "slot": "special", "name": "신성한 방벽", "base": 44.0, "unit": "%", "desc": "특수 공격 피해 +{val}% 및 주변 투사체 반사 + 낙인 부여"},
		{"id": "solaris_dash", "patron": "solaris", "slot": "dash", "name": "성광 반사 대시", "base": 28.0, "unit": "", "desc": "대시 중 닿는 적 투사체를 되돌려 보내며 {val} 성광 피해!"},
		{"id": "solaris_cast", "patron": "solaris", "slot": "cast", "name": "태양의 창", "base": 50.0, "unit": "", "desc": "혈석 시전이 낙인을 새기는 광창으로 변화 ({val} 피해)"},
		{"id": "solaris_passive", "patron": "solaris", "slot": "passive", "name": "불멸의 성배", "base": 14.0, "unit": "%", "desc": "받는 모든 피해 -{val}% 감소 및 방 클리어 시 체력 +8 회복"}
	]

static func get_boon_by_id(boon_id: String) -> Dictionary:
	for b: Dictionary in get_boons():
		if str(b["id"]) == boon_id:
			return b
	return {}

static func get_regions() -> Array[Dictionary]:
	return [
		{
			"idx": 0,
			"name": "속삭이는 숲",
			"bgm": "stage1",
			"chambers": 4,
			"floor_a": Color(0.11, 0.14, 0.12),
			"floor_b": Color(0.14, 0.18, 0.15),
			"border": Color(0.24, 0.34, 0.26),
			"abyss": Color(0.04, 0.06, 0.05),
			"accent": Color(0.36, 0.84, 0.48),
			"boss_id": "grom",
			"boss_name": "철갑군주 그롬",
			"boss_title": "숲의 심판을 내리는 거신",
			"boss_prefix": "boss_grom",
			"boss_frames": 8,
			"enemies": ["skeleton", "slime", "archer", "charger"]
		},
		{
			"idx": 1,
			"name": "잿빛 묘지",
			"bgm": "stage2",
			"chambers": 4,
			"floor_a": Color(0.12, 0.11, 0.16),
			"floor_b": Color(0.16, 0.14, 0.21),
			"border": Color(0.32, 0.26, 0.44),
			"abyss": Color(0.05, 0.04, 0.08),
			"accent": Color(0.68, 0.44, 1.0),
			"boss_id": "lich",
			"boss_name": "영혼술사 말라카르",
			"boss_title": "망자들의 서약을 쥔 리치",
			"boss_prefix": "m4_boss_lich",
			"boss_frames": 4,
			"enemies": ["skeleton", "stalker", "mage", "archer"]
		},
		{
			"idx": 2,
			"name": "흑요석 성채",
			"bgm": "stage3",
			"chambers": 4,
			"floor_a": Color(0.15, 0.11, 0.11),
			"floor_b": Color(0.20, 0.14, 0.13),
			"border": Color(0.44, 0.25, 0.20),
			"abyss": Color(0.07, 0.04, 0.04),
			"accent": Color(1.0, 0.46, 0.20),
			"boss_id": "darklord",
			"boss_name": "암흑 군주 발라크",
			"boss_title": "흑요석 왕좌의 파괴자",
			"boss_prefix": "m4_boss_darklord",
			"boss_frames": 4,
			"enemies": ["warrior", "charger", "mage", "reaver"]
		},
		{
			"idx": 3,
			"name": "설산 신전",
			"bgm": "stage4",
			"chambers": 4,
			"floor_a": Color(0.11, 0.15, 0.20),
			"floor_b": Color(0.15, 0.20, 0.26),
			"border": Color(0.32, 0.48, 0.62),
			"abyss": Color(0.04, 0.07, 0.11),
			"accent": Color(0.42, 0.88, 1.0),
			"boss_id": "wyvern",
			"boss_name": "서리 날개 칼드라",
			"boss_title": "영원한 겨울의 고룡",
			"boss_prefix": "m4_boss_wyvern",
			"boss_frames": 4,
			"enemies": ["sentinel", "archer", "weaver", "reaver"]
		},
		{
			"idx": 4,
			"name": "적룡의 심장",
			"bgm": "stage5",
			"chambers": 3,
			"floor_a": Color(0.17, 0.09, 0.08),
			"floor_b": Color(0.22, 0.12, 0.10),
			"border": Color(0.56, 0.24, 0.14),
			"abyss": Color(0.12, 0.03, 0.02),
			"accent": Color(1.0, 0.30, 0.14),
			"boss_id": "ignis",
			"boss_name": "적룡왕 이그니스",
			"boss_title": "일곱 번째 불씨의 최후 수호자",
			"boss_prefix": "boss_ignis",
			"boss_frames": 8,
			"enemies": ["warrior", "behemoth", "weaver", "reaver"]
		}
	]

static func get_enemy_archetypes() -> Dictionary:
	return {
		"skeleton": {"name": "해골 병사", "hp": 52.0, "spd": 135.0, "dmg": 10.0, "r": 22.0, "ai": "melee", "prefix": "m4_skeleton", "frames": 4, "col": Color(0.86, 0.84, 0.78)},
		"slime": {"name": "역병 슬라임", "hp": 46.0, "spd": 110.0, "dmg": 9.0, "r": 21.0, "ai": "lunge", "prefix": "m4_blight_slime", "frames": 4, "col": Color(0.45, 0.90, 0.42)},
		"archer": {"name": "진홍 사수", "hp": 44.0, "spd": 120.0, "dmg": 12.0, "r": 21.0, "ai": "sniper", "prefix": "m4_crimson_archer", "frames": 4, "col": Color(0.96, 0.42, 0.36)},
		"charger": {"name": "돌진 기병", "hp": 74.0, "spd": 148.0, "dmg": 15.0, "r": 25.0, "ai": "charger", "prefix": "m4_charger", "frames": 4, "col": Color(0.92, 0.66, 0.34)},
		"stalker": {"name": "심연 추적자", "hp": 60.0, "spd": 182.0, "dmg": 13.0, "r": 22.0, "ai": "melee", "prefix": "m4_abyss_stalker", "frames": 4, "col": Color(0.76, 0.42, 1.0)},
		"mage": {"name": "비전 마도사", "hp": 54.0, "spd": 105.0, "dmg": 14.0, "r": 22.0, "ai": "caster", "prefix": "m4_mage", "frames": 4, "col": Color(0.46, 0.76, 1.0)},
		"warrior": {"name": "흑철 기사", "hp": 92.0, "spd": 132.0, "dmg": 16.0, "r": 26.0, "ai": "melee", "prefix": "m4_warrior", "frames": 4, "col": Color(0.84, 0.46, 0.34)},
		"reaver": {"name": "폭풍 약탈자", "hp": 84.0, "spd": 165.0, "dmg": 16.0, "r": 25.0, "ai": "charger", "prefix": "m4_stormfire_reaver", "frames": 4, "col": Color(1.0, 0.54, 0.24)},
		"sentinel": {"name": "태양 파수꾼", "hp": 96.0, "spd": 125.0, "dmg": 17.0, "r": 27.0, "ai": "caster", "prefix": "m4_solar_sentinel", "frames": 4, "col": Color(1.0, 0.88, 0.44)},
		"weaver": {"name": "균열 직조사", "hp": 76.0, "spd": 115.0, "dmg": 16.0, "r": 24.0, "ai": "caster", "prefix": "m4_rift_weaver", "frames": 4, "col": Color(0.56, 0.88, 1.0)},
		"behemoth": {"name": "심연 거수", "hp": 140.0, "spd": 108.0, "dmg": 22.0, "r": 32.0, "ai": "lunge", "prefix": "m4_abyss_behemoth", "frames": 4, "col": Color(1.0, 0.34, 0.26)}
	}

static func get_mirror_upgrades() -> Array[Dictionary]:
	return [
		{"id": "vitality", "name": "불씨의 활력", "max_lv": 5, "base_cost": 20, "desc": "시작 최대 체력 +15 (레벨당)"},
		{"id": "death_defiance", "name": "죽음 저항", "max_lv": 3, "base_cost": 45, "desc": "치명상을 입어도 체력 50%로 부활 (+1회)"},
		{"id": "reflex", "name": "신속한 그림자", "max_lv": 2, "base_cost": 35, "desc": "연속 대시 충전 횟수 +1 (기본 2회)"},
		{"id": "sharp_edge", "name": "날카로운 불씨", "max_lv": 5, "base_cost": 25, "desc": "모든 공격 기본 피해 +8% (레벨당)"},
		{"id": "gold_pouch", "name": "뱃사공의 주머니", "max_lv": 3, "base_cost": 30, "desc": "원정 시작 시 금화 +40 보유 (레벨당)"}
	]
