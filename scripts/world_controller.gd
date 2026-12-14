extends Node2D

const SfxBankMod = preload("res://scripts/sfx_bank.gd")
const VisualPipelineMod = preload("res://scripts/visual_pipeline.gd")
const GhostBossMod = preload("res://scripts/ghost_boss_system.gd")
const LightingPipelineMod = preload("res://scripts/lighting_pipeline.gd")
const SettingsManagerMod = preload("res://scripts/settings_manager.gd")
const StoryDirectorMod = preload("res://scripts/story_director.gd")
const RoomRendererMod = preload("res://scripts/room_renderer.gd")
const CardMenuRendererMod = preload("res://scripts/card_menu_renderer.gd")
const AchievementI18nMod = preload("res://scripts/achievement_i18n.gd")
const BossPhase2DirectorMod = preload("res://scripts/boss_phase2_director.gd")
const StageGimmicksMod = preload("res://scripts/stage_gimmicks.gd")
const HeroMasteryFxMod = preload("res://scripts/hero_mastery_fx.gd")
const ModernSettingsUIScript = preload("res://scripts/modern_settings_ui.gd")
const SteamCommercialUIScript = preload("res://scripts/steam_commercial_ui.gd")
const DndActionSystemMod = preload("res://scripts/dnd_action_system.gd")
const DndRingMenuMod = preload("res://scripts/dnd_ring_menu.gd")
const DndTacticalMouseMod = preload("res://scripts/dnd_tactical_mouse.gd")
const DndSignatureCombatMod = preload("res://scripts/dnd_signature_combat.gd")
const DoranQuestDirectorMod = preload("res://scripts/doran_quest_director.gd")
const CameraDirectorMod = preload("res://scripts/camera_director.gd")

enum Mode { TITLE, PROLOGUE, HERO_SELECT, TAVERN, DUNGEON, ENDING }

const ROOM_W: float = 1680.0
const ROOM_H: float = 1020.0
const PLAYER_R: float = 18.0

# 2D 카잔 × 블라스퍼머스 스타일 묵직·중량감 있는 다크 액션 물리 상수
const MOVE_ACCEL: float = 15.5
const MOVE_DECEL: float = 13.5
const TURN_BOOST: float = 1.45
const DASH_DURATION: float = 0.24
const DASH_COOLDOWN: float = 0.46
const DASH_PEAK_SPEED: float = 560.0
const DASH_END_SPEED: float = 105.0
const DASH_GHOST_COUNT: int = 4
const DASH_GHOST_INTERVAL: float = 0.056
const INPUT_BUFFER_TIME: float = 0.14
const HITSTOP_NORMAL: float = 0.068
const HITSTOP_CRIT: float = 0.095
const SQUASH_SPRING_K: float = 140.0
const SQUASH_SPRING_DAMP: float = 22.0
const PARRY_WINDOW_TIME: float = 0.25
const HUD_OVERLAY_SCRIPT: GDScript = preload("res://scripts/hud_overlay.gd")

const FORGE_RECIPES: Array[Dictionary] = [
	{"name": "그롬의 피빛 대도끼", "mat": "그롬의 부러진 대도끼 조각", "cost": 1, "gold": 120, "atk": 9, "hp": 25, "crit": 0.03, "def": 1, "res_type": "", "res_val": 0},
	{"name": "비홀더의 진안 반지", "mat": "비홀더의 진안", "cost": 1, "gold": 220, "atk": 12, "hp": 20, "crit": 0.08, "def": 2, "res_type": "curse", "res_val": 60},
	{"name": "다크로드 흑요석 갑주", "mat": "흑요석 갑주 파편", "cost": 1, "gold": 260, "atk": 6, "hp": 65, "crit": 0.02, "def": 7, "res_type": "heat", "res_val": 60},
	{"name": "만년빙 서리 송곳니", "mat": "만년빙 비늘", "cost": 1, "gold": 320, "atk": 16, "hp": 35, "crit": 0.06, "def": 3, "res_type": "cold", "res_val": 60},
	{"name": "적룡왕 이그니스의 역린검", "mat": "이그니스의 역린", "cost": 1, "gold": 480, "atk": 28, "hp": 80, "crit": 0.12, "def": 6, "res_type": "all", "res_val": 40}
]

const SHOP_ITEMS: Array[Dictionary] = [
	{"id": "potion_bag", "name": "허리춤 포션 주머니", "gold": 140, "max": 3, "desc": "최대 포션 +1 & 즉시 보충"},
	{"id": "book_cd", "name": "[스킬북] 신속 영창의 서", "gold": 220, "max": 2, "desc": "Q 쿨타임 -18% (최대 2권)"},
	{"id": "book_dmg", "name": "[스킬북] 심연 파괴의 비급", "gold": 260, "max": 2, "desc": "Q 위력 +35% (최대 2권)"},
	{"id": "res_heat", "name": "[내성] 쿨드링크 & 내화 망토", "gold": 150, "max": 2, "desc": "더위/화염 내성 +50% (ST3·5 대비)"},
	{"id": "res_cold", "name": "[내성] 핫드링크 & 설산 모피", "gold": 150, "max": 2, "desc": "추위/빙결 내성 +50% (ST4 설산 대비)"},
	{"id": "res_curse", "name": "[내성] 정화 성수 & 부적", "gold": 150, "max": 2, "desc": "저주/독기 내성 +50% (ST2 묘지 대비)"},
	{"id": "charm_def", "name": "따뜻한 수호의 부적", "gold": 180, "max": 3, "desc": "방어 +3, 체력 +30 (최대 3회)"},
	{"id": "manual_crit", "name": "달인의 급소 교본", "gold": 210, "max": 3, "desc": "치명타 +5%, 공격 +5 (최대 3회)"},
	{"id": "tavern_feast", "name": "선술집 특선 만찬", "gold": 80, "max": 99, "desc": "출격 버프: 최대HP+30 · 공격+5 (원정 지속)"},
	{"id": "doran_beer", "name": "도란에게 맥주 대접", "gold": 40, "max": 99, "desc": "보스전 도란 공격/방어 강화 + 특수 대사"},
	{"id": "ring_oil", "name": "[전술 링] 화염 오일병 보급 (+2)", "gold": 55, "max": 99, "desc": "링 슬롯 화염 오일병 +2 즉시 보충"},
	{"id": "ring_dagger", "name": "[전술 링] 투척 단검 묶음 (+5)", "gold": 40, "max": 99, "desc": "링 슬롯 투척 단검 +5 즉시 보충"},
	{"id": "ring_holy", "name": "[전술 링] 성수·뇌전탄 보급 (+2)", "gold": 85, "max": 99, "desc": "축복 성수 +2 · 뇌전 폭탄 +2 즉시 보충"},
	{"id": "ring_scrolls", "name": "[전술 링] 영창 마법 스크롤 전체 보충", "gold": 120, "max": 99, "desc": "파이어볼·연쇄번개·메테오 등 마법 횟수 최대 회복"},
	{"id": "mystery_pouch", "name": "미스터리 주머니", "gold": 90, "max": 99, "desc": "랜덤 보상 (장비 / 금화 보따리 / 물약)"}
]

# 압솔룸 + 샤드브레이커 + 자인언트 슬레이어식 선대 영웅 주술(축복) 3택 1 풀
const RITUAL_POOL: Array[Dictionary] = [
	{"id": "blaze_dash", "short": "불꽃질주", "rarity": "희귀", "patron": "화염기사 카인", "quote": "내 불씨를 딛고 질주하라!", "name": "불꽃의 질주", "col": Color(1.0, 0.48, 0.20), "desc": "구르기 대시 시 화염 폭발을 일으켜\n주변 적에게 화염 피해"},
	{"id": "chain_lightning", "short": "뇌전연쇄", "rarity": "영웅", "patron": "뇌전검성 라온", "quote": "급소를 꿰뚫으면 벼락이 응하리라.", "name": "뇌전 연쇄", "col": Color(0.45, 0.88, 1.0), "desc": "치명타 적중 시 연쇄 번개가 떨어져\n45% 추가 번개 피해"},
	{"id": "blood_harvest", "short": "피의수확", "rarity": "희귀", "patron": "혈월광전 브락", "quote": "적의 피를 마셔라, 멈추면 죽는다!", "name": "피의 수확", "col": Color(0.95, 0.28, 0.36), "desc": "적 처치 시 생명력 +12 즉시 회복"},
	{"id": "wind_step", "short": "질풍걸음", "rarity": "희귀", "patron": "질풍사수 실비아", "quote": "바람보다 먼저 적의 등 뒤를 잡아라.", "name": "질풍의 걸음", "col": Color(0.48, 0.96, 0.65), "desc": "원정 중 이동속도 +15%\n기력 회복 속도 +35%"},
	{"id": "holy_ward", "short": "여명성막", "rarity": "영웅", "patron": "초대 성녀 아리아", "quote": "그대의 방패에 여명의 빛을 깃들이리.", "name": "여명의 성막", "col": Color(1.0, 0.90, 0.40), "desc": "가드/패링 시 성광 게이지 +15 추가 충전"},
	{"id": "arcane_surge", "short": "비전증폭", "rarity": "영웅", "patron": "대현자 메르디안", "quote": "금단의 비전을 아낌없이 쏟아부어라!", "name": "비전 과충전", "col": Color(0.75, 0.45, 1.0), "desc": "원정 중 Q 비기 위력 +35%\nQ 쿨타임 -15%"},
	{"id": "ember_nova", "short": "불씨폭발", "rarity": "전설", "patron": "최초의 불씨 수호자", "quote": "재 속에서 더 뜨거운 불꽃이 타오르리라!", "name": "불씨 연쇄 폭발", "col": Color(1.0, 0.72, 0.22), "desc": "적 처치 시 강렬한 불씨 폭발이 터져\n주변 적 전체에 연쇄 피해"},
	{"id": "frost_prism", "short": "서리분열", "rarity": "영웅", "patron": "설산 여사제 엘라", "quote": "만년설의 냉기로 적의 발을 묶으라.", "name": "서리 결정 분열", "col": Color(0.55, 0.92, 1.0), "desc": "공격 적중 시 적을 2.5초간\n서리 상태로 만들어 이속 40% 감속"}
]

const CAMP_ITEMS: Array[Dictionary] = [
	{"id": "camp_heal", "name": "모닥불 약초탕", "gold": 70, "desc": "생명력 100% 즉시 회복"},
	{"id": "camp_potion", "name": "비약 보충 주머니", "gold": 90, "desc": "포션 1병 즉시 보충"},
	{"id": "camp_whetstone", "name": "고대 숫돌 연마", "gold": 110, "desc": "영구 공격력 +4, 치명타 +2%"}
]

# 디아블로식 던전 드롭 유물/장신구 풀 (정예 몬스터·보스·고블린·보물상자에서 빛기둥과 함께 드롭!)
const RELIC_DROPS: Array[Dictionary] = [
	{"name": "용혈의 반지", "rarity": "영웅", "col": Color(0.80, 0.44, 1.0), "atk": 5.0, "hp": 0.0, "def": 0.0, "crit": 0.03, "spd": 0.0, "res": "", "res_v": 0, "desc": "영구 공격+5 · 치명+3%"},
	{"name": "수호기사의 목걸이", "rarity": "희귀", "col": Color(0.38, 0.78, 1.0), "atk": 0.0, "hp": 30.0, "def": 3.0, "crit": 0.0, "spd": 0.0, "res": "", "res_v": 0, "desc": "영구 체력+30 · 방어+3"},
	{"name": "질풍의 깃털 부적", "rarity": "희귀", "col": Color(0.38, 0.94, 0.72), "atk": 2.0, "hp": 0.0, "def": 0.0, "crit": 0.02, "spd": 14.0, "res": "", "res_v": 0, "desc": "영구 이속+14 · 공+2 · 치명+2%"},
	{"name": "심연의 수정핵", "rarity": "영웅", "col": Color(0.82, 0.46, 1.0), "atk": 7.0, "hp": 20.0, "def": 0.0, "crit": 0.02, "spd": 0.0, "res": "curse", "res_v": 15, "desc": "영구 공+7 · 체+20 · 저주내성+15%"},
	{"name": "성광의 수호 인장", "rarity": "전설", "col": Color(1.0, 0.80, 0.24), "atk": 5.0, "hp": 35.0, "def": 4.0, "crit": 0.03, "spd": 0.0, "res": "all", "res_v": 15, "desc": "영구 공+5 · 체+35 · 방+4 · 모든내성+15%"},
	{"name": "고대 광전사의 룬", "rarity": "전설", "col": Color(1.0, 0.62, 0.20), "atk": 9.0, "hp": 15.0, "def": 0.0, "crit": 0.05, "spd": 8.0, "res": "heat", "res_v": 15, "desc": "영구 공+9 · 치명+5% · 화염내성+15%"}
]

const TAVERN_REST_INFO: Dictionary = {
	"paladin": {"icon": "", "rest": "서약의 성검 연마", "ready": "빛의 심판 준비 완료!"},
	"berserker": {"icon": "", "rest": "화염 흑맥주 한 잔", "ready": "도끼날이 울부짖는다!"},
	"cleric": {"icon": "", "rest": "여명빛 성가 기도", "ready": "성스러운 축복 준비!"},
	"elf": {"icon": "", "rest": "숲의 시위 점검", "ready": "백발백중 장전 완료!"},
	"mage": {"icon": "", "rest": "고대 비전서 해독", "ready": "별빛 운석 영창 대기!"},
	"druid": {"icon": "", "rest": "대지의 숨결 명상", "ready": "야수의 분노 개방!"},
	"necromancer": {"icon": "", "rest": "망자의 속삭임 청취", "ready": "심연의 사신 소환!"}
}

const HERO_SHOWCASE: Dictionary = {
	"paladin": {
		"quote": "내 방패가 부서지기 전까지, 일곱 번째 불씨는 꺼지지 않는다!",
		"motion": "holy_slash", "sfx": "parry", "rmb": "가드(-65%) / 0.25초 패링 → 성광 폭발"
	},
	"berserker": {
		"quote": "하하! 도끼날이 달아올랐군. 용의 비늘째로 쪼개주마!",
		"motion": "axe_whirl", "sfx": "slash", "rmb": "화염 방어태세 / 광폭화 반격"
	},
	"cleric": {
		"quote": "여명의 빛이여, 쓰러진 벗들의 넋을 인도하소서.",
		"motion": "holy_pillar", "sfx": "fairy", "rmb": "신성 결계 방어 / 천상의 치유"
	},
	"elf": {
		"quote": "바람이 속삭이는군. 심연의 급소, 한 발이면 충분해.",
		"motion": "wind_shot", "sfx": "slash", "rmb": "바람 장막 패링 / 속사 화살"
	},
	"mage": {
		"quote": "다섯 원소의 균열이 열렸어. 불꽃의 군주에게 진정한 마법을 보여주지.",
		"motion": "elemental_orbit", "sfx": "magic", "rmb": "비전 방벽 / 5원소 융합 마법"
	},
	"druid": {
		"quote": "늑대와 곰이 울부짖는다... 대지의 분노로 심연을 정화하리라.",
		"motion": "beast_spirit", "sfx": "boss_roar", "rmb": "대지 수호 / 1:늑대 2:곰 3:와이번 변신"
	},
	"necromancer": {
		"quote": "죽은 자들도 아직 싸울 수 있어. 망자의 군단이여, 깨어나라.",
		"motion": "soul_flames", "sfx": "magic", "rmb": "영혼 장막 / 망자의 낫 & 군단 폭발"
	}
}

const HERO_DOSSIER: Dictionary = {
	"paladin": {
		"epithet": "불멸의 성광 수호자", "role": "방패 탱커 · 패링 반격", "diff": "입문",
		"basic": "3단 성검 연격 · 황금 성광 충격파",
		"q_desc": "하늘에서 황금 심판 빛기둥 강하 + 4날 성광 카운터 실드",
		"gimmick": "패링/가드로 성광 게이지 100 충전 시 광역 폭발 + 22% 치유"
	},
	"berserker": {
		"epithet": "용암 도끼의 광전사", "role": "근접 폭딜 · 피의 흡혈", "diff": "쉬움",
		"basic": "넓은 화염 쌍도끼 3단 강타 · 최상위 기본 공격력",
		"q_desc": "이중 화염 회전참 + 4날 도끼 실드 + 적중 시 20% 체력 흡혈",
		"gimmick": "낮은 방어 대신 압도적 화력과 흡혈로 보스와 정면 승부"
	},
	"cleric": {
		"epithet": "여명의 천벌 성녀", "role": "신성 성역 · 유지력 특화", "diff": "입문",
		"basic": "축복의 메이스 3단 타격 · 안정적인 전선 유지",
		"q_desc": "천벌의 백금 빛기둥 + 25% 즉시 치유 + 여명의 성역 전개",
		"gimmick": "여명의 성역 내부에서 지속 치유 & 적의 탄막 자동 소거"
	},
	"elf": {
		"epithet": "신록의 바람 명사수", "role": "원거리 저격 · 분신 기동", "diff": "보통",
		"basic": "빠른 광휘 화살 연사 · 5인 관통 초대형 화살",
		"q_desc": "바람 분신 미끼 배치 + 최대 2명 관통 광휘 화살 5연사",
		"gimmick": "회피 대시 시 바람 분신이 남아 적의 공격과 투사체를 유인"
	},
	"mage": {
		"epithet": "다섯 원소의 대현자", "role": "5원소 융합 · 광역 제어", "diff": "숙련",
		"basic": "원소 마법 구체 연사 · 관통 원소 빔 발사",
		"q_desc": "운석 메테오 · 빙판 · 물 실드 · 연쇄 번개 · 대지 파동",
		"gimmick": "5원소 속성 마법과 전술 링 연금 반응의 극대화"
	},
	"druid": {
		"epithet": "만년설과 신수의 군주", "role": "7종 신화·야수 변신", "diff": "숙련",
		"basic": "인간/늑대/곰 ↔ 비룡·리바이어던·비취용·불사조",
		"q_desc": "7종 변신별 고유 비기 (해일·용권풍·태양 불꽃 등)",
		"gimmick": "7종 야수·신수 실시간 변신으로 만능 전술 대응"
	},
	"necromancer": {
		"epithet": "심연의 영혼 수확자", "role": "어둠 저주 · 영혼 군단", "diff": "보통",
		"basic": "보랏빛 영혼 구체 사격 · 중거리 광역 견제 특화",
		"q_desc": "영혼 분신 + 심연 영혼 기둥 + 저주 장판 + 6방위 영혼 탄막",
		"gimmick": "회피 시 영혼 분신 배치 & 보랏빛 저주 장판으로 지속 피해"
	}
}

const HERO_VISUALS: Dictionary = {
	"paladin": {"scale": Vector2(1.06, 1.06), "w_col": Color(1.0, 0.92, 0.55), "dash_col": Color(0.45, 0.85, 1.0), "reach": 86.0},
	"berserker": {"scale": Vector2(1.16, 0.84), "w_col": Color(1.0, 0.42, 0.22), "dash_col": Color(1.0, 0.52, 0.25), "reach": 98.0},
	"cleric": {"scale": Vector2(0.96, 0.98), "w_col": Color(1.0, 0.88, 0.38), "dash_col": Color(1.0, 0.95, 0.62), "reach": 76.0},
	"elf": {"scale": Vector2(0.88, 1.06), "w_col": Color(0.55, 0.95, 0.55), "dash_col": Color(0.48, 0.95, 0.72), "reach": 80.0},
	"mage": {"scale": Vector2(0.92, 1.03), "w_col": Color(0.45, 0.84, 1.0), "dash_col": Color(0.38, 0.82, 1.0), "reach": 80.0},
	"druid": {"scale": Vector2(0.98, 1.00), "w_col": Color(0.35, 0.92, 0.45), "dash_col": Color(0.52, 0.96, 0.55), "reach": 82.0},
	"necromancer": {"scale": Vector2(0.90, 1.05), "w_col": Color(0.75, 0.42, 1.0), "dash_col": Color(0.72, 0.45, 1.0), "reach": 80.0}
}

const BOSS_SIZES: Array[Dictionary] = [
	{"draw": 175.0, "r": 46.0, "name": "고블린 대군주 그롬", "mat": "그롬의 부러진 대도끼 조각", "line": "그롬: \"피 냄새를 맡았는가! 이 숲의 뼈와 혼은 전부 내 도끼에 바쳐질 것이다!\""},
	{"draw": 185.0, "r": 48.0, "name": "마안군주 리치 로드", "mat": "비홀더의 진안", "line": "리치 로드: \"죽음마저 거스른 자여... 심연의 진안(眞眼) 아래 영겁의 잠에 빠져라.\""},
	{"draw": 185.0, "r": 46.0, "name": "저주받은 흑기사 다크로드", "mat": "흑요석 갑주 파편", "line": "다크로드: \"오백 년의 맹세는 불탔다. 이제 이 흑요석 성채엔 오직 잿빛 절망뿐!\""},
	{"draw": 255.0, "r": 58.0, "name": "빙결룡 프로스트 와이번", "mat": "만년빙 비늘", "line": "프로스트 와이번: \"어리석은 필멸자여! 만년설의 숨결 앞에 심장까지 얼어붙으리라!\""},
	{"draw": 300.0, "r": 68.0, "name": "고대 적룡왕 이그니스", "mat": "이그니스의 역린", "line": "이그니스: \"오백 년을 벼린 분노다! 네 영혼마저 잿빛 심연의 불꽃에 태워주마!\""}
]

const STAGE_INFO: Array[Dictionary] = [
	{"title": "ST1 황혼의 고블린 숲", "env": "", "env_name": "온화함", "mob_animal": "야생 멧돼지", "bg_tint": Color(0.20, 0.28, 0.20), "lore": "용왕의 포효에 뒤틀린 황혼의 숲. 피에 굶주린 그롬의 군단이 앞을 가로막습니다.", "tip": "환경 이상 없음. 기본 회피(Space)와 점프(X)·3단 베기(Z) 리듬을 익히기에 좋습니다."},
	{"title": "ST2 안개 낀 저주받은 묘지", "env": "curse", "env_name": "저주 안개", "mob_animal": "그림자 늑대", "bg_tint": Color(0.22, 0.18, 0.28), "lore": "옛 봉인 기사들의 안식처가 보랏빛 저주 안개에 잠식되었습니다.", "tip": "정화 성수(저주 내성) 없이 진입하면 지속 피해를 받습니다. 리치 로드의 원거리 탄막에 주의!"},
	{"title": "ST3 불타는 흑요석 성채", "env": "heat", "env_name": "성채 작열", "mob_animal": "지옥 사냥개", "bg_tint": Color(0.32, 0.18, 0.15), "lore": "불꽃의 맹세를 저버린 흑기사들의 요새. 작열하는 열기가 살을 태웁니다.", "tip": "내화 망토(화염 내성)를 준비하세요. 흑기사의 장판 예고가 뜨면 대시로 빠져나가세요."},
	{"title": "ST4 설산의 얼어붙은 신전", "env": "cold", "env_name": "만년설 혹한", "mob_animal": "설산 서리곰", "bg_tint": Color(0.18, 0.28, 0.36), "lore": "용의 숨결을 가두던 고대 신전. 살을 에는 만년설의 혹한이 몰아칩니다.", "tip": "설산 모피(빙결 내성)가 없으면 이동 속도가 크게 저하됩니다. 직선 빙결 브레스를 측면 대시로 회피하세요."},
	{"title": "ST5 화산 심장부 적룡의 둥지", "env": "heat", "env_name": "용암 극열", "mob_animal": "용암 마수", "bg_tint": Color(0.36, 0.14, 0.10), "lore": "모든 운명이 교차하는 용암 심장부. 고대 적룡왕 이그니스가 깨어납니다.", "tip": "최종 결전! 화염 내성 100%와 전설 장비를 갖춘 뒤, 7갈래 화염탄 사이를 저스트 회피로 돌파하세요."}
]

const PROLOGUE_SLIDES: Array[Dictionary] = [
	{"text": "잿빛 태양이 떠오르던 밤, 화산의 봉인이 깨어났다.", "sub": "오백 년의 잠을 깬 적룡왕 '이그니스' — 그 포효에 대지가 재로 물든다."},
	{"text": "심연의 결계는 단 한 명의 영혼만 허락한다.", "sub": "앞서 떠난 벗들은 뼈로 남았으나, 그들이 남긴 불씨는 꺼지지 않았다."},
	{"text": "다섯 관문의 군주들이 용왕의 둥지를 지킨다.", "sub": "황혼의 숲, 망자의 묘지, 흑요석 성채, 만년설 신전을 넘어 심장부로 향하라."},
	{"text": "여명의 선술집 등불 아래, 마지막 불씨가 타오른다.", "sub": "일곱 영웅 중 하나의 운명을 선택하라. 오늘, 용의 시대를 끝낼 시간이다."}
]

@onready var cam: Camera2D = $Camera2D
@onready var ui_layer: CanvasLayer = $UI

var mode: Mode = Mode.TITLE
var title_clock: float = 0.0
var title_boot_done: bool = false
var title_boot_t: float = 0.0
var title_boot_sfx_played: bool = false
var title_menu_unlocked: bool = false
var title_ignition_t: float = 0.0
var prologue_idx: int = 0
var prologue_clock: float = 0.0
var prologue_key_cd: float = 0.0
var select_hero_idx: int = 0
var select_hovered_idx: int = -1
var select_showcase_t: float = 1.65
var select_intro_t: float = 0.0
var select_step_prog: Array[float] = [1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var select_radar_vals: Array[float] = [0.8, 0.7, 0.7, 0.8, 0.5]
var select_confirm_hovered: bool = false
var select_back_hovered: bool = false
var select_replay_hovered: bool = false
var embers: Array[Dictionary] = []

var player_pos: Vector2 = Vector2(640.0, 505.0)
var player_vel: Vector2 = Vector2.ZERO
var attack_lunge_vel: Vector2 = Vector2.ZERO
var aim_dir: Vector2 = Vector2.RIGHT
var facing_sign: float = 1.0
var visual_facing: float = 1.0
var prev_facing_sign: float = 1.0
var run_lean: float = 0.0
var run_pitch_scale: Vector2 = Vector2.ONE
var hurt_recoil_t: float = 0.0
var hurt_knockback_vel: Vector2 = Vector2.ZERO
var hurt_flash_white_t: float = 0.0
var player_hurt_vignette: float = 0.0
var last_hurt_dmg: int = 0
var last_hurt_pop_t: float = 0.0
var aim_lock_timer: float = 0.0
var walk_phase: float = 0.0
var prev_walk_step: int = 0
var dust_timer: float = 0.0
var anim_clock: float = 0.0

# HLD 탄성 Squash & Stretch, 잔상, 발먼지, 입력 버퍼, 360도 구르기
var hero_squash: Vector2 = Vector2.ONE
var hero_squash_vel: Vector2 = Vector2.ZERO
var dash_ghosts: Array[Dictionary] = []
var dash_ghost_timer: float = 0.0
var dash_ghosts_left: int = 0
var was_rolling: bool = false
var roll_rot_dir: float = 1.0
var roll_angle: float = 0.0
var roll_lift: float = 0.0
var dust_particles: Array[Dictionary] = []
var buf_attack: float = 0.0
var buf_dash: float = 0.0
var buf_skill: float = 0.0

var stamina: float = 100.0
var max_stamina: float = 100.0
var roll_timer: float = 0.0
var roll_cd: float = 0.0
var roll_dir: Vector2 = Vector2.RIGHT
var just_dodge_buff: float = 0.0
var pursuit_strike_timer: float = 0.0
var hurt_invuln: float = 0.0
var env_tick: float = 0.0

# 우클릭 막기(가드 -65%) & 0.25초 패링 + 성광 게이지(100 폭발+회복)
var is_guarding: bool = false
var parry_window: float = 0.0
var guard_hit_flash: float = 0.0
var guard_break_timer: float = 0.0
var holy_gauge: float = 0.0

var atk_timer: float = 0.0
var q_timer: float = 0.0
var combo_step: int = 0
var combo_reset_timer: float = 0.0
var swing_anim: float = 0.0
var swing_dir: Vector2 = Vector2.RIGHT
var omega_holding: bool = false
var omega_charge: float = 0.0
var omega_ready_pinged: bool = false

var hitstop_timer: float = 0.0
var slowmo_timer: float = 0.0
var shake_power: float = 0.0

# 딤레이스 × 자인언트 슬레이어: 박진감 밀착 줌 · 방향성 카메라 킥 · Q 조준 · 다층 광원 VFX · 전장 혈흔
var cam_user_zoom: float = 1.16
var cam_user_zoom_offset: float = 0.0
var cam_cur_zoom: float = 1.16
var cam_cur_rot: float = 0.0
var cam_zoom_punch: float = 0.0
var cam_kick: Vector2 = Vector2.ZERO
var cam_target_pos: Vector2 = Vector2(640.0, 360.0)
var battle_scars: Array[Dictionary] = []
var q_aiming: bool = false
var q_hold_time: float = 0.0
var slash_rings: Array[Dictionary] = []
var star_flares: Array[Dictionary] = []
var light_pillars: Array[Dictionary] = []
var lightning_bolts: Array[Dictionary] = []
var weather_particles: Array[Dictionary] = []

# 선술집 배치 (7영웅 + 상인 + 대장장이 + 정보상 섀도우 + 포탈 + 영웅 프리뷰 선택)
var tavern_heroes: Array[Dictionary] = []
var hovered_tavern_hero: String = ""
var preview_hero_id: String = ""
var needs_initial_hero_pick: bool = false
var portal_pos: Vector2 = Vector2(1135.0, 448.0)
var portal_hovered: bool = false
var shadow_pos: Vector2 = Vector2(442.0, 502.0)
var shadow_hovered: bool = false
var merchant_pos: Vector2 = Vector2(640.0, 496.0)
var smith_pos: Vector2 = Vector2(226.0, 512.0)
var anvil_pos: Vector2 = Vector2(1002.0, 344.0)
var board_pos: Vector2 = Vector2(492.0, 178.0)
var aurelia_pos: Vector2 = Vector2(204.0, 548.0)
var evelyn_pos: Vector2 = Vector2(902.0, 430.0)
var scholar_buff_id: String = ""
var evelyn_shield_hp: float = 0.0
var companion_pos: Vector2 = Vector2(580.0, 440.0)
var player_in_stealth: bool = false
var stalker_clones: Array[Dictionary] = []
var boss_dual_lasers: Array[Dictionary] = []
var doom_rings: Array[Dictionary] = []
var player_doom_t: float = 0.0
var starbursts: Array[Dictionary] = []
var room_stealth_patches: Array[Dictionary] = []
var room_floor_spikes: Array[Dictionary] = []
var mega_bursts: Array[Dictionary] = []
var torin_undying_t: float = 0.0
var torin_undying_used: bool = false
var ignis_flyby_t: float = 0.0
var ignis_flyby_cd: float = 9.0
var dragon_egg_nests: Array[Dictionary] = []
var doran_memorial_built: bool = false
var doran_memorial_buff: bool = false
var doran_beer_buff: bool = false
var feast_buff_active: bool = false

var forge_stage: int = 0
var forge_anim_timer: float = 0.0
var forge_hammer_swing: float = 0.0
var forge_pending_recipe: Dictionary = {}

var rooms: Array[Dictionary] = []
var cur_room_idx: int = 0
var show_minimap: bool = true
var map_mode: int = 0 # 0:숨김, 1:우측 미니맵, 2:디아블로식 중앙 반투명 전체 지도
var active_menu: String = ""
var current_stage_idx: int = 0
var secret_route_unlocked: bool = false
var stage_map_bought: bool = false
var shortcut_gate_open: bool = false
var secret_wall_hp: int = 3
var secret_wall_flash: float = 0.0
var active_rituals: Dictionary = {}
var pending_ritual_choices: Array[Dictionary] = []
var portal_walk_cd: float = 0.0
var boss_speech_timer: float = 0.0
var hit_combo_count: int = 0
var hit_combo_damage: float = 0.0
var hit_combo_timer: float = 0.0
var hit_combo_pop: float = 0.0
var room_props: Array[Dictionary] = []
var room_pillars: Array[Dictionary] = []
var shrine_buff_type: String = ""
var shrine_buff_timer: float = 0.0
var shrine_heal_tick: float = 0.0
var area_banner_text: String = ""
var area_banner_sub: String = ""
var area_banner_timer: float = 0.0
var area_banner_max: float = 2.8
var story_queue: Array[Dictionary] = []
var story_idx: int = 0
var story_beat_t: float = 0.0
var story_active_id: String = ""
var area_banner_col: Color = Color(1.0, 0.88, 0.45)

# 자인언트 슬레이어(저승의 물결) 호드 전장 · 룬 포획기 · XP 젬 자석 · 자동 시전 축복 스킬
var xp_gems: Array[Dictionary] = []
var beam_fx: Array[Dictionary] = []
var capture_ring: Dictionary = {}
var auto_skill_timers: Dictionary = {}
var wave_spawn_left: int = 0
var wave_spawn_cd: float = 0.0
var wave_is_elite: bool = false
var run_elapsed_sec: float = 0.0

# 《일곱 번째 불씨》 고유 7불씨 시스템 (불씨 7개 · 불씨 방출[C:2] · 불씨 점화[V:4] · 진 일곱 번째 불씨[V:7] · 브루탈/간파[F])
const MAX_SPIRIT: float = 7.0
var spirit_gauge: float = 2.0
var phantom_timer: float = 0.0
var true_seventh_active: bool = false
var phantom_ghost_cd: float = 0.0
var brutal_flash_timer: float = 0.0
var brutal_slash_from: Vector2 = Vector2.ZERO
var brutal_slash_to: Vector2 = Vector2.ZERO

# AI 동료 '등불 기사 도란(Doran)' & 엔딩/보스 조우 컷인 & 전리품 드롭 & 지도 상태
var doran_tex: Texture2D = null
var doran_pos: Vector2 = Vector2(-9999.0, -9999.0)
var doran_summoned: bool = false
var doran_facing: float = 1.0
var doran_atk_cd: float = 1.5
var doran_heal_cd: float = 6.0
var doran_quote: String = ""
var doran_quote_t: float = 0.0
var ending_clock: float = 0.0
var ending_btn_hovered: bool = false
var map_hover_idx: int = -1
var boss_intro_timer: float = 0.0
var boss_intro_max: float = 1.85
var loot_drops: Array[Dictionary] = []
var title_mouse_norm: Vector2 = Vector2.ZERO
var title_hovered_btn: int = -1
var screen_wipe_t: float = 0.0
var screen_wipe_col: Color = Color(1.0, 0.28, 0.18)

# 실시간 힘싸움(CLASH) · 마법 상성 격돌 · 창의적 스킬 활용(지형/카운터실드/분신/염동력바위/증기)
var clash_state: Dictionary = {}
var clash_cooldown: float = 0.0
var mage_element: int = 0 # 0:화염, 1:빙결, 2:물, 3:번개, 4:바람
var floor_zones: Array[Dictionary] = []
var counter_shields: Array[Dictionary] = []
var decoys: Array[Dictionary] = []
var levitated_rocks: Array[Dictionary] = []
var steam_plumes: Array[Dictionary] = []
var meteors: Array[Dictionary] = []

# 몬스터 · 보스 · 드래곤 전용 스킬 오브젝트 (적 운석/바위/장판/회전실드/분신)
var enemy_meteors: Array[Dictionary] = []
var enemy_rocks: Array[Dictionary] = []
var enemy_zones: Array[Dictionary] = []
var enemy_shields: Array[Dictionary] = []
var enemy_decoys: Array[Dictionary] = []

var enemies: Array[Dictionary] = []
var projectiles: Array[Dictionary] = []
var enemy_projs: Array[Dictionary] = []
var telegraphs: Array[Dictionary] = []
var fx_list: Array[Dictionary] = []
var dmg_texts: Array[Dictionary] = []
var corpse_carve: Dictionary = {}
var last_boss_death_pos: Vector2 = Vector2(ROOM_W * 0.65, ROOM_H * 0.5)
var ember_absorb_prog: float = 0.0
var ember_absorb_active: bool = false
var finisher_seq_t: float = 0.0
var finisher_seq_stage: int = 0
var finisher_boss_pos: Vector2 = Vector2.ZERO
var finisher_boss_idx_e: int = -1
var finisher_slash1_a: Vector2 = Vector2.ZERO
var finisher_slash1_b: Vector2 = Vector2.ZERO
var finisher_slash2_a: Vector2 = Vector2.ZERO
var finisher_slash2_b: Vector2 = Vector2.ZERO
var finisher_sealed_boss: bool = false
var boss_tech_count: int = 0
var boss_brutal_count: int = 0
var finisher_reason_title: String = ""
var bgm_vol_level: int = 3
var sfx_vol_level: int = 3
var shake_enabled: bool = true
var dummy_pos: Vector2 = Vector2(968.0, 514.0)
var dummy_flash: float = 0.0
var dummy_shake: float = 0.0
var dummy_dps_dmg: float = 0.0
var dummy_dps_timer: float = 0.0
var dummy_max_hit: int = 0
var dummy_atk_cd: float = 0.0
var dummy_windup: float = 0.0
var tavern_tut_step: int = 0
var tavern_tut_hits: int = 0
var monument_pos: Vector2 = Vector2(98.0, 552.0)
var special_arena_mode: String = ""
var lord_defense_round: int = 0
var lord_fog_delay: float = 0.0
var lord_kneel_taunt: bool = false
var lord_base_max_hp: float = 0.0
var veil_invaded_this_run: bool = false

# 아트 텍스처
var title_cover_tex: Texture2D = null
var title_grad_left: GradientTexture2D = null
var title_grad_bottom: GradientTexture2D = null
var title_art_tex: Texture2D = null
var prologue2_tex: Texture2D = null
var prologue3_tex: Texture2D = null
var prologue4_tex: Texture2D = null
var tavern_bg_tex: Texture2D = null
var stage_bg_texs: Array[Texture2D] = []
var hero_textures: Dictionary = {}
var hero_portraits: Dictionary = {}
var skill_icons: Dictionary = {}
var equip_icons: Dictionary = {}
var paladin_anim_frames: Array[Texture2D] = []
var hero_anim_frames: Dictionary = {}
var boss_anim_frames: Dictionary = {}
var mob_anim_frames: Dictionary = {}
var doran_anim_frames: Array[Texture2D] = []
var doran_atk_anim: float = 0.0
var doran_walk_p: float = 0.0
var doran_vis_face: float = 1.0
var doran_vel: Vector2 = Vector2.ZERO
var doran_event_kind: String = ""
var doran_event_pos: Vector2 = Vector2.ZERO
var doran_event_done_in_room: bool = false
var doran_easter_triggered_in_room: bool = false
var doran_combat_elapsed: float = 0.0
var doran_tavern_pos: Vector2 = Vector2(540.0, 566.0)
var doran_tavern_target: Vector2 = Vector2(560.0, 568.0)
var doran_tavern_vel: Vector2 = Vector2.ZERO
var doran_tavern_vis_face: float = 1.0
var doran_tavern_walk_p: float = 0.0
var doran_tavern_wait: float = 1.4
var tavern_npc_vis_face: Dictionary = {"shadow": 1.0, "merchant": 1.0, "smith": -1.0, "aurelia": 1.0, "evelyn": -1.0}
var druid_form_textures: Dictionary = {}
var druid_form_anim_frames: Dictionary = {}
var druid_morph_t: float = 0.0
var druid_morph_dur: float = 0.38
var druid_prev_tex: Texture2D = null
var druid_morph_col: Color = Color(0.42, 0.96, 0.62)
var skill_chain_t: float = 0.0
var skill_chain_label: String = ""
var mage_prev_element: int = -1
var mage_fusion_window: float = 0.0
var earth_wall_t: float = 0.0
var necro_corpses: Array[Dictionary] = []
var necro_wraiths_t: float = 0.0
var necro_wraith_cd: float = 0.0
var boss_sample_mode: bool = false
var boss_sample_rush_all: bool = false
var boss_sample_timer: float = 0.0
var boss_sample_clears: int = 0
var boss_sample_doran_coop: bool = false
var boss_sample_last_won: bool = false
var npc_textures: Dictionary = {}
var prop_textures: Dictionary = {}
var boss_textures: Array[Texture2D] = []
var boss_telegraph_textures: Dictionary = {}
var chest_textures: Array[Texture2D] = []
var vfx_textures: Dictionary = {}
var vfx_flames: Array[Texture2D] = []
var vfx_flames_gold: Array[Texture2D] = []
var vfx_slash_frames: Array[Texture2D] = []
var vfx_hit_frames: Array[Texture2D] = []
var vfx_magic_frames: Array[Texture2D] = []
var hero_sig_texs: Array[Texture2D] = []
var ending_dawn_tex: Texture2D = null
var studio_emblem_tex: Texture2D = null
var room_gimmicks: Array[Dictionary] = []
var companion_bond_id: String = ""
var boss_fight_took_damage: bool = false
var lighting_pipe: LightingPipelineMod = null
var mega_cutin_state: Dictionary = {}

# UI 노드
var title_ui: CanvasLayer = null
var new_game_btn: Button = null
var continue_btn: Button = null
var title_slots_btn: Button = null
var title_lang_btn: Button = null
var steam_modal_ui: Control = null
var dnd_action: DndActionSystem = DndActionSystemMod.new()
var dnd_ring: DndRingMenu = DndRingMenuMod.new()
var dnd_mouse: DndTacticalMouse = DndTacticalMouseMod.new()
var dnd_sig: DndSignatureCombatMod = DndSignatureCombatMod.new()
var aegis_shield_t: float = 0.0
var sample_demo_btn: Button = null
var title_save_label: Label = null
var prologue_ui: CanvasLayer = null
var prologue_next_btn: Button = null
var prologue_skip_btn: Button = null

var hud_overlay: Control = null
var boss_bar_bg: ColorRect = null
var boss_bar_fill: ColorRect = null
var boss_posture_bg: ColorRect = null
var boss_posture_fill: ColorRect = null
var boss_label: Label = null
var toast_label: Label = null
var toast_timer: float = 0.0
var menu_panel: PanelContainer = null
var menu_title_label: Label = null
var menu_text: Label = null
var menu_btn_box: VBoxContainer = null
var menu_close_btn: Button = null
var sign_label: Label = null
var hero_pick_panel: PanelContainer = null
var hero_pick_title: Label = null
var hero_pick_stats: Label = null
var hero_pick_quote: Label = null
var hero_pick_confirm_btn: Button = null
var hero_pick_close_btn: Button = null
var ritual_panel: PanelContainer = null
var ritual_card_btns: Array[Button] = []
var ritual_reroll_btn: Button = null
var skill_tree_canvas: Control = null
var skill_tree_sel_idx: int = 0
var skill_tree_hover_idx: int = -1
var skill_tree_learn_hovered: bool = false
var skill_tree_close_hovered: bool = false
var skill_tree_trans_hovered: bool = false
var skill_tree_flash_idx: int = -1
var skill_tree_flash_t: float = 0.0
var equip_canvas: Control = null
var equip_sel_kind: String = "slot"
var equip_sel_slot: String = "weapon"
var equip_sel_bag: int = -1
var equip_hover_slot: String = ""
var equip_hover_bag: int = -1
var equip_btn_hover: String = ""
var equip_flash_t: float = 0.0
var equip_flash_msg: String = ""
var equip_flash_col: Color = Color(1.0, 0.88, 0.36)
var equip_last_click_id: String = ""
var equip_last_click_t: float = 0.0
var pause_canvas: Control = null
var stage_clear_canvas: Control = null
var stage_clear_data: Dictionary = {}
var stage_clear_clock: float = 0.0
var stage_clear_hover: int = -1
var stage_hits_taken: int = 0
var stage_start_kills: int = 0
var settings_ui: Control = null
var pause_sel_idx: int = 0
var pause_hover_idx: int = -1
var pause_flash_t: float = 0.0
var pause_flash_msg: String = ""
var room_fade_alpha: float = 0.0

var sfx_streams: Dictionary = {}
var sfx_players: Array[AudioStreamPlayer] = []

# 상업용 듀얼 타이포그래피(명조 세리프 타이틀 + 볼드 고딕 UI) & 후처리(HDR 글로우 · 색수차/비네팅 셰이더) & 타격 스파크
var ui_font: Font = null
var title_font: Font = null
var ui_theme: Theme = null
var post_layer: CanvasLayer = null
var post_rect: ColorRect = null
var post_mat: ShaderMaterial = null
var world_env: WorldEnvironment = null
var impact_fx_power: float = 0.0
var impact_flash_t: float = 0.0
var impact_flash_col: Color = Color(1.0, 0.92, 0.72)
var hit_sparks: Array[Dictionary] = []

# TOP 13 액션 RPG 핵심 메커니즘 융합 상태:
# · 인왕 3: [Z] 강공(사무라이) ↔ 질풍(닌자) 전투 태세 전환
# · V Rising: 처형·정예 토벌 시 적 혈액 정수 흡수 (45초 패시브 버프)
# · 그랑블루 리링크 × 메타포: [G] 링크 버스트(100%) 5연타 오의 + 대각선 시네마틱 컷인
var combat_stance: int = 0
var stance_flash_t: float = 0.0
var swift_ghost_cd: float = 0.0
var blood_type: String = ""
var blood_quality: int = 0
var blood_timer: float = 0.0
var blood_heal_tick: float = 0.0
var link_gauge: float = 0.0
var link_cutin_t: float = 0.0
var link_cutin_max: float = 0.58
var link_cutin_title: String = ""
var link_burst_hits_left: int = 0
var link_burst_cd: float = 0.0
var link_burst_center: Vector2 = Vector2.ZERO
var link_burst_dual: bool = false
var select_demo_mode: int = 0
var hero_cape_pts: Array[Vector2] = []
var death_bursts: Array[Dictionary] = []
var ember_ignite_kills: int = 0
var ember_smite_cd: float = 0.0

func _ready() -> void:
	_init_typography()
	_init_post_processing()
	lighting_pipe = LightingPipelineMod.new()
	lighting_pipe.setup(self)
	_load_art_assets()
	_init_sfx()
	_build_ui()
	_init_embers()
	_enter_title()

func _init_typography() -> void:
	var typo: Dictionary = VisualPipelineMod.create_typography()
	ui_font = typo["ui_font"] as Font
	title_font = typo["title_font"] as Font
	ui_theme = typo["ui_theme"] as Theme

func _init_post_processing() -> void:
	var pp: Dictionary = VisualPipelineMod.setup_post_processing(self)
	world_env = pp["world_env"] as WorldEnvironment
	post_layer = pp["post_layer"] as CanvasLayer
	post_rect = pp["post_rect"] as ColorRect
	post_mat = pp["post_mat"] as ShaderMaterial

func _trigger_impact_juice(power: float, flash_c: Color = Color(1.0, 0.90, 0.62), flash_strength: float = 0.24) -> void:
	impact_fx_power = maxf(impact_fx_power, clampf(power, 0.0, 1.2))
	impact_flash_t = maxf(impact_flash_t, clampf(flash_strength, 0.0, 0.45))
	impact_flash_col = flash_c
	if lighting_pipe != null and (mode == Mode.DUNGEON or mode == Mode.TAVERN):
		lighting_pipe.trigger_burst(player_pos, flash_c, 0.95 + power * 0.85, 2.4 + power * 0.8)

func _update_post_processing(dt: float) -> void:
	if impact_fx_power > 0.0:
		impact_fx_power = maxf(0.0, impact_fx_power - dt * 4.8)
	if impact_flash_t > 0.0:
		impact_flash_t = maxf(0.0, impact_flash_t - dt * 5.2)
	if post_mat == null:
		return
	var low_hp_p: float = 0.0
	if mode == Mode.DUNGEON and GameState.max_hp > 0.0:
		var hrat: float = GameState.hp / GameState.max_hp
		if hrat < 0.34:
			var sev: float = clampf((0.34 - hrat) / 0.26, 0.0, 1.0)
			low_hp_p = sev * (0.62 + sin(anim_clock * 6.5) * 0.38)
	var g_tint: Vector3 = Vector3(1.0, 0.98, 0.96)
	var vig: float = 0.32
	if mode == Mode.DUNGEON:
		var stage_grades: Array[Vector3] = [
			Vector3(0.95, 1.04, 0.96), # ST1 황혼의 숲 (깊은 비취빛)
			Vector3(0.98, 0.92, 1.08), # ST2 저주 묘지 (보랏빛 안개)
			Vector3(1.08, 0.95, 0.90), # ST3 흑요석 성채 (타오르는 앰버)
			Vector3(0.90, 1.00, 1.10), # ST4 설산 신전 (차가운 빙하 청색)
			Vector3(1.12, 0.92, 0.86)  # ST5 적룡 둥지 (진홍 화산열)
		]
		g_tint = stage_grades[clampi(current_stage_idx, 0, stage_grades.size() - 1)]
		vig = 0.38 if phantom_timer > 0.0 else 0.30
	elif mode == Mode.TAVERN:
		g_tint = Vector3(1.06, 0.99, 0.91) # 따뜻한 여명 선술집 등불 색감
		vig = 0.26
	post_mat.set_shader_parameter("impact_burst", impact_fx_power)
	post_mat.set_shader_parameter("low_hp_pulse", low_hp_p)
	post_mat.set_shader_parameter("vignette_amt", vig)
	post_mat.set_shader_parameter("grade_tint", g_tint)
	post_mat.set_shader_parameter("flash_amt", impact_flash_t)
	post_mat.set_shader_parameter("flash_col", Vector3(impact_flash_col.r, impact_flash_col.g, impact_flash_col.b))

func _update_dynamic_lighting(dt: float) -> void:
	if lighting_pipe == null:
		return
	var is_gp: bool = (mode == Mode.TAVERN or mode == Mode.DUNGEON)
	var is_tav: bool = (mode == Mode.TAVERN)
	var is_fog: bool = false
	var env_pts: Array[Dictionary] = []
	if is_tav:
		env_pts = [
			{"pos": Vector2(180.0, 390.0),  "col": Color(1.0, 0.50, 0.14), "energy": 1.25, "scale": 3.0}, # 2.5D 좌측 벽난로 화로
			{"pos": portal_pos,             "col": Color(0.28, 0.78, 1.0), "energy": 1.05, "scale": 2.2}, # 우측 석조 출격 포탈
			{"pos": Vector2(640.0, 145.0),  "col": Color(1.0, 0.72, 0.28), "energy": 0.92, "scale": 2.4}, # 중앙 촛불 샹들리에
			{"pos": Vector2(455.0, 360.0),  "col": Color(1.0, 0.62, 0.22), "energy": 0.62, "scale": 1.6},
			{"pos": Vector2(825.0, 360.0),  "col": Color(1.0, 0.62, 0.22), "energy": 0.62, "scale": 1.6}
		]
	elif mode == Mode.DUNGEON and cur_room_idx >= 0 and cur_room_idx < rooms.size():
		var rm_l: Dictionary = rooms[cur_room_idx]
		is_fog = bool(rm_l.get("curse_fog", false))
		var rtype_l: String = str(rm_l.get("type", ""))
		var b_col_l: Color = Color(0.38, 0.90, 1.0) if rtype_l == "well" else (Color(0.84, 0.42, 1.0) if rtype_l == "secret" or rtype_l == "altar" else Color(1.0, 0.52, 0.16))
		env_pts.append({"pos": Vector2(370.0, 275.0), "col": b_col_l, "energy": 0.72, "scale": 1.9})
		env_pts.append({"pos": Vector2(ROOM_W - 370.0, 275.0), "col": b_col_l, "energy": 0.72, "scale": 1.9})
		env_pts.append({"pos": Vector2(370.0, ROOM_H - 250.0), "col": b_col_l, "energy": 0.72, "scale": 1.9})
		env_pts.append({"pos": Vector2(ROOM_W - 370.0, ROOM_H - 250.0), "col": b_col_l, "energy": 0.72, "scale": 1.9})
		if rtype_l == "camp" or rtype_l == "well" or rtype_l == "boss" or rtype_l == "altar":
			env_pts.append({"pos": Vector2(ROOM_W * 0.5, ROOM_H * 0.5), "col": b_col_l, "energy": 1.05, "scale": 2.8})
		if not loot_drops.is_empty():
			env_pts.append({"pos": loot_drops[0]["pos"] as Vector2, "col": loot_drops[0]["col"] as Color, "energy": 0.82, "scale": 1.6})
	lighting_pipe.update_lighting(dt, anim_clock, is_gp, is_tav, current_stage_idx, is_fog, player_pos, companion_pos, phantom_timer > 0.0, true_seventh_active, env_pts)

func _play_bgm(track_key: String) -> void:
	var bgm_node: Node = get_node_or_null("/root/BGMManager")
	if bgm_node != null:
		if track_key == "boss" and bgm_node.has_method("play_boss_theme"):
			bgm_node.call("play_boss_theme", current_stage_idx)
		elif bgm_node.has_method("play_track"):
			bgm_node.call("play_track", track_key)
	var sb: Node = get_node_or_null("/root/SteamBridge")
	if sb != null and sb.has_method("set_rich_presence"):
		var pres: String = "The Seventh Ember"
		if track_key == "title":
			pres = "Title Screen"
		elif track_key == "tavern":
			pres = "Dawn Tavern · Preparing Expedition"
		elif track_key == "boss":
			var b_nm: String = str(BOSS_SIZES[clampi(current_stage_idx, 0, BOSS_SIZES.size() - 1)].get("name", "Seal Lord"))
			pres = "Boss Rush · " + b_nm if boss_sample_mode else ("Fighting " + b_nm)
		elif track_key.begins_with("stage"):
			pres = "Exploring ST%d (Ascension %d)" % [current_stage_idx + 1, GameState.ng_plus_level]
		sb.call("set_rich_presence", pres)

func _init_embers() -> void:
	embers.clear()
	for i: int in range(42):
		embers.append({
			"pos": Vector2(randf_range(0.0, 1280.0), randf_range(0.0, 720.0)),
			"spd": randf_range(16.0, 52.0),
			"sz": randf_range(1.8, 4.2),
			"phase": randf_range(0.0, TAU)
		})
	weather_particles.clear()
	for j: int in range(48):
		weather_particles.append({
			"pos": Vector2(randf_range(0.0, ROOM_W), randf_range(0.0, ROOM_H)),
			"spd": randf_range(40.0, 110.0),
			"sz": randf_range(1.6, 3.6),
			"phase": randf_range(0.0, TAU)
		})

func _load_image_auto(prefixes: Array[String], exact_stem: String = "") -> Image:
	var dir_path: String = "res://assets/art"
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return null
	var files: Array[String] = []
	dir.list_dir_begin()
	var fname: String = dir.get_next()
	while fname != "":
		if not dir.current_is_dir():
			var clean_name: String = fname.trim_suffix(".remap").trim_suffix(".import")
			var low: String = clean_name.to_lower()
			if (low.ends_with(".png") or low.ends_with(".jpg") or low.ends_with(".jpeg") or low.ends_with(".webp")) and not files.has(clean_name):
				files.append(clean_name)
		fname = dir.get_next()
	dir.list_dir_end()

	# .png를 .jpg/.webp보다 우선 선택하도록 정렬
	files.sort_custom(func(a: String, b: String) -> bool:
		var a_png: int = 0 if a.to_lower().ends_with(".png") else 1
		var b_png: int = 0 if b.to_lower().ends_with(".png") else 1
		if a_png != b_png:
			return a_png < b_png
		return a.to_lower() < b.to_lower()
	)

	if exact_stem != "":
		for f: String in files:
			if f.get_basename().to_lower() == exact_stem.to_lower():
				return _read_img_file(dir_path.path_join(f))
	for p: String in prefixes:
		var pl: String = p.to_lower()
		for f: String in files:
			var base: String = f.get_basename().to_lower()
			if base == pl:
				return _read_img_file(dir_path.path_join(f))
		for f: String in files:
			var base: String = f.get_basename().to_lower()
			if base.begins_with(pl):
				return _read_img_file(dir_path.path_join(f))
	return null

func _read_img_file(res_path: String) -> Image:
	# 로컬 프로젝트 폴더에 최신 수정 PNG가 있으면 .godot 캐시보다 우선 로드 (PCK 익스포트 시 ResourceLoader 폴백)
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(abs_path):
		var img: Image = Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			return img
	if ResourceLoader.exists(res_path):
		var res: Resource = load(res_path)
		if res is Texture2D:
			var tex_img: Image = (res as Texture2D).get_image()
			if tex_img != null and not tex_img.is_empty():
				return tex_img.duplicate() as Image
	return null

func _img_to_bg_tex(img: Image) -> Texture2D:
	if img == null or img.is_empty():
		return null
	if img.get_width() > 1280:
		img.resize(1280, 720, Image.INTERPOLATE_BILINEAR)
	return ImageTexture.create_from_image(img)

func _load_art_assets() -> void:
	title_cover_tex = _img_to_bg_tex(_load_image_auto(["title_cover_clean", "title_cover"]))
	title_art_tex = _img_to_bg_tex(_load_image_auto(["title_key_art"]))
	if title_cover_tex == null:
		title_cover_tex = title_art_tex
	prologue2_tex = _img_to_bg_tex(_load_image_auto(["prologue_2", "prologue2"]))
	prologue3_tex = _img_to_bg_tex(_load_image_auto(["prologue_3", "prologue3"]))
	prologue4_tex = _img_to_bg_tex(_load_image_auto(["prologue_4", "prologue4"]))
	tavern_bg_tex = _img_to_bg_tex(_load_image_auto(["tavern_bg", "Gemini_Generated_Image_uf5jiquf5jiquf5j"]))

	# heroes_sprites.png (4x2): 0~6 = 플레이어블 7영웅, 7 = 정보상 섀도우 NPC
	var hero_img: Image = _load_image_auto(["heroes_sprites", "Gemini_Generated_Image_uf5jiquf5jiquf5j (1)"])
	var hero_cells: Array[Texture2D] = _slice_image(hero_img, 4, 2, 160)
	var order: Array[String] = GameState.HERO_ORDER
	for i: int in range(mini(hero_cells.size(), order.size())):
		hero_textures[order[i]] = hero_cells[i]
	if hero_cells.size() >= 8:
		npc_textures["shadow"] = hero_cells[7]

	# 고퀄리티 7영웅 일러스트 초상화 크롭 (heroes_6_sheet.jpg + hidden_heroes_2_sheet.jpg)
	var h6_img: Image = _load_image_auto(["heroes_6_sheet"])
	if h6_img != null and not h6_img.is_empty():
		var h6_crops: Dictionary = {
			"paladin": Rect2i(124, 52, 322, 268),
			"cleric": Rect2i(932, 62, 326, 258),
			"elf": Rect2i(124, 396, 322, 268),
			"mage": Rect2i(526, 404, 326, 260),
			"druid": Rect2i(932, 396, 326, 268)
		}
		for hk_v: Variant in h6_crops.keys():
			var hk: String = str(hk_v)
			var r_c: Rect2i = h6_crops[hk] as Rect2i
			if r_c.position.x + r_c.size.x <= h6_img.get_width() and r_c.position.y + r_c.size.y <= h6_img.get_height():
				hero_portraits[hk] = ImageTexture.create_from_image(h6_img.get_region(r_c))
	var h2_img: Image = _load_image_auto(["hidden_heroes_2_sheet"])
	if h2_img != null and not h2_img.is_empty():
		var h2_crops: Dictionary = {
			"berserker": Rect2i(82, 82, 578, 608),
			"necromancer": Rect2i(748, 82, 520, 608)
		}
		for hk2_v: Variant in h2_crops.keys():
			var hk2: String = str(hk2_v)
			var r_c2: Rect2i = h2_crops[hk2] as Rect2i
			if r_c2.position.x + r_c2.size.x <= h2_img.get_width() and r_c2.position.y + r_c2.size.y <= h2_img.get_height():
				hero_portraits[hk2] = ImageTexture.create_from_image(h2_img.get_region(r_c2))

	# 18종 고퀄리티 다크 판타지 픽셀 스킬 & 전투 HUD 아이콘 로드
	var icon_keys: Array[String] = [
		"swift_combo", "swift_pursuit", "swift_blood",
		"guard_brink", "guard_reflect", "guard_poise",
		"spirit_double", "spirit_brutal", "spirit_phantom",
		"hero_paladin", "hero_berserker", "hero_cleric",
		"hero_elf", "hero_mage", "hero_druid", "hero_necromancer",
		"hud_potion", "hud_dash"
	]
	for ik: String in icon_keys:
		var ic_img: Image = _read_img_file("res://assets/art/icons/" + ik + ".png")
		if ic_img != null and not ic_img.is_empty():
			skill_icons[ik] = ImageTexture.create_from_image(ic_img)

	# 10종 리니지 클래식 스타일 32비트 장비 아이콘 로드 (투명 배경 128x128 PNG)
	var eq_keys: Array[String] = [
		"eq_weapon", "eq_helm", "eq_armor", "eq_cloak", "eq_shield",
		"eq_gloves", "eq_boots", "eq_ring", "eq_amulet", "eq_belt"
	]
	for ek: String in eq_keys:
		var eq_img: Image = _read_img_file("res://assets/art/equip/" + ek + ".png")
		if eq_img != null and not eq_img.is_empty():
			equip_icons[ek] = ImageTexture.create_from_image(eq_img)

	# 11종 고퀄리티 선술집·던전 32비트 픽셀 오브젝트 로드 (투명 배경 PNG — 잔여 도형 소품 0% 완전 통일!)
	var hq_prop_keys: Array[String] = [
		"oath_monument", "training_dummy", "iron_brazier", "rune_pillar",
		"gimmick_spore_pod", "gimmick_ember_urn", "gimmick_soul_lantern",
		"prop_chalice", "prop_barrel", "prop_lever_off", "prop_lever_on"
	]
	for pk_h: String in hq_prop_keys:
		var hp_img: Image = _read_img_file("res://assets/art/props/" + pk_h + ".png")
		if hp_img != null and not hp_img.is_empty():
			prop_textures[pk_h] = ImageTexture.create_from_image(hp_img)

	# 7영웅 전원 통합 32비트 6등신 다크판타지 멀티프레임 애니메이션 로드! (구버전 2.5등신 알만툴 도트 완전 교체!)
	for hk_a: String in ["paladin", "berserker", "mage"]:
		var h_arr: Array[Texture2D] = []
		for fi_h: int in range(8):
			var f_img: Image = _read_img_file("res://assets/art/anim/%s_%d.png" % [hk_a, fi_h])
			if f_img != null and not f_img.is_empty():
				h_arr.append(ImageTexture.create_from_image(f_img))
		if h_arr.size() >= 8:
			hero_anim_frames[hk_a] = h_arr
			if hk_a == "paladin":
				paladin_anim_frames = h_arr
				hero_textures["paladin"] = h_arr[4]
			else:
				hero_textures[hk_a] = h_arr[0]
	if not hero_anim_frames.has("paladin"):
		var pal_anim_img: Image = _load_image_auto(["anim_paladin"])
		paladin_anim_frames = _slice_image(pal_anim_img, 4, 2, 160)
		if paladin_anim_frames.size() >= 8:
			hero_anim_frames["paladin"] = paladin_anim_frames
			hero_textures["paladin"] = paladin_anim_frames[4]
	for hk_2: String in ["cleric", "elf", "druid", "necromancer"]:
		var h2_arr: Array[Texture2D] = []
		for fi_2: int in range(8):
			var f2_img: Image = _read_img_file("res://assets/art/anim/%s_%d.png" % [hk_2, fi_2])
			if f2_img != null and not f2_img.is_empty():
				h2_arr.append(ImageTexture.create_from_image(f2_img))
		if h2_arr.size() >= 8:
			hero_anim_frames[hk_2] = h2_arr
			hero_textures[hk_2] = h2_arr[4]
		elif h2_arr.size() >= 2:
			hero_anim_frames[hk_2] = h2_arr
			hero_textures[hk_2] = h2_arr[0]

	# ST1 그롬 (8프레임) & ST5 고대 적룡왕 이그니스 (8프레임)
	var grom_arr: Array[Texture2D] = []
	var ignis_arr: Array[Texture2D] = []
	for fi_b: int in range(8):
		var g_img: Image = _read_img_file("res://assets/art/anim/boss_grom_%d.png" % fi_b)
		if g_img != null and not g_img.is_empty():
			grom_arr.append(ImageTexture.create_from_image(g_img))
		var ig_img: Image = _read_img_file("res://assets/art/anim/boss_ignis_%d.png" % fi_b)
		if ig_img != null and not ig_img.is_empty():
			ignis_arr.append(ImageTexture.create_from_image(ig_img))
	if grom_arr.size() >= 8:
		boss_anim_frames[0] = grom_arr
	if ignis_arr.size() >= 8:
		boss_anim_frames[4] = ignis_arr

	# 귀염귀염 둥글둥글 등불 기사 도란 (신규 4프레임: 0=대기, 1~2=아장아장 걷기, 3=등불 축복!)
	var doran_4: Array[Texture2D] = []
	for fi_d: int in range(4):
		var d4_img: Image = _read_img_file("res://assets/art/anim/doran_%d.png" % fi_d)
		if d4_img != null and not d4_img.is_empty():
			doran_4.append(ImageTexture.create_from_image(d4_img))
	if doran_4.size() >= 4:
		doran_anim_frames = doran_4
		doran_tex = doran_4[0]

	# ST2 리치 로드 / ST3 다크로드 / ST4 서리 와이번 (신규 4프레임 우선 로드 -> 레거시 폴백)
	var mid_keys_4: Array[String] = ["boss_lich", "boss_darklord", "boss_wyvern"]
	for mi_b: int in range(mid_keys_4.size()):
		var mb4_arr: Array[Texture2D] = []
		for fi_m4: int in range(4):
			var m4_img: Image = _read_img_file("res://assets/art/anim/m4_%s_%d.png" % [mid_keys_4[mi_b], fi_m4])
			if m4_img != null and not m4_img.is_empty():
				mb4_arr.append(ImageTexture.create_from_image(m4_img))
		if mb4_arr.size() >= 4:
			boss_anim_frames[mi_b + 1] = mb4_arr
	if not boss_anim_frames.has(1) or doran_anim_frames.is_empty():
		var mid_all: Array[Texture2D] = []
		for fi_m: int in range(8):
			var m_img: Image = _read_img_file("res://assets/art/anim/midboss_%d.png" % fi_m)
			if m_img != null and not m_img.is_empty():
				mid_all.append(ImageTexture.create_from_image(m_img))
		if mid_all.size() >= 8:
			if not boss_anim_frames.has(1):
				boss_anim_frames[1] = [mid_all[0], mid_all[1]]
			if not boss_anim_frames.has(2):
				boss_anim_frames[2] = [mid_all[2], mid_all[3]]
			if not boss_anim_frames.has(3):
				boss_anim_frames[3] = [mid_all[4], mid_all[5]]
			if doran_anim_frames.is_empty():
				doran_anim_frames = [mid_all[6], mid_all[7]]

	# 전체 던전 몬스터 + 신규 영상 영감 2종(진홍 심연 궁수 · 폭풍 화염 약탈자) 4프레임 풀 모션 로드!
	var m4_mob_keys: Array[String] = [
		"skeleton", "warrior", "mage", "charger",
		"abyss_stalker", "rift_weaver", "blight_slime", "burrow_wyrm",
		"abyss_darkrai", "ashen_groudon", "void_giratina",
		"abyss_behemoth", "solar_sentinel",
		"crimson_archer", "stormfire_reaver"
	]
	for mk4: String in m4_mob_keys:
		var m4_arr: Array[Texture2D] = []
		for fi_m4: int in range(4):
			var m4_i: Image = _read_img_file("res://assets/art/anim/m4_%s_%d.png" % [mk4, fi_m4])
			if m4_i != null and not m4_i.is_empty():
				m4_arr.append(ImageTexture.create_from_image(m4_i))
		if m4_arr.size() >= 4:
			mob_anim_frames[mk4] = m4_arr

	# 대드루이드 노아 6대 변신 폼 (1:늑대 2:곰 3:서리비룡 4:리바이어던 5:비취용신 6:태양불사조 — 각 4프레임!)
	for df_id: int in range(1, 7):
		var df_arr: Array[Texture2D] = []
		for fi_df: int in range(4):
			var df4_img: Image = _read_img_file("res://assets/art/anim/druid_f%d_%d.png" % [df_id, fi_df])
			if df4_img != null and not df4_img.is_empty():
				df_arr.append(ImageTexture.create_from_image(df4_img))
		if df_arr.size() >= 4:
			druid_form_anim_frames[df_id] = df_arr
			druid_form_textures[df_id] = df_arr[0]
	for df_i: int in [4, 5, 6]:
		if not druid_form_textures.has(df_i):
			var df_img: Image = _read_img_file("res://assets/art/druid_form_%d.png" % df_i)
			if df_img != null and not df_img.is_empty():
				druid_form_textures[df_i] = ImageTexture.create_from_image(df_img)

	# 32비트 픽셀 아트 VFX 스프라이트 팩 로드 (불꽃·날개·마법진·비룡알·함정가시 — 벡터 도형 완전 탈피!)
	vfx_flames.clear()
	vfx_flames_gold.clear()
	for fi_v: int in range(4):
		var vf_i: Image = _read_img_file("res://assets/art/vfx/vfx_flame_%d.png" % fi_v)
		if vf_i != null and not vf_i.is_empty():
			vfx_flames.append(ImageTexture.create_from_image(vf_i))
		var vfg_i: Image = _read_img_file("res://assets/art/vfx/vfx_flame_gold_%d.png" % fi_v)
		if vfg_i != null and not vfg_i.is_empty():
			vfx_flames_gold.append(ImageTexture.create_from_image(vfg_i))
	for vk_s: String in ["wing_gold", "wing_crimson", "magic_circle", "dragon_egg", "spike_down", "spike_up", "mega_stone"]:
		var vt_i: Image = _read_img_file("res://assets/art/vfx/vfx_%s.png" % vk_s)
		if vt_i != null and not vt_i.is_empty():
			vfx_textures[vk_s] = ImageTexture.create_from_image(vt_i)

	# 신규 선술집 거점 NPC 2인 (고대 학자 아우렐리아 · 치유의 수녀 에블린)
	var aur_img: Image = _read_img_file("res://assets/art/npc_aurelia.png")
	if aur_img != null and not aur_img.is_empty():
		npc_textures["aurelia"] = ImageTexture.create_from_image(aur_img)
	var ev_img: Image = _read_img_file("res://assets/art/npc_evelyn.png")
	if ev_img != null and not ev_img.is_empty():
		npc_textures["evelyn"] = ImageTexture.create_from_image(ev_img)

	# doran_druid_sprites.png (레거시 폴백 — 신규 4프레임 도란·드루이드가 없을 때만 사용!)
	if doran_tex == null or not druid_form_textures.has(1):
		var druid_img: Image = _load_image_auto(["doran_druid_sprites"])
		var druid_cells: Array[Texture2D] = _slice_image(druid_img, 3, 2, 160)
		if doran_tex == null and druid_cells.size() >= 1:
			doran_tex = druid_cells[0]
		if druid_cells.size() >= 5:
			if not druid_form_textures.has(1):
				druid_form_textures[1] = druid_cells[2]
			if not druid_form_textures.has(2):
				druid_form_textures[2] = druid_cells[3]
			if not druid_form_textures.has(3):
				druid_form_textures[3] = druid_cells[4]

	# props_gimmicks_sprites.png (2x2): 0=기둥, 1=게시판, 2=피의제단, 3=전사 유해
	var props_img: Image = _load_image_auto(["props_gimmicks_sprites"])
	var prop_cells: Array[Texture2D] = _slice_image(props_img, 2, 2, 160)
	var prop_keys: Array[String] = ["pillar", "board", "altar", "corpse"]
	for i: int in range(mini(prop_cells.size(), prop_keys.size())):
		prop_textures[prop_keys[i]] = prop_cells[i]

	var npc_img: Image = _load_image_auto(["npcs_mobs_sprites", "Gemini_Generated_Image_uf5jiquf5jiquf5j (2)"])
	var npc_keys: Array[String] = ["merchant", "smith", "fairy", "skeleton", "warrior", "mage", "charger", "well"]
	var npc_cells: Array[Texture2D] = _slice_image(npc_img, 4, 2, 160)
	for i: int in range(mini(npc_cells.size(), npc_keys.size())):
		npc_textures[npc_keys[i]] = npc_cells[i]

	# 신형 6등신 32비트 다크판타지 선술집 4대 NPC (상인·대장간·섀도우·요정)로 최우선 덮어쓰기!
	for hq_npc: String in ["merchant", "smith", "shadow", "fairy"]:
		var hq_n_img: Image = _read_img_file("res://assets/art/npc_" + hq_npc + ".png")
		if hq_n_img != null and not hq_n_img.is_empty():
			npc_textures[hq_npc] = ImageTexture.create_from_image(hq_n_img)

	var boss_img: Image = _load_image_auto(["bosses_sprites", "Gemini_Generated_Image_uf5jiquf5jiquf5j (3)"])
	boss_textures = _slice_image(boss_img, 3, 2, 224)

	var chest_img: Image = _load_image_auto(["chests_mimics_sprites", "Gemini_Generated_Image_4f5444f5444f5444"])
	chest_textures = _slice_image(chest_img, 2, 2, 144)

	stage_bg_texs.clear()
	for i: int in range(5):
		var n: int = i + 1
		var st_img: Image = _load_image_auto([
			"stage" + str(n) + "_bg",
			"Gemini_Generated_Image_dglwpmdglwpmdglw (" + str(n) + ")"
		])
		stage_bg_texs.append(_img_to_bg_tex(st_img))
	# 신규 32비트 픽셀아트 VFX 스프라이트 시트 로드 (검기 4프레임 · 원소 타격 폭발 4종 · 마법진/빛기둥 4종!)
	vfx_slash_frames.clear()
	vfx_hit_frames.clear()
	vfx_magic_frames.clear()
	for vi_s: int in range(4):
		var vs_img: Image = _read_img_file("res://assets/art/vfx/vfx_slash_%d.png" % vi_s)
		if vs_img != null:
			vfx_slash_frames.append(ImageTexture.create_from_image(vs_img))
		var vh_img: Image = _read_img_file("res://assets/art/vfx/vfx_hit_%d.png" % vi_s)
		if vh_img != null:
			vfx_hit_frames.append(ImageTexture.create_from_image(vh_img))
		var vm_img: Image = _read_img_file("res://assets/art/vfx/vfx_magic_%d.png" % vi_s)
		if vm_img != null:
			vfx_magic_frames.append(ImageTexture.create_from_image(vm_img))
	# 5대 군주 전용 공격 예비동작(Telegraph) 원화 로드
	boss_telegraph_textures.clear()
	for bt_i: int in range(5):
		var bt_img: Image = _read_img_file("res://assets/art/anim/boss_telegraph_%d.png" % bt_i)
		if bt_img != null:
			boss_telegraph_textures[bt_i] = ImageTexture.create_from_image(bt_img)
	# 7영웅 시그니처 VFX(0~6) + 보스 2페이즈 노바(7) & 진엔딩 여명 일러스트 로드
	hero_sig_texs.clear()
	for hs_i: int in range(8):
		var hs_img: Image = _read_img_file("res://assets/art/vfx/hero_sig_%d.png" % hs_i)
		if hs_img != null:
			hero_sig_texs.append(ImageTexture.create_from_image(hs_img))
	var ed_img: Image = _read_img_file("res://assets/art/ending_dawn.png")
	if ed_img != null:
		ending_dawn_tex = ImageTexture.create_from_image(ed_img)
	var se_img: Image = _read_img_file("res://assets/art/studio_emblem.png")
	if se_img != null:
		studio_emblem_tex = ImageTexture.create_from_image(se_img)

func _slice_image(img: Image, cols: int, rows: int, target_px: int) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	if img == null or img.is_empty():
		return out
	img.convert(Image.FORMAT_RGBA8)
	var cw: int = int(img.get_width() / cols)
	var ch: int = int(img.get_height() / rows)
	for r: int in range(rows):
		for c: int in range(cols):
			var cell: Image = img.get_region(Rect2i(c * cw + 6, r * ch + 6, maxi(1, cw - 12), maxi(1, ch - 12)))
			if cell.get_width() > target_px or cell.get_height() > target_px:
				cell.resize(target_px, target_px, Image.INTERPOLATE_NEAREST)
			_apply_chroma_key(cell)
			out.append(ImageTexture.create_from_image(cell))
	return out

func _apply_chroma_key(img: Image) -> void:
	var w: int = img.get_width()
	var h: int = img.get_height()
	for y: int in range(h):
		for x: int in range(w):
			var c: Color = img.get_pixel(x, y)
			var magenta_score: float = (c.r + c.b) - c.g * 2.0
			if magenta_score > 0.50 and c.g < 0.44:
				img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
			elif magenta_score > 0.22 and c.g < 0.50:
				var fixed: Color = c
				fixed.r = minf(c.r, c.g + 0.14)
				fixed.b = minf(c.b, c.g + 0.14)
				fixed.a = clampf(1.0 - (magenta_score - 0.22) * 2.8, 0.0, 1.0)
				img.set_pixel(x, y, fixed)

func _init_sfx() -> void:
	# 전용 SFX 오디오 버스 구성 & 사용자 환경설정 로드
	var sfx_bus_idx: int = AudioServer.get_bus_index("SFX")
	if sfx_bus_idx == -1:
		AudioServer.add_bus()
		sfx_bus_idx = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(sfx_bus_idx, "SFX")
		AudioServer.set_bus_send(sfx_bus_idx, &"Master")
	SettingsManagerMod.load_settings()
	SettingsManagerMod.apply_all(get_node_or_null("/root/BGMManager"))
	AchievementI18nMod.load_achievements()
	sfx_streams = SfxBankMod.build_streams()
	for i: int in range(12):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = &"SFX"
		p.volume_db = -9.5
		add_child(p)
		sfx_players.append(p)

func _play_sfx(key: String) -> void:
	if sfx_vol_level <= 0 or not sfx_streams.has(key):
		return
	var stream: AudioStream = sfx_streams[key] as AudioStream
	if stream == null:
		return
	var db_map: Array[float] = [-80.0, -14.0, -6.0, 0.0]
	var vol_db: float = db_map[clampi(sfx_vol_level, 0, 3)]
	var pitch_v: float = 1.0
	if key == "hit" or key == "slash" or key == "crit" or key == "magic" or key == "roll" or key == "guard_block":
		pitch_v = randf_range(0.89, 1.13)
	elif key == "parry" or key == "brutal" or key == "warn":
		pitch_v = randf_range(0.95, 1.07)
	var played_main: bool = false
	for p: AudioStreamPlayer in sfx_players:
		if not p.playing:
			p.volume_db = vol_db
			p.pitch_scale = pitch_v
			p.stream = stream
			p.play()
			played_main = true
			break
	if not played_main:
		sfx_players[0].volume_db = vol_db
		sfx_players[0].pitch_scale = pitch_v
		sfx_players[0].stream = stream
		sfx_players[0].play()
	# 시네마틱 타격감 보강: 치명타·브루탈·포효·단조 시 묵직한 저음 서브베이스 레이어 동시 출력!
	if (key == "crit" or key == "brutal" or key == "boss_roar" or key == "forge_done") and sfx_streams.has("hit"):
		for pb: AudioStreamPlayer in sfx_players:
			if not pb.playing:
				pb.volume_db = vol_db - 4.0
				pb.pitch_scale = randf_range(0.54, 0.64)
				pb.stream = sfx_streams["hit"] as AudioStream
				pb.play()
				break

func _style_fantasy_button(btn: Button, accent: Color, font_size: int = 20, secondary: bool = false) -> void:
	# 절제된 흑요석 철판 + 좌측 포인트 바 + 앤틱 브론즈 헤어라인 테두리 (무지개 네온 배제)
	var muted_edge: Color = Color(0.56, 0.45, 0.26, 0.72) if not secondary else Color(0.34, 0.31, 0.38, 0.65)
	var accent_bar: Color = accent.lerp(Color(0.86, 0.68, 0.32), 0.30)
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = Color(0.052, 0.048, 0.072, 0.90) if secondary else Color(0.074, 0.064, 0.096, 0.95)
	normal.border_color = muted_edge
	normal.border_width_left = 3
	normal.border_width_right = 1
	normal.border_width_top = 1
	normal.border_width_bottom = 2
	normal.set_corner_radius_all(2)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	normal.content_margin_top = 6
	normal.content_margin_bottom = 6
	normal.shadow_color = Color(0.0, 0.0, 0.0, 0.52)
	normal.shadow_size = 3
	normal.shadow_offset = Vector2(0.0, 2.0)
	if not secondary:
		normal.border_color = Color(accent_bar.r * 0.76, accent_bar.g * 0.72, accent_bar.b * 0.66, 0.78)

	var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.12, 0.095, 0.13, 0.97) if secondary else Color(0.17, 0.11, 0.085, 0.98)
	hover.border_color = Color(0.86, 0.76, 0.56, 0.92) if secondary else Color(0.98, 0.84, 0.44, 0.98)
	hover.border_width_left = 4
	hover.shadow_color = Color(0.96, 0.64, 0.24, 0.16 if secondary else 0.30)
	hover.shadow_size = 7

	var pressed_sb: StyleBoxFlat = hover.duplicate() as StyleBoxFlat
	pressed_sb.bg_color = Color(0.12, 0.08, 0.07, 0.98)
	pressed_sb.border_width_bottom = 1

	var disabled_sb: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	disabled_sb.bg_color = Color(0.042, 0.040, 0.058, 0.62)
	disabled_sb.border_color = Color(0.28, 0.27, 0.33, 0.52)
	disabled_sb.border_width_left = 2
	disabled_sb.shadow_size = 0

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_stylebox_override("disabled", disabled_sb)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color(0.78, 0.76, 0.74) if secondary else Color(0.96, 0.92, 0.82))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.80))
	btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.84, 0.46))
	btn.add_theme_color_override("font_disabled_color", Color(0.46, 0.46, 0.52))
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.mouse_entered.connect(func() -> void:
		if not btn.disabled:
			_play_sfx("ui_hover")
	)

func _style_editorial_title_btn(btn: Button, accent: Color) -> void:
	# 다크 판타지 일체형 먹빛 유리 + 절제된 앤틱 골드 테두리 버튼 (배경 일러스트와 자연스럽게 조화)
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = Color(0.045, 0.035, 0.055, 0.64)
	normal.border_color = Color(accent.r, accent.g, accent.b, 0.48)
	normal.set_border_width_all(1)
	normal.border_width_left = 2
	normal.set_corner_radius_all(3)
	normal.content_margin_left = 18
	normal.content_margin_right = 16
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8

	var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.14, 0.075, 0.055, 0.84)
	hover.border_color = Color(1.0, 0.84, 0.46, 0.96)
	hover.border_width_left = 3
	hover.shadow_color = Color(1.0, 0.56, 0.22, 0.26)
	hover.shadow_size = 10

	var pressed_sb: StyleBoxFlat = hover.duplicate() as StyleBoxFlat
	pressed_sb.bg_color = Color(0.22, 0.11, 0.06, 0.92)

	var disabled_sb: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	disabled_sb.bg_color = Color(0.035, 0.03, 0.045, 0.42)
	disabled_sb.border_color = Color(0.38, 0.36, 0.42, 0.28)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_stylebox_override("disabled", disabled_sb)
	btn.add_theme_font_size_override("font_size", 16)
	btn.add_theme_color_override("font_color", Color(0.94, 0.89, 0.78))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.82))
	btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.80, 0.44))
	btn.add_theme_color_override("font_disabled_color", Color(0.50, 0.48, 0.54))
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.mouse_entered.connect(func() -> void:
		if not btn.disabled:
			_play_sfx("ui_hover")
	)

func _build_ui() -> void:
	# 부드러운 GPU 그라데이션 텍스처 (세로 띠 밴딩 없이 일러스트와 자연스럽게 블렌딩)
	var g_left: Gradient = Gradient.new()
	g_left.set_color(0, Color(0.02, 0.015, 0.03, 0.62))
	g_left.set_color(1, Color(0.02, 0.015, 0.03, 0.0))
	title_grad_left = GradientTexture2D.new()
	title_grad_left.gradient = g_left
	title_grad_left.fill = GradientTexture2D.FILL_LINEAR
	title_grad_left.fill_from = Vector2(0.0, 0.5)
	title_grad_left.fill_to = Vector2(1.0, 0.5)
	title_grad_left.width = 256
	title_grad_left.height = 16

	var g_bot: Gradient = Gradient.new()
	g_bot.set_color(0, Color(0.015, 0.012, 0.025, 0.0))
	g_bot.set_color(1, Color(0.015, 0.012, 0.025, 0.86))
	title_grad_bottom = GradientTexture2D.new()
	title_grad_bottom.gradient = g_bot
	title_grad_bottom.fill = GradientTexture2D.FILL_LINEAR
	title_grad_bottom.fill_from = Vector2(0.5, 0.0)
	title_grad_bottom.fill_to = Vector2(0.5, 1.0)
	title_grad_bottom.width = 16
	title_grad_bottom.height = 256

	# 1) 타이틀 화면 UI (하단 좌측 어두운 전경 위 — 7영웅·등불 기사·적룡 일러스트를 전혀 가리지 않음!)
	title_ui = CanvasLayer.new()
	title_ui.layer = 12
	add_child(title_ui)

	new_game_btn = Button.new()
	new_game_btn.text = "새 원정 시작"
	new_game_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	new_game_btn.position = Vector2(68.0, 492.0)
	new_game_btn.size = Vector2(292.0, 42.0)
	_style_editorial_title_btn(new_game_btn, Color(0.92, 0.68, 0.34))
	new_game_btn.pressed.connect(_on_new_game_pressed)
	title_ui.add_child(new_game_btn)

	continue_btn = Button.new()
	continue_btn.text = "◈   불씨 이어받기"
	continue_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	continue_btn.position = Vector2(68.0, 542.0)
	continue_btn.size = Vector2(292.0, 42.0)
	_style_editorial_title_btn(continue_btn, Color(0.76, 0.62, 0.36))
	continue_btn.pressed.connect(_on_continue_pressed)
	title_ui.add_child(continue_btn)

	sample_demo_btn = Button.new()
	sample_demo_btn.text = "군주 연전 (Boss Rush)"
	sample_demo_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	sample_demo_btn.position = Vector2(68.0, 592.0)
	sample_demo_btn.size = Vector2(292.0, 42.0)
	_style_editorial_title_btn(sample_demo_btn, Color(1.0, 0.38, 0.24))
	sample_demo_btn.pressed.connect(_on_sample_demo_pressed)
	title_ui.add_child(sample_demo_btn)

	# 스팀 글로벌 출시용 우하단 컴팩트 유틸 버튼 (3슬롯 세이브 + 한국어/English 실시간 전환!)
	title_slots_btn = Button.new()
	title_slots_btn.text = "◈  세이브 슬롯 (3)"
	title_slots_btn.position = Vector2(900.0, 650.0)
	title_slots_btn.size = Vector2(182.0, 38.0)
	_style_fantasy_button(title_slots_btn, Color(0.84, 0.66, 0.30), 13, true)
	title_slots_btn.pressed.connect(_on_title_slots_pressed)
	title_ui.add_child(title_slots_btn)

	title_lang_btn = Button.new()
	title_lang_btn.text = "한국어 / EN"
	title_lang_btn.position = Vector2(1094.0, 650.0)
	title_lang_btn.size = Vector2(146.0, 38.0)
	_style_fantasy_button(title_lang_btn, Color(0.62, 0.78, 0.94), 13, true)
	title_lang_btn.pressed.connect(_on_title_lang_pressed)
	title_ui.add_child(title_lang_btn)

	title_save_label = Label.new()
	title_save_label.position = Vector2(70.0, 646.0)
	title_save_label.size = Vector2(540.0, 26.0)
	title_save_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title_save_label.add_theme_font_size_override("font_size", 12)
	title_save_label.add_theme_color_override("font_color", Color(0.76, 0.78, 0.84, 0.90))
	title_save_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ui_theme != null:
		new_game_btn.theme = ui_theme
		continue_btn.theme = ui_theme
		sample_demo_btn.theme = ui_theme
		title_slots_btn.theme = ui_theme
		title_lang_btn.theme = ui_theme
		title_save_label.theme = ui_theme
		if title_font != null:
			new_game_btn.add_theme_font_override("font", title_font)
			continue_btn.add_theme_font_override("font", title_font)
			sample_demo_btn.add_theme_font_override("font", title_font)
	title_ui.add_child(title_save_label)

	# 2) 프롤로그 UI (다크 판타지 금테/철판 버튼)
	prologue_ui = CanvasLayer.new()
	prologue_ui.layer = 10
	add_child(prologue_ui)

	prologue_next_btn = Button.new()
	prologue_next_btn.text = "다음 서사  ›"
	prologue_next_btn.position = Vector2(944.0, 668.0)
	prologue_next_btn.size = Vector2(154.0, 36.0)
	_style_fantasy_button(prologue_next_btn, Color(0.82, 0.60, 0.26), 15, false)
	prologue_next_btn.pressed.connect(_advance_prologue)
	prologue_ui.add_child(prologue_next_btn)

	prologue_skip_btn = Button.new()
	prologue_skip_btn.text = "건너뛰기  »"
	prologue_skip_btn.position = Vector2(1110.0, 668.0)
	prologue_skip_btn.size = Vector2(132.0, 36.0)
	_style_fantasy_button(prologue_skip_btn, Color(0.46, 0.43, 0.50), 14, true)
	prologue_skip_btn.pressed.connect(_finish_prologue)
	prologue_ui.add_child(prologue_skip_btn)

	# 3) 인게임 HUD: 엘든링 × 디아블로 비주얼 HUD 오버레이 (텍스트 나열 제거, 초상화 없음)
	hud_overlay = HUD_OVERLAY_SCRIPT.new() as Control
	hud_overlay.set("vfx_flames", vfx_flames)
	hud_overlay.set("vfx_flames_gold", vfx_flames_gold)
	if vfx_textures.has("mega_stone"):
		hud_overlay.set("icon_mega_stone", vfx_textures["mega_stone"] as Texture2D)
	ui_layer.add_child(hud_overlay)

	boss_bar_bg = ColorRect.new()
	boss_bar_bg.color = Color(0.08, 0.03, 0.05, 0.90)
	boss_bar_bg.position = Vector2(340.0, 38.0)
	boss_bar_bg.size = Vector2(600.0, 20.0)
	boss_bar_bg.visible = false
	boss_bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(boss_bar_bg)

	boss_bar_fill = ColorRect.new()
	boss_bar_fill.color = Color(0.86, 0.16, 0.18, 1.0)
	boss_bar_fill.position = Vector2(3.0, 3.0)
	boss_bar_fill.size = Vector2(594.0, 14.0)
	boss_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_bar_bg.add_child(boss_bar_fill)

	# 카잔식 보스 하얀 기력(Posture) 게이지 바 (상단 중앙 배치 — 하단 7불씨 UI와 겹침 ZERO!)
	boss_posture_bg = ColorRect.new()
	boss_posture_bg.color = Color(0.08, 0.07, 0.10, 0.90)
	boss_posture_bg.position = Vector2(340.0, 61.0)
	boss_posture_bg.size = Vector2(600.0, 8.0)
	boss_posture_bg.visible = false
	boss_posture_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(boss_posture_bg)

	boss_posture_fill = ColorRect.new()
	boss_posture_fill.color = Color(0.95, 0.94, 0.88, 0.98)
	boss_posture_fill.position = Vector2(2.0, 1.5)
	boss_posture_fill.size = Vector2(596.0, 5.0)
	boss_posture_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_posture_bg.add_child(boss_posture_fill)

	boss_label = Label.new()
	boss_label.position = Vector2(340.0, 13.0)
	boss_label.size = Vector2(600.0, 24.0)
	boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_label.add_theme_font_size_override("font_size", 15)
	boss_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.56))
	boss_label.add_theme_color_override("font_outline_color", Color(0.02, 0.01, 0.02, 0.95))
	boss_label.add_theme_constant_override("outline_size", 4)
	boss_label.visible = false
	boss_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(boss_label)

	toast_label = Label.new()
	toast_label.position = Vector2(340.0, 20.0)
	toast_label.size = Vector2(600.0, 36.0)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast_label.add_theme_font_size_override("font_size", 14)
	toast_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.54))
	toast_label.add_theme_color_override("font_outline_color", Color(0.02, 0.01, 0.03, 0.95))
	toast_label.add_theme_constant_override("outline_size", 4)
	toast_label.visible = false
	toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(toast_label)

	sign_label = Label.new()
	sign_label.position = Vector2(200.0, 656.0)
	sign_label.size = Vector2(880.0, 40.0)
	sign_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sign_label.add_theme_font_size_override("font_size", 15)
	sign_label.add_theme_color_override("font_color", Color(0.98, 0.88, 0.58))
	sign_label.visible = false
	sign_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(sign_label)

	menu_panel = PanelContainer.new()
	menu_panel.position = Vector2(230.0, 74.0)
	menu_panel.custom_minimum_size = Vector2(820.0, 260.0)
	var msb: StyleBoxFlat = StyleBoxFlat.new()
	msb.bg_color = Color(0.042, 0.036, 0.058, 0.97)
	msb.border_color = Color(0.78, 0.60, 0.28, 0.92)
	msb.set_border_width_all(2)
	msb.set_corner_radius_all(4)
	msb.content_margin_left = 28
	msb.content_margin_right = 28
	msb.content_margin_top = 20
	msb.content_margin_bottom = 20
	msb.shadow_color = Color(0.0, 0.0, 0.0, 0.84)
	msb.shadow_size = 18
	if ui_theme != null:
		boss_label.theme = ui_theme
		toast_label.theme = ui_theme
		sign_label.theme = ui_theme
		menu_panel.theme = ui_theme
		if title_font != null:
			boss_label.add_theme_font_override("font", title_font)
	menu_panel.add_theme_stylebox_override("panel", msb)
	menu_panel.visible = false
	ui_layer.add_child(menu_panel)

	var mvbox: VBoxContainer = VBoxContainer.new()
	mvbox.add_theme_constant_override("separation", 10)
	menu_panel.add_child(mvbox)

	menu_title_label = Label.new()
	menu_title_label.add_theme_font_size_override("font_size", 21)
	menu_title_label.add_theme_color_override("font_color", Color(1.0, 0.91, 0.60))
	if title_font != null:
		menu_title_label.add_theme_font_override("font", title_font)
	mvbox.add_child(menu_title_label)

	var mdiv: ColorRect = ColorRect.new()
	mdiv.color = Color(0.80, 0.62, 0.30, 0.48)
	mdiv.custom_minimum_size = Vector2(770.0, 2.0)
	mdiv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mvbox.add_child(mdiv)

	menu_text = Label.new()
	menu_text.add_theme_font_size_override("font_size", 14)
	menu_text.add_theme_color_override("font_color", Color(0.90, 0.88, 0.82))
	menu_text.autowrap_mode = TextServer.AUTOWRAP_WORD
	mvbox.add_child(menu_text)

	menu_btn_box = VBoxContainer.new()
	menu_btn_box.add_theme_constant_override("separation", 6)
	mvbox.add_child(menu_btn_box)

	var mfoot: HBoxContainer = HBoxContainer.new()
	mfoot.alignment = BoxContainer.ALIGNMENT_END
	mvbox.add_child(mfoot)

	menu_close_btn = Button.new()
	menu_close_btn.text = "✕  닫기 (ESC)"
	menu_close_btn.custom_minimum_size = Vector2(150.0, 34.0)
	_style_fantasy_button(menu_close_btn, Color(0.55, 0.48, 0.44), 14, true)
	menu_close_btn.pressed.connect(_close_active_menu)
	mfoot.add_child(menu_close_btn)

	# 3-B) 비주얼 3계통 카잔 무술 스킬 트리 전용 풀스크린 캔버스
	skill_tree_canvas = Control.new()
	skill_tree_canvas.position = Vector2.ZERO
	skill_tree_canvas.size = Vector2(1280.0, 720.0)
	skill_tree_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	skill_tree_canvas.visible = false
	skill_tree_canvas.draw.connect(_draw_skill_tree_canvas)
	skill_tree_canvas.gui_input.connect(_on_skill_tree_gui_input)
	ui_layer.add_child(skill_tree_canvas)

	# 3-C) 리니지 클래식 스타일 11슬롯 캐릭터·장비 장착창 (Paper-Doll + 가방 + 강화)
	equip_canvas = Control.new()
	equip_canvas.position = Vector2.ZERO
	equip_canvas.size = Vector2(1280.0, 720.0)
	equip_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	equip_canvas.visible = false
	equip_canvas.draw.connect(_draw_equip_canvas)
	equip_canvas.gui_input.connect(_on_equip_gui_input)
	ui_layer.add_child(equip_canvas)

	# 3-D) AAA 풀스크린 [ESC] 전술 일시정지 & 위쳐식 군주 약점 브리핑 허브
	pause_canvas = Control.new()
	pause_canvas.position = Vector2.ZERO
	pause_canvas.size = Vector2(1280.0, 720.0)
	pause_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_canvas.visible = false
	pause_canvas.draw.connect(_draw_pause_canvas)
	pause_canvas.gui_input.connect(_on_pause_gui_input)
	ui_layer.add_child(pause_canvas)

	# 3-E) 클래식 캡콤 D&D 2 스테이지 클리어 S랭크 정산 결과 화면
	stage_clear_canvas = Control.new()
	stage_clear_canvas.position = Vector2.ZERO
	stage_clear_canvas.size = Vector2(1280.0, 720.0)
	stage_clear_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	stage_clear_canvas.visible = false
	stage_clear_canvas.draw.connect(_draw_stage_clear_canvas)
	stage_clear_canvas.gui_input.connect(_on_stage_clear_gui_input)
	ui_layer.add_child(stage_clear_canvas)

	settings_ui = ModernSettingsUIScript.new()
	settings_ui.closed.connect(_close_active_menu)
	settings_ui.open_achievements.connect(_open_achievements_menu)
	settings_ui.sfx_requested.connect(_play_sfx)
	settings_ui.language_changed.connect(_on_language_changed)
	ui_layer.add_child(settings_ui)

	steam_modal_ui = SteamCommercialUIScript.new()
	steam_modal_ui.slot_chosen.connect(_on_save_slot_chosen)
	steam_modal_ui.closed.connect(_on_steam_modal_closed)
	steam_modal_ui.sfx_requested.connect(_play_sfx)
	steam_modal_ui.start_boss_rush.connect(_on_launch_endgame_boss_rush)
	steam_modal_ui.ascension_changed.connect(_on_ascension_changed)
	ui_layer.add_child(steam_modal_ui)

	# 4) 선술집 영웅 클릭 선택 카드 (하단 중앙 다크 판타지 패널)
	hero_pick_panel = PanelContainer.new()
	hero_pick_panel.position = Vector2(310.0, 562.0)
	hero_pick_panel.custom_minimum_size = Vector2(660.0, 138.0)
	var hsb: StyleBoxFlat = StyleBoxFlat.new()
	hsb.bg_color = Color(0.06, 0.05, 0.09, 0.95)
	hsb.border_color = Color(0.84, 0.64, 0.28, 0.95)
	hsb.set_border_width_all(2)
	hsb.set_corner_radius_all(4)
	hsb.content_margin_left = 18
	hsb.content_margin_right = 18
	hsb.content_margin_top = 12
	hsb.content_margin_bottom = 12
	hsb.shadow_color = Color(0.0, 0.0, 0.0, 0.72)
	hsb.shadow_size = 8
	hero_pick_panel.add_theme_stylebox_override("panel", hsb)
	hero_pick_panel.visible = false
	ui_layer.add_child(hero_pick_panel)

	var hvbox: VBoxContainer = VBoxContainer.new()
	hvbox.add_theme_constant_override("separation", 6)
	hero_pick_panel.add_child(hvbox)

	hero_pick_title = Label.new()
	hero_pick_title.add_theme_font_size_override("font_size", 18)
	hero_pick_title.add_theme_color_override("font_color", Color(1.0, 0.90, 0.56))
	hvbox.add_child(hero_pick_title)

	hero_pick_quote = Label.new()
	hero_pick_quote.add_theme_font_size_override("font_size", 14)
	hero_pick_quote.add_theme_color_override("font_color", Color(0.95, 0.92, 0.86))
	hvbox.add_child(hero_pick_quote)

	hero_pick_stats = Label.new()
	hero_pick_stats.add_theme_font_size_override("font_size", 13)
	hero_pick_stats.add_theme_color_override("font_color", Color(0.76, 0.84, 0.94))
	hvbox.add_child(hero_pick_stats)

	var hbtns: HBoxContainer = HBoxContainer.new()
	hbtns.alignment = BoxContainer.ALIGNMENT_END
	hbtns.add_theme_constant_override("separation", 10)
	hvbox.add_child(hbtns)

	hero_pick_confirm_btn = Button.new()
	hero_pick_confirm_btn.text = "이 영웅으로 출격"
	hero_pick_confirm_btn.custom_minimum_size = Vector2(186.0, 34.0)
	_style_fantasy_button(hero_pick_confirm_btn, Color(0.86, 0.62, 0.26), 14, false)
	hero_pick_confirm_btn.pressed.connect(func() -> void:
		if preview_hero_id != "":
			_confirm_hero_selection(preview_hero_id)
	)
	hbtns.add_child(hero_pick_confirm_btn)

	hero_pick_close_btn = Button.new()
	hero_pick_close_btn.text = "닫기"
	hero_pick_close_btn.custom_minimum_size = Vector2(82.0, 34.0)
	_style_fantasy_button(hero_pick_close_btn, Color(0.46, 0.44, 0.52), 13, true)
	hero_pick_close_btn.pressed.connect(_close_hero_pick_card)
	hbtns.add_child(hero_pick_close_btn)

	# 5) 등급 컬러 주술(축복) 3택 1 카드 패널 + 골드 리롤 버튼
	ritual_panel = PanelContainer.new()
	ritual_panel.position = Vector2(210.0, 145.0)
	ritual_panel.custom_minimum_size = Vector2(860.0, 415.0)
	var rsb: StyleBoxFlat = StyleBoxFlat.new()
	rsb.bg_color = Color(0.05, 0.04, 0.08, 0.96)
	rsb.border_color = Color(0.86, 0.66, 0.28, 0.95)
	rsb.set_border_width_all(2)
	rsb.set_corner_radius_all(6)
	rsb.content_margin_left = 24
	rsb.content_margin_right = 24
	rsb.content_margin_top = 18
	rsb.content_margin_bottom = 18
	rsb.shadow_color = Color(0.0, 0.0, 0.0, 0.78)
	rsb.shadow_size = 12
	if ui_theme != null:
		hero_pick_panel.theme = ui_theme
		ritual_panel.theme = ui_theme
		prologue_next_btn.theme = ui_theme
		prologue_skip_btn.theme = ui_theme
		if title_font != null:
			menu_title_label.add_theme_font_override("font", title_font)
			hero_pick_title.add_theme_font_override("font", title_font)
	ritual_panel.add_theme_stylebox_override("panel", rsb)
	ritual_panel.visible = false
	ui_layer.add_child(ritual_panel)

	var rvbox: VBoxContainer = VBoxContainer.new()
	rvbox.add_theme_constant_override("separation", 14)
	ritual_panel.add_child(rvbox)

	var r_head: Label = Label.new()
	r_head.text = "심연의 주술 체득  —  원정 축복 1개를 선택하세요 (클릭 또는 1 · 2 · 3)"
	r_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r_head.add_theme_font_size_override("font_size", 18)
	r_head.add_theme_color_override("font_color", Color(1.0, 0.90, 0.56))
	rvbox.add_child(r_head)

	var r_cards: HBoxContainer = HBoxContainer.new()
	r_cards.alignment = BoxContainer.ALIGNMENT_CENTER
	r_cards.add_theme_constant_override("separation", 16)
	rvbox.add_child(r_cards)

	ritual_card_btns.clear()
	for ci: int in range(3):
		var cbtn: Button = Button.new()
		cbtn.custom_minimum_size = Vector2(256.0, 265.0)
		cbtn.autowrap_mode = TextServer.AUTOWRAP_WORD
		_style_fantasy_button(cbtn, Color(0.45, 0.85, 1.0), 15, false)
		var card_idx: int = ci
		cbtn.pressed.connect(func() -> void:
			_choose_ritual_by_index(card_idx)
		)
		r_cards.add_child(cbtn)
		ritual_card_btns.append(cbtn)

	var r_footer: HBoxContainer = HBoxContainer.new()
	r_footer.alignment = BoxContainer.ALIGNMENT_CENTER
	r_footer.add_theme_constant_override("separation", 16)
	rvbox.add_child(r_footer)

	ritual_reroll_btn = Button.new()
	ritual_reroll_btn.text = "↻  축복 갱신 (30G)"
	ritual_reroll_btn.custom_minimum_size = Vector2(200.0, 38.0)
	_style_fantasy_button(ritual_reroll_btn, Color(0.90, 0.68, 0.28), 14, false)
	ritual_reroll_btn.pressed.connect(_reroll_rituals)
	r_footer.add_child(ritual_reroll_btn)

	var r_close_btn: Button = Button.new()
	r_close_btn.text = "나중에 고르기 (ESC)"
	r_close_btn.custom_minimum_size = Vector2(168.0, 38.0)
	_style_fantasy_button(r_close_btn, Color(0.46, 0.44, 0.52), 13, true)
	r_close_btn.pressed.connect(_close_active_menu)
	r_footer.add_child(r_close_btn)

func _show_toast(msg: String, dur: float = 3.2) -> void:
	toast_label.text = msg
	toast_label.visible = true
	toast_timer = dur

func _show_area_banner(title: String, sub: String, col: Color = Color(1.0, 0.88, 0.48), dur: float = 2.8) -> void:
	area_banner_text = title
	area_banner_sub = sub
	area_banner_col = col
	area_banner_max = dur
	area_banner_timer = dur

func _resolve_story_portrait(pkey: String) -> Texture2D:
	if pkey == "hero":
		var hid_p: String = _get_hero_id()
		if hero_portraits.has(hid_p):
			return hero_portraits[hid_p] as Texture2D
		if hero_textures.has(hid_p):
			return hero_textures[hid_p] as Texture2D
	elif pkey == "doran":
		if doran_anim_frames.size() > 0:
			return doran_anim_frames[0]
		return doran_tex
	elif hero_portraits.has(pkey):
		return hero_portraits[pkey] as Texture2D
	elif npc_textures.has(pkey):
		return npc_textures[pkey] as Texture2D
	elif pkey.begins_with("boss_"):
		var b_i: int = int(pkey.substr(5))
		if b_i >= 0 and b_i < boss_textures.size():
			return boss_textures[b_i]
	return null

func _start_story_seq(sid: String, beats: Array[Dictionary], force: bool = false) -> void:
	if beats.is_empty():
		return
	if not force and GameState.has_seen_story(sid):
		return
	story_active_id = sid
	story_queue = beats.duplicate(true)
	story_idx = 0
	story_beat_t = 0.0
	GameState.mark_story_seen(sid)
	_play_sfx("paper_open")

func _advance_story_beat() -> void:
	if story_queue.is_empty():
		return
	var cur_b: Dictionary = story_queue[story_idx]
	var full_len: int = str(cur_b.get("text", "")).length()
	var vis_n: int = int(floor(story_beat_t * 42.0))
	if vis_n < full_len:
		story_beat_t = float(full_len) / 42.0 + 0.1
		return
	_play_sfx("ui_click")
	story_idx += 1
	story_beat_t = 0.0
	if story_idx >= story_queue.size():
		story_queue.clear()
		story_idx = 0
		story_active_id = ""

func _skip_story_seq() -> void:
	if story_queue.is_empty():
		return
	_play_sfx("ui_click")
	story_queue.clear()
	story_idx = 0
	story_active_id = ""

func _trigger_tavern_chapter_story() -> void:
	var hname: String = str(_get_hero_dict().get("name", "계승자"))
	var sc_d: Dictionary = StoryDirectorMod.get_tavern_chapter_script(GameState.cleared_stages, hname)
	var beats_arr: Array[Dictionary] = []
	for bv: Variant in (sc_d.get("beats", []) as Array):
		if bv is Dictionary:
			beats_arr.append(bv as Dictionary)
	_start_story_seq(str(sc_d.get("id", "")), beats_arr)

func _trigger_boss_encounter_story(stage_idx: int) -> void:
	var hname: String = str(_get_hero_dict().get("name", "계승자"))
	var sc_d: Dictionary = StoryDirectorMod.get_boss_encounter_script(stage_idx, hname)
	var beats_arr: Array[Dictionary] = []
	for bv: Variant in (sc_d.get("beats", []) as Array):
		if bv is Dictionary:
			beats_arr.append(bv as Dictionary)
	_start_story_seq(str(sc_d.get("id", "")), beats_arr)

func _get_story_objective() -> Dictionary:
	var sidx: int = clampi(current_stage_idx, 0, 4)
	var rm_cur: Dictionary = rooms[cur_room_idx] if (mode == Mode.DUNGEON and cur_room_idx >= 0 and cur_room_idx < rooms.size()) else {}
	return StoryDirectorMod.compute_objective(
		mode == Mode.TAVERN, mode == Mode.DUNGEON, boss_sample_mode,
		sidx, GameState.cleared_stages, str(STAGE_INFO[sidx]["title"]),
		str(BOSS_SIZES[sidx]["name"]), rm_cur, enemies.size() + wave_spawn_left
	)

func _enter_title() -> void:
	story_queue.clear()
	story_idx = 0
	story_active_id = ""
	mode = Mode.TITLE
	title_clock = 0.0
	active_menu = ""
	menu_panel.visible = false
	if pause_canvas != null:
		pause_canvas.visible = false
	if stage_clear_canvas != null:
		stage_clear_canvas.visible = false
	if settings_ui != null:
		settings_ui.call("close_panel")
	if steam_modal_ui != null:
		steam_modal_ui.call("close_modal")
	if mode == Mode.TITLE:
		ui_layer.visible = false
		if title_ui != null:
			title_ui.visible = title_menu_unlocked and title_boot_done
		_refresh_title_buttons()
	ui_layer.visible = false
	prologue_ui.visible = false
	title_ui.visible = title_menu_unlocked and title_boot_done
	cam.zoom = Vector2.ONE
	cam_cur_zoom = 1.0
	cam.position = Vector2(640.0, 360.0)
	cam.reset_smoothing()
	_refresh_title_buttons()
	_play_bgm("title")

func _build_onboarding_hints() -> Array[Dictionary]:
	# D&D 2 현대화 조작 첫 5분 미니멀 키캡 스트립 (각 동작 1회 실행 시 자동 소멸!)
	var out: Array[Dictionary] = []
	if active_menu != "" or boss_sample_mode or dnd_ring.is_open:
		return out
	if mode != Mode.DUNGEON or current_stage_idx != 0 or cur_room_idx > 2:
		return out
	var is_en: bool = (SettingsManagerMod.language == "en")
	var specs: Array[Array] = [
		["attack", SettingsManagerMod.get_key_label("attack_z"), "Attack/↑Launch" if is_en else "공격·↑띄우기"],
		["jump", SettingsManagerMod.get_key_label("jump_x"), "Jump/↓Slide" if is_en else "점프·↓슬라이드"],
		["parry", SettingsManagerMod.get_key_label("guard_c"), "Guard/Parry" if is_en else "가드·패링"],
		["ring", SettingsManagerMod.get_key_label("ring_a") + "/" + SettingsManagerMod.get_key_label("use_s"), "Ring/Use" if is_en else "링메뉴·사용"],
		["ember", SettingsManagerMod.get_key_label("awakening_f"), "Mega-Crush" if is_en else "메가 크러시"]
	]
	for sp: Array in specs:
		if not bool(GameState.onboarding_done.get(str(sp[0]), false)):
			out.append({"key": str(sp[1]), "label": str(sp[2])})
	return out

func _refresh_title_buttons() -> void:
	var is_en: bool = (SettingsManagerMod.language == "en")
	var has_save: bool = GameState.has_save_file()
	new_game_btn.text = "NEW EXPEDITION" if is_en else "새 원정 시작"
	sample_demo_btn.text = "BOSS RUSH GAUNTLET" if is_en else "군주 연전 (Boss Rush)"
	if title_slots_btn != null:
		title_slots_btn.text = ("◈  SAVE SLOTS (S%d)" if is_en else "◈  세이브 슬롯 (S%d)") % (GameState.active_save_slot + 1)
	if title_lang_btn != null:
		title_lang_btn.text = "EN / 한국어" if is_en else "한국어 / EN"
	continue_btn.disabled = not has_save
	if has_save:
		var raw_sum: String = GameState.get_save_summary()
		var lm: Node = get_node_or_null("/root/LocaleManager")
		var summary: String = str(lm.call("tr_ui", raw_sum)) if (lm != null and lm.has_method("tr_ui")) else raw_sum
		continue_btn.text = "◈   CONTINUE" if is_en else "◈   불씨 이어받기"
		title_save_label.text = ("Saved Ember [Slot %d]: %s" if is_en else "기록된 불씨 [슬롯 %d]: %s") % [GameState.active_save_slot + 1, summary]
	else:
		continue_btn.text = "◈   CONTINUE (Empty)" if is_en else "◈   불씨 이어받기 (기록 없음)"
		title_save_label.text = "Ignite the Seventh Ember and begin your expedition." if is_en else "새로운 원정을 시작해 일곱 번째 불씨를 밝히십시오."
	if GameState.DEMO_MODE:
		title_save_label.text = ("[STEAM NEXT FEST DEMO · CH.I] " if is_en else "[스팀 무료 데모 · 제1관문] ") + title_save_label.text

func _on_title_slots_pressed() -> void:
	_play_sfx("ui_click")
	if steam_modal_ui != null:
		if title_ui != null:
			title_ui.visible = false
		ui_layer.visible = true
		active_menu = "steam_slots"
		steam_modal_ui.call("open_save_slots", ui_font, title_font)

func _on_title_lang_pressed() -> void:
	SettingsManagerMod.toggle_language()
	_play_sfx("ui_click")
	_on_language_changed(SettingsManagerMod.language)

func _on_language_changed(_new_lang: String) -> void:
	_refresh_title_buttons()
	if hud_overlay != null:
		hud_overlay.queue_redraw()
	queue_redraw()

func _on_save_slot_chosen(slot_idx: int, is_new: bool) -> void:
	active_menu = ""
	GameState.select_save_slot(slot_idx)
	if is_new:
		_on_new_game_pressed()
	else:
		_on_continue_pressed()

func _on_steam_modal_closed() -> void:
	active_menu = ""
	if mode == Mode.TITLE:
		ui_layer.visible = false
		if title_ui != null:
			title_ui.visible = true
		_refresh_title_buttons()

func _open_compendium_modal(tab_idx: int = 0) -> void:
	if steam_modal_ui == null:
		return
	active_menu = "compendium"
	steam_modal_ui.call("open_compendium", ui_font, title_font, tab_idx)

func _on_launch_endgame_boss_rush() -> void:
	active_menu = ""
	_play_sfx("boss_rush_fanfare")
	_start_boss_sample_fight(0, true)

func _on_ascension_changed(new_lv: int) -> void:
	if new_lv >= 1:
		AchievementI18nMod.unlock("ng_plus_hero")
	var is_en: bool = (SettingsManagerMod.language == "en")
	_show_toast(("Abyssal Ascension Lv.%d Activated!" if is_en else "심연의 승천 %d단계 적용! (적 강화 · 전리품 보상 대폭 증가)") % new_lv, 3.2)

func _on_new_game_pressed() -> void:
	_play_sfx("portal")
	GameState.reset_for_new_game()
	current_stage_idx = 0
	needs_initial_hero_pick = true
	_enter_prologue()

func _on_continue_pressed() -> void:
	if not GameState.has_save_file():
		return
	_play_sfx("fairy")
	if GameState.load_game():
		current_stage_idx = clampi(GameState.current_stage - 1, 0, STAGE_INFO.size() - 1)
		_enter_tavern()
		_show_toast("저장된 여정을 불러왔습니다! (%s)" % GameState.get_save_summary(), 3.8)
	else:
		_refresh_title_buttons()

func _on_sample_demo_pressed() -> void:
	_play_sfx("boss_horn")
	_open_boss_sample_hub()

func _make_boss_sample_room(cleared_flag: bool) -> Dictionary:
	return {
		"idx": 0, "type": "boss", "layout": "plaza", "label": "군주의 결전장",
		"map_pos": Vector2i(0, 0), "exits": {}, "next_ids": [], "prev_ids": [],
		"shortcut_dir": "", "secret_wall_dir": "", "has_lever": false, "lever_pos": Vector2.ZERO,
		"is_hell_zone": false, "hell_purged": false, "requires_secret": false,
		"cleared": cleared_flag, "visited": true,
		"has_chest": false, "chest_opened": true, "chest_is_mimic": false, "chest_pos": Vector2(ROOM_W * 0.30, ROOM_H * 0.40),
		"has_book": false, "book_opened": true, "book_is_mimic": false, "book_pos": Vector2(ROOM_W * 0.70, ROOM_H * 0.40),
		"has_shrine": false, "shrine_used": true, "shrine_kind": "frenzy", "shrine_pos": Vector2(ROOM_W * 0.50, ROOM_H * 0.24),
		"altar_used": true, "has_ritual": false, "ritual_claimed": true,
		"has_trial": false, "trial_state": 0, "trial_pos": Vector2(ROOM_W * 0.78, ROOM_H * 0.50),
		"rescued": false, "secret_claimed": false, "camp_bought": {}
	}

func _open_boss_sample_hub() -> void:
	# 보스전 전용 샘플 모드: 탐색·주점 없이 즉시 5대 군주 보스전 / 1~5 연속 토벌 체험!
	boss_sample_mode = true
	title_boot_done = true
	title_ui.visible = false
	prologue_ui.visible = false
	ui_layer.visible = true
	needs_initial_hero_pick = false
	if mode != Mode.DUNGEON:
		mode = Mode.DUNGEON
		rooms = [_make_boss_sample_room(true)]
		cur_room_idx = 0
		enemies.clear()
		player_pos = Vector2(ROOM_W * 0.28, ROOM_H * 0.50)
		cam.zoom = Vector2(1.04, 1.04)
		cam_cur_zoom = 1.04
		cam.position = Vector2(ROOM_W * 0.50, ROOM_H * 0.50)
		cam.reset_smoothing()
	var cur_h: Dictionary = GameState.get_hero()
	var doran_lbl: String = "ON (도란 동행)" if boss_sample_doran_coop else "OFF (1:1 솔로)"
	active_menu = "boss_sample_hub"
	var items: Array[Dictionary] = [
		{"text": "[1] ST1 고블린 대군주 그롬 (숲의 약탈왕 · 근접 광폭)", "col": Color(0.55, 0.96, 0.45), "secondary": false, "disabled": false},
		{"text": "[2] ST2 마안군주 리치 로드 (망자의 지배자 · 영혼 탄막)", "col": Color(0.78, 0.54, 1.0), "secondary": false, "disabled": false},
		{"text": "[3] ST3 저주받은 흑기사 다크로드 (잿빛 기사단장 · 검기 돌진)", "col": Color(1.0, 0.52, 0.32), "secondary": false, "disabled": false},
		{"text": "[4] ST4 빙결룡 프로스트 와이번 (만년설의 폭군 · 비행 빙결)", "col": Color(0.45, 0.92, 1.0), "secondary": false, "disabled": false},
		{"text": "[5] ST5 고대 적룡왕 이그니스 (최종 군주 · 화염 브레스 & 격돌)", "col": Color(1.0, 0.34, 0.24), "secondary": false, "disabled": false},
		{"text": "[6] 1~5 군주 연속 토벌 (SEAL LORDS BOSS RUSH)", "col": Color(1.0, 0.86, 0.30), "secondary": false, "disabled": false},
		{"text": "[7] 영웅 변경  ·  현재: %s (%s)" % [str(cur_h["name"]), str(cur_h["weapon"])], "col": Color(0.68, 0.92, 1.0), "secondary": true, "disabled": false},
		{"text": "[8] 등불 기사 도란 협동 소환  ·  현재: %s" % doran_lbl, "col": Color(1.0, 0.90, 0.56), "secondary": true, "disabled": false}
	]
	_set_menu_ui(
		"군주 연전 (SEAL LORDS BOSS RUSH)",
		"다섯 봉인 군주와 즉시 결전을 펼칩니다.  ·  방향키 이동 / Z 공격 / X 점프·슬라이드 / C 가드·패링 / A·S 전술 링 / D 메가 크러시 / Tab 동료 난입",
		items
	)

func _open_boss_sample_hero_menu() -> void:
	active_menu = "boss_sample_hero"
	var items: Array[Dictionary] = []
	for hi: int in range(GameState.HERO_ORDER.size()):
		var hid_s: String = GameState.HERO_ORDER[hi]
		var hd_s: Dictionary = GameState.get_hero(hid_s)
		var cur_mark: String = "  · 현재 선택" if hid_s == GameState.current_hero_id else ""
		items.append({
			"text": "[%d] %s — %s (%s)%s" % [hi + 1, str(hd_s["name"]), str(hd_s["q_name"]), str(hd_s["weapon"]), cur_mark],
			"col": Color.html(str(hd_s.get("color", "#ffd166"))),
			"secondary": false, "disabled": false
		})
	items.append({"text": "[8] 보스 선택으로 돌아가기", "col": Color(0.75, 0.84, 0.94), "secondary": true, "disabled": false})
	_set_menu_ui("군주 연전 — 출격 영웅 선택", "원하는 영웅을 선택하면 즉시 해당 영웅 장비와 스킬로 결전에 투입됩니다.", items)

func _start_boss_sample_fight(stage_idx: int, rush_all: bool = false) -> void:
	boss_sample_mode = true
	boss_sample_rush_all = rush_all
	boss_sample_timer = 0.0
	current_stage_idx = clampi(stage_idx, 0, 4)
	_close_active_menu()
	title_ui.visible = false
	prologue_ui.visible = false
	ui_layer.visible = true
	# 보스전 전용 공정 하드코어 스탯 세팅 (과도한 오버레벨 금지 -> 패링·회피·연계가 살아있는 난이도!)
	var cur_hid: String = GameState.current_hero_id
	GameState._reset_state_in_memory()
	GameState.select_hero(cur_hid)
	var prog_b: Dictionary = GameState.get_prog(cur_hid)
	prog_b["level"] = clampi(1 + current_stage_idx, 1, 5)
	prog_b["sp"] = 2
	prog_b["bonus_hp"] = float(current_stage_idx) * 18.0
	prog_b["bonus_atk"] = float(current_stage_idx) * 3.5
	prog_b["bonus_def"] = float(current_stage_idx) * 1.5
	GameState.recalc_stats(true)
	GameState.potions = 3
	GameState.max_potions = 3
	doran_summoned = boss_sample_doran_coop
	special_arena_mode = ""
	combat_stance = 0
	blood_type = ""
	blood_timer = 0.0
	spirit_gauge = 3.0
	link_gauge = 35.0
	boss_tech_count = 0
	boss_brutal_count = 0
	skill_chain_t = 0.0
	necro_corpses.clear()
	necro_wraiths_t = 0.0
	mode = Mode.DUNGEON
	rooms = [_make_boss_sample_room(false)]
	cur_room_idx = 0
	_enter_room(0, "W")
	_play_sfx("boss_horn")
	var rush_tag: String = "  ·  보스 러시 %d/5" % (current_stage_idx + 1) if boss_sample_rush_all else ""
	_show_toast("ST%d %s%s  ·  [F8] 보스·영웅 교체" % [current_stage_idx + 1, str(BOSS_SIZES[current_stage_idx]["name"]), rush_tag], 3.4)

func _open_boss_sample_result(won: bool) -> void:
	boss_sample_last_won = won
	active_menu = "boss_sample_result"
	var bname_r: String = str(BOSS_SIZES[current_stage_idx]["name"])
	var items: Array[Dictionary] = []
	if won and current_stage_idx < 4:
		items.append({
			"text": "[1] 다음 군주 즉시 도전 — ST%d %s" % [current_stage_idx + 2, str(BOSS_SIZES[current_stage_idx + 1]["name"])],
			"col": Color(1.0, 0.86, 0.30), "secondary": false, "disabled": false
		})
	else:
		items.append({
			"text": "[1] 현재 보스 즉시 재도전 — ST%d %s" % [current_stage_idx + 1, bname_r],
			"col": Color(1.0, 0.44, 0.28), "secondary": false, "disabled": false
		})
	items.append({"text": "[2] 현재 보스 처음부터 다시 싸우기", "col": Color(0.95, 0.78, 0.36), "secondary": false, "disabled": false})
	items.append({"text": "[3] 다른 영웅으로 교체 (7영웅)", "col": Color(0.55, 0.92, 1.0), "secondary": true, "disabled": false})
	items.append({"text": "[4] 보스 선택 화면 (ST1~ST5 / 도란 토글)", "col": Color(0.84, 0.74, 1.0), "secondary": true, "disabled": false})
	items.append({"text": "[5] 타이틀 화면으로 돌아가기", "col": Color(0.75, 0.78, 0.84), "secondary": true, "disabled": false})
	var title_r: String = "군주 토벌 성공! — %s" % bname_r if won else "패배 — %s에게 쓰러졌습니다" % bname_r
	var sub_r: String = "전투 시간 %.1f초  ·  패링/간파/직전회피 %d회  ·  연속 토벌 %d승" % [boss_sample_timer, boss_tech_count, boss_sample_clears]
	if won and boss_sample_rush_all and current_stage_idx >= 4:
		title_r = "HARDCORE BOSS RUSH 5연전 완전 제패!!"
	_set_menu_ui(title_r, sub_r, items)

func _trigger_cinematic_wipe(col: Color = Color(1.0, 0.28, 0.18)) -> void:
	screen_wipe_t = 0.56
	screen_wipe_col = col

func _enter_prologue() -> void:
	mode = Mode.PROLOGUE
	_trigger_cinematic_wipe(Color(1.0, 0.28, 0.18))
	prologue_idx = 0
	prologue_clock = 0.0
	prologue_key_cd = 0.25
	title_ui.visible = false
	ui_layer.visible = false
	prologue_ui.visible = true
	if prologue_next_btn != null:
		prologue_next_btn.text = "다음 서사  ›"
	cam.zoom = Vector2.ONE
	cam_cur_zoom = 1.0
	cam.position = Vector2(640.0, 360.0)
	cam.reset_smoothing()
	_play_bgm("prologue")

func _finish_prologue() -> void:
	_play_sfx("portal")
	if needs_initial_hero_pick:
		_enter_hero_select()
	else:
		_enter_tavern()

func _enter_hero_select() -> void:
	mode = Mode.HERO_SELECT
	_trigger_cinematic_wipe(Color(0.95, 0.72, 0.28))
	title_ui.visible = false
	prologue_ui.visible = false
	ui_layer.visible = false
	story_queue.clear()
	story_idx = 0
	active_menu = ""
	menu_panel.visible = false
	_close_hero_pick_card()
	cam.zoom = Vector2.ONE
	cam_cur_zoom = 1.0
	cam.position = Vector2(640.0, 360.0)
	cam.reset_smoothing()
	var cur_idx: int = GameState.HERO_ORDER.find(_get_hero_id())
	select_hero_idx = maxi(0, cur_idx)
	select_hovered_idx = -1
	select_showcase_t = 1.65
	select_intro_t = 0.0
	select_step_prog = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	select_step_prog[select_hero_idx] = 1.0
	select_radar_vals = _get_hero_radar_targets(GameState.HERO_ORDER[select_hero_idx])
	_play_bgm("tavern")
	var hid0: String = GameState.HERO_ORDER[select_hero_idx]
	var sc0: Dictionary = HERO_SHOWCASE.get(hid0, {}) as Dictionary
	_play_sfx(str(sc0.get("sfx", "fairy")))

func _get_hero_radar_targets(hid: String) -> Array[float]:
	var hd: Dictionary = GameState.get_hero(hid)
	return [
		clampf(float(hd["hp"]) / 195.0, 0.22, 1.0),
		clampf(float(hd["atk"]) / 30.0, 0.22, 1.0),
		clampf(float(hd["def"]) / 15.0, 0.22, 1.0),
		clampf((float(hd["spd"]) - 180.0) / 75.0, 0.25, 1.0),
		clampf((float(hd["crit"]) * 100.0) / 20.0, 0.22, 1.0)
	]

func _get_roster_card_rect(i: int, slide_p: float) -> Rect2:
	# 캡콤 D&D 2 아케이드 스타일: 하단 7인 영웅 가로 초상화 스트립 (선택 시 위로 팝업!)
	var cw: float = 160.0
	var gap: float = 12.0
	var total_w: float = 7.0 * cw + 6.0 * gap
	var x0: float = (1280.0 - total_w) * 0.5
	return Rect2(x0 + float(i) * (cw + gap), 574.0 - slide_p * 14.0, cw, 124.0)

func _select_campfire_hero(idx: int) -> void:
	var n: int = GameState.HERO_ORDER.size()
	select_hero_idx = (idx + n) % n
	select_showcase_t = 1.65
	select_intro_t = 0.0
	var hid_s: String = GameState.HERO_ORDER[select_hero_idx]
	var sc_s: Dictionary = HERO_SHOWCASE.get(hid_s, {}) as Dictionary
	_play_sfx(str(sc_s.get("sfx", "fairy")))

func _confirm_campfire_hero() -> void:
	var hid_c: String = GameState.HERO_ORDER[select_hero_idx]
	needs_initial_hero_pick = false
	GameState.select_hero(hid_c)
	GameState.save_game()
	_play_sfx("portal")
	_enter_tavern()
	var hc: Dictionary = GameState.get_hero(hid_c)
	_show_toast("서약의 계승: [%s] 출격 준비 완료! 선술집에서 [H]로 언제든 영웅 선택의 전당을 열 수 있습니다." % str(hc["name"]), 4.5)

func _enter_tavern() -> void:
	dnd_action.reset_room()
	dnd_ring.is_open = false
	dnd_ring.restock_at_tavern()
	dnd_sig.reset_tavern()
	dnd_sig.sync_partners_for_leader(_get_hero_id())
	aegis_shield_t = 0.0
	mode = Mode.TAVERN
	_trigger_cinematic_wipe(Color(0.95, 0.68, 0.26))
	title_ui.visible = false
	ui_layer.visible = true
	prologue_ui.visible = false
	active_menu = ""
	menu_panel.visible = false
	if ritual_panel != null:
		ritual_panel.visible = false
	_close_hero_pick_card()
	boss_bar_bg.visible = false
	if boss_posture_bg != null:
		boss_posture_bg.visible = false
	boss_label.visible = false
	phantom_timer = 0.0
	brutal_flash_timer = 0.0
	mega_cutin_state = {}
	link_cutin_t = 0.0
	enemies.clear()
	projectiles.clear()
	enemy_projs.clear()
	telegraphs.clear()
	dash_ghosts.clear()
	hero_cape_pts.clear()
	death_bursts.clear()
	dust_particles.clear()
	hit_sparks.clear()
	battle_scars.clear()
	room_props.clear()
	room_pillars.clear()
	room_gimmicks.clear()
	shrine_buff_type = ""
	shrine_buff_timer = 0.0
	area_banner_timer = 0.0
	clash_state = {}
	clash_cooldown = 0.0
	floor_zones.clear()
	counter_shields.clear()
	decoys.clear()
	levitated_rocks.clear()
	steam_plumes.clear()
	meteors.clear()
	enemy_meteors.clear()
	enemy_rocks.clear()
	enemy_zones.clear()
	enemy_shields.clear()
	enemy_decoys.clear()
	xp_gems.clear()
	loot_drops.clear()
	beam_fx.clear()
	stalker_clones.clear()
	boss_dual_lasers.clear()
	doom_rings.clear()
	starbursts.clear()
	room_stealth_patches.clear()
	room_floor_spikes.clear()
	player_doom_t = 0.0
	player_in_stealth = false
	capture_ring = {}
	wave_spawn_left = 0
	wave_spawn_cd = 0.0
	hit_combo_count = 0
	hit_combo_damage = 0.0
	hit_combo_timer = 0.0
	hit_combo_pop = 0.0
	corpse_carve = {}
	ember_absorb_prog = 0.0
	ember_absorb_active = false
	finisher_seq_t = 0.0
	finisher_seq_stage = 0
	finisher_sealed_boss = false
	boss_tech_count = 0
	boss_brutal_count = 0
	finisher_reason_title = ""
	special_arena_mode = ""
	lord_defense_round = 0
	lord_fog_delay = 0.0
	lord_kneel_taunt = false
	lord_base_max_hp = 0.0
	veil_invaded_this_run = false
	doran_summoned = false
	doran_pos = Vector2(-9999.0, -9999.0)
	player_pos = Vector2(640.0, 594.0)
	player_vel = Vector2.ZERO
	attack_lunge_vel = Vector2.ZERO
	hero_squash = Vector2.ONE
	hero_squash_vel = Vector2.ZERO
	visual_facing = facing_sign
	run_lean = 0.0
	run_pitch_scale = Vector2.ONE
	aim_lock_timer = 0.0
	is_guarding = false
	parry_window = 0.0
	roll_timer = 0.0
	roll_angle = 0.0
	roll_lift = 0.0
	buf_attack = 0.0
	buf_dash = 0.0
	buf_skill = 0.0
	q_aiming = false
	q_hold_time = 0.0
	omega_holding = false
	omega_charge = 0.0
	omega_ready_pinged = false
	slash_rings.clear()
	star_flares.clear()
	light_pillars.clear()
	lightning_bolts.clear()
	cam.zoom = Vector2.ONE
	cam_cur_zoom = 1.0
	cam_cur_rot = 0.0
	cam.rotation = 0.0
	cam_zoom_punch = 0.0
	cam_target_pos = Vector2(640.0, 360.0)
	cam.position = Vector2(640.0, 360.0)
	cam.reset_smoothing()
	_setup_tavern_heroes()
	_play_bgm("tavern")
	scholar_buff_id = ""
	evelyn_shield_hp = 0.0
	if GameState.cleared_stages > current_stage_idx and GameState.cleared_stages < STAGE_INFO.size():
		current_stage_idx = GameState.cleared_stages
	GameState.current_stage = current_stage_idx + 1
	GameState.full_restore_in_tavern()
	if not needs_initial_hero_pick and not boss_sample_mode:
		_trigger_tavern_chapter_story()
	if needs_initial_hero_pick:
		_show_toast("영웅을 클릭해 모션을 확인하고 출격 영웅을 선택하세요!", 4.0)
	elif story_queue.is_empty():
		_show_toast("여명의 선술집 · 푸른 포탈로 출격 · [H] 영웅 교체 · [I] 장비", 2.8)

func _setup_tavern_heroes() -> void:
	tavern_heroes.clear()
	# 2.5D 모험가 길드 선술집 오크 바닥(y=534~592) — 하단 HUD 슬롯과 겹침 없이 전원 쾌적 배치!
	var seat_map: Dictionary = {
		"paladin": Vector2(310.0, 548.0),
		"berserker": Vector2(198.0, 582.0),
		"cleric": Vector2(510.0, 558.0),
		"elf": Vector2(745.0, 536.0),
		"mage": Vector2(855.0, 574.0),
		"druid": Vector2(410.0, 592.0),
		"necromancer": Vector2(1030.0, 584.0)
	}
	var order: Array[String] = GameState.HERO_ORDER
	for i: int in range(order.size()):
		var hid: String = order[i]
		var pos: Vector2 = seat_map.get(hid, Vector2(300.0 + float(i) * 70.0, 500.0)) as Vector2
		var face: float = -1.0 if (hid == "berserker" or hid == "mage" or hid == "necromancer") else 1.0
		tavern_heroes.append({
			"id": hid, "pos": pos, "home": pos, "target": pos, "vel": Vector2.ZERO,
			"wait_t": randf_range(0.6, 2.4), "walk_p": randf_range(0.0, TAU), "moving": false,
			"ready": 0.0, "facing": face, "vis_facing": face, "base_facing": face,
			"showcase": 0.0, "quote_timer": 0.0, "dust_cd": 0.0
		})

func _get_hero_dict() -> Dictionary:
	return GameState.get_current_hero()

func _get_hero_id() -> String:
	return GameState.current_hero_id

func _start_dungeon(stage_idx: int) -> void:
	current_stage_idx = clampi(stage_idx, 0, STAGE_INFO.size() - 1)
	GameState.current_stage = current_stage_idx + 1
	GameState.save_game()
	mode = Mode.DUNGEON
	if title_ui != null:
		title_ui.visible = false
	if prologue_ui != null:
		prologue_ui.visible = false
	if ui_layer != null:
		ui_layer.visible = true
	_trigger_cinematic_wipe(Color(1.0, 0.26, 0.20))
	story_queue.clear()
	story_idx = 0
	active_menu = ""
	menu_panel.visible = false
	_close_hero_pick_card()
	is_guarding = false
	parry_window = 0.0
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	_play_sfx("portal")
	special_arena_mode = ""
	lord_defense_round = 0
	lord_fog_delay = 0.0
	lord_kneel_taunt = false
	lord_base_max_hp = 0.0
	veil_invaded_this_run = false
	doran_summoned = false
	doran_pos = Vector2(-9999.0, -9999.0)
	torin_undying_used = false
	torin_undying_t = 0.0
	ignis_flyby_t = 0.0
	ignis_flyby_cd = 6.5
	run_elapsed_sec = 0.0
	stage_hits_taken = 0
	stage_start_kills = GameState.total_kills
	auto_skill_timers.clear()
	_generate_dungeon()
	_enter_room(0)
	_play_bgm("stage" + str(current_stage_idx + 1))

func _generate_dungeon() -> void:
	rooms.clear()
	secret_route_unlocked = false
	stage_map_bought = false
	shortcut_gate_open = false
	secret_wall_hp = 3
	secret_wall_flash = 0.0
	active_rituals.clear()
	pending_ritual_choices.clear()
	if GameState.has_arcana("twin_covenant"):
		var bonus_r: Dictionary = RITUAL_POOL[randi() % RITUAL_POOL.size()]
		active_rituals[str(bonus_r["id"])] = true
		_show_toast("아르카나 [쌍둥이 성약] 발동! 무료 시작 주술 [%s] 획득!" % str(bonus_r["name"]), 3.6)

	# 할로우 나이트식 동·서·남·북 12방 상호연결 미궁 (5x3 격자, 매 원정마다 50% 상하 반전 변주!)
	# [0] 초입(0,1) — E:[1], S:[2] (W=선술집 복귀)
	# [1] 회랑(1,1) — W:[0], N:[3], E:[4], S:[5]
	# [2] 지하(0,2) — N:[0], E:[5]
	# [3] 카르토(1,0) — S:[1], E:[6] (방랑 지도 제작자 NPC)
	# [4] 요정의샘(2,1) — W:[1], E:[7], N:[6](철창 숏컷)
	# [5] 구출(1,2) — W:[2], N:[1]
	# [6] 정예·레버(2,0) — W:[3], E:[9], S:[4](철창 숏컷 + 레버 보유!)
	# [7] 야영지(3,1) — W:[4], N:[9], S:[8]
	# [8] 피의제단(3,2) — N:[7], E:[10](칼로 3번 부수는 숨겨진 균열 벽!)
	# [9] 전초기지(3,0) — W:[6], S:[7], E:[11](군주 보스방 + 도란 소환 사인)
	# [10] 비밀비경(4,2) — W:[8]
	# [11] 군주의 알현실(4,0) — W:[9] (클리어 후 E=선술집 귀환)
	var flip_y: bool = randf() < 0.5
	var raw_defs: Array[Dictionary] = [
		{"idx": 0,  "type": "start",        "label": "심연의 초입",       "g": Vector2(0.0, 1.0), "exits": {"E": 1, "S": 2}, "lay": "plaza"},
		{"idx": 1,  "type": "combat",       "label": "석주의 교차 회랑",  "g": Vector2(1.0, 1.0), "exits": {"W": 0, "N": 3, "E": 4, "S": 5}, "lay": "crossroads"},
		{"idx": 2,  "type": "combat",       "label": "무너진 지하 통로",  "g": Vector2(0.0, 2.0), "exits": {"N": 0, "E": 5}, "lay": "bridge"},
		{"idx": 3,  "type": "cartographer", "label": "지도 제작자의 쉼터","g": Vector2(1.0, 0.0), "exits": {"S": 1, "E": 6}, "lay": "plaza"},
		{"idx": 4,  "type": "well",         "label": "축복의 화로",       "g": Vector2(2.0, 1.0), "exits": {"W": 1, "E": 7, "N": 6}, "lay": "plaza", "shortcut_dir": "N"},
		{"idx": 5,  "type": "combat",       "label": "선봉대의 폐허",     "g": Vector2(1.0, 2.0), "exits": {"W": 2, "N": 1}, "lay": "crossroads"},
		{"idx": 6,  "type": "elite",        "label": "지옥 오염 회랑", "g": Vector2(2.0, 0.0), "exits": {"W": 3, "E": 9, "S": 4}, "lay": "bridge", "shortcut_dir": "S", "has_lever": true, "hell_zone": true},
		{"idx": 7,  "type": "camp",         "label": "방랑 야영지",       "g": Vector2(3.0, 1.0), "exits": {"W": 4, "N": 9, "S": 8}, "lay": "plaza"},
		{"idx": 8,  "type": "altar",        "label": "고대 피의 제단",    "g": Vector2(3.0, 2.0), "exits": {"N": 7, "E": 10}, "lay": "plaza", "secret_wall_dir": "E"},
		{"idx": 9,  "type": "combat",       "label": "군주의 전초기지",   "g": Vector2(3.0, 0.0), "exits": {"W": 6, "S": 7, "E": 11}, "lay": "bridge"},
		{"idx": 10, "type": "secret",       "label": "고대 비밀 비경",    "g": Vector2(4.0, 2.0), "exits": {"W": 8}, "lay": "plaza", "secret": true},
		{"idx": 11, "type": "boss",         "label": "군주의 알현실",     "g": Vector2(4.0, 0.0), "exits": {"W": 9}, "lay": "plaza"}
	]
	var trial_room_idx: int = 2 if randf() < 0.5 else 9
	for d: Dictionary in raw_defs:
		var rtype: String = str(d["type"])
		var r_idx: int = int(d["idx"])
		var gpos: Vector2 = d["g"] as Vector2
		if flip_y:
			gpos.y = 2.0 - gpos.y
		var raw_ex: Dictionary = d["exits"] as Dictionary
		var exits_d: Dictionary = {}
		var next_arr: Array[int] = []
		for dk_v: Variant in raw_ex.keys():
			var dk: String = str(dk_v)
			if flip_y:
				if dk == "N":
					dk = "S"
				elif dk == "S":
					dk = "N"
			var tid_e: int = int(raw_ex[dk_v])
			exits_d[dk] = tid_e
			next_arr.append(tid_e)
		var sc_dir: String = str(d.get("shortcut_dir", ""))
		if flip_y:
			if sc_dir == "N":
				sc_dir = "S"
			elif sc_dir == "S":
				sc_dir = "N"
		var sw_dir: String = str(d.get("secret_wall_dir", ""))
		var is_safe: bool = (rtype == "start" or rtype == "well" or rtype == "altar" or rtype == "camp" or rtype == "secret" or rtype == "cartographer")
		var shrine_types: Array[String] = ["frenzy", "haste", "shield"]
		var s_kind: String = shrine_types[randi() % shrine_types.size()]
		var has_lever_r: bool = bool(d.get("has_lever", false))
		var lever_p: Vector2 = Vector2(ROOM_W * 0.50, ROOM_H - 126.0) if sc_dir == "S" else Vector2(ROOM_W * 0.50, 126.0)
		rooms.append({
			"idx": r_idx,
			"type": rtype,
			"layout": str(d.get("lay", "plaza")),
			"label": str(d["label"]),
			"map_pos": gpos,
			"exits": exits_d,
			"next_ids": next_arr,
			"prev_ids": [],
			"shortcut_dir": sc_dir,
			"secret_wall_dir": sw_dir,
			"has_lever": has_lever_r,
			"lever_pos": lever_p,
			"is_hell_zone": bool(d.get("hell_zone", false)),
			"hell_purged": false,
			"requires_secret": bool(d.get("secret", false)),
			"cleared": is_safe,
			"visited": (r_idx == 0),
			"has_chest": (rtype == "secret" or (rtype == "altar" and randf() < 0.45) or (rtype == "combat" and randf() < 0.18)),
			"chest_opened": false, "chest_is_mimic": (rtype != "secret" and randf() < 0.28),
			"has_book": ((rtype == "secret" and randf() < 0.55) or (rtype == "elite" and randf() < 0.22)),
			"book_opened": false, "book_is_mimic": (rtype != "secret" and randf() < 0.28),
			"has_shrine": ((rtype == "combat" or rtype == "elite" or rtype == "rescue") and randf() < 0.28),
			"shrine_used": false,
			"shrine_kind": s_kind,
			"shrine_pos": Vector2(ROOM_W * 0.50, ROOM_H * 0.72),
			"altar_used": false,
			"has_ritual": (rtype == "combat" or rtype == "elite" or rtype == "rescue"),
			"ritual_claimed": false,
			"has_trial": (r_idx == trial_room_idx),
			"trial_state": 0,
			"trial_pos": Vector2(ROOM_W * 0.78, ROOM_H * 0.80),
			"rescued": false,
			"secret_claimed": false,
			"camp_bought": {},
			"chest_pos": Vector2(ROOM_W * 0.30, ROOM_H * 0.76),
			"book_pos": Vector2(ROOM_W * 0.70, ROOM_H * 0.76)
		})

func _enter_room(idx: int, from_dir: String = "") -> void:
	cur_room_idx = clampi(idx, 0, rooms.size() - 1)
	dnd_action.reset_room()
	dnd_ring.is_open = false
	dnd_mouse.generate_room_caches(ROOM_W, ROOM_H, current_stage_idx * 31 + cur_room_idx + 7)
	dnd_sig.reset_room()
	dnd_sig.sync_partners_for_leader(_get_hero_id())
	var room: Dictionary = rooms[cur_room_idx]
	room["visited"] = true
	enemies.clear()
	projectiles.clear()
	enemy_projs.clear()
	telegraphs.clear()
	dash_ghosts.clear()
	hero_cape_pts.clear()
	death_bursts.clear()
	dust_particles.clear()
	hit_sparks.clear()
	battle_scars.clear()
	slash_rings.clear()
	star_flares.clear()
	light_pillars.clear()
	lightning_bolts.clear()
	clash_state = {}
	floor_zones.clear()
	counter_shields.clear()
	decoys.clear()
	levitated_rocks.clear()
	steam_plumes.clear()
	meteors.clear()
	enemy_meteors.clear()
	enemy_rocks.clear()
	enemy_zones.clear()
	enemy_shields.clear()
	enemy_decoys.clear()
	xp_gems.clear()
	loot_drops.clear()
	beam_fx.clear()
	stalker_clones.clear()
	boss_dual_lasers.clear()
	doom_rings.clear()
	starbursts.clear()
	room_stealth_patches.clear()
	room_floor_spikes.clear()
	mega_bursts.clear()
	dragon_egg_nests.clear()
	player_doom_t = 0.0
	player_in_stealth = false
	# 정제된 다크판타지 전투: 불필요한 은신 수풀·알 부화 기믹 제거, 바닥 함정 가시만 유지!
	var r_tp_n: String = str(room.get("type", ""))
	if r_tp_n == "combat" or r_tp_n == "elite" or r_tp_n == "rescue":
		if not room.has("curse_fog"):
			room["curse_fog"] = (randf() < 0.24)
		for si_f: int in range(2):
			var sx_f: float = ROOM_W * (0.36 + float(si_f) * 0.28)
			var sy_f: float = ROOM_H * (0.86 if si_f == 0 else 0.74)
			room_floor_spikes.append({"pos": Vector2(sx_f, sy_f), "r": 44.0, "phase": float(si_f) * 2.2, "hit_cd": 0.0})
	capture_ring = {}
	wave_spawn_left = 0
	wave_spawn_cd = 0.0
	corpse_carve = {}
	ember_absorb_prog = 0.0
	ember_absorb_active = false
	finisher_seq_t = 0.0
	finisher_seq_stage = 0
	finisher_sealed_boss = false
	boss_tech_count = 0
	boss_brutal_count = 0
	finisher_reason_title = ""
	q_aiming = false
	q_hold_time = 0.0
	omega_holding = false
	omega_charge = 0.0
	omega_ready_pinged = false
	portal_walk_cd = 0.55
	room_fade_alpha = 0.92
	boss_speech_timer = 0.0
	if ritual_panel != null:
		ritual_panel.visible = false
	_spawn_room_destructibles(room)
	# 2.5D 벨트스크롤 방향 일치 스폰 (실제 보행 도로 중앙 높이에서 안전 스폰!)
	var sb_sp: Dictionary = _get_stage_arena_bounds()
	var lane_cy: float = (float(sb_sp["min_y"]) + float(sb_sp["max_y"])) * 0.5
	if from_dir == "E":
		player_pos = Vector2(float(sb_sp["min_x"]) + 64.0, lane_cy)
	elif from_dir == "W":
		player_pos = Vector2(float(sb_sp["max_x"]) - 64.0, lane_cy)
	elif from_dir == "N":
		player_pos = Vector2(ROOM_W * 0.5, float(sb_sp["max_y"]) - 42.0)
	elif from_dir == "S":
		player_pos = Vector2(ROOM_W * 0.5, float(sb_sp["min_y"]) + 42.0)
	else:
		player_pos = Vector2(float(sb_sp["min_x"]) + 110.0, lane_cy)
	player_pos = _clamp_to_playable_arena(player_pos, PLAYER_R, false)
	player_vel = Vector2.ZERO
	attack_lunge_vel = Vector2.ZERO
	doran_event_kind = ""
	doran_event_done_in_room = false
	doran_easter_triggered_in_room = false
	doran_combat_elapsed = 0.0
	doran_vel = Vector2.ZERO
	var rtype_d: String = str(room["type"])
	if not boss_sample_mode and special_arena_mode == "" and rtype_d != "boss" and not bool(room["cleared"]):
		if GameState.doran_quest_stage == 0 and cur_room_idx >= 1:
			doran_event_kind = "rescue"
			doran_event_pos = Vector2(ROOM_W * 0.62, lane_cy)
			doran_pos = doran_event_pos
			doran_facing = -1.0
			doran_vis_face = -1.0
			_doran_say("등불 기름이 바닥났소! 이 녀석들을 막아주시오!", 4.5)
		elif GameState.doran_quest_stage == 1 and (cur_room_idx >= 2 or current_stage_idx >= 1):
			doran_event_kind = "brazier"
			doran_event_pos = Vector2(ROOM_W * 0.58, float(sb_sp["min_y"]) + 52.0)
			doran_pos = doran_event_pos + Vector2(-48.0, 10.0)
			doran_facing = 1.0
			doran_vis_face = 1.0
			_doran_say("고대 화로가 식어버렸군... 방을 정리하고 불씨를 지펴주시게!", 4.5)
	if _is_doran_active_in_room() and doran_event_kind == "":
		doran_pos = player_pos + Vector2(-56.0, -34.0)
		doran_facing = 1.0
		doran_atk_cd = 1.6
		_spawn_light_pillar(doran_pos, 64.0, Color(1.0, 0.84, 0.34), 0.55)
		_doran_say("조력 요청을 받았소! 내 등불로 어둠을 가르겠소!", 4.2)
	elif doran_event_kind == "":
		doran_pos = Vector2(-9999.0, -9999.0)

	var rtype: String = str(room["type"])
	var is_boss_room: bool = (rtype == "boss" and not bool(room["cleared"]))
	room_gimmicks = StageGimmicksMod.spawn_room_gimmicks(current_stage_idx, rtype, ROOM_W, ROOM_H)
	if is_boss_room:
		boss_fight_took_damage = false
	var init_cam_plan: Dictionary = CameraDirectorMod.compute_dungeon_camera_plan(
		current_stage_idx, room, player_pos, Vector2.ZERO, player_pos, enemies,
		0.0, 1.0, cam_user_zoom_offset, anim_clock, ROOM_W, ROOM_H
	)
	cam_cur_zoom = float(init_cam_plan["zoom"])
	cam_cur_rot = float(init_cam_plan["rot"])
	cam_zoom_punch = 0.0
	cam_kick = Vector2.ZERO
	cam.ignore_rotation = false
	cam.zoom = Vector2(cam_cur_zoom, cam_cur_zoom)
	cam.rotation = cam_cur_rot
	cam_target_pos = _compute_dungeon_cam_target(init_cam_plan["focus"] as Vector2, cam_cur_zoom)
	cam.position = cam_target_pos
	cam.reset_smoothing()

	if is_boss_room:
		_spawn_boss()
		boss_speech_timer = 5.4
		boss_intro_timer = boss_intro_max
		_play_bgm("boss")
		_play_sfx("boss_roar")
		var b_st: Dictionary = GameState.get_stage_data(current_stage_idx + 1)
		_show_area_banner(str(BOSS_SIZES[current_stage_idx]["name"]), str(b_st.get("boss_title", "심연의 수호자")), Color(1.0, 0.36, 0.24), 2.8)
		if not boss_sample_mode:
			_trigger_boss_encounter_story(current_stage_idx)
	elif rtype == "start":
		var st0: Dictionary = STAGE_INFO[current_stage_idx]
		var roman_ch: Array[String] = ["I", "II", "III", "IV", "V"]
		var ch_tag: String = "CHAPTER %s  ·  %s" % [roman_ch[clampi(current_stage_idx, 0, 4)], str(st0["title"]).substr(4)]
		_show_area_banner(ch_tag, str(st0["lore"]), Color(1.0, 0.88, 0.52), 3.2)
	elif rtype == "well":
		GameState.rest_at_fairy_well(cur_room_idx)
		_show_area_banner("축복의 화로 발견", "SITE OF GRACE  ·  회복 & 영구 숏컷 해금", Color(0.55, 0.94, 1.0), 2.8)
	elif rtype == "camp":
		_show_area_banner("방랑 야영지", "모닥불 아래에서 보급품을 정비하십시오", Color(1.0, 0.82, 0.42), 2.5)
	elif rtype == "cartographer":
		_show_area_banner("지도 제작자의 쉼터", "방랑 지도 제작자 카르토가 심연의 지도를 그리고 있습니다", Color(0.96, 0.84, 0.48), 2.6)
	elif rtype == "secret":
		_show_area_banner("고대 비밀 비경", "SECRET SANCTUM  ·  봉인된 성물이 잠든 곳", Color(0.82, 0.54, 1.0), 2.8)
	elif (rtype == "combat" or rtype == "elite" or rtype == "rescue") and not bool(room["cleared"]):
		_spawn_combat_wave(rtype == "elite")
		if rtype == "elite":
			_show_area_banner("정예 군단 전장", "ELITE ENCOUNTER  ·  돌파 시 선대 주술 획득", Color(1.0, 0.55, 0.25), 2.4)
		else:
			var lay_b: String = str(room.get("layout", "plaza"))
			var area_nm: String = "심연의 석교" if lay_b == "bridge" else ("십자 결계 회랑" if lay_b == "crossroads" else "고대 석주 광장")
			var area_sub: String = "CHAPTER %d  ·  구역 %d" % [current_stage_idx + 1, cur_room_idx + 1]
			_show_area_banner(area_nm, area_sub, Color(0.92, 0.84, 0.62), 2.0)

func _spawn_room_destructibles(room: Dictionary) -> void:
	room_props.clear()
	room_pillars.clear()
	room_gimmicks.clear()
	capture_ring = {}
	var rtype: String = str(room["type"])
	var sb_d: Dictionary = _get_stage_arena_bounds()
	var top_y: float = float(sb_d["min_y"]) + 28.0
	var bot_y: float = float(sb_d["max_y"]) - 36.0
	# 2.5D 벨트스크롤 전장: 중앙 횡스크롤 통로를 시원하게 비우고, 부술 수 있는 항아리·나무통·광맥만 도로 양옆에 배치!
	if rtype == "combat" or rtype == "elite" or rtype == "altar" or rtype == "rescue" or rtype == "boss":
		var prop_spots: Array[Vector2] = [
			Vector2(ROOM_W * 0.24, top_y), Vector2(ROOM_W * 0.78, top_y),
			Vector2(ROOM_W * 0.34, bot_y), Vector2(ROOM_W * 0.70, bot_y),
			Vector2(ROOM_W * 0.52, top_y + 10.0), Vector2(ROOM_W * 0.52, bot_y - 6.0)
		]
		prop_spots.shuffle()
		var cnt: int = 2 if rtype == "boss" else (5 if rtype == "elite" else 4)
		for i: int in range(cnt):
			var p_kind: String = "ember_pot" if (rtype == "boss" or i < 2) else ("ore" if i % 2 == 0 else "barrel")
			room_props.append({
				"kind": p_kind,
				"pos": prop_spots[i] + Vector2(randf_range(-24.0, 24.0), randf_range(-12.0, 12.0)),
				"hp": 2 if p_kind == "ore" else 1,
				"flash": 0.0
			})

func _get_stage_arena_bounds() -> Dictionary:
	# 2.5D 사이드뷰 벨트스크롤 전용: 5개 신규 원화의 석조 난간·연석(y≈64~70%) 바로 아래부터 하단까지 완벽한 수평 보행 도로!
	match current_stage_idx:
		0: return {"min_x": 84.0, "max_x": ROOM_W - 84.0, "min_y": 648.0, "max_y": ROOM_H - 42.0, "chamfer": 0.0}
		1: return {"min_x": 84.0, "max_x": ROOM_W - 84.0, "min_y": 668.0, "max_y": ROOM_H - 42.0, "chamfer": 0.0}
		2: return {"min_x": 84.0, "max_x": ROOM_W - 84.0, "min_y": 688.0, "max_y": ROOM_H - 42.0, "chamfer": 0.0}
		3: return {"min_x": 84.0, "max_x": ROOM_W - 84.0, "min_y": 678.0, "max_y": ROOM_H - 42.0, "chamfer": 0.0}
		_: return {"min_x": 84.0, "max_x": ROOM_W - 84.0, "min_y": 706.0, "max_y": ROOM_H - 42.0, "chamfer": 0.0}

func _clamp_to_playable_arena(pos: Vector2, rad: float = 18.0, allow_gates: bool = false) -> Vector2:
	if mode != Mode.DUNGEON:
		return pos
	var b: Dictionary = _get_stage_arena_bounds()
	var min_x: float = float(b["min_x"]) + rad
	var max_x: float = float(b["max_x"]) - rad
	var min_y: float = float(b["min_y"]) + rad
	var max_y: float = float(b["max_y"]) - rad
	var lane_mid_y: float = (min_y + max_y) * 0.5

	var p: Vector2 = pos
	# 4방위 포탈 진입구(allow_gates)에서는 문턱까지 자연스럽게 접근 허용
	var in_ew_gate: bool = allow_gates and absf(p.y - lane_mid_y) < 84.0
	var in_ns_gate: bool = allow_gates and absf(p.x - ROOM_W * 0.5) < 80.0
	if in_ew_gate:
		min_x -= 36.0
		max_x += 36.0
	if in_ns_gate:
		min_y -= 26.0
		max_y += 26.0

	p.x = clampf(p.x, min_x, max_x)
	p.y = clampf(p.y, min_y, max_y)
	return p

func _get_dir_gate_pos(dir_k: String) -> Vector2:
	var b: Dictionary = _get_stage_arena_bounds()
	var lane_mid_y: float = (float(b["min_y"]) + float(b["max_y"])) * 0.5
	match dir_k:
		"N": return Vector2(ROOM_W * 0.5, float(b["min_y"]) - 8.0)
		"S": return Vector2(ROOM_W * 0.5, float(b["max_y"]) + 8.0)
		"W": return Vector2(float(b["min_x"]) - 14.0, lane_mid_y)
		_: return Vector2(float(b["max_x"]) + 14.0, lane_mid_y)

func _get_dir_gate_rect(dir_k: String) -> Rect2:
	var gp: Vector2 = _get_dir_gate_pos(dir_k)
	if dir_k == "N" or dir_k == "S":
		return Rect2(gp.x - 62.0, gp.y - 34.0, 124.0, 68.0)
	return Rect2(gp.x - 34.0, gp.y - 62.0, 68.0, 124.0)

func _damage_room_props_in_radius(center: Vector2, radius: float) -> void:
	# 할로우 나이트식 칼로 3번 부수는 숨겨진 균열 벽(Secret Breakable Wall) 판정!
	if mode == Mode.DUNGEON and cur_room_idx >= 0 and cur_room_idx < rooms.size():
		var cur_rm_sw: Dictionary = rooms[cur_room_idx]
		var sw_dir: String = str(cur_rm_sw.get("secret_wall_dir", ""))
		if sw_dir != "" and secret_wall_hp > 0:
			var sw_pos: Vector2 = _get_dir_gate_pos(sw_dir)
			if center.distance_to(sw_pos) <= radius + 68.0:
				secret_wall_hp -= 1
				secret_wall_flash = 1.0
				_play_sfx("forge_hit")
				shake_power = maxf(shake_power, 5.5)
				_spawn_hit_sparks(sw_pos, Vector2(-1.0, 0.0), 10, Color(0.88, 0.62, 1.0))
				_spawn_dust_burst(sw_pos, 6, Vector2(-1.0, 0.0), 1.6, Color(0.55, 0.52, 0.62, 0.85))
				if secret_wall_hp <= 0:
					secret_route_unlocked = true
					_play_sfx("boss_roar")
					_play_sfx("fairy")
					hitstop_timer = maxf(hitstop_timer, 0.07)
					shake_power = maxf(shake_power, 11.0)
					_spawn_slash_ring(sw_pos, 150.0, 0.0, true, Color(0.82, 0.52, 1.0), 0.42)
					_spawn_star_flare(sw_pos, Color(1.0, 0.90, 0.52), 64.0, 0.36)
					_show_area_banner("숨겨진 통로 발견!", "균열된 벽이 무너지며 고대 비밀 비경이 열렸습니다", Color(0.86, 0.58, 1.0), 3.0)
					_show_toast("숨겨진 벽 파괴! 동쪽의 비밀 비경으로 진입할 수 있습니다!", 4.2)
				else:
					dmg_texts.append({"pos": sw_pos + Vector2(-42.0, -32.0), "txt": "균열! (%d/3)" % (3 - secret_wall_hp), "col": Color(0.92, 0.74, 1.0), "life": 0.75})
	for i: int in range(room_props.size() - 1, -1, -1):
		var rp: Dictionary = room_props[i]
		var ppos: Vector2 = rp["pos"] as Vector2
		if ppos.distance_to(center) <= radius + 22.0:
			rp["hp"] = int(rp["hp"]) - 1
			rp["flash"] = 1.0
			if int(rp["hp"]) <= 0:
				var kind: String = str(rp["kind"])
				room_props.remove_at(i)
				if kind == "ember_pot":
					# 전술 폭발 기믹: 균열된 불씨 화약 항아리 폭발! (주변 적 광역 화염 + 기력 대파괴!)
					_play_sfx("boss_roar")
					hitstop_timer = maxf(hitstop_timer, 0.055)
					shake_power = maxf(shake_power, 8.2)
					cam_zoom_punch = maxf(cam_zoom_punch, 0.05)
					_spawn_slash_ring(ppos, 168.0, 0.0, true, Color(1.0, 0.44, 0.14), 0.36)
					_spawn_star_flare(ppos, Color(1.0, 0.82, 0.28), 64.0, 0.32)
					_spawn_hit_sparks(ppos, Vector2.UP, 16, Color(1.5, 0.75, 0.28))
					_spawn_steam_plume(ppos, 6)
					_trigger_impact_juice(0.55, Color(1.0, 0.44, 0.16), 0.16)
					dmg_texts.append({"pos": ppos + Vector2(-38.0, -30.0), "vel": Vector2(0.0, -85.0), "txt": "화약 폭발!", "col": Color(1.0, 0.56, 0.20), "size": 22, "life": 0.95, "max_life": 0.95})
					var blast_d: float = GameState.atk * 2.4
					for ei_p: int in range(enemies.size() - 1, -1, -1):
						var en_p: Dictionary = enemies[ei_p]
						if (en_p["pos"] as Vector2).distance_to(ppos) <= 168.0 + float(en_p["r"]):
							_damage_enemy_posture(en_p, GameState.atk * 3.0)
							_hit_enemy(ei_p, blast_d, true, true)
					continue
				_play_sfx("forge_hit" if kind == "ore" else "hit")
				hitstop_timer = maxf(hitstop_timer, 0.025)
				_spawn_dust_burst(ppos, 7, Vector2.UP, 1.6, Color(0.45, 0.90, 1.0, 0.85) if kind == "ore" else Color(0.76, 0.56, 0.34, 0.85))
				_spawn_star_flare(ppos, Color(0.55, 0.95, 1.0) if kind == "ore" else Color(1.0, 0.82, 0.38), 22.0, 0.18)
				var roll: float = randf()
				if roll < 0.36:
					# D&D 2 클래식: 상자·통 파괴 시 바닥에 '구운 고기' 드롭!
					_spawn_xp_gem(ppos, "meat", int(roundf(GameState.max_hp * 0.22)))
					dmg_texts.append({"pos": ppos + Vector2(-24.0, -24.0), "txt": "구운 고기!", "col": Color(1.0, 0.72, 0.42), "life": 0.90})
				elif roll < 0.72:
					var g_drop: int = randi_range(18, 32)
					GameState.add_gold(g_drop)
					dmg_texts.append({"pos": ppos + Vector2(0.0, -18.0), "txt": "+%dG" % g_drop, "col": Color(1.0, 0.88, 0.32), "life": 0.85})
				else:
					if randf() < 0.55:
						dnd_ring.add_item_stock("dagger", 2)
						dmg_texts.append({"pos": ppos + Vector2(-20.0, -20.0), "txt": "단검 +2", "col": Color(0.84, 0.92, 1.0), "life": 0.90})
					else:
						dnd_ring.add_item_stock("oil", 1)
						dmg_texts.append({"pos": ppos + Vector2(-24.0, -20.0), "txt": "오일병 +1", "col": Color(1.0, 0.62, 0.24), "life": 0.90})

func _spawn_combat_wave(is_elite: bool = false) -> void:
	var in_hell: bool = (cur_room_idx >= 0 and cur_room_idx < rooms.size() and bool(rooms[cur_room_idx].get("is_hell_zone", false)))
	var scale_mult: float = (1.0 + float(current_stage_idx) * 0.48) * (1.32 if is_elite else 1.0) * (1.18 if in_hell else 1.0)
	if in_hell:
		_show_area_banner("지옥 오염 구역 진입!", "HELL ZONE · 적 강화(+18%%) · 정화 시 전설 유물 + 220G + 군주의 피 100%%!", Color(1.0, 0.24, 0.18), 3.2)
	var init_cnt: int = (8 if is_elite else 6) + current_stage_idx
	wave_is_elite = is_elite
	wave_spawn_left = (10 if is_elite else 7) + current_stage_idx * 2
	wave_spawn_cd = 1.25
	# 스테이지별 특화 몬스터 편성 (기존 4종 + 신규 커스텀 4종 자연 융합!)
	var stage_pools: Array = [
		["skeleton", "warrior", "blight_slime", "abyss_stalker", "crimson_archer"],
		["skeleton", "mage", "rift_weaver", "abyss_stalker", "abyss_darkrai", "solar_sentinel", "crimson_archer"],
		["warrior", "charger", "burrow_wyrm", "rift_weaver", "ashen_groudon", "abyss_behemoth", "stormfire_reaver"],
		["skeleton", "mage", "abyss_stalker", "burrow_wyrm", "void_giratina", "solar_sentinel", "crimson_archer"],
		["warrior", "charger", "abyss_darkrai", "ashen_groudon", "void_giratina", "abyss_behemoth", "solar_sentinel", "stormfire_reaver"]
	]
	var kinds: Array[String] = []
	var sp_pick: Array = stage_pools[clampi(current_stage_idx, 0, stage_pools.size() - 1)] as Array
	for sk_v: Variant in sp_pick:
		kinds.append(str(sk_v))
	if is_elite and not kinds.has("rift_weaver"):
		kinds.append("rift_weaver")
	var sb_w: Dictionary = _get_stage_arena_bounds()
	var lane_mid_w: float = (float(sb_w["min_y"]) + float(sb_w["max_y"])) * 0.5
	for i: int in range(init_cnt):
		var k: String = kinds[i % kinds.size()]
		var px_w: float = randf_range(ROOM_W * 0.44, ROOM_W * 0.88)
		var py_w: float = randf_range(float(sb_w["min_y"]) + 30.0, float(sb_w["max_y"]) - 30.0)
		var pos: Vector2 = _clamp_to_playable_arena(Vector2(px_w, py_w), 26.0, false)
		var spawn_champ: bool = (is_elite and i < 2) or (not is_elite and i == 0 and randf() < 0.58)
		_spawn_enemy(k, pos, scale_mult, spawn_champ)
	if randf() < (0.30 if is_elite else 0.16):
		_spawn_enemy("goblin", Vector2(ROOM_W * 0.74, lane_mid_w), scale_mult, false)
		_show_toast("탐욕의 보물 고블린이 황금 보따리를 메고 나타났습니다! 놓치지 마세요!")

func _spawn_enemy(kind: String, pos: Vector2, mult: float, make_elite: bool = false) -> void:
	var hp_val: float = 56.0 * mult
	var atk_val: float = 12.0 * mult
	var spd_val: float = 95.0
	var r: float = 18.0
	var draw_sz: float = 54.0
	var e_name: String = "스켈레톤"
	# 스테이지별 고유 몬스터 생태계 (ST1~ST5마다 이름·외형 색감·속성 투사체 완전 차별화!)
	var st_i_m: int = clampi(current_stage_idx, 0, 4)
	var st_names_skel: Array[String] = ["부패한 해골 보초", "묘지 망령 기사", "잿빛 중갑 해골", "설산 빙골병", "고대 용골 기사"]
	var st_names_war: Array[String] = ["고블린 약탈병", "저주받은 구울 전사", "흑요석 근위병", "동토의 얼음전사", "용혈 근위대"]
	var st_names_mage: Array[String] = ["고블린 주술사", "네크로맨서 시종", "화염 교단 술사", "빙결 서리술사", "적룡 화염술사"]
	var st_names_chg: Array[String] = ["숲 멧돼지 돌격수", "원혼 돌진수", "용암 뿔마수", "서리 늑대돌격수", "지옥 불꽃 마수"]
	var st_names_stk: Array[String] = ["황혼의 그림자 암살자", "망령 분신 암습자", "잿빛 쌍낫 분신수", "설산 서리 분신수", "심연의 진홍 분신수"]
	var st_names_rft: Array[String] = ["숲의 균열 사제", "망령 염동 주교", "흑요석 염동 사제", "만년빙 균열 사제", "적룡 심연 사제"]
	var st_names_blt: Array[String] = ["늪지 역병 점액체", "묘지 부패 점액체", "잿빛 유황 점액체", "빙결 독포자 점액체", "용암 역병 점액체"]
	var st_names_wrm: Array[String] = ["유적 굴착 지룡충", "묘지 해골 지룡충", "흑요석 용암 심연충", "만년설 빙하 심연충", "화산 대지 심연충"]
	var st_tints: Array[Color] = [
		Color(1.0, 1.0, 1.0, 1.0),
		Color(0.80, 0.76, 1.22, 1.0),
		Color(1.24, 0.80, 0.66, 1.0),
		Color(0.72, 0.96, 1.28, 1.0),
		Color(1.30, 0.70, 0.62, 1.0)
	]
	var st_pcols: Array[Color] = [
		Color(0.42, 0.95, 0.45),
		Color(0.76, 0.32, 1.0),
		Color(1.0, 0.44, 0.14),
		Color(0.36, 0.88, 1.0),
		Color(1.0, 0.24, 0.18)
	]
	var biome_tint: Color = st_tints[st_i_m]
	var biome_pcol: Color = st_pcols[st_i_m]

	match kind:
		"skeleton":
			hp_val = 58.0 * mult; atk_val = 12.0 * mult; spd_val = 118.0; r = 16.0; draw_sz = 48.0; e_name = st_names_skel[st_i_m]
		"warrior":
			hp_val = 84.0 * mult; atk_val = 16.0 * mult; spd_val = 96.0; r = 20.0; draw_sz = 58.0; e_name = st_names_war[st_i_m]
		"mage":
			hp_val = 64.0 * mult; atk_val = 17.0 * mult; spd_val = 84.0; r = 18.0; draw_sz = 54.0; e_name = st_names_mage[st_i_m]
		"charger":
			hp_val = 126.0 * mult; atk_val = 22.0 * mult; spd_val = 132.0; r = 28.0; draw_sz = 88.0; e_name = st_names_chg[st_i_m]
		"abyss_stalker":
			hp_val = 76.0 * mult; atk_val = 18.0 * mult; spd_val = 148.0; r = 19.0; draw_sz = 64.0; e_name = st_names_stk[st_i_m]
		"rift_weaver":
			hp_val = 92.0 * mult; atk_val = 19.0 * mult; spd_val = 90.0; r = 20.0; draw_sz = 72.0; e_name = st_names_rft[st_i_m]
		"blight_slime":
			hp_val = 116.0 * mult; atk_val = 15.0 * mult; spd_val = 74.0; r = 24.0; draw_sz = 72.0; e_name = st_names_blt[st_i_m]
		"burrow_wyrm":
			hp_val = 138.0 * mult; atk_val = 24.0 * mult; spd_val = 104.0; r = 26.0; draw_sz = 84.0; e_name = st_names_wrm[st_i_m]
		"abyss_darkrai":
			hp_val = 152.0 * mult; atk_val = 23.0 * mult; spd_val = 136.0; r = 23.0; draw_sz = 78.0; e_name = "악몽의 장막 군주"
		"ashen_groudon":
			hp_val = 196.0 * mult; atk_val = 27.0 * mult; spd_val = 92.0; r = 30.0; draw_sz = 94.0; e_name = "용암 대지 거신"
		"void_giratina":
			hp_val = 178.0 * mult; atk_val = 26.0 * mult; spd_val = 116.0; r = 28.0; draw_sz = 92.0; e_name = "반전 차원의 심연룡"
		"abyss_behemoth":
			hp_val = 218.0 * mult; atk_val = 27.0 * mult; spd_val = 88.0; r = 32.0; draw_sz = 104.0; e_name = "갑주 심연 베히모스"
		"solar_sentinel":
			hp_val = 192.0 * mult; atk_val = 26.0 * mult; spd_val = 104.0; r = 27.0; draw_sz = 96.0; e_name = "성화 수호자 거신"
		"crimson_archer":
			hp_val = 128.0 * mult; atk_val = 22.0 * mult; spd_val = 142.0; r = 20.0; draw_sz = 70.0; e_name = "진홍 심연 궁수"
		"stormfire_reaver":
			hp_val = 186.0 * mult; atk_val = 25.0 * mult; spd_val = 124.0; r = 26.0; draw_sz = 84.0; e_name = "폭풍 화염 약탈자"
		"corrupt_hero":
			hp_val = 160.0 * mult; atk_val = 22.0 * mult; spd_val = 138.0; r = 20.0; draw_sz = 68.0; e_name = "타락한 선대 영웅"
		"baby_drake":
			hp_val = 74.0 * mult; atk_val = 16.0 * mult; spd_val = 162.0; r = 16.0; draw_sz = 52.0; e_name = "부화한 아기 비룡"
		"mimic":
			hp_val = 175.0 * mult; atk_val = 24.0 * mult; spd_val = 118.0; r = 23.0; draw_sz = 66.0; e_name = "탐욕의 미믹"
		"book_monster":
			hp_val = 140.0 * mult; atk_val = 20.0 * mult; spd_val = 92.0; r = 21.0; draw_sz = 60.0; e_name = "금기의 마도서"
		"goblin":
			hp_val = 135.0 * mult; atk_val = 0.0; spd_val = 145.0; r = 16.0; draw_sz = 48.0; e_name = "보물 고블린"

	var affix_key: String = ""
	var affix_col: Color = Color(1.0, 0.84, 0.34)
	if make_elite and kind != "goblin":
		var affixes: Array[String] = ["fire", "frost", "frenzy", "vamp"]
		affix_key = affixes[randi() % affixes.size()]
		hp_val *= 1.85
		atk_val *= 1.22
		r *= 1.12
		draw_sz *= 1.18
		match affix_key:
			"fire":
				e_name = "[화염] " + e_name
				affix_col = Color(1.0, 0.44, 0.16)
			"frost":
				e_name = "[빙결] " + e_name
				affix_col = Color(0.40, 0.92, 1.0)
			"frenzy":
				e_name = "[광폭] " + e_name
				affix_col = Color(1.0, 0.24, 0.30)
				spd_val *= 1.26
			"vamp":
				e_name = "[흡혈] " + e_name
				affix_col = Color(0.84, 0.32, 0.96)

	# 하드코어 소울라이크 전투 템포 (긴장감 있는 공격력·체력)
	var ng_hp_m: float = GameState.get_ng_enemy_hp_mult() * 2.95
	var ng_atk_m: float = GameState.get_ng_enemy_atk_mult() * 1.92
	hp_val = roundf(hp_val * ng_hp_m)
	atk_val = roundf(atk_val * ng_atk_m)
	spd_val *= 1.22

	var has_post: bool = (kind == "charger" or kind == "mimic" or affix_key != "")
	var post_max: float = roundf(hp_val * 0.65) if has_post else 0.0
	enemies.append({
		"uid": randi(),
		"kind": kind, "name": e_name, "affix": affix_key, "affix_col": affix_col,
		"biome_tint": biome_tint, "proj_col": biome_pcol,
		"pos": pos, "vel": Vector2.ZERO, "hp": hp_val, "max_hp": hp_val,
		"posture": post_max, "max_posture": post_max, "exhausted": 0.0,
		"atk": atk_val, "spd": spd_val, "r": r, "draw": draw_sz, "is_boss": false,
		"cd": randf_range(0.42, 0.95), "spec_cd": randf_range(1.9, 3.2), "flash": 0.0, "life": 12.0,
		"facing": -1.0, "vis_facing": -1.0, "walk_p": randf_range(0.0, TAU), "lean": 0.0,
		"squash": Vector2.ONE, "windup": 0.0, "windup_max": 0.28, "windup_dir": Vector2.LEFT, "windup_type": "",
		"strafe_sign": (1.0 if randf() < 0.5 else -1.0), "strafe_cd": randf_range(1.0, 2.0), "dust_cd": 0.0
	})

func _spawn_boss() -> void:
	var binfo: Dictionary = BOSS_SIZES[current_stage_idx]
	var st_data: Dictionary = GameState.get_stage_data(current_stage_idx + 1)
	var mult: float = 1.0 + float(current_stage_idx) * 0.65
	var coop_hp_m: float = 1.20 if doran_summoned else 1.0
	var hp_val: float = roundf(float(st_data.get("boss_hp", 650.0)) * 1.88 * coop_hp_m * GameState.get_ng_enemy_hp_mult())
	var b_atk: float = 29.0 * mult * 1.86 * GameState.get_ng_enemy_atk_mult()
	var b_name: String = str(binfo["name"])
	if GameState.ng_plus_level > 0:
		b_name += " [잿빛 각성 +%d]" % GameState.ng_plus_level
	var part_names: Array[String] = ["대도끼 날", "심연의 진안", "흑요석 투구", "만년빙 날개", "적룡의 역린"]
	var p_name: String = part_names[clampi(current_stage_idx, 0, part_names.size() - 1)]
	var p_hp: float = roundf(hp_val * 0.36)
	var b_posture: float = roundf(hp_val * 0.42)
	var sb_b: Dictionary = _get_stage_arena_bounds()
	var boss_y_sp: float = (float(sb_b["min_y"]) + float(sb_b["max_y"])) * 0.5
	enemies.append({
		"uid": randi(),
		"kind": "boss", "boss_idx": current_stage_idx, "name": b_name,
		"pos": Vector2(ROOM_W * 0.72, boss_y_sp), "vel": Vector2.ZERO,
		"hp": hp_val, "max_hp": hp_val, "part_name": p_name, "part_hp": p_hp, "part_max_hp": p_hp, "part_broken": false,
		"posture": b_posture, "max_posture": b_posture, "exhausted": 0.0,
		"burst_cd": 4.8, "burst_t": 0.0,
		"atk": b_atk, "spd": (96.0 + float(current_stage_idx) * 9.0) * 1.24,
		"r": float(binfo["r"]), "draw": float(binfo["draw"]), "is_boss": true,
		"phase": 1, "cd": 0.65, "spec_cd": 1.95, "flash": 0.0, "life": 9999.0,
		"facing": -1.0, "vis_facing": -1.0, "walk_p": 0.0, "lean": 0.0,
		"squash": Vector2.ONE, "windup": 0.0, "windup_max": 0.36, "windup_dir": Vector2.LEFT, "windup_type": "",
		"strafe_sign": 1.0, "strafe_cd": 1.6, "dust_cd": 0.0
	})

func _spawn_veil_boss(profile: Dictionary, spawn_pos: Vector2, is_boss_flag: bool = true) -> void:
	var hp_val: float = roundf(float(profile["hp"]) * GameState.get_ng_enemy_hp_mult())
	var atk_val: float = roundf(float(profile["atk"]) * GameState.get_ng_enemy_atk_mult())
	var p_hp: float = roundf(hp_val * 0.36)
	var b_posture: float = roundf(hp_val * 0.42)
	enemies.append({
		"uid": randi(),
		"kind": "veil_boss", "boss_idx": -1,
		"hero_id": str(profile["hero_id"]),
		"hero_title": str(profile["hero_title"]),
		"callsign": str(profile["callsign"]),
		"tier": str(profile["tier"]),
		"tier_label": str(profile["tier_label"]),
		"tier_col": profile["tier_col"],
		"is_ranged": bool(profile["is_ranged"]),
		"is_self_ghost": bool(profile["is_self_ghost"]),
		"dodge_chance": float(profile["dodge_chance"]),
		"parry_chance": float(profile["parry_chance"]),
		"flasks_left": int(profile["flasks"]),
		"wait_kneel": bool(profile["wait_kneel"]),
		"veil_parry_t": 0.0,
		"veil_parry_cd": randf_range(3.0, 4.8),
		"veil_dash_cd": randf_range(2.2, 3.6),
		"veil_q_cd": randf_range(3.6, 5.2),
		"name": str(profile["display_name"]),
		"pos": spawn_pos, "vel": Vector2.ZERO,
		"hp": hp_val, "max_hp": hp_val,
		"part_name": "황금 면사포", "part_hp": p_hp, "part_max_hp": p_hp, "part_broken": false,
		"posture": b_posture, "max_posture": b_posture, "exhausted": 0.0,
		"burst_cd": 10.5, "burst_t": 0.0,
		"atk": atk_val, "spd": float(profile["spd"]),
		"r": 22.0, "draw": 68.0, "is_boss": is_boss_flag,
		"phase": 1, "cd": 1.15, "spec_cd": 4.2, "flash": 0.0, "life": 9999.0,
		"facing": -1.0, "vis_facing": -1.0, "walk_p": 0.0, "lean": 0.0,
		"squash": Vector2.ONE, "windup": 0.0, "windup_max": 0.34, "windup_dir": Vector2.LEFT, "windup_type": "",
		"strafe_sign": (1.0 if randf() < 0.5 else -1.0), "strafe_cd": 1.6, "dust_cd": 0.0
	})

func _setup_special_arena_room(label_txt: String, stage_visual_idx: int) -> void:
	current_stage_idx = clampi(stage_visual_idx, 0, STAGE_INFO.size() - 1)
	mode = Mode.DUNGEON
	_trigger_cinematic_wipe(Color(1.0, 0.72, 0.22))
	story_queue.clear()
	story_idx = 0
	active_menu = ""
	menu_panel.visible = false
	_close_hero_pick_card()
	is_guarding = false
	parry_window = 0.0
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	rooms.clear()
	rooms.append({
		"idx": 0, "type": "boss", "label": label_txt, "map_pos": Vector2(3.0, 1.0),
		"next": [], "prev": [], "secret": false,
		"visited": true, "cleared": false,
		"has_chest": false, "chest_open": true, "chest_mimic": false, "chest_pos": Vector2(ROOM_W * 0.5, ROOM_H * 0.5),
		"has_shrine": false, "shrine_used": true, "shrine_type": "frenzy", "shrine_pos": Vector2(ROOM_W * 0.5, ROOM_H * 0.5),
		"has_ritual": false, "ritual_used": true, "ritual_pos": Vector2(ROOM_W * 0.5, ROOM_H * 0.5),
		"has_altar": false, "altar_used": true, "altar_pos": Vector2(ROOM_W * 0.5, ROOM_H * 0.5),
		"has_camp": false, "camp_bought": {}, "camp_pos": Vector2(ROOM_W * 0.5, ROOM_H * 0.5),
		"has_scout": false, "scout_saved": true, "scout_pos": Vector2(ROOM_W * 0.5, ROOM_H * 0.5),
		"has_secret_reward": false, "secret_claimed": true, "secret_pos": Vector2(ROOM_W * 0.5, ROOM_H * 0.5),
		"has_trial": false, "trial_state": 0, "trial_pos": Vector2(ROOM_W * 0.5, ROOM_H * 0.5),
		"traps": []
	})
	cur_room_idx = 0
	enemies.clear()
	projectiles.clear()
	enemy_projs.clear()
	telegraphs.clear()
	dash_ghosts.clear()
	hero_cape_pts.clear()
	death_bursts.clear()
	dust_particles.clear()
	hit_sparks.clear()
	battle_scars.clear()
	slash_rings.clear()
	star_flares.clear()
	light_pillars.clear()
	lightning_bolts.clear()
	clash_state = {}
	floor_zones.clear()
	counter_shields.clear()
	decoys.clear()
	levitated_rocks.clear()
	steam_plumes.clear()
	meteors.clear()
	enemy_meteors.clear()
	enemy_rocks.clear()
	enemy_zones.clear()
	enemy_shields.clear()
	enemy_decoys.clear()
	xp_gems.clear()
	loot_drops.clear()
	beam_fx.clear()
	stalker_clones.clear()
	boss_dual_lasers.clear()
	doom_rings.clear()
	starbursts.clear()
	room_stealth_patches.clear()
	room_floor_spikes.clear()
	player_doom_t = 0.0
	player_in_stealth = false
	capture_ring = {}
	wave_spawn_left = 0
	corpse_carve = {}
	ember_absorb_prog = 0.0
	ember_absorb_active = false
	finisher_seq_t = 0.0
	finisher_seq_stage = 0
	finisher_sealed_boss = false
	boss_tech_count = 0
	boss_brutal_count = 0
	finisher_reason_title = ""
	_spawn_room_destructibles(rooms[0])
	cam_cur_zoom = 0.88
	cam_zoom_punch = 0.0
	cam.zoom = Vector2(cam_cur_zoom, cam_cur_zoom)

func _start_veil_duel(force_tier: String = "") -> void:
	if lord_base_max_hp > 0.0:
		lord_base_max_hp = 0.0
		GameState.recalc_stats(true)
	special_arena_mode = "veil_duel"
	lord_defense_round = 0
	lord_fog_delay = 0.0
	lord_kneel_taunt = false
	_setup_special_arena_room("황금 면사포의 알현실", 2)
	player_pos = Vector2(142.0, ROOM_H * 0.5)
	player_vel = Vector2.ZERO
	facing_sign = 1.0
	doran_summoned = false
	doran_pos = Vector2(-9999.0, -9999.0)
	cam_target_pos = _compute_dungeon_cam_target(player_pos, cam_cur_zoom)
	cam.position = cam_target_pos
	cam.reset_smoothing()
	var prof: Dictionary = GhostBossMod.generate_veil_boss_profile(maxi(1, GameState.current_stage - 1), GameState.fallen_corpses, force_tier)
	var sp_pos: Vector2 = Vector2(ROOM_W * 0.52, ROOM_H * 0.50) if bool(prof["wait_kneel"]) else (Vector2(ROOM_W * 0.42, ROOM_H * 0.50) if str(prof["tier"]) == "novice" else Vector2(ROOM_W * 0.66, ROOM_H * 0.50))
	_spawn_veil_boss(prof, sp_pos, true)
	boss_intro_timer = boss_intro_max
	_play_bgm("boss")
	_play_sfx("portal")
	_play_sfx("boss_roar")
	_show_area_banner("" + str(prof["display_name"]), str(prof["intro_hint"]), prof["tier_col"] as Color, 3.8)
	_show_toast("매번 다른 영웅·실력의 계승자가 침입합니다! (%s)" % str(prof["tier_label"]), 4.4)

func _start_lord_defense(next_round: int = 1) -> void:
	if lord_base_max_hp > 0.0:
		GameState.recalc_stats(true)
	special_arena_mode = "lord_defense"
	lord_defense_round = next_round
	lord_fog_delay = 2.6
	lord_kneel_taunt = true
	lord_base_max_hp = GameState.max_hp
	GameState.max_hp = roundf(lord_base_max_hp * 2.8)
	GameState.hp = GameState.max_hp
	GameState.potions = GameState.max_potions
	_setup_special_arena_room("잿빛 군주의 알현실 (보스 소환전)", 4)
	player_pos = Vector2(ROOM_W * 0.60, ROOM_H * 0.50)
	player_vel = Vector2.ZERO
	facing_sign = -1.0
	visual_facing = -1.0
	doran_pos = Vector2(-9999.0, -9999.0)
	cam_target_pos = _compute_dungeon_cam_target(player_pos, cam_cur_zoom)
	cam.position = cam_target_pos
	cam.reset_smoothing()
	_play_bgm("boss")
	_play_sfx("portal")
	_play_sfx("forge_done")
	_spawn_light_pillar(player_pos, 110.0, Color(1.0, 0.78, 0.24), 0.70)
	_show_area_banner("잿빛 군주 소환전 — 웨이브 %d" % lord_defense_round, "당신이 이 방의 보스입니다! 안개 문으로 도전자가 침입합니다... ([E] 무릎 꿇기 도발)", Color(1.0, 0.82, 0.28), 3.8)
	_show_toast("심연의 종이 울렸습니다! 당신의 최대 체력이 2.8배로 증폭되어 보스로 강림했습니다!", 4.5)

func _update_veil_hero_ai(e: Dictionary, dt: float, to_p: Vector2, dist: float, dir_to_p: Vector2) -> Vector2:
	var epos: Vector2 = e["pos"] as Vector2
	var e_spd: float = float(e["spd"])
	var tier: String = str(e.get("tier", "veteran"))
	var hid_v: String = str(e.get("hero_id", "paladin"))
	var is_ranged_v: bool = bool(e.get("is_ranged", false))
	e["veil_parry_t"] = maxf(0.0, float(e.get("veil_parry_t", 0.0)) - dt)
	e["veil_parry_cd"] = maxf(0.0, float(e.get("veil_parry_cd", 3.5)) - dt)
	e["veil_dash_cd"] = maxf(0.0, float(e.get("veil_dash_cd", 2.8)) - dt)
	e["veil_q_cd"] = maxf(0.0, float(e.get("veil_q_cd", 4.2)) - dt)

	# 심연의 고인물 심리전: 중앙에 무릎 꿇고 미동도 없이 기다리다 플레이어가 접근하면 천천히 기립!
	if bool(e.get("wait_kneel", false)):
		e["facing"] = 1.0 if to_p.x >= 0.0 else -1.0
		if dist < 285.0:
			e["wait_kneel"] = false
			e["cd"] = 0.65
			_play_sfx("parry")
			shake_power = maxf(shake_power, 5.5)
			_spawn_star_flare(epos + Vector2(0.0, -24.0), Color(1.0, 0.84, 0.28), 54.0, 0.34)
			dmg_texts.append({"pos": epos + Vector2(-48.0, -56.0), "txt": "심연의 고인물 기립!", "col": Color(1.0, 0.30, 0.24), "size": 22, "life": 1.25, "max_life": 1.25})
			_show_toast("중앙에 앉아 있던 고인물이 천천히 일어섭니다! 패링과 회피에 대비하세요!", 3.4)
		return Vector2.ZERO

	# 체력 42% 이하 시 원정 포션 1회 복용 (숙련자 / 고인물)
	if int(e.get("flasks_left", 0)) > 0 and float(e["hp"]) <= float(e["max_hp"]) * 0.42 and float(e.get("exhausted", 0.0)) <= 0.0:
		e["flasks_left"] = int(e["flasks_left"]) - 1
		var heal_amt: float = roundf(float(e["max_hp"]) * 0.26)
		e["hp"] = minf(float(e["max_hp"]), float(e["hp"]) + heal_amt)
		_play_sfx("fairy")
		_spawn_light_pillar(epos, 54.0, Color(1.0, 0.42, 0.22), 0.45)
		dmg_texts.append({"pos": epos + Vector2(-34.0, -48.0), "txt": "포션 +%d" % int(heal_amt), "col": Color(1.0, 0.78, 0.34), "size": 18, "life": 1.0, "max_life": 1.0})

	# 고인물/숙련자 리액티브 패링 태세 전개!
	if tier != "novice" and float(e["veil_parry_cd"]) <= 0.0 and dist < 190.0 and float(e.get("windup", 0.0)) <= 0.0:
		if randf() < float(e.get("parry_chance", 0.2)):
			e["veil_parry_t"] = 0.72 if tier == "grandmaster" else 0.45
			e["veil_parry_cd"] = 4.2 if tier == "grandmaster" else 6.2
			_play_sfx("guard_up")
			dmg_texts.append({"pos": epos + Vector2(-28.0, -44.0), "txt": "패링 태세!", "col": Color(1.0, 0.90, 0.38), "size": 16, "life": 0.75, "max_life": 0.75})
		else:
			e["veil_parry_cd"] = 2.6

	# 고인물/숙련자 전술 구르기(측면/뒤잡기 대시)
	var perp_v: Vector2 = Vector2(-dir_to_p.y, dir_to_p.x) * float(e.get("strafe_sign", 1.0))
	if tier != "novice" and float(e["veil_dash_cd"]) <= 0.0 and dist < 240.0:
		e["veil_dash_cd"] = 2.6 if tier == "grandmaster" else 4.0
		var dash_d: Vector2 = (-dir_to_p * 0.65 + perp_v * 0.75).normalized() if is_ranged_v else (dir_to_p * 0.45 + perp_v * 0.88).normalized()
		e["vel"] = dash_d * 440.0
		_play_sfx("roll")
		_spawn_dust_burst(epos + Vector2(0.0, 16.0), 5, -dash_d, 0.65, Color(1.0, 0.82, 0.34, 0.72))

	var desired_v: Vector2 = Vector2.ZERO
	if tier == "novice":
		# 초심자: 문 앞에서 무작정 돌진
		desired_v = dir_to_p * e_spd if dist > 56.0 else perp_v * (e_spd * 0.3)
	elif is_ranged_v:
		if dist < 175.0:
			desired_v = (-dir_to_p * 0.72 + perp_v * 0.65).normalized() * e_spd
		elif dist > 300.0:
			desired_v = (dir_to_p * 0.78 + perp_v * 0.42).normalized() * e_spd
		else:
			desired_v = perp_v * (e_spd * 0.82)
	else:
		if dist > 86.0:
			desired_v = (dir_to_p * 0.84 + perp_v * 0.48).normalized() * e_spd
		else:
			desired_v = perp_v * (e_spd * 0.68)

	# 공격 및 영웅 고유 Q 비기 발동!
	e["cd"] = float(e["cd"]) - dt
	if float(e["cd"]) <= 0.0 and float(e.get("veil_parry_t", 0.0)) <= 0.0:
		if is_ranged_v or dist < 135.0:
			var wd_t: float = 0.24 if tier == "grandmaster" else (0.30 if tier == "veteran" else 0.40)
			e["windup"] = wd_t
			e["windup_max"] = wd_t
			e["windup_dir"] = dir_to_p
			e["windup_type"] = "veil_atk"
	if tier != "novice" and float(e["veil_q_cd"]) <= 0.0 and float(e.get("windup", 0.0)) <= 0.0 and float(e.get("veil_parry_t", 0.0)) <= 0.0:
		e["veil_q_cd"] = 4.6 if tier == "grandmaster" else 6.4
		_veil_hero_q_skill(e, dir_to_p, hid_v)
	return desired_v

func _veil_hero_attack(e: Dictionary, dir: Vector2) -> void:
	var epos: Vector2 = e["pos"] as Vector2
	var hid_v: String = str(e.get("hero_id", "paladin"))
	var tier: String = str(e.get("tier", "veteran"))
	var atk_v: float = float(e["atk"])
	var vis_v: Dictionary = HERO_VISUALS.get(hid_v, HERO_VISUALS["paladin"]) as Dictionary
	var wcol: Color = vis_v["w_col"] as Color
	if bool(e.get("is_ranged", false)):
		_play_sfx("magic")
		var fan_cnt: int = 3 if (hid_v == "elf" or tier == "grandmaster") else 1
		for fk: int in range(fan_cnt):
			var spread: float = (float(fk) - float(fan_cnt - 1) * 0.5) * 0.20
			var vd: Vector2 = dir.rotated(spread)
			enemy_projs.append({
				"pos": epos + vd * 18.0, "vel": vd * (375.0 if hid_v == "elf" else 310.0),
				"atk": atk_v * (0.78 if fan_cnt > 1 else 1.0), "col": wcol, "r": 7.5, "life": 2.6, "elem": "dark"
			})
		_spawn_star_flare(epos + dir * 18.0, wcol, 24.0, 0.18)
		e["cd"] = 1.15 if tier == "grandmaster" else (1.40 if tier == "veteran" else 1.75)
	else:
		e["vel"] = dir * (360.0 if tier == "grandmaster" else 285.0)
		_play_sfx("slash")
		_spawn_slash_ring(epos + dir * 24.0, 74.0, dir.angle(), false, wcol, 0.22)
		if epos.distance_to(player_pos) < 116.0:
			_damage_player(int(atk_v), false)
		e["cd"] = 0.88 if tier == "grandmaster" else (1.15 if tier == "veteran" else 1.48)

func _veil_hero_q_skill(e: Dictionary, dir: Vector2, hid_v: String) -> void:
	var epos: Vector2 = e["pos"] as Vector2
	var atk_v: float = float(e["atk"])
	var vis_v: Dictionary = HERO_VISUALS.get(hid_v, HERO_VISUALS["paladin"]) as Dictionary
	var wcol: Color = vis_v["w_col"] as Color
	_play_sfx("crit")
	dmg_texts.append({"pos": epos + Vector2(-36.0, -52.0), "txt": "영웅 비기 [Q]!", "col": Color(1.0, 0.86, 0.34), "size": 17, "life": 0.90, "max_life": 0.90})
	if hid_v == "paladin" or hid_v == "cleric":
		telegraphs.append({"pos": player_pos, "r": 78.0, "t": 0.72, "max_t": 0.72, "dmg": int(roundf(atk_v * 1.35)), "col": Color(1.0, 0.88, 0.36)})
		_spawn_light_pillar(epos, 54.0, Color(1.0, 0.90, 0.42), 0.38)
	elif hid_v == "berserker":
		e["vel"] = dir * 500.0
		_spawn_slash_ring(epos, 128.0, 0.0, true, Color(1.0, 0.34, 0.18), 0.34)
		if epos.distance_to(player_pos) < 142.0:
			_damage_player(int(atk_v * 1.35), false)
	else:
		for k_q: int in range(5):
			var a_q: float = (float(k_q) - 2.0) * 0.24
			var vd_q: Vector2 = dir.rotated(a_q)
			enemy_projs.append({
				"pos": epos + vd_q * 20.0, "vel": vd_q * 330.0,
				"atk": atk_v * 0.85, "col": wcol, "r": 8.5, "life": 2.8, "elem": "dark"
			})
		_spawn_star_flare(epos, wcol, 42.0, 0.26)

func _open_lord_result_menu() -> void:
	active_menu = "lord_result"
	var next_r: int = lord_defense_round + 1
	var wave_desc: String = "2인 협동 원정대 침입!" if next_r >= 3 else "더 숙련된 고인물 도전자 침입!"
	var items: Array[Dictionary] = [
		{
			"text": "[1] 보스 자리 사수! 다음 도전자 맞서기 (웨이브 %d — %s)" % [next_r, wave_desc],
			"col": Color(1.0, 0.84, 0.32), "secondary": false, "disabled": false
		},
		{
			"text": "[2] 보스 소환 해제 & 여명의 선술집으로 귀환",
			"col": Color(0.75, 0.86, 0.96), "secondary": true, "disabled": false
		}
	]
	_set_menu_ui("TARGET DESTROYED — 도전자 격퇴 완료!", "당신은 황금 면사포의 군주로서 웨이브 %d 도전자를 완벽히 물리쳤습니다! (누적 보스 방어: %d회)" % [lord_defense_round, GameState.lord_defenses], items)

func _open_veil_duel_result_menu() -> void:
	active_menu = "veil_result"
	var items: Array[Dictionary] = [
		{
			"text": "[1] 다음 황금 면사포의 계승자와 즉시 재대결 (랜덤 영웅·초보~고인물)",
			"col": Color(1.0, 0.84, 0.32), "secondary": false, "disabled": false
		},
		{
			"text": "[2] 여명의 선술집으로 귀환",
			"col": Color(0.75, 0.86, 0.96), "secondary": true, "disabled": false
		}
	]
	_set_menu_ui("황금 면사포의 계승자 토벌 완료!", "누적 황금 면사포 토벌: %d회  ·  매 도전마다 다른 영웅과 성향(초심자/숙련자/고인물)이 등장합니다." % GameState.veil_boss_kills, items)

func _unhandled_input(event: InputEvent) -> void:
	if mode == Mode.ENDING:
		if event is InputEventKey:
			var kev_e: InputEventKey = event as InputEventKey
			if kev_e.pressed and not kev_e.echo:
				var pk_e: Key = kev_e.physical_keycode
				if pk_e == KEY_ENTER or pk_e == KEY_KP_ENTER or pk_e == KEY_SPACE or pk_e == KEY_ESCAPE:
					_enter_tavern()
		elif event is InputEventMouseButton:
			var mev_e: InputEventMouseButton = event as InputEventMouseButton
			if mev_e.pressed and mev_e.button_index == MOUSE_BUTTON_LEFT:
				if Rect2(460.0, 610.0, 360.0, 52.0).has_point(get_global_mouse_position()):
					_enter_tavern()
		return

	if mode == Mode.TITLE:
		if not title_boot_done:
			var skip_b: bool = false
			if event is InputEventKey:
				var kb: InputEventKey = event as InputEventKey
				skip_b = kb.pressed and not kb.echo
			elif event is InputEventMouseButton:
				var mb_b: InputEventMouseButton = event as InputEventMouseButton
				skip_b = mb_b.pressed
			if skip_b:
				title_boot_done = true
				title_boot_t = 2.6
				_play_sfx("ui_hover")
			return
		if not title_menu_unlocked:
			var unlock_t: bool = false
			if event is InputEventKey:
				var ku: InputEventKey = event as InputEventKey
				unlock_t = ku.pressed and not ku.echo
			elif event is InputEventMouseButton:
				var mu: InputEventMouseButton = event as InputEventMouseButton
				unlock_t = mu.pressed and mu.button_index == MOUSE_BUTTON_LEFT
			if unlock_t:
				title_menu_unlocked = true
				title_ignition_t = 0.72
				title_ui.visible = true
				_play_sfx("parry")
			return
		if event is InputEventKey:
			var kev_t: InputEventKey = event as InputEventKey
			if kev_t.pressed and not kev_t.echo:
				var pk_t: Key = kev_t.physical_keycode
				if pk_t == KEY_ENTER or pk_t == KEY_KP_ENTER or pk_t == KEY_SPACE:
					if GameState.has_save_file():
						_on_continue_pressed()
					else:
						_on_new_game_pressed()
		return

	if mode == Mode.PROLOGUE:
		if prologue_key_cd > 0.0:
			return
		if event is InputEventKey:
			var kev_p: InputEventKey = event as InputEventKey
			if kev_p.pressed and not kev_p.echo:
				var pk_p: Key = kev_p.physical_keycode
				if pk_p == KEY_ESCAPE or kev_p.keycode == KEY_ESCAPE:
					_finish_prologue()
				elif pk_p == KEY_SPACE or pk_p == KEY_ENTER or pk_p == KEY_KP_ENTER or kev_p.keycode == KEY_SPACE:
					_advance_prologue()
		return

	if mode == Mode.HERO_SELECT:
		if event is InputEventKey:
			var kev_s: InputEventKey = event as InputEventKey
			if kev_s.pressed and not kev_s.echo:
				var pk_s: Key = kev_s.physical_keycode
				if pk_s == KEY_UP or pk_s == KEY_W or pk_s == KEY_LEFT or pk_s == KEY_A:
					_select_campfire_hero(select_hero_idx - 1)
				elif pk_s == KEY_DOWN or pk_s == KEY_S or pk_s == KEY_RIGHT or pk_s == KEY_D:
					_select_campfire_hero(select_hero_idx + 1)
				elif pk_s >= KEY_1 and pk_s <= KEY_7:
					_select_campfire_hero(int(pk_s - KEY_1))
				elif pk_s == KEY_Q:
					select_demo_mode = 0
					select_showcase_t = 1.65
					var hid_q: String = GameState.HERO_ORDER[select_hero_idx]
					_play_sfx(str((HERO_SHOWCASE.get(hid_q, {}) as Dictionary).get("sfx", "fairy")))
				elif pk_s == KEY_Z or pk_s == KEY_E:
					select_demo_mode = 1
					select_showcase_t = 1.65
					_play_sfx("slash")
				elif pk_s == KEY_ENTER or pk_s == KEY_KP_ENTER or pk_s == KEY_SPACE:
					_confirm_campfire_hero()
				elif pk_s == KEY_ESCAPE:
					if needs_initial_hero_pick:
						_enter_title()
					else:
						_enter_tavern()
		elif event is InputEventMouseButton:
			var mev_s: InputEventMouseButton = event as InputEventMouseButton
			if mev_s.pressed and mev_s.button_index == MOUSE_BUTTON_LEFT:
				var mp_s: Vector2 = get_global_mouse_position()
				var btn_confirm: Rect2 = Rect2(808.0, 474.0, 408.0, 54.0)
				var btn_back: Rect2 = Rect2(24.0, 15.0, 128.0, 34.0)
				var btn_replay: Rect2 = Rect2(648.0, 90.0, 110.0, 24.0)
				var live_stage_r: Rect2 = Rect2(388.0, 82.0, 378.0, 232.0)
				if btn_confirm.has_point(mp_s):
					_confirm_campfire_hero()
					return
				if btn_back.has_point(mp_s):
					if needs_initial_hero_pick:
						_enter_title()
					else:
						_enter_tavern()
					return
				if btn_replay.has_point(mp_s) or live_stage_r.has_point(mp_s):
					select_demo_mode = (select_demo_mode + 1) % 2
					select_showcase_t = 1.65
					var hid_r: String = GameState.HERO_ORDER[select_hero_idx]
					_play_sfx("slash" if select_demo_mode == 1 else str((HERO_SHOWCASE.get(hid_r, {}) as Dictionary).get("sfx", "fairy")))
					return
				for hi: int in range(GameState.HERO_ORDER.size()):
					var card_r: Rect2 = _get_roster_card_rect(hi, select_step_prog[hi])
					if card_r.has_point(mp_s):
						if hi == select_hero_idx:
							select_showcase_t = 1.65
							var hid_re: String = GameState.HERO_ORDER[select_hero_idx]
							_play_sfx(str((HERO_SHOWCASE.get(hid_re, {}) as Dictionary).get("sfx", "fairy")))
						else:
							_select_campfire_hero(hi)
						return
		return

	if boss_intro_timer > 0.0 and mode == Mode.DUNGEON:
		if event is InputEventKey:
			var kev_bi: InputEventKey = event as InputEventKey
			if kev_bi.pressed and not kev_bi.echo and (kev_bi.physical_keycode == KEY_SPACE or kev_bi.physical_keycode == KEY_ENTER or kev_bi.physical_keycode == KEY_ESCAPE):
				boss_intro_timer = 0.0
		elif event is InputEventMouseButton:
			var mev_bi: InputEventMouseButton = event as InputEventMouseButton
			if mev_bi.pressed and mev_bi.button_index == MOUSE_BUTTON_LEFT:
				boss_intro_timer = 0.0
		return

	if not story_queue.is_empty() and (mode == Mode.TAVERN or mode == Mode.DUNGEON):
		if event is InputEventKey:
			var kev_st: InputEventKey = event as InputEventKey
			if kev_st.pressed and not kev_st.echo:
				if kev_st.physical_keycode == KEY_ESCAPE:
					_skip_story_seq()
				elif kev_st.physical_keycode == KEY_SPACE or kev_st.physical_keycode == KEY_ENTER or kev_st.physical_keycode == KEY_KP_ENTER or kev_st.physical_keycode == KEY_E:
					_advance_story_beat()
		elif event is InputEventMouseButton:
			var mev_st: InputEventMouseButton = event as InputEventMouseButton
			if mev_st.pressed and mev_st.button_index == MOUSE_BUTTON_LEFT:
				_advance_story_beat()
		elif event is InputEventJoypadButton:
			var jev_st: InputEventJoypadButton = event as InputEventJoypadButton
			if jev_st.pressed:
				if jev_st.button_index == JOY_BUTTON_B:
					_skip_story_seq()
				elif jev_st.button_index == JOY_BUTTON_A:
					_advance_story_beat()
		return

	# Xbox / DualSense 공식 게임패드 버튼 입력 처리 (전투·상호작용·메뉴·물약·각성)
	if SettingsManagerMod.gamepad_enabled and event is InputEventJoypadButton and (mode == Mode.TAVERN or mode == Mode.DUNGEON):
		var jev: InputEventJoypadButton = event as InputEventJoypadButton
		if jev.pressed:
			match jev.button_index:
				JOY_BUTTON_START:
					if active_menu != "":
						_close_active_menu()
					else:
						_open_pause_menu()
					return
				JOY_BUTTON_BACK:
					if mode == Mode.DUNGEON and active_menu == "":
						map_mode = 2 if map_mode == 0 else 0
						show_minimap = false
					return
				JOY_BUTTON_B:
					if steam_modal_ui != null and steam_modal_ui.visible:
						steam_modal_ui.call("close_modal")
						_on_steam_modal_closed()
					elif active_menu != "":
						_close_active_menu()
					else:
						_interact()
					return
				JOY_BUTTON_A:
					if active_menu == "stage_clear":
						_exec_stage_clear_action(0)
					elif active_menu == "skills":
						_try_learn_skill_at(skill_tree_sel_idx)
					elif active_menu == "pause":
						_exec_pause_action(pause_sel_idx)
					elif active_menu == "equip":
						if equip_sel_kind == "bag" and equip_sel_bag >= 0:
							_do_equip_selected_bag()
						elif equip_sel_kind == "slot" and equip_sel_slot != "":
							_do_enchant_selected_slot()
					elif active_menu == "":
						GameState.mark_onboarding_step("dodge")
						buf_dash = INPUT_BUFFER_TIME
					return
				JOY_BUTTON_X, JOY_BUTTON_RIGHT_SHOULDER:
					if active_menu == "":
						GameState.mark_onboarding_step("attack")
						buf_attack = INPUT_BUFFER_TIME
					return
				JOY_BUTTON_Y:
					if active_menu == "":
						GameState.mark_onboarding_step("skill")
						buf_skill = INPUT_BUFFER_TIME
					return
				JOY_BUTTON_LEFT_SHOULDER:
					if active_menu == "" and roll_timer <= 0.0 and guard_break_timer <= 0.0:
						GameState.mark_onboarding_step("parry")
						is_guarding = true
						parry_window = 0.25
						_play_sfx("guard_up")
					return
				JOY_BUTTON_DPAD_LEFT:
					if active_menu == "skills":
						skill_tree_sel_idx = (skill_tree_sel_idx + 6) % 9
						_play_sfx("ui_hover")
					return
				JOY_BUTTON_DPAD_RIGHT:
					if active_menu == "skills":
						skill_tree_sel_idx = (skill_tree_sel_idx + 3) % 9
						_play_sfx("ui_hover")
					return
				JOY_BUTTON_DPAD_UP:
					if active_menu == "skills":
						var col_ju: int = skill_tree_sel_idx / 3
						skill_tree_sel_idx = col_ju * 3 + ((skill_tree_sel_idx % 3 + 2) % 3)
						_play_sfx("ui_hover")
					elif active_menu == "pause":
						pause_sel_idx = (pause_sel_idx + 8) % 9
						_play_sfx("ui_hover")
					elif active_menu == "":
						_use_potion()
					return
				JOY_BUTTON_DPAD_DOWN:
					if active_menu == "skills":
						var col_jd: int = skill_tree_sel_idx / 3
						skill_tree_sel_idx = col_jd * 3 + ((skill_tree_sel_idx % 3 + 1) % 3)
						_play_sfx("ui_hover")
					elif active_menu == "pause":
						pause_sel_idx = (pause_sel_idx + 1) % 9
						_play_sfx("ui_hover")
					elif active_menu == "" and mode == Mode.DUNGEON:
						GameState.mark_onboarding_step("ember")
						_activate_phantom_mode()
					return

	if event is InputEventMouseMotion:
		dnd_mouse.notify_mouse_moved(anim_clock)
		if dnd_ring.is_open and active_menu == "":
			var m_ring: Vector2 = get_global_mouse_position()
			dnd_ring.select_by_angle(m_ring - player_pos)
			queue_redraw()
		return

	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		var pk_any: Key = kev.physical_keycode
		if SettingsManagerMod.matches_key("guard_c", int(pk_any)) and not kev.pressed:
			is_guarding = false
			parry_window = 0.0
			return
		if SettingsManagerMod.matches_key("skill_q", int(pk_any)) and not kev.pressed:
			if q_aiming:
				q_aiming = false
				q_hold_time = 0.0
				if active_menu == "":
					buf_skill = INPUT_BUFFER_TIME
			return
		if not kev.pressed or kev.echo:
			return
		var pk: Key = pk_any
		if pk == KEY_ESCAPE:
			if preview_hero_id != "":
				_close_hero_pick_card()
			elif steam_modal_ui != null and steam_modal_ui.visible:
				steam_modal_ui.call("close_modal")
				_on_steam_modal_closed()
			elif active_menu == "stage_clear":
				_exec_stage_clear_action(1)
			elif active_menu != "":
				_close_active_menu()
			elif mode == Mode.DUNGEON and map_mode == 2:
				map_mode = 1
				show_minimap = true
			elif mode == Mode.DUNGEON or mode == Mode.TAVERN:
				_open_pause_menu()
			return
		if (pk == KEY_ENTER or pk == KEY_KP_ENTER) and preview_hero_id != "" and mode == Mode.TAVERN:
			_confirm_hero_selection(preview_hero_id)
			return
		if pk == KEY_F9 and mode == Mode.TAVERN:
			GameState.save_game()
			_enter_title()
			return
		if pk == KEY_B and mode == Mode.TAVERN and active_menu == "":
			_open_compendium_modal(0)
			return
		if pk == KEY_H and mode == Mode.TAVERN and active_menu == "":
			_enter_hero_select()
			return
		if pk == KEY_O:
			if active_menu == "settings":
				_close_active_menu()
			else:
				_open_settings_menu()
			return
		if SettingsManagerMod.matches_key("inventory_i", int(pk)):
			if active_menu == "equip":
				_close_active_menu()
			else:
				_open_equip_menu()
			return
		if SettingsManagerMod.matches_key("skill_tree_u", int(pk)):
			if active_menu == "skills":
				_close_active_menu()
			else:
				_open_skill_tree_menu()
			return
		if pk == KEY_TAB and mode == Mode.DUNGEON and active_menu == "" and not dnd_ring.is_open:
			_call_guild_assist()
			return
		if pk == KEY_M and mode == Mode.DUNGEON and active_menu == "":
			map_mode = 2 if map_mode == 0 else 0
			show_minimap = false
			_show_toast("탐험 기록 지도 열기 ([M] 닫기)" if map_mode == 2 else "지도 닫음", 1.4)
			return
		if active_menu != "":
			if active_menu == "skills":
				if pk == KEY_LEFT or pk == KEY_A:
					skill_tree_sel_idx = (skill_tree_sel_idx + 6) % 9
					_play_sfx("ui_hover")
					return
				elif pk == KEY_RIGHT or pk == KEY_D:
					skill_tree_sel_idx = (skill_tree_sel_idx + 3) % 9
					_play_sfx("ui_hover")
					return
				elif pk == KEY_UP or pk == KEY_W:
					var col_u: int = skill_tree_sel_idx / 3
					var row_u: int = (skill_tree_sel_idx % 3 + 2) % 3
					skill_tree_sel_idx = col_u * 3 + row_u
					_play_sfx("ui_hover")
					return
				elif pk == KEY_DOWN or pk == KEY_S:
					var col_d: int = skill_tree_sel_idx / 3
					var row_d: int = (skill_tree_sel_idx % 3 + 1) % 3
					skill_tree_sel_idx = col_d * 3 + row_d
					_play_sfx("ui_hover")
					return
				elif pk == KEY_ENTER or pk == KEY_KP_ENTER or pk == KEY_SPACE:
					_try_learn_skill_at(skill_tree_sel_idx)
					return
			elif active_menu == "equip":
				if pk == KEY_ENTER or pk == KEY_KP_ENTER or pk == KEY_SPACE:
					if equip_sel_kind == "bag" and equip_sel_bag >= 0:
						_do_equip_selected_bag()
					elif equip_sel_kind == "slot" and equip_sel_slot != "":
						_do_enchant_selected_slot()
					return
				elif pk == KEY_BACKSPACE or pk == KEY_DELETE:
					if equip_sel_kind == "slot" and equip_sel_slot != "":
						_do_unequip_selected_slot()
					return
			elif active_menu == "stage_clear":
				if pk == KEY_ENTER or pk == KEY_KP_ENTER or pk == KEY_SPACE or pk == KEY_1:
					_exec_stage_clear_action(0)
					return
				elif pk == KEY_ESCAPE or pk == KEY_2:
					_exec_stage_clear_action(1)
					return
			elif active_menu == "pause":
				if pk == KEY_UP or pk == KEY_W:
					pause_sel_idx = (pause_sel_idx + 8) % 9
					_play_sfx("ui_hover")
					return
				elif pk == KEY_DOWN or pk == KEY_S:
					pause_sel_idx = (pause_sel_idx + 1) % 9
					_play_sfx("ui_hover")
					return
				elif pk == KEY_ENTER or pk == KEY_KP_ENTER or pk == KEY_SPACE:
					_exec_pause_action(pause_sel_idx)
					return
				elif pk >= KEY_1 and pk <= KEY_9:
					_exec_pause_action(int(pk - KEY_1))
					return
			_handle_menu_key(int(pk))
			return
		if mode == Mode.DUNGEON and boss_sample_mode and pk == KEY_F8:
			_open_boss_sample_hub()
			return
		if mode == Mode.TAVERN and pk >= KEY_F1 and pk <= KEY_F5:
			current_stage_idx = int(pk - KEY_F1)
			GameState.current_stage = current_stage_idx + 1
			GameState.save_game()
			_show_toast("출격 영역 변경: " + str(STAGE_INFO[current_stage_idx]["title"]))
			return
		# 힘싸움 중 연타 입력 처리 (좌클릭 / Space / Q)
		if not clash_state.is_empty():
			if pk == KEY_SPACE or pk == KEY_Q or pk == KEY_E:
				_mash_clash_push()
			return
		# 드루이드 자연 변신 단축키 (0:인간, 1:늑대, 2:곰, 3:서리비룡, 4:리바이어던, 5:비취용신, 6:태양불사조)
		if _get_hero_id() == "druid" and pk >= KEY_0 and pk <= KEY_6:
			_trigger_druid_morph(int(pk - KEY_0))
			return
		# 대마법사 리아 5원소 전환 단축키 (1:화염, 2:빙결, 3:물, 4:번개, 5:바람)
		if _get_hero_id() == "mage" and pk >= KEY_1 and pk <= KEY_5:
			var next_el: int = int(pk - KEY_1)
			if next_el != mage_element:
				mage_prev_element = mage_element
				mage_fusion_window = 4.6
				skill_chain_t = 1.85
				skill_chain_label = "원소 융합"
			mage_element = next_el
			var elem_names: Array[String] = ["화염(운석 메테오)", "빙결(스케이팅 빙판)", "물(4날 카운터 실드)", "번개(연쇄 전격)", "바람(염동력 바위)"]
			var ecol_s: Color = _get_mage_element_color()
			_impulse_squash(Vector2(0.88, 1.15))
			_spawn_slash_ring(player_pos, 64.0, 0.0, true, ecol_s, 0.24)
			_spawn_star_flare(player_pos, ecol_s, 30.0, 0.20)
			_play_sfx("magic")
			_show_toast("대마법사 리아 원소 전환: [%s] (지금 [Q] 시 5원소 융합 토네이도!)" % elem_names[mage_element], 2.6)
			return
		# D&D 2 전술 링 메뉴 열림 상태: 방향키/X/S/A로 0.22배 슬로우모션 중 초고속 전술 선택!
		if dnd_ring.is_open and active_menu == "":
			if pk == KEY_ESCAPE or SettingsManagerMod.matches_key("ring_a", int(pk)):
				dnd_ring.is_open = false
				_play_sfx("ui_click")
				return
			elif SettingsManagerMod.matches_key("move_left", int(pk)) or SettingsManagerMod.matches_key("move_up", int(pk)):
				dnd_ring.step_selection(-1)
				_play_sfx("ui_hover")
				return
			elif SettingsManagerMod.matches_key("move_right", int(pk)) or SettingsManagerMod.matches_key("move_down", int(pk)):
				dnd_ring.step_selection(1)
				_play_sfx("ui_hover")
				return
			elif SettingsManagerMod.matches_key("jump_x", int(pk)) or pk == KEY_TAB:
				dnd_ring.switch_page()
				_play_sfx("ui_click")
				return
			elif SettingsManagerMod.matches_key("use_s", int(pk)) or SettingsManagerMod.matches_key("attack_z", int(pk)) or pk == KEY_ENTER or pk == KEY_SPACE:
				dnd_ring.is_open = false
				_execute_dnd_ring_use()
				return
			return

		# 방향키 좌/우 더블탭 -> D&D 2 질주 대시(Dash Run) 발동!
		if SettingsManagerMod.matches_key("move_left", int(pk)):
			if dnd_action.register_horiz_tap(-1, anim_clock):
				_spawn_dust_burst(player_pos + Vector2(0.0, 14.0), 6, Vector2.LEFT, 1.0, Color(0.84, 0.78, 0.66, 0.80))
				_play_sfx("roll")
		elif SettingsManagerMod.matches_key("move_right", int(pk)):
			if dnd_action.register_horiz_tap(1, anim_clock):
				_spawn_dust_burst(player_pos + Vector2(0.0, 14.0), 6, Vector2.RIGHT, 1.0, Color(0.84, 0.78, 0.66, 0.80))
				_play_sfx("roll")

		# [V] 키로 리아 5원소 / 노아 7변신 원버튼 순환 전환! (X키는 D&D 2 점프/슬라이딩 전용!)
		if pk == KEY_V:
			if _get_hero_id() == "mage":
				mage_prev_element = mage_element
				mage_fusion_window = 4.6
				skill_chain_t = 1.85
				skill_chain_label = "원소 융합"
				mage_element = (mage_element + 1) % 5
				var e_names_x: Array[String] = ["화염(운석 메테오)", "빙결(스케이팅 빙판)", "물(4날 카운터 실드)", "번개(연쇄 전격)", "바람(염동력 바위)"]
				var ec_x: Color = _get_mage_element_color()
				_impulse_squash(Vector2(0.88, 1.15))
				_spawn_slash_ring(player_pos, 64.0, 0.0, true, ec_x, 0.24)
				_spawn_star_flare(player_pos, ec_x, 30.0, 0.20)
				_play_sfx("magic")
				_show_toast("대마법사 리아 원소 순환 [V]: [%s]" % e_names_x[mage_element], 2.4)
				return
			elif _get_hero_id() == "druid":
				_trigger_druid_morph((GameState.druid_form + 1) % 7)
				return

		# D&D 2 핵심 아케이드 키보드 전투 조작 (Z:공격/↑띄우기/공중베기 · X:점프/↓슬라이딩 · C:가드/패링 · A:링메뉴 · S:링사용 · D:메가크러시/불씨!)
		if SettingsManagerMod.matches_key("attack_z", int(pk)):
			GameState.mark_onboarding_step("attack")
			# Z+X 동시 입력 -> D&D 2 메가 크러시!
			if SettingsManagerMod.is_action_pressed("jump_x"):
				_execute_dnd_mega_crush()
				return
			if dnd_action.is_airborne():
				if SettingsManagerMod.is_action_pressed("move_down"):
					dnd_action.start_plunge_dive()
					_play_sfx("sword_heavy")
				else:
					_execute_dnd_air_attack()
				return
			if SettingsManagerMod.is_action_pressed("move_up") and dnd_action.launcher_cd <= 0.0:
				_execute_dnd_uppercut()
				return
			buf_attack = INPUT_BUFFER_TIME
			return
		elif SettingsManagerMod.matches_key("jump_x", int(pk)):
			GameState.mark_onboarding_step("jump")
			if SettingsManagerMod.is_action_pressed("attack_z"):
				_execute_dnd_mega_crush()
				return
			var mv_j: Vector2 = Vector2(
				(1.0 if SettingsManagerMod.is_action_pressed("move_right") else 0.0) - (1.0 if SettingsManagerMod.is_action_pressed("move_left") else 0.0),
				(1.0 if SettingsManagerMod.is_action_pressed("move_down") else 0.0) - (1.0 if SettingsManagerMod.is_action_pressed("move_up") else 0.0)
			)
			var act_j: String = dnd_action.try_jump_or_slide(mv_j, facing_sign)
			if act_j == "slide":
				_play_sfx("slide")
				_spawn_dust_burst(player_pos + Vector2(0.0, 14.0), 8, -dnd_action.slide_dir, 1.15, Color(0.88, 0.80, 0.66, 0.88))
				_impulse_squash(Vector2(1.24, 0.72))
			elif act_j == "jump" or act_j == "double_jump":
				_play_sfx("jump")
				_spawn_dust_burst(player_pos + Vector2(0.0, 14.0), 6, Vector2.UP, 0.85, Color(0.84, 0.80, 0.72, 0.75))
				_impulse_squash(Vector2(0.84, 1.22))
			return
		elif SettingsManagerMod.matches_key("guard_c", int(pk)):
			GameState.mark_onboarding_step("parry")
			if roll_timer <= 0.0 and guard_break_timer <= 0.0:
				atk_timer = 0.0
				swing_anim = 0.0
				is_guarding = true
				parry_window = PARRY_WINDOW_TIME + (0.08 if GameState.has_arcana("master_counter") else 0.0) + (0.08 if GameState.has_khazan_skill("guard_brink") else 0.0)
				_impulse_squash(Vector2(0.86, 1.14))
				_play_sfx("guard_up")
			return
		elif SettingsManagerMod.matches_key("ring_a", int(pk)):
			GameState.mark_onboarding_step("ring")
			dnd_ring.sync_potion_count(GameState.potions, GameState.max_potions)
			dnd_ring.toggle_open()
			_play_sfx("paper_open")
			return
		elif SettingsManagerMod.matches_key("use_s", int(pk)):
			GameState.mark_onboarding_step("ring")
			_execute_dnd_ring_use()
			return
		if SettingsManagerMod.matches_key("interact_e", int(pk)):
			if mode == Mode.DUNGEON:
				var rel_pick: Dictionary = dnd_sig.try_pickup_relic(player_pos)
				if not rel_pick.is_empty():
					_play_sfx("forge_done")
					_spawn_light_pillar(player_pos, 96.0, rel_pick["col"] as Color, 0.55)
					_spawn_star_flare(player_pos, Color(1.0, 0.94, 0.56), 54.0, 0.30)
					_show_area_banner("전설 무기 탈취!  [%s]" % str(rel_pick["ko"]), "12초간 공격력 +65%% · 거대 참격 사거리 +75%% 해방!", rel_pick["col"] as Color, 2.2)
					return
				if _try_brutal_or_burst_counter(true):
					return
			_interact()
		elif (pk == KEY_W) and mode == Mode.DUNGEON and active_menu == "" and not dnd_ring.is_open:
			_call_guild_assist()
			return
		elif mode == Mode.DUNGEON and active_menu == "" and (pk == KEY_F1 or pk == KEY_F2 or ((_get_hero_id() != "mage" and _get_hero_id() != "druid") and (pk == KEY_1 or pk == KEY_2))):
			var sw_slot: int = 0 if (pk == KEY_F1 or pk == KEY_1) else 1
			_execute_tag_swap(sw_slot)
			return
		elif SettingsManagerMod.matches_key("potion_r", int(pk)):
			_use_potion()
		elif SettingsManagerMod.matches_key("awakening_f", int(pk)):
			GameState.mark_onboarding_step("ember")
			_execute_dnd_mega_crush()
		elif SettingsManagerMod.matches_key("skill_q", int(pk)):
			GameState.mark_onboarding_step("skill")
			if q_timer <= 0.0:
				q_aiming = true
				q_hold_time = 0.0
			else:
				buf_skill = INPUT_BUFFER_TIME
		elif SettingsManagerMod.matches_key("dash", int(pk)) or pk == KEY_SHIFT:
			GameState.mark_onboarding_step("dodge")
			buf_dash = INPUT_BUFFER_TIME
	elif event is InputEventMouseButton:
		var mev: InputEventMouseButton = event as InputEventMouseButton
		if not clash_state.is_empty():
			if mev.pressed and (mev.button_index == MOUSE_BUTTON_LEFT or mev.button_index == MOUSE_BUTTON_RIGHT):
				_mash_clash_push()
			return
		if mev.pressed and active_menu == "" and mev.button_index == MOUSE_BUTTON_LEFT:
			if mode == Mode.TAVERN or mode == Mode.DUNGEON:
				# 클릭 가능한 하단 D&D 2 액션 HUD (물약 · Q비기 · D 메가 크러시 · 전술 링 카드) + 우상단 메뉴 버튼!
				if mev.position.distance_to(Vector2(46.0, 666.0)) <= 30.0:
					_use_potion()
					return
				if mev.position.distance_to(Vector2(238.0, 665.0)) <= 30.0:
					_cast_q_skill()
					return
				if mev.position.distance_to(Vector2(304.0, 666.0)) <= 28.0:
					_execute_dnd_mega_crush()
					return
				if Rect2(358.0, 640.0, 228.0, 54.0).has_point(mev.position):
					dnd_ring.sync_potion_count(GameState.potions, GameState.max_potions)
					dnd_ring.toggle_open()
					_play_sfx("paper_open")
					return
				# 좌상단 길드 파트너 초상화 메달 클릭 시 즉시 실시간 태그 교대!
				if mode == Mode.DUNGEON and mev.position.distance_to(Vector2(342.0, 42.0)) <= 22.0:
					_execute_tag_swap(0)
					return
				if mode == Mode.DUNGEON and mev.position.distance_to(Vector2(394.0, 42.0)) <= 22.0:
					_execute_tag_swap(1)
					return
				if Rect2(1060.0, 36.0, 66.0, 26.0).has_point(mev.position):
					_open_equip_menu()
					return
				if Rect2(1130.0, 36.0, 66.0, 26.0).has_point(mev.position):
					_open_skill_tree_menu()
					return
				if Rect2(1198.0, 36.0, 74.0, 26.0).has_point(mev.position):
					_open_pause_menu()
					return
		if mev.pressed and active_menu == "" and (mode == Mode.DUNGEON or mode == Mode.TAVERN):
			# 현대 대작 마우스 휠: 전투 중 멈춤 없이 D&D 링 아이템/마법 슬롯 고속 전환!
			if mev.button_index == MOUSE_BUTTON_WHEEL_UP:
				dnd_ring.step_selection(-1)
				_play_sfx("ui_hover")
				return
			elif mev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				dnd_ring.step_selection(1)
				_play_sfx("ui_hover")
				return
		if mev.button_index == MOUSE_BUTTON_RIGHT:
			if mev.pressed and active_menu == "" and mode == Mode.DUNGEON:
				# 마우스 우클릭 1순위: 적/보스 전술 집중 타겟 마킹 (+15% 치명타 & 도란 집중 공격!)
				var mk_i: int = dnd_mouse.try_mark_enemy(get_global_mouse_position(), enemies)
				if mk_i >= 0:
					_play_sfx("ui_click")
					_show_toast("집중 타겟 지정: [%s] (치명타 +15%% · 도란 우선 공격!)" % str(enemies[mk_i]["name"]), 2.0)
					return
			if mev.pressed and active_menu == "" and roll_timer <= 0.0 and guard_break_timer <= 0.0:
				atk_timer = 0.0
				swing_anim = 0.0
				omega_holding = false
				omega_charge = 0.0
				omega_ready_pinged = false
				if not is_guarding:
					is_guarding = true
					parry_window = PARRY_WINDOW_TIME + (0.08 if GameState.has_arcana("master_counter") else 0.0) + (0.08 if GameState.has_khazan_skill("guard_brink") else 0.0)
					_impulse_squash(Vector2(0.86, 1.14))
					_play_sfx("guard_up")
			elif not mev.pressed:
				is_guarding = false
				parry_window = 0.0
			return
		if mev.button_index == MOUSE_BUTTON_LEFT and not mev.pressed:
			return
		if not mev.pressed:
			return
		if mev.button_index == MOUSE_BUTTON_LEFT and active_menu == "":
			if mode == Mode.TAVERN:
				if not _try_click_tavern_interactable():
					buf_attack = INPUT_BUFFER_TIME
			elif mode == Mode.DUNGEON:
				var vp_mp: Vector2 = get_viewport().get_mouse_position()
				if map_mode == 2:
					if _try_click_full_map(vp_mp):
						return
					if not Rect2(130.0, 68.0, 1020.0, 558.0).has_point(vp_mp):
						map_mode = 1
						show_minimap = true
					return
				if map_mode == 1 and Rect2(1014.0, 82.0, 248.0, 148.0).has_point(vp_mp):
					map_mode = 2
					show_minimap = false
					_play_sfx("paper_open")
					return
				if dnd_ring.is_open:
					dnd_ring.select_by_angle(get_global_mouse_position() - player_pos)
					dnd_ring.is_open = false
					_execute_dnd_ring_use()
					return
				# 드래곤즈 크라운식: 마우스 좌클릭으로 배경의 숨겨진 보물 반짝임 즉시 발굴!
				var found_cache: Dictionary = dnd_mouse.try_uncover_cache(get_global_mouse_position())
				if not found_cache.is_empty():
					_on_dnd_cache_uncovered(found_cache)
					return
				if not _try_click_dungeon_portal():
					GameState.mark_onboarding_step("attack")
					buf_attack = INPUT_BUFFER_TIME

func _advance_prologue() -> void:
	prologue_idx += 1
	prologue_clock = 0.0
	prologue_key_cd = 0.22
	if prologue_idx >= PROLOGUE_SLIDES.size():
		_finish_prologue()
	else:
		_play_sfx("paper_open")
		if prologue_next_btn != null:
			prologue_next_btn.text = "여정 시작  ›" if prologue_idx == PROLOGUE_SLIDES.size() - 1 else "다음 서사  ›"

func _process(raw_delta: float) -> void:
	# 프레임 스파이크(Alt-Tab·창 이동·디스크 지연) 시 물리/타이머 폭주·프리징 방지!
	var delta: float = clampf(raw_delta, 0.0, 0.05)
	anim_clock += delta
	_update_post_processing(delta)
	_update_dynamic_lighting(delta)
	if not mega_cutin_state.is_empty():
		mega_cutin_state["t"] = float(mega_cutin_state["t"]) + delta
		if float(mega_cutin_state["t"]) >= float(mega_cutin_state["dur"]):
			mega_cutin_state = {}
	if screen_wipe_t > 0.0:
		screen_wipe_t = maxf(0.0, screen_wipe_t - delta)
	if room_fade_alpha > 0.0:
		room_fade_alpha = maxf(0.0, room_fade_alpha - delta * 2.75)
	if secret_wall_flash > 0.0:
		secret_wall_flash = maxf(0.0, secret_wall_flash - delta * 3.8)
	if skill_tree_flash_t > 0.0:
		skill_tree_flash_t = maxf(0.0, skill_tree_flash_t - delta)
	if skill_tree_canvas != null and skill_tree_canvas.visible:
		if active_menu != "skills":
			skill_tree_canvas.visible = false
		else:
			skill_tree_canvas.queue_redraw()
	if equip_flash_t > 0.0:
		equip_flash_t = maxf(0.0, equip_flash_t - delta)
	if equip_canvas != null and equip_canvas.visible:
		if active_menu != "equip":
			equip_canvas.visible = false
		else:
			equip_canvas.queue_redraw()
	if pause_flash_t > 0.0:
		pause_flash_t = maxf(0.0, pause_flash_t - delta)
	if pause_canvas != null and pause_canvas.visible:
		if active_menu != "pause":
			pause_canvas.visible = false
		else:
			pause_canvas.queue_redraw()
	if stage_clear_canvas != null and stage_clear_canvas.visible:
		if active_menu != "stage_clear":
			stage_clear_canvas.visible = false
		else:
			stage_clear_clock += delta
			stage_clear_canvas.queue_redraw()
	for e: Dictionary in embers:
		var p: Vector2 = e["pos"] as Vector2
		p.y -= float(e["spd"]) * delta
		p.x += sin(anim_clock * 2.0 + float(e["phase"])) * 14.0 * delta
		if p.y < -10.0:
			p.y = 730.0
			p.x = randf_range(0.0, 1280.0)
		e["pos"] = p

	if mode == Mode.ENDING:
		ending_clock += delta
		ending_btn_hovered = Rect2(460.0, 610.0, 360.0, 52.0).has_point(get_global_mouse_position())
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if ending_btn_hovered else Input.CURSOR_ARROW)
		queue_redraw()
		return

	if mode == Mode.TITLE:
		title_clock += delta
		if not title_boot_done:
			if not title_boot_sfx_played:
				title_boot_sfx_played = true
				_play_sfx("boot_ember")
			title_boot_t += delta
			if title_boot_t >= 3.15:
				title_boot_done = true
		if title_ignition_t > 0.0:
			title_ignition_t = maxf(0.0, title_ignition_t - delta)
		if title_ui != null:
			title_ui.visible = title_boot_done and title_menu_unlocked and active_menu == ""
		var mp_t: Vector2 = get_viewport().get_mouse_position()
		var tgt_norm: Vector2 = Vector2(clampf((mp_t.x - 640.0) / 640.0, -1.0, 1.0), clampf((mp_t.y - 360.0) / 360.0, -1.0, 1.0))
		title_mouse_norm = title_mouse_norm.lerp(tgt_norm, 1.0 - exp(-6.0 * delta))
		if not title_menu_unlocked:
			title_hovered_btn = -1
		elif new_game_btn != null and new_game_btn.get_rect().has_point(mp_t):
			title_hovered_btn = 0
		elif continue_btn != null and not continue_btn.disabled and continue_btn.get_rect().has_point(mp_t):
			title_hovered_btn = 1
		elif sample_demo_btn != null and sample_demo_btn.get_rect().has_point(mp_t):
			title_hovered_btn = 2
		else:
			title_hovered_btn = -1
		queue_redraw()
		return

	if mode == Mode.PROLOGUE:
		prologue_clock += delta
		prologue_key_cd = maxf(0.0, prologue_key_cd - delta)
		if prologue_clock >= 5.5:
			_advance_prologue()
		queue_redraw()
		return

	if mode == Mode.HERO_SELECT:
		if lighting_pipe != null:
			lighting_pipe.update_lighting(delta, anim_clock, false, false, 0, false, Vector2(640.0, 360.0), Vector2.ZERO, false, false, [])
			if lighting_pipe.ambient_mod != null:
				lighting_pipe.ambient_mod.color = Color.WHITE
		select_showcase_t = maxf(0.0, select_showcase_t - delta)
		select_intro_t = minf(1.0, select_intro_t + delta * 4.2)
		for hi: int in range(select_step_prog.size()):
			var tgt_p: float = 1.0 if hi == select_hero_idx else 0.0
			select_step_prog[hi] = lerpf(select_step_prog[hi], tgt_p, 1.0 - exp(-11.0 * delta))
		var r_targets: Array[float] = _get_hero_radar_targets(GameState.HERO_ORDER[select_hero_idx])
		for ri: int in range(mini(select_radar_vals.size(), r_targets.size())):
			select_radar_vals[ri] = lerpf(select_radar_vals[ri], r_targets[ri], 1.0 - exp(-10.0 * delta))
		var mp_hs: Vector2 = get_global_mouse_position()
		select_hovered_idx = -1
		for hi2: int in range(GameState.HERO_ORDER.size()):
			if _get_roster_card_rect(hi2, select_step_prog[hi2]).has_point(mp_hs):
				select_hovered_idx = hi2
				break
		select_confirm_hovered = Rect2(808.0, 474.0, 408.0, 54.0).has_point(mp_hs)
		select_back_hovered = Rect2(24.0, 15.0, 128.0, 34.0).has_point(mp_hs)
		select_replay_hovered = Rect2(648.0, 90.0, 110.0, 24.0).has_point(mp_hs) or Rect2(388.0, 82.0, 378.0, 232.0).has_point(mp_hs)
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if (select_hovered_idx >= 0 or select_confirm_hovered or select_back_hovered or select_replay_hovered) else Input.CURSOR_ARROW)
		queue_redraw()
		return

	if toast_timer > 0.0:
		toast_timer -= delta
		if toast_label != null:
			toast_label.position.y = 76.0 if (boss_bar_bg != null and boss_bar_bg.visible) else 20.0
		if toast_timer <= 0.0:
			toast_label.visible = false
	if area_banner_timer > 0.0:
		area_banner_timer = maxf(0.0, area_banner_timer - delta)
	AchievementI18nMod.update_toast(delta)
	if stance_flash_t > 0.0:
		stance_flash_t = maxf(0.0, stance_flash_t - delta * 2.8)
	if blood_timer > 0.0:
		blood_timer = maxf(0.0, blood_timer - delta)
		if blood_type == "lord":
			blood_heal_tick += delta
			if blood_heal_tick >= 1.5:
				blood_heal_tick = 0.0
				GameState.heal_hp(4.0)
		if blood_timer <= 0.0:
			blood_type = ""
			blood_quality = 0
	if brutal_flash_timer > 0.0:
		brutal_flash_timer = maxf(0.0, brutal_flash_timer - delta)
	if phantom_timer > 0.0:
		var was_ignited: bool = phantom_timer > 0.0
		phantom_timer = maxf(0.0, phantom_timer - delta)
		var hid_ph: String = _get_hero_id()
		# 대마법사 리아 각성 고유 효과: Q 비기 쿨타임 2배 가속!
		if hid_ph == "mage" and q_timer > 0.0:
			q_timer = maxf(0.0, q_timer - delta)
		# 전투 성직자 세라 각성 고유 효과: 1.4초마다 천벌 성광 낙뢰 + 지속 치유!
		if hid_ph == "cleric" and mode == Mode.DUNGEON:
			ember_smite_cd -= delta
			if ember_smite_cd <= 0.0:
				ember_smite_cd = 1.40
				GameState.heal_hp(5.0)
				if not enemies.is_empty():
					var sm_i: int = 0
					var sm_d: float = 9999.0
					for si_c: int in range(enemies.size()):
						var d_sc: float = (enemies[si_c]["pos"] as Vector2).distance_to(player_pos)
						if d_sc < sm_d:
							sm_d = d_sc
							sm_i = si_c
					var sm_p: Vector2 = enemies[sm_i]["pos"] as Vector2
					_spawn_light_pillar(sm_p, 64.0, Color(1.0, 0.94, 0.52), 0.36)
					_spawn_slash_ring(sm_p, 88.0, 0.0, true, Color(1.0, 0.92, 0.44), 0.24)
					_hit_enemy(sm_i, GameState.atk * 1.45, true, false)
		phantom_ghost_cd -= delta
		if phantom_ghost_cd <= 0.0 and player_vel.length() > 30.0:
			phantom_ghost_cd = 0.085
			var vis_ph: Dictionary = HERO_VISUALS.get(hid_ph, HERO_VISUALS["paladin"]) as Dictionary
			var sc_ph: Vector2 = vis_ph["scale"] as Vector2
			dash_ghosts.append({
				"pos": player_pos, "tex": _get_player_draw_texture(hid_ph),
				"size": Vector2(64.0 * sc_ph.x, 64.0 * sc_ph.y), "facing": visual_facing,
				"rot": run_lean, "scale": hero_squash, "col": Color(1.0, 0.52, 0.18),
				"life": 0.24, "max_life": 0.24
			})
		if was_ignited and phantom_timer <= 0.0:
			_trigger_ember_supernova()
	if shrine_buff_timer > 0.0:
		shrine_buff_timer = maxf(0.0, shrine_buff_timer - delta)
		if shrine_buff_type == "shield":
			shrine_heal_tick += delta
			if shrine_heal_tick >= 1.2:
				shrine_heal_tick = 0.0
				GameState.heal_hp(5.0)
		if shrine_buff_timer <= 0.0:
			shrine_buff_type = ""

	# 4번 「최후의 봉인 처형」 3연격 피니셔 시네마틱 시퀀스 재생!
	if finisher_seq_t > 0.0:
		_update_finisher_sequence(delta)
		_update_fx(delta)
		_apply_camera_position(delta)
		_update_hud(delta)
		queue_redraw()
		return

	# 그랑블루 × 메타포 [G] 링크 버스트 대각선 시네마틱 컷인 재생 중 0.58초 드라마틱 정지!
	if link_cutin_t > 0.0:
		link_cutin_t = maxf(0.0, link_cutin_t - delta)
		_apply_camera_position(delta)
		_update_hud(delta)
		queue_redraw()
		return

	# 보스 조우 스타일리쉬 사선 대치 컷인 재생 중에는 전투 일시정지 (Space/클릭 즉시 스킵)
	if boss_intro_timer > 0.0:
		boss_intro_timer = maxf(0.0, boss_intro_timer - delta)
		_apply_camera_position(delta)
		_update_hud(delta)
		queue_redraw()
		return

	# 현대식 시네마틱 스토리 대화 진행 중 (적 공격만 정지, 배경 연출은 부드럽게 유지!)
	if not story_queue.is_empty():
		story_beat_t += delta
		_apply_camera_position(delta)
		_update_hud(delta)
		queue_redraw()
		return

	# 0.05초 히트스톱 상한 보호 (최대 0.14초) -> 어떤 연쇄 타격에도 멈춤 현상 원천 차단!
	hitstop_timer = minf(hitstop_timer, 0.14)
	slowmo_timer = minf(slowmo_timer, 0.45)
	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - delta)
		_apply_camera_position(delta)
		queue_redraw()
		return

	var dt: float = delta * (0.35 if slowmo_timer > 0.0 else 1.0)
	if slowmo_timer > 0.0:
		slowmo_timer = maxf(0.0, slowmo_timer - delta)
	if shake_power > 0.0:
		shake_power *= exp(-10.5 * delta)
		if shake_power < 0.15:
			shake_power = 0.0

	if active_menu == "":
		clash_cooldown = maxf(0.0, clash_cooldown - dt)
		if not clash_state.is_empty():
			_update_clash(dt)
			_apply_camera_position(dt)
		else:
			if hit_combo_timer > 0.0:
				hit_combo_timer = maxf(0.0, hit_combo_timer - dt)
				if hit_combo_timer <= 0.0:
					hit_combo_count = 0
					hit_combo_damage = 0.0
			hit_combo_pop = maxf(0.0, hit_combo_pop - dt * 5.5)
			for rp_u: Dictionary in room_props:
				rp_u["flash"] = maxf(0.0, float(rp_u.get("flash", 0.0)) - dt * 6.0)
			_update_player(dt)
			_update_link_burst(dt)
			if mode == Mode.TAVERN:
				_update_tavern(dt)
				_update_tavern_practice_projectiles(dt)
				_update_skill_constructs(dt)
			else:
				_update_dungeon(dt)
				_update_skill_constructs(dt)

	_update_fx(dt)
	_update_hud(dt)
	_update_floor_sign_hint()
	queue_redraw()

func _impulse_squash(target: Vector2) -> void:
	hero_squash = target
	hero_squash_vel = Vector2.ZERO

func _update_squash_spring(dt: float) -> void:
	var force: Vector2 = (Vector2.ONE - hero_squash) * SQUASH_SPRING_K
	hero_squash_vel += force * dt
	hero_squash_vel *= exp(-SQUASH_SPRING_DAMP * dt)
	hero_squash += hero_squash_vel * dt
	hero_squash.x = clampf(hero_squash.x, 0.62, 1.48)
	hero_squash.y = clampf(hero_squash.y, 0.62, 1.48)

func _spawn_dust_burst(origin: Vector2, count: int, dir_bias: Vector2, spread: float, col: Color) -> void:
	if dust_particles.size() >= 84:
		return
	var cap_c: int = mini(count, 84 - dust_particles.size())
	for i: int in range(cap_c):
		var angle_offset: float = randf_range(-spread, spread)
		var base_dir: Vector2 = dir_bias.normalized() if dir_bias.length() > 0.01 else Vector2(randf_range(-1.0, 1.0), randf_range(-0.6, 0.6)).normalized()
		var vel: Vector2 = base_dir.rotated(angle_offset) * randf_range(38.0, 115.0) + Vector2(0.0, randf_range(-28.0, -8.0))
		var max_life: float = randf_range(0.22, 0.42)
		dust_particles.append({
			"pos": origin + Vector2(randf_range(-6.0, 6.0), randf_range(-3.0, 3.0)),
			"vel": vel,
			"r": randf_range(3.2, 6.8),
			"col": col,
			"life": max_life,
			"max_life": max_life
		})

func _spawn_dash_ghost() -> void:
	var hid: String = _get_hero_id()
	var vis: Dictionary = HERO_VISUALS.get(hid, HERO_VISUALS["paladin"]) as Dictionary
	var sc: Vector2 = vis["scale"] as Vector2
	var w_sz: Vector2 = Vector2(64.0 * sc.x, 64.0 * sc.y)
	var tex: Texture2D = _get_player_draw_texture(hid)
	var dash_col: Color = (vis.get("dash_col", Color(0.45, 0.90, 1.0)) as Color).lerp(Color(0.28, 0.98, 1.0), 0.65)
	dash_ghosts.append({
		"pos": player_pos + Vector2(0.0, -roll_lift),
		"tex": tex,
		"size": w_sz,
		"facing": visual_facing,
		"rot": roll_angle,
		"scale": hero_squash,
		"col": dash_col,
		"life": 0.28,
		"max_life": 0.28
	})
	_spawn_dust_burst(player_pos, 2, -roll_dir, 0.4, Color(0.32, 0.96, 1.0, 0.62))

func _update_player(dt: float) -> void:
	parry_window = maxf(0.0, parry_window - dt)
	guard_hit_flash = maxf(0.0, guard_hit_flash - dt * 4.5)
	guard_break_timer = maxf(0.0, guard_break_timer - dt)
	aim_lock_timer = maxf(0.0, aim_lock_timer - dt)
	if is_guarding and (not (SettingsManagerMod.is_action_pressed("guard_c") or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or SettingsManagerMod.is_gamepad_guard_held()) or roll_timer > 0.0 or guard_break_timer > 0.0):
		is_guarding = false
		parry_window = 0.0

	if torin_undying_t > 0.0:
		torin_undying_t = maxf(0.0, torin_undying_t - dt)
	var stamina_regen: float = (18.0 if is_guarding else 44.0) * (1.35 if active_rituals.has("wind_step") else 1.0) * (2.6 if shrine_buff_type == "haste" else 1.0)
	stamina = minf(max_stamina, stamina + stamina_regen * dt)
	roll_cd = maxf(0.0, roll_cd - dt)
	atk_timer = maxf(0.0, atk_timer - dt)
	q_timer = maxf(0.0, q_timer - dt)
	swing_anim = maxf(0.0, swing_anim - dt * 5.2)
	just_dodge_buff = maxf(0.0, just_dodge_buff - dt)
	pursuit_strike_timer = maxf(0.0, pursuit_strike_timer - dt)
	if boss_sample_mode and mode == Mode.DUNGEON and active_menu == "" and not enemies.is_empty():
		boss_sample_timer += dt
	hurt_invuln = maxf(0.0, hurt_invuln - dt)
	druid_morph_t = maxf(0.0, druid_morph_t - dt)
	skill_chain_t = maxf(0.0, skill_chain_t - dt)
	mage_fusion_window = maxf(0.0, mage_fusion_window - dt)
	earth_wall_t = maxf(0.0, earth_wall_t - dt)
	if is_guarding and _get_hero_id() == "mage" and mode == Mode.DUNGEON:
		earth_wall_t = maxf(earth_wall_t, 0.25)
		var ew_c_p: Vector2 = player_pos + aim_dir * 38.0
		for epi_w: int in range(enemy_projs.size() - 1, -1, -1):
			var ep_w: Vector2 = enemy_projs[epi_w]["pos"] as Vector2
			if ep_w.distance_to(ew_c_p) < 42.0:
				_spawn_dust_burst(ep_w, 4, aim_dir, 0.75, Color(0.86, 0.72, 0.44, 0.85))
				_spawn_star_flare(ep_w, Color(1.0, 0.86, 0.42), 20.0, 0.14)
				_play_sfx("parry")
				enemy_projs.remove_at(epi_w)
	for nci: int in range(necro_corpses.size() - 1, -1, -1):
		necro_corpses[nci]["life"] = float(necro_corpses[nci]["life"]) - dt
		if float(necro_corpses[nci]["life"]) <= 0.0:
			necro_corpses.remove_at(nci)
	if necro_wraiths_t > 0.0:
		necro_wraiths_t = maxf(0.0, necro_wraiths_t - dt)
		necro_wraith_cd -= dt
		if necro_wraith_cd <= 0.0 and mode == Mode.DUNGEON and not enemies.is_empty():
			necro_wraith_cd = 0.72
			var nw_best: int = -1
			var nw_bd: float = 420.0
			for nwi: int in range(enemies.size()):
				var ndist: float = (enemies[nwi]["pos"] as Vector2).distance_to(player_pos)
				if ndist < nw_bd:
					nw_bd = ndist
					nw_best = nwi
			if nw_best >= 0:
				var ntgt: Vector2 = enemies[nw_best]["pos"] as Vector2
				for wi_o: int in range(2):
					var wa_o: float = anim_clock * 4.2 + float(wi_o) * PI
					var wp_o: Vector2 = player_pos + Vector2(cos(wa_o) * 34.0, sin(wa_o) * 20.0 - 8.0)
					var wd_o: Vector2 = (ntgt - wp_o).normalized()
					projectiles.append({
						"pos": wp_o, "vel": wd_o * 560.0, "dmg": maxf(10.0, GameState.atk * 0.46),
						"crit": false, "col": Color(0.76, 0.42, 1.0), "r": 7.0, "life": 1.15, "elem": "dark"
					})
	if combo_reset_timer > 0.0:
		combo_reset_timer -= dt
		if combo_reset_timer <= 0.0:
			combo_step = 0

	# 0.12초 입력 버퍼 타이머 감소 및 우선 소비 (대시 > Q 비기 > 기본 공격)
	buf_attack = maxf(0.0, buf_attack - dt)
	buf_dash = maxf(0.0, buf_dash - dt)
	buf_skill = maxf(0.0, buf_skill - dt)

	# Q 홀드 조준 타이머
	if q_aiming:
		q_hold_time += dt
		if not Input.is_physical_key_pressed(KEY_Q):
			q_aiming = false
			q_hold_time = 0.0
			buf_skill = INPUT_BUFFER_TIME

	if aegis_shield_t > 0.0:
		aegis_shield_t = maxf(0.0, aegis_shield_t - dt)
	dnd_ring.update(dt)
	dnd_mouse.update(dt, enemies.size())
	dnd_sig.update(dt, enemies, _on_guild_striker_fire)
	if dnd_ring.is_open:
		dt *= 0.22

	var move: Vector2 = Vector2.ZERO
	if SettingsManagerMod.is_action_pressed("move_up"):
		move.y -= 1.0
	if SettingsManagerMod.is_action_pressed("move_down"):
		move.y += 1.0
	if SettingsManagerMod.is_action_pressed("move_left"):
		move.x -= 1.0
	if SettingsManagerMod.is_action_pressed("move_right"):
		move.x += 1.0
	var pad_mv: Vector2 = SettingsManagerMod.get_gamepad_move_vector()
	if pad_mv.length() > 0.05:
		move = pad_mv
	var move_dir: Vector2 = move.normalized() if move.length() > 0.01 else Vector2.ZERO
	dnd_action.stop_dash_run_if_needed(move.x)

	# D&D 2 키보드 중심 조준: 방향키 이동/시선 방향이 기본! (마우스를 직접 움직이거나 패드 우스틱을 쓸 때만 보조 조준)
	var pad_aim: Vector2 = SettingsManagerMod.get_gamepad_aim_vector()
	if pad_aim.length() > 0.1:
		aim_dir = pad_aim
	elif move_dir.length() > 0.15:
		aim_dir = move_dir
	elif dnd_mouse.is_mouse_aim_fresh(anim_clock):
		var mpos_a: Vector2 = get_global_mouse_position()
		if mpos_a.distance_to(player_pos) > 12.0:
			aim_dir = (mpos_a - player_pos).normalized()
	else:
		aim_dir = Vector2(facing_sign, 0.0)

	# D&D 2 Z축 점프 · 급강하 찍기 · 슬라이딩 물리 갱신!
	var dnd_phys: Dictionary = dnd_action.update_player_physics(dt)
	if bool(dnd_phys.get("plunge_impact", false)):
		_execute_dnd_plunge_impact()
	elif bool(dnd_phys.get("landed", false)):
		_play_sfx("footstep")
		_spawn_dust_burst(player_pos + Vector2(0.0, 14.0), 6, Vector2.UP, 0.85, Color(0.84, 0.78, 0.68, 0.78))
		_impulse_squash(Vector2(1.16, 0.86))
	var slide_v: Vector2 = dnd_phys.get("slide_vel", Vector2.ZERO) as Vector2
	if slide_v.length() > 10.0:
		player_pos = _clamp_to_playable_arena(player_pos + slide_v * dt)
		# 슬라이딩 중 접촉한 적 발걸기 넘어뜨림 (D&D 2 시그니처 — 역순 안전 순회 + uid 추적!)
		if mode == Mode.DUNGEON:
			for si_sl: int in range(enemies.size() - 1, -1, -1):
				if si_sl >= enemies.size():
					continue
				var uid_sl: int = int(enemies[si_sl].get("uid", si_sl))
				if dnd_action.slide_hit_ids.has(uid_sl):
					continue
				var ep_sl: Vector2 = enemies[si_sl]["pos"] as Vector2
				if ep_sl.distance_to(player_pos) <= 44.0 + float(enemies[si_sl]["r"]):
					dnd_action.slide_hit_ids[uid_sl] = true
					DndActionSystemMod.launch_enemy(enemies[si_sl], 260.0, 1.15)
					_hit_enemy(si_sl, GameState.atk * 0.72, false, false)
					_spawn_dust_burst(ep_sl, 7, slide_v.normalized(), 1.1, Color(0.92, 0.84, 0.68, 0.86))

	# 적 공중 띄우기(Air Juggle) 및 넉다운 물리 갱신!
	if mode == Mode.DUNGEON:
		for en_z: Dictionary in enemies:
			if DndActionSystemMod.update_enemy_vertical(en_z, dt):
				_spawn_dust_burst(en_z["pos"] as Vector2, 5, Vector2.UP, 0.8, Color(0.80, 0.74, 0.66, 0.75))

	# 자연스러운 상하좌우 시선 방향 (상하 이동 시 좌우 깜빡임 방지 히스테리시스 적용!)
	if roll_timer <= 0.0 and not dnd_action.is_sliding():
		if absf(move_dir.x) > 0.18:
			facing_sign = 1.0 if move_dir.x > 0.0 else -1.0
		elif (is_guarding or swing_anim > 0.0 or aim_lock_timer > 0.0) and absf(aim_dir.x) > 0.16:
			facing_sign = 1.0 if aim_dir.x >= 0.0 else -1.0

	# 입력 버퍼 소비
	if buf_dash > 0.0 and roll_cd <= 0.0 and roll_timer <= 0.0 and stamina >= 25.0:
		buf_dash = 0.0
		is_guarding = false
		parry_window = 0.0
		_try_roll(move_dir)
	elif buf_skill > 0.0 and q_timer <= 0.0 and roll_timer <= 0.04:
		buf_skill = 0.0
		is_guarding = false
		aim_lock_timer = 0.42
		_cast_q_skill()
	elif buf_attack > 0.0 and atk_timer <= 0.0 and roll_timer <= 0.05:
		buf_attack = 0.0
		is_guarding = false
		aim_lock_timer = 0.36
		_try_attack()

	var stance_spd_m: float = 1.0
	var blood_spd_m: float = 1.0
	var ignite_spd_m: float = (1.35 if _get_hero_id() == "druid" else 1.25) if phantom_timer > 0.0 else 1.0
	var non_combat_sprint: float = 1.22 if (mode == Mode.TAVERN or enemies.is_empty()) else 1.0
	var scholar_spd_m: float = 1.12 if scholar_buff_id == "wyrm_stride" else 1.0
	var dash_run_m: float = 1.44 if dnd_action.is_dash_running else 1.0
	var spd: float = maxf(185.0, GameState.spd) * stance_spd_m * blood_spd_m * (1.15 if active_rituals.has("wind_step") else 1.0) * (1.32 if shrine_buff_type == "haste" else 1.0) * ignite_spd_m * non_combat_sprint * scholar_spd_m * dash_run_m
	# 추종 불씨 정령 '루멘' (포켓몬 레조넌스 동행 파트너 감성 -> 선술집·던전 전역에서 영웅 뒤를 부드럽게 비행 추종!)
	var comp_tgt: Vector2 = player_pos + Vector2(-facing_sign * 36.0, -22.0 + sin(anim_clock * 3.4) * 8.0)
	if companion_pos.distance_to(player_pos) > 260.0:
		companion_pos = comp_tgt
	else:
		companion_pos = companion_pos.lerp(comp_tgt, clampf(dt * 4.8, 0.0, 1.0))
	# 폐허 은폐 수풀/안개 구역 은신 판정 (포켓몬 라이벌즈 은신 수풀 차용!)
	player_in_stealth = false
	if mode == Mode.DUNGEON:
		for sp_p: Dictionary in room_stealth_patches:
			if (sp_p["pos"] as Vector2).distance_to(player_pos) <= float(sp_p["r"]):
				player_in_stealth = true
				break
	if roll_timer > 0.0 and player_doom_t > 0.0:
		player_doom_t = 0.0
		_play_sfx("fairy")
		dmg_texts.append({"pos": player_pos + Vector2(-28.0, -44.0), "txt": "파멸 해제!", "col": Color(0.55, 0.98, 1.0), "life": 0.90})
	# 인왕 3 질풍 태세: 고속 이동 시 날렵한 시안-보라 잔상 트레일!
	if combat_stance == 1 and player_vel.length() > 195.0 and roll_timer <= 0.0:
		swift_ghost_cd -= dt
		if swift_ghost_cd <= 0.0:
			swift_ghost_cd = 0.13
			var hid_sw: String = _get_hero_id()
			var vis_sw: Dictionary = HERO_VISUALS.get(hid_sw, HERO_VISUALS["paladin"]) as Dictionary
			var sc_sw: Vector2 = vis_sw["scale"] as Vector2
			dash_ghosts.append({
				"pos": player_pos, "tex": _get_player_draw_texture(hid_sw),
				"size": Vector2(64.0 * sc_sw.x, 64.0 * sc_sw.y), "facing": visual_facing,
				"rot": run_lean, "scale": hero_squash, "col": Color(0.38, 0.92, 1.0),
				"life": 0.18, "max_life": 0.18
			})
	# 빙결 지형 위 아군 스케이팅 가속 (+35%) / 적 빙판·용암 위 감속 (-32%)
	for fz_p: Dictionary in floor_zones:
		if str(fz_p["kind"]) == "ice" and (fz_p["pos"] as Vector2).distance_to(player_pos) <= float(fz_p["r"]):
			spd *= 1.35
			break
	for ez_p: Dictionary in enemy_zones:
		if str(ez_p["kind"]) == "boss_ice" and (ez_p["pos"] as Vector2).distance_to(player_pos) <= float(ez_p["r"]):
			spd *= 0.68
			break
	if is_guarding:
		spd *= 0.48
	elif guard_break_timer > 0.0:
		spd *= 0.38
	if swing_anim > 0.0:
		# 공격 스윙 중 발을 디디며 체중을 싣는 묵직한 공격 커밋 감속!
		spd *= 0.38
	elif mode == Mode.DUNGEON and not enemies.is_empty():
		# 전투 중 묵직한 다크판타지 보행 페이싱 (가벼운 탄막 슈팅식 활주 방지)
		spd *= 0.90
	if mode == Mode.DUNGEON and str(STAGE_INFO[current_stage_idx]["env"]) == "cold":
		if _get_res("cold") < 100:
			spd *= 0.72

	var foot_pos: Vector2 = player_pos + Vector2(0.0, 20.0)
	var dust_col: Color = Color(0.82, 0.76, 0.65, 0.68) if mode == Mode.TAVERN else Color(0.75, 0.72, 0.78, 0.62)

	if roll_timer > 0.0:
		was_rolling = true
		roll_timer = maxf(0.0, roll_timer - dt)
		var progress: float = clampf(1.0 - (roll_timer / DASH_DURATION), 0.0, 1.0)
		var dash_speed: float = lerpf(DASH_PEAK_SPEED, DASH_END_SPEED, pow(progress, 1.8))
		player_vel = roll_dir * dash_speed

		# 실제 360도 앞구르기/측방 구르기 회전 + 포물선 도약
		var spin_p: float = 1.0 - pow(1.0 - progress, 1.75)
		roll_angle = spin_p * TAU * roll_rot_dir
		roll_lift = sin(progress * PI) * 15.0

		# 대시 중 3~4장 잔상 스폰 (구르는 회전각 포함)
		dash_ghost_timer -= dt
		if dash_ghosts_left > 0 and dash_ghost_timer <= 0.0:
			dash_ghost_timer = DASH_GHOST_INTERVAL
			dash_ghosts_left -= 1
			_spawn_dash_ghost()

		if roll_timer <= 0.0:
			# 구르기 착지 중량감 쿵! + 착지 먼지 구름 + 발걸음 충격음
			roll_angle = 0.0
			roll_lift = 0.0
			if combat_stance == 1:
				player_vel = roll_dir * 260.0
			_impulse_squash(Vector2(1.12, 0.88))
			_play_sfx("land_thump")
			shake_power = maxf(shake_power, 2.4)
			_spawn_dust_burst(foot_pos, 7, -roll_dir, 0.95, dust_col)
			if mode == Mode.DUNGEON and (GameState.has_arcana("leap_wind") or just_dodge_buff > 1.8):
				_spawn_slash_ring(player_pos, 112.0, 0.0, true, Color(0.45, 0.96, 0.72), 0.28)
				_spawn_fx(player_pos, Color(0.55, 0.98, 0.78), 115.0)
				_play_sfx("forge_hit")
				shake_power = maxf(shake_power, 4.2)
				for li: int in range(enemies.size() - 1, -1, -1):
					var len_e: Dictionary = enemies[li]
					var lpos: Vector2 = len_e["pos"] as Vector2
					if lpos.distance_to(player_pos) <= 118.0 + float(len_e["r"]):
						len_e["windup"] = 0.0
						if not bool(len_e["is_boss"]):
							len_e["vel"] = (len_e.get("vel", Vector2.ZERO) as Vector2) + (lpos - player_pos).normalized() * 290.0
						_hit_enemy(li, GameState.atk * 0.95, false)
			was_rolling = false
	else:
		was_rolling = false
		roll_angle = 0.0
		roll_lift = 0.0
		if move_dir.length() > 0.01:
			var target_vel: Vector2 = move_dir * spd
			var reversing: bool = player_vel.length() > 80.0 and player_vel.normalized().dot(move_dir) < -0.25
			var accel: float = MOVE_ACCEL * (TURN_BOOST if reversing else 1.0)
			var weight: float = 1.0 - exp(-accel * dt)
			player_vel = player_vel.lerp(target_vel, weight)

			if reversing:
				_spawn_dust_burst(foot_pos, 3, -move_dir, 0.7, dust_col)
				_impulse_squash(Vector2(0.88, 1.14))

			walk_phase += dt * (6.2 + (player_vel.length() / 200.0) * 5.2)
			var step_num: int = int(floor(walk_phase / PI))
			if step_num != prev_walk_step:
				prev_walk_step = step_num
				hero_squash_vel += Vector2(0.55, -0.55)
				if mode == Mode.DUNGEON:
					_play_sfx("footstep")
			dust_timer -= dt
			if dust_timer <= 0.0:
				dust_timer = 0.15
				_spawn_dust_burst(foot_pos, 2, -move_dir, 0.50, dust_col)
		else:
			var decel_weight: float = 1.0 - exp(-MOVE_DECEL * dt)
			player_vel = player_vel.lerp(Vector2.ZERO, decel_weight)
			if player_vel.length() > 14.0:
				walk_phase += dt * (player_vel.length() / 55.0)
			elif player_vel.length() < 6.0:
				player_vel = Vector2.ZERO
				walk_phase = 0.0
				prev_walk_step = 0

	# 종이짝 찌그러짐 없는 깔끔한 좌우 전환 + 상하좌우 자연스러운 보폭 기울기 & 등비 원근감!
	if facing_sign != prev_facing_sign:
		prev_facing_sign = facing_sign
		if roll_timer <= 0.0:
			_impulse_squash(Vector2(0.91, 1.06))
	visual_facing = 1.0 if facing_sign >= 0.0 else -1.0
	var spd_ratio: float = clampf(player_vel.length() / 240.0, 0.0, 1.0)
	var target_lean: float = 0.0
	if roll_timer <= 0.0 and spd_ratio > 0.06:
		if absf(player_vel.x) >= absf(player_vel.y) * 0.45:
			target_lean = clampf(player_vel.x / 260.0, -1.0, 1.0) * 0.11
		else:
			target_lean = visual_facing * spd_ratio * 0.045
	run_lean = lerpf(run_lean, target_lean, 1.0 - exp(-13.0 * dt))
	var target_pitch: Vector2 = Vector2.ONE
	if roll_timer <= 0.0 and player_vel.length() > 20.0:
		var vy_n: float = clampf(player_vel.y / 240.0, -1.0, 1.0)
		var depth_sc: float = 1.0 + vy_n * 0.030
		target_pitch = Vector2(depth_sc, depth_sc)
	run_pitch_scale = run_pitch_scale.lerp(target_pitch, 1.0 - exp(-10.0 * dt))

	# 피격 경직·넉백·화면 비네트 자연 감쇠
	hurt_recoil_t = maxf(0.0, hurt_recoil_t - dt)
	hurt_flash_white_t = maxf(0.0, hurt_flash_white_t - dt)
	player_hurt_vignette = maxf(0.0, player_hurt_vignette - dt * 2.1)
	last_hurt_pop_t = maxf(0.0, last_hurt_pop_t - dt)
	if hurt_knockback_vel.length() > 4.0:
		hurt_knockback_vel = hurt_knockback_vel.lerp(Vector2.ZERO, 1.0 - exp(-14.0 * dt))
	else:
		hurt_knockback_vel = Vector2.ZERO

	# 근접 공격 시 짧은 전진 관성(HLD 슬래시 런지)
	if attack_lunge_vel.length() > 4.0:
		attack_lunge_vel = attack_lunge_vel.lerp(Vector2.ZERO, 1.0 - exp(-22.0 * dt))
	else:
		attack_lunge_vel = Vector2.ZERO

	player_pos += (player_vel + attack_lunge_vel + hurt_knockback_vel) * dt
	if mode == Mode.TAVERN:
		# 2.5D 모험가 길드 선술집 바닥 보행 영역 (벽면·카운터·벽난로 위 통과 차단!)
		player_pos.x = clampf(player_pos.x, 78.0, 1185.0)
		player_pos.y = clampf(player_pos.y, 496.0, 668.0)
	else:
		player_pos = _clamp_to_playable_arena(player_pos, PLAYER_R, true)
		for pl: Dictionary in room_pillars:
			var pl_pos: Vector2 = pl["pos"] as Vector2
			var min_d: float = float(pl["r"]) + PLAYER_R
			var diff_p: Vector2 = player_pos - pl_pos
			if diff_p.length() < min_d and diff_p.length() > 0.01:
				player_pos = pl_pos + diff_p.normalized() * min_d
		player_pos = _clamp_to_playable_arena(player_pos, PLAYER_R, true)

	_update_squash_spring(dt)
	_update_hero_cape(dt)
	_apply_camera_position(dt)

func _update_hero_cape(dt: float) -> void:
	# 7마디 동적 물리 망토/스카프 시뮬레이션 (데드셀 · 하데스 · HLD 스타일 스타일리쉬 움직임!)
	var anchor: Vector2 = player_pos + Vector2(-facing_sign * 7.0, -4.0 - (roll_lift if roll_timer > 0.0 else 0.0))
	if hero_cape_pts.size() != 7 or hero_cape_pts[0].distance_to(anchor) > 140.0:
		hero_cape_pts.clear()
		for ci_k: int in range(7):
			hero_cape_pts.append(anchor + Vector2(-facing_sign * float(ci_k) * 5.0, float(ci_k) * 2.2))
		return
	hero_cape_pts[0] = anchor
	var seg_len: float = 6.2 if (roll_timer > 0.0 or combat_stance == 1) else 5.2
	var wind_x: float = -facing_sign * (22.0 + player_vel.length() * 0.14)
	for ci_s: int in range(1, hero_cape_pts.size()):
		var prev_p: Vector2 = hero_cape_pts[ci_s - 1]
		var cur_p: Vector2 = hero_cape_pts[ci_s]
		var flutter_y: float = sin(anim_clock * 9.5 + float(ci_s) * 0.85) * (16.0 + player_vel.length() * 0.06)
		cur_p += Vector2(wind_x, 26.0 + flutter_y) * dt
		var diff_c: Vector2 = cur_p - prev_p
		var dist_c: float = diff_c.length()
		if dist_c > seg_len and dist_c > 0.001:
			cur_p = prev_p + (diff_c / dist_c) * seg_len
		hero_cape_pts[ci_s] = cur_p

func _has_active_boss() -> bool:
	for en: Dictionary in enemies:
		if bool(en.get("is_boss", false)):
			return true
	return false

func _compute_dungeon_cam_target(focus_pos: Vector2, zoom_val: float) -> Vector2:
	var vp: Vector2 = Vector2(1280.0, 720.0)
	var half_view: Vector2 = (vp * 0.5) / maxf(0.5, zoom_val)
	# 미세 카메라 회전(±1.25°) 시에도 맵 바깥 검은 여백·워터마크가 절대 보이지 않도록 안쪽 안전 클램프!
	var rot_margin_x: float = half_view.y * absf(sin(cam_cur_rot)) + 16.0
	var rot_margin_y: float = half_view.x * absf(sin(cam_cur_rot)) + 14.0
	var min_cx: float = half_view.x + rot_margin_x
	var max_cx: float = ROOM_W - half_view.x - rot_margin_x
	var min_cy: float = half_view.y + rot_margin_y
	var max_cy: float = ROOM_H - half_view.y - rot_margin_y
	var tx: float = ROOM_W * 0.5 if min_cx >= max_cx else clampf(focus_pos.x, min_cx, max_cx)
	var ty: float = ROOM_H * 0.5 if min_cy >= max_cy else clampf(focus_pos.y, min_cy, max_cy)
	return Vector2(tx, ty)

func _apply_camera_position(dt: float = 0.016) -> void:
	var shake: Vector2 = Vector2.ZERO
	var sh_mult: float = SettingsManagerMod.shake_scale if shake_enabled else 0.0
	if sh_mult > 0.01 and shake_power > 0.01:
		var sp_eff: float = shake_power * sh_mult
		shake = Vector2(randf_range(-sp_eff, sp_eff), randf_range(-sp_eff, sp_eff))
	if mode == Mode.TAVERN:
		cam_cur_zoom = lerpf(cam_cur_zoom, 1.0, 1.0 - exp(-8.0 * dt))
		cam_cur_rot = lerpf(cam_cur_rot, 0.0, 1.0 - exp(-10.0 * dt))
		cam.zoom = Vector2(cam_cur_zoom, cam_cur_zoom)
		cam.rotation = cam_cur_rot
		cam.position = Vector2(640.0, 360.0) + shake * 0.5
	elif mode == Mode.DUNGEON:
		cam.ignore_rotation = false
		var cur_room_cam: Dictionary = rooms[cur_room_idx] if (cur_room_idx >= 0 and cur_room_idx < rooms.size()) else {}
		var mpos: Vector2 = get_global_mouse_position()
		var plan: Dictionary = CameraDirectorMod.compute_dungeon_camera_plan(
			current_stage_idx, cur_room_cam, player_pos, player_vel, mpos, enemies,
			boss_intro_timer, boss_intro_max, cam_user_zoom_offset, anim_clock, ROOM_W, ROOM_H
		)
		var target_base_zoom: float = float(plan["zoom"])
		var target_rot_c: float = float(plan["rot"])
		var follow_spd_c: float = float(plan["follow_spd"])
		cam_zoom_punch *= exp(-8.5 * dt)
		cam_kick = cam_kick.lerp(Vector2.ZERO, 1.0 - exp(-10.5 * dt))
		cam_cur_zoom = lerpf(cam_cur_zoom, clampf(target_base_zoom + cam_zoom_punch, 0.80, 1.50), 1.0 - exp(-6.8 * dt))
		cam_cur_rot = lerpf(cam_cur_rot, target_rot_c, 1.0 - exp(-6.5 * dt))
		cam.zoom = Vector2(cam_cur_zoom, cam_cur_zoom)
		cam.rotation = cam_cur_rot

		var desired: Vector2 = _compute_dungeon_cam_target(plan["focus"] as Vector2, cam_cur_zoom)
		cam_target_pos = cam_target_pos.lerp(desired, 1.0 - exp(-follow_spd_c * dt))
		cam.position = cam_target_pos + shake + cam_kick
	else:
		cam_cur_rot = 0.0
		cam.rotation = 0.0

func _is_point_on_portal(pt: Vector2) -> bool:
	if pt.distance_to(portal_pos) <= 78.0:
		return true
	var portal_rect: Rect2 = Rect2(portal_pos + Vector2(-115.0, -76.0), Vector2(230.0, 136.0))
	return portal_rect.has_point(pt)

func _hit_training_dummy(dmg: float, is_crit: bool, is_heavy: bool = false) -> void:
	dummy_flash = 1.0
	dummy_shake = 1.0
	if dummy_dps_timer <= 0.0:
		dummy_dps_dmg = 0.0
	dummy_dps_dmg += dmg
	dummy_dps_timer = 3.2
	dummy_max_hit = maxi(dummy_max_hit, int(roundf(dmg)))
	if dummy_atk_cd <= 0.0 and dummy_windup <= 0.0:
		dummy_atk_cd = 1.65
	if mode == Mode.TAVERN and tavern_tut_step == 0:
		tavern_tut_hits += 1
		if tavern_tut_hits >= 3:
			tavern_tut_step = 1
			dummy_atk_cd = 0.55
			_play_sfx("fairy")
			_show_toast("입문 수련 1/3 완료 — 허수아비 반격(!)에 맞춰 [C] 가드·패링을 해보세요.", 4.2)
	_add_spirit(0.40 if (is_crit or is_heavy) else 0.22)
	_play_sfx("crit" if (is_crit or is_heavy) else "hit")
	var kb_d: Vector2 = (dummy_pos - player_pos).normalized() if dummy_pos.distance_to(player_pos) > 2.0 else Vector2.RIGHT
	_spawn_hit_sparks(dummy_pos, kb_d, 12 if is_heavy else (8 if is_crit else 5), Color(1.42, 1.18, 0.48))
	_spawn_star_flare(dummy_pos, Color(1.0, 0.88, 0.36), 30.0 if is_heavy else 18.0, 0.18)
	var d_sz: int = 26 if is_heavy else (22 if is_crit else 17)
	var d_col: Color = Color(1.0, 0.48, 0.24) if is_heavy else (Color(1.0, 0.88, 0.24) if is_crit else Color(0.98, 0.96, 0.92))
	dmg_texts.append({
		"pos": dummy_pos + Vector2(randf_range(-12.0, 12.0), -30.0),
		"vel": Vector2(randf_range(-34.0, 34.0), randf_range(-105.0, -76.0)),
		"txt": str(int(roundf(dmg))) + ("!" if (is_crit or is_heavy) else ""),
		"col": d_col, "size": d_sz, "life": 0.82, "max_life": 0.82
	})

func _update_tavern_practice_projectiles(dt: float) -> void:
	for i: int in range(projectiles.size() - 1, -1, -1):
		var pr: Dictionary = projectiles[i]
		pr["pos"] = (pr["pos"] as Vector2) + (pr["vel"] as Vector2) * dt
		pr["life"] = float(pr["life"]) - dt
		var p_pos: Vector2 = pr["pos"] as Vector2
		if p_pos.distance_to(dummy_pos) < 30.0 + float(pr["r"]):
			_hit_training_dummy(float(pr.get("dmg", 0.0)), bool(pr.get("crit", false)), bool(pr.get("omega", false)))
			projectiles.remove_at(i)
			continue
		if float(pr["life"]) <= 0.0 or p_pos.x < 40.0 or p_pos.x > 1240.0 or p_pos.y < 40.0 or p_pos.y > 680.0:
			projectiles.remove_at(i)

func _update_tavern(dt: float) -> void:
	dummy_flash = maxf(0.0, dummy_flash - dt * 6.0)
	dummy_shake = maxf(0.0, dummy_shake - dt * 5.0)
	if dummy_dps_timer > 0.0:
		dummy_dps_timer = maxf(0.0, dummy_dps_timer - dt)
		if dummy_dps_timer <= 0.0:
			dummy_dps_dmg = 0.0
	if dummy_atk_cd > 0.0:
		dummy_atk_cd = maxf(0.0, dummy_atk_cd - dt)
		if dummy_atk_cd <= 0.0 and player_pos.distance_to(dummy_pos) < 130.0:
			dummy_windup = 0.46
	elif dummy_windup > 0.0:
		dummy_windup = maxf(0.0, dummy_windup - dt)
		if dummy_windup <= 0.0:
			var d_to_p: Vector2 = (player_pos - dummy_pos).normalized()
			_spawn_slash_ring(dummy_pos + d_to_p * 18.0, 56.0, d_to_p.angle(), false, Color(1.0, 0.72, 0.28), 0.22)
			if player_pos.distance_to(dummy_pos) < 120.0:
				if is_guarding and parry_window > 0.0:
					_play_sfx("parry")
					_impulse_squash(Vector2(1.26, 0.78))
					_spawn_star_flare(player_pos + aim_dir * 20.0, Color(1.0, 0.92, 0.36), 46.0, 0.28)
					_spawn_hit_sparks(player_pos + aim_dir * 18.0, aim_dir, 14, Color(1.5, 1.35, 0.50))
					_trigger_impact_juice(0.70, Color(1.0, 0.94, 0.45), 0.18)
					_add_spirit(1.2)
					dmg_texts.append({"pos": player_pos + Vector2(-52.0, -38.0), "vel": Vector2(0.0, -75.0), "txt": "저스트 패링 성공!", "col": Color(1.0, 0.94, 0.42), "size": 22, "life": 1.0, "max_life": 1.0})
					if tavern_tut_step == 1:
						tavern_tut_step = 2
						_show_toast("입문 수련 2/3 완료! 이제 [I] 장비창을 열어 장비 장착을 확인해보세요! (보상: 100G + 희귀 반지)", 4.8)
				elif is_guarding:
					_play_sfx("guard_block")
					dmg_texts.append({"pos": player_pos + Vector2(-38.0, -34.0), "txt": "막기! (조금 늦게 누르면 패링)", "col": Color(0.55, 0.88, 1.0), "size": 14, "life": 0.95, "max_life": 0.95})
					if tavern_tut_step == 1:
						tavern_tut_step = 2
						_show_toast("입문 수련 2/3 완료! 이제 [I] 장비창을 열어 장비 장착을 확인해보세요! (보상: 100G + 희귀 반지)", 4.8)
				elif roll_timer > 0.0:
					_play_sfx("just_dodge")
					dmg_texts.append({"pos": player_pos + Vector2(-36.0, -34.0), "txt": "회피 성공!", "col": Color(0.50, 0.98, 0.72), "size": 18, "life": 0.90, "max_life": 0.90})
				else:
					_play_sfx("hit")
					dmg_texts.append({"pos": player_pos + Vector2(-46.0, -34.0), "txt": "패링 타이밍! ([C] 연습)", "col": Color(1.0, 0.65, 0.35), "size": 14, "life": 0.95, "max_life": 0.95})
			if player_pos.distance_to(dummy_pos) < 130.0:
				dummy_atk_cd = 2.4

	var mpos: Vector2 = get_global_mouse_position()
	portal_hovered = _is_point_on_portal(mpos) or player_pos.distance_to(portal_pos) < 86.0
	shadow_hovered = mpos.distance_to(shadow_pos) < 54.0 or player_pos.distance_to(shadow_pos) < 76.0

	hovered_tavern_hero = ""
	var any_clickable_hover: bool = portal_hovered or shadow_hovered or mpos.distance_to(merchant_pos) < 52.0 or mpos.distance_to(smith_pos) < 60.0 or mpos.distance_to(monument_pos) < 52.0
	for th: Dictionary in tavern_heroes:
		var hid: String = str(th["id"])
		var pos: Vector2 = th["pos"] as Vector2
		var home_p: Vector2 = th.get("home", pos) as Vector2
		var tgt_p: Vector2 = th.get("target", pos) as Vector2
		var m_hover: bool = pos.distance_to(mpos) < 52.0
		if m_hover:
			hovered_tavern_hero = hid
			any_clickable_hover = true
		var near: bool = pos.distance_to(player_pos) < 86.0 or m_hover or hid == preview_hero_id
		var r: float = float(th["ready"])
		th["ready"] = clampf(r + (dt * 4.5 if near else -dt * 3.0), 0.0, 1.0)
		th["showcase"] = maxf(0.0, float(th.get("showcase", 0.0)) - dt)
		th["quote_timer"] = maxf(0.0, float(th.get("quote_timer", 0.0)) - dt)

		# 살아 숨 쉬는 선술집 동료 영웅 자연스러운 가감속 순찰 & 부드러운 시선 전환!
		var show_t_h: float = float(th.get("showcase", 0.0))
		var cur_vel_h: Vector2 = th.get("vel", Vector2.ZERO) as Vector2
		if near or show_t_h > 0.0:
			cur_vel_h = cur_vel_h.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * dt))
			pos += cur_vel_h * dt
			th["pos"] = pos
			th["vel"] = cur_vel_h
			th["moving"] = cur_vel_h.length() > 8.0
			var look_x: float = (mpos.x if m_hover else player_pos.x) - pos.x
			if absf(look_x) > 8.0:
				th["facing"] = 1.0 if look_x >= 0.0 else -1.0
		else:
			var wt: float = float(th.get("wait_t", 1.0))
			if wt > 0.0:
				th["wait_t"] = wt - dt
				cur_vel_h = cur_vel_h.lerp(Vector2.ZERO, 1.0 - exp(-9.0 * dt))
				pos += cur_vel_h * dt
				th["pos"] = pos
				th["vel"] = cur_vel_h
				th["moving"] = cur_vel_h.length() > 8.0
				if float(th["wait_t"]) <= 0.0:
					var ang_w: float = randf_range(0.0, TAU)
					var rad_w: float = randf_range(28.0, 58.0)
					var next_t: Vector2 = home_p + Vector2(cos(ang_w) * rad_w, sin(ang_w) * (rad_w * 0.52))
					next_t.x = clampf(next_t.x, 170.0, 1020.0)
					next_t.y = clampf(next_t.y, 210.0, 575.0)
					th["target"] = next_t
			else:
				var to_w: Vector2 = tgt_p - pos
				if to_w.length() > 7.0:
					var desired_spd_h: float = minf(48.0, to_w.length() * 2.4)
					var desired_v_h: Vector2 = to_w.normalized() * desired_spd_h
					cur_vel_h = cur_vel_h.lerp(desired_v_h, 1.0 - exp(-7.5 * dt))
					pos += cur_vel_h * dt
					th["pos"] = pos
					th["vel"] = cur_vel_h
					th["moving"] = cur_vel_h.length() > 8.0
					th["walk_p"] = float(th.get("walk_p", 0.0)) + dt * (4.6 + cur_vel_h.length() * 0.065)
					if absf(cur_vel_h.x) > 10.0:
						th["facing"] = 1.0 if cur_vel_h.x >= 0.0 else -1.0
					var dcd_h: float = float(th.get("dust_cd", 0.0)) - dt
					if dcd_h <= 0.0 and cur_vel_h.length() > 26.0:
						dcd_h = 0.36
						_spawn_dust_burst(pos + Vector2(0.0, 22.0), 1, -cur_vel_h.normalized(), 0.32, Color(0.84, 0.78, 0.66, 0.38))
					th["dust_cd"] = dcd_h
				else:
					cur_vel_h = cur_vel_h.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * dt))
					th["vel"] = cur_vel_h
					th["moving"] = false
					th["wait_t"] = randf_range(1.8, 4.2)
		th["vis_facing"] = 1.0 if float(th.get("facing", 1.0)) >= 0.0 else -1.0

	# 귀염귀염 등불 기사 도란 선술집 자연스러운 아장아장 산책 AI!
	var d_near_t: bool = player_pos.distance_to(doran_tavern_pos) < 92.0
	var d_tgt_face: float = doran_tavern_vis_face
	if d_near_t:
		doran_tavern_vel = doran_tavern_vel.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * dt))
		doran_tavern_pos += doran_tavern_vel * dt
		if absf(player_pos.x - doran_tavern_pos.x) > 12.0:
			d_tgt_face = 1.0 if player_pos.x >= doran_tavern_pos.x else -1.0
	else:
		if doran_tavern_wait > 0.0:
			doran_tavern_wait -= dt
			doran_tavern_vel = doran_tavern_vel.lerp(Vector2.ZERO, 1.0 - exp(-9.0 * dt))
			doran_tavern_pos += doran_tavern_vel * dt
			if doran_tavern_wait <= 0.0:
				doran_tavern_target = Vector2(540.0 + randf_range(-62.0, 62.0), 566.0 + randf_range(-20.0, 24.0))
		else:
			var to_dt: Vector2 = doran_tavern_target - doran_tavern_pos
			if to_dt.length() > 7.0:
				var d_des: Vector2 = to_dt.normalized() * minf(42.0, to_dt.length() * 2.2)
				doran_tavern_vel = doran_tavern_vel.lerp(d_des, 1.0 - exp(-7.0 * dt))
				doran_tavern_pos += doran_tavern_vel * dt
				doran_tavern_walk_p += dt * (4.8 + doran_tavern_vel.length() * 0.07)
				if absf(doran_tavern_vel.x) > 9.0:
					d_tgt_face = 1.0 if doran_tavern_vel.x >= 0.0 else -1.0
			else:
				doran_tavern_vel = doran_tavern_vel.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * dt))
				doran_tavern_wait = randf_range(1.6, 3.4)
	doran_tavern_vis_face = 1.0 if d_tgt_face >= 0.0 else -1.0

	# 상주 핵심 NPC 3인: 플레이어가 가까이 오면 자연스럽게 고개를 돌려 맞이함!
	var npc_pos_map: Dictionary = {
		"shadow": shadow_pos, "merchant": merchant_pos, "smith": smith_pos
	}
	var npc_def_face: Dictionary = {"shadow": 1.0, "merchant": 1.0, "smith": -1.0}
	for nkey_t: String in npc_pos_map.keys():
		var np_t: Vector2 = npc_pos_map[nkey_t] as Vector2
		var want_f: float = float(npc_def_face[nkey_t])
		if player_pos.distance_to(np_t) < 165.0 and absf(player_pos.x - np_t.x) > 16.0:
			want_f = 1.0 if player_pos.x >= np_t.x else -1.0
		tavern_npc_vis_face[nkey_t] = 1.0 if want_f >= 0.0 else -1.0

	# 대장장이 자연스러운 모루 망치질 생활 불꽃 (단조 중이 아닐 때도 간헐적으로 쇠를 두드림!)
	if forge_stage <= 0 and fmod(anim_clock, 3.4) < dt:
		_spawn_hit_sparks(anvil_pos + Vector2(0.0, -8.0), Vector2(-0.4, -0.9).normalized(), 5, Color(1.0, 0.72, 0.24))

	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if (any_clickable_hover and active_menu == "") else Input.CURSOR_ARROW)

	if forge_stage > 0:
		forge_anim_timer -= dt
		forge_hammer_swing = maxf(0.0, forge_hammer_swing - dt * 4.5)
		if forge_anim_timer <= 0.0:
			forge_stage -= 1
			forge_hammer_swing = 1.0
			_spawn_fx(anvil_pos, Color(1.0, 0.72, 0.25), 28.0)
			if forge_stage > 0:
				_play_sfx("forge_hit")
				forge_anim_timer = 0.42
			else:
				_play_sfx("forge_done")
				_finish_forge()

func _on_stage_gimmick_burst(gpos: Vector2, rad: float, dmg_val: float, col: Color, lbl: String, gkind: String) -> void:
	_play_sfx("fire_meteor" if (gkind == "lava_vent" or gkind == "ember_crystal") else ("ice_shatter" if gkind == "icicle_drop" else "dark_explode"))
	shake_power = maxf(shake_power, 7.0)
	_spawn_fx(gpos, col, rad * 0.92)
	_spawn_star_flare(gpos, col, 48.0, 0.30)
	dmg_texts.append({"pos": gpos + Vector2(-48.0, -40.0), "txt": lbl, "col": col, "size": 16, "life": 1.15, "max_life": 1.15})
	var scaled_dmg: float = dmg_val + GameState.atk * 1.65
	for i: int in range(enemies.size() - 1, -1, -1):
		if i >= enemies.size():
			continue
		var en_g: Dictionary = enemies[i]
		if (en_g["pos"] as Vector2).distance_to(gpos) <= rad + float(en_g["r"]):
			if gkind == "soul_brazier" or gkind == "icicle_drop":
				en_g["stun"] = maxf(float(en_g.get("stun", 0.0)), 1.35)
			_hit_enemy(i, scaled_dmg, true, true)

func _update_dungeon(dt: float) -> void:
	if cur_room_idx < 0 or cur_room_idx >= rooms.size():
		return
	StageGimmicksMod.update_gimmicks(room_gimmicks, dt, enemies, player_pos, _on_stage_gimmick_burst)
	if mode != Mode.DUNGEON:
		return
	var room: Dictionary = rooms[cur_room_idx]
	var env: String = str(STAGE_INFO[current_stage_idx]["env"])
	if env == "heat" or env == "curse":
		var res_val: int = _get_res(env)
		if res_val < 100:
			env_tick += dt
			if env_tick >= 2.2:
				env_tick = 0.0
				var dmg: int = maxi(1, int(roundf(float(5 + current_stage_idx * 2) * (1.0 - float(res_val) / 100.0))))
				_damage_player(dmg, true)
				if mode != Mode.DUNGEON:
					return

	var boss_alive: Dictionary = {}
	for i: int in range(enemies.size() - 1, -1, -1):
		if mode != Mode.DUNGEON:
			return
		if i >= enemies.size():
			continue
		var e: Dictionary = enemies[i]
		e["flash"] = maxf(0.0, float(e["flash"]) - dt * 5.0)
		var epos: Vector2 = e["pos"] as Vector2
		var evel: Vector2 = e.get("vel", Vector2.ZERO) as Vector2
		var esquash: Vector2 = (e.get("squash", Vector2.ONE) as Vector2).lerp(Vector2.ONE, 1.0 - exp(-12.0 * dt))
		e["squash"] = esquash

		# 4번 「최후의 봉인 처형」 대기 상태: 군주가 무릎을 꿇고 떨며 [E/F] 피니셔 대기!
		if bool(e["is_boss"]) and float(e.get("finisher_ready", 0.0)) > 0.0:
			e["finisher_ready"] = float(e["finisher_ready"]) - dt
			e["vel"] = evel.lerp(Vector2.ZERO, 1.0 - exp(-12.0 * dt))
			e["squash"] = Vector2(1.16 + sin(anim_clock * 32.0) * 0.04, 0.80)
			if float(e["finisher_ready"]) <= 0.0:
				e["finisher_ready"] = 0.0
				e["hp"] = 0.0
				_hit_enemy(i, 10.0, true, false)
				continue
			boss_alive = e
			continue

		# 카잔식 탈진(EXHAUSTED) 상태: 무릎을 꿇고 [F] 브루탈 어택 대기!
		if float(e.get("exhausted", 0.0)) > 0.0:
			e["exhausted"] = maxf(0.0, float(e["exhausted"]) - dt)
			e["vel"] = evel.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * dt))
			if float(e["exhausted"]) <= 0.0:
				e["posture"] = float(e.get("max_posture", 100.0)) * 0.72
			if bool(e["is_boss"]):
				boss_alive = e
			continue

		# D&D 2 슬라이딩 넘어짐/공중 저글링 상태: 일반 적은 잠시 행동 불가!
		if not bool(e["is_boss"]) and (float(e.get("knockdown_t", 0.0)) > 0.0 or float(e.get("z", 0.0)) > 10.0):
			e["vel"] = evel.lerp(Vector2.ZERO, 1.0 - exp(-8.0 * dt))
			epos = _clamp_to_playable_arena(epos + (e["vel"] as Vector2) * dt)
			e["pos"] = epos
			continue

		if float(e.get("groggy", 0.0)) > 0.0:
			e["groggy"] = maxf(0.0, float(e["groggy"]) - dt)
			e["vel"] = evel.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * dt))
			if bool(e["is_boss"]):
				boss_alive = e
			continue

		# 지하 굴착 심연충(burrow_wyrm) 지하 잠복 -> 8자/원형 경고진 -> 용암 파쇄 분출!
		if float(e.get("burrow_t", 0.0)) > 0.0:
			e["burrow_t"] = float(e["burrow_t"]) - dt
			var bt_rem: float = float(e["burrow_t"])
			var b_tgt: Vector2 = e.get("burrow_target", player_pos) as Vector2
			if bt_rem > 0.48:
				b_tgt = b_tgt.lerp(player_pos, clampf(dt * 4.2, 0.0, 1.0))
				e["burrow_target"] = b_tgt
				epos = epos.lerp(b_tgt, clampf(dt * 5.0, 0.0, 1.0))
				e["pos"] = epos
				if randf() < 0.45:
					_spawn_dust_burst(epos, 2, Vector2.UP, 0.55, Color(0.55, 0.42, 0.28, 0.85))
			if bt_rem <= 0.0:
				e["pos"] = b_tgt
				e["burrow_t"] = 0.0
				e["atk_anim"] = 0.52
				e["squash"] = Vector2(0.76, 1.38)
				_play_sfx("boss_roar")
				shake_power = maxf(shake_power, 7.2)
				_spawn_dust_burst(b_tgt, 14, Vector2.UP, 1.15, Color(0.78, 0.56, 0.34, 0.92))
				_spawn_slash_ring(b_tgt, 96.0, 0.0, true, Color(1.0, 0.46, 0.14), 0.32)
				_spawn_starburst(b_tgt, Color(1.0, 0.72, 0.22), 54.0, 0.24)
				if battle_scars.size() < 48:
					battle_scars.append({"pos": b_tgt, "dir": Vector2.RIGHT, "r": 42.0, "kind": "crater"})
				if player_pos.distance_to(b_tgt) <= 92.0 + PLAYER_R:
					_damage_player(int(roundf(float(e["atk"]) * 1.25)), false)
			continue

		# 카잔식 보스 버스트 어택(붉은 룬 필살 예고 -> [F / 우클릭] 버스트 카운터 파훼!)
		if bool(e["is_boss"]) and float(e.get("burst_t", 0.0)) > 0.0:
			e["burst_t"] = float(e["burst_t"]) - dt
			e["vel"] = evel.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * dt))
			e["squash"] = Vector2(1.18, 0.84)
			if float(e["burst_t"]) <= 0.0:
				_play_sfx("boss_roar")
				shake_power = maxf(shake_power, 9.0)
				_spawn_slash_ring(epos, 225.0, 0.0, true, Color(1.0, 0.16, 0.22), 0.36)
				_spawn_fx(epos, Color(1.0, 0.14, 0.20), 230.0)
				_spawn_star_flare(epos, Color(1.0, 0.35, 0.28), 64.0, 0.32)
				if player_pos.distance_to(epos) <= 230.0 + PLAYER_R:
					_damage_player(int(roundf(float(e["atk"]) * 1.55)), false)
			boss_alive = e
			continue

		# 분신 미끼(Decoy)가 플레이어보다 가까우면 적이 분신을 우선 추적/공격
		var target_pos: Vector2 = player_pos
		for dc: Dictionary in decoys:
			var dpos: Vector2 = dc["pos"] as Vector2
			if dpos.distance_to(epos) < target_pos.distance_to(epos) * 1.15:
				target_pos = dpos
		var to_p: Vector2 = target_pos - epos
		var dist: float = to_p.length()
		var dir_to_p: Vector2 = to_p.normalized() if dist > 1.0 else Vector2.LEFT
		var kind: String = str(e["kind"])
		var is_boss_e: bool = bool(e["is_boss"])

		# 측면 우회(스트레이프) 방향 주기 전환
		e["strafe_cd"] = float(e.get("strafe_cd", 1.8)) - dt
		if float(e["strafe_cd"]) <= 0.0:
			e["strafe_cd"] = randf_range(1.3, 2.6)
			e["strafe_sign"] = -float(e.get("strafe_sign", 1.0))

		var e_spd: float = float(e["spd"])
		if float(e.get("slow", 0.0)) > 0.0:
			e["slow"] = maxf(0.0, float(e["slow"]) - dt)
			e_spd *= 0.60
		for fz_e: Dictionary in floor_zones:
			if str(fz_e["kind"]) == "ice" and (fz_e["pos"] as Vector2).distance_to(epos) <= float(fz_e["r"]):
				e_spd *= 0.55
				break

		# 아군 몬스터끼리 겹침 분산 스티어링 (압솔룸/디아블로식 포위·산개 이동)
		var sep_vec: Vector2 = Vector2.ZERO
		if not is_boss_e:
			for oi: int in range(enemies.size()):
				if oi == i:
					continue
				var other_pos: Vector2 = enemies[oi]["pos"] as Vector2
				var diff_o: Vector2 = epos - other_pos
				var d_o: float = diff_o.length()
				var min_sep: float = float(e["r"]) + float(enemies[oi]["r"]) + 14.0
				if d_o > 0.1 and d_o < min_sep:
					sep_vec += diff_o.normalized() * ((min_sep - d_o) / min_sep) * 125.0

		var desired_vel: Vector2 = Vector2.ZERO
		var windup_t: float = float(e.get("windup", 0.0))

		if windup_t > 0.0:
			# 공격/돌진 선딜 예고 포즈 (웅크림 + 방향 고정 -> 완료 시 폭발적 런지!)
			windup_t -= dt
			e["windup"] = windup_t
			e["squash"] = Vector2(1.16, 0.85)
			var wdir: Vector2 = e.get("windup_dir", dir_to_p) as Vector2
			if absf(wdir.x) > 0.05:
				e["facing"] = 1.0 if wdir.x >= 0.0 else -1.0
			desired_vel = -wdir * (e_spd * 0.20)
			if windup_t <= 0.0:
				var wtype: String = str(e.get("windup_type", ""))
				e["windup_type"] = ""
				e["atk_anim"] = 0.44 if is_boss_e else 0.32
				if wtype == "melee":
					evel = wdir * 385.0
					e["squash"] = Vector2(1.36, 0.72)
					_spawn_dust_burst(epos + Vector2(0.0, 14.0), 4, -wdir, 0.65, Color(0.75, 0.68, 0.62, 0.68))
					_spawn_slash_ring(epos + wdir * 22.0, float(e["r"]) + 36.0, wdir.angle(), false, Color(1.0, 0.28, 0.18), 0.22)
					_play_sfx("slash")
					if dist < float(e["r"]) + PLAYER_R + 40.0:
						if target_pos != player_pos:
							_pop_decoy_near(target_pos)
						else:
							_damage_player(int(e["atk"]), false)
							if str(e.get("affix", "")) == "vamp":
								var v_heal: float = roundf(float(e["max_hp"]) * 0.14)
								e["hp"] = minf(float(e["max_hp"]), float(e["hp"]) + v_heal)
								dmg_texts.append({"pos": epos + Vector2(0.0, -34.0), "txt": "+%d" % int(v_heal), "col": Color(0.88, 0.36, 1.0), "life": 0.70})
					e["cd"] = 0.66 if str(e.get("affix", "")) == "frenzy" else 0.86
				elif wtype == "charge":
					evel = wdir * 575.0
					e["squash"] = Vector2(1.40, 0.68)
					_spawn_dust_burst(epos + Vector2(0.0, 18.0), 9, -wdir, 0.85, Color(0.86, 0.78, 0.68, 0.82))
					_spawn_fx(epos, Color(1.0, 0.42, 0.18), 64.0)
					_play_sfx("roll")
					if target_pos.distance_to(epos + wdir * 75.0) < float(e["r"]) + PLAYER_R + 42.0 or dist < float(e["r"]) + PLAYER_R + 38.0:
						if target_pos != player_pos:
							_pop_decoy_near(target_pos)
						else:
							_damage_player(int(float(e["atk"]) * 1.20), false)
				elif wtype == "mage_cast":
					e["squash"] = Vector2(0.84, 1.20)
					var m_pcol: Color = e.get("proj_col", Color(0.85, 0.3, 1.0)) as Color
					enemy_projs.append({"pos": epos + wdir * 16.0, "vel": wdir * 320.0, "atk": float(e["atk"]), "col": m_pcol, "r": 7.5, "life": 3.0, "elem": "dark"})
					_spawn_star_flare(epos + wdir * 16.0, m_pcol, 20.0, 0.16)
					e["cd"] = 1.38
				elif wtype == "boss_atk":
					e["squash"] = Vector2(1.24, 0.80)
					_boss_attack(e, wdir)
					e["cd"] = 1.15 if int(e.get("phase", 1)) >= 2 else 1.38
				elif wtype == "veil_atk":
					e["squash"] = Vector2(1.26, 0.78)
					_veil_hero_attack(e, wdir)
		elif kind == "veil_boss":
			desired_vel = _update_veil_hero_ai(e, dt, to_p, dist, dir_to_p)
		elif kind == "goblin":
			e["life"] = float(e["life"]) - dt
			if float(e["life"]) <= 0.0:
				enemies.remove_at(i)
				_show_toast("보물 고블린이 어둠의 틈새로 사라졌습니다!")
				continue
			var flee_dir: Vector2 = (-dir_to_p + Vector2(-dir_to_p.y, dir_to_p.x) * sin(anim_clock * 4.0) * 0.45).normalized()
			desired_vel = flee_dir * e_spd
		else:
			var perp_p: Vector2 = Vector2(-dir_to_p.y, dir_to_p.x) * float(e.get("strafe_sign", 1.0))
			if kind == "mage" or kind == "book_monster":
				# 원거리 술사: 너무 가까우면 카이팅 후퇴, 적정 거리에서는 측면 부유 스트레이핑
				if dist < 150.0:
					desired_vel = (-dir_to_p * 0.78 + perp_p * 0.55).normalized() * e_spd
				elif dist > 260.0:
					desired_vel = (dir_to_p * 0.82 + perp_p * 0.38).normalized() * e_spd
				else:
					desired_vel = perp_p * (e_spd * 0.72)
			elif is_boss_e:
				if dist > float(e["r"]) + PLAYER_R + 36.0:
					desired_vel = (dir_to_p * 0.88 + perp_p * 0.28).normalized() * e_spd
				else:
					desired_vel = perp_p * (e_spd * 0.45)
			else:
				# 근접 전사/해골/마수: 측면 포위 곡선으로 자연스럽게 접근
				if dist > float(e["r"]) + PLAYER_R + 10.0:
					var flank_w: float = 0.34 if dist > 110.0 else 0.14
					desired_vel = (dir_to_p + perp_p * flank_w).normalized() * e_spd
				else:
					desired_vel = perp_p * (e_spd * 0.35)
			desired_vel += sep_vec

			e["cd"] = float(e["cd"]) - dt
			if float(e["cd"]) <= 0.0:
				if kind == "mage" or kind == "book_monster":
					e["windup"] = 0.28
					e["windup_max"] = 0.28
					e["windup_dir"] = dir_to_p
					e["windup_type"] = "mage_cast"
				elif is_boss_e:
					e["windup"] = 0.36
					e["windup_max"] = 0.36
					e["windup_dir"] = dir_to_p
					e["windup_type"] = "boss_atk"
					_play_sfx("warn")
					_spawn_star_flare(epos + Vector2(0.0, -30.0), Color(1.0, 0.28, 0.20), 34.0, 0.24)
				elif dist < float(e["r"]) + PLAYER_R + 46.0:
					e["windup"] = 0.30
					e["windup_max"] = 0.30
					e["windup_dir"] = dir_to_p
					e["windup_type"] = "melee"
					_play_sfx("warn")
					_spawn_star_flare(epos + Vector2(0.0, -22.0), Color(1.0, 0.32, 0.20), 26.0, 0.22)

			if is_boss_e:
				# 보스 2페이즈 광폭화 (HP 50% 이하 — 고유 대사 + 전장 폭주 + 2페이즈 시그니처 패턴 해금!)
				if int(e.get("phase", 1)) == 1 and float(e["hp"]) <= float(e["max_hp"]) * 0.5:
					e["phase"] = 2
					e["spd"] = float(e["spd"]) * 1.22
					e["draw"] = float(e["draw"]) * 1.12
					_play_sfx("boss_roar")
					shake_power = maxf(shake_power, 11.0)
					_spawn_mega_burst(epos, Color(1.0, 0.24, 0.18), false)
					var bidx_mc: int = int(e.get("boss_idx", 0))
					var p2_meta: Dictionary = BossPhase2DirectorMod.get_phase2_meta(bidx_mc)
					var p2_col: Color = p2_meta.get("col", Color(1.0, 0.28, 0.22)) as Color
					var btex_mc: Texture2D = boss_telegraph_textures[bidx_mc] as Texture2D if boss_telegraph_textures.has(bidx_mc) else (boss_textures[bidx_mc] if (bidx_mc >= 0 and bidx_mc < boss_textures.size()) else null)
					_trigger_mega_cutin(str(p2_meta["title"]), str(p2_meta["quote"]), p2_col, btex_mc, true)
					_spawn_fx(epos, p2_col, 195.0)
					_spawn_star_flare(epos, Color(1.0, 0.72, 0.24), 74.0, 0.44)
					BossPhase2DirectorMod.spawn_phase2_signature_attack(bidx_mc, epos, player_pos, float(e["atk"]), enemy_projs, enemy_zones)
					AchievementI18nMod.unlock("phase2_breaker")
					_trigger_boss_phase2_skill(e)
				e["spec_cd"] = float(e["spec_cd"]) - dt
				if float(e["spec_cd"]) <= 0.0:
					e["atk_anim"] = 0.48
					_boss_signature(e, to_p)
					e["spec_cd"] = 2.4 if int(e.get("phase", 1)) == 2 else 3.3
				e["burst_cd"] = float(e.get("burst_cd", 7.2)) - dt
				if float(e["burst_cd"]) <= 0.0 and float(e.get("windup", 0.0)) <= 0.0:
					e["burst_t"] = 0.74
					e["burst_cd"] = 5.4 if int(e.get("phase", 1)) == 2 else 7.2
					_play_sfx("boss_roar")
					dmg_texts.append({"pos": epos + Vector2(-46.0, -float(e["draw"]) * 0.58), "txt": "버스트 어택! [C] 패링", "col": Color(1.0, 0.24, 0.28), "life": 0.90})
			else:
				# 일반 몬스터 고유 스킬 (돌진 마수 선딜 쇄도 / 술사 분신·바위 / 전사 회전 베기)
				e["spec_cd"] = float(e.get("spec_cd", 2.8)) - dt
				if float(e["spec_cd"]) <= 0.0 and float(e.get("windup", 0.0)) <= 0.0:
					_mob_special_skill(e, to_p, dist)
					e["spec_cd"] = randf_range(2.8, 4.0)

		# 부드러운 가속·감속 물리 + 자연스러운 좌우 플립·기울기·보폭·발먼지·보스 중량 발걸음 진동
		var cur_aa: float = float(e.get("atk_anim", 0.0))
		if cur_aa > 0.0:
			e["atk_anim"] = maxf(0.0, cur_aa - dt)
		var accel_e: float = 8.0 if not is_boss_e else 5.5
		evel = evel.lerp(desired_vel, 1.0 - exp(-accel_e * dt))
		epos += evel * dt
		var prev_eface: float = float(e.get("facing", -1.0))
		if evel.length() > 14.0:
			var prev_wp: float = float(e.get("walk_p", 0.0))
			var next_wp: float = prev_wp + dt * (5.6 + clampf(evel.length() / 46.0, 0.0, 5.2))
			e["walk_p"] = next_wp
			if is_boss_e and int(floor(prev_wp / PI)) != int(floor(next_wp / PI)):
				# 거대 군주 보스 발구름 시 지면 먼지 충격파 + 묵직한 미세 카메라 쿵!
				_spawn_dust_burst(epos + Vector2(0.0, float(e["draw"]) * 0.34), 4, Vector2.UP, 0.72, Color(0.76, 0.68, 0.58, 0.55))
				if shake_enabled and int(e.get("boss_idx", 0)) != 1:
					shake_power = maxf(shake_power, 1.35)
			if absf(evel.x) > 22.0 and float(e.get("windup", 0.0)) <= 0.0:
				e["facing"] = 1.0 if evel.x >= 0.0 else -1.0
			e["dust_cd"] = float(e.get("dust_cd", 0.0)) - dt
			if float(e["dust_cd"]) <= 0.0 and evel.length() > 115.0 and not (is_boss_e and int(e.get("boss_idx", 0)) >= 3):
				e["dust_cd"] = 0.24
				_spawn_dust_burst(epos + Vector2(0.0, float(e["draw"]) * 0.30), 2, -evel.normalized(), 0.55, Color(0.76, 0.72, 0.68, 0.45))
		elif absf(to_p.x) > 18.0:
			e["facing"] = 1.0 if to_p.x >= 0.0 else -1.0

		var cur_eface: float = 1.0 if float(e.get("facing", -1.0)) >= 0.0 else -1.0
		if cur_eface != prev_eface:
			e["squash"] = Vector2(0.92, 1.05)
		e["vis_facing"] = cur_eface
		var spd_e_r: float = clampf(evel.length() / 200.0, 0.0, 1.0)
		var tgt_lean: float = 0.0
		if spd_e_r > 0.08:
			if absf(evel.x) >= absf(evel.y) * 0.45:
				tgt_lean = clampf(evel.x / 220.0, -1.0, 1.0) * (0.12 if not is_boss_e else 0.08)
			else:
				tgt_lean = cur_eface * spd_e_r * (0.045 if not is_boss_e else 0.03)
		e["lean"] = lerpf(float(e.get("lean", 0.0)), tgt_lean, 1.0 - exp(-11.0 * dt))

		# 석주 엄폐물 충돌 슬라이딩 + 다잉 라이트식 벽면/석주 강타 물리 보너스!
		e["wall_slam_cd"] = maxf(0.0, float(e.get("wall_slam_cd", 0.0)) - dt)
		var slammed_obstacle: bool = false
		for pl_m: Dictionary in room_pillars:
			var pl_pos_m: Vector2 = pl_m["pos"] as Vector2
			var min_dm: float = float(pl_m["r"]) + float(e["r"])
			var diff_m: Vector2 = epos - pl_pos_m
			if diff_m.length() < min_dm and diff_m.length() > 0.01:
				epos = pl_pos_m + diff_m.normalized() * min_dm
				if not is_boss_e and evel.length() > 165.0 and float(e["wall_slam_cd"]) <= 0.0:
					slammed_obstacle = true

		var clamped_ep: Vector2 = _clamp_to_playable_arena(epos, float(e["r"]), false)
		if (absf(clamped_ep.x - epos.x) > 0.5 or absf(clamped_ep.y - epos.y) > 0.5) and not is_boss_e and evel.length() > 165.0 and float(e["wall_slam_cd"]) <= 0.0:
			slammed_obstacle = true
		epos = clamped_ep
		e["pos"] = epos
		e["vel"] = evel
		if slammed_obstacle:
			e["wall_slam_cd"] = 0.85
			e["groggy"] = maxf(float(e.get("groggy", 0.0)), 0.75)
			e["vel"] = Vector2.ZERO
			_spawn_dust_burst(epos, 7, Vector2.UP, 1.5, Color(0.84, 0.78, 0.70, 0.86))
			_spawn_star_flare(epos, Color(1.0, 0.72, 0.28), 32.0, 0.22)
			_play_sfx("forge_hit")
			shake_power = maxf(shake_power, 4.4)
			dmg_texts.append({"pos": epos + Vector2(0.0, -34.0), "txt": "벽면 강타!", "col": Color(1.0, 0.76, 0.26), "life": 0.85})
			_hit_enemy(i, GameState.atk * 0.85, false)
			continue
		if is_boss_e:
			boss_alive = e

	if not boss_alive.is_empty():
		boss_bar_bg.visible = true
		boss_label.visible = true
		var bp_tag: String = "부위 파괴됨" if bool(boss_alive.get("part_broken", false)) else ("부위[%s] %d%%" % [str(boss_alive.get("part_name", "핵")), int(roundf(100.0 * clampf(float(boss_alive.get("part_hp", 0.0)) / maxf(1.0, float(boss_alive.get("part_max_hp", 1.0))), 0.0, 1.0)))])
		var dom_ok: bool = (current_stage_idx == 4) or (boss_tech_count >= 3) or (bool(boss_alive.get("part_broken", false)) and boss_brutal_count >= 1)
		var dom_tag: String = "피니셔 해금" if dom_ok else ("기교 %d/3 · 브루탈 %d/1" % [mini(3, boss_tech_count), mini(1, boss_brutal_count)])
		var ex_tag: String = "·  [E / F] 최후의 봉인 처형!" if float(boss_alive.get("finisher_ready", 0.0)) > 0.0 else ("·  탈진! [F/E] 브루탈!" if float(boss_alive.get("exhausted", 0.0)) > 0.0 else ("·  " + dom_tag))
		boss_label.text = "%s  ·  %s%s" % [str(boss_alive["name"]), bp_tag, ex_tag]
		var ratio: float = clampf(float(boss_alive["hp"]) / maxf(1.0, float(boss_alive["max_hp"])), 0.0, 1.0)
		boss_bar_fill.size.x = 594.0 * ratio
		if boss_posture_bg != null and boss_posture_fill != null:
			boss_posture_bg.visible = true
			var pratio: float = clampf(float(boss_alive.get("posture", 0.0)) / maxf(1.0, float(boss_alive.get("max_posture", 1.0))), 0.0, 1.0)
			boss_posture_fill.size.x = 596.0 * pratio
			boss_posture_fill.color = Color(1.0, 0.24, 0.24, 1.0) if float(boss_alive.get("exhausted", 0.0)) > 0.0 else Color(0.96, 0.94, 0.86, 0.98)
	else:
		boss_bar_bg.visible = false
		if boss_posture_bg != null:
			boss_posture_bg.visible = false
		boss_label.visible = false

	for i: int in range(projectiles.size() - 1, -1, -1):
		if mode != Mode.DUNGEON:
			return
		if i >= projectiles.size():
			continue
		var pr: Dictionary = projectiles[i]
		pr["pos"] = (pr["pos"] as Vector2) + (pr["vel"] as Vector2) * dt
		pr["life"] = float(pr["life"]) - dt
		var hit_any: bool = false
		# 마법 상성 격돌: 아군 투사체 vs 적 투사체 정면 충돌!
		var p_elem: String = str(pr.get("elem", "holy"))
		var p_pos_c: Vector2 = pr["pos"] as Vector2
		for ei: int in range(enemy_projs.size() - 1, -1, -1):
			if ei >= enemy_projs.size():
				continue
			var ep_c: Dictionary = enemy_projs[ei]
			var ep_pos_c: Vector2 = ep_c["pos"] as Vector2
			if p_pos_c.distance_to(ep_pos_c) < float(pr["r"]) + float(ep_c["r"]) + 10.0:
				var e_elem: String = str(ep_c.get("elem", "fire"))
				var adv: int = _get_element_advantage(p_elem, e_elem)
				var mid_pt: Vector2 = (p_pos_c + ep_pos_c) * 0.5
				_spawn_steam_plume(mid_pt, 6)
				_spawn_slash_ring(mid_pt, 68.0, 0.0, true, Color(0.82, 0.94, 1.0), 0.26)
				_spawn_starburst(mid_pt, Color(1.0, 0.94, 0.58), 38.0, 0.20)
				enemy_projs.remove_at(ei)
				if adv > 0:
					# 상성 우위: 적 마법을 집어삼키며 +30% 증폭 관통!
					pr["dmg"] = float(pr["dmg"]) * 1.30
					pr["r"] = minf(16.0, float(pr["r"]) + 3.0)
					_spawn_star_flare(mid_pt, Color(0.65, 0.96, 1.0), 30.0, 0.22)
					_play_sfx("parry")
					dmg_texts.append({"pos": mid_pt + Vector2(0.0, -18.0), "txt": "상성 관통 +30%!", "col": Color(0.55, 0.96, 1.0), "life": 0.80})
				else:
					# 동일/비등 상성: 중간 지점 광역 폭발!
					_spawn_fx(mid_pt, Color(1.0, 0.92, 0.55), 88.0)
					_spawn_star_flare(mid_pt, Color(1.0, 0.88, 0.42), 36.0, 0.24)
					_play_sfx("crit")
					shake_power = maxf(shake_power, 4.5)
					for ej: int in range(enemies.size() - 1, -1, -1):
						if ej >= enemies.size():
							continue
						if (enemies[ej]["pos"] as Vector2).distance_to(mid_pt) < 92.0 + float(enemies[ej]["r"]):
							_hit_enemy(ej, float(pr["dmg"]) * 0.85, false)
					dmg_texts.append({"pos": mid_pt + Vector2(0.0, -18.0), "txt": "마법 격돌!", "col": Color(1.0, 0.90, 0.45), "life": 0.75})
					hit_any = true
				break
		if not hit_any:
			var hit_set: Dictionary = pr.get("hit_set", {}) as Dictionary
			for j: int in range(enemies.size() - 1, -1, -1):
				if j >= enemies.size():
					continue
				var en: Dictionary = enemies[j]
				var eid: int = int(en.get("uid", j))
				if hit_set.has(eid):
					continue
				if p_pos_c.distance_to(en["pos"] as Vector2) < float(en["r"]) + float(pr["r"]):
					if bool(pr.get("arrow", false)) or bool(pr.get("omega", false)):
						_spawn_star_flare(p_pos_c, pr["col"] as Color, 32.0 if bool(pr.get("omega", false)) else 22.0, 0.18)
					_hit_enemy(j, float(pr.get("dmg", 0.0)), bool(pr.get("crit", false)), bool(pr.get("omega", false)))
					var pierce_left: int = int(pr.get("pierce", 0))
					if pierce_left > 0:
						pr["pierce"] = pierce_left - 1
						hit_set[eid] = true
						pr["hit_set"] = hit_set
					else:
						hit_any = true
						break
		if not hit_any:
			var before_props: int = room_props.size()
			_damage_room_props_in_radius(p_pos_c, float(pr["r"]))
			if room_props.size() < before_props:
				hit_any = true
		if i < projectiles.size() and (hit_any or float(pr["life"]) <= 0.0):
			projectiles.remove_at(i)

	for i: int in range(enemy_projs.size() - 1, -1, -1):
		if mode != Mode.DUNGEON:
			return
		if i >= enemy_projs.size():
			continue
		var ep: Dictionary = enemy_projs[i]
		ep["pos"] = (ep["pos"] as Vector2) + (ep["vel"] as Vector2) * dt
		ep["life"] = float(ep["life"]) - dt
		var epp: Vector2 = ep["pos"] as Vector2
		var absorbed_by_decoy: bool = false
		for dc_i: int in range(decoys.size() - 1, -1, -1):
			if dc_i >= decoys.size():
				continue
			if (decoys[dc_i]["pos"] as Vector2).distance_to(epp) < 26.0 + float(ep["r"]):
				_pop_decoy_at(dc_i)
				if i < enemy_projs.size():
					enemy_projs.remove_at(i)
				absorbed_by_decoy = true
				break
		if absorbed_by_decoy:
			continue
		var hit_pillar: bool = false
		for pl_e: Dictionary in room_pillars:
			if (pl_e["pos"] as Vector2).distance_to(epp) < float(pl_e["r"]) + float(ep["r"]):
				_spawn_dust_burst(epp, 4, -(ep["vel"] as Vector2).normalized(), 0.9, Color(0.75, 0.72, 0.68, 0.8))
				if i < enemy_projs.size():
					enemy_projs.remove_at(i)
				hit_pillar = true
				break
		if hit_pillar:
			continue
		if epp.distance_to(player_pos) < PLAYER_R + float(ep["r"]):
			var ep_atk: int = int(ep["atk"])
			if i < enemy_projs.size():
				enemy_projs.remove_at(i)
			_damage_player(ep_atk, false)
			if mode != Mode.DUNGEON:
				return
		elif float(ep["life"]) <= 0.0:
			if i < enemy_projs.size():
				enemy_projs.remove_at(i)

	for i: int in range(telegraphs.size() - 1, -1, -1):
		if mode != Mode.DUNGEON:
			return
		if i >= telegraphs.size():
			continue
		var tg: Dictionary = telegraphs[i]
		tg["t"] = float(tg["t"]) - dt
		if float(tg["t"]) <= 0.0:
			_spawn_fx(tg["pos"] as Vector2, tg["col"] as Color, float(tg["r"]))
			var tg_pos: Vector2 = tg["pos"] as Vector2
			var tg_r: float = float(tg["r"])
			var tg_dmg: int = int(tg.get("dmg", tg.get("atk", 0)))
			telegraphs.remove_at(i)
			if tg_pos.distance_to(player_pos) < tg_r + PLAYER_R:
				if dnd_action.z >= 38.0:
					dmg_texts.append({"pos": player_pos + Vector2(-28.0, -56.0), "txt": "JUMP EVADE!", "col": Color(0.58, 0.96, 1.0), "life": 0.75})
				else:
					_damage_player(tg_dmg, false)
					if mode != Mode.DUNGEON:
						return

	_update_horde_and_objectives(dt)
	# 2D 카잔 순수 수동 액션: 뱀서류 자동시전 스킬 비활성화 (모든 공격·패링·스킬은 플레이어 직접 조작!)
	_update_doran_companion(dt)

	# 4대 신규 연출 & 기믹 실시간 업데이트 (분신 포위 / 쌍발 교차 레이저 / 파멸 공명 파동 / 스타버스트 / 바닥 가시)
	for sci: int in range(stalker_clones.size() - 1, -1, -1):
		var sc_d: Dictionary = stalker_clones[sci]
		sc_d["t"] = float(sc_d["t"]) - dt
		sc_d["ang"] = float(sc_d["ang"]) + dt * 5.2
		sc_d["r"] = maxf(36.0, float(sc_d["r"]) - dt * 95.0)
		if float(sc_d["t"]) <= 0.0:
			stalker_clones.remove_at(sci)

	for li_b: int in range(boss_dual_lasers.size() - 1, -1, -1):
		if mode != Mode.DUNGEON:
			return
		if li_b >= boss_dual_lasers.size():
			continue
		var ld: Dictionary = boss_dual_lasers[li_b]
		ld["t"] = float(ld["t"]) + dt
		var lt_cur: float = float(ld["t"])
		var lt_tele: float = float(ld["tele"])
		var lt_fire: float = float(ld["fire_dur"])
		if lt_cur >= lt_tele and not bool(ld["fired"]):
			ld["fired"] = true
			_play_sfx("boss_roar")
			shake_power = maxf(shake_power, 8.2)
			var orig_l: Vector2 = ld["origin"] as Vector2
			var bang: float = float(ld["base_ang"])
			for side_l: float in [-0.14, 0.14]:
				var ldir: Vector2 = Vector2.RIGHT.rotated(bang + side_l)
				var to_pl_l: Vector2 = player_pos - orig_l
				var proj_len: float = to_pl_l.dot(ldir)
				if proj_len > 0.0 and proj_len < 720.0:
					var perp_dist: float = absf(to_pl_l.cross(ldir))
					if perp_dist < PLAYER_R + 18.0:
						_damage_player(int(roundf(float(ld["dmg"]))), false)
						if mode != Mode.DUNGEON:
							return
				if battle_scars.size() < 48:
					battle_scars.append({"pos": orig_l + ldir * 220.0, "dir": ldir, "r": 54.0, "kind": "slash"})
		if li_b < boss_dual_lasers.size() and lt_cur >= lt_tele + lt_fire:
			boss_dual_lasers.remove_at(li_b)

	for dri: int in range(doom_rings.size() - 1, -1, -1):
		if mode != Mode.DUNGEON:
			return
		if dri >= doom_rings.size():
			continue
		var dr_d: Dictionary = doom_rings[dri]
		var prev_r: float = float(dr_d["r"])
		var next_r: float = prev_r + float(dr_d["spd"]) * dt
		dr_d["r"] = next_r
		var d_pl: float = (dr_d["pos"] as Vector2).distance_to(player_pos)
		if not bool(dr_d["hit"]) and d_pl >= prev_r - 18.0 and d_pl <= next_r + 18.0 and roll_timer <= 0.0:
			dr_d["hit"] = true
			if dnd_action.z >= 22.0:
				_play_sfx("dash")
				dmg_texts.append({"pos": player_pos + Vector2(-32.0, -54.0), "txt": "JUMP EVADE!", "col": Color(0.58, 0.96, 1.0), "life": 0.85})
			else:
				player_doom_t = 4.8
				_play_sfx("warn")
				dmg_texts.append({"pos": player_pos + Vector2(-30.0, -48.0), "txt": "파멸 선고! (회피·점프 해제)", "col": Color(0.48, 0.96, 1.0), "life": 1.2})
		if dri < doom_rings.size() and next_r >= float(dr_d["max_r"]):
			doom_rings.remove_at(dri)

	if player_doom_t > 0.0:
		player_doom_t -= dt
		if player_doom_t <= 0.0:
			player_doom_t = 0.0
			_spawn_light_pillar(player_pos, 68.0, Color(0.55, 0.24, 1.0), 0.45)
			_spawn_starburst(player_pos, Color(0.75, 0.36, 1.0), 54.0, 0.25)
			_damage_player(int(roundf(GameState.max_hp * 0.16)), true)
			_show_toast("파멸 공명 폭발! 다음엔 회피(Shift)나 패링으로 해제하세요!", 2.4)

	for sbi: int in range(starbursts.size() - 1, -1, -1):
		starbursts[sbi]["t"] = float(starbursts[sbi]["t"]) - dt
		if float(starbursts[sbi]["t"]) <= 0.0:
			starbursts.remove_at(sbi)

	for mbi: int in range(mega_bursts.size() - 1, -1, -1):
		mega_bursts[mbi]["t"] = float(mega_bursts[mbi]["t"]) + dt
		if float(mega_bursts[mbi]["t"]) >= float(mega_bursts[mbi]["dur"]):
			mega_bursts.remove_at(mbi)

	# ST1 적룡왕 이그니스 거대 그림자 비행 복선 (고퀄리티 실루엣 + 날갯짓 진동 + 낙엽·재 돌풍!)
	if current_stage_idx == 0 and str(room["type"]) != "boss":
		if ignis_flyby_t > 0.0:
			var prev_ig: float = ignis_flyby_t
			ignis_flyby_t = maxf(0.0, ignis_flyby_t - dt)
			var fp_now: float = 1.0 - (ignis_flyby_t / 4.2)
			var beat_prev: int = int(floor((4.2 - prev_ig) * 1.45))
			var beat_now: int = int(floor((4.2 - ignis_flyby_t) * 1.45))
			if beat_now != beat_prev and fp_now > 0.10 and fp_now < 0.88:
				shake_power = maxf(shake_power, 2.2)
				var gust_p: Vector2 = Vector2(lerpf(60.0, ROOM_W - 60.0, fp_now), lerpf(ROOM_H * 0.72, ROOM_H * 0.24, fp_now))
				_spawn_dust_burst(gust_p, 6, Vector2(0.85, -0.45).normalized(), 1.15, Color(0.68, 0.78, 0.56, 0.52))
		else:
			ignis_flyby_cd -= dt
			if ignis_flyby_cd <= 0.0:
				ignis_flyby_t = 4.2
				ignis_flyby_cd = 26.0
				shake_power = maxf(shake_power, 3.2)
				_play_sfx("boss_roar")
				_show_toast("하늘 너머로 거대한 적룡의 날개 그림자가 숲을 가로지릅니다...", 3.4)

	# 도란 3단계 퀘스트 완전 클리어 이스터에그: 일반 던전(보스방 제외) 전투 중 황금 등불 구원 난입!
	if not boss_sample_mode and special_arena_mode == "" and str(room["type"]) != "boss" and not enemies.is_empty():
		if GameState.doran_quest_stage >= 3 and not doran_easter_triggered_in_room:
			doran_combat_elapsed += dt
			var need_aid: bool = (str(room["type"]) == "elite" and doran_combat_elapsed >= 1.2) or (GameState.hp < GameState.max_hp * 0.78) or (doran_combat_elapsed >= 3.8)
			if need_aid:
				doran_easter_triggered_in_room = true
				doran_event_kind = "easter_aid"
				doran_pos = Vector2(clampf(player_pos.x - facing_sign * 64.0, 84.0, ROOM_W - 84.0), clampf(player_pos.y - 24.0, 96.0, ROOM_H - 96.0))
				doran_vel = Vector2.ZERO
				doran_facing = facing_sign
				doran_vis_face = facing_sign
				doran_atk_cd = 0.8
				_play_sfx("fairy")
				_play_sfx("forge_done")
				shake_power = maxf(shake_power, 4.2)
				_spawn_light_pillar(doran_pos, 72.0, Color(1.0, 0.86, 0.34), 0.65)
				_spawn_star_flare(doran_pos, Color(1.0, 0.94, 0.56), 44.0, 0.28)
				_doran_say(DoranQuestDirectorMod.get_rescue_battle_cry(), 4.2)
				_show_toast("등불 기사 도란이 황금 등불과 함께 던전 전투에 합류했습니다!", 3.6)

	# ST3~5 생태계 기믹: 비룡 알 둥지 부화 타이머 (12초 또는 플레이어 120px 접근 시 아기 비룡 부화!)
	for nei: int in range(dragon_egg_nests.size() - 1, -1, -1):
		var nd: Dictionary = dragon_egg_nests[nei]
		if bool(nd["hatched"]):
			continue
		nd["hatch_t"] = float(nd["hatch_t"]) - dt
		var npos: Vector2 = nd["pos"] as Vector2
		if float(nd["hatch_t"]) <= 0.0 or player_pos.distance_to(npos) < 118.0:
			nd["hatched"] = true
			_spawn_enemy("baby_drake", npos, 1.0 + float(current_stage_idx) * 0.35, false)
			_spawn_dust_burst(npos, 8, Vector2.UP, 0.8, Color(1.0, 0.78, 0.42, 0.85))
			_play_sfx("trap")
			_show_toast("비룡 알 둥지가 깨지며 아기 비룡이 부화해 기습합니다!", 2.6)

	for fsi: int in range(room_floor_spikes.size()):
		var fs: Dictionary = room_floor_spikes[fsi]
		fs["hit_cd"] = maxf(0.0, float(fs.get("hit_cd", 0.0)) - dt)
		var cyc_s: float = fmod(anim_clock + float(fs["phase"]), 4.2)
		if cyc_s >= 2.8 and cyc_s <= 3.7 and float(fs["hit_cd"]) <= 0.0:
			var fsp: Vector2 = fs["pos"] as Vector2
			var fsr: float = float(fs["r"])
			if player_pos.distance_to(fsp) < fsr and roll_timer <= 0.0:
				fs["hit_cd"] = 0.85
				_damage_player(10 + current_stage_idx * 4, true)
			for en_sp_i: int in range(enemies.size() - 1, -1, -1):
				if (enemies[en_sp_i]["pos"] as Vector2).distance_to(fsp) < fsr + float(enemies[en_sp_i]["r"]) * 0.5:
					fs["hit_cd"] = 0.70
					_hit_enemy(en_sp_i, 18.0 + float(current_stage_idx) * 8.0, false, false)
					break

	# 역할 역전 '잿빛 군주 소환전': 안개 문 카운트다운 후 도전자 침입!
	if special_arena_mode == "lord_defense":
		if player_vel.length() > 14.0 or swing_anim > 0.0 or roll_timer > 0.0:
			lord_kneel_taunt = false
		if lord_fog_delay > 0.0:
			lord_fog_delay = maxf(0.0, lord_fog_delay - dt)
			if lord_fog_delay <= 0.0:
				var challengers: Array[Dictionary] = GhostBossMod.generate_challenger_wave(lord_defense_round, maxi(1, current_stage_idx))
				for ci_l: int in range(challengers.size()):
					var ch_prof: Dictionary = challengers[ci_l]
					var y_off: float = (float(ci_l) - float(challengers.size() - 1) * 0.5) * 96.0
					_spawn_veil_boss(ch_prof, Vector2(138.0, ROOM_H * 0.5 + y_off), false)
				_play_sfx("portal")
				_play_sfx("boss_roar")
				_spawn_light_pillar(Vector2(105.0, ROOM_H * 0.5), 115.0, Color(1.0, 0.80, 0.30), 0.65)
				shake_power = maxf(shake_power, 6.5)
				var ch_names: Array[String] = []
				for cp_n: Dictionary in challengers:
					ch_names.append(str(cp_n["callsign"]))
				_show_area_banner("안개 문 개방 — 도전자 침입!", "%s 이(가) 당신을 토벌하러 진입했습니다!" % ", ".join(ch_names), Color(1.0, 0.38, 0.24), 3.4)

	if enemies.is_empty() and wave_spawn_left <= 0 and not bool(room["cleared"]) and lord_fog_delay <= 0.0:
		room["cleared"] = true
		# 도란 퀘스트 1단계(위기 구출) 완료 또는 2단계(고대 화로 점화) 안내
		if doran_event_kind == "rescue" and not doran_event_done_in_room and GameState.doran_quest_stage == 0:
			doran_event_done_in_room = true
			GameState.doran_quest_stage = 1
			GameState.add_gold(60)
			GameState.potions = mini(GameState.max_potions, GameState.potions + 1)
			GameState.save_game(true)
			_play_sfx("level_up")
			_play_sfx("fairy")
			_spawn_light_pillar(doran_pos, 64.0, Color(1.0, 0.86, 0.36), 0.65)
			_start_story_seq("doran_quest_1", DoranQuestDirectorMod.get_stage_dialogue(1), true)
		elif doran_event_kind == "brazier" and not doran_event_done_in_room and GameState.doran_quest_stage == 1:
			_doran_say("고맙소! 이제 고대 화로 앞에서 [E] 키로 불씨를 지펴주시게!", 5.0)
		if special_arena_mode == "lord_defense":
			var rew_g: int = 180 + lord_defense_round * 70
			GameState.add_gold(rew_g)
			GameState.add_material("황금 면사포의 조각", 1)
			var first_ld: bool = GameState.record_lord_defense()
			_play_sfx("forge_done")
			_play_sfx("fairy")
			slowmo_timer = maxf(slowmo_timer, 0.22)
			_trigger_impact_juice(0.85, Color(1.0, 0.84, 0.32), 0.26)
			_spawn_light_pillar(player_pos, 115.0, Color(1.0, 0.86, 0.30), 0.65)
			var unlock_s: String = " · 전설 유물 [군주의 황금 두건] 해금!" if first_ld else ""
			_show_area_banner("TARGET DESTROYED — 도전자 격퇴!", "웨이브 %d 방어 성공 · +%dG · [황금 면사포의 조각]%s" % [lord_defense_round, rew_g, unlock_s], Color(1.0, 0.86, 0.32), 3.8)
			_open_lord_result_menu()
		elif special_arena_mode == "veil_duel":
			_play_sfx("forge_done")
			_open_veil_duel_result_menu()
		elif str(room["type"]) == "boss":
			if GameState.ng_plus_level >= 3:
				AchievementI18nMod.unlock("ascension_3")
			if boss_sample_mode:
				boss_sample_clears += 1
				if boss_sample_rush_all and current_stage_idx >= 4:
					GameState.boss_rush_clears += 1
					if GameState.boss_rush_best_sec <= 0.01 or boss_sample_timer < GameState.boss_rush_best_sec:
						GameState.boss_rush_best_sec = boss_sample_timer
					GameState.save_game(true)
					AchievementI18nMod.unlock("boss_rush_clear")
					_play_sfx("boss_rush_fanfare")
				_play_sfx("forge_done")
				_play_sfx("level_up")
				slowmo_timer = maxf(slowmo_timer, 0.25)
				_trigger_impact_juice(0.92, Color(1.0, 0.84, 0.30), 0.28)
				_open_boss_sample_result(true)
			else:
				if GameState.DEMO_MODE and current_stage_idx == 0:
					_show_area_banner("STEAM NEXT FEST DEMO CLEAR!", "제1관문 군주 토벌 완료 — 정식 버전에서 5대 군주와 진 엔딩을 만나세요!", Color(1.0, 0.88, 0.36), 6.0)
				var binfo: Dictionary = BOSS_SIZES[current_stage_idx]
				var solo_cleared: bool = not doran_summoned
				doran_summoned = false
				if solo_cleared:
					var solo_bonus: int = 80 + current_stage_idx * 40
					GameState.add_gold(solo_bonus)
					_show_toast("1:1 단독 군주 토벌 명예 보너스! +%dG 획득!" % solo_bonus, 4.2)
				if finisher_sealed_boss:
					finisher_sealed_boss = false
					boss_tech_count = 0
					boss_brutal_count = 0
					finisher_reason_title = ""
					corpse_carve = {}
				else:
					var drop_pos_b: Vector2 = Vector2(
						clampf(last_boss_death_pos.x, 120.0, ROOM_W - 120.0),
						clampf(last_boss_death_pos.y, 120.0, ROOM_H - 120.0)
					)
					corpse_carve = {
						"pos": drop_pos_b, "left": 1, "timer": 30.0,
						"mat": str(binfo["mat"]), "boss_idx": current_stage_idx, "draw": float(binfo["draw"])
					}
					if current_stage_idx == 4:
						_show_area_banner("고대 적룡왕 토벌 완료", "LEGEND FELLED  ·  불씨 핵에서 [E] 홀드로 최후의 불씨 흡수", Color(1.0, 0.86, 0.30), 4.2)
						_show_toast("적룡왕 이그니스의 불씨 핵이 떠올랐습니다! 다가가 [E]를 1.2초간 꾹 눌러 흡수하세요!", 6.0)
					else:
						_show_area_banner("수호자 토벌 완료", "GREAT ENEMY FELLED  ·  군주의 불씨 핵에서 [E] 홀드 흡수", Color(1.0, 0.84, 0.28), 3.6)
						_show_toast("수호자 토벌 성공! 떠오른 군주의 불씨 핵에 다가가 [E]를 1.2초간 꾹 눌러 전리품을 흡수하세요!", 4.8)
		elif int(room.get("trial_state", 0)) == 1:
			room["trial_state"] = 2
			GameState.add_gold(110)
			GameState.add_permanent_bonus(0.0, 0.0, 0.0, 0.02)
			_spawn_loot_drop(room["trial_pos"] as Vector2, true)
			_play_sfx("forge_done")
			_play_sfx("fairy")
			_trigger_impact_juice(0.75, Color(1.0, 0.82, 0.32), 0.22)
			_show_area_banner("심연의 시련 돌파!", "+110G · 영구 치명타 +2% · 전설 유물 빛기둥 출현!", Color(0.88, 0.48, 1.0), 3.4)
		elif bool(room.get("is_hell_zone", false)) and not bool(room.get("hell_purged", false)):
			room["hell_purged"] = true
			GameState.add_gold(220)
			_add_link_gauge(50.0)
			blood_type = "lord"
			blood_quality = 100
			blood_timer = 45.0
			_spawn_loot_drop(Vector2(ROOM_W * 0.50, ROOM_H * 0.50), true)
			_play_sfx("forge_done")
			_play_sfx("fairy")
			_spawn_light_pillar(player_pos, 108.0, Color(1.0, 0.84, 0.30), 0.62)
			_trigger_impact_juice(0.95, Color(1.0, 0.78, 0.28), 0.28)
			_show_area_banner("지옥 오염 구역 정화 완료!", "HELL PURGED · 전설 유물 출현 · +220G · 군주의 피 100%% 각성!", Color(1.0, 0.86, 0.32), 3.6)
		elif str(room["type"]) == "rescue":
			_show_toast("전투 승리! 갇힌 정찰병 [E]을 구출해 비밀 루트를 열고 주술 제단 [E]을 확인하세요!", 4.2)
		elif bool(room.get("has_ritual", false)):
			_show_toast("전투 승리! 중앙의 빛나는 [주술 제단 E]에서 축복을 고르거나 갈림길 포탈로 이동하세요!", 4.0)
		else:
			_show_toast("전투 승리! 원하는 분기 포탈로 이동(또는 클릭)하세요.")

	if boss_speech_timer > 0.0:
		boss_speech_timer = maxf(0.0, boss_speech_timer - dt)
	if portal_walk_cd > 0.0:
		portal_walk_cd = maxf(0.0, portal_walk_cd - dt)

	# 1번 「불씨 흡수 의식」: 군주의 불씨 핵 근처에서 [E]를 1.2초간 홀드하면 전설 소재×3·골드·유물을 한 번에 흡수!
	if not corpse_carve.is_empty():
		corpse_carve["timer"] = float(corpse_carve["timer"]) - dt
		var cpos: Vector2 = corpse_carve["pos"] as Vector2
		var near_core: bool = player_pos.distance_to(cpos) < 130.0
		if near_core and Input.is_physical_key_pressed(KEY_E) and roll_timer <= 0.0 and active_menu == "":
			ember_absorb_active = true
			if absf(cpos.x - player_pos.x) > 4.0:
				facing_sign = 1.0 if cpos.x >= player_pos.x else -1.0
			player_vel = player_vel.lerp(Vector2.ZERO, 1.0 - exp(-14.0 * dt))
			ember_absorb_prog = clampf(ember_absorb_prog + dt / 1.20, 0.0, 1.0)
			cam_zoom_punch = maxf(cam_zoom_punch, ember_absorb_prog * 0.085)
			shake_power = maxf(shake_power, ember_absorb_prog * 2.8)
			if randf() < 0.65:
				var sp_from: Vector2 = cpos + Vector2(randf_range(-28.0, 28.0), randf_range(-26.0, 14.0))
				var sp_dir: Vector2 = (player_pos - sp_from).normalized()
				_spawn_dust_burst(sp_from, 1, sp_dir, 0.35, Color(1.0, 0.56 + ember_absorb_prog * 0.36, 0.20, 0.88))
			if ember_absorb_prog >= 1.0:
				var mat_got: String = str(corpse_carve["mat"])
				GameState.add_material(mat_got, 3)
				GameState.add_gold(120)
				GameState.heal_hp(roundf(GameState.max_hp * 0.35))
				_add_spirit(2.0)
				_spawn_loot_drop(cpos, true)
				_impulse_squash(Vector2(0.82, 1.26))
				_play_sfx("forge_done")
				_play_sfx("fairy")
				_spawn_slash_ring(player_pos, 225.0, 0.0, true, Color(1.0, 0.72, 0.22), 0.44)
				_spawn_light_pillar(player_pos, 96.0, Color(1.0, 0.84, 0.30), 0.58)
				_spawn_star_flare(player_pos, Color(1.0, 0.92, 0.45), 76.0, 0.42)
				_spawn_hit_sparks(cpos, (player_pos - cpos).normalized(), 22, Color(1.5, 1.15, 0.42))
				_trigger_impact_juice(1.08, Color(1.0, 0.78, 0.24), 0.32)
				dmg_texts.append({
					"pos": player_pos + Vector2(-72.0, -44.0),
					"vel": Vector2(0.0, -70.0),
					"txt": "불씨 흡수 완료! %s ×3" % mat_got,
					"col": Color(1.0, 0.90, 0.36), "size": 22, "life": 1.45, "max_life": 1.45
				})
				_show_area_banner("군주의 불씨 흡수 완료!", "전설 소재 [%s] ×3 · +120G · 체력 회복 · 유물 출현!" % mat_got, Color(1.0, 0.86, 0.28), 3.0)
				corpse_carve = {}
				ember_absorb_prog = 0.0
				ember_absorb_active = false
		else:
			ember_absorb_active = false
			ember_absorb_prog = maxf(0.0, ember_absorb_prog - dt * 1.8)
		if not corpse_carve.is_empty() and float(corpse_carve["timer"]) <= 0.0:
			corpse_carve = {}
			ember_absorb_prog = 0.0
			ember_absorb_active = false
	else:
		ember_absorb_active = false
		ember_absorb_prog = 0.0

	if bool(room["cleared"]) and portal_walk_cd <= 0.0:
		for p: Dictionary in _get_room_exit_portals():
			if str(p.get("gate_kind", "")) == "secret_wall":
				continue
			if player_pos.distance_to(p["pos"] as Vector2) < 54.0:
				_activate_dungeon_portal(p)
				break

func _spawn_loot_drop(pos: Vector2, force_relic: bool = false, source: String = "mob") -> void:
	# 디아블로 / POE 스타일 희소 드랍 & 전 클래스 랜덤 장비(악세사리는 공용)!
	var drop_p: Vector2 = _clamp_to_playable_arena(pos + Vector2(randf_range(-28.0, 28.0), randf_range(-20.0, 20.0)), 22.0, false)
	if force_relic or randf() < 0.26:
		var g_item: Dictionary = GameState.roll_diablo_gear_drop(current_stage_idx + 1, source)
		var g_rar: String = str(g_item.get("rarity", "일반"))
		var g_col: Color = _get_gear_rarity_color(g_rar)
		var req_tag: String = GameState.get_gear_req_short(g_item)
		loot_drops.append({
			"pos": drop_p, "kind": "gear",
			"name": "[%s] %s" % [req_tag, str(g_item.get("name", "장비"))],
			"rarity": g_rar, "col": g_col, "data": g_item, "life": 50.0, "phase": randf_range(0.0, TAU)
		})
	else:
		var roll_o: float = randf()
		if roll_o < 0.24:
			loot_drops.append({"pos": drop_p, "kind": "heal_orb", "name": "생명의 영혼구 (+10% HP)", "rarity": "보급", "col": Color(0.38, 0.96, 0.56), "data": {}, "life": 26.0, "phase": randf_range(0.0, TAU)})
		elif roll_o < 0.82:
			loot_drops.append({"pos": drop_p, "kind": "spirit_orb", "name": "불씨 결정 (+1.2 불씨)", "rarity": "보급", "col": Color(1.0, 0.52, 0.20), "data": {}, "life": 28.0, "phase": randf_range(0.0, TAU)})
		else:
			loot_drops.append({"pos": drop_p, "kind": "potion_drop", "name": "고대 비약 (+1 포션)", "rarity": "희귀", "col": Color(0.42, 0.86, 1.0), "data": {}, "life": 28.0, "phase": randf_range(0.0, TAU)})

func _update_loot_drops(dt: float) -> void:
	for i: int in range(loot_drops.size() - 1, -1, -1):
		var ld: Dictionary = loot_drops[i]
		ld["life"] = float(ld["life"]) - dt
		var lpos: Vector2 = ld["pos"] as Vector2
		if lpos.distance_to(player_pos) <= PLAYER_R + 28.0:
			var lkind: String = str(ld["kind"])
			var lcol: Color = ld["col"] as Color
			_spawn_light_pillar(lpos, 48.0, lcol, 0.42)
			_spawn_star_flare(lpos, lcol, 34.0, 0.26)
			if lkind == "gear":
				var gdata: Dictionary = ld["data"] as Dictionary
				if GameState.inventory_items.size() < 16:
					GameState.inventory_items.append(gdata)
					GameState.save_game()
					_play_sfx("forge_done" if str(gdata.get("rarity", "")) == "전설" else "fairy")
					var req_lbl: String = GameState.get_gear_req_short(gdata)
					dmg_texts.append({"pos": player_pos + Vector2(-46.0, -36.0), "txt": "[%s] %s" % [req_lbl, str(gdata["name"])], "col": lcol, "life": 1.45})
					_show_toast("[%s · %s] 장비 획득: %s  ([I] 가방 입고)" % [str(gdata["rarity"]), GameState.get_gear_req_label(gdata), str(gdata["name"])], 4.2)
				else:
					GameState.add_gold(35)
					_play_sfx("coin_buy")
					_show_toast("가방이 가득 차 [%s]을(를) 35G로 분해했습니다." % str(gdata.get("name", "장비")), 2.6)
			elif lkind == "relic":
				var rdata: Dictionary = ld["data"] as Dictionary
				var dropped_eq: Dictionary = GameState.add_gear_drop_from_relic(
					str(rdata["name"]), str(rdata["rarity"]),
					float(rdata["atk"]), float(rdata["hp"]), float(rdata["def"]), float(rdata["crit"])
				)
				_play_sfx("fairy")
				dmg_texts.append({"pos": player_pos + Vector2(-42.0, -36.0), "txt": "%s 획득!" % str(rdata["name"]), "col": lcol, "life": 1.35})
				var bag_hint: String = "  ([I] 장비창 가방 입고!)" if not dropped_eq.is_empty() else ""
				_show_toast("[%s] 장비 획득: %s%s" % [str(rdata["rarity"]), str(rdata["name"]), bag_hint], 4.0)
			elif lkind == "heal_orb":
				var h_amt: float = roundf(GameState.max_hp * 0.18)
				GameState.heal_hp(h_amt)
				_play_sfx("gem_pick")
				dmg_texts.append({"pos": player_pos + Vector2(0.0, -30.0), "txt": "+%d HP" % int(h_amt), "col": lcol, "life": 0.90})
			elif lkind == "spirit_orb":
				_add_spirit(1.5)
				_play_sfx("gem_pick")
				dmg_texts.append({"pos": player_pos + Vector2(0.0, -30.0), "txt": "불씨 +1.5", "col": lcol, "life": 0.90})
			else:
				GameState.potions = mini(GameState.max_potions + 1, GameState.potions + 1)
				_play_sfx("fairy")
				dmg_texts.append({"pos": player_pos + Vector2(0.0, -30.0), "txt": "포션 +1", "col": lcol, "life": 0.95})
			loot_drops.remove_at(i)
		elif float(ld["life"]) <= 0.0:
			loot_drops.remove_at(i)

func _spawn_xp_gem(pos: Vector2, kind: String, val: int) -> void:
	var scatter: Vector2 = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized() * randf_range(65.0, 155.0)
	xp_gems.append({
		"pos": pos, "vel": scatter, "kind": kind, "val": val,
		"magnet": false, "life": 28.0, "phase": randf_range(0.0, TAU)
	})

func _update_horde_and_objectives(dt: float) -> void:
	run_elapsed_sec += dt
	# 1) 자인언트 슬레이어식 호드 포위 증원 웨이브
	if wave_spawn_left > 0 and enemies.size() < 12:
		wave_spawn_cd -= dt
		if wave_spawn_cd <= 0.0:
			wave_spawn_cd = 1.45
			var batch: int = mini(2, wave_spawn_left)
			var scale_m: float = (1.0 + float(current_stage_idx) * 0.42) * (1.28 if wave_is_elite else 1.0)
			var w_kinds: Array[String] = ["skeleton", "warrior", "mage", "charger"]
			for bi: int in range(batch):
				var ang: float = randf_range(0.0, TAU)
				var rad: float = randf_range(380.0, 520.0)
				var spos: Vector2 = _clamp_to_playable_arena(Vector2(
					player_pos.x + cos(ang) * rad,
					player_pos.y + sin(ang) * rad
				), 24.0, false)
				_spawn_enemy(w_kinds[randi() % w_kinds.size()], spos, scale_m)
				_spawn_dust_burst(spos, 4, Vector2.UP, 1.2, Color(0.45, 0.35, 0.65, 0.55))
				wave_spawn_left -= 1

	# 2) 청록 발광 '룬 포획기' 오브젝티브 링 진행 & 완료 대폭발
	if not capture_ring.is_empty() and not bool(capture_ring["done"]):
		var cr_pos: Vector2 = capture_ring["pos"] as Vector2
		var cr_r: float = float(capture_ring["r"])
		var inside: bool = player_pos.distance_to(cr_pos) <= cr_r
		if not bool(capture_ring["active"]) and inside:
			capture_ring["active"] = true
			_play_sfx("parry")
			_spawn_slash_ring(cr_pos, cr_r, 0.0, true, Color(0.35, 0.96, 1.0), 0.36)
			_show_toast("룬 포획기 가동! 결계 안에서 싸우거나 적을 처치해 영혼을 모으세요!", 3.2)
		elif bool(capture_ring["active"]):
			if inside:
				capture_ring["cur"] = float(capture_ring["cur"]) + dt * 0.65
			if float(capture_ring["cur"]) >= float(capture_ring["goal"]):
				capture_ring["cur"] = float(capture_ring["goal"])
				capture_ring["done"] = true
				_play_sfx("forge_done")
				shake_power = maxf(shake_power, 8.0)
				_spawn_slash_ring(cr_pos, 280.0, 0.0, true, Color(0.35, 0.96, 1.0), 0.42)
				_spawn_light_pillar(cr_pos, 82.0, Color(0.38, 0.96, 1.0), 0.55)
				_spawn_star_flare(cr_pos, Color(0.75, 1.0, 1.0), 66.0, 0.38)
				GameState.add_gold(60)
				for gi: int in range(8):
					_spawn_xp_gem(cr_pos, "xp", 16)
				for ei_c: int in range(enemies.size() - 1, -1, -1):
					var epos_c: Vector2 = enemies[ei_c]["pos"] as Vector2
					if epos_c.distance_to(cr_pos) <= 300.0 + float(enemies[ei_c]["r"]):
						if not bool(enemies[ei_c]["is_boss"]):
							enemies[ei_c]["vel"] = (epos_c - cr_pos).normalized() * 340.0
						_hit_enemy(ei_c, GameState.atk * 2.2, true)
				_show_area_banner("룬 포획 완료!", "청록 충격파 폭발 · +60G · 영혼 소울 젬 대방출!", Color(0.45, 0.98, 1.0), 2.4)

	# 3) 보라색 발광 XP 소울 젬 & 골드 자석 흡입 (레벨업 시 즉시 주술 축복 팝업!)
	var mag_r: float = 240.0 if roll_timer > 0.0 else 165.0
	for i: int in range(xp_gems.size() - 1, -1, -1):
		var gm: Dictionary = xp_gems[i]
		gm["life"] = float(gm["life"]) - dt
		var gpos: Vector2 = gm["pos"] as Vector2
		var gvel: Vector2 = gm["vel"] as Vector2
		var d_p: float = gpos.distance_to(player_pos)
		if d_p < mag_r:
			gm["magnet"] = true
		if bool(gm["magnet"]):
			var to_hero: Vector2 = (player_pos - gpos).normalized() if d_p > 1.0 else Vector2.ZERO
			gvel = gvel.lerp(to_hero * 590.0, 1.0 - exp(-12.0 * dt))
		else:
			gvel = gvel.lerp(Vector2.ZERO, 1.0 - exp(-6.5 * dt))
		gpos += gvel * dt
		gpos.x = clampf(gpos.x, 60.0, ROOM_W - 60.0)
		gpos.y = clampf(gpos.y, 68.0, ROOM_H - 68.0)
		gm["pos"] = gpos
		gm["vel"] = gvel
		if gpos.distance_to(player_pos) < PLAYER_R + 18.0:
			var gkind: String = str(gm["kind"])
			var gval: int = int(gm["val"])
			if gkind == "meat":
				var heal_m: float = maxf(18.0, float(gval))
				GameState.heal_hp(heal_m)
				_play_sfx("eat_food")
				_spawn_star_flare(player_pos + Vector2(0.0, -10.0), Color(0.55, 0.98, 0.56), 28.0, 0.22)
				dmg_texts.append({"pos": player_pos + Vector2(-34.0, -34.0), "txt": "구운 고기 +%d HP" % int(roundf(heal_m)), "col": Color(0.52, 0.98, 0.58), "life": 0.95})
			elif gkind == "gold":
				GameState.add_gold(gval)
				_play_sfx("gem_pick")
				dmg_texts.append({"pos": player_pos + Vector2(randf_range(-16.0, 16.0), -26.0), "txt": "+%dG" % gval, "col": Color(1.0, 0.88, 0.30), "life": 0.65})
			else:
				_play_sfx("gem_pick")
				var leveled_g: bool = GameState.gain_xp(gval)
				if leveled_g:
					_play_sfx("fairy")
					_spawn_light_pillar(player_pos, 64.0, Color(1.0, 0.78, 0.30), 0.44)
					dmg_texts.append({"pos": player_pos + Vector2(-42.0, -52.0), "txt": "LV.%d · SP +2" % GameState.level, "col": Color(1.0, 0.88, 0.38), "size": 20, "life": 1.25, "max_life": 1.25})
					_show_toast("전투 숙련도 상승 — Lv.%d (SP +2 · [U] 무술 수련)" % GameState.level, 3.0)
			xp_gems.remove_at(i)
		elif float(gm["life"]) <= 0.0:
			xp_gems.remove_at(i)
	_update_loot_drops(dt)

func _get_active_auto_skills() -> Array[Dictionary]:
	# D&D 2 아케이드 액션 정체성 유지: 뱀파이어 서바이버즈식 자동 발사 오토스킬 제거!
	return []

func _update_auto_cast_blessings(_dt: float) -> void:
	return

func _fire_auto_blessing(sid: String) -> void:
	if enemies.is_empty():
		return
	var base_d: float = GameState.atk * 1.15
	match sid:
		"ember_ray":
			# 초록색 방사형 직선 레이저 (니드호그 '역병의 광선' 스타일)
			var nearest_idx: int = 0
			var best_d: float = 99999.0
			for i: int in range(enemies.size()):
				var d: float = (enemies[i]["pos"] as Vector2).distance_to(player_pos)
				if d < best_d:
					best_d = d
					nearest_idx = i
			var dir_r: Vector2 = ((enemies[nearest_idx]["pos"] as Vector2) - player_pos).normalized()
			for ang_off: float in [-0.14, 0.14]:
				var rd: Vector2 = dir_r.rotated(ang_off)
				var end_p: Vector2 = player_pos + rd * 390.0
				beam_fx.append({"from": player_pos, "to": end_p, "col": Color(0.30, 0.98, 0.46), "w": 11.0, "life": 0.24, "max_life": 0.24})
				for ei: int in range(enemies.size() - 1, -1, -1):
					var ep: Vector2 = enemies[ei]["pos"] as Vector2
					var proj: float = (ep - player_pos).dot(rd)
					if proj > 0.0 and proj < 395.0:
						var perp_d: float = (ep - (player_pos + rd * proj)).length()
						if perp_d <= float(enemies[ei]["r"]) + 18.0:
							_hit_enemy(ei, base_d * 0.85, false)
		"auto_bolt":
			# 보라색 연쇄 번개 3연타 + '감전' 팝업
			var hits_b: int = 0
			for ei: int in range(enemies.size() - 1, -1, -1):
				var ep: Vector2 = enemies[ei]["pos"] as Vector2
				if ep.distance_to(player_pos) <= 360.0 and hits_b < 3:
					_spawn_lightning_bolt(player_pos, ep, Color(0.76, 0.42, 1.0), 0.28)
					_spawn_star_flare(ep, Color(0.84, 0.56, 1.0), 26.0, 0.20)
					dmg_texts.append({"pos": ep + Vector2(10.0, -34.0), "txt": "감전", "col": Color(0.84, 0.56, 1.0), "life": 0.60})
					_hit_enemy(ei, base_d * 1.15, true)
					hits_b += 1
		"auto_frost":
			# 청록색 원형 서리 파동 + '둔화'
			_spawn_slash_ring(player_pos, 195.0, 0.0, true, Color(0.35, 0.94, 1.0), 0.34)
			for ei: int in range(enemies.size() - 1, -1, -1):
				var ep: Vector2 = enemies[ei]["pos"] as Vector2
				if ep.distance_to(player_pos) <= 200.0 + float(enemies[ei]["r"]):
					enemies[ei]["slow"] = 2.8
					dmg_texts.append({"pos": ep + Vector2(-12.0, -34.0), "txt": "둔화", "col": Color(0.45, 0.96, 1.0), "life": 0.55})
					_hit_enemy(ei, base_d * 0.90, false)
		"auto_fire":
			# 주황/붉은 화염 군집 폭파
			var t_en: Dictionary = enemies[randi() % enemies.size()]
			var tp: Vector2 = t_en["pos"] as Vector2
			_spawn_fx(tp, Color(1.0, 0.40, 0.14), 125.0)
			_spawn_star_flare(tp, Color(1.0, 0.78, 0.28), 38.0, 0.24)
			for ei: int in range(enemies.size() - 1, -1, -1):
				if (enemies[ei]["pos"] as Vector2).distance_to(tp) <= 130.0 + float(enemies[ei]["r"]):
					_hit_enemy(ei, base_d * 1.25, true)
		"auto_holy":
			# 황금 천벌 빛기둥 (가장 강한 적 우선)
			var top_i: int = 0
			var top_hp: float = -1.0
			for i: int in range(enemies.size()):
				if float(enemies[i]["hp"]) > top_hp:
					top_hp = float(enemies[i]["hp"])
					top_i = i
			var hp_pos: Vector2 = enemies[top_i]["pos"] as Vector2
			_spawn_light_pillar(hp_pos, 56.0, Color(1.0, 0.92, 0.42), 0.42)
			for ei: int in range(enemies.size() - 1, -1, -1):
				if (enemies[ei]["pos"] as Vector2).distance_to(hp_pos) <= 105.0 + float(enemies[ei]["r"]):
					_hit_enemy(ei, base_d * 1.35, true)
		"auto_scythe":
			# 혈월 영혼 칼날 회전참
			_spawn_slash_ring(player_pos, 140.0, anim_clock * 3.0, true, Color(0.96, 0.30, 0.44), 0.28)
			for ei: int in range(enemies.size() - 1, -1, -1):
				if (enemies[ei]["pos"] as Vector2).distance_to(player_pos) <= 145.0 + float(enemies[ei]["r"]):
					_hit_enemy(ei, base_d * 0.95, false)

func _get_room_exit_portals() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if rooms.is_empty() or cur_room_idx < 0 or cur_room_idx >= rooms.size():
		return out
	var room: Dictionary = rooms[cur_room_idx]
	if not bool(room["cleared"]):
		return out

	var exits_d: Dictionary = room.get("exits", {}) as Dictionary
	var sc_dir: String = str(room.get("shortcut_dir", ""))
	var sw_dir: String = str(room.get("secret_wall_dir", ""))
	for dk_v: Variant in exits_d.keys():
		var dir_k: String = str(dk_v)
		var tid: int = int(exits_d[dk_v])
		if tid < 0 or tid >= rooms.size():
			continue
		var target_rm: Dictionary = rooms[tid]
		var rtype_t: String = str(target_rm["type"])
		var is_secret_wall: bool = (dir_k == sw_dir and secret_wall_hp > 0)
		var is_shortcut_locked: bool = (dir_k == sc_dir and not shortcut_gate_open)
		var gate_kind: String = "secret_wall" if is_secret_wall else ("shortcut_locked" if is_shortcut_locked else ("boss" if rtype_t == "boss" else ("shortcut_open" if dir_k == sc_dir else "normal")))
		var ppos: Vector2 = _get_dir_gate_pos(dir_k)
		var prect: Rect2 = _get_dir_gate_rect(dir_k)
		var col: Color = Color(0.96, 0.30, 0.24) if rtype_t == "boss" else (Color(0.84, 0.56, 1.0) if rtype_t == "secret" else (Color(1.0, 0.84, 0.36) if dir_k == sc_dir else Color(0.76, 0.86, 0.96)))
		if is_shortcut_locked or is_secret_wall:
			col = Color(0.48, 0.44, 0.56)
		out.append({
			"target_idx": tid,
			"dir": dir_k,
			"gate_kind": gate_kind,
			"pos": ppos,
			"rect": prect,
			"label": str(target_rm["label"]),
			"col": col,
			"locked": is_shortcut_locked or is_secret_wall,
			"is_tavern_return": false
		})

	# 출발방(0번) 서쪽 출구 = 선술집 복귀 / 보스방(11번) 클리어 후 동쪽 출구 = 선술집 귀환
	if cur_room_idx == 0:
		out.append({
			"target_idx": -1,
			"dir": "W",
			"gate_kind": "tavern",
			"pos": _get_dir_gate_pos("W"),
			"rect": _get_dir_gate_rect("W"),
			"label": "선술집 복귀",
			"col": Color(0.60, 0.84, 1.0),
			"locked": false,
			"is_tavern_return": true
		})
	elif str(room["type"]) == "boss":
		out.append({
			"target_idx": -1,
			"dir": "E",
			"gate_kind": "tavern",
			"pos": _get_dir_gate_pos("E"),
			"rect": _get_dir_gate_rect("E"),
			"label": "선술집 귀환",
			"col": Color(1.0, 0.88, 0.38),
			"locked": false,
			"is_tavern_return": true
		})
	return out

func _is_doran_active_in_room() -> bool:
	if mode != Mode.DUNGEON or special_arena_mode != "":
		return false
	if cur_room_idx < 0 or cur_room_idx >= rooms.size():
		return false
	if doran_event_kind != "":
		return true
	return boss_sample_mode and doran_summoned and str(rooms[cur_room_idx]["type"]) == "boss"

func _has_boss_summon_sign_here() -> bool:
	# 보스방 고정 소환 사인 제거 -> 도란 3단계 퀘스트 클리어 시 일반 던전 구원 참전 이스터에그로 승격!
	return false

func _doran_say(line: String, dur: float = 3.2) -> void:
	doran_quote = line
	doran_quote_t = dur

func _update_doran_companion(dt: float) -> void:
	if not _is_doran_active_in_room():
		return
	if doran_quote_t > 0.0:
		doran_quote_t = maxf(0.0, doran_quote_t - dt)
	if doran_atk_anim > 0.0:
		doran_atk_anim = maxf(0.0, doran_atk_anim - dt)
	# 1·2단계 퀘스트 이벤트 중에는 지정된 구출/화로 위치에서 대기하며 플레이어를 바라봄
	if doran_event_kind == "rescue" or doran_event_kind == "brazier":
		doran_vel = Vector2.ZERO
		if absf(player_pos.x - doran_pos.x) > 14.0:
			doran_facing = 1.0 if player_pos.x >= doran_pos.x else -1.0
		doran_vis_face = 1.0 if doran_facing >= 0.0 else -1.0
		return
	var desired_d: Vector2 = _clamp_to_playable_arena(player_pos + Vector2(-facing_sign * 78.0, -34.0 + sin(anim_clock * 2.4) * 8.0), 18.0, false)
	var to_tgt: Vector2 = desired_d - doran_pos
	var d_des_v: Vector2 = to_tgt.normalized() * minf(240.0, to_tgt.length() * 3.2) if to_tgt.length() > 12.0 else Vector2.ZERO
	doran_vel = doran_vel.lerp(d_des_v, 1.0 - exp(-8.5 * dt))
	doran_pos += doran_vel * dt
	if doran_vel.length() > 14.0:
		doran_walk_p += dt * (5.2 + clampf(doran_vel.length() / 42.0, 0.0, 4.8))
		if absf(doran_vel.x) > 14.0:
			doran_facing = 1.0 if doran_vel.x >= 0.0 else -1.0
	doran_vis_face = 1.0 if doran_facing >= 0.0 else -1.0

	# 보스전 위기 시(HP 38% 이하) 등불의 온기 응급 치유 지원 (22초 쿨)
	doran_heal_cd = maxf(0.0, doran_heal_cd - dt)
	if doran_heal_cd <= 0.0 and GameState.hp < GameState.max_hp * 0.38:
		doran_heal_cd = 22.0
		var d_heal: float = roundf(GameState.max_hp * 0.10)
		GameState.heal_hp(d_heal)
		_play_sfx("fairy")
		_spawn_star_flare(player_pos, Color(1.0, 0.88, 0.42), 34.0, 0.24)
		dmg_texts.append({"pos": player_pos + Vector2(0.0, -34.0), "txt": "도란 치유 +%d" % int(d_heal), "col": Color(1.0, 0.92, 0.48), "life": 0.95})
		_doran_say("쓰러지지 마시오! 내 등불의 온기를 받으시오!", 3.2)

	# 보스에게 절제된 황금 불씨 탄 지원 사격
	doran_atk_cd -= dt
	if doran_atk_cd <= 0.0 and not enemies.is_empty():
		doran_atk_cd = 2.45
		var best_i: int = -1
		var best_d: float = 420.0
		if dnd_mouse.marked_enemy_idx >= 0 and dnd_mouse.marked_enemy_idx < enemies.size():
			if (enemies[dnd_mouse.marked_enemy_idx]["pos"] as Vector2).distance_to(doran_pos) <= 560.0:
				best_i = dnd_mouse.marked_enemy_idx
		if best_i < 0:
			for i: int in range(enemies.size()):
				var dd: float = (enemies[i]["pos"] as Vector2).distance_to(doran_pos)
				if dd < best_d:
					best_d = dd
					best_i = i
		if best_i >= 0:
			var tpos_d: Vector2 = enemies[best_i]["pos"] as Vector2
			var ddir: Vector2 = (tpos_d - doran_pos).normalized()
			doran_facing = 1.0 if ddir.x >= 0.0 else -1.0
			doran_atk_anim = 0.40
			projectiles.append({
				"pos": doran_pos + ddir * 16.0, "vel": ddir * 490.0,
				"dmg": maxf(8.0, GameState.atk * 0.40), "crit": false,
				"col": Color(1.0, 0.84, 0.34), "r": 7.0, "life": 1.25, "elem": "holy"
			})
			_spawn_star_flare(doran_pos + ddir * 16.0, Color(1.0, 0.90, 0.45), 14.0, 0.12)

func _enter_ending() -> void:
	mode = Mode.ENDING
	ending_clock = 0.0
	title_ui.visible = false
	prologue_ui.visible = false
	ui_layer.visible = false
	active_menu = ""
	menu_panel.visible = false
	cam.zoom = Vector2.ONE
	cam_cur_zoom = 1.0
	cam.position = Vector2(640.0, 360.0)
	cam.reset_smoothing()
	var hd_snap: Dictionary = _get_hero_dict()
	GhostBossMod.export_player_ghost_snapshot(str(hd_snap["name"]), _get_hero_id(), GameState.level, GameState.atk, GameState.max_hp, "grandmaster")
	GameState.record_clear_time(run_elapsed_sec)
	GameState.save_game()
	_play_bgm("title")
	_play_sfx("forge_done")

func _activate_dungeon_portal(p: Dictionary) -> void:
	var gk: String = str(p.get("gate_kind", "normal"))
	if gk == "secret_wall":
		return
	if bool(p["locked"]):
		_play_sfx("shop_deny")
		portal_walk_cd = 0.65
		if gk == "shortcut_locked":
			_show_toast("잠긴 철창 숏컷 문입니다. 반대편 정예 회랑의 철제 레버를 당겨 개방하세요!", 3.6)
		else:
			_show_toast("봉인된 통로입니다.", 2.6)
		return
	_play_sfx("portal")
	if bool(p["is_tavern_return"]) or int(p["target_idx"]) < 0:
		if str(rooms[cur_room_idx]["type"]) == "boss" and bool(rooms[cur_room_idx]["cleared"]) and not boss_sample_mode:
			if current_stage_idx == 4:
				_enter_ending()
			else:
				_open_stage_clear_screen()
		else:
			_enter_tavern()
	else:
		_enter_room(int(p["target_idx"]), str(p.get("dir", "")))

func _try_click_dungeon_portal() -> bool:
	var room: Dictionary = rooms[cur_room_idx]
	if not bool(room["cleared"]):
		return false
	var mpos: Vector2 = get_global_mouse_position()
	for p: Dictionary in _get_room_exit_portals():
		if (p["rect"] as Rect2).has_point(mpos) or mpos.distance_to(p["pos"] as Vector2) < 42.0:
			_activate_dungeon_portal(p)
			return true
	return false

func _boss_attack(b: Dictionary, to_p: Vector2) -> void:
	var dir: Vector2 = to_p.normalized()
	var bidx: int = int(b.get("boss_idx", 0))
	var bpos: Vector2 = b["pos"] as Vector2
	var b_elem: String = "dark" if bidx == 1 else ("ice" if bidx == 3 else "fire")
	var b_col: Color = Color(0.75, 0.35, 1.0) if bidx == 1 else (Color(0.45, 0.88, 1.0) if bidx == 3 else Color(1.0, 0.35, 0.2))
	var is_p2_b: bool = int(b.get("phase", 1)) >= 2
	if is_p2_b and boss_dual_lasers.size() < 2 and randf() < 0.38:
		# 포켓 아이작(아머드 뮤츠)식 쌍발 교차 붉은 레이저 조준선 -> 고에너지 빔!
		var base_ang: float = dir.angle()
		boss_dual_lasers.append({
			"origin": bpos, "base_ang": base_ang, "spread": 0.58,
			"t": 0.0, "tele": 0.92, "fire_dur": 0.34, "fired": false,
			"dmg": float(b["atk"]) * 1.25, "col": b_col
		})
		_play_sfx("warn")
		_show_toast("보스가 쌍발 교차 레이저를 조준합니다! 사선 밖으로 회피하세요!", 2.2)
		return
	if is_p2_b and doom_rings.size() < 1 and randf() < 0.24:
		# 포켓몬 레조넌스식 확장형 파멸 공명 파동 (적중 시 카운트다운 -> 패링/회피로 해제!)
		doom_rings.append({
			"pos": bpos, "r": 24.0, "max_r": 340.0, "spd": 265.0,
			"col": Color(0.42, 0.92, 1.0), "hit": false
		})
		_play_sfx("magic")
		_show_toast("파멸 공명 파동 전개! 회피/패링으로 저주를 떨쳐내세요!", 2.2)
	for a: float in [-0.25, 0.0, 0.25]:
		enemy_projs.append({
			"pos": b["pos"], "vel": dir.rotated(a) * 280.0,
			"atk": float(b["atk"]), "col": b_col, "r": 9.0, "life": 3.0, "elem": b_elem, "is_boss_proj": true
		})

func _spawn_starburst(pos: Vector2, col: Color, r: float = 42.0, dur: float = 0.20) -> void:
	starbursts.append({"pos": pos, "col": col, "r": r, "t": dur, "max_t": dur, "rot": randf_range(0.0, TAU)})

func _mob_special_skill(e: Dictionary, to_p: Vector2, dist: float) -> void:
	var kind: String = str(e["kind"])
	var epos: Vector2 = e["pos"] as Vector2
	var eatk: float = float(e["atk"])
	if kind == "abyss_stalker" and dist < 380.0:
		# 포켓몬 아레나(스라크 그림자 분신) 차용: 플레이어 주변 4방위 잔상 분신 포위 -> 고속 일섬!
		var base_a: float = anim_clock * 2.0
		for ci_s: int in range(4):
			stalker_clones.append({
				"center": player_pos, "ang": base_a + float(ci_s) * (PI * 0.5),
				"r": 112.0, "t": 0.68, "max_t": 0.68, "col": Color(0.84, 0.30, 1.0),
				"facing": 1.0 if ci_s % 2 == 0 else -1.0
			})
		e["windup"] = 0.52
		e["windup_max"] = 0.52
		e["windup_dir"] = to_p.normalized() if dist > 1.0 else Vector2.LEFT
		e["windup_type"] = "charge"
		_play_sfx("warn")
		return
	elif kind == "rift_weaver" and dist < 460.0:
		# 포켓몬 아레나(뮤츠 염동력 부유 암석 + 영혼 결속 사슬) 차용!
		e["tether_t"] = 2.6
		if enemy_rocks.size() < 5:
			for ri_w: int in range(2):
				var off_r: Vector2 = Vector2(-28.0 + float(ri_w) * 56.0, -24.0)
				enemy_rocks.append({
					"pos": epos + off_r, "lift": 0.0, "delay": 0.55 + float(ri_w) * 0.22,
					"launched": false, "vel": Vector2.ZERO, "dmg": eatk * 1.05,
					"col": Color(0.82, 0.36, 1.0), "life": 2.8
				})
		_spawn_star_flare(epos + Vector2(0.0, -18.0), Color(0.82, 0.36, 1.0), 30.0, 0.22)
		_play_sfx("magic")
		return
	elif kind == "blight_slime" and dist < 400.0:
		# 포켓 아이작(질뻐기) + 포켓 라이벌즈(독 아레나) 차용: 잔류 독안개 구름 + 산성 장판!
		var p_tgt: Vector2 = player_pos + Vector2(randf_range(-42.0, 42.0), randf_range(-34.0, 34.0))
		enemy_zones.append({
			"pos": p_tgt, "kind": "poison_mist", "r": 76.0, "life": 5.8,
			"col": Color(0.44, 0.92, 0.36), "dps": eatk * 0.28, "tick": 0.0
		})
		_spawn_fx(p_tgt, Color(0.55, 0.95, 0.32), 72.0)
		_play_sfx("magic")
		if battle_scars.size() < 48:
			battle_scars.append({"pos": p_tgt, "dir": Vector2.RIGHT, "r": 32.0, "kind": "acid"})
		return
	elif kind == "burrow_wyrm" and dist < 440.0 and float(e.get("burrow_t", 0.0)) <= 0.0:
		# 포켓몬 아레나(롱스톤 구멍파기) + 포켓 라이벌즈(불도즈) 차용: 지하 잠복 -> 분출 강타!
		e["burrow_t"] = 1.15
		e["burrow_target"] = player_pos
		_spawn_dust_burst(epos, 10, Vector2.UP, 0.9, Color(0.65, 0.48, 0.30, 0.88))
		_play_sfx("roll")
		return
	elif kind == "abyss_darkrai" and dist < 460.0:
		# 악몽의 장막 군주(다크라이 모티브): 그림자 점멸 텔레포트 + 확장형 악몽 파동!
		var blink_p: Vector2 = player_pos + Vector2(randf_range(-160.0, 160.0), randf_range(-120.0, 120.0))
		e["pos"] = Vector2(clampf(blink_p.x, 90.0, ROOM_W - 90.0), clampf(blink_p.y, 100.0, ROOM_H - 100.0))
		doom_rings.append({"pos": e["pos"] as Vector2, "r": 22.0, "max_r": 260.0, "spd": 240.0, "col": Color(0.92, 0.24, 0.42), "hit": false})
		_spawn_starburst(e["pos"] as Vector2, Color(0.95, 0.22, 0.36), 44.0, 0.22)
		_play_sfx("magic")
		return
	elif kind == "abyss_behemoth" and dist < 440.0:
		# PoE 2 갑주 심연 베히모스: 대지 짓밟기 지진 충격파 + 전방 육중한 엄니 돌진!
		var bdir: Vector2 = to_p.normalized() if dist > 1.0 else Vector2.LEFT
		telegraphs.append({"pos": epos, "r": 122.0, "t": 0.72, "dmg": float(e["atk"]) * 1.25, "col": Color(1.0, 0.56, 0.16)})
		e["vel"] = bdir * 320.0
		e["cd"] = 3.2
		_play_sfx("boss_roar")
		_spawn_dust_burst(epos + Vector2(0.0, 20.0), 10, -bdir, 1.3, Color(0.92, 0.72, 0.44, 0.85))
		dmg_texts.append({"pos": epos + Vector2(-42.0, -56.0), "txt": "대지 분쇄 돌진!", "col": Color(1.0, 0.68, 0.24), "size": 16, "life": 0.95, "max_life": 0.95})
		return
	elif kind == "solar_sentinel" and dist < 520.0:
		# PoE 2 이미지 7번 시그니처: 성화 수호자 거신의 8발 회전 태양 화염구 방사!
		var s_base: float = (to_p.angle() if dist > 1.0 else 0.0)
		for so_i: int in range(8):
			var so_a: float = s_base + float(so_i - 3.5) * 0.28
			var so_d: Vector2 = Vector2(cos(so_a), sin(so_a))
			enemy_projs.append({"pos": epos + so_d * 24.0, "vel": so_d * 275.0, "atk": float(e["atk"]) * 1.10, "col": Color(1.0, 0.74, 0.20), "r": 11.0, "life": 3.0, "elem": "fire"})
		_spawn_star_flare(epos, Color(1.0, 0.88, 0.34), 56.0, 0.34)
		_spawn_slash_ring(epos, 94.0, s_base, true, Color(1.0, 0.76, 0.22), 0.32)
		e["cd"] = 3.4
		_play_sfx("magic")
		dmg_texts.append({"pos": epos + Vector2(-40.0, -56.0), "txt": "태양 성화 링!", "col": Color(1.0, 0.88, 0.34), "size": 16, "life": 0.95, "max_life": 0.95})
		return
	elif kind == "crimson_archer" and dist < 520.0:
		# 영상 영감 신규 몬스터 [진홍 심연 궁수]: 후방 회피 도약 + 3발 관통 진홍 광휘 화살 콤보 연사!
		var ca_dir: Vector2 = to_p.normalized() if dist > 1.0 else Vector2.LEFT
		for ca_k: int in range(-1, 2):
			var c_shot: Vector2 = ca_dir.rotated(float(ca_k) * 0.16)
			enemy_projs.append({"pos": epos + c_shot * 18.0, "vel": c_shot * 390.0, "atk": eatk * 0.95, "col": Color(1.0, 0.22, 0.28), "r": 8.0, "life": 2.4, "elem": "fire"})
		e["vel"] = -ca_dir * 260.0
		e["atk_anim"] = 0.42
		e["cd"] = 2.6
		_spawn_slash_ring(epos, 58.0, ca_dir.angle(), false, Color(1.0, 0.24, 0.32), 0.24)
		_spawn_star_flare(epos + ca_dir * 16.0, Color(1.0, 0.38, 0.34), 26.0, 0.18)
		_play_sfx("slash")
		return
	elif kind == "stormfire_reaver" and dist < 420.0:
		# 영상 영감 신규 몬스터 [폭풍 화염 약탈자]: 화염+번개 이중 회전 폭풍 돌진 & 충격파 링!
		var sr_dir: Vector2 = to_p.normalized() if dist > 1.0 else Vector2.LEFT
		e["vel"] = sr_dir * 340.0
		e["atk_anim"] = 0.52
		e["cd"] = 3.1
		telegraphs.append({"pos": epos + sr_dir * 68.0, "r": 96.0, "t": 0.56, "dmg": eatk * 1.20, "col": Color(0.86, 0.34, 1.0)})
		_spawn_slash_ring(epos, 108.0, 0.0, true, Color(1.0, 0.44, 0.16), 0.32)
		_spawn_slash_ring(epos, 82.0, PI, true, Color(0.74, 0.42, 1.0), 0.28)
		_spawn_lightning_bolt(epos, player_pos, Color(0.76, 0.48, 1.0), 0.22)
		_play_sfx("magic")
		dmg_texts.append({"pos": epos + Vector2(-42.0, -52.0), "txt": "폭풍 화염 회전!", "col": Color(0.88, 0.56, 1.0), "size": 15, "life": 0.90, "max_life": 0.90})
		return
	elif kind == "ashen_groudon" and dist < 460.0:
		# 용암 대지 거신(그란돈 모티브): 직선 단층 붕괴 3연속 용암 균열!
		var gdir: Vector2 = to_p.normalized() if dist > 1.0 else Vector2.LEFT
		for gi_f: int in range(1, 4):
			var gp_f: Vector2 = epos + gdir * (float(gi_f) * 86.0)
			telegraphs.append({"pos": gp_f, "r": 58.0, "t": 0.42 + float(gi_f) * 0.16, "dmg": eatk * 1.15, "col": Color(1.0, 0.36, 0.12)})
			if battle_scars.size() < 48:
				battle_scars.append({"pos": gp_f, "dir": gdir, "r": 32.0, "kind": "crater"})
		shake_power = maxf(shake_power, 5.5)
		_play_sfx("boss_roar")
		return
	elif kind == "void_giratina" and dist < 480.0 and float(e.get("burrow_t", 0.0)) <= 0.0:
		# 반전 차원의 심연룡(기라티나 모티브): 그림자 차원 잠복 + 6방위 반전 보라 탄막!
		e["burrow_t"] = 0.92
		e["burrow_target"] = player_pos
		for gv_i: int in range(6):
			var gvd: Vector2 = Vector2.RIGHT.rotated(float(gv_i) * (TAU / 6.0))
			enemy_projs.append({"pos": epos + gvd * 18.0, "vel": gvd * 300.0, "atk": eatk, "col": Color(0.76, 0.30, 1.0), "r": 8.5, "life": 2.6, "elem": "dark"})
		_play_sfx("portal")
		return
	elif kind == "corrupt_hero" and dist < 420.0:
		# 리치 로드 소환 타락한 선대 영웅: 3연발 망령 검기 발사!
		var chd: Vector2 = to_p.normalized() if dist > 1.0 else Vector2.LEFT
		for ca: float in [-0.22, 0.0, 0.22]:
			enemy_projs.append({"pos": epos + chd * 18.0, "vel": chd.rotated(ca) * 340.0, "atk": eatk, "col": Color(0.55, 0.96, 0.82), "r": 8.0, "life": 2.4, "elem": "dark"})
		_play_sfx("slash")
		return
	if kind == "charger" and dist < 350.0:
		# 돌진 마수 선딜 예고(바닥 붉은 돌진 궤도 + 웅크림) 후 고속 쇄도!
		e["windup"] = 0.44
		e["windup_max"] = 0.44
		e["windup_dir"] = to_p.normalized() if dist > 1.0 else Vector2.LEFT
		e["windup_type"] = "charge"
		_spawn_dust_burst(epos + Vector2(0.0, 18.0), 4, -to_p.normalized(), 0.7, Color(0.86, 0.74, 0.64, 0.72))
	elif (kind == "mage" or kind == "book_monster") and dist < 440.0:
		if enemy_decoys.size() < 2 and randf() < 0.45:
			# 어둠 분신 미끼 소환
			var offset_d: Vector2 = Vector2(randf_range(-85.0, 85.0), randf_range(-65.0, 65.0))
			enemy_decoys.append({
				"pos": Vector2(clampf(epos.x + offset_d.x, 70.0, ROOM_W - 70.0), clampf(epos.y + offset_d.y, 80.0, ROOM_H - 80.0)),
				"kind": kind, "draw": float(e["draw"]), "col": Color(0.75, 0.35, 1.0),
				"facing": float(e.get("facing", -1.0)), "life": 4.2
			})
			_spawn_steam_plume(epos, 3)
		elif enemy_rocks.size() < 4:
			# 어둠 염동력 부유 암석 1기 투척
			enemy_rocks.append({
				"pos": epos + Vector2(0.0, -18.0), "lift": 0.0, "delay": 0.62,
				"launched": false, "vel": Vector2.ZERO, "dmg": eatk * 1.1,
				"col": Color(0.78, 0.38, 1.0), "life": 2.6
			})
	elif kind == "warrior" and dist < 115.0:
		# 고블린 전사 360도 회전 도끼 베기
		_spawn_slash_ring(epos, 68.0, to_p.angle(), true, Color(1.0, 0.52, 0.28), 0.26)
		_play_sfx("slash")
		if dist < 72.0:
			_damage_player(int(eatk * 1.1), false)

func _trigger_boss_phase2_skill(b: Dictionary) -> void:
	var bidx: int = int(b.get("boss_idx", 0))
	var bpos: Vector2 = b["pos"] as Vector2
	var batk: float = float(b["atk"])
	match bidx:
		0: # 그롬: 4날 광전 회전 도끼 실드
			enemy_shields.append({"boss_idx": bidx, "r": 84.0, "ang": 0.0, "life": 5.5, "dmg": batk * 0.75, "tick": 0.0, "col": Color(1.0, 0.45, 0.18)})
		1: # 리치 로드: 보랏빛 환영 분신 2체 + 저주 장판 + 히든 고문(타락한 선대 영웅 부활 소환!)
			for s: float in [-1.0, 1.0]:
				enemy_decoys.append({"pos": Vector2(clampf(bpos.x - 110.0, 90.0, ROOM_W - 90.0), clampf(bpos.y + s * 115.0, 90.0, ROOM_H - 90.0)), "kind": "boss", "boss_idx": 1, "draw": float(b["draw"]) * 0.88, "col": Color(0.72, 0.35, 1.0), "facing": -1.0, "life": 5.5})
			enemy_zones.append({"pos": player_pos, "kind": "boss_curse", "r": 105.0, "life": 5.0, "col": Color(0.68, 0.25, 0.95), "dps": batk * 0.30, "tick": 0.0})
			var ch_pos: Vector2 = Vector2(clampf(bpos.x - 95.0, 110.0, ROOM_W - 110.0), clampf(bpos.y + 40.0, 110.0, ROOM_H - 110.0))
			_spawn_enemy("corrupt_hero", ch_pos, 1.0 + float(current_stage_idx) * 0.35, false)
			if not GameState.fallen_corpses.is_empty():
				var fc_n: String = str((GameState.fallen_corpses[0] as Dictionary).get("hero_name", "선대 영웅"))
				enemies[enemies.size() - 1]["name"] = "타락한 " + fc_n
			_show_toast("리치 로드의 히든 고문! 쓰러진 선대 영웅이 타락한 해골 영웅으로 부활했습니다!", 3.6)
		2: # 흑기사 다크로드: 4날 칠흑 검기 실드
			enemy_shields.append({"boss_idx": bidx, "r": 92.0, "ang": 0.0, "life": 6.0, "dmg": batk * 0.80, "tick": 0.0, "col": Color(0.95, 0.22, 0.26)})
		3: # 빙결룡 프로스트 와이번: 4날 서리 실드 + 서리 운석 우박 2발
			enemy_shields.append({"boss_idx": bidx, "r": 102.0, "ang": 0.0, "life": 5.5, "dmg": batk * 0.75, "tick": 0.0, "col": Color(0.42, 0.90, 1.0)})
			for mi: int in range(2):
				var mt_p: Vector2 = player_pos + Vector2(randf_range(-110.0, 110.0), randf_range(-85.0, 85.0))
				enemy_meteors.append({"target": mt_p, "start": mt_p + Vector2(180.0, -340.0), "t": -float(mi) * 0.28, "dur": 0.80, "r": 84.0, "dmg": batk * 1.15, "kind": "ice", "col": Color(0.45, 0.92, 1.0)})
		4: # 고대 적룡왕 이그니스: 4날 화염 용권풍 실드 + 심연 메테오 3연속 폭격!
			enemy_shields.append({"boss_idx": bidx, "r": 114.0, "ang": 0.0, "life": 6.0, "dmg": batk * 0.85, "tick": 0.0, "col": Color(1.0, 0.42, 0.12)})
			for mi: int in range(3):
				var mt_p: Vector2 = player_pos + Vector2(randf_range(-140.0, 140.0), randf_range(-100.0, 100.0))
				enemy_meteors.append({"target": mt_p, "start": mt_p + Vector2(200.0, -370.0), "t": -float(mi) * 0.30, "dur": 0.82, "r": 96.0, "dmg": batk * 1.25, "kind": "fire", "col": Color(1.0, 0.40, 0.12)})

func _cast_mega_q_skill(hid: String, mdmg: float, wcol: Color) -> void:
	# 7영웅별 Ω 메가 변신 전용 진화 [Q] 비기!
	_play_sfx("brutal")
	shake_power = maxf(shake_power, 8.6)
	cam_zoom_punch = maxf(cam_zoom_punch, 0.085)
	_trigger_impact_juice(0.95, Color(1.0, 0.86, 0.32), 0.24)
	var hit_cnt_m: int = 0
	var aoe_c: Vector2 = player_pos + aim_dir * 96.0
	var aoe_r: float = 175.0
	match hid:
		"paladin": # Ω 트리플 심판의 성광 (삼각 진형 3연속 태양 광기둥 + 8방위 황금 검기 + HP 10% 회복)
			GameState.heal_hp(roundf(GameState.max_hp * 0.10))
			for pi_m: int in range(3):
				var pang: float = aim_dir.angle() + float(pi_m - 1) * 0.42
				var ppos_m: Vector2 = player_pos + Vector2.RIGHT.rotated(pang) * 112.0
				_spawn_light_pillar(ppos_m, 84.0, Color(1.0, 0.92, 0.42), 0.56)
				_spawn_starburst(ppos_m, Color(1.0, 0.90, 0.36), 54.0, 0.26)
			for k8: int in range(8):
				var d8: Vector2 = Vector2.RIGHT.rotated(float(k8) * (TAU / 8.0))
				projectiles.append({"pos": player_pos + d8 * 24.0, "vel": d8 * 540.0, "dmg": mdmg * 0.48, "crit": true, "col": Color(1.0, 0.90, 0.38), "r": 11.0, "life": 1.1, "elem": "holy", "pierce": 2})
			_show_toast("Ω [메가 비기] 트리플 심판의 성광! 3중 태양 광기둥 + 8방위 검기!", 2.4)
		"berserker": # Ω 지옥 용암 대폭풍 (3중 화염 용권풍 + 8발 용암 분출 + 분화구 + 30% 흡혈)
			aoe_c = player_pos
			aoe_r = 200.0
			_spawn_counter_shield(Color(1.0, 0.34, 0.12), "fire", 96.0, 4.2, mdmg * 0.45)
			_spawn_slash_ring(player_pos, 185.0, 0.0, true, Color(1.0, 0.28, 0.12), 0.40)
			_spawn_slash_ring(player_pos, 136.0, PI * 0.6, true, Color(1.0, 0.84, 0.28), 0.34)
			for k8b: int in range(8):
				var d8b: Vector2 = Vector2.RIGHT.rotated(float(k8b) * (TAU / 8.0))
				projectiles.append({"pos": player_pos + d8b * 26.0, "vel": d8b * 460.0, "dmg": mdmg * 0.46, "crit": true, "col": Color(1.0, 0.42, 0.14), "r": 12.0, "life": 1.0, "elem": "fire"})
			if battle_scars.size() < 48:
				battle_scars.append({"pos": player_pos, "dir": Vector2.RIGHT, "r": 56.0, "kind": "crater"})
			_show_toast("Ω [메가 비기] 지옥 용암 대폭풍! 초대형 3중 용권풍 + 30% 흡혈!", 2.4)
		"cleric": # Ω 대천사의 천벌 성역 (십자 5연속 황금 광기둥 + 적 탄막 전소거 + HP 35% 치유)
			aoe_c = player_pos
			aoe_r = 210.0
			GameState.heal_hp(roundf(GameState.max_hp * 0.35))
			enemy_projs.clear()
			for c_off: Vector2 in [Vector2.ZERO, Vector2(98.0, 0.0), Vector2(-98.0, 0.0), Vector2(0.0, 82.0), Vector2(0.0, -82.0)]:
				_spawn_light_pillar(player_pos + c_off, 72.0, Color(1.0, 0.95, 0.54), 0.56)
			_spawn_floor_zone(player_pos, "sanctuary", 168.0, 6.0, Color(1.0, 0.94, 0.48), 0.0)
			_show_toast("Ω [메가 비기] 대천사의 천벌 성역! 5중 천벌 광기둥 + 탄막 소거 + HP 35% 회복!", 2.4)
		"elf": # Ω 천공 폭풍 9연사 (분신 2체 + 9발 관통 황금 화살 + 연쇄 낙뢰 3연격)
			_spawn_decoy(player_pos + Vector2(0.0, -34.0), "elf", Color(0.50, 1.0, 0.68), 4.6)
			_spawn_decoy(player_pos + Vector2(0.0, 34.0), "elf", Color(1.0, 0.90, 0.42), 4.6)
			for k9: int in range(-4, 5):
				var d9: Vector2 = aim_dir.rotated(float(k9) * 0.11)
				projectiles.append({"pos": player_pos + d9 * 22.0, "vel": d9 * 760.0, "dmg": mdmg * 0.56, "crit": true, "col": Color(1.0, 0.92, 0.42), "r": 11.0, "life": 1.45, "elem": "wind", "arrow": true, "pierce": 3})
			for en_e9: Dictionary in enemies:
				if (en_e9["pos"] as Vector2).distance_to(player_pos) <= 280.0:
					_spawn_lightning_bolt(player_pos, en_e9["pos"] as Vector2, Color(0.62, 1.0, 0.72), 0.34)
			_show_toast("Ω [메가 비기] 천공 폭풍 9연사! 쌍분신 + 9발 관통 광휘 화살!", 2.4)
			return
		"mage": # Ω 오원소 종말 메테오 (3연속 시차 화염·서리·번개 융합 메테오 + 전장 연쇄 벼락!)
			for mi3: int in range(3):
				var mt3: Vector2 = player_pos + aim_dir * (85.0 + float(mi3) * 65.0) + Vector2(0.0, (float(mi3) - 1.0) * 34.0)
				meteors.append({"target": mt3, "start": mt3 + Vector2(-190.0, -360.0), "t": -float(mi3) * 0.14, "dur": 0.42, "r": 145.0, "dmg": mdmg * 0.85, "dps": mdmg * 0.22, "kind": "ice" if mi3 == 1 else "fire"})
			for en_m3: Dictionary in enemies:
				if (en_m3["pos"] as Vector2).distance_to(player_pos) <= 320.0:
					_spawn_lightning_bolt(player_pos, en_m3["pos"] as Vector2, Color(1.0, 0.94, 0.36), 0.36)
			_show_toast("Ω [메가 비기] 오원소 종말 메테오! 3연속 화염·서리 메테오 + 전장 낙뢰!", 2.4)
			return
		"druid": # Ω 원시 신수 합동 강림 (리바이어던 해일 5발 + 불사조 메테오 + 비취 용권풍 동시 해방!)
			aoe_c = player_pos
			aoe_r = 195.0
			_spawn_slash_ring(player_pos, 180.0, 0.0, true, Color(0.35, 0.98, 0.62), 0.38)
			var dtgt: Vector2 = player_pos + aim_dir * 115.0
			meteors.append({"target": dtgt, "start": dtgt + Vector2(-170.0, -340.0), "t": 0.0, "dur": 0.42, "r": 140.0, "dmg": mdmg * 0.95, "dps": 0.0, "kind": "fire"})
			for kd5: int in range(-2, 3):
				var dd5: Vector2 = aim_dir.rotated(float(kd5) * 0.16)
				projectiles.append({"pos": player_pos + dd5 * 22.0, "vel": dd5 * 560.0, "dmg": mdmg * 0.52, "crit": true, "col": Color(0.28, 0.84, 1.0), "r": 11.5, "life": 1.4, "elem": "water", "pierce": 2})
			_show_toast("Ω [메가 비기] 원시 신수 합동 강림! 해일 + 태양 메테오 + 비취 용권풍!", 2.5)
		"necromancer": # Ω 심연 사신 대수확 (12방위 영혼 탄막 + 3연속 영혼 기둥 + 확장 저주 성역)
			aoe_c = player_pos
			aoe_r = 210.0
			_spawn_floor_zone(player_pos, "soul_curse", 175.0, 5.5, Color(0.76, 0.30, 1.0), mdmg * 0.28)
			for np_i: int in range(3):
				var npos_m: Vector2 = player_pos + aim_dir.rotated(float(np_i - 1) * 0.48) * 104.0
				_spawn_light_pillar(npos_m, 72.0, Color(0.76, 0.34, 1.0), 0.52)
			for k12: int in range(12):
				var d12: Vector2 = Vector2.RIGHT.rotated(float(k12) * (TAU / 12.0))
				projectiles.append({"pos": player_pos + d12 * 20.0, "vel": d12 * 520.0, "dmg": mdmg * 0.46, "crit": true, "col": Color(0.84, 0.38, 1.0), "r": 10.5, "life": 1.35, "elem": "dark", "pierce": 1})
			_show_toast("Ω [메가 비기] 심연 사신 대수확! 12방위 사신 탄막 + 3중 영혼 심판!", 2.4)

	_damage_room_props_in_radius(aoe_c, aoe_r)
	for i: int in range(enemies.size() - 1, -1, -1):
		if (enemies[i]["pos"] as Vector2).distance_to(aoe_c) < aoe_r + float(enemies[i]["r"]):
			_hit_enemy(i, mdmg, true, true)
			hit_cnt_m += 1
	if mode == Mode.TAVERN and dummy_pos.distance_to(aoe_c) < aoe_r + 24.0:
		_hit_training_dummy(mdmg, true, true)
	if hid == "berserker" and hit_cnt_m > 0:
		GameState.heal_hp(roundf(minf(GameState.max_hp * 0.32, mdmg * 0.30 * float(hit_cnt_m))))

func _boss_mega_ultimate(b: Dictionary, to_p: Vector2) -> void:
	# 보스 Ω 메가 진화 전용 필살기 (ST1~ST5 각 보스 고유 메가 패턴!)
	var bidx: int = int(b.get("boss_idx", 0))
	var bpos: Vector2 = b["pos"] as Vector2
	var batk: float = float(b["atk"])
	var dir_m: Vector2 = to_p.normalized() if to_p.length() > 1.0 else Vector2.LEFT
	_play_sfx("boss_horn")
	shake_power = maxf(shake_power, 8.8)
	_spawn_mega_burst(bpos, Color(1.0, 0.24, 0.18), false)
	match bidx:
		0: # ST1 그롬: Ω 대지 분쇄 메가 도끼폭풍
			for gi_m: int in range(4):
				var ga_m: float = float(gi_m) * (PI * 0.5) + anim_clock
				telegraphs.append({"pos": player_pos + Vector2(cos(ga_m) * 95.0, sin(ga_m) * 75.0), "r": 66.0, "t": 0.65 + float(gi_m) * 0.12, "dmg": batk * 1.25, "col": Color(1.0, 0.36, 0.16)})
			_show_toast("Ω [메가 필살기] 그롬의 대지 분쇄 도끼폭풍!", 2.4)
		1: # ST2 리치 로드: Ω 영혼 붕괴 메가 파멸진
			doom_rings.append({"pos": bpos, "r": 24.0, "max_r": 420.0, "spd": 265.0, "col": Color(0.76, 0.34, 1.0), "hit": false})
			for li_m: int in range(3):
				telegraphs.append({"pos": player_pos + Vector2(randf_range(-110.0, 110.0), randf_range(-80.0, 80.0)), "r": 62.0, "t": 0.72 + float(li_m) * 0.14, "dmg": batk * 1.20, "col": Color(0.72, 0.28, 1.0)})
			_show_toast("Ω [메가 필살기] 리치 로드의 영혼 붕괴 파멸진!", 2.4)
		2: # ST3 다크로드: Ω 흑요석 심판 쌍발 레이저 + 6연발 검기
			boss_dual_lasers.append({"origin": bpos, "base_ang": dir_m.angle(), "spread": 0.62, "t": 0.0, "tele": 0.90, "fire_dur": 0.36, "fired": false, "dmg": batk * 1.30, "col": Color(1.0, 0.22, 0.24)})
			for dk6: int in range(6):
				var dd6: Vector2 = dir_m.rotated(float(dk6 - 2.5) * 0.18)
				enemy_projs.append({"pos": bpos + dd6 * 24.0, "vel": dd6 * 320.0, "atk": batk, "col": Color(1.0, 0.26, 0.28), "r": 9.5, "life": 2.8, "elem": "dark"})
			_show_toast("Ω [메가 필살기] 다크로드의 흑요석 심판 레이저!", 2.4)
		3: # ST4 서리 와이번: Ω 절대영도 빙하 폭격
			for wi4: int in range(4):
				var wt4: Vector2 = player_pos + Vector2(randf_range(-130.0, 130.0), randf_range(-95.0, 95.0))
				enemy_meteors.append({"target": wt4, "start": wt4 + Vector2(180.0, -340.0), "t": -float(wi4) * 0.18, "dur": 0.78, "r": 88.0, "dmg": batk * 1.25, "kind": "ice", "col": Color(0.42, 0.92, 1.0)})
			_show_toast("Ω [메가 필살기] 서리 와이번의 절대영도 빙하 폭격!", 2.4)
		_: # ST5 적룡왕 이그니스: Ω 종말의 적룡 초신성!
			boss_dual_lasers.append({"origin": bpos, "base_ang": dir_m.angle(), "spread": 0.66, "t": 0.0, "tele": 0.95, "fire_dur": 0.40, "fired": false, "dmg": batk * 1.40, "col": Color(1.0, 0.34, 0.12)})
			for ig4: int in range(4):
				var it4: Vector2 = player_pos + Vector2(randf_range(-160.0, 160.0), randf_range(-110.0, 110.0))
				enemy_meteors.append({"target": it4, "start": it4 + Vector2(200.0, -360.0), "t": -float(ig4) * 0.20, "dur": 0.80, "r": 98.0, "dmg": batk * 1.35, "kind": "fire", "col": Color(1.0, 0.34, 0.12)})
			_show_toast("Ω [메가 필살기] 고대 적룡왕 이그니스 — 종말의 초신성!", 2.8)

func _boss_signature(b: Dictionary, to_p: Vector2) -> void:
	if bool(b.get("mega_evolved", false)):
		var mc_cnt: int = int(b.get("mega_ult_cnt", 0)) + 1
		b["mega_ult_cnt"] = mc_cnt
		if mc_cnt % 2 == 1:
			_boss_mega_ultimate(b, to_p)
			return
	var bidx: int = int(b.get("boss_idx", 0))
	var bpos: Vector2 = b["pos"] as Vector2
	var batk: float = float(b["atk"])
	var is_p2: bool = int(b.get("phase", 1)) >= 2
	if bidx == 4:
		# 고대 적룡왕 이그니스: 7갈래 적룡 브레스 + 화염 운석 메테오 + 화산 암석 염동력 투척
		_play_sfx("boss_roar")
		shake_power = maxf(shake_power, 9.0)
		if bpos.distance_to(player_pos) < 250.0:
			player_pos += (player_pos - bpos).normalized() * 88.0
		var base_dir: Vector2 = to_p.normalized()
		for k: int in range(-3, 4):
			enemy_projs.append({
				"pos": bpos, "vel": base_dir.rotated(float(k) * 0.16) * 320.0,
				"atk": batk * 1.15, "col": Color(1.0, 0.45, 0.1), "r": 11.0, "life": 3.2, "elem": "fire", "is_boss_proj": true
			})
		var m_cnt: int = 3 if is_p2 else 2
		for mi: int in range(m_cnt):
			var mp: Vector2 = player_pos + Vector2(randf_range(-130.0, 130.0), randf_range(-90.0, 90.0))
			mp = Vector2(clampf(mp.x, 90.0, ROOM_W - 90.0), clampf(mp.y, 90.0, ROOM_H - 90.0))
			enemy_meteors.append({"target": mp, "start": mp + Vector2(190.0, -360.0), "t": -float(mi) * 0.28, "dur": 0.82, "r": 92.0, "dmg": batk * 1.2, "kind": "fire", "col": Color(1.0, 0.42, 0.12)})
		for ri: int in range(3):
			var roff: Vector2 = Vector2.RIGHT.rotated(float(ri) * (TAU / 3.0)) * 78.0
			enemy_rocks.append({"pos": bpos + roff, "lift": 0.0, "delay": 0.55 + float(ri) * 0.20, "launched": false, "vel": Vector2.ZERO, "dmg": batk * 0.95, "col": Color(1.0, 0.45, 0.14), "life": 2.8})
	elif bidx == 3:
		# 빙결룡 프로스트 와이번: 직선 빙결 브레스(바닥 빙판 지형 생성!) + 서리 운석
		_play_sfx("boss_roar")
		var dir: Vector2 = to_p.normalized()
		for k: int in range(1, 5):
			var spot: Vector2 = bpos + dir * float(k) * 88.0
			telegraphs.append({"pos": spot, "r": 48.0, "t": 0.65 + float(k) * 0.12, "dmg": batk * 1.15, "col": Color(0.45, 0.88, 1.0)})
			enemy_zones.append({"pos": spot, "kind": "boss_ice", "r": 58.0, "life": 6.5, "col": Color(0.42, 0.90, 1.0), "dps": 0.0, "tick": 0.0})
		if is_p2:
			enemy_meteors.append({"target": player_pos, "start": player_pos + Vector2(170.0, -340.0), "t": 0.0, "dur": 0.80, "r": 86.0, "dmg": batk * 1.15, "kind": "ice", "col": Color(0.45, 0.92, 1.0)})
	elif bidx == 2:
		# 흑기사 다크로드: 흑요석 화염 운석 + 360도 칠흑 검기
		_spawn_slash_ring(bpos, 118.0, to_p.angle(), true, Color(0.95, 0.22, 0.26), 0.34)
		enemy_meteors.append({"target": player_pos, "start": player_pos + Vector2(160.0, -330.0), "t": 0.0, "dur": 0.78, "r": 82.0, "dmg": batk * 1.2, "kind": "fire", "col": Color(0.95, 0.28, 0.22)})
	elif bidx == 1:
		# 마안군주 리치 로드: 보랏빛 환영 분신 + 암흑 운석 낙하
		if enemy_decoys.size() < 2:
			enemy_decoys.append({"pos": Vector2(clampf(bpos.x - 95.0, 80.0, ROOM_W - 80.0), clampf(bpos.y + randf_range(-110.0, 110.0), 80.0, ROOM_H - 80.0)), "kind": "boss", "boss_idx": 1, "draw": float(b["draw"]) * 0.88, "col": Color(0.75, 0.35, 1.0), "facing": -1.0, "life": 5.0})
		enemy_meteors.append({"target": player_pos, "start": player_pos + Vector2(140.0, -320.0), "t": 0.0, "dur": 0.78, "r": 80.0, "dmg": batk * 1.15, "kind": "dark", "col": Color(0.75, 0.32, 1.0)})
	else:
		# 고블린 대군주 그롬: 거대 바위 3기 염동력 투척 + 대지 강타 예고
		telegraphs.append({"pos": player_pos, "r": 64.0, "t": 0.85, "dmg": batk * 1.25, "col": Color(0.95, 0.25, 0.25)})
		for ri: int in range(3 if is_p2 else 2):
			var roff_g: Vector2 = Vector2.RIGHT.rotated(float(ri) * 1.8) * 68.0
			enemy_rocks.append({"pos": bpos + roff_g, "lift": 0.0, "delay": 0.55 + float(ri) * 0.22, "launched": false, "vel": Vector2.ZERO, "dmg": batk * 0.90, "col": Color(0.88, 0.65, 0.32), "life": 2.6})

func _execute_dnd_uppercut() -> void:
	# D&D 2 승룡 어퍼컷 띄우기 (↑ + Z): 주변 적을 공중으로 띄워 점프 공중 콤보 연계!
	dnd_action.launcher_cd = 0.62
	atk_timer = 0.24
	swing_anim = 1.0
	var fdir: Vector2 = Vector2(facing_sign, 0.0)
	swing_dir = fdir
	_play_sfx("sword_heavy")
	_impulse_squash(Vector2(0.80, 1.28))
	_spawn_slash_ring(player_pos + fdir * 28.0 + Vector2(0.0, -18.0), 86.0, -PI * 0.5, false, Color(1.0, 0.86, 0.36), 0.24)
	_spawn_star_flare(player_pos + fdir * 48.0 + Vector2(0.0, -24.0), Color(1.0, 0.92, 0.52), 34.0, 0.20)
	_spawn_hit_sparks(player_pos + fdir * 42.0, Vector2(facing_sign * 0.4, -1.0).normalized(), 12, Color(1.0, 0.88, 0.44))
	if mode == Mode.DUNGEON:
		var air_m: float = 1.0 + (0.30 if GameState.has_khazan_skill("spirit_brutal") else 0.0) + (0.30 if GameState.has_arcana("ember_oath") else 0.0)
		var hit_any: bool = false
		for i: int in range(enemies.size() - 1, -1, -1):
			if i >= enemies.size():
				continue
			var ep: Vector2 = enemies[i]["pos"] as Vector2
			var diff: Vector2 = ep - player_pos
			if diff.length() <= 112.0 + float(enemies[i]["r"]) and (diff.x * facing_sign >= -24.0):
				hit_any = true
				DndActionSystemMod.launch_enemy(enemies[i], 490.0, 1.10)
				_hit_enemy(i, GameState.atk * 1.28 * air_m, false, false)
		if hit_any:
			hitstop_timer = maxf(hitstop_timer, 0.055)
			shake_power = maxf(shake_power, 5.5)
			dmg_texts.append({"pos": player_pos + Vector2(-24.0, -56.0), "txt": "LAUNCH!", "col": Color(1.0, 0.90, 0.42), "life": 0.65, "size": 16})

func _execute_dnd_air_attack() -> void:
	# D&D 2 공중 베기 (점프 중 Z): 체공 유지 + 공중 적 저글링(Air Juggle)!
	if dnd_action.air_attack_cd > 0.0:
		return
	dnd_action.air_attack_cd = 0.22
	dnd_action.vz = maxf(dnd_action.vz, 165.0)
	swing_anim = 1.0
	var fdir: Vector2 = Vector2(facing_sign, 0.0)
	swing_dir = fdir
	_play_sfx("slash")
	_spawn_slash_ring(player_pos + fdir * 26.0 + Vector2(0.0, -dnd_action.z), 84.0, fdir.angle(), false, Color(0.95, 0.86, 0.48), 0.20)
	if mode == Mode.DUNGEON:
		var air_m2: float = 1.0 + (0.30 if GameState.has_khazan_skill("spirit_brutal") else 0.0) + (0.30 if GameState.has_arcana("ember_oath") else 0.0)
		var air_crit: bool = GameState.has_arcana("ember_oath") and randf() < 0.22
		for i: int in range(enemies.size() - 1, -1, -1):
			if i >= enemies.size():
				continue
			var ep: Vector2 = enemies[i]["pos"] as Vector2
			if ep.distance_to(player_pos) <= 110.0 + float(enemies[i]["r"]):
				DndActionSystemMod.launch_enemy(enemies[i], 320.0, 0.85)
				_hit_enemy(i, GameState.atk * 1.15 * air_m2, air_crit, false)

func _execute_dnd_plunge_impact() -> void:
	# D&D 2 급강하 찍기 착지 충격파 (공중 ↓+Z / 드워프 캐논볼 오마주!)
	_play_sfx("land_thump")
	_play_sfx("crit")
	shake_power = maxf(shake_power, 9.5)
	hitstop_timer = maxf(hitstop_timer, 0.065)
	_impulse_squash(Vector2(1.32, 0.72))
	_spawn_dust_burst(player_pos + Vector2(0.0, 12.0), 14, Vector2.UP, 1.45, Color(0.92, 0.84, 0.70, 0.92))
	_spawn_slash_ring(player_pos, 132.0, 0.0, true, Color(1.0, 0.62, 0.22), 0.28)
	_spawn_star_flare(player_pos, Color(1.0, 0.88, 0.40), 46.0, 0.26)
	_spawn_hit_sparks(player_pos, Vector2.UP, 16, Color(1.0, 0.78, 0.34))
	if mode == Mode.DUNGEON:
		var air_m3: float = 1.0 + (0.30 if GameState.has_khazan_skill("spirit_brutal") else 0.0) + (0.30 if GameState.has_arcana("ember_oath") else 0.0)
		for i: int in range(enemies.size() - 1, -1, -1):
			if i >= enemies.size():
				continue
			var ep: Vector2 = enemies[i]["pos"] as Vector2
			if ep.distance_to(player_pos) <= 145.0 + float(enemies[i]["r"]):
				DndActionSystemMod.launch_enemy(enemies[i], 390.0, 1.0)
				_trigger_alchemy_reaction(i, "heavy")
				if i < enemies.size():
					_hit_enemy(i, GameState.atk * 1.65 * air_m3, true, true)

func _execute_dnd_mega_crush() -> void:
	# D&D 2 상징 포위 탈출기 '메가 크러시' (HP 6% 소모, 전방위 무적 폭발 넉백!)
	if dnd_action.mega_crush_cd > 0.0:
		return
	dnd_action.mega_crush_cd = 1.6
	var hp_cost: float = maxf(4.0, roundf(GameState.max_hp * 0.06))
	if GameState.hp > hp_cost + 5.0:
		GameState.hp -= hp_cost
	hurt_invuln = maxf(hurt_invuln, 0.62)
	shake_power = maxf(shake_power, 11.0)
	hitstop_timer = maxf(hitstop_timer, 0.075)
	_play_sfx("chain_impact")
	_spawn_slash_ring(player_pos, 175.0, 0.0, true, Color(1.0, 0.42, 0.18), 0.32)
	_spawn_star_flare(player_pos, Color(1.0, 0.92, 0.48), 58.0, 0.30)
	_spawn_hit_sparks(player_pos, Vector2.UP, 22, Color(1.0, 0.82, 0.36))
	dmg_texts.append({"pos": player_pos + Vector2(-42.0, -58.0), "txt": "MEGA CRUSH!", "col": Color(1.0, 0.84, 0.32), "life": 0.90, "size": 20})
	if mode == Mode.DUNGEON:
		enemy_projs.clear()
		for i: int in range(enemies.size() - 1, -1, -1):
			if i >= enemies.size():
				continue
			var ep: Vector2 = enemies[i]["pos"] as Vector2
			if ep.distance_to(player_pos) <= 195.0 + float(enemies[i]["r"]):
				var push_d: Vector2 = (ep - player_pos).normalized()
				enemies[i]["pos"] = _clamp_to_playable_arena(ep + push_d * 86.0)
				DndActionSystemMod.launch_enemy(enemies[i], 360.0, 1.15)
				_hit_enemy(i, GameState.atk * 1.55, false, false)

func _execute_dnd_ring_use() -> void:
	# D&D 2 링 메뉴 아이템 / 메모라이즈 마법 즉시 발동! ([S] 키 또는 링 클릭)
	dnd_ring.sync_potion_count(GameState.potions, GameState.max_potions)
	var ent: Dictionary = dnd_ring.consume_selected()
	if ent.is_empty():
		_play_sfx("shop_deny")
		_show_toast("선택한 링 아이템/마법의 잔여 횟수가 없습니다! ([A]로 교체 또는 선술집 휴식)" if SettingsManagerMod.language != "en" else "No charges left! Press [A] to switch or rest at Tavern.", 2.2)
		return
	var rid: String = str(ent["id"])
	var ring_m: float = 1.0 + (0.25 * float(GameState.get_khazan_skill_level("spirit_double")))
	var cast_dir: Vector2 = aim_dir if aim_dir.length() > 0.1 else Vector2(facing_sign, 0.0)
	var tgt_pos: Vector2 = get_global_mouse_position() if dnd_mouse.is_mouse_aim_fresh(anim_clock) else _clamp_to_playable_arena(player_pos + cast_dir * 190.0)
	match rid:
		"potion":
			_use_potion()
		"dagger":
			_play_sfx("arrow_volley")
			for dk: int in range(-1, 2):
				var dd: Vector2 = cast_dir.rotated(float(dk) * 0.14)
				projectiles.append({
					"pos": player_pos + dd * 22.0, "vel": dd * 780.0, "dmg": GameState.atk * 1.05 * ring_m,
					"crit": false, "r": 10.0, "col": Color(0.88, 0.94, 1.0), "life": 1.1, "pierce": 2, "kind": "dagger"
				})
			_spawn_star_flare(player_pos + cast_dir * 20.0, Color(0.92, 0.96, 1.0), 22.0, 0.14)
		"oil":
			# D&D 2 최고 인기 아이템 '화염 오일병' -> 바닥 화염 지대 + OIL 원소 프라임!
			_play_sfx("fire_meteor")
			var oil_rad: float = 104.0 * (1.18 if ring_m > 1.05 else 1.0)
			_spawn_fx(tgt_pos, Color(1.0, 0.44, 0.14), oil_rad)
			_spawn_star_flare(tgt_pos, Color(1.0, 0.72, 0.24), 48.0, 0.28)
			_spawn_floor_zone(tgt_pos, "meteor_crater", oil_rad, 4.5, Color(1.0, 0.42, 0.14), GameState.atk * 0.55 * ring_m)
			for oi: int in range(enemies.size() - 1, -1, -1):
				if oi >= enemies.size():
					continue
				if (enemies[oi]["pos"] as Vector2).distance_to(tgt_pos) <= oil_rad + 22.0 + float(enemies[oi]["r"]):
					DndSignatureCombatMod.prime_enemy_element(enemies[oi], "oil", 7.0)
					_hit_enemy(oi, GameState.atk * 1.45 * ring_m, false, false)
			dmg_texts.append({"pos": tgt_pos + Vector2(-38.0, -34.0), "txt": "BURNING OIL!", "col": Color(1.0, 0.56, 0.18), "life": 0.90, "size": 16})
		"holy_water":
			_play_sfx("holy_pillar")
			_spawn_light_pillar(tgt_pos, 96.0, Color(0.55, 0.96, 1.0), 0.52)
			_spawn_star_flare(tgt_pos, Color(0.82, 0.98, 1.0), 52.0, 0.30)
			for hi: int in range(enemies.size() - 1, -1, -1):
				if hi >= enemies.size():
					continue
				if (enemies[hi]["pos"] as Vector2).distance_to(tgt_pos) <= 140.0 + float(enemies[hi]["r"]):
					DndSignatureCombatMod.prime_enemy_element(enemies[hi], "wet", 7.0)
					enemies[hi]["posture"] = maxf(0.0, float(enemies[hi].get("posture", 0.0)) - 55.0)
					_hit_enemy(hi, GameState.atk * 1.85 * ring_m, true, false)
		"thunder_flask":
			_play_sfx("lightning_strike")
			shake_power = maxf(shake_power, 7.5)
			var prev_p: Vector2 = player_pos
			var hits_tf: int = 0
			for ti: int in range(enemies.size() - 1, -1, -1):
				if ti >= enemies.size():
					continue
				var ep_t: Vector2 = enemies[ti]["pos"] as Vector2
				if ep_t.distance_to(tgt_pos) <= 225.0 and hits_tf < 5:
					hits_tf += 1
					_spawn_lightning_bolt(prev_p, ep_t, Color(0.76, 0.58, 1.0), 0.28)
					prev_p = ep_t
					enemies[ti]["stun"] = maxf(float(enemies[ti].get("stun", 0.0)), 1.65)
					_trigger_alchemy_reaction(ti, "lightning")
					if ti < enemies.size():
						_hit_enemy(ti, GameState.atk * 1.50 * ring_m, false, false)
		"fireball":
			_play_sfx("fire_meteor")
			shake_power = maxf(shake_power, 9.5)
			_spawn_slash_ring(tgt_pos, 152.0, 0.0, true, Color(1.0, 0.40, 0.12), 0.32)
			_spawn_star_flare(tgt_pos, Color(1.0, 0.86, 0.32), 62.0, 0.32)
			_spawn_floor_zone(tgt_pos, "meteor_crater", 122.0, 3.8, Color(1.0, 0.38, 0.14), GameState.atk * 0.45 * ring_m)
			for fi_b: int in range(enemies.size() - 1, -1, -1):
				if fi_b >= enemies.size():
					continue
				if (enemies[fi_b]["pos"] as Vector2).distance_to(tgt_pos) <= 165.0 + float(enemies[fi_b]["r"]):
					DndActionSystemMod.launch_enemy(enemies[fi_b], 340.0, 0.90)
					_trigger_alchemy_reaction(fi_b, "fire")
					if fi_b < enemies.size():
						_hit_enemy(fi_b, GameState.atk * 2.45 * ring_m, true, false)
			dmg_texts.append({"pos": tgt_pos + Vector2(-40.0, -48.0), "txt": "FIREBALL!", "col": Color(1.0, 0.64, 0.22), "life": 1.0, "size": 20})
		"chain_lightning":
			_play_sfx("lightning_strike")
			shake_power = maxf(shake_power, 8.5)
			var last_l: Vector2 = player_pos
			var cnt_l: int = 0
			for li_s: int in range(enemies.size() - 1, -1, -1):
				if li_s >= enemies.size():
					continue
				if cnt_l >= 5:
					break
				cnt_l += 1
				var ep_l: Vector2 = enemies[li_s]["pos"] as Vector2
				_spawn_lightning_bolt(last_l, ep_l, Color(0.45, 0.92, 1.0), 0.30)
				_spawn_star_flare(ep_l, Color(0.70, 0.96, 1.0), 38.0, 0.24)
				last_l = ep_l
				_trigger_alchemy_reaction(li_s, "lightning")
				if li_s < enemies.size():
					_hit_enemy(li_s, GameState.atk * 2.10 * ring_m, true, false)
		"ice_storm":
			_play_sfx("ice_shatter")
			_spawn_floor_zone(tgt_pos, "ice", 165.0, 5.2, Color(0.42, 0.94, 1.0), GameState.atk * 0.38 * ring_m)
			_spawn_star_flare(tgt_pos, Color(0.75, 0.98, 1.0), 56.0, 0.30)
			for ii_s: int in range(enemies.size() - 1, -1, -1):
				if ii_s >= enemies.size():
					continue
				if (enemies[ii_s]["pos"] as Vector2).distance_to(tgt_pos) <= 172.0 + float(enemies[ii_s]["r"]):
					DndSignatureCombatMod.prime_enemy_element(enemies[ii_s], "frozen", 6.5)
					enemies[ii_s]["stun"] = maxf(float(enemies[ii_s].get("stun", 0.0)), 2.0)
					_hit_enemy(ii_s, GameState.atk * 1.95 * ring_m, false, false)
		"cure_shield":
			_play_sfx("fairy")
			GameState.heal_hp(roundf(GameState.max_hp * 0.30))
			aegis_shield_t = 5.5
			_spawn_light_pillar(player_pos, 84.0, Color(1.0, 0.94, 0.52), 0.56)
			dmg_texts.append({"pos": player_pos + Vector2(-42.0, -52.0), "txt": "AEGIS WARD!", "col": Color(1.0, 0.94, 0.52), "life": 1.0, "size": 18})
		"meteor_swarm":
			_play_sfx("fire_meteor")
			_play_sfx("boss_horn")
			shake_power = maxf(shake_power, 14.0)
			for mi_s: int in range(6):
				var ma: float = float(mi_s) * (TAU / 6.0)
				var mt_p: Vector2 = _clamp_to_playable_arena(tgt_pos + Vector2(cos(ma), sin(ma)) * 96.0)
				meteors.append({"start": mt_p + Vector2(-140.0, -340.0), "target": mt_p, "t": 0.0, "dur": 0.34 + float(mi_s) * 0.08, "r": 96.0, "dmg": GameState.atk * 2.30 * ring_m, "kind": "fire"})
			dmg_texts.append({"pos": player_pos + Vector2(-58.0, -64.0), "txt": "METEOR SWARM!!", "col": Color(1.0, 0.44, 0.18), "life": 1.2, "size": 22})

func _on_dnd_cache_uncovered(cache: Dictionary) -> void:
	# 드래곤즈 크라운식 숨겨진 배경 보물 마우스 클릭 발굴!
	var cp: Vector2 = cache["pos"] as Vector2
	var ck: String = str(cache.get("kind", "gold_pouch"))
	_play_sfx("coin_buy")
	_spawn_star_flare(cp, Color(1.0, 0.90, 0.42), 36.0, 0.24)
	match ck:
		"oil_stash":
			dnd_ring.add_item_stock("oil", 2)
			_show_toast("숨겨진 보물 발굴! 화염 오일병 +2 획득!", 2.6)
		"dagger_bundle":
			dnd_ring.add_item_stock("dagger", 4)
			_show_toast("숨겨진 보물 발굴! 투척 단검 +4 획득!", 2.6)
		"holy_vial":
			dnd_ring.add_item_stock("holy_water", 1)
			_show_toast("숨겨진 보물 발굴! 축복 성수 +1 획득!", 2.6)
		_:
			var bonus_g: int = 35 + current_stage_idx * 15
			GameState.add_gold(bonus_g)
			for ci_g: int in range(4):
				_spawn_xp_gem(cp + Vector2(randf_range(-24.0, 24.0), randf_range(-16.0, 16.0)), "gold", 8)
			_show_toast("숨겨진 금화 주머니 발굴! +%dG!" % bonus_g, 2.6)

func _call_guild_assist() -> void:
	# 1번 시그니처: 길드 동료 스트라이커 난입 어시스트 ([Tab] / [W])!
	var assist_cd_m: float = 0.75 if GameState.has_khazan_skill("spirit_phantom") else 1.0
	var st: Dictionary = dnd_sig.try_call_assist(player_pos, facing_sign, _get_hero_id(), assist_cd_m)
	if st.is_empty():
		return
	_play_sfx("dash")
	_spawn_star_flare(player_pos + Vector2(-facing_sign * 46.0, -14.0), st["col"] as Color, 32.0, 0.22)

func _on_guild_striker_fire(st: Dictionary) -> void:
	var sid: String = str(st["id"])
	var sp: Vector2 = st["pos"] as Vector2
	var sf: float = float(st["facing"])
	var scol: Color = st["col"] as Color
	var dir_s: Vector2 = Vector2(sf, 0.0)
	match sid:
		"paladin":
			_play_sfx("sword_heavy")
			shake_power = maxf(shake_power, 7.0)
			aegis_shield_t = maxf(aegis_shield_t, 2.5)
			_spawn_slash_ring(sp + dir_s * 42.0, 128.0, dir_s.angle(), false, scol, 0.30)
			for i: int in range(enemies.size() - 1, -1, -1):
				if i >= enemies.size():
					continue
				if (enemies[i]["pos"] as Vector2).distance_to(sp + dir_s * 46.0) <= 145.0 + float(enemies[i]["r"]):
					DndActionSystemMod.launch_enemy(enemies[i], 370.0, 0.85)
					_trigger_alchemy_reaction(i, "heavy")
					if i < enemies.size():
						_hit_enemy(i, GameState.atk * 1.85, true, true)
		"berserker":
			_play_sfx("fire_meteor")
			shake_power = maxf(shake_power, 9.5)
			_spawn_slash_ring(sp + dir_s * 54.0, 148.0, 0.0, true, scol, 0.34)
			_spawn_floor_zone(sp + dir_s * 54.0, "meteor_crater", 112.0, 3.8, scol, GameState.atk * 0.42)
			for i: int in range(enemies.size() - 1, -1, -1):
				if i >= enemies.size():
					continue
				if (enemies[i]["pos"] as Vector2).distance_to(sp + dir_s * 54.0) <= 156.0 + float(enemies[i]["r"]):
					DndSignatureCombatMod.prime_enemy_element(enemies[i], "oil", 6.0)
					_trigger_alchemy_reaction(i, "fire")
					if i < enemies.size():
						_trigger_alchemy_reaction(i, "heavy")
					if i < enemies.size():
						_hit_enemy(i, GameState.atk * 2.15, true, true)
		"cleric":
			_play_sfx("holy_pillar")
			GameState.heal_hp(roundf(GameState.max_hp * 0.12))
			_spawn_light_pillar(sp + dir_s * 36.0, 118.0, scol, 0.52)
			for i: int in range(enemies.size() - 1, -1, -1):
				if i >= enemies.size():
					continue
				if (enemies[i]["pos"] as Vector2).distance_to(sp + dir_s * 36.0) <= 165.0 + float(enemies[i]["r"]):
					DndSignatureCombatMod.prime_enemy_element(enemies[i], "wet", 7.0)
					_hit_enemy(i, GameState.atk * 1.45, false, false)
		"elf":
			_play_sfx("arrow_volley")
			for ai: int in range(-2, 3):
				var ad: Vector2 = Vector2(sf, 0.16 + float(ai) * 0.11).normalized()
				projectiles.append({
					"pos": sp + Vector2(0.0, -48.0), "vel": ad * 820.0, "dmg": GameState.atk * 0.92,
					"crit": false, "r": 11.0, "col": scol, "life": 1.0, "pierce": 2, "kind": "arrow"
				})
		"mage":
			_play_sfx("fire_meteor")
			_play_sfx("lightning_strike")
			var tp_m: Vector2 = _clamp_to_playable_arena(sp + dir_s * 145.0)
			_spawn_slash_ring(tp_m, 146.0, 0.0, true, Color(1.0, 0.45, 0.16), 0.32)
			for i: int in range(enemies.size() - 1, -1, -1):
				if i >= enemies.size():
					continue
				var ep_m: Vector2 = enemies[i]["pos"] as Vector2
				if ep_m.distance_to(tp_m) <= 178.0 + float(enemies[i]["r"]):
					_spawn_lightning_bolt(sp, ep_m, Color(0.65, 0.88, 1.0), 0.28)
					_trigger_alchemy_reaction(i, "fire")
					if i < enemies.size():
						_trigger_alchemy_reaction(i, "lightning")
					if i < enemies.size():
						_hit_enemy(i, GameState.atk * 1.95, true, false)
		"druid":
			_play_sfx("ice_shatter")
			var tp_d: Vector2 = _clamp_to_playable_arena(sp + dir_s * 96.0)
			_spawn_floor_zone(tp_d, "ice", 154.0, 4.5, scol, GameState.atk * 0.34)
			for i: int in range(enemies.size() - 1, -1, -1):
				if i >= enemies.size():
					continue
				if (enemies[i]["pos"] as Vector2).distance_to(tp_d) <= 165.0 + float(enemies[i]["r"]):
					DndSignatureCombatMod.prime_enemy_element(enemies[i], "frozen", 6.5)
					enemies[i]["stun"] = maxf(float(enemies[i].get("stun", 0.0)), 1.8)
					_hit_enemy(i, GameState.atk * 1.65, false, false)
		_:
			_play_sfx("magic")
			var pull_p: Vector2 = _clamp_to_playable_arena(player_pos + dir_s * 92.0)
			_spawn_slash_ring(pull_p, 140.0, 0.0, true, scol, 0.30)
			for i: int in range(enemies.size() - 1, -1, -1):
				if i >= enemies.size():
					continue
				var ep_n: Vector2 = enemies[i]["pos"] as Vector2
				if not bool(enemies[i]["is_boss"]) and ep_n.distance_to(pull_p) <= 260.0:
					enemies[i]["pos"] = _clamp_to_playable_arena(ep_n.lerp(pull_p, 0.72), float(enemies[i]["r"]), false)
					_hit_enemy(i, GameState.atk * 1.35, false, false)

func _execute_tag_swap(slot_idx: int) -> void:
	# 1번 시그니처: 전투 중 실시간 영웅 태그 교대 ([1]/[2] 또는 초상화 클릭)!
	var new_id: String = dnd_sig.try_tag_swap(slot_idx, _get_hero_id())
	if new_id == "":
		return
	var hp_rat: float = clampf(GameState.hp / maxf(1.0, GameState.max_hp), 0.15, 1.0)
	GameState.select_hero(new_id)
	var h_new: Dictionary = _get_hero_dict()
	var rally_hp: float = clampf(hp_rat + 0.04, 0.15, 1.0) * float(h_new["max_hp"])
	h_new["hp"] = roundf(rally_hp)
	GameState.hp = float(h_new["hp"])
	hurt_invuln = maxf(hurt_invuln, 0.45)
	hitstop_timer = maxf(hitstop_timer, 0.06)
	shake_power = maxf(shake_power, 5.5)
	_play_sfx("forge_done")
	var vis_n: Dictionary = HERO_VISUALS.get(new_id, HERO_VISUALS["paladin"]) as Dictionary
	var wcol_n: Color = vis_n["w_col"] as Color
	_spawn_slash_ring(player_pos + Vector2(facing_sign * 34.0, 0.0), 135.0, 0.0, true, wcol_n, 0.30)
	_spawn_star_flare(player_pos, Color(1.0, 0.94, 0.56), 54.0, 0.28)
	_impulse_squash(Vector2(1.24, 0.80))
	for i: int in range(enemies.size() - 1, -1, -1):
		if i >= enemies.size():
			continue
		if (enemies[i]["pos"] as Vector2).distance_to(player_pos) <= 145.0 + float(enemies[i]["r"]):
			DndActionSystemMod.launch_enemy(enemies[i], 280.0, 0.65)
			_hit_enemy(i, GameState.atk * 1.45, true, false)
	dmg_texts.append({"pos": player_pos + Vector2(-56.0, -56.0), "txt": "TAG IN · %s!" % str(h_new["name"]), "col": wcol_n, "life": 1.05, "size": 18})

func _trigger_alchemy_reaction(en_idx: int, incoming_elem: String) -> void:
	# 2번 시그니처: D&D 원소 연금 반응 (지옥불 대화재 · 초전도 연쇄 낙뢰 · 빙결 산산조각)!
	if en_idx < 0 or en_idx >= enemies.size():
		return
	var en: Dictionary = enemies[en_idx]
	var react: String = DndSignatureCombatMod.check_alchemy_reaction(en, incoming_elem)
	if react == "":
		return
	var ep: Vector2 = en["pos"] as Vector2
	match react:
		"inferno":
			_play_sfx("fire_meteor")
			hitstop_timer = maxf(hitstop_timer, 0.075)
			shake_power = maxf(shake_power, 11.0)
			dnd_sig.add_alchemy_wave(ep, Color(1.0, 0.38, 0.12), 195.0)
			_spawn_star_flare(ep, Color(1.0, 0.86, 0.32), 72.0, 0.36)
			dmg_texts.append({"pos": ep + Vector2(-70.0, -64.0), "txt": "지옥불 대화재! INFERNO!", "col": Color(1.0, 0.58, 0.18), "life": 1.25, "size": 21})
			for i: int in range(enemies.size() - 1, -1, -1):
				if i >= enemies.size():
					continue
				if (enemies[i]["pos"] as Vector2).distance_to(ep) <= 195.0 + float(enemies[i]["r"]):
					DndActionSystemMod.launch_enemy(enemies[i], 380.0, 0.95)
					_hit_enemy(i, GameState.atk * 2.25, true, true)
		"superconduct":
			_play_sfx("lightning_strike")
			hitstop_timer = maxf(hitstop_timer, 0.065)
			shake_power = maxf(shake_power, 9.5)
			dnd_sig.add_alchemy_wave(ep, Color(0.56, 0.86, 1.0), 210.0)
			dmg_texts.append({"pos": ep + Vector2(-74.0, -64.0), "txt": "초전도 낙뢰! DEF -40%!", "col": Color(0.62, 0.92, 1.0), "life": 1.25, "size": 21})
			var last_s: Vector2 = ep
			var sc_cnt: int = 0
			for i: int in range(enemies.size() - 1, -1, -1):
				if i >= enemies.size():
					continue
				if sc_cnt >= 5:
					break
				var e_sc: Vector2 = enemies[i]["pos"] as Vector2
				if e_sc.distance_to(ep) <= 270.0:
					sc_cnt += 1
					enemies[i]["def_shred_t"] = 6.5
					_spawn_lightning_bolt(last_s, e_sc, Color(0.72, 0.92, 1.0), 0.34)
					last_s = e_sc
					_hit_enemy(i, GameState.atk * 1.85, true, false)
		"shatter":
			_play_sfx("ice_shatter")
			hitstop_timer = maxf(hitstop_timer, 0.07)
			shake_power = maxf(shake_power, 10.0)
			dnd_sig.add_alchemy_wave(ep, Color(0.55, 0.96, 1.0), 175.0)
			_spawn_hit_sparks(ep, Vector2.UP, 18, Color(0.75, 0.98, 1.0))
			dmg_texts.append({"pos": ep + Vector2(-68.0, -64.0), "txt": "빙결 산산조각! SHATTER!", "col": Color(0.68, 0.98, 1.0), "life": 1.20, "size": 21})
			for i: int in range(enemies.size() - 1, -1, -1):
				if i >= enemies.size():
					continue
				if (enemies[i]["pos"] as Vector2).distance_to(ep) <= 175.0 + float(enemies[i]["r"]):
					_hit_enemy(i, GameState.atk * 2.10, true, true)

func _try_attack() -> void:
	if mode == Mode.DUNGEON and not room_gimmicks.is_empty():
		StageGimmicksMod.try_trigger_gimmicks(room_gimmicks, player_pos + aim_dir * 66.0, 58.0, _on_stage_gimmick_burst)
	if atk_timer > 0.0:
		return
	var h: Dictionary = _get_hero_dict()
	var hid: String = _get_hero_id()
	var vis: Dictionary = HERO_VISUALS.get(hid, HERO_VISUALS["paladin"]) as Dictionary
	combo_step = (combo_step % 3) + 1
	combo_reset_timer = 0.85
	swing_anim = 1.0
	swing_dir = aim_dir
	facing_sign = 1.0 if aim_dir.x >= 0.0 else -1.0
	var stance_cd_m: float = 0.76 if combat_stance == 1 else 1.08
	var stance_atk_m: float = 1.24 if combat_stance == 0 else 0.96
	var blood_atk_m: float = 1.0
	var blood_crit_b: float = 0.0
	if blood_timer > 0.0:
		var bq_scale: float = clampf(float(blood_quality) / 100.0, 0.65, 1.0)
		if blood_type == "warrior":
			blood_atk_m = 1.0 + 0.18 * bq_scale
		elif blood_type == "rogue":
			blood_crit_b = 0.14 * bq_scale
		elif blood_type == "lord":
			blood_atk_m = 1.0 + 0.22 * bq_scale
			blood_crit_b = 0.10 * bq_scale

	# 마운트 앤 블레이드 2식 속도·회전 비례 물리 가속 일격 (질주·회피 직후 전방 속도에 비례해 최대 +28% 피해!)
	var fwd_spd: float = maxf(0.0, player_vel.dot(aim_dir)) + (95.0 if pursuit_strike_timer > 0.95 else 0.0)
	var mom_ratio: float = clampf(fwd_spd / 260.0, 0.0, 1.0)
	var mom_mult: float = 1.0 + (mom_ratio * 0.28 if mom_ratio >= 0.42 else 0.0)
	var is_momentum_hit: bool = (mom_ratio >= 0.72)

	var rush_cd_m: float = 0.58 if dnd_sig.is_ember_rush_active() else 1.0
	var frenzy_cd_m: float = (0.72 if shrine_buff_type == "frenzy" else 1.0) * rush_cd_m
	atk_timer = float(h.get("atk_cd", 0.32)) * frenzy_cd_m

	var relic_atk_m: float = 1.65 if dnd_sig.has_relic_weapon() else 1.0
	var rush_atk_m: float = 1.25 if dnd_sig.is_ember_rush_active() else 1.0
	var base_atk: float = float(h.get("atk", 25.0)) * mom_mult * (1.30 if shrine_buff_type == "frenzy" else 1.0) * relic_atk_m * rush_atk_m
	var has_swift_c: bool = GameState.has_khazan_skill("swift_combo")
	var did_pursuit: bool = (pursuit_strike_timer > 0.0 and GameState.has_khazan_skill("swift_pursuit"))
	if did_pursuit:
		pursuit_strike_timer = 0.0
	var combo3_m: float = 1.72 if has_swift_c else 1.38
	var mult: float = (combo3_m if combo_step == 3 else 1.0) * (1.5 if just_dodge_buff > 0.0 else 1.0) * (1.38 if did_pursuit else 1.0)
	var combo_crit_bonus: float = (0.12 if hit_combo_count >= 10 else 0.0) + (0.15 if dnd_sig.is_ember_rush_active() else 0.0)
	var crit_chance: float = float(h.get("crit", 0.14)) + (0.35 if just_dodge_buff > 0.0 else 0.0) + combo_crit_bonus
	var is_crit: bool = randf() < crit_chance
	var dmg: float = base_atk * mult * (1.75 if is_crit else 1.0)
	if is_momentum_hit:
		var mom_pct: int = int(roundf(mom_ratio * 28.0))
		dmg_texts.append({"pos": player_pos + Vector2(-34.0, -48.0), "vel": Vector2(0.0, -64.0), "txt": "가속 일격 +%d%%" % mom_pct, "col": Color(0.45, 0.96, 1.0), "size": 14, "life": 0.62, "max_life": 0.62})
		_spawn_hit_sparks(player_pos + aim_dir * 18.0, aim_dir, 6, Color(0.55, 1.35, 1.50))

	var is_ranged: bool = (hid == "elf" or hid == "mage" or hid == "necromancer" or (hid == "druid" and GameState.druid_form == 3))
	if is_ranged:
		var col: Color = _get_mage_element_color() if hid == "mage" else (Color(0.45, 0.90, 1.0) if (hid == "druid" and GameState.druid_form == 3) else (vis["w_col"] as Color))
		var elem_tag: String = _get_mage_element_name() if hid == "mage" else ("wind" if hid == "elf" else ("dark" if hid == "necromancer" else "ice"))
		var extra_ph: bool = (phantom_timer > 0.0 and GameState.has_khazan_skill("spirit_phantom"))
		if hid == "elf":
			# 엘프 궁수 카일: 1~2타 초고속 바람 화살 -> 3타 부채꼴 3발 관통 연사!
			_play_sfx("crit" if (combo_step == 3 or did_pursuit) else "slash")
			_impulse_squash(Vector2(0.84, 1.18))
			attack_lunge_vel = (-aim_dir * 95.0) if combo_step == 3 else (-aim_dir * 65.0)
			if combo_step == 3:
				var p_cnt_e: int = 3 if has_swift_c else 2
				for ek_a: int in range(-1, 2):
					var ad_e: Vector2 = aim_dir.rotated(float(ek_a) * 0.16)
					projectiles.append({
						"pos": player_pos + ad_e * 22.0, "vel": ad_e * 760.0,
						"dmg": dmg * 0.72, "crit": is_crit or did_pursuit, "col": Color(0.48, 0.98, 0.68),
						"r": 8.5, "life": 1.35, "elem": "wind", "arrow": true, "pierce": p_cnt_e
					})
				_spawn_star_flare(player_pos + aim_dir * 22.0, Color(0.55, 1.0, 0.75), 26.0, 0.18)
			else:
				projectiles.append({
					"pos": player_pos + aim_dir * 22.0, "vel": aim_dir * (840.0 if did_pursuit else 720.0),
					"dmg": dmg, "crit": is_crit or did_pursuit, "col": col,
					"r": 9.5 if did_pursuit else 7.5, "life": 1.4, "elem": "wind", "arrow": true, "pierce": 3 if did_pursuit else 1
				})
				_spawn_star_flare(player_pos + aim_dir * 22.0, col, 18.0, 0.14)
			if extra_ph:
				var ph_ad: Vector2 = aim_dir.rotated(0.08 if combo_step % 2 == 0 else -0.08)
				projectiles.append({"pos": player_pos + ph_ad * 22.0, "vel": ph_ad * 800.0, "dmg": dmg * 0.65, "crit": true, "col": Color(0.42, 1.0, 0.78), "r": 8.0, "life": 1.3, "elem": "wind", "arrow": true, "pierce": 2})
		elif hid == "mage":
			# 대마법사 리아: 1~2타 5원소 마력탄 -> 3타 대형 원소 공명구 (+스킬 습득 시 3갈래 원소 확산탄!)
			_play_sfx("crit" if combo_step == 3 else "magic")
			_impulse_squash(Vector2(0.86, 1.16))
			attack_lunge_vel = (aim_dir * 120.0) if did_pursuit else (-aim_dir * 52.0)
			if combo_step == 3:
				projectiles.append({
					"pos": player_pos + aim_dir * 24.0, "vel": aim_dir * 540.0,
					"dmg": dmg, "crit": is_crit or did_pursuit, "col": col,
					"r": 13.5, "life": 1.5, "elem": elem_tag, "pierce": 2
				})
				if has_swift_c:
					for mk_a: int in [-1, 1]:
						var md_e: Vector2 = aim_dir.rotated(float(mk_a) * 0.22)
						projectiles.append({"pos": player_pos + md_e * 20.0, "vel": md_e * 580.0, "dmg": dmg * 0.55, "crit": is_crit, "col": col, "r": 8.5, "life": 1.3, "elem": elem_tag})
				_spawn_star_flare(player_pos + aim_dir * 24.0, col, 32.0, 0.22)
			else:
				projectiles.append({
					"pos": player_pos + aim_dir * 22.0, "vel": aim_dir * (660.0 if did_pursuit else 590.0),
					"dmg": dmg, "crit": is_crit or did_pursuit, "col": col,
					"r": 10.0 if did_pursuit else 8.2, "life": 1.4, "elem": elem_tag, "pierce": 2 if did_pursuit else 1
				})
				_spawn_star_flare(player_pos + aim_dir * 22.0, col, 20.0, 0.16)
			if extra_ph:
				projectiles.append({"pos": player_pos + aim_dir.rotated(0.14) * 20.0, "vel": aim_dir.rotated(0.14) * 620.0, "dmg": dmg * 0.62, "crit": true, "col": col, "r": 8.5, "life": 1.3, "elem": elem_tag})
		elif hid == "necromancer":
			# 네크로맨서 릴리스: 근접 사령 낫 참격 + 중거리 영혼 칼날 하이브리드! (3타 360도 사령 낫 수확 + 흡혈)
			_play_sfx("crit" if combo_step == 3 else "slash")
			_impulse_squash(Vector2(1.22, 0.84))
			attack_lunge_vel = aim_dir * (220.0 if did_pursuit else (130.0 if combo_step == 3 else 70.0))
			var sc_reach: float = 112.0 if combo_step == 3 else 92.0
			_spawn_slash_ring(player_pos, sc_reach * 0.86, aim_dir.angle(), combo_step == 3, Color(0.76, 0.38, 1.0), 0.24 if combo_step == 3 else 0.19)
			var n_hits: int = 0
			for ni_a: int in range(enemies.size() - 1, -1, -1):
				var nd_a: Vector2 = (enemies[ni_a]["pos"] as Vector2) - player_pos
				if nd_a.length() <= sc_reach + float(enemies[ni_a]["r"]) and ((combo_step == 3) or nd_a.normalized().dot(aim_dir) > 0.08):
					_hit_enemy(ni_a, dmg * 0.72, is_crit or did_pursuit, combo_step == 3)
					n_hits += 1
			if n_hits > 0 and combo_step == 3:
				GameState.heal_hp(4.0)
			if mode == Mode.TAVERN and dummy_pos.distance_to(player_pos) <= sc_reach + 28.0:
				_hit_training_dummy(dmg * 0.72, is_crit, combo_step == 3)
			projectiles.append({
				"pos": player_pos + aim_dir * 24.0, "vel": aim_dir * 560.0,
				"dmg": dmg * (0.90 if combo_step == 3 else 0.75), "crit": is_crit or did_pursuit,
				"col": Color(0.78, 0.42, 1.0) if combo_step < 3 else Color(0.38, 0.96, 0.76),
				"r": 11.0 if combo_step == 3 else 8.5, "life": 1.15, "elem": "dark", "pierce": 2 if (combo_step == 3 or did_pursuit or extra_ph) else 1
			})
			_spawn_star_flare(player_pos + aim_dir * 24.0, Color(0.80, 0.44, 1.0), 22.0, 0.16)
		else:
			# 대드루이드 노아 (서리비룡 변신 Form 3): 1~2타 서리 브레스탄 -> 3타 3갈래 만년빙 브레스 부채꼴!
			_play_sfx("magic")
			_impulse_squash(Vector2(0.88, 1.15))
			attack_lunge_vel = -aim_dir * 45.0
			if combo_step == 3:
				for dk_a: int in range(-1, 2):
					var dd_e: Vector2 = aim_dir.rotated(float(dk_a) * 0.22)
					projectiles.append({"pos": player_pos + dd_e * 22.0, "vel": dd_e * 610.0, "dmg": dmg * 0.72, "crit": is_crit, "col": Color(0.42, 0.92, 1.0), "r": 9.5, "life": 1.35, "elem": "ice", "pierce": 2})
			else:
				projectiles.append({"pos": player_pos + aim_dir * 22.0, "vel": aim_dir * 600.0, "dmg": dmg, "crit": is_crit or did_pursuit, "col": Color(0.45, 0.92, 1.0), "r": 9.0, "life": 1.35, "elem": "ice"})
			_spawn_star_flare(player_pos + aim_dir * 22.0, Color(0.55, 0.96, 1.0), 22.0, 0.16)
		if did_pursuit:
			dmg_texts.append({"pos": player_pos + Vector2(-24.0, -34.0), "txt": "추격 강타!", "col": col, "size": 15, "life": 0.70, "max_life": 0.70})
	else:
		# 보스 2페이즈(체력 65% 이하) 단 1회 한정 클라이맥스 물리 힘싸움! (일반 몹/멧돼지는 전투 흐름 유지를 위해 발동 금지!)
		if clash_cooldown <= 0.0 and mode == Mode.DUNGEON:
			for ci: int in range(enemies.size()):
				var cen: Dictionary = enemies[ci]
				if bool(cen["is_boss"]) and not bool(cen.get("clash_done", false)) and float(cen["hp"]) <= float(cen["max_hp"]) * 0.65 and (cen["pos"] as Vector2).distance_to(player_pos) < float(cen["r"]) + 76.0 and float(cen["cd"]) < 0.45:
					_start_clash("melee", ci, vis["w_col"] as Color, Color(1.0, 0.36, 0.20))
					return
		_play_sfx("sword_heavy" if (combo_step == 3 or did_pursuit or combat_stance == 0) else "slash")
		var wcol: Color = vis["w_col"] as Color
		if hid == "druid":
			wcol = Color(0.96, 0.68, 0.30) if GameState.druid_form == 2 else Color(0.38, 0.96, 0.56)
		var lunge_stance_m: float = 1.14 if combat_stance == 0 else 1.00
		var base_lunge: float = (175.0 if hid == "berserker" else (190.0 if (hid == "druid" and GameState.druid_form == 1) else 135.0)) * lunge_stance_m
		var c3_lunge: float = (280.0 if hid == "berserker" else (245.0 if hid == "paladin" else 215.0)) * lunge_stance_m
		_impulse_squash(Vector2(1.16, 0.86) if (combo_step == 3 or did_pursuit) else Vector2(1.11, 0.90))
		attack_lunge_vel = aim_dir * (380.0 if did_pursuit else (c3_lunge if combo_step == 3 else base_lunge))
		_spawn_dust_burst(player_pos + Vector2(0.0, 20.0), 7 if (combo_step == 3 or did_pursuit) else 4, -aim_dir, 0.75, Color(0.85, 0.78, 0.70, 0.64))
		var reach: float = float(vis["reach"]) * ((1.34 if has_swift_c else 1.20) if combo_step == 3 else (1.18 if did_pursuit else 1.0)) * (1.08 if combat_stance == 0 else 1.0)
		if did_pursuit:
			dmg_texts.append({"pos": player_pos + Vector2(-24.0, -34.0), "txt": "추격 강타!", "col": wcol, "size": 16, "life": 0.72, "max_life": 0.72})

		# 영웅별 고유 3타 피니시 모션 & 하데스 2식 바닥 마법진 충격파 + 링크 게이지 충전!
		if combo_step == 3:
			var sigil_c: Vector2 = player_pos + aim_dir * 32.0
			_spawn_slash_ring(sigil_c, reach * 0.96, 0.0, true, Color(wcol.r, wcol.g, wcol.b, 0.92), 0.34)
			_spawn_star_flare(sigil_c, Color(1.0, 0.94, 0.72), 38.0, 0.24)
			if mode == Mode.DUNGEON:
				_add_link_gauge(8.0)
			if hid == "paladin":
				# 레온 3타: 황금 성검 전방 심판 관통 찌르기 + 성광 충격파
				beam_fx.append({"from": player_pos + aim_dir * 12.0, "to": player_pos + aim_dir * (reach * 1.25), "col": Color(1.0, 0.90, 0.42), "w": 16.0, "life": 0.22, "max_life": 0.22})
				_spawn_slash_ring(player_pos + aim_dir * 26.0, reach * 0.88, aim_dir.angle(), false, Color(1.0, 0.90, 0.44), 0.26)
			elif hid == "berserker":
				# 토린 3타: 쌍도끼 용암 지면 분쇄 360도 화염 회전참!
				_spawn_slash_ring(player_pos, reach * 0.92, aim_dir.angle(), true, Color(1.0, 0.30, 0.16), 0.28)
				_spawn_fx(player_pos + aim_dir * 28.0, Color(1.0, 0.44, 0.16), reach * 0.78)
			elif hid == "cleric":
				# 세라 3타: 태양 철퇴 성광 링 파동 + 소량 신성 자힐
				_spawn_slash_ring(player_pos, reach * 0.90, 0.0, true, Color(1.0, 0.94, 0.56), 0.28)
				_spawn_light_pillar(player_pos + aim_dir * 24.0, 48.0, Color(1.0, 0.92, 0.48), 0.28)
			else:
				# 노아 3타: 늑대/곰 야성 발톱 회전 할퀴기
				_spawn_slash_ring(player_pos, reach * 0.88, aim_dir.angle(), true, wcol, 0.26)
				_spawn_slash_ring(player_pos + aim_dir * 18.0, reach * 0.72, aim_dir.angle() + 0.5, false, Color(1.0, 0.98, 0.84), 0.20)
			cam_zoom_punch = maxf(cam_zoom_punch, 0.045)
			shake_power = maxf(shake_power, 4.8 if hid == "berserker" else 3.8)
		else:
			var swipe_sign: float = 1.0 if combo_step == 1 else -1.0
			if combat_stance == 0:
				# ⚔ 강공 태세: 1.38배 넓고 묵직한 진홍-황금 중량 충격파 초승달!
				_spawn_slash_ring(player_pos, reach * 1.12, aim_dir.angle() + swipe_sign * 0.14, false, Color(1.0, 0.56, 0.20), 0.24)
				_spawn_slash_ring(player_pos + aim_dir * 12.0, reach * 0.90, aim_dir.angle() + swipe_sign * 0.14, false, wcol, 0.20)
				cam_kick += aim_dir * 6.5
			else:
				# 💨 질풍 태세: 클릭 1번에 시안-보라 X자 2연속 교차 쾌검!
				_spawn_slash_ring(player_pos + aim_dir * 8.0, reach * 0.86, aim_dir.angle() + 0.34, false, Color(0.36, 0.96, 1.0), 0.18)
				_spawn_slash_ring(player_pos + aim_dir * 14.0, reach * 0.82, aim_dir.angle() - 0.34, false, Color(0.76, 0.48, 1.0), 0.18)
				attack_lunge_vel = aim_dir * 260.0
			if hid == "berserker":
				# 광전사 1~2타: 양손 쌍도끼 이중 궤적!
				_spawn_slash_ring(player_pos + aim_dir * 10.0, reach * 0.70, aim_dir.angle() - swipe_sign * 0.22, false, Color(1.0, 0.62, 0.22), 0.16)

		if phantom_timer > 0.0 and (combo_step == 3 or hid == "paladin" or GameState.has_khazan_skill("spirit_phantom")):
			projectiles.append({
				"pos": player_pos + aim_dir * 24.0, "vel": aim_dir * 690.0,
				"dmg": dmg * 0.85, "crit": true, "col": wcol,
				"r": 12.0, "life": 0.95, "elem": "holy" if (hid == "paladin" or hid == "cleric") else "fire", "pierce": 3
			})
		if phantom_timer > 0.0 and hid == "druid" and combo_step == 3:
			_spawn_slash_ring(player_pos, 148.0, 0.0, true, Color(0.45, 0.96, 0.56), 0.30)
			_spawn_fx(player_pos, Color(0.50, 0.98, 0.62), 145.0)
			for di_e: int in range(enemies.size() - 1, -1, -1):
				if (enemies[di_e]["pos"] as Vector2).distance_to(player_pos) <= 152.0 + float(enemies[di_e]["r"]):
					_hit_enemy(di_e, dmg * 0.65, true, false)
		_spawn_fx(player_pos + aim_dir * (reach * 0.50), Color(0.36, 0.96, 1.0) if combat_stance == 1 else wcol, reach * (0.58 if combat_stance == 0 else 0.44))
		_damage_room_props_in_radius(player_pos + aim_dir * (reach * 0.55), reach * 0.55)
		var melee_hits: int = 0
		for i: int in range(enemies.size() - 1, -1, -1):
			var en: Dictionary = enemies[i]
			var d: Vector2 = (en["pos"] as Vector2) - player_pos
			var in_arc: bool = (combo_step == 3) or (d.normalized().dot(aim_dir) > (0.04 if combat_stance == 0 else 0.12))
			if d.length() <= reach * (1.14 if combat_stance == 0 else 1.0) + float(en["r"]) and in_arc:
				if combat_stance == 1:
					# 질풍 태세: 2연속 쾌검 더블 히트!
					_hit_enemy(i, dmg * 0.58, is_crit or did_pursuit, false)
					if i < enemies.size():
						_hit_enemy(i, dmg * 0.50, is_crit, combo_step == 3)
				else:
					_hit_enemy(i, dmg, is_crit or did_pursuit, combo_step == 3 and (has_swift_c or hid == "berserker"))
				melee_hits += 1
		if melee_hits > 0 and combo_step == 3:
			if hid == "berserker":
				GameState.heal_hp(roundf(GameState.max_hp * 0.04))
			elif hid == "cleric":
				GameState.heal_hp(5.0 if has_swift_c else 3.0)
		if mode == Mode.TAVERN:
			var dd: Vector2 = dummy_pos - player_pos
			if dd.length() <= reach + 28.0 and ((combo_step == 3) or dd.normalized().dot(aim_dir) > 0.10):
				_hit_training_dummy(dmg, is_crit, combo_step == 3)
		for edi: int in range(enemy_decoys.size() - 1, -1, -1):
			var ed_m: Vector2 = enemy_decoys[edi]["pos"] as Vector2
			var dm: Vector2 = ed_m - player_pos
			var in_arc_d: bool = (combo_step == 3) or (dm.normalized().dot(aim_dir) > 0.12)
			if dm.length() <= reach + 26.0 and in_arc_d:
				_spawn_steam_plume(ed_m, 5)
				_play_sfx("roll")
				dmg_texts.append({"pos": ed_m + Vector2(0.0, -24.0), "txt": "환영 분신!", "col": Color(0.82, 0.52, 1.0), "life": 0.72})
				enemy_decoys.remove_at(edi)

func _trigger_druid_morph(form_idx: int) -> void:
	var nf: int = clampi(form_idx, 0, 6)
	var prev_tex: Texture2D = _get_player_draw_texture("druid")
	GameState.set_druid_form(nf)
	var f_names_d: Array[String] = [
		"인간 형태(대지 바위)", "늑대 변신(초고속 질풍)", "곰 변신(강철 대지 실드)",
		"서리 비룡(빙결 브레스)", "심해 리바이어던(근원 해일)", "천공 비취 용신(화룡점정)", "태양 불사조(불사 성화)"
	]
	var f_cols_d: Array[Color] = [
		Color(0.45, 0.95, 0.52), Color(0.55, 1.0, 0.72), Color(0.92, 0.72, 0.35),
		Color(0.45, 0.92, 1.0), Color(0.24, 0.72, 1.0), Color(0.32, 0.98, 0.58), Color(1.0, 0.76, 0.24)
	]
	var fc_d: Color = f_cols_d[nf]
	druid_prev_tex = prev_tex
	druid_morph_col = fc_d
	druid_morph_t = druid_morph_dur
	skill_chain_t = 1.85
	skill_chain_label = "변신 연계"
	_impulse_squash(Vector2(1.26, 0.76))
	_spawn_slash_ring(player_pos, 82.0, 0.0, true, fc_d, 0.32)
	_spawn_star_flare(player_pos, fc_d, 40.0, 0.26)
	_spawn_dust_burst(player_pos + Vector2(0.0, 16.0), 8, Vector2.UP, 1.35, Color(fc_d.r, fc_d.g, fc_d.b, 0.78))
	_play_sfx("beast_morph")
	_show_toast("대드루이드 노아 자연 변신: [%s] (%d/7 · [Q] 연계 준비!)" % [f_names_d[nf], nf + 1], 2.4)

func _trigger_skill_chain_impact(pos: Vector2, col: Color, lbl: String = "연계 폭렬") -> void:
	_play_sfx("chain_impact")
	hitstop_timer = maxf(hitstop_timer, 0.062)
	shake_power = maxf(shake_power, 8.6)
	cam_zoom_punch = maxf(cam_zoom_punch, 0.085)
	_spawn_slash_ring(pos, 158.0, aim_dir.angle(), true, col, 0.34)
	_spawn_slash_ring(pos, 114.0, aim_dir.angle() + PI * 0.55, true, Color(1.0, 0.94, 0.58), 0.28)
	_spawn_starburst(pos, col, 64.0, 0.28)
	_spawn_hit_sparks(pos, aim_dir, 18, Color(1.48, 1.24, 0.52))
	if battle_scars.size() < 48:
		battle_scars.append({"pos": pos, "dir": aim_dir, "r": 36.0, "kind": "crater"})
	dmg_texts.append({
		"pos": pos + Vector2(-46.0, -52.0), "vel": Vector2(0.0, -68.0),
		"txt": "%s (+28%%)!" % lbl, "col": Color(1.0, 0.92, 0.40),
		"size": 19, "life": 1.05, "max_life": 1.05
	})

func _execute_omega_attack() -> void:
	# 하데스 2식 오메가(Ω) 차징 강공격: 기력 18 소모 -> 영웅별 고위력 치명타 & 부위파괴 특화 필살기!
	if stamina < 18.0:
		_show_toast("기력이 부족해 오메가 일격을 시전할 수 없습니다! (필요 18)", 1.6)
		return
	stamina = maxf(0.0, stamina - 18.0)
	var h: Dictionary = _get_hero_dict()
	var hid: String = _get_hero_id()
	var vis: Dictionary = HERO_VISUALS.get(hid, HERO_VISUALS["paladin"]) as Dictionary
	var wcol: Color = _get_mage_element_color() if hid == "mage" else (Color(0.45, 0.92, 1.0) if (hid == "druid" and GameState.druid_form == 3) else (vis["w_col"] as Color))
	var oath_m: float = 1.25 if GameState.has_arcana("ember_oath") else 1.0
	var syn_m: float = 1.15 if active_rituals.size() >= 2 else 1.0
	var omega_dmg: float = float(h.get("atk", 25.0)) * 2.35 * oath_m * syn_m * (1.30 if shrine_buff_type == "frenzy" else 1.0)
	swing_anim = 1.0
	swing_dir = aim_dir
	facing_sign = 1.0 if aim_dir.x >= 0.0 else -1.0
	aim_lock_timer = 0.44
	atk_timer = 0.30
	_impulse_squash(Vector2(1.36, 0.72))
	shake_power = maxf(shake_power, 6.2)
	cam_zoom_punch = maxf(cam_zoom_punch, 0.055)
	_play_sfx("crit")

	var is_ranged: bool = (hid == "elf" or hid == "mage" or hid == "necromancer" or (hid == "druid" and GameState.druid_form == 3))
	if is_ranged:
		var elem_tag: String = _get_mage_element_name() if hid == "mage" else ("wind" if hid == "elf" else ("dark" if hid == "necromancer" else "ice"))
		projectiles.append({
			"pos": player_pos + aim_dir * 26.0, "vel": aim_dir * 760.0,
			"dmg": omega_dmg, "crit": true, "col": Color(1.0, 0.76, 0.96).lerp(wcol, 0.55),
			"r": 16.0, "life": 1.45, "elem": elem_tag, "arrow": (hid == "elf"), "pierce": 5, "omega": true
		})
		_spawn_slash_ring(player_pos + aim_dir * 18.0, 76.0, aim_dir.angle(), false, wcol, 0.28)
		_spawn_star_flare(player_pos + aim_dir * 26.0, Color(1.0, 0.85, 0.98), 42.0, 0.26)
		_spawn_steam_plume(player_pos + aim_dir * 22.0, 4)
	else:
		attack_lunge_vel = aim_dir * 270.0
		var reach_o: float = float(vis["reach"]) * 1.62
		var hit_c: Vector2 = player_pos + aim_dir * 52.0
		_spawn_slash_ring(hit_c, reach_o * 0.86, aim_dir.angle(), true, wcol, 0.34)
		_spawn_slash_ring(hit_c, reach_o * 0.62, aim_dir.angle() + PI, true, Color(1.0, 0.86, 0.96), 0.28)
		_spawn_star_flare(hit_c, wcol, 48.0, 0.28)
		_spawn_fx(hit_c, wcol, reach_o * 0.95)
		_spawn_dust_burst(player_pos + Vector2(0.0, 20.0), 8, -aim_dir, 0.85, Color(0.92, 0.84, 0.72, 0.72))
		_damage_room_props_in_radius(hit_c, reach_o * 0.85)
		for i: int in range(enemies.size() - 1, -1, -1):
			var en: Dictionary = enemies[i]
			if (en["pos"] as Vector2).distance_to(hit_c) <= reach_o + float(en["r"]):
				_hit_enemy(i, omega_dmg, true, true)
		if mode == Mode.TAVERN and dummy_pos.distance_to(hit_c) <= reach_o + 32.0:
			_hit_training_dummy(omega_dmg, true, true)
	dmg_texts.append({"pos": player_pos + Vector2(0.0, -34.0), "txt": "Ω 오메가 일격!", "col": Color(1.0, 0.78, 0.98), "life": 0.85})

func _cast_q_skill() -> void:
	if q_timer > 0.0:
		return
	var h: Dictionary = _get_hero_dict()
	var hid: String = _get_hero_id()
	var vis: Dictionary = HERO_VISUALS.get(hid, HERO_VISUALS["paladin"]) as Dictionary
	var wcol: Color = _get_mage_element_color() if hid == "mage" else (vis["w_col"] as Color)
	var blood_q_cd_m: float = 0.75 if (blood_timer > 0.0 and (blood_type == "scholar" or blood_type == "lord")) else 1.0
	var blood_q_dmg_m: float = 1.22 if (blood_timer > 0.0 and (blood_type == "scholar" or blood_type == "lord")) else 1.0
	var antler_cd_m: float = 0.80 if GameState.has_unique_mod("antler_haste") else 1.0
	var surge_cd_mult: float = (0.85 if active_rituals.has("arcane_surge") else 1.0) * (0.80 if GameState.has_arcana("twin_covenant") else 1.0) * blood_q_cd_m * antler_cd_m
	if GameState.has_unique_mod("solar_q_orbs"):
		_trigger_poe_solar_orbs(player_pos, 6, GameState.atk * 0.95)
	var surge_dmg_mult: float = (1.35 if active_rituals.has("arcane_surge") else 1.0) * blood_q_dmg_m
	q_timer = 2.6 if mode == Mode.TAVERN else float(h.get("q_cd", 5.5)) * surge_cd_mult
	if mode == Mode.DUNGEON:
		_add_link_gauge(10.0)
	# 영웅·속성별 전용 스킬 임팩트 사운드 분기!
	match hid:
		"paladin":
			_play_sfx("holy_pillar")
			_play_sfx("sword_heavy")
		"berserker":
			_play_sfx("fire_meteor")
			_play_sfx("sword_heavy")
		"cleric":
			_play_sfx("holy_pillar")
		"elf":
			_play_sfx("arrow_volley")
		"necromancer":
			_play_sfx("dark_explode")
		"druid":
			if GameState.druid_form == 3:
				_play_sfx("ice_shatter")
			elif GameState.druid_form == 6:
				_play_sfx("fire_meteor")
			else:
				_play_sfx("beast_morph")
		"mage":
			if mage_element == 0:
				_play_sfx("fire_meteor")
			elif mage_element == 1:
				_play_sfx("ice_shatter")
			elif mage_element == 3:
				_play_sfx("lightning_strike")
			else:
				_play_sfx("magic")
		_:
			_play_sfx("magic")
	_impulse_squash(Vector2(1.32, 0.74))
	shake_power = maxf(shake_power, 5.8)
	cam_zoom_punch = maxf(cam_zoom_punch, 0.05)
	var dmg: float = float(h.get("atk", 25.0)) * 2.8 * GameState.get_q_dmg_multiplier() * surge_dmg_mult
	# 영상 영감 [연계 콤보 폭렬 (CHAIN IMPACT)]: 회피/변신/원소전환/3타 직후 [Q] 시전 시 +28% 폭렬 임팩트!
	if skill_chain_t > 0.0:
		dmg *= 1.28
		var clbl: String = skill_chain_label if skill_chain_label != "" else "연계 폭렬"
		skill_chain_t = 0.0
		skill_chain_label = ""
		_trigger_skill_chain_impact(player_pos + aim_dir * 42.0, wcol, clbl)

	# 보스 2페이즈(체력 65% 이하) 단 1회 한정 마법 빔 힘싸움!
	if clash_cooldown <= 0.0 and mode == Mode.DUNGEON and not enemy_projs.is_empty():
		for bi: int in range(enemies.size()):
			if bool(enemies[bi]["is_boss"]) and not bool(enemies[bi].get("clash_done", false)) and float(enemies[bi]["hp"]) <= float(enemies[bi]["max_hp"]) * 0.65:
				var b_col_c: Color = Color(0.45, 0.88, 1.0) if current_stage_idx == 3 else (Color(0.75, 0.35, 1.0) if current_stage_idx == 1 else Color(1.0, 0.42, 0.14))
				enemy_projs.clear()
				_start_clash("beam", bi, wcol, b_col_c)
				return

	# 메가 변신/불씨 점화 중 [Q] -> 7영웅별 전용 'Ω 메가 진화 비기' 자동 해방!
	if phantom_timer > 0.0:
		_cast_mega_q_skill(hid, dmg * (1.50 if true_seventh_active else 1.32), wcol)
		return

	if hid == "mage":
		var target_c: Vector2 = player_pos + aim_dir * 105.0
		# 대마법사 리아 원안 컨셉 [5원소 융합 토네이도]: 원소 전환 직후 [Q] 시전 시 이전 원소+현재 원소 융합 소용돌이!
		if mage_fusion_window > 0.0 and mage_prev_element >= 0 and mage_prev_element != mage_element:
			mage_fusion_window = 0.0
			var fusion_c: Vector2 = target_c
			_spawn_slash_ring(fusion_c, 185.0, 0.0, true, wcol, 0.44)
			_spawn_slash_ring(fusion_c, 138.0, PI * 0.7, true, Color(1.0, 0.88, 0.36), 0.38)
			_spawn_light_pillar(fusion_c, 84.0, wcol, 0.48)
			_spawn_starburst(fusion_c, Color(1.0, 0.95, 0.56), 66.0, 0.30)
			for ei_f: int in range(enemies.size() - 1, -1, -1):
				var ep_f: Vector2 = enemies[ei_f]["pos"] as Vector2
				if ep_f.distance_to(fusion_c) <= 215.0 + float(enemies[ei_f]["r"]):
					if not bool(enemies[ei_f]["is_boss"]):
						enemies[ei_f]["vel"] = (fusion_c - ep_f).normalized() * 260.0
					_spawn_lightning_bolt(fusion_c, ep_f, wcol, 0.28)
					_hit_enemy(ei_f, dmg * 1.18, true, true)
			_show_toast("5원소 융합 토네이도 발동! 주변 적 흡입 + 이중 원소 폭렬!", 2.6)
		var aoe_center: Vector2 = target_c
		var aoe_r: float = 130.0
		match mage_element:
			0: # 화염: 하늘에서 내리꽂히는 운석 메테오 + 착탄 용암 크레이터
				meteors.append({
					"target": target_c,
					"start": target_c + Vector2(-190.0, -360.0),
					"t": 0.0,
					"dur": 0.44,
					"r": 132.0,
					"dmg": dmg * 1.15,
					"dps": dmg * 0.32,
					"kind": "fire"
				})
				_play_sfx("magic")
				_show_toast("심연의 운석 메테오 영창!", 1.8)
				return
			1: # 빙결: 스케이팅 빙판 지형 생성 (아군 이속+35%, 적 감속-45%)
				aoe_center = player_pos + aim_dir * 90.0
				_spawn_floor_zone(aoe_center, "ice", 128.0, 6.5, Color(0.42, 0.92, 1.0), 0.0)
				_spawn_slash_ring(aoe_center, 128.0, aim_dir.angle(), true, Color(0.55, 0.96, 1.0), 0.30)
				_spawn_star_flare(aoe_center, Color(0.75, 0.98, 1.0), 46.0, 0.28)
				for en_ice: Dictionary in enemies:
					if (en_ice["pos"] as Vector2).distance_to(aoe_center) < 135.0 + float(en_ice["r"]):
						en_ice["slow"] = 3.2
				_show_toast("냉동 빙판 생성! 위에서 이동속도 +35% 스케이팅 가속!", 2.4)
			2: # 물: 4날 물 소용돌이 카운터 실드 (화염 탄막 요격 + 증기 기둥!)
				aoe_center = player_pos
				_spawn_counter_shield(Color(0.28, 0.78, 1.0), "water", 78.0, 3.6, dmg * 0.40)
				_spawn_slash_ring(player_pos, 106.0, 0.0, true, Color(0.35, 0.85, 1.0), 0.30)
				_spawn_steam_plume(player_pos, 5)
				_show_toast("4날 물 소용돌이 카운터 실드 전개! 적 탄막을 요격합니다!", 2.4)
			3: # 번개: 광역 연쇄 전격 링 + 다중 낙뢰 체인
				aoe_center = player_pos
				aoe_r = 185.0
				_spawn_slash_ring(player_pos, 175.0, 0.0, true, Color(1.0, 0.92, 0.30), 0.34)
				_spawn_star_flare(player_pos, Color(1.0, 0.95, 0.42), 56.0, 0.30)
				var chained: int = 0
				for en_l: Dictionary in enemies:
					var el_pos: Vector2 = en_l["pos"] as Vector2
					if el_pos.distance_to(player_pos) <= aoe_r + float(en_l["r"]):
						_spawn_lightning_bolt(player_pos, el_pos, Color(1.0, 0.95, 0.38), 0.32)
						_spawn_star_flare(el_pos, Color(1.0, 0.96, 0.55), 32.0, 0.22)
						chained += 1
				if chained == 0:
					for bi: int in range(5):
						var bdir: Vector2 = Vector2.RIGHT.rotated(aim_dir.angle() + float(bi) * (TAU / 5.0))
						_spawn_lightning_bolt(player_pos, player_pos + bdir * 145.0, Color(1.0, 0.95, 0.38), 0.30)
				_show_toast("연쇄 전격 방출! 주변 적들에게 벼락이 내리꽂힙니다!", 2.0)
			4: # 바람: 염동력 부유 바위 4개 소환 후 조준 폭격!
				aoe_center = player_pos
				_spawn_levitated_rocks(4, dmg * 0.58, Color(0.62, 0.95, 0.78))
				_spawn_slash_ring(player_pos, 112.0, 0.0, true, Color(0.55, 0.96, 0.72), 0.28)
				_show_toast("염동력 바위 4기 부양! 조준 방향으로 순차 폭격!", 2.2)
		_damage_room_props_in_radius(aoe_center, aoe_r)
		for i: int in range(enemies.size() - 1, -1, -1):
			if (enemies[i]["pos"] as Vector2).distance_to(aoe_center) < aoe_r + float(enemies[i]["r"]):
				_hit_enemy(i, dmg * 0.78, true)
		return

	if hid == "elf":
		# 카일: 바람 분신 미끼 배치 + 5발 관통 광휘 화살 부채꼴 연사 + 누적된 [광휘 표식] 일괄 공명 폭파!
		_spawn_decoy(player_pos, "elf", Color(0.50, 0.98, 0.65), 4.2)
		_spawn_slash_ring(player_pos, 86.0, aim_dir.angle(), false, wcol, 0.24)
		_spawn_star_flare(player_pos + aim_dir * 20.0, wcol, 30.0, 0.22)
		for k: int in range(-2, 3):
			var dir_k: Vector2 = aim_dir.rotated(float(k) * 0.14)
			projectiles.append({
				"pos": player_pos + dir_k * 20.0, "vel": dir_k * 690.0, "dmg": dmg * 0.62,
				"crit": true, "col": wcol, "r": 10.0, "life": 1.35, "elem": "wind", "arrow": true, "pierce": 2
			})
		var det_cnt_k: int = 0
		for ei_k: int in range(enemies.size() - 1, -1, -1):
			var mk_k: int = int(enemies[ei_k].get("radiant_marks", 0))
			if mk_k > 0:
				var mp_k: Vector2 = enemies[ei_k]["pos"] as Vector2
				enemies[ei_k]["radiant_marks"] = 0
				det_cnt_k += mk_k
				_spawn_slash_ring(mp_k, 86.0 + float(mk_k) * 18.0, 0.0, true, Color(0.56, 1.0, 0.72), 0.28)
				_spawn_starburst(mp_k, Color(1.0, 0.96, 0.56), 44.0, 0.22)
				_hit_enemy(ei_k, dmg * (0.42 * float(mk_k)), true, mk_k >= 3)
		if det_cnt_k > 0:
			_show_toast("광휘 공명 폭파! 표식 %d중첩 일괄 기폭 + 5연사!" % det_cnt_k, 2.4)
		else:
			_show_toast("광휘 공명! 바람 분신 배치 + 관통 광휘 화살 5연사!", 2.0)
		return
	if hid == "necromancer":
		# 릴리스: 영혼 분신 미끼 + 해골 망령 2기 소환 + 시체 폭발(Corpse Explosion) + 저주 장판 + 6방위 탄막!
		_spawn_decoy(player_pos, "necromancer", Color(0.75, 0.42, 1.0), 4.5)
		necro_wraiths_t = 8.5
		necro_wraith_cd = 0.25
		_spawn_light_pillar(player_pos, 64.0, Color(0.72, 0.34, 1.0), 0.46)
		_spawn_floor_zone(player_pos, "soul_curse", 125.0, 4.4, Color(0.72, 0.32, 1.0), dmg * 0.24)
		_spawn_slash_ring(player_pos, 122.0, aim_dir.angle(), true, wcol, 0.34)
		_spawn_star_flare(player_pos, wcol, 42.0, 0.28)
		for k: int in range(6):
			var dir_n: Vector2 = Vector2.RIGHT.rotated(float(k) * (TAU / 6.0) + aim_dir.angle())
			projectiles.append({"pos": player_pos + dir_n * 18.0, "vel": dir_n * 480.0, "dmg": dmg * 0.60, "crit": true, "col": wcol, "r": 9.5, "life": 1.3, "elem": "dark"})
		var ce_cnt: int = 0
		for nci_q: int in range(necro_corpses.size() - 1, -1, -1):
			var cp_q: Vector2 = necro_corpses[nci_q]["pos"] as Vector2
			if cp_q.distance_to(player_pos) <= 460.0:
				ce_cnt += 1
				_spawn_slash_ring(cp_q, 128.0, 0.0, true, Color(0.78, 0.36, 1.0), 0.34)
				_spawn_light_pillar(cp_q, 54.0, Color(0.45, 0.98, 0.84), 0.38)
				_spawn_starburst(cp_q, Color(0.84, 0.48, 1.0), 50.0, 0.24)
				for ei_ce: int in range(enemies.size() - 1, -1, -1):
					if (enemies[ei_ce]["pos"] as Vector2).distance_to(cp_q) <= 132.0 + float(enemies[ei_ce]["r"]):
						_hit_enemy(ei_ce, dmg * 0.72, true, false)
				necro_corpses.remove_at(nci_q)
		if ce_cnt > 0:
			_show_toast("시체 폭발 %d연쇄 + 망령 군단 2기 소환!" % ce_cnt, 2.5)
		else:
			_show_toast("망령 군단 2기 소환 + 심연 영혼 폭발!", 2.2)
	elif hid == "cleric":
		# 세라: 하늘에서 내리꽂히는 천벌의 빛기둥 + 여명의 성역 바닥 필드(절제된 치유 14% + 적 투사체 소거)
		GameState.heal_hp(roundf(GameState.max_hp * 0.14))
		_spawn_light_pillar(player_pos, 74.0, Color(1.0, 0.94, 0.55), 0.52)
		_spawn_floor_zone(player_pos, "sanctuary", 124.0, 4.4, Color(1.0, 0.92, 0.45), 0.0)
		_spawn_star_flare(player_pos, Color(1.0, 0.96, 0.55), 56.0, 0.36)
		_spawn_slash_ring(player_pos, 130.0, 0.0, true, Color(1.0, 0.94, 0.50), 0.36)
		dmg_texts.append({"pos": player_pos + Vector2(0.0, -34.0), "txt": "+%d HP" % int(roundf(GameState.max_hp * 0.14)), "col": Color(0.55, 1.0, 0.65), "life": 0.90})
		_show_toast("천벌의 빛기둥 & 여명의 성역 전개!", 2.0)
	elif hid == "berserker":
		# 토린: 피의 회오리(이중 화염 회전참 + 4날 화염 도끼 카운터 실드 + 적중 시 20% 흡혈)
		_spawn_counter_shield(Color(1.0, 0.42, 0.16), "fire", 78.0, 3.2, dmg * 0.40)
		_spawn_slash_ring(player_pos, 138.0, 0.0, true, Color(1.0, 0.32, 0.16), 0.36)
		_spawn_slash_ring(player_pos, 98.0, PI, true, Color(1.0, 0.85, 0.35), 0.30)
		_spawn_star_flare(player_pos, Color(1.0, 0.45, 0.18), 48.0, 0.28)
	elif hid == "druid":
		# 노아: 변신 형태별 고유 Q 비기 (0:인간 바위 / 1:늑대 질풍 할퀴기 / 2:곰 대지 실드+바위 / 3:와이번 서리 메테오+브레스)
		match GameState.druid_form:
			1: # 늑대: 초고속 쇄도 + 바람 분신 + 3중 할퀴기 회전참
				_spawn_decoy(player_pos, "druid", Color(0.45, 0.98, 0.62), 3.8)
				attack_lunge_vel = aim_dir * 380.0
				_spawn_slash_ring(player_pos + aim_dir * 42.0, 118.0, aim_dir.angle(), true, Color(0.48, 0.98, 0.62), 0.30)
				_spawn_slash_ring(player_pos + aim_dir * 42.0, 84.0, aim_dir.angle() + PI, true, Color(0.85, 1.0, 0.72), 0.24)
				_spawn_star_flare(player_pos + aim_dir * 42.0, Color(0.55, 1.0, 0.68), 44.0, 0.26)
				_show_toast("늑대 질풍 난무! 그림자 분신 + 고속 할퀴기!", 2.2)
			2: # 곰: 대지 강타 + 4날 대지 바위 실드 + 부유 바위 3기
				shake_power = maxf(shake_power, 7.8)
				_spawn_counter_shield(Color(0.48, 0.90, 0.42), "wind", 82.0, 3.4, dmg * 0.42)
				_spawn_levitated_rocks(3, dmg * 0.60, Color(0.58, 0.95, 0.48))
				_spawn_slash_ring(player_pos, 134.0, 0.0, true, Color(0.52, 0.94, 0.45), 0.34)
				_spawn_star_flare(player_pos, Color(0.75, 1.0, 0.55), 48.0, 0.30)
				_show_toast("대지 곰의 포효! 4날 대지 실드 + 부유 바위 전개!", 2.2)
			3: # 서리 비룡(와이번): 서리 운석 메테오 + 5갈래 서리 브레스!
				var wyv_target: Vector2 = player_pos + aim_dir * 110.0
				meteors.append({
					"target": wyv_target, "start": wyv_target + Vector2(-180.0, -350.0),
					"t": 0.0, "dur": 0.44, "r": 126.0, "dmg": dmg * 1.10, "dps": 0.0, "kind": "ice"
				})
				for k: int in range(-2, 3):
					var wdir: Vector2 = aim_dir.rotated(float(k) * 0.16)
					projectiles.append({
						"pos": player_pos + wdir * 22.0, "vel": wdir * 540.0, "dmg": dmg * 0.52,
						"crit": true, "col": Color(0.45, 0.92, 1.0), "r": 9.5, "life": 1.35, "elem": "ice"
					})
				_spawn_star_flare(player_pos + aim_dir * 24.0, Color(0.55, 0.96, 1.0), 40.0, 0.26)
				_show_toast("서리 비룡 강림! 서리 운석 메테오 + 5갈래 빙결 브레스!", 2.4)
				return
			4: # 심해 거신 리바이어던 (가이오가 모티브): 근원의 심해 해일 + 물 실드 + 7갈래 해일 파동!
				_spawn_counter_shield(Color(0.24, 0.74, 1.0), "water", 88.0, 4.2, dmg * 0.48)
				_spawn_slash_ring(player_pos, 154.0, 0.0, true, Color(0.26, 0.80, 1.0), 0.36)
				for k4: int in range(-3, 4):
					var d4: Vector2 = aim_dir.rotated(float(k4) * 0.14)
					projectiles.append({"pos": player_pos + d4 * 24.0, "vel": d4 * 520.0, "dmg": dmg * 0.58, "crit": true, "col": Color(0.26, 0.82, 1.0), "r": 11.0, "life": 1.45, "elem": "water", "pierce": 1})
				_spawn_steam_plume(player_pos, 6)
				_show_toast("심해 리바이어던! 근원의 7갈래 심해 해일 + 수막 실드!", 2.5)
				return
			5: # 천공의 비취 용신 (레쿠쟈 모티브): 화룡점정 초고속 쇄도 + 이중 에메랄드 용권풍 + 연쇄 낙뢰!
				attack_lunge_vel = aim_dir * 480.0
				_spawn_slash_ring(player_pos + aim_dir * 48.0, 148.0, aim_dir.angle(), true, Color(0.32, 0.98, 0.58), 0.34)
				_spawn_slash_ring(player_pos + aim_dir * 48.0, 108.0, aim_dir.angle() + PI, true, Color(1.0, 0.90, 0.36), 0.30)
				for en_r5: Dictionary in enemies:
					if (en_r5["pos"] as Vector2).distance_to(player_pos) <= 220.0:
						_spawn_lightning_bolt(player_pos, en_r5["pos"] as Vector2, Color(0.45, 1.0, 0.68), 0.32)
				_show_toast("천공의 비취 용신! 화룡점정 에메랄드 용권풍!", 2.5)
			6: # 불사의 태양 불사조 (칠색조 모티브): 성스러운 불꽃 회복 + 태양 메테오 + 8방위 불사조 깃털!
				GameState.heal_hp(roundf(GameState.max_hp * 0.20))
				var ph_tgt: Vector2 = player_pos + aim_dir * 105.0
				meteors.append({"target": ph_tgt, "start": ph_tgt + Vector2(-170.0, -340.0), "t": 0.0, "dur": 0.42, "r": 136.0, "dmg": dmg * 1.25, "dps": dmg * 0.25, "kind": "fire"})
				for k6: int in range(8):
					var d6: Vector2 = Vector2.RIGHT.rotated(float(k6) * (TAU / 8.0))
					projectiles.append({"pos": player_pos + d6 * 20.0, "vel": d6 * 500.0, "dmg": dmg * 0.50, "crit": true, "col": Color(1.0, 0.74, 0.22), "r": 9.5, "life": 1.35, "elem": "fire"})
				_spawn_light_pillar(player_pos, 84.0, Color(1.0, 0.84, 0.32), 0.48)
				_show_toast("태양 불사조 강림! 성화 치유(+20%%) + 8방위 불꽃 깃털!", 2.5)
				return
			_: # 인간: 대지 염동력 바위 4기 부양 & 순차 폭격
				_spawn_levitated_rocks(4, dmg * 0.62, Color(0.45, 0.95, 0.52))
				_spawn_slash_ring(player_pos, 108.0, 0.0, true, wcol, 0.30)
				_show_toast("대지 염동력 바위 4기 부양! 조준 지점으로 순차 폭격!", 2.4)
	else:
		# 레온: 심판의 성광 빛기둥 + 성광참 + 4날 황금 성광 카운터 실드
		var center_fx: Vector2 = player_pos + aim_dir * 92.0
		_spawn_light_pillar(center_fx, 68.0, Color(1.0, 0.90, 0.40), 0.48)
		_spawn_counter_shield(Color(1.0, 0.90, 0.42), "holy", 74.0, 3.2, dmg * 0.38)
		_spawn_slash_ring(center_fx, 122.0, aim_dir.angle(), true, wcol, 0.32)
		_spawn_star_flare(center_fx, wcol, 50.0, 0.30)
		_show_toast("심판의 일격! 성광 빛기둥 + 4날 황금 카운터 실드!", 2.2)

	var center: Vector2 = player_pos if (hid == "berserker" or hid == "cleric" or hid == "necromancer" or (hid == "druid" and GameState.druid_form == 2)) else (player_pos + aim_dir * 92.0)
	_spawn_fx(center, wcol, 128.0)
	_damage_room_props_in_radius(center, 128.0)
	var hit_cnt_q: int = 0
	for i: int in range(enemies.size() - 1, -1, -1):
		var en: Dictionary = enemies[i]
		if (en["pos"] as Vector2).distance_to(center) < 135.0 + float(en["r"]):
			_hit_enemy(i, dmg, true)
			hit_cnt_q += 1
	if mode == Mode.TAVERN and dummy_pos.distance_to(center) < 145.0:
		_hit_training_dummy(dmg, true, true)
	if hid == "berserker" and hit_cnt_q > 0:
		var vamp_heal: float = roundf(minf(GameState.max_hp * 0.14, dmg * 0.12 * float(hit_cnt_q)))
		if vamp_heal > 0.0:
			GameState.heal_hp(vamp_heal)
			dmg_texts.append({"pos": player_pos + Vector2(0.0, -34.0), "txt": "+%d" % int(vamp_heal), "col": Color(1.0, 0.38, 0.42), "life": 0.90})

func _try_roll(move_dir: Vector2) -> void:
	var stance_roll_cost_m: float = 0.78 if combat_stance == 1 else 1.0
	var roll_cost: float = (12.5 if phantom_timer > 0.0 else 25.0) * stance_roll_cost_m
	if roll_cd > 0.0 or stamina < roll_cost:
		return
	stamina -= roll_cost
	roll_timer = DASH_DURATION
	roll_cd = 0.18 if (phantom_timer > 0.0 and _get_hero_id() == "elf") else (DASH_COOLDOWN * (0.65 if combat_stance == 1 else 1.0))
	pursuit_strike_timer = 1.60
	skill_chain_t = maxf(skill_chain_t, 1.85)
	if skill_chain_label == "":
		skill_chain_label = "회피 연계"
	if move_dir.length() > 0.01:
		roll_dir = move_dir
	elif player_vel.length() > 15.0:
		roll_dir = player_vel.normalized()
	else:
		roll_dir = aim_dir
	if absf(roll_dir.x) > 0.1:
		facing_sign = 1.0 if roll_dir.x >= 0.0 else -1.0
		roll_rot_dir = 1.0 if roll_dir.x >= 0.0 else -1.0
	else:
		roll_rot_dir = 1.0 if facing_sign >= 0.0 else -1.0
	roll_angle = 0.0
	roll_lift = 0.0

	# HLD 구르기 + 엘든 링 나이트레인 영혼 날개 질주(좌우 날개 깃털 궤적 스파크!)
	_impulse_squash(Vector2(1.26, 0.76))
	dash_ghosts_left = DASH_GHOST_COUNT + (1 if combat_stance == 1 else 0)
	dash_ghost_timer = 0.0
	var foot_pos: Vector2 = player_pos + Vector2(0.0, 20.0)
	var wing_col: Color = Color(0.45, 1.25, 1.48) if combat_stance == 1 else Color(1.38, 1.02, 0.42)
	_spawn_hit_sparks(player_pos, (-roll_dir).rotated(0.55), 5, wing_col)
	_spawn_hit_sparks(player_pos, (-roll_dir).rotated(-0.55), 5, wing_col)
	_spawn_dust_burst(foot_pos, 6, -roll_dir, 0.75, Color(0.86, 0.84, 0.80, 0.75))
	_play_sfx("roll")

	# 카일/릴리스 회피 대시 시 그림자/영혼 분신 미끼 배치 (적 어그로 분산 + 투사체 유인)
	var hid_roll: String = _get_hero_id()
	if mode == Mode.DUNGEON and (hid_roll == "elf" or hid_roll == "necromancer") and decoys.size() < 2:
		var dc_col: Color = Color(0.50, 0.98, 0.65) if hid_roll == "elf" else Color(0.75, 0.42, 1.0)
		_spawn_decoy(player_pos, hid_roll, dc_col, 3.8)

	# 주술 [불꽃의 질주]: 구르기 시작 지점에 화염 폭발
	if active_rituals.has("blaze_dash") and mode == Mode.DUNGEON:
		_spawn_fx(player_pos, Color(1.0, 0.45, 0.16), 86.0)
		_spawn_star_flare(player_pos, Color(1.0, 0.55, 0.20), 28.0, 0.22)
		var b_dmg: float = GameState.atk * 1.15
		for bi: int in range(enemies.size() - 1, -1, -1):
			if (enemies[bi]["pos"] as Vector2).distance_to(player_pos) <= 90.0 + float(enemies[bi]["r"]):
				_hit_enemy(bi, b_dmg, false)

	var brink_dodged: bool = false
	for ep: Dictionary in enemy_projs:
		if (ep["pos"] as Vector2).distance_to(player_pos) < 84.0:
			brink_dodged = true
			break
	if not brink_dodged:
		for en_bd: Dictionary in enemies:
			if (float(en_bd.get("windup", 0.0)) > 0.0 or float(en_bd.get("burst_t", 0.0)) > 0.0) and (en_bd["pos"] as Vector2).distance_to(player_pos) < float(en_bd["r"]) + 135.0:
				brink_dodged = true
				break
	if brink_dodged:
		just_dodge_buff = 2.6
		slowmo_timer = maxf(slowmo_timer, 0.24)
		stamina = minf(max_stamina, stamina + 26.0)
		_add_spirit(0.8)
		_add_link_gauge(16.0)
		if _has_active_boss():
			boss_tech_count += 1
		_play_sfx("just_dodge")
		_spawn_hit_sparks(player_pos, -roll_dir, 10, Color(1.5, 0.42, 0.30))
		_trigger_impact_juice(0.55, Color(1.0, 0.26, 0.22), 0.16)
		dmg_texts.append({"pos": player_pos + Vector2(-28.0, -34.0), "txt": "BRINK DODGE!", "col": Color(1.0, 0.40, 0.28), "size": 19, "life": 0.90, "max_life": 0.90})
	if false:
		for ep: Dictionary in enemy_projs:
			if (ep["pos"] as Vector2).distance_to(player_pos) < 78.0:
				just_dodge_buff = 2.5
				slowmo_timer = 0.35
			shake_power = maxf(shake_power, 4.5)
			_add_spirit(0.85)
			if _has_active_boss():
				boss_tech_count += 1
			# 3번 시그니처: 저스트 패링 -> 3.5초 '불씨 카운터 러시' + 무료 링 보급!
			dnd_sig.trigger_ember_rush(1.5 if GameState.has_khazan_skill("spirit_phantom") else 0.0)
			if randf() < 0.50:
				dnd_ring.add_item_stock("oil", 1)
			else:
				dnd_ring.add_item_stock("dagger", 2)
			dmg_texts.append({"pos": player_pos + Vector2(-64.0, -64.0), "txt": "불씨 러시! 공속 1.75× + 링 보급!", "col": Color(1.0, 0.88, 0.34), "life": 1.15, "size": 18})
			_play_sfx("just_dodge")
			_show_toast("브링크 닷지(직전 회피)! 투지 충전 + 치명타 극대화!" + ("(기교 %d/3)" % mini(3, boss_tech_count) if _has_active_boss() else ""))
			break

func _hit_enemy(idx: int, dmg: float, is_crit: bool, heavy_break: bool = false) -> void:
	if idx < 0 or idx >= enemies.size():
		return
	var en: Dictionary = enemies[idx]
	if float(en.get("burrow_t", 0.0)) > 0.0:
		return
	var epos: Vector2 = en["pos"] as Vector2
	var ambush_m: float = 1.0
	if player_in_stealth:
		ambush_m = 1.35
		player_in_stealth = false
		is_crit = true
		dmg_texts.append({"pos": epos + Vector2(-34.0, -54.0), "txt": "은신 기습 +35%!", "col": Color(0.52, 1.0, 0.72), "life": 0.95})
	if scholar_buff_id == "stalker_eye" and not is_crit and randf() < 0.08:
		is_crit = true
	var mark_m: float = 1.0
	if idx == dnd_mouse.marked_enemy_idx:
		mark_m = 1.15
		if not is_crit and randf() < 0.15:
			is_crit = true
	if is_crit or heavy_break:
		_spawn_starburst(epos, Color(1.0, 0.45, 0.72) if heavy_break else Color(1.0, 0.92, 0.44), 48.0 if heavy_break else 34.0, 0.22)
		if heavy_break and battle_scars.size() < 48:
			battle_scars.append({"pos": epos, "dir": (epos - player_pos).normalized(), "r": 28.0, "kind": "crater"})
	var is_veil_e: bool = (str(en["kind"]) == "veil_boss")
	# 황금 면사포의 계승자(인간형 보스/도전자): 무릎 꿇기 기상 · 고인물 패링 반격 · 전술 구르기 회피!
	if is_veil_e:
		if bool(en.get("wait_kneel", false)):
			en["wait_kneel"] = false
			en["cd"] = 0.55
			_play_sfx("parry")
		if float(en.get("veil_parry_t", 0.0)) > 0.0 and not heavy_break:
			en["veil_parry_t"] = 0.0
			_play_sfx("parry")
			hitstop_timer = maxf(hitstop_timer, 0.07)
			shake_power = maxf(shake_power, 6.2)
			_spawn_star_flare(epos, Color(1.0, 0.90, 0.34), 48.0, 0.28)
			_spawn_hit_sparks(epos, (player_pos - epos).normalized(), 14, Color(1.5, 1.32, 0.45))
			dmg_texts.append({"pos": epos + Vector2(-40.0, -48.0), "txt": "패링 반격! (Ω강공격으로 파훼)", "col": Color(1.0, 0.36, 0.24), "size": 17, "life": 1.15, "max_life": 1.15})
			if epos.distance_to(player_pos) < 135.0:
				_damage_player(int(float(en["atk"]) * 1.10), false)
			return
		elif float(en.get("exhausted", 0.0)) <= 0.0 and not heavy_break and randf() < float(en.get("dodge_chance", 0.0)) * 0.36:
			var d_away: Vector2 = (epos - player_pos).normalized()
			var d_side: Vector2 = Vector2(-d_away.y, d_away.x) * (1.0 if randf() < 0.5 else -1.0)
			en["vel"] = (d_side * 0.85 + d_away * 0.35).normalized() * 440.0
			_play_sfx("roll")
			_spawn_dust_burst(epos + Vector2(0.0, 14.0), 5, -d_side, 0.65, Color(1.0, 0.86, 0.36, 0.78))
			dmg_texts.append({"pos": epos + Vector2(-18.0, -40.0), "txt": "회피!", "col": Color(1.0, 0.92, 0.48), "size": 16, "life": 0.72, "max_life": 0.72})
			return
	# 최후의 봉인 처형 대기 중인 보스는 잡다한 도트/자동스킬에 죽지 않도록 1 HP 고정 (피니셔 기회 보호!)
	if bool(en["is_boss"]) and float(en.get("finisher_ready", 0.0)) > 0.0:
		en["hp"] = 1.0
		en["flash"] = 0.6
		return
	var groggy_mult: float = 1.5 if (float(en.get("groggy", 0.0)) > 0.0 or float(en.get("exhausted", 0.0)) > 0.0) else 1.0
	var syn_mult: float = 1.15 if active_rituals.size() >= 2 else 1.0
	var reaper_m: float = 1.30 if (GameState.has_unique_mod("reaper_lowhp") and GameState.max_hp > 0.0 and (GameState.hp / GameState.max_hp) <= 0.50) else 1.0
	var shred_m: float = 1.40 if float(en.get("def_shred_t", 0.0)) > 0.0 else 1.0
	var final_dmg: float = dmg * groggy_mult * syn_mult * ambush_m * reaper_m * mark_m * shred_m
	en["hp"] = float(en["hp"]) - final_dmg
	en["flash"] = 1.0
	if _get_hero_id() == "elf" and float(en["hp"]) > 0.0:
		en["radiant_marks"] = mini(3, int(en.get("radiant_marks", 0)) + 1)
	# PoE 2 이미지 1번 키스톤 [폭풍 연쇄] / 고유 [폭풍군주의 연쇄 건틀릿]: 치명타 시 보랏빛 연쇄 전격!
	if is_crit and (GameState.has_khazan_skill("ks_stormweaver") or GameState.has_unique_mod("storm_chain")):
		_trigger_poe_chain_lightning(epos, idx, GameState.atk * 0.68)
	# 4번 「최후의 봉인 처형」 발동 판정:
	# · 최종 보스(ST5 적룡왕 이그니스): HP 8% 이하 시 공짜 처형 대신 '최후의 힘싸움(FINAL CLASH)' 강제 격돌 -> 승리 시 봉인 처형 직결!
	# · ST1~4 군주: [1번 기교 지배(패링·카운터·직전회피 3회+)] OR [4번 완전 사냥(부위 파괴 + 브루탈 1회+)] 달성 시!
	if bool(en["is_boss"]) and not is_veil_e and not bool(en.get("finisher_triggered", false)) and float(en["hp"]) <= float(en["max_hp"]) * 0.08:
		var is_final_b: bool = (current_stage_idx == 4)
		if is_final_b and clash_state.is_empty():
			en["finisher_triggered"] = true
			en["hp"] = 1.0
			en["burst_t"] = 0.0
			en["windup"] = 0.0
			en["exhausted"] = 0.0
			var h_vis_c: Dictionary = HERO_VISUALS.get(_get_hero_id(), HERO_VISUALS["paladin"]) as Dictionary
			_start_clash("beam", idx, h_vis_c["w_col"] as Color, Color(1.0, 0.22, 0.12), true)
			return
		var cond_tech: bool = (boss_tech_count >= 3)
		var cond_hunt: bool = bool(en.get("part_broken", false)) and (boss_brutal_count >= 1)
		if not is_final_b and (cond_tech or cond_hunt):
			if cond_tech and cond_hunt:
				finisher_reason_title = "완벽한 지배 (기교 + 완전 사냥) · SS RANK"
			elif cond_tech:
				finisher_reason_title = "기교의 지배자 (패링·카운터·회피 %d회) · S RANK" % boss_tech_count
			else:
				finisher_reason_title = "완전 사냥의 군주 (부위 파괴 + 브루탈) · S RANK"
			en["finisher_triggered"] = true
			en["finisher_ready"] = 7.0
			en["hp"] = 1.0
			en["burst_t"] = 0.0
			en["windup"] = 0.0
			en["exhausted"] = 0.0
			slowmo_timer = maxf(slowmo_timer, 0.24)
			hitstop_timer = maxf(hitstop_timer, 0.08)
			shake_power = maxf(shake_power, 8.5)
			cam_zoom_punch = maxf(cam_zoom_punch, 0.08)
			_play_sfx("forge_done")
			_spawn_slash_ring(epos, 165.0, 0.0, true, Color(1.0, 0.24, 0.22), 0.42)
			_spawn_star_flare(epos, Color(1.0, 0.88, 0.34), 66.0, 0.38)
			_trigger_impact_juice(0.85, Color(1.0, 0.26, 0.22), 0.24)
			_show_area_banner("최후의 봉인 처형 가능!", "%s  ·  [E / F]로 최후의 일격을 가하세요!" % finisher_reason_title, Color(1.0, 0.30, 0.22), 3.0)
			return
	_add_spirit(0.36 if (is_crit or heavy_break) else 0.16)
	# 진삼국무쌍 오리진식 「✦ 간파! COUNTER BREAK」: 적의 붉은 강공격·돌진 준비 중 강타/일섬으로 즉시 파훼!
	if heavy_break and float(en["hp"]) > 0.0 and float(en.get("windup", 0.0)) > 0.0 and (str(en.get("windup_type", "")) == "charge" or str(en.get("affix", "")) != "" or bool(en["is_boss"])):
		en["windup"] = 0.0
		en["cd"] = maxf(float(en.get("cd", 1.0)), 1.85)
		en["posture"] = 0.0
		en["exhausted"] = maxf(float(en.get("exhausted", 0.0)), 4.2)
		hitstop_timer = maxf(hitstop_timer, 0.095)
		slowmo_timer = maxf(slowmo_timer, 0.22)
		shake_power = maxf(shake_power, 9.6)
		cam_zoom_punch = maxf(cam_zoom_punch, 0.09)
		_play_sfx("brutal")
		_add_spirit(1.0)
		_add_link_gauge(32.0)
		if _has_active_boss():
			boss_tech_count += 1
		_spawn_slash_ring(epos, 148.0, (epos - player_pos).angle(), true, Color(1.0, 0.30, 0.20), 0.36)
		_spawn_star_flare(epos, Color(1.0, 0.92, 0.42), 62.0, 0.34)
		_trigger_impact_juice(0.98, Color(1.0, 0.30, 0.20), 0.28)
		dmg_texts.append({"pos": epos + Vector2(-54.0, -52.0), "vel": Vector2(0.0, -54.0), "txt": "간파! COUNTER BREAK!", "col": Color(1.0, 0.88, 0.34), "size": 22, "life": 1.15, "max_life": 1.15})
	if float(en["hp"]) > 0.0:
		var stance_post_m: float = 1.35 if combat_stance == 0 else 0.90
		var blood_post_m: float = 1.25 if (blood_timer > 0.0 and (blood_type == "warrior" or blood_type == "lord")) else 1.0
		var post_mult: float = (2.1 if heavy_break else (1.35 if is_crit else 0.72)) * (1.35 if phantom_timer > 0.0 else 1.0) * stance_post_m * blood_post_m
		_damage_enemy_posture(en, final_dmg * post_mult)
	var kb_dir: Vector2 = (epos - player_pos).normalized() if epos.distance_to(player_pos) > 1.0 else aim_dir
	if bool(en["is_boss"]):
		en["squash"] = Vector2(1.12, 0.90)
		# 몬헌 와일즈 × 핏덩이 맷돌식: 보스 부위 파괴 게이지 누적 & 파괴 대경직 + 즉시 소재 드롭!
		if not bool(en.get("part_broken", false)) and float(en["hp"]) > 0.0:
			var break_mult: float = (1.65 if heavy_break else (1.25 if is_crit else 0.70)) * (1.50 if GameState.has_arcana("part_hunter") else 1.0)
			en["part_hp"] = float(en.get("part_hp", 0.0)) - final_dmg * break_mult
			if float(en["part_hp"]) <= 0.0:
				en["part_broken"] = true
				en["groggy"] = maxf(float(en.get("groggy", 0.0)), 2.4)
				en["atk"] = float(en["atk"]) * 0.85
				var b_mat: String = "황금 면사포의 조각" if is_veil_e else str(BOSS_SIZES[current_stage_idx]["mat"])
				var p_lbl: String = str(en.get("part_name", "핵심 부위"))
				GameState.add_material(b_mat, 1)
				_play_sfx("forge_done")
				hitstop_timer = maxf(hitstop_timer, 0.085)
				shake_power = maxf(shake_power, 9.5)
				cam_zoom_punch = maxf(cam_zoom_punch, 0.08)
				_spawn_star_flare(epos, Color(1.0, 0.86, 0.30), 72.0, 0.40)
				_spawn_steam_plume(epos, 8)
				var drop_p_rel: Vector2 = _clamp_to_playable_arena(epos + Vector2(-52.0, 12.0), 24.0, false)
				var rel_d: Dictionary = dnd_sig.spawn_boss_relic_drop(drop_p_rel, current_stage_idx)
				_show_area_banner("부위 파괴!  [%s]" % p_lbl, "보스 전설 무기 [%s] 드롭! [E]로 탈취하세요!" % str(rel_d["ko"]), Color(1.0, 0.84, 0.28), 2.8)
	else:
		var kb_force: float = 340.0 if heavy_break else (270.0 if is_crit else 190.0)
		en["vel"] = (en.get("vel", Vector2.ZERO) as Vector2) + kb_dir * kb_force
		en["squash"] = Vector2(1.28, 0.76)
	if active_rituals.has("frost_prism"):
		en["slow"] = 2.5
		if randf() < 0.28:
			dmg_texts.append({"pos": epos + Vector2(-14.0, -34.0), "txt": "둔화", "col": Color(0.55, 0.94, 1.0), "life": 0.55})
	hit_combo_count += 1
	GameState.record_combo(hit_combo_count)
	hit_combo_damage += final_dmg
	hit_combo_timer = 2.8
	hit_combo_pop = 1.0
	_play_sfx("crit" if is_crit else "hit")

	# HLD·카잔 스타일 히트스톱 + 방향성 카메라 리코일 킥 + 강철 스파크 + 전장 혈흔/검흔!
	var is_kill: bool = float(en["hp"]) <= 0.0
	var spark_col: Color = Color(1.50, 1.18, 0.45) if (is_crit or heavy_break) else Color(1.38, 1.30, 1.08)
	_spawn_hit_sparks(epos, kb_dir, 18 if (heavy_break or is_kill) else (12 if is_crit else 7), spark_col)
	cam_kick += kb_dir * (16.0 if (heavy_break or is_kill) else (10.0 if is_crit else 5.5))
	if is_crit or is_kill or heavy_break:
		if battle_scars.size() < 64:
			battle_scars.append({
				"pos": epos + Vector2(randf_range(-10.0, 10.0), randf_range(4.0, 16.0)),
				"dir": kb_dir,
				"r": randf_range(20.0, 34.0) if is_kill else randf_range(12.0, 20.0),
				"kind": "blood" if (is_kill or randf() < 0.72) else "slash"
			})
		hitstop_timer = maxf(hitstop_timer, HITSTOP_CRIT + (0.032 if (heavy_break or is_kill) else 0.0))
		if is_kill:
			slowmo_timer = maxf(slowmo_timer, 0.07)
			_play_sfx("land_thump")
		shake_power = maxf(shake_power, 10.2 if heavy_break else (8.8 if is_kill else 7.2))
		cam_zoom_punch = maxf(cam_zoom_punch, 0.085 if heavy_break else (0.068 if is_kill else 0.048))
		_spawn_star_flare(epos, Color(1.0, 0.84, 0.30), 48.0 if (is_kill or heavy_break) else 32.0, 0.26)
		_trigger_impact_juice(0.56 if heavy_break else (0.36 if is_kill else 0.22), Color(1.0, 0.84, 0.36), 0.17 if heavy_break else 0.11)
	else:
		if battle_scars.size() < 64 and randf() < 0.55:
			battle_scars.append({
				"pos": epos + Vector2(randf_range(-8.0, 8.0), randf_range(6.0, 16.0)),
				"dir": kb_dir,
				"r": randf_range(9.0, 15.0),
				"kind": "blood" if randf() < 0.55 else "slash"
			})
		hitstop_timer = maxf(hitstop_timer, HITSTOP_NORMAL)
		shake_power = maxf(shake_power, 5.2)
		cam_zoom_punch = maxf(cam_zoom_punch, 0.024)
		_spawn_star_flare(epos, Color(1.0, 0.94, 0.76), 20.0, 0.16)

	var d_sz: int = 28 if heavy_break else (24 if is_crit else 17)
	var d_col: Color = Color(1.0, 0.46, 0.24) if heavy_break else (Color(1.0, 0.88, 0.24) if is_crit else Color(0.98, 0.97, 0.95))
	var d_prefix: String = "" if heavy_break else ""
	var d_suffix: String = "!" if (is_crit or heavy_break) else ""
	dmg_texts.append({
		"pos": epos + Vector2(randf_range(-14.0, 14.0), -26.0),
		"vel": Vector2(randf_range(-42.0, 42.0), randf_range(-115.0, -82.0)),
		"txt": d_prefix + str(int(roundf(final_dmg))) + d_suffix,
		"col": d_col,
		"size": d_sz,
		"life": 0.85,
		"max_life": 0.85
	})
	if not is_kill and is_crit and active_rituals.has("chain_lightning"):
		var bolt_dmg: float = roundf(final_dmg * 0.45)
		var epos_b: Vector2 = en["pos"] as Vector2
		en["hp"] = float(en["hp"]) - bolt_dmg
		_spawn_star_flare(epos_b, Color(0.45, 0.90, 1.0), 28.0, 0.18)
		dmg_texts.append({"pos": epos_b + Vector2(12.0, -40.0), "txt": "" + str(int(bolt_dmg)), "col": Color(0.55, 0.92, 1.0), "life": 0.65})
		if float(en["hp"]) <= 0.0:
			is_kill = true

	if is_kill:
		if phantom_timer > 0.0:
			# 《일곱 번째 불씨》 각성 연소 루프: 처치할 때마다 지속시간 +1.4초 연장 + 불씨 폭발!
			ember_ignite_kills += 1
			phantom_timer = minf(16.0, phantom_timer + 1.4)
			_spawn_slash_ring(epos, 96.0, 0.0, true, Color(1.0, 0.56, 0.20), 0.24)
			dmg_texts.append({"pos": player_pos + Vector2(-42.0, -54.0), "vel": Vector2(0.0, -50.0), "txt": "불씨 연소 +1.4s!", "col": Color(1.0, 0.78, 0.28), "size": 14, "life": 0.78, "max_life": 0.78})
			if _get_hero_id() == "necromancer":
				GameState.heal_hp(8.0)
				for nw_k: int in [-1, 1]:
					var nd_k: Vector2 = aim_dir.rotated(float(nw_k) * 0.35)
					projectiles.append({"pos": epos, "vel": nd_k * 560.0, "dmg": GameState.atk * 1.10, "crit": true, "col": Color(0.76, 0.36, 1.0), "r": 10.0, "life": 1.2, "elem": "dark", "pierce": 2})
		if phantom_timer > 0.0 and _get_hero_id() == "berserker":
			GameState.heal_hp(roundf(GameState.max_hp * 0.03))
		if active_rituals.has("blood_harvest"):
			GameState.heal_hp(12.0)
		if GameState.has_arcana("blood_blessing"):
			GameState.heal_hp(8.0)
		var is_boss: bool = bool(en["is_boss"])
		if is_boss:
			last_boss_death_pos = epos
		var kind: String = str(en["kind"])
		var affix_k: String = str(en.get("affix", ""))
		var ng_rew_m: float = GameState.get_ng_reward_mult()
		var base_gold: int = 85 if kind == "goblin" else (160 if is_boss else (42 if affix_k != "" else 18))
		var gold_gain: int = int(roundf(float(base_gold) * ng_rew_m))
		# 자인언트 슬레이어식 처치 팝업 + 어두운 연기/핏빛 파편 + 보라색 XP 소울 젬 & 골드·유물 드롭!
		_spawn_dust_burst(epos, 7, Vector2.UP, 1.8, Color(0.82, 0.16, 0.22, 0.78))
		_spawn_dust_burst(epos, 5, Vector2.UP, 1.5, Color(0.14, 0.12, 0.18, 0.72))
		death_bursts.append({
			"pos": epos, "sz": float(en["draw"]), "facing": float(en.get("vis_facing", -1.0)),
			"col": Color(1.0, 0.32, 0.24) if (is_boss or affix_k != "") else Color(0.86, 0.26, 0.34),
			"life": 0.40, "max_life": 0.40
		})
		dmg_texts.append({"pos": epos + Vector2(randf_range(-12.0, 12.0), -38.0), "txt": "처치!", "col": Color(1.0, 0.88, 0.42), "life": 0.65})
		if affix_k == "fire":
			enemy_zones.append({"pos": epos, "kind": "boss_lava", "r": 62.0, "life": 2.6, "col": Color(1.0, 0.38, 0.12), "dps": maxf(4.0, float(en["atk"]) * 0.22), "tick": 0.4})
		if is_boss:
			_spawn_loot_drop(epos, true, "boss")
		elif kind == "goblin":
			_spawn_loot_drop(epos, true, "elite")
		elif affix_k != "":
			if randf() < 0.34:
				_spawn_loot_drop(epos, true, "elite")
		elif randf() < 0.065 + float(GameState.ng_plus_level) * 0.02:
			_spawn_loot_drop(epos, false, "mob")
		if is_boss or affix_k != "":
			_absorb_blood_essence(en)
			_add_link_gauge(22.0 if is_boss else 14.0)
		else:
			_add_link_gauge(4.5)
		var gem_cnt: int = 5 if is_boss else (2 if (kind == "goblin" or affix_k != "") else 1)
		var xp_unit: int = int(roundf(float(16 if is_boss else 8) * ng_rew_m))
		for gi_k: int in range(gem_cnt):
			_spawn_xp_gem(epos, "xp", xp_unit)
		_spawn_xp_gem(epos, "gold", gold_gain)
		var leveled: bool = GameState.add_kill(is_boss and kind != "veil_boss", current_stage_idx + 1)
		GameState.record_enemy_kill_bestiary(kind, str(en.get("name", kind)), is_boss)
		AchievementI18nMod.unlock("first_blood")
		if is_boss and kind != "veil_boss":
			var lord_achs: Array[String] = ["lord_grom", "lord_lich", "lord_dark", "lord_wyvern", "lord_ignis"]
			AchievementI18nMod.unlock(lord_achs[clampi(current_stage_idx, 0, 4)])
			if not boss_fight_took_damage:
				AchievementI18nMod.unlock("no_hit_boss")
		if hit_combo_count >= 50:
			AchievementI18nMod.unlock("combo_50")
		if kind == "veil_boss" and is_boss:
			GameState.add_material("황금 면사포의 조각", 2)
			var first_vb: bool = GameState.record_veil_boss_kill()
			var vb_unlock: String = " · 전설 유물 [황금 면사포의 왕관] 해금!" if first_vb else ""
			_show_area_banner("황금 면사포의 계승자 토벌!", "[%s] 격파 · [황금 면사포의 조각] ×2 · 희귀 유물 드롭%s" % [str(en.get("callsign", "계승자")), vb_unlock], Color(1.0, 0.86, 0.34), 3.6)
		elif kind == "goblin":
			_show_toast("보물 고블린 격파! 황금과 전설 유물 빛기둥이 떨어졌습니다!")
		elif leveled:
			_play_sfx("level_up")
			_spawn_light_pillar(player_pos, 64.0, Color(1.0, 0.78, 0.30), 0.44)
			dmg_texts.append({"pos": player_pos + Vector2(-42.0, -52.0), "txt": "LV.%d · SP +1" % GameState.level, "col": Color(1.0, 0.88, 0.38), "size": 20, "life": 1.25, "max_life": 1.25})
			_show_toast("전투 숙련도 상승! Lv.%d (SP +1 · [U] 스킬트리)" % GameState.level, 3.0)
		enemies.remove_at(idx)
		if _get_hero_id() == "necromancer" and necro_corpses.size() < 12:
			necro_corpses.append({"pos": epos, "life": 14.0, "phase": randf_range(0.0, TAU)})
		# 하데스·카타나 제로식 구역 최후의 1기 처치 시네마틱 'FINAL BLOW' 슬로우모션!
		if enemies.is_empty() and wave_spawn_left <= 0 and mode == Mode.DUNGEON:
			slowmo_timer = maxf(slowmo_timer, 0.28)
			hitstop_timer = maxf(hitstop_timer, 0.085)
			shake_power = maxf(shake_power, 10.5)
			cam_zoom_punch = maxf(cam_zoom_punch, 0.11)
			cam_kick += kb_dir * 22.0
			_spawn_slash_ring(epos, 148.0, kb_dir.angle(), true, Color(1.0, 0.24, 0.22), 0.36)
			_spawn_star_flare(epos, Color(1.0, 0.96, 0.82), 68.0, 0.34)
			_trigger_impact_juice(0.68, Color(1.0, 0.28, 0.20), 0.20)
		# 전설 주술 [불씨 연쇄 폭발] + PoE 2 키스톤 [잿빛 초신성] / 고유 [핏빛 심연의 눈]: 처치 지점 화염 폭발!
		var has_poe_nova: bool = GameState.has_khazan_skill("ks_ashen_nova") or GameState.has_unique_mod("blood_corpse_nova")
		if active_rituals.has("ember_nova") or has_poe_nova:
			_spawn_fx(epos, Color(1.0, 0.44, 0.14), 124.0 if has_poe_nova else 112.0)
			_spawn_star_flare(epos, Color(1.0, 0.78, 0.25), 44.0, 0.28)
			if GameState.has_khazan_skill("ks_ashen_nova"):
				_add_spirit(0.35)
			if GameState.has_unique_mod("blood_corpse_nova"):
				GameState.heal_hp(roundf(GameState.max_hp * 0.05))
			var nova_dmg: float = GameState.atk * (1.45 if active_rituals.has("ember_nova") else 0.95)
			for ni: int in range(enemies.size() - 1, -1, -1):
				var other: Dictionary = enemies[ni]
				if (other["pos"] as Vector2).distance_to(epos) <= 125.0 + float(other["r"]):
					other["hp"] = float(other["hp"]) - nova_dmg
					other["flash"] = 1.0
					dmg_texts.append({"pos": (other["pos"] as Vector2) + Vector2(0.0, -30.0), "txt": "" + str(int(roundf(nova_dmg))), "col": Color(1.0, 0.56, 0.18), "size": 19, "life": 0.74, "max_life": 0.74})
					if float(other["hp"]) <= 0.0:
						GameState.add_gold(22)
						enemies.remove_at(ni)

func _trigger_poe_chain_lightning(origin_pos: Vector2, skip_idx: int, chain_dmg: float) -> void:
	# PoE 2 이미지 1번: 보랏빛 연쇄 전격 (주변 최대 3기 연쇄 타격 + 번개 궤적!)
	var cur_p: Vector2 = origin_pos
	var hit_set: Array[int] = [skip_idx]
	for _jump: int in range(3):
		var best_i: int = -1
		var best_d: float = 240.0
		for ei: int in range(enemies.size()):
			if hit_set.has(ei):
				continue
			var ep: Vector2 = enemies[ei]["pos"] as Vector2
			var d: float = ep.distance_to(cur_p)
			if d < best_d:
				best_d = d
				best_i = ei
		if best_i == -1:
			break
		hit_set.append(best_i)
		var target_e: Dictionary = enemies[best_i]
		var tp: Vector2 = target_e["pos"] as Vector2
		target_e["hp"] = maxf(1.0, float(target_e["hp"]) - chain_dmg)
		target_e["flash"] = 0.9
		_spawn_lightning_bolt(cur_p, tp, Color(0.76, 0.42, 1.0), 0.28)
		_spawn_star_flare(tp, Color(0.82, 0.54, 1.0), 26.0, 0.20)
		dmg_texts.append({"pos": tp + Vector2(0.0, -34.0), "txt": "" + str(int(roundf(chain_dmg))), "col": Color(0.82, 0.58, 1.0), "size": 18, "life": 0.68, "max_life": 0.68})
		cur_p = tp

func _trigger_poe_solar_orbs(origin_pos: Vector2, orb_cnt: int, orb_dmg: float) -> void:
	# PoE 2 이미지 7번: 불타는 황금 태양 화염구 원형 방사!
	for oi: int in range(orb_cnt):
		var ang: float = anim_clock * 1.6 + float(oi) * (TAU / float(maxi(1, orb_cnt)))
		var dir: Vector2 = Vector2(cos(ang), sin(ang))
		projectiles.append({
			"pos": origin_pos + dir * 20.0, "vel": dir * 420.0,
			"dmg": orb_dmg, "crit": false, "col": Color(1.0, 0.78, 0.22),
			"r": 11.0, "life": 1.35, "elem": "fire", "pierce": 2
		})
	_spawn_star_flare(origin_pos, Color(1.0, 0.88, 0.36), 44.0, 0.26)

func _add_holy_gauge(amount: float) -> void:
	holy_gauge = minf(100.0, holy_gauge + amount)
	if holy_gauge >= 100.0:
		holy_gauge = 0.0
		var heal_amt: float = roundf(GameState.max_hp * 0.22)
		GameState.heal_hp(heal_amt)
		hitstop_timer = maxf(hitstop_timer, 0.07)
		shake_power = maxf(shake_power, 7.5)
		_impulse_squash(Vector2(1.34, 0.72))
		_play_sfx("parry")
		cam_zoom_punch = maxf(cam_zoom_punch, 0.06)
		_spawn_slash_ring(player_pos, 175.0, 0.0, true, Color(1.0, 0.90, 0.35), 0.36)
		_spawn_star_flare(player_pos, Color(1.0, 0.95, 0.55), 62.0, 0.34)
		_spawn_fx(player_pos, Color(1.0, 0.90, 0.35), 175.0)
		var burst_dmg: float = GameState.atk * 2.6
		for i: int in range(enemies.size() - 1, -1, -1):
			var en: Dictionary = enemies[i]
			var epos: Vector2 = en["pos"] as Vector2
			if epos.distance_to(player_pos) <= 180.0 + float(en["r"]):
				var push: Vector2 = (epos - player_pos).normalized() * 68.0
				en["pos"] = Vector2(clampf(epos.x + push.x, 62.0, ROOM_W - 62.0), clampf(epos.y + push.y, 72.0, ROOM_H - 72.0))
				_hit_enemy(i, burst_dmg, true)
		_show_toast("성광 해방! 주변 적 격퇴 + 체력 +%d 회복!" % int(heal_amt), 3.0)

func _damage_player(raw_dmg: int, is_env: bool) -> void:
	if is_env and dnd_action.is_invulnerable_from_dnd():
		return
	if not is_env and (roll_timer > 0.0 or hurt_invuln > 0.0 or dnd_action.slide_timer > 0.14):
		return
	if aegis_shield_t > 0.0:
		raw_dmg = maxi(1, int(roundf(float(raw_dmg) * 0.50)))

	# 우클릭 막기(가드 -65%) & 0.25초 저스트 패링 판정
	if not is_env and is_guarding and guard_break_timer <= 0.0:
		if parry_window > 0.0:
			hurt_invuln = 0.45
			guard_hit_flash = 1.0
			hitstop_timer = maxf(hitstop_timer, 0.07)
			shake_power = maxf(shake_power, 6.5)
			stamina = minf(max_stamina, stamina + 28.0)
			_impulse_squash(Vector2(1.26, 0.80))
			_play_sfx("parry")
			if _has_active_boss():
				boss_tech_count += 1
			# 3번 시그니처: 저스트 패링 -> 3.5초 '불씨 카운터 러시' + 무료 링 보급!
			dnd_sig.trigger_ember_rush(1.5 if GameState.has_khazan_skill("spirit_phantom") else 0.0)
			if randf() < 0.50:
				dnd_ring.add_item_stock("oil", 1)
			else:
				dnd_ring.add_item_stock("dagger", 2)
			dmg_texts.append({"pos": player_pos + Vector2(-64.0, -64.0), "txt": "불씨 러시! 공속 1.75× + 링 보급!", "col": Color(1.0, 0.88, 0.34), "life": 1.15, "size": 18})
			cam_zoom_punch = maxf(cam_zoom_punch, 0.055)
			_spawn_star_flare(player_pos + aim_dir * 22.0, Color(1.0, 0.88, 0.32), 48.0, 0.28)
			_spawn_hit_sparks(player_pos + aim_dir * 20.0, aim_dir, 14, Color(1.5, 1.35, 0.55))
			_trigger_impact_juice(0.82, Color(1.0, 0.94, 0.45), 0.22)
			_spawn_slash_ring(player_pos, 82.0, aim_dir.angle(), true, Color(1.0, 0.95, 0.58), 0.26)
			_spawn_fx(player_pos + aim_dir * 22.0, Color(1.0, 0.94, 0.45), 76.0)
			for i: int in range(enemy_projs.size() - 1, -1, -1):
				if (enemy_projs[i]["pos"] as Vector2).distance_to(player_pos) < 115.0:
					enemy_projs.remove_at(i)
			# 카잔식 직전 가드(Brink Guard) → 달인의 반격(Reflection Strike)!
			var has_reflect: bool = GameState.has_khazan_skill("guard_reflect")
			slowmo_timer = maxf(slowmo_timer, 0.26 if has_reflect else 0.18)
			var ms_target: int = -1
			var ms_best_d: float = 240.0
			for ei_m: int in range(enemies.size()):
				var en_m: Dictionary = enemies[ei_m]
				var epos_m: Vector2 = en_m["pos"] as Vector2
				var dm_p: float = epos_m.distance_to(player_pos)
				if dm_p < 145.0 + float(en_m["r"]):
					var push_m: Vector2 = (epos_m - player_pos).normalized() * 54.0
					en_m["pos"] = Vector2(clampf(epos_m.x + push_m.x, 62.0, ROOM_W - 62.0), clampf(epos_m.y + push_m.y, 72.0, ROOM_H - 72.0))
					en_m["cd"] = maxf(float(en_m["cd"]), 1.35)
					en_m["windup"] = 0.0
					if GameState.has_khazan_skill("guard_brink"):
						_damage_enemy_posture(en_m, GameState.atk * 1.8)
				if dm_p < ms_best_d + float(en_m["r"]):
					ms_best_d = dm_p
					ms_target = ei_m
			if ms_target >= 0 and ms_target < enemies.size():
				var ms_pos: Vector2 = enemies[ms_target]["pos"] as Vector2
				var ms_mult: float = 2.4 * (1.40 if GameState.has_arcana("master_counter") else 1.0) * (1.45 if has_reflect else 1.0)
				_spawn_star_flare(ms_pos, Color(1.0, 0.38, 0.26) if has_reflect else Color(1.0, 0.94, 0.42), 62.0 if has_reflect else 54.0, 0.32)
				_spawn_slash_ring(ms_pos, 102.0 if has_reflect else 86.0, (ms_pos - player_pos).angle(), false, Color(1.0, 0.28, 0.22) if has_reflect else Color(1.0, 0.92, 0.40), 0.30)
				_hit_enemy(ms_target, GameState.atk * ms_mult, true, true)
				dmg_texts.append({"pos": ms_pos + Vector2(0.0, -38.0), "txt": "달인의 반격!" if has_reflect else "달인의 일격!", "col": Color(1.0, 0.96, 0.45), "life": 0.95})
			dmg_texts.append({"pos": player_pos + Vector2(0.0, -30.0), "txt": "BRINK GUARD!", "col": Color(1.0, 0.94, 0.35), "life": 0.85})
			_add_spirit(1.0)
			_add_link_gauge(24.0)
			for bi_c: int in range(enemies.size()):
				if bool(enemies[bi_c]["is_boss"]) and float(enemies[bi_c].get("burst_t", 0.0)) > 0.0 and (enemies[bi_c]["pos"] as Vector2).distance_to(player_pos) <= 340.0:
					_execute_burst_counter(bi_c)
					break
			_add_holy_gauge(35.0)
			# PoE 2 키스톤 [성화의 성채] / 고유 [천공 날개의 성광 투구]: 패링 성공 시 태양 화염구 방사!
			if GameState.has_khazan_skill("ks_solar_bastion") or GameState.has_unique_mod("seraph_parry_orbs"):
				var orb_n: int = 6 if GameState.has_khazan_skill("ks_solar_bastion") else 4
				_trigger_poe_solar_orbs(player_pos, orb_n, GameState.atk * 1.15)
				if GameState.has_unique_mod("seraph_parry_orbs"):
					_add_holy_gauge(25.0)
			if player_doom_t > 0.0:
				player_doom_t = 0.0
				dmg_texts.append({"pos": player_pos + Vector2(-28.0, -52.0), "txt": "패링 파멸 해제!", "col": Color(0.55, 0.98, 1.0), "life": 0.95})
			_show_toast("브링크 가드(직전 가드) → 달인의 반격 & 불씨 +1 점화!", 2.2)
			return
		elif stamina >= 10.0:
			var g_cost: float = 10.4 if GameState.has_khazan_skill("guard_poise") else 16.0
			stamina = maxf(0.0, stamina - g_cost)
			guard_hit_flash = 0.85
			hurt_invuln = 0.24
			hitstop_timer = maxf(hitstop_timer, 0.04)
			shake_power = maxf(shake_power, 3.6)
			_impulse_squash(Vector2(0.80, 1.22))
			_play_sfx("guard_block")
			_spawn_fx(player_pos + aim_dir * 20.0, Color(0.55, 0.86, 1.0), 42.0)
			var guarded_raw: int = maxi(1, int(roundf(float(raw_dmg) * 0.42)))
			var def_g: int = int(roundf(GameState.def))
			var g_dmg: int = maxi(2, guarded_raw - int(roundf(float(def_g) * 0.22)))
			var g_died: bool = GameState.apply_damage(float(g_dmg))
			dmg_texts.append({"pos": player_pos + Vector2(0.0, -26.0), "txt": "막기 -" + str(g_dmg), "col": Color(0.58, 0.88, 1.0), "life": 0.75})
			_add_holy_gauge(14.0)
			if stamina <= 0.0:
				is_guarding = false
				guard_break_timer = 0.32 if GameState.has_khazan_skill("guard_poise") else 0.65
				_show_toast("가드 브레이크! 기력이 소진되었습니다!", 1.8)
			if g_died:
				if special_arena_mode == "lord_defense" or special_arena_mode == "veil_duel":
					var was_lord_g: bool = (special_arena_mode == "lord_defense")
					_enter_tavern()
					_show_toast("도전자에게 보스 자리를 내어주고 선술집으로 복귀했습니다. (전사 페널티 없음)" if was_lord_g else "황금 면사포의 계승자에게 패배해 선술집으로 복귀했습니다. (전사 페널티 없음)", 4.0)
				else:
					_grant_boss_lacrima_on_defeat()
					_enter_tavern()
			return

	if not is_env:
		stage_hits_taken += 1
		hurt_invuln = 0.42
		hurt_recoil_t = 0.28
		hurt_flash_white_t = 0.09
		player_hurt_vignette = 1.0
		hitstop_timer = maxf(hitstop_timer, 0.055)
		shake_power = maxf(shake_power, 9.2)
		_impulse_squash(Vector2(0.76, 1.24))
		_trigger_impact_juice(0.58, Color(1.0, 0.12, 0.14), 0.26)
		_play_sfx("hurt")
		# 공격자 반대 방향으로 물리 넉백 밀림 (할로우 나이트 · 데드셀 스타일 피격 리코일!)
		var kb_dir: Vector2 = Vector2(-visual_facing, 0.0)
		var best_ed: float = 9999.0
		for en_k: Dictionary in enemies:
			var ep_k: Vector2 = en_k["pos"] as Vector2
			var dd_k: float = ep_k.distance_to(player_pos)
			if dd_k < best_ed and dd_k > 1.0:
				best_ed = dd_k
				kb_dir = (player_pos - ep_k).normalized()
		hurt_knockback_vel = kb_dir * 265.0
		_spawn_hit_sparks(player_pos + Vector2(0.0, -6.0), kb_dir, 10, Color(1.0, 0.24, 0.22))
		_spawn_fx(player_pos + Vector2(0.0, -4.0), Color(1.0, 0.18, 0.18), 46.0)
	else:
		player_hurt_vignette = maxf(player_hurt_vignette, 0.65)
		shake_power = maxf(shake_power, 4.5)
	var def_val: int = int(roundf(GameState.def))
	var dmg: int = maxi(2, raw_dmg - (0 if is_env else int(roundf(float(def_val) * 0.30))))
	if shrine_buff_type == "shield":
		dmg = maxi(1, int(roundf(float(dmg) * 0.60)))
	if GameState.has_khazan_skill("ks_solar_bastion"):
		dmg = maxi(1, int(roundf(float(dmg) * 0.85)))
	if not is_env and GameState.has_unique_mod("behemoth_thorns"):
		_spawn_slash_ring(player_pos, 118.0, 0.0, true, Color(0.95, 0.58, 0.22), 0.26)
		var th_d: float = GameState.atk * 1.10
		for ti_b: int in range(enemies.size() - 1, -1, -1):
			var te_b: Dictionary = enemies[ti_b]
			if (te_b["pos"] as Vector2).distance_to(player_pos) <= 130.0 + float(te_b["r"]):
				te_b["hp"] = float(te_b["hp"]) - th_d
				te_b["flash"] = 0.8
				dmg_texts.append({"pos": (te_b["pos"] as Vector2) + Vector2(0.0, -32.0), "txt": "가시 " + str(int(roundf(th_d))), "col": Color(0.96, 0.62, 0.24), "size": 17, "life": 0.65, "max_life": 0.65})
	if is_env and scholar_buff_id == "plague_ward":
		dmg = maxi(1, int(roundf(float(dmg) * 0.72)))
	if evelyn_shield_hp > 0.0:
		var abs_d: float = minf(evelyn_shield_hp, float(dmg))
		evelyn_shield_hp -= abs_d
		dmg = maxi(0, dmg - int(roundf(abs_d)))
		_spawn_star_flare(player_pos, Color(1.0, 0.92, 0.50), 28.0, 0.18)
		if dmg <= 0:
			dmg_texts.append({"pos": player_pos + Vector2(-24.0, -28.0), "txt": "성화 보호막 흡수!", "col": Color(1.0, 0.92, 0.56), "life": 0.78})
			return
	if torin_undying_t > 0.0:
		dmg_texts.append({"pos": player_pos + Vector2(-26.0, -32.0), "txt": "불사의 분노!", "col": Color(1.0, 0.45, 0.18), "life": 0.70})
		return
	var died: bool = GameState.apply_damage(float(dmg))
	if died and _get_hero_id() == "berserker" and not torin_undying_used:
		torin_undying_used = true
		torin_undying_t = 4.0
		GameState.hp = 1.0
		died = false
		_play_sfx("boss_roar")
		shake_power = maxf(shake_power, 8.8)
		_spawn_slash_ring(player_pos, 140.0, 0.0, true, Color(1.0, 0.30, 0.16), 0.36)
		_show_area_banner("드워프 광전사 토린 — 불사의 분노!", "4초간 사망 면역 · 저체력 탈진 무시!", Color(1.0, 0.36, 0.18), 2.8)
	last_hurt_dmg = dmg
	last_hurt_pop_t = 1.05
	dmg_texts.append({"pos": player_pos + Vector2(0.0, -34.0), "vel": Vector2(randf_range(-18.0, 18.0), -64.0), "txt": "-" + str(dmg), "col": Color(1.0, 0.26, 0.24), "size": 21, "life": 0.92, "max_life": 0.92})
	if died:
		if boss_sample_mode:
			GameState.hp = 1.0
			_play_sfx("boss_roar")
			_open_boss_sample_result(false)
			return
		if special_arena_mode == "lord_defense" or special_arena_mode == "veil_duel":
			var was_lord_d: bool = (special_arena_mode == "lord_defense")
			_enter_tavern()
			_show_toast("도전자에게 보스 자리를 내어주고 선술집으로 복귀했습니다. (전사 페널티 없음)" if was_lord_d else "황금 면사포의 계승자에게 패배해 선술집으로 복귀했습니다. (전사 페널티 없음)", 4.0)
		else:
			_grant_boss_lacrima_on_defeat()
			_enter_tavern()

func _add_spirit(amount: float) -> void:
	var was_seventh: bool = spirit_gauge >= MAX_SPIRIT
	spirit_gauge = clampf(spirit_gauge + amount, 0.0, MAX_SPIRIT)
	if not was_seventh and spirit_gauge >= MAX_SPIRIT:
		_play_sfx("fairy")
		_play_sfx("parry")
		_spawn_slash_ring(player_pos, 118.0, 0.0, true, Color(1.0, 0.88, 0.34), 0.38)
		_spawn_star_flare(player_pos, Color(1.0, 0.96, 0.62), 54.0, 0.32)
		dmg_texts.append({"pos": player_pos + Vector2(-68.0, -56.0), "vel": Vector2(0.0, -54.0), "txt": "일곱 번째 불씨 완성!! [V] 진 각성!", "col": Color(1.0, 0.92, 0.36), "size": 17, "life": 1.35, "max_life": 1.35})

func _damage_enemy_posture(en: Dictionary, amount: float) -> void:
	var max_p: float = float(en.get("max_posture", 0.0))
	if max_p <= 0.0 or float(en.get("exhausted", 0.0)) > 0.0:
		return
	var cur_p: float = maxf(0.0, float(en.get("posture", max_p)) - amount)
	en["posture"] = cur_p
	if cur_p <= 0.0:
		var is_b: bool = bool(en["is_boss"])
		en["exhausted"] = 3.5 if is_b else 2.6
		en["burst_t"] = 0.0
		en["windup"] = 0.0
		var epos: Vector2 = en["pos"] as Vector2
		_play_sfx("forge_done")
		hitstop_timer = maxf(hitstop_timer, 0.08)
		shake_power = maxf(shake_power, 8.2)
		cam_zoom_punch = maxf(cam_zoom_punch, 0.07)
		_spawn_star_flare(epos, Color(1.0, 0.26, 0.24), 66.0, 0.36)
		_spawn_hit_sparks(epos, Vector2.UP, 14, Color(1.5, 0.65, 0.45))
		_trigger_impact_juice(0.75, Color(1.0, 0.32, 0.24), 0.22)
		_spawn_slash_ring(epos, 130.0, 0.0, true, Color(1.0, 0.32, 0.24), 0.34)
		dmg_texts.append({"pos": epos + Vector2(-38.0, -48.0), "txt": "탈진! [F] 브루탈 어택!", "col": Color(1.0, 0.32, 0.26), "life": 1.3})
		if is_b:
			_show_toast("보스 기력 붕괴(탈진)! 가까이 가서 [F] 브루탈 어택으로 처형하세요!", 3.5)

func _execute_burst_counter(bidx_i: int) -> void:
	if bidx_i < 0 or bidx_i >= enemies.size():
		return
	var b: Dictionary = enemies[bidx_i]
	var bpos: Vector2 = b["pos"] as Vector2
	b["burst_t"] = 0.0
	b["windup"] = 0.0
	boss_tech_count += 1
	_add_spirit(2.0)
	slowmo_timer = maxf(slowmo_timer, 0.26)
	hitstop_timer = maxf(hitstop_timer, 0.09)
	shake_power = maxf(shake_power, 9.5)
	cam_zoom_punch = maxf(cam_zoom_punch, 0.09)
	_play_sfx("parry")
	_spawn_slash_ring(bpos, 155.0, 0.0, true, Color(1.0, 0.24, 0.28), 0.38)
	_spawn_star_flare(bpos, Color(1.0, 0.88, 0.35), 74.0, 0.38)
	_spawn_hit_sparks(bpos, (bpos - player_pos).normalized(), 18, Color(1.5, 0.85, 0.35))
	_trigger_impact_juice(1.05, Color(1.0, 0.30, 0.24), 0.28)
	_damage_enemy_posture(b, float(b.get("max_posture", 200.0)) * 0.45)
	_hit_enemy(bidx_i, GameState.atk * 2.5, true, true)
	_show_area_banner("버스트 카운터!", "보스 필살기 파훼 · 기력 -45% · 불씨 +2 점화!", Color(1.0, 0.36, 0.28), 2.1)

func _start_finisher_seal(bidx_i: int) -> void:
	if bidx_i < 0 or bidx_i >= enemies.size():
		return
	var b: Dictionary = enemies[bidx_i]
	finisher_boss_pos = b["pos"] as Vector2
	finisher_boss_idx_e = bidx_i
	finisher_seq_t = 1.22
	finisher_seq_stage = 0
	hurt_invuln = 1.8
	enemy_projs.clear()
	telegraphs.clear()
	b["finisher_ready"] = 0.0
	b["burst_t"] = 0.0
	b["windup"] = 0.0
	finisher_slash1_a = finisher_boss_pos + Vector2(-128.0, 74.0)
	finisher_slash1_b = finisher_boss_pos + Vector2(128.0, -74.0)
	finisher_slash2_a = finisher_boss_pos + Vector2(-128.0, -74.0)
	finisher_slash2_b = finisher_boss_pos + Vector2(128.0, 74.0)

func _update_finisher_sequence(dt: float) -> void:
	finisher_seq_t = maxf(0.0, finisher_seq_t - dt)
	var bpos: Vector2 = finisher_boss_pos
	# 1박자 (1.22 -> 0.80): 대각선 진홍 1차 관통 검격!
	if finisher_seq_stage == 0 and finisher_seq_t <= 1.20:
		finisher_seq_stage = 1
		player_pos = Vector2(clampf(finisher_slash1_b.x, 70.0, ROOM_W - 70.0), clampf(finisher_slash1_b.y, 78.0, ROOM_H - 78.0))
		facing_sign = -1.0
		brutal_slash_from = finisher_slash1_a
		brutal_slash_to = finisher_slash1_b
		brutal_flash_timer = 0.42
		shake_power = 10.0
		cam_zoom_punch = 0.14
		_impulse_squash(Vector2(1.40, 0.68))
		_play_sfx("brutal")
		_spawn_slash_ring(bpos, 185.0, (finisher_slash1_b - finisher_slash1_a).angle(), false, Color(1.0, 0.22, 0.22), 0.36)
		_spawn_hit_sparks(bpos, (finisher_slash1_b - finisher_slash1_a).normalized(), 20, Color(1.55, 0.55, 0.32))
		_spawn_star_flare(bpos, Color(1.0, 0.34, 0.24), 72.0, 0.34)
		_trigger_impact_juice(0.95, Color(1.0, 0.24, 0.20), 0.28)
		dmg_texts.append({"pos": bpos + Vector2(-42.0, -48.0), "vel": Vector2(-24.0, -90.0), "txt": "일섬!", "col": Color(1.0, 0.36, 0.28), "size": 26, "life": 0.90, "max_life": 0.90})
	# 2박자 (0.80 -> 0.38): 역방향 대각선 황금 2차 교차 검격 (X자 완성)!
	elif finisher_seq_stage == 1 and finisher_seq_t <= 0.78:
		finisher_seq_stage = 2
		player_pos = Vector2(clampf(finisher_slash2_b.x, 70.0, ROOM_W - 70.0), clampf(finisher_slash2_b.y, 78.0, ROOM_H - 78.0))
		facing_sign = 1.0
		brutal_slash_from = finisher_slash2_a
		brutal_slash_to = finisher_slash2_b
		brutal_flash_timer = 0.45
		shake_power = 12.0
		cam_zoom_punch = 0.19
		_impulse_squash(Vector2(1.42, 0.66))
		_play_sfx("parry")
		_spawn_slash_ring(bpos, 210.0, (finisher_slash2_b - finisher_slash2_a).angle(), true, Color(1.0, 0.86, 0.34), 0.40)
		_spawn_hit_sparks(bpos, (finisher_slash2_b - finisher_slash2_a).normalized(), 22, Color(1.55, 1.32, 0.45))
		_spawn_star_flare(bpos, Color(1.0, 0.92, 0.45), 88.0, 0.38)
		_trigger_impact_juice(1.15, Color(1.0, 0.88, 0.36), 0.32)
		dmg_texts.append({"pos": bpos + Vector2(18.0, -64.0), "vel": Vector2(28.0, -100.0), "txt": "봉인 파쇄!", "col": Color(1.0, 0.90, 0.36), "size": 28, "life": 0.95, "max_life": 0.95})
	# 3박자 (0.38 -> 0.00): 천상 봉인 빛기둥 강하 + 군주 소멸 + 전리품 즉시 완전 흡수!
	elif finisher_seq_stage == 2 and finisher_seq_t <= 0.36:
		finisher_seq_stage = 3
		var land_p: Vector2 = bpos + Vector2(-92.0, 26.0)
		player_pos = Vector2(clampf(land_p.x, 70.0, ROOM_W - 70.0), clampf(land_p.y, 78.0, ROOM_H - 78.0))
		facing_sign = 1.0
		shake_power = 15.0
		cam_zoom_punch = 0.12
		_impulse_squash(Vector2(0.80, 1.28))
		_play_sfx("boss_roar")
		_play_sfx("forge_done")
		_spawn_light_pillar(bpos, 142.0, Color(1.0, 0.78, 0.24), 0.72)
		_spawn_slash_ring(bpos, 265.0, 0.0, true, Color(1.0, 0.26, 0.22), 0.50)
		_spawn_star_flare(bpos, Color(1.0, 0.96, 0.55), 115.0, 0.48)
		_spawn_hit_sparks(bpos, Vector2.UP, 32, Color(1.60, 1.15, 0.42))
		_spawn_steam_plume(bpos, 12)
		_trigger_impact_juice(1.20, Color(1.0, 0.86, 0.32), 0.42)

		var binfo_f: Dictionary = BOSS_SIZES[current_stage_idx]
		var mat_f: String = str(binfo_f["mat"])
		last_boss_death_pos = bpos
		finisher_sealed_boss = true
		if finisher_boss_idx_e >= 0 and finisher_boss_idx_e < enemies.size():
			enemies.remove_at(finisher_boss_idx_e)
		finisher_boss_idx_e = -1
		var is_ss: bool = finisher_reason_title.find("SS RANK") >= 0
		var bonus_g: int = 80 if is_ss else 50
		var total_fin_g: int = int(roundf(float(160 + bonus_g) * GameState.get_ng_reward_mult()))
		GameState.record_finisher(is_ss)
		GameState.add_material(mat_f, 3)
		GameState.add_gold(total_fin_g)
		GameState.heal_hp(roundf(GameState.max_hp * 0.40))
		_add_spirit(2.5)
		_spawn_loot_drop(bpos, true)
		var fin_xp_u: int = int(roundf(18.0 * GameState.get_ng_reward_mult()))
		for gi_f: int in range(12):
			_spawn_xp_gem(bpos, "xp", fin_xp_u)
		var leveled_f: bool = GameState.add_kill(true, current_stage_idx + 1)
		var title_tag: String = finisher_reason_title if finisher_reason_title != "" else "OBLITERATED"
		if current_stage_idx == 4:
			_show_area_banner("최후의 봉인 처형! — 적룡왕 이그니스 토벌", "%s  ·  전설 소재 ×3 · +%dG · 일곱 번째 불씨 완성!" % [title_tag, total_fin_g], Color(1.0, 0.88, 0.32), 4.4)
		else:
			_show_area_banner("최후의 봉인 처형 완료!", "%s  ·  전설 소재 [%s] ×3 · +%dG!" % [title_tag, mat_f, total_fin_g], Color(1.0, 0.34, 0.24), 3.8)
		if leveled_f:
			_show_toast("최후의 처형으로 레벨 업! Lv.%d 달성!" % GameState.level, 3.6)

func _try_brutal_or_burst_counter(silent: bool = false) -> bool:
	if mode != Mode.DUNGEON or active_menu != "":
		return false
	# 0순위 (최우선!): 4번 「최후의 봉인 처형」 대기 중인 보스 피니셔 발동!
	for i: int in range(enemies.size()):
		var en_f: Dictionary = enemies[i]
		if bool(en_f["is_boss"]) and float(en_f.get("finisher_ready", 0.0)) > 0.0 and (en_f["pos"] as Vector2).distance_to(player_pos) <= 360.0:
			_start_finisher_seal(i)
			return true
	# 1순위: 보스 버스트 어택 카운터 파훼!
	for i: int in range(enemies.size()):
		var en_b: Dictionary = enemies[i]
		if bool(en_b["is_boss"]) and float(en_b.get("burst_t", 0.0)) > 0.0 and (en_b["pos"] as Vector2).distance_to(player_pos) <= 340.0:
			_execute_burst_counter(i)
			_add_link_gauge(34.0)
			return true
	# 1.5순위: 진삼국무쌍 오리진식 [F] 적 붉은 강공격 즉시 「간파(Counter-Break)」 일격!
	for i_cb: int in range(enemies.size()):
		var en_cb: Dictionary = enemies[i_cb]
		var cb_pos: Vector2 = en_cb["pos"] as Vector2
		if float(en_cb.get("windup", 0.0)) > 0.0 and cb_pos.distance_to(player_pos) <= 260.0 + float(en_cb["r"]):
			var cb_dir: Vector2 = (cb_pos - player_pos).normalized() if cb_pos.distance_to(player_pos) > 4.0 else aim_dir
			facing_sign = 1.0 if cb_dir.x >= 0.0 else -1.0
			swing_anim = 1.0
			swing_dir = cb_dir
			attack_lunge_vel = cb_dir * 320.0
			hurt_invuln = maxf(hurt_invuln, 0.45)
			en_cb["windup"] = 0.0
			en_cb["cd"] = 1.9
			en_cb["posture"] = 0.0
			en_cb["exhausted"] = 4.2
			_hit_enemy(i_cb, GameState.atk * 2.45, true, true)
			_add_spirit(1.0)
			_add_link_gauge(32.0)
			_play_sfx("brutal")
			_spawn_slash_ring(cb_pos, 152.0, cb_dir.angle(), true, Color(1.0, 0.34, 0.22), 0.34)
			dmg_texts.append({"pos": cb_pos + Vector2(-54.0, -52.0), "vel": Vector2(0.0, -54.0), "txt": "간파! COUNTER BREAK!", "col": Color(1.0, 0.88, 0.34), "size": 22, "life": 1.15, "max_life": 1.15})
			return true
	# 2순위: 탈진(EXHAUSTED)한 보스/강적에게 카잔식 브루탈 어택 처형!
	var best_i: int = -1
	var best_d: float = 245.0
	for i: int in range(enemies.size()):
		var en_x: Dictionary = enemies[i]
		if float(en_x.get("exhausted", 0.0)) > 0.0:
			var d: float = (en_x["pos"] as Vector2).distance_to(player_pos)
			if d < best_d + float(en_x["r"]):
				best_d = d
				best_i = i
	if best_i >= 0 and best_i < enemies.size():
		var tgt: Dictionary = enemies[best_i]
		var tpos: Vector2 = tgt["pos"] as Vector2
		var pass_dir: Vector2 = (tpos - player_pos).normalized() if tpos.distance_to(player_pos) > 4.0 else aim_dir
		brutal_slash_from = player_pos
		var dest_b: Vector2 = tpos + pass_dir * (float(tgt["r"]) + 54.0)
		dest_b.x = clampf(dest_b.x, 62.0, ROOM_W - 62.0)
		dest_b.y = clampf(dest_b.y, 72.0, ROOM_H - 72.0)
		brutal_slash_to = dest_b
		player_pos = dest_b
		hurt_invuln = 0.65
		brutal_flash_timer = 0.45
		hitstop_timer = 0.12
		slowmo_timer = 0.24
		shake_power = 10.5
		cam_zoom_punch = 0.11
		_play_sfx("brutal")
		_spawn_light_pillar(tpos, 84.0, Color(1.0, 0.20, 0.24), 0.52)
		_spawn_slash_ring(tpos, 175.0, pass_dir.angle(), true, Color(1.0, 0.24, 0.24), 0.40)
		_spawn_star_flare(tpos, Color(1.0, 0.90, 0.42), 78.0, 0.40)
		_spawn_hit_sparks(tpos, pass_dir, 20, Color(1.6, 0.55, 0.35))
		_trigger_impact_juice(1.18, Color(1.0, 0.22, 0.22), 0.34)
		_spawn_steam_plume(tpos, 9)
		tgt["exhausted"] = 0.0
		tgt["posture"] = float(tgt.get("max_posture", 100.0)) * 0.85
		if bool(tgt["is_boss"]) or _has_active_boss():
			boss_brutal_count += 1
		var has_blood: bool = GameState.has_khazan_skill("swift_blood")
		var has_brut_m: bool = GameState.has_khazan_skill("spirit_brutal")
		var heal_b: float = roundf(GameState.max_hp * (0.33 if has_blood else 0.16))
		GameState.heal_hp(heal_b)
		stamina = max_stamina
		var ember_gain: float = 2.5 if has_blood else 1.5
		_add_spirit(ember_gain)
		# 둠 이터널식 글로리 처형 리소스 순환 버스트 (체력·기력·불씨 3색 에너지가 플레이어에게 수급되는 시각 피드백!)
		_spawn_hit_sparks(tpos, (player_pos - tpos).normalized(), 8, Color(0.38, 1.0, 0.58))
		_spawn_hit_sparks(tpos, (player_pos - tpos).normalized(), 8, Color(1.0, 0.56, 0.18))
		_spawn_slash_ring(player_pos, 58.0, 0.0, true, Color(0.42, 1.0, 0.62), 0.28)
		dmg_texts.append({"pos": player_pos + Vector2(-58.0, -48.0), "txt": "처형 수급! HP+%d · 기력100%% · 불씨+%.1f" % [int(heal_b), ember_gain], "col": Color(0.48, 1.0, 0.68), "size": 14, "life": 1.25, "max_life": 1.25})
		if has_brut_m:
			for oi_b: int in range(enemies.size()):
				if oi_b != best_i and (enemies[oi_b]["pos"] as Vector2).distance_to(tpos) <= 220.0:
					enemies[oi_b]["groggy"] = maxf(float(enemies[oi_b].get("groggy", 0.0)), 1.6)
					dmg_texts.append({"pos": (enemies[oi_b]["pos"] as Vector2) + Vector2(0.0, -34.0), "txt": "공포 경직!", "col": Color(1.0, 0.32, 0.28), "size": 14, "life": 0.85, "max_life": 0.85})
		var brutal_mult: float = 6.9 if has_brut_m else 4.6
		_absorb_blood_essence(tgt)
		_add_link_gauge(28.0)
		_hit_enemy(best_i, GameState.atk * brutal_mult, true, true)
		_show_area_banner("브루탈 어택 · 처형", "BRUTAL ATTACK  ·  체력 +%d · 기력 100%% 회복" % int(heal_b), Color(1.0, 0.26, 0.24), 2.3)
		return true
	if not silent:
		_show_toast("주변에 탈진한 적이나 버스트 어택 중인 보스가 없습니다! (기력을 0으로 만드세요)", 1.8)
	return false

func _cast_spirit_slash() -> void:
	# 7인 영웅별 고유 [C] 불씨 방출 (불씨 2개 소모, 쿨타임 없이 즉발! '이연참' 습득 시 2단 진화!)
	if spirit_gauge < 2.0:
		_show_toast("불씨가 부족합니다! (필요: 불씨 2개 · 공격·패링·회피로 충전)", 1.6)
		return
	var hid: String = _get_hero_id()
	var vis: Dictionary = HERO_VISUALS.get(hid, HERO_VISUALS["paladin"]) as Dictionary
	var wcol: Color = _get_mage_element_color() if hid == "mage" else (Color(0.45, 0.92, 1.0) if (hid == "druid" and GameState.druid_form == 3) else (vis["w_col"] as Color))
	var is_double: bool = GameState.has_khazan_skill("spirit_double")
	spirit_gauge = maxf(0.0, spirit_gauge - 2.0)
	swing_anim = 1.0
	swing_dir = aim_dir
	facing_sign = 1.0 if aim_dir.x >= 0.0 else -1.0
	_impulse_squash(Vector2(1.38, 0.70))
	_play_sfx("brutal" if is_double else "crit")
	shake_power = maxf(shake_power, 7.6 if is_double else 6.0)
	cam_zoom_punch = maxf(cam_zoom_punch, 0.068 if is_double else 0.052)
	_trigger_impact_juice(0.66 if is_double else 0.42, wcol, 0.20 if is_double else 0.14)
	var sp_post: float = GameState.atk * (3.9 if is_double else 2.9)
	var sp_dmg: float = GameState.atk * (3.15 if is_double else 2.45)
	var hit_c: Vector2 = player_pos + aim_dir * 74.0

	match hid:
		"paladin":
			# 성기사 레온: 성광 일섬 (황금 성검 돌진 관통 + 천상 성광 빛기둥)
			attack_lunge_vel = aim_dir * (430.0 if is_double else 340.0)
			_spawn_slash_ring(hit_c, 150.0 if is_double else 132.0, aim_dir.angle(), false, Color(1.0, 0.90, 0.42), 0.32)
			_spawn_light_pillar(hit_c, 74.0 if is_double else 56.0, Color(1.0, 0.92, 0.48), 0.42)
			if is_double:
				_spawn_slash_ring(hit_c + aim_dir * 38.0, 142.0, aim_dir.angle() + 0.6, true, Color(1.0, 0.96, 0.72), 0.30)
			dmg_texts.append({"pos": player_pos + Vector2(-28.0, -36.0), "txt": "성광 이연참!" if is_double else "성광 일섬!", "col": Color(1.0, 0.92, 0.44), "size": 20, "life": 0.85, "max_life": 0.85})
		"berserker":
			# 광전사 토린: 용암 도끼 분쇄 (도약 쌍도끼 지면 폭발 + 흡혈)
			attack_lunge_vel = aim_dir * (450.0 if is_double else 360.0)
			_spawn_slash_ring(hit_c, 165.0 if is_double else 142.0, 0.0, true, Color(1.0, 0.28, 0.14), 0.34)
			_spawn_fx(hit_c, Color(1.0, 0.44, 0.16), 148.0)
			if is_double:
				_spawn_slash_ring(hit_c, 128.0, PI, true, Color(1.0, 0.76, 0.26), 0.28)
			GameState.heal_hp(roundf(GameState.max_hp * (0.10 if is_double else 0.06)))
			dmg_texts.append({"pos": player_pos + Vector2(-34.0, -36.0), "txt": "용암 연쇄 분쇄!" if is_double else "용암 도끼 분쇄!", "col": Color(1.0, 0.38, 0.20), "size": 20, "life": 0.85, "max_life": 0.85})
		"cleric":
			# 전투 성직자 세라: 천벌의 성광 파동 (성광 빛기둥 낙하 + 체력 회복 + 주변 기력 대파괴)
			attack_lunge_vel = aim_dir * 220.0
			_spawn_light_pillar(hit_c, 92.0 if is_double else 72.0, Color(1.0, 0.94, 0.56), 0.48)
			_spawn_slash_ring(hit_c, 168.0 if is_double else 142.0, 0.0, true, Color(1.0, 0.92, 0.46), 0.34)
			var c_heal: float = roundf(GameState.max_hp * (0.14 if is_double else 0.09))
			GameState.heal_hp(c_heal)
			dmg_texts.append({"pos": player_pos + Vector2(-34.0, -36.0), "txt": "천벌 성광 +%d" % int(c_heal), "col": Color(1.0, 0.96, 0.58), "size": 20, "life": 0.90, "max_life": 0.90})
		"elf":
			# 엘프 궁수 카일: 백스텝 도약 + 부채꼴 5~7발 고속 관통 폭풍 사격!
			attack_lunge_vel = -aim_dir * 290.0
			var arr_n: int = 7 if is_double else 5
			for ai_e: int in range(arr_n):
				var a_off: float = (float(ai_e) - float(arr_n - 1) * 0.5) * 0.14
				var ad_s: Vector2 = aim_dir.rotated(a_off)
				projectiles.append({
					"pos": player_pos + ad_s * 20.0, "vel": ad_s * 840.0,
					"dmg": sp_dmg * 0.62, "crit": true, "col": Color(0.45, 1.0, 0.72),
					"r": 9.5, "life": 1.35, "elem": "wind", "arrow": true, "pierce": 4
				})
			_spawn_slash_ring(player_pos + aim_dir * 28.0, 96.0, aim_dir.angle(), false, Color(0.42, 0.98, 0.68), 0.24)
			_spawn_star_flare(player_pos + aim_dir * 24.0, Color(0.55, 1.0, 0.76), 48.0, 0.24)
			dmg_texts.append({"pos": player_pos + Vector2(-34.0, -36.0), "txt": "폭풍 일제사격!" if is_double else "폭풍 관통 사격!", "col": Color(0.48, 1.0, 0.72), "size": 20, "life": 0.85, "max_life": 0.85})
			return
		"mage":
			# 대마법사 리아: 원소 붕괴포 (현재 원소 관통 광선 + 종착점 대폭발!)
			attack_lunge_vel = -aim_dir * 160.0
			var beam_len: float = 440.0
			var b_end: Vector2 = player_pos + aim_dir * beam_len
			beam_fx.append({"from": player_pos + aim_dir * 20.0, "to": b_end, "col": wcol, "w": 26.0 if is_double else 18.0, "life": 0.34, "max_life": 0.34})
			if is_double:
				beam_fx.append({"from": player_pos + aim_dir * 20.0, "to": player_pos + aim_dir.rotated(0.12) * beam_len, "col": Color(1.0, 0.96, 0.78), "w": 12.0, "life": 0.28, "max_life": 0.28})
				beam_fx.append({"from": player_pos + aim_dir * 20.0, "to": player_pos + aim_dir.rotated(-0.12) * beam_len, "col": Color(1.0, 0.96, 0.78), "w": 12.0, "life": 0.28, "max_life": 0.28})
			_spawn_fx(b_end, wcol, 130.0)
			_spawn_star_flare(player_pos + aim_dir * 22.0, wcol, 48.0, 0.24)
			dmg_texts.append({"pos": player_pos + Vector2(-34.0, -36.0), "txt": "이중 원소 붕괴포!" if is_double else "원소 붕괴포!", "col": wcol, "size": 20, "life": 0.85, "max_life": 0.85})
			for mi_b: int in range(enemies.size() - 1, -1, -1):
				var ep_m: Vector2 = enemies[mi_b]["pos"] as Vector2
				var proj_m: float = (ep_m - player_pos).dot(aim_dir)
				if proj_m > 0.0 and proj_m <= beam_len + 60.0:
					var perp_m: float = (ep_m - (player_pos + aim_dir * proj_m)).length()
					if perp_m <= (52.0 if is_double else 36.0) + float(enemies[mi_b]["r"]):
						_damage_enemy_posture(enemies[mi_b], sp_post)
						_hit_enemy(mi_b, sp_dmg, true, true)
			if mode == Mode.TAVERN and (dummy_pos - player_pos).dot(aim_dir) > 0.0:
				_hit_training_dummy(sp_dmg, true, true)
			return
		"necromancer":
			# 네크로맨서 릴리스: 거대 사령 낫 360도 수확 + 영혼 흡혈 + 관통 해골 파동 3발!
			attack_lunge_vel = aim_dir * 240.0
			_spawn_slash_ring(player_pos, 172.0 if is_double else 148.0, aim_dir.angle(), true, Color(0.78, 0.34, 1.0), 0.34)
			_spawn_slash_ring(player_pos, 132.0, aim_dir.angle() + PI, true, Color(0.36, 0.96, 0.78), 0.28)
			for nk_s: int in range(-1, 2):
				var nd_s: Vector2 = aim_dir.rotated(float(nk_s) * 0.24)
				projectiles.append({"pos": player_pos + nd_s * 24.0, "vel": nd_s * 540.0, "dmg": sp_dmg * 0.55, "crit": true, "col": Color(0.76, 0.36, 1.0), "r": 10.5, "life": 1.3, "elem": "dark", "pierce": 3})
			GameState.heal_hp(roundf(GameState.max_hp * (0.10 if is_double else 0.06)))
			hit_c = player_pos
			dmg_texts.append({"pos": player_pos + Vector2(-34.0, -36.0), "txt": "사령 낫 이중 수확!" if is_double else "사령 낫 영혼 수확!", "col": Color(0.82, 0.46, 1.0), "size": 20, "life": 0.85, "max_life": 0.85})
		_:
			# 대드루이드 노아: 야수의 폭풍 발톱 회오리 (+서리비룡 변신 시 만년빙 5갈래 브레스!)
			attack_lunge_vel = aim_dir * (400.0 if is_double else 320.0)
			_spawn_slash_ring(hit_c, 158.0 if is_double else 136.0, aim_dir.angle(), true, wcol, 0.32)
			_spawn_slash_ring(hit_c, 118.0, aim_dir.angle() + PI, true, Color(1.0, 0.92, 0.56), 0.26)
			if GameState.druid_form == 3:
				for fk_d: int in range(-2, 3):
					var fd_s: Vector2 = aim_dir.rotated(float(fk_d) * 0.18)
					projectiles.append({"pos": player_pos + fd_s * 20.0, "vel": fd_s * 640.0, "dmg": sp_dmg * 0.58, "crit": true, "col": Color(0.45, 0.94, 1.0), "r": 10.0, "life": 1.3, "elem": "ice", "pierce": 3})
			dmg_texts.append({"pos": player_pos + Vector2(-34.0, -36.0), "txt": "폭풍 발톱 이연격!" if is_double else "야수의 폭풍 발톱!", "col": wcol, "size": 20, "life": 0.85, "max_life": 0.85})

	_spawn_hit_sparks(hit_c, aim_dir, 16 if is_double else 10, Color(wcol.r * 1.4, wcol.g * 1.4, wcol.b * 1.4))
	_spawn_star_flare(hit_c, wcol, 56.0 if is_double else 46.0, 0.28)
	for i: int in range(enemies.size() - 1, -1, -1):
		var en: Dictionary = enemies[i]
		if (en["pos"] as Vector2).distance_to(hit_c) <= (172.0 if is_double else 146.0) + float(en["r"]):
			_damage_enemy_posture(en, sp_post)
			_hit_enemy(i, sp_dmg, true, true)
	if mode == Mode.TAVERN and dummy_pos.distance_to(hit_c) <= 165.0:
		_hit_training_dummy(sp_dmg, true, true)

func _activate_phantom_mode() -> void:
	# 《일곱 번째 불씨》 전용 [V] 불씨 점화(4불씨) / 진(眞) 일곱 번째 불씨 강림(7/7 완충!):
	# · 4~6불씨 소모 -> 영웅 고유 각성 + 처치 시 +1.4초 연장 + [V] 초신성 폭발
	# · 7/7 완충 소모 -> 체력 +30% 회복 · 링크 +40% · 15초 진 각성(공+55%) · 광역 기력 50% 파쇄 · 초신성 1.6배!
	if phantom_timer > 0.0:
		_trigger_ember_supernova()
		return
	# 6버튼 스마트 통합 [V]: 불씨 2~3칸이면 [C]를 따로 안 눌러도 자동 '불씨 일섬' 발동!
	if spirit_gauge >= 2.0 and spirit_gauge < 4.0:
		_cast_spirit_slash()
		return
	if spirit_gauge < 2.0:
		_show_toast("불씨 해방에는 불씨 2칸 이상 필요합니다! (2:일섬 · 4:각성 · 7:Ω 메가 초월)", 2.0)
		return
	var hid: String = _get_hero_id()
	var vis: Dictionary = HERO_VISUALS.get(hid, HERO_VISUALS["paladin"]) as Dictionary
	var wcol: Color = _get_mage_element_color() if hid == "mage" else (vis["w_col"] as Color)
	var ph_ext: bool = GameState.has_khazan_skill("spirit_phantom")
	var is_true_seventh: bool = (spirit_gauge >= 7.0)
	true_seventh_active = is_true_seventh
	if is_true_seventh:
		spirit_gauge = 0.0
		phantom_timer = 18.0 if ph_ext else 15.0
		GameState.heal_hp(roundf(GameState.max_hp * 0.30))
		_add_link_gauge(40.0)
		for ei_7: int in range(enemies.size() - 1, -1, -1):
			var en_7: Dictionary = enemies[ei_7]
			if (en_7["pos"] as Vector2).distance_to(player_pos) <= 320.0 + float(en_7["r"]):
				_damage_enemy_posture(en_7, float(en_7.get("max_posture", 100.0)) * 0.55)
				_hit_enemy(ei_7, GameState.atk * 1.9, true, true)
	else:
		spirit_gauge = maxf(0.0, spirit_gauge - 4.0)
		phantom_timer = 13.0 if ph_ext else 9.0
	ember_ignite_kills = 0
	ember_smite_cd = 0.45
	stamina = max_stamina
	_play_sfx("mega_evolve")
	_play_sfx("brutal")
	hitstop_timer = 0.10 if is_true_seventh else 0.075
	shake_power = 11.5 if is_true_seventh else 9.0
	cam_zoom_punch = 0.12 if is_true_seventh else 0.09
	_spawn_light_pillar(player_pos, 128.0 if is_true_seventh else 92.0, Color(1.0, 0.88, 0.34) if is_true_seventh else wcol, 0.65)
	_spawn_mega_burst(player_pos, Color(1.0, 0.88, 0.32) if is_true_seventh else wcol, true)
	var mega_titles: Dictionary = {
		"paladin": "Ω 태양의 대성기사 · 레온",
		"berserker": "Ω 용암 심장의 군주 · 토린",
		"cleric": "Ω 대천사 성녀 · 세라",
		"elf": "Ω 천공 폭풍의 신궁 · 카일",
		"mage": "Ω 오원소 대현자 · 리아",
		"druid": "Ω 원시 신수왕 · 노아",
		"necromancer": "Ω 심연의 사신여왕 · 릴리스"
	}
	var ph_perks: Dictionary = {
		"paladin": "황금 성광 파동 · [Q] 트리플 심판의 성광 해방 · 처치 시 +1.4초 연장",
		"berserker": "저체력 최대 +65% · [Q] 용암 대폭풍 해방 · 처치 시 +1.4초 연장",
		"cleric": "천벌 낙뢰 + 치유 · [Q] 오성 천벌성역 해방 · 처치 시 +1.4초 연장",
		"elf": "초고속 회피 · [Q] 쌍둥이 분신 9연발 해방 · 처치 시 +1.4초 연장",
		"mage": "Q 쿨 가속 · [Q] 삼중 원소 메테오 해방 · 처치 시 +1.4초 연장",
		"druid": "이속 +35% · [Q] 신수 삼위일체 해방 · 처치 시 +1.4초 연장",
		"necromancer": "추적 영혼불 · [Q] 사신 영혼 대폭발 해방 · 처치 시 +1.4초 연장"
	}
	var m_ptex: Texture2D = hero_portraits.get(hid, hero_textures.get(hid, null)) as Texture2D
	_trigger_mega_cutin(
		str(mega_titles.get(hid, "Ω 성화 초월 각성!")),
		("7/7 진(眞) 각성 · 체력+30% · 공+55% · " + str(ph_perks.get(hid, "[Q] 메가 비기 해방!"))) if is_true_seventh else ("불씨 점화 각성 · " + str(ph_perks.get(hid, "[Q] 메가 비기 활성화!"))),
		Color(1.0, 0.88, 0.32) if is_true_seventh else wcol, m_ptex, false
	)
	_spawn_slash_ring(player_pos, 260.0 if is_true_seventh else 195.0, 0.0, true, Color(1.0, 0.84, 0.28) if is_true_seventh else Color(1.0, 0.62, 0.20), 0.44)
	_spawn_slash_ring(player_pos, 185.0 if is_true_seventh else 145.0, PI * 0.5, true, wcol, 0.36)
	_spawn_star_flare(player_pos, Color(1.0, 0.96, 0.66), 92.0 if is_true_seventh else 72.0, 0.40)
	_trigger_impact_juice(1.20 if is_true_seventh else 0.95, Color(1.0, 0.80, 0.28) if is_true_seventh else Color(1.0, 0.56, 0.20), 0.34 if is_true_seventh else 0.28)

func _trigger_ember_supernova() -> void:
	# 각성 종료 또는 [V] 재입력 시 발동하는 마무리 광역 대폭발 (처치 수 & 진 각성 여부에 비례해 위력 폭증!)
	var was_true7: bool = true_seventh_active
	phantom_timer = 0.0
	true_seventh_active = false
	var hid: String = _get_hero_id()
	var vis: Dictionary = HERO_VISUALS.get(hid, HERO_VISUALS["paladin"]) as Dictionary
	var wcol: Color = _get_mage_element_color() if hid == "mage" else (vis["w_col"] as Color)
	var nova_r: float = (310.0 if was_true7 else 255.0) + float(mini(6, ember_ignite_kills)) * 18.0
	var nova_dmg: float = GameState.atk * (3.2 + float(mini(8, ember_ignite_kills)) * 0.35) * (1.60 if was_true7 else 1.0)
	ember_ignite_kills = 0
	hurt_invuln = maxf(hurt_invuln, 0.55)
	hitstop_timer = maxf(hitstop_timer, 0.09)
	slowmo_timer = maxf(slowmo_timer, 0.22)
	shake_power = maxf(shake_power, 11.0)
	cam_zoom_punch = maxf(cam_zoom_punch, 0.11)
	_play_sfx("brutal")
	_play_sfx("forge_done")
	_spawn_light_pillar(player_pos, 128.0, Color(1.0, 0.68, 0.22), 0.58)
	_spawn_slash_ring(player_pos, nova_r, 0.0, true, Color(1.0, 0.34, 0.18), 0.44)
	_spawn_slash_ring(player_pos, nova_r * 0.72, PI * 0.5, true, wcol, 0.38)
	_spawn_star_flare(player_pos, Color(1.0, 0.94, 0.58), 86.0, 0.40)
	_spawn_hit_sparks(player_pos, aim_dir, 26, Color(1.6, 1.15, 0.38))
	_trigger_impact_juice(1.20, Color(1.0, 0.44, 0.18), 0.34)
	dmg_texts.append({"pos": player_pos + Vector2(-74.0, -56.0), "vel": Vector2(0.0, -58.0), "txt": "잿빛 초신성!! SUPERNOVA!", "col": Color(1.0, 0.88, 0.34), "size": 22, "life": 1.20, "max_life": 1.20})
	for ni: int in range(enemies.size() - 1, -1, -1):
		if (enemies[ni]["pos"] as Vector2).distance_to(player_pos) <= nova_r + float(enemies[ni]["r"]):
			_damage_enemy_posture(enemies[ni], nova_dmg * 1.10)
			_hit_enemy(ni, nova_dmg, true, true)
	if mode == Mode.TAVERN and dummy_pos.distance_to(player_pos) <= nova_r + 42.0:
		_hit_training_dummy(nova_dmg, true, true)

func _toggle_combat_stance() -> void:
	# D&D 2 아케이드 단순화: 인왕식 전투 태세 전환 제거
	return

func _absorb_blood_essence(_en: Dictionary) -> void:
	# D&D 2 아케이드 단순화: V Rising식 혈액 정수 시스템 제거
	return

func _get_blood_essence_label() -> String:
	if blood_timer <= 0.0 or blood_type == "":
		return ""
	match blood_type:
		"warrior":
			return "전사의 피 %d%% (공격·기력파괴↑)" % blood_quality
		"scholar":
			return "마술사의 피 %d%% (Q쿨-25%%·위력↑)" % blood_quality
		"rogue":
			return "약탈자의 피 %d%% (이속+20%%·치명↑)" % blood_quality
		"lord":
			return "군주의 피 %d%% (올스탯+재생)" % blood_quality
		_:
			return ""

func _get_blood_essence_color() -> Color:
	match blood_type:
		"warrior":
			return Color(1.0, 0.28, 0.28)
		"scholar":
			return Color(0.76, 0.42, 1.0)
		"rogue":
			return Color(0.36, 0.96, 0.72)
		"lord":
			return Color(1.0, 0.84, 0.30)
		_:
			return Color(0.92, 0.32, 0.36)

func _add_link_gauge(amount: float) -> void:
	# 그랑블루 판타지: 리링크 스타일 링크 게이지 (도란 동행 시 충전량 1.35배!)
	var was_full: bool = link_gauge >= 100.0
	var doran_m: float = 1.35 if _is_doran_active_in_room() else 1.0
	link_gauge = minf(100.0, link_gauge + amount * doran_m)
	if not was_full and link_gauge >= 100.0:
		_play_sfx("fairy")
		_spawn_slash_ring(player_pos, 108.0, 0.0, true, Color(1.0, 0.88, 0.34), 0.36)
		_spawn_star_flare(player_pos, Color(1.0, 0.94, 0.56), 46.0, 0.30)
		dmg_texts.append({"pos": player_pos + Vector2(-58.0, -56.0), "vel": Vector2(0.0, -52.0), "txt": "합동 오의 준비 완료 — 링크 버스트!", "col": Color(1.0, 0.92, 0.38), "size": 17, "life": 1.25, "max_life": 1.25})

func _trigger_link_burst() -> void:
	# 그랑블루 리링크 × 메타포 리판타지오: [G] 링크 버스트 5연타 오의 + 대각선 영웅 컷인!
	if link_cutin_t > 0.0 or link_burst_hits_left > 0:
		return
	if mode == Mode.DUNGEON and link_gauge < 100.0:
		_show_toast("링크 게이지가 부족합니다! (현재 %d%% / 100%% · 패링·간파·처형·3타로 충전)" % int(roundf(link_gauge)), 1.8)
		return
	if mode == Mode.TAVERN and link_gauge < 100.0:
		_show_toast("훈련 모드: 합동 오의 발동", 1.8)
	link_gauge = 0.0
	var hid: String = _get_hero_id()
	var vis: Dictionary = HERO_VISUALS.get(hid, HERO_VISUALS["paladin"]) as Dictionary
	var wcol: Color = _get_mage_element_color() if hid == "mage" else (vis["w_col"] as Color)
	var burst_names: Dictionary = {
		"paladin": "성광 심판 연쇄 — JUDGMENT CHAIN",
		"berserker": "용암 대지 붕괴 — MAGMA CATACLYSM",
		"cleric": "천상 대성광 — SERAPHIC RADIANCE",
		"elf": "폭풍 천공 연사 — TEMPEST VOLLEY",
		"mage": "오원소 성운 붕괴 — ARCANE SUPERNOVA",
		"druid": "원시 자연의 포효 — PRIMAL APEX",
		"necromancer": "명계 영혼 절단 — REAPER ECLIPSE"
	}
	link_burst_dual = (mode == Mode.DUNGEON and _is_doran_active_in_room())
	link_cutin_title = ("합동 오의: " if link_burst_dual else "LINK BURST: ") + str(burst_names.get(hid, "불씨 연쇄 폭발"))
	link_cutin_t = link_cutin_max
	link_burst_hits_left = 5
	link_burst_cd = 0.04
	hurt_invuln = 1.35
	# 타겟 중심 자동 탐색 (가장 가까운 적 우선, 없으면 조준 전방 또는 훈련 허수아비)
	var best_c: Vector2 = player_pos + aim_dir * 96.0
	if mode == Mode.TAVERN and dummy_pos.distance_to(player_pos) < 320.0:
		best_c = dummy_pos
	else:
		var best_d: float = 420.0
		for en_l: Dictionary in enemies:
			var d_l: float = (en_l["pos"] as Vector2).distance_to(player_pos)
			if d_l < best_d:
				best_d = d_l
				best_c = en_l["pos"] as Vector2
	link_burst_center = best_c
	_play_sfx("mega_evolve")
	_play_sfx("brutal")
	_trigger_impact_juice(1.15, wcol, 0.32)
	shake_power = maxf(shake_power, 9.5)
	cam_zoom_punch = maxf(cam_zoom_punch, 0.10)
	if link_burst_dual:
		_doran_say("지금이오! 두 불씨를 하나로 모아 체인 버스트!", 3.2)

func _update_link_burst(dt: float) -> void:
	if link_burst_hits_left <= 0:
		return
	link_burst_cd -= dt
	if link_burst_cd > 0.0:
		return
	link_burst_cd = 0.085
	var hit_idx: int = 6 - link_burst_hits_left
	link_burst_hits_left -= 1
	var is_fin: bool = (link_burst_hits_left == 0)
	var hid: String = _get_hero_id()
	var vis: Dictionary = HERO_VISUALS.get(hid, HERO_VISUALS["paladin"]) as Dictionary
	var wcol: Color = _get_mage_element_color() if hid == "mage" else (vis["w_col"] as Color)
	# 살아있는 적 추적 업데이트
	if not enemies.is_empty():
		var best_d2: float = 460.0
		for en_t: Dictionary in enemies:
			var d2: float = (en_t["pos"] as Vector2).distance_to(player_pos)
			if d2 < best_d2:
				best_d2 = d2
				link_burst_center = en_t["pos"] as Vector2
	var jitter: Vector2 = Vector2(cos(float(hit_idx) * 1.4), sin(float(hit_idx) * 1.4)) * (0.0 if is_fin else 34.0)
	var strike_p: Vector2 = link_burst_center + jitter
	var rad_l: float = 225.0 if is_fin else 165.0
	var dmg_l: float = GameState.atk * ((2.65 if link_burst_dual else 2.10) if is_fin else (1.15 if link_burst_dual else 0.90))
	_play_sfx("brutal" if is_fin else "crit")
	shake_power = maxf(shake_power, 10.5 if is_fin else 5.8)
	cam_zoom_punch = maxf(cam_zoom_punch, 0.11 if is_fin else 0.045)
	_spawn_slash_ring(strike_p, rad_l, float(hit_idx) * 0.92, is_fin, Color(1.0, 0.88, 0.36) if is_fin else wcol, 0.36 if is_fin else 0.24)
	_spawn_star_flare(strike_p, Color(1.0, 0.94, 0.62) if is_fin else wcol, 72.0 if is_fin else 42.0, 0.34 if is_fin else 0.22)
	_spawn_hit_sparks(strike_p, Vector2.from_angle(float(hit_idx) * 1.15), 22 if is_fin else 12, Color(1.5, 1.2, 0.45))
	if is_fin:
		_spawn_light_pillar(strike_p, 118.0, wcol, 0.56)
		_trigger_impact_juice(1.22, Color(1.0, 0.84, 0.32), 0.32)
		if link_burst_dual:
			_spawn_light_pillar(strike_p + Vector2(36.0, 0.0), 86.0, Color(1.0, 0.86, 0.30), 0.58)
			doran_pos = strike_p + Vector2(-44.0, 12.0)
			dmg_texts.append({"pos": strike_p + Vector2(-68.0, -64.0), "vel": Vector2(0.0, -56.0), "txt": "DUAL CHAIN BURST!!", "col": Color(1.0, 0.92, 0.38), "size": 24, "life": 1.25, "max_life": 1.25})
	for ei_l: int in range(enemies.size() - 1, -1, -1):
		if (enemies[ei_l]["pos"] as Vector2).distance_to(strike_p) <= rad_l + float(enemies[ei_l]["r"]):
			_damage_enemy_posture(enemies[ei_l], dmg_l * 0.95)
			_hit_enemy(ei_l, dmg_l, true, is_fin)
	if mode == Mode.TAVERN and dummy_pos.distance_to(strike_p) <= rad_l + 48.0:
		_hit_training_dummy(dmg_l, true, is_fin)

func _grant_boss_lacrima_on_defeat() -> void:
	# 전사 유해 기록 (다음 출격 시 백골 유해 회수 이벤트 연결!)
	if GameState.fallen_corpses.size() < 3:
		var hd_d: Dictionary = _get_hero_dict()
		GameState.fallen_corpses.append({
			"hero_name": str(hd_d["name"]),
			"stage": current_stage_idx + 1,
			"gold": maxi(20, int(GameState.gold * 0.15)),
			"mat": "",
			"legacy_atk": 2.0,
			"legacy_hp": 12.0
		})
	# 카잔식 보스전 패배 시에도 깎은 보스 체력 비율만큼 '투혼의 라크리마(XP+골드)' 지급!
	for en: Dictionary in enemies:
		if bool(en["is_boss"]):
			var dmg_ratio: float = clampf(1.0 - float(en["hp"]) / maxf(1.0, float(en["max_hp"])), 0.0, 1.0)
			var lac_xp: int = maxi(20, int(roundf(dmg_ratio * float(140 + current_stage_idx * 65))))
			var lac_g: int = maxi(15, int(roundf(dmg_ratio * float(90 + current_stage_idx * 45))))
			GameState.add_gold(lac_g)
			GameState.gain_xp(lac_xp)
			_show_toast("군주와의 사투에서 투혼의 라크리마 흡수! (+%d XP · +%dG) 선술집에서 재정비하세요." % [lac_xp, lac_g], 4.8)
			return
	_show_toast("영웅이 쓰러졌습니다... 귀환의 불씨가 당신을 선술집으로 이끕니다.", 3.5)

func _trigger_mega_cutin(title: String, sub: String, col: Color, tex: Texture2D, is_boss: bool) -> void:
	area_banner_timer = 0.0
	mega_cutin_state = {"t": 0.0, "dur": 1.45, "title": title, "sub": sub, "col": col, "tex": tex, "is_boss": is_boss}

func _spawn_mega_burst(pos: Vector2, col: Color, is_hero_mega: bool) -> void:
	# 메가진화 시그니처 시퀀스: 공명 구체 수축(0.32s) -> 껍질 파쇄 대폭발 + Ω 문장 섬광(0.68s)!
	mega_bursts.append({"pos": pos, "col": col, "t": 0.0, "dur": 1.0, "is_hero": is_hero_mega})

func _use_potion() -> void:
	if GameState.use_potion():
		_play_sfx("potion")
		_impulse_squash(Vector2(0.84, 1.20))
		_show_toast("비약을 마셔 생명의 불꽃을 되살렸습니다! (남은 포션: %d)" % GameState.potions)
		# 소울라이크 보스 물약 마시기 캐치 (보스가 그로기/선딜이 아닐 때 즉각 견제!)
		if mode == Mode.DUNGEON:
			for be_p: Dictionary in enemies:
				if bool(be_p["is_boss"]) and float(be_p.get("groggy", 0.0)) <= 0.0 and float(be_p.get("exhausted", 0.0)) <= 0.0 and float(be_p.get("windup", 0.0)) <= 0.0:
					var bd_p: Vector2 = (player_pos - (be_p["pos"] as Vector2)).normalized()
					be_p["windup"] = 0.24
					be_p["windup_max"] = 0.24
					be_p["windup_dir"] = bd_p
					be_p["windup_type"] = "charge"
					_play_sfx("warn")
					dmg_texts.append({"pos": (be_p["pos"] as Vector2) + Vector2(-46.0, -56.0), "txt": "물약 캐치 돌진!", "col": Color(1.0, 0.34, 0.24), "size": 17, "life": 1.05, "max_life": 1.05})
					break
	elif GameState.potions <= 0:
		_show_toast("남은 포션이 없습니다!", 1.8)
	else:
		_show_toast("체력이 이미 가득 차 있습니다.", 1.6)

func _interact() -> void:
	if mode == Mode.TAVERN:
		if player_pos.distance_to(portal_pos) < 92.0:
			_start_dungeon(current_stage_idx)
			return
		if player_pos.distance_to(shadow_pos) < 88.0:
			_open_shadow_intel()
			return
		if player_pos.distance_to(merchant_pos) < 88.0:
			_open_shop()
			return
		if player_pos.distance_to(smith_pos) < 96.0 or player_pos.distance_to(anvil_pos) < 96.0:
			_open_forge()
			return
		if player_pos.distance_to(monument_pos) < 88.0:
			_open_compendium_modal(1)
			return
		# 등불 기사 도란 대화 & 3단계 최후의 건배(황금 등불 서약) 완료!
		if player_pos.distance_to(doran_tavern_pos) < 96.0:
			if GameState.doran_quest_stage == 2:
				GameState.doran_quest_stage = 3
				GameState.max_potions += 1
				GameState.potions = GameState.max_potions
				GameState.save_game(true)
				_play_sfx("level_up")
				_play_sfx("fairy")
				_spawn_light_pillar(doran_tavern_pos, 72.0, Color(1.0, 0.88, 0.36), 0.72)
				AchievementI18nMod.unlock("fellowship")
				AchievementI18nMod.unlock("doran_savior")
				_start_story_seq("doran_quest_3", DoranQuestDirectorMod.get_stage_dialogue(3), true)
			else:
				_start_story_seq("doran_chat_" + str(GameState.doran_quest_stage), DoranQuestDirectorMod.get_tavern_chat(GameState.doran_quest_stage), true)
			return
		for th: Dictionary in tavern_heroes:
			if str(th["id"]) == _get_hero_id() and not needs_initial_hero_pick:
				continue
			if player_pos.distance_to(th["pos"] as Vector2) < 76.0:
				var bond_hid: String = str(th["id"])
				var bond_d: Dictionary = StageGimmicksMod.get_companion_bond(bond_hid, GameState.cleared_stages)
				companion_bond_id = str(bond_d.get("buff_id", ""))
				AchievementI18nMod.unlock("fellowship")
				var bond_beats: Array[Dictionary] = [{
					"speaker": str(bond_d["speaker"]),
					"role": str(bond_d["role"]),
					"portrait": bond_hid,
					"col": bond_d["col"] as Color,
					"text": str(bond_d["text"])
				}]
				_start_story_seq("bond_" + bond_hid + "_" + str(GameState.cleared_stages), bond_beats, true)
				return
	else:
		var room: Dictionary = rooms[cur_room_idx]
		if special_arena_mode == "lord_defense":
			lord_kneel_taunt = not lord_kneel_taunt
			if lord_kneel_taunt:
				player_vel = Vector2.ZERO
				facing_sign = -1.0
				_play_sfx("guard_up")
				_show_toast("황금 면사포를 두르고 중앙에 무릎을 꿇었습니다... (고인물 심리전!)", 2.4)
			return
		if not corpse_carve.is_empty() and player_pos.distance_to(corpse_carve["pos"] as Vector2) < 130.0:
			_play_sfx("carve")
			_show_toast("[E] 키를 1.2초간 꾹 눌러 군주의 불씨 핵을 흡수하세요!", 1.8)
			return
		# 도란 퀘스트 2단계: 식어버린 고대 화로 [E] 점화!
		if doran_event_kind == "brazier" and not doran_event_done_in_room and bool(room.get("cleared", false)) and player_pos.distance_to(doran_event_pos) < 116.0:
			doran_event_done_in_room = true
			GameState.doran_quest_stage = 2
			GameState.add_gold(100)
			GameState.max_hp += 15.0
			GameState.hp = minf(GameState.max_hp, GameState.hp + 45.0)
			GameState.save_game(true)
			_play_sfx("forge_done")
			_play_sfx("fairy")
			_spawn_light_pillar(doran_event_pos, 86.0, Color(1.0, 0.86, 0.34), 0.75)
			_start_story_seq("doran_quest_2", DoranQuestDirectorMod.get_stage_dialogue(2), true)
			return
		# 소울라이크·카잔식 보스 관문 앞 '등불 기사 도란 황금 소환 사인' [E] 조력 요청 / 취소!
		if _has_boss_summon_sign_here():
			var sign_pos: Vector2 = Vector2(ROOM_W - 156.0, ROOM_H * 0.5 + 96.0)
			if player_pos.distance_to(sign_pos) < 88.0:
				doran_summoned = not doran_summoned
				if doran_summoned:
					_play_sfx("fairy")
					_play_sfx("forge_done")
					_spawn_light_pillar(sign_pos, 68.0, Color(1.0, 0.84, 0.32), 0.55)
					_show_toast("등불 기사 도란에게 조력을 요청했습니다! 보스 방 진입 시 함께 참전합니다. (보스 HP +20%% 협동 보정)", 4.4)
				else:
					_play_sfx("ui_hover")
					_show_toast("조력 요청을 거두고 1:1 단독 토벌에 나섭니다! (단독 격파 시 명예 보너스 골드)", 3.2)
				return
		# 선대 영웅 백골 유해 회수 (출발/1번 방에 남아있는 전사 영웅의 유품 계승!)
		if cur_room_idx <= 1 and not GameState.fallen_corpses.is_empty():
			for ci_f: int in range(GameState.fallen_corpses.size()):
				var fc_pos: Vector2 = Vector2(ROOM_W * 0.36 + float(ci_f % 3) * 70.0, ROOM_H * 0.58)
				if player_pos.distance_to(fc_pos) < 86.0:
					var msg_fc: String = GameState.scavenge_corpse(ci_f)
					_play_sfx("fairy")
					_spawn_light_pillar(fc_pos, 58.0, Color(1.0, 0.90, 0.45), 0.50)
					_doran_say("먼저 떠난 벗의 불씨가 그대의 검에 깃들었소.", 3.6)
					_show_toast(msg_fc, 4.5)
					return
		if bool(room.get("has_shrine", false)) and not bool(room.get("shrine_used", false)) and player_pos.distance_to(room["shrine_pos"] as Vector2) < 82.0:
			room["shrine_used"] = true
			shrine_buff_type = str(room.get("shrine_kind", "frenzy"))
			shrine_buff_timer = 15.0
			shrine_heal_tick = 0.0
			var sp_pos: Vector2 = room["shrine_pos"] as Vector2
			var s_col: Color = Color(1.0, 0.38, 0.22) if shrine_buff_type == "frenzy" else (Color(0.38, 0.94, 1.0) if shrine_buff_type == "haste" else Color(1.0, 0.88, 0.38))
			var s_msg: String = "광란의 성소 축복 (15초)! 공격력 +30% · 공속 대폭 상승!" if shrine_buff_type == "frenzy" else ("신속의 성소 축복 (15초)! 이속 +32% · 기력 초고속 회복!" if shrine_buff_type == "haste" else "수호의 성소 축복 (15초)! 받는 피해 -40% · 지속 치유!")
			_play_sfx("parry")
			_spawn_light_pillar(sp_pos, 58.0, s_col, 0.55)
			_spawn_star_flare(sp_pos, s_col, 48.0, 0.34)
			_show_toast(s_msg, 3.6)
			return
		if bool(room["has_chest"]) and not bool(room["chest_opened"]) and player_pos.distance_to(room["chest_pos"] as Vector2) < 72.0:
			room["chest_opened"] = true
			if bool(room["chest_is_mimic"]):
				_play_sfx("trap")
				_spawn_enemy("mimic", room["chest_pos"] as Vector2, 1.0 + float(current_stage_idx) * 0.42)
				room["cleared"] = false
				_show_toast("기만당한 탐욕! 보물상자가 날카로운 이빨을 드러냅니다!")
			else:
				_play_sfx("fairy")
				var g_gain: int = 55 + current_stage_idx * 22
				GameState.add_gold(g_gain)
				# D&D 2 보물상자 황금 분수: 금화·오일병·단검이 사방으로 쏟아짐!
				dnd_ring.add_item_stock("dagger", 3)
				dnd_ring.add_item_stock("oil", 1)
				for fj: int in range(6):
					var fa_c: float = float(fj) * (TAU / 6.0)
					_spawn_xp_gem((room["chest_pos"] as Vector2) + Vector2(cos(fa_c) * 34.0, sin(fa_c) * 20.0), "gold", 10)
				var chest_got_gear: bool = randf() < 0.45
				_spawn_loot_drop((room["chest_pos"] as Vector2) + Vector2(0.0, 26.0), chest_got_gear, "chest")
				if chest_got_gear:
					_show_toast("고대 보물상자 개봉! +%dG · 오일병/단검 · 장비 빛기둥 분출!" % g_gain)
				else:
					_show_toast("고대 보물상자 개봉! +%dG · 화염 오일병 +1 · 단검 +3 획득!" % g_gain)
			return
		if bool(room["has_book"]) and not bool(room["book_opened"]) and player_pos.distance_to(room["book_pos"] as Vector2) < 72.0:
			room["book_opened"] = true
			if bool(room["book_is_mimic"]):
				_play_sfx("trap")
				_spawn_enemy("book_monster", room["book_pos"] as Vector2, 1.0 + float(current_stage_idx) * 0.42)
				room["cleared"] = false
				_show_toast("금기의 저주! 고대 마도서가 눈을 뜨며 습격해 옵니다!")
			else:
				_play_sfx("magic")
				GameState.add_permanent_bonus(3.0, 0.0, 0.0, 0.0)
				_show_toast("고대 비전서 해독! 영웅의 공격력이 영구히 +3 상승했습니다!")
			return
		if str(room["type"]) == "rescue" and bool(room["cleared"]) and not bool(room.get("rescued", false)) and player_pos.distance_to(Vector2(ROOM_W * 0.5, ROOM_H * 0.32)) < 92.0:
			room["rescued"] = true
			GameState.add_gold(65)
			GameState.add_permanent_bonus(4.0, 0.0, 0.0, 0.0)
			_play_sfx("parry")
			_spawn_star_flare(Vector2(ROOM_W * 0.5, ROOM_H * 0.32), Color(1.0, 0.90, 0.38), 46.0, 0.32)
			_show_toast("정찰병 구출! (+65G · 공격+4) \"피의 제단 동쪽 벽에 미세한 균열이 있더군... 칼로 3번 부숴보게!\"", 5.5)
			return
		# 할로우 나이트·소울라이크식 철창 숏컷 레버 [E]
		if bool(room.get("has_lever", false)) and not shortcut_gate_open and bool(room["cleared"]):
			var lv_p: Vector2 = room.get("lever_pos", Vector2(ROOM_W * 0.5, ROOM_H - 126.0)) as Vector2
			if player_pos.distance_to(lv_p) < 88.0:
				shortcut_gate_open = true
				_play_sfx("forge_done")
				_play_sfx("parry")
				shake_power = maxf(shake_power, 7.0)
				_spawn_light_pillar(lv_p, 64.0, Color(1.0, 0.84, 0.34), 0.55)
				_show_area_banner("철창 숏컷 개방!", "축복의 화로(요정의 샘)와 직결되는 지름길이 열렸습니다", Color(1.0, 0.86, 0.38), 3.0)
				_show_toast("숏컷 철창 개방! 이제 축복의 화로와 정예·보스 구역을 바로 오갈 수 있습니다!", 4.5)
				return
		# 할로우 나이트 코니퍼 오마주: 방랑 지도 제작자 카르토 [E]
		if str(room["type"]) == "cartographer" and player_pos.distance_to(Vector2(ROOM_W * 0.52, ROOM_H * 0.44)) < 110.0:
			if not stage_map_bought:
				var map_fee: int = 30 if GameState.gold >= 30 else 0
				if map_fee > 0:
					GameState.add_gold(-map_fee)
				stage_map_bought = true
				_play_sfx("paper_open")
				_play_sfx("fairy")
				_spawn_star_flare(Vector2(ROOM_W * 0.52, ROOM_H * 0.44), Color(1.0, 0.90, 0.52), 54.0, 0.36)
				_show_area_banner("심연의 구역 지도 획득", "[Tab] 양피지 지도에 미탐험 구역 윤곽이 새겨졌습니다", Color(1.0, 0.88, 0.48), 3.0)
				var fee_s: String = "30G로 " if map_fee > 0 else "무료 선물로 "
				_show_toast("카르토: \"허허, %s이 구역의 초안 지도를 넘겨주지! [Tab]을 눌러보게.\"" % fee_s, 4.6)
			else:
				_play_sfx("paper_open")
				_show_toast("카르토: \"아직 발길 닿지 않은 열린 통로(?)와 균열된 벽을 유심히 살펴보게나!\"", 3.6)
			return
		if str(room["type"]) == "camp" and player_pos.distance_to(Vector2(ROOM_W * 0.5, ROOM_H * 0.45)) < 110.0:
			_open_camp_menu()
			return
		if str(room["type"]) == "secret" and not bool(room.get("secret_claimed", false)) and player_pos.distance_to(Vector2(ROOM_W * 0.5, ROOM_H * 0.5)) < 96.0:
			room["secret_claimed"] = true
			var bmat: String = str(BOSS_SIZES[current_stage_idx]["mat"])
			GameState.add_material(bmat, 1)
			GameState.add_permanent_bonus(6.0, 30.0, 0.0, 0.03)
			_play_sfx("forge_done")
			_spawn_star_flare(Vector2(ROOM_W * 0.5, ROOM_H * 0.5), Color(0.78, 0.48, 1.0), 56.0, 0.38)
			_show_toast("비밀 비경 성물 획득! [%s] + 영구 공격+6 · 체력+30 · 치명타+3%%!" % bmat, 4.8)
			return
		if bool(room.get("has_trial", false)) and bool(room["cleared"]) and int(room.get("trial_state", 0)) == 0 and player_pos.distance_to(room["trial_pos"] as Vector2) < 92.0:
			room["trial_state"] = 1
			room["cleared"] = false
			var t_scale: float = (1.0 + float(current_stage_idx) * 0.42) * 1.18
			var t_center: Vector2 = room["trial_pos"] as Vector2
			_spawn_enemy("warrior", t_center + Vector2(-140.0, -90.0), t_scale, true)
			_spawn_enemy("charger", t_center + Vector2(-140.0, 90.0), t_scale, true)
			_spawn_enemy("mage", t_center + Vector2(60.0, -110.0), t_scale, false)
			_spawn_enemy("skeleton", t_center + Vector2(60.0, 110.0), t_scale, false)
			_play_sfx("boss_roar")
			shake_power = maxf(shake_power, 7.5)
			_spawn_light_pillar(t_center, 72.0, Color(0.86, 0.26, 0.96), 0.55)
			_trigger_impact_juice(0.72, Color(0.86, 0.24, 0.96), 0.22)
			_doran_say("심연의 시련을 받아들였군! 물러서지 마시오!", 3.6)
			_show_area_banner("심연의 시련 개시!", "엘리트 2기 포함 시련 군단을 격파하면 전설 유물 · +110G · 영구 치명타 +2%!", Color(0.88, 0.34, 1.0), 3.2)
			return
		if bool(room.get("has_ritual", false)) and bool(room["cleared"]) and not bool(room.get("ritual_claimed", false)) and player_pos.distance_to(Vector2(ROOM_W * 0.5, ROOM_H * 0.52)) < 88.0:
			room["ritual_claimed"] = true
			var prog_r: Dictionary = GameState.get_prog()
			prog_r["sp"] = int(prog_r.get("sp", 0)) + 1
			GameState.sp = int(prog_r["sp"])
			GameState.save_game()
			_play_sfx("fairy")
			_show_toast("고대 수련 제단 활성화! 스킬 포인트 +1 획득 — 원하는 무술을 습득하세요!", 3.2)
			_open_skill_tree_menu()
			return
		if str(room["type"]) == "well" and player_pos.distance_to(Vector2(ROOM_W * 0.5, ROOM_H * 0.5)) < 88.0:
			GameState.rest_at_fairy_well(cur_room_idx)
			_play_sfx("fairy")
			_show_toast("축복의 화로(귀검)에서 휴식했습니다. 체력·포션 완회복 & 스킬 습득 가능!")
			_open_skill_tree_menu()
			return
		if str(room["type"]) == "altar" and not bool(room["altar_used"]) and player_pos.distance_to(Vector2(ROOM_W * 0.5, ROOM_H * 0.5)) < 88.0:
			room["altar_used"] = true
			GameState.hp = maxf(1.0, roundf(GameState.hp * 0.6))
			if randf() < 0.70:
				GameState.add_permanent_bonus(8.0, 0.0, 0.0, 0.04)
				_play_sfx("magic")
				_show_toast("피의 계약 성립! 생명력 40%를 바쳐 공격 +8, 치명타 +4%의 축복을 얻었습니다!")
			else:
				_play_sfx("trap")
				_spawn_enemy("charger", Vector2(ROOM_W * 0.5, ROOM_H * 0.35), 1.1 + float(current_stage_idx) * 0.42)
				room["cleared"] = false
				_show_toast("피의 제단이 진노합니다! 수호 마수가 사슬을 끊고 달려듭니다!")

func _try_click_full_map(vp_mp: Vector2) -> bool:
	if rooms.is_empty():
		return false
	for i: int in range(rooms.size()):
		var rm: Dictionary = rooms[i]
		var is_secret_hidden: bool = bool(rm.get("requires_secret", false)) and not secret_route_unlocked
		if is_secret_hidden:
			continue
		if not bool(rm["visited"]) and not stage_map_bought:
			continue
		var mp: Vector2 = rm["map_pos"] as Vector2
		var card: Rect2 = Rect2(280.0 + mp.x * 180.0 - 67.0, 204.0 + mp.y * 124.0 - 33.0, 134.0, 66.0)
		if card.has_point(vp_mp):
			if i == cur_room_idx:
				map_mode = 0
				show_minimap = false
				return true
			if not bool(rooms[cur_room_idx]["cleared"]):
				_play_sfx("shop_deny")
				_show_toast("전투 중에는 빠른 이동을 사용할 수 없습니다!", 2.0)
				return true
			if bool(rm["visited"]) and bool(rm["cleared"]):
				map_mode = 0
				show_minimap = false
				_play_sfx("portal")
				_enter_room(i)
				_spawn_light_pillar(player_pos, 66.0, Color(0.55, 0.94, 1.0), 0.45)
				_show_toast("빠른 이동 완료: [%s]" % str(rm["label"]), 2.4)
				return true
			_play_sfx("shop_deny")
			_show_toast("아직 직접 발로 밟지 않은 미탐험 구역입니다. 통로를 통해 찾아가세요!", 2.4)
			return true
	return false

func _try_click_tavern_interactable() -> bool:
	var mpos: Vector2 = get_global_mouse_position()
	if _is_point_on_portal(mpos):
		_start_dungeon(current_stage_idx)
		return true
	if mpos.distance_to(shadow_pos) < 54.0:
		_open_shadow_intel()
		return true
	if mpos.distance_to(merchant_pos) < 52.0:
		_open_shop()
		return true
	if mpos.distance_to(smith_pos) < 60.0 or mpos.distance_to(anvil_pos) < 48.0:
		_open_forge()
		return true
	if mpos.distance_to(monument_pos) < 52.0:
		_open_monument_menu()
		return true
	for th: Dictionary in tavern_heroes:
		if str(th["id"]) == _get_hero_id() and not needs_initial_hero_pick:
			continue
		if mpos.distance_to(th["pos"] as Vector2) < 52.0:
			_preview_tavern_hero(str(th["id"]))
			return true
	return false

func _preview_tavern_hero(hid: String) -> void:
	# 이미 프리뷰 중인 같은 영웅을 다시 클릭하면 즉시 선택 확정
	if preview_hero_id == hid:
		_confirm_hero_selection(hid)
		return
	preview_hero_id = hid
	var h: Dictionary = GameState.get_hero(hid)
	var sc_info: Dictionary = HERO_SHOWCASE.get(hid, {}) as Dictionary
	var vis: Dictionary = HERO_VISUALS.get(hid, HERO_VISUALS["paladin"]) as Dictionary
	var wcol: Color = vis["w_col"] as Color

	for th: Dictionary in tavern_heroes:
		if str(th["id"]) == hid:
			th["showcase"] = 1.45
			th["quote_timer"] = 4.6
			var tpos: Vector2 = th["pos"] as Vector2
			_spawn_fx(tpos, wcol, 64.0)
			_spawn_dust_burst(tpos + Vector2(0.0, 22.0), 6, Vector2.UP, 1.4, Color(wcol.r, wcol.g, wcol.b, 0.72))
			break

	var sfx_key: String = str(sc_info.get("sfx", "fairy"))
	_play_sfx(sfx_key)

	if hero_pick_panel != null:
		var quote_txt: String = str(sc_info.get("quote", "심연을 향해 나아가겠다."))
		var rmb_txt: String = str(sc_info.get("rmb", "방패 막기 / 패링"))
		hero_pick_title.text = "%s  (%s · %s)" % [str(h["name"]), str(h["job"]), str(h["weapon"])]
		hero_pick_quote.text = "\"%s\"" % quote_txt
		hero_pick_stats.text = "HP %d | 공 %d | 방 %d | 치명 %d%% | 이속 %d   ·   우클: %s   ·   Q: %s" % [
			int(roundf(float(h["hp"]))), int(roundf(float(h["atk"]))), int(roundf(float(h["def"]))),
			int(roundf(float(h["crit"]) * 100.0)), int(roundf(float(h["spd"]))),
			rmb_txt, str(h["q_name"])
		]
		var is_cur: bool = (hid == _get_hero_id() and not needs_initial_hero_pick)
		hero_pick_confirm_btn.text = "현재 출격 영웅" if is_cur else "이 영웅으로 출격"
		hero_pick_panel.visible = true

func _confirm_hero_selection(hid: String) -> void:
	needs_initial_hero_pick = false
	_select_hero(hid)
	for th: Dictionary in tavern_heroes:
		if str(th["id"]) == hid:
			th["showcase"] = 1.0
			th["quote_timer"] = 3.2
			_spawn_fx(th["pos"] as Vector2, Color(1.0, 0.90, 0.35), 84.0)
			break
	_close_hero_pick_card()

func _close_hero_pick_card() -> void:
	preview_hero_id = ""
	if hero_pick_panel != null:
		hero_pick_panel.visible = false

func _select_hero(hid: String) -> void:
	if not GameState.select_hero(hid):
		return
	_play_sfx("fairy")
	_impulse_squash(Vector2(0.84, 1.22))
	var h: Dictionary = _get_hero_dict()
	_show_toast("서약의 계승: [%s] 이(가) 일곱 번째 불씨를 이어받습니다." % str(h.get("name", hid)))

func _close_active_menu() -> void:
	var prev_menu: String = active_menu
	active_menu = ""
	menu_panel.visible = false
	if ritual_panel != null:
		ritual_panel.visible = false
	if skill_tree_canvas != null:
		skill_tree_canvas.visible = false
	if equip_canvas != null:
		equip_canvas.visible = false
	if pause_canvas != null:
		pause_canvas.visible = false
	if stage_clear_canvas != null:
		stage_clear_canvas.visible = false
	if settings_ui != null:
		settings_ui.call("close_panel")
	if steam_modal_ui != null:
		steam_modal_ui.call("close_modal")
	if mode == Mode.TITLE:
		ui_layer.visible = false
		if title_ui != null:
			title_ui.visible = title_menu_unlocked and title_boot_done
		_refresh_title_buttons()
	if mode == Mode.TAVERN and prev_menu == "shop":
		_play_bgm("tavern")
	if boss_sample_mode and (prev_menu == "boss_sample_hub" or prev_menu == "boss_sample_result") and enemies.is_empty():
		# 보스전 샘플에서 빈 방에 갇히지 않도록 즉시 ST1 보스전 진입!
		_start_boss_sample_fight(current_stage_idx, boss_sample_rush_all)

func _open_ritual_menu() -> void:
	active_menu = "ritual"
	menu_panel.visible = false
	_play_sfx("fairy")
	_roll_ritual_cards()
	if ritual_panel != null:
		ritual_panel.visible = true

func _roll_ritual_cards() -> void:
	var pool: Array[Dictionary] = []
	for r: Dictionary in RITUAL_POOL:
		if not active_rituals.has(str(r["id"])):
			pool.append(r)
	if pool.is_empty():
		pool = RITUAL_POOL.duplicate()
	pool.shuffle()
	pending_ritual_choices = pool.slice(0, mini(3, pool.size()))
	for i: int in range(ritual_card_btns.size()):
		var btn: Button = ritual_card_btns[i]
		if i < pending_ritual_choices.size():
			var rc: Dictionary = pending_ritual_choices[i]
			var r_col: Color = rc["col"] as Color
			var rarity: String = str(rc.get("rarity", "희귀"))
			var border_c: Color = Color(1.0, 0.80, 0.24) if rarity == "전설" else (Color(0.76, 0.48, 1.0) if rarity == "영웅" else r_col)
			_style_fantasy_button(btn, border_c, 13, false)
			var patron_s: String = str(rc.get("patron", "선대 영웅"))
			var quote_s: String = str(rc.get("quote", "나의 힘을 이어받아라."))
			btn.text = "[ %s · %s ]\n\"%s\"\n\n%s \n%s\n\n[%d] 선택" % [rarity, patron_s, quote_s, str(rc["name"]), str(rc["desc"]), i + 1]
			btn.visible = true
		else:
			btn.visible = false
	if ritual_reroll_btn != null:
		ritual_reroll_btn.text = "↻  축복 갱신 (30G · 보유 %dG)" % GameState.gold
		ritual_reroll_btn.disabled = GameState.gold < 30

func _reroll_rituals() -> void:
	if GameState.gold < 30:
		_play_sfx("shop_deny")
		_show_toast("골드가 부족합니다! (축복 갱신 30G 필요)")
		return
	GameState.add_gold(-30)
	_play_sfx("coin_buy")
	_roll_ritual_cards()

func _choose_ritual_by_index(idx: int) -> void:
	if active_menu != "ritual" or idx < 0 or idx >= pending_ritual_choices.size():
		return
	var chosen: Dictionary = pending_ritual_choices[idx]
	var rid: String = str(chosen["id"])
	active_rituals[rid] = true
	rooms[cur_room_idx]["ritual_claimed"] = true
	active_menu = ""
	if ritual_panel != null:
		ritual_panel.visible = false
	_play_sfx("parry")
	_spawn_star_flare(player_pos, chosen["col"] as Color, 50.0, 0.34)
	if active_rituals.size() == 2:
		_show_area_banner("선대 주술 공명 발동!", "주술 2종 시너지: 모든 공격력 +15% · 치명타 +8% 활성화", Color(1.0, 0.86, 0.35), 2.5)
	_show_toast("✦ 주술 체득: [%s] — %s" % [str(chosen["name"]), str(chosen["desc"]).replace("\n", " ")], 4.0)

func _set_menu_ui(title: String, subtitle: String, items: Array[Dictionary]) -> void:
	if skill_tree_canvas != null:
		skill_tree_canvas.visible = false
	if equip_canvas != null:
		equip_canvas.visible = false
	if pause_canvas != null:
		pause_canvas.visible = false
	if stage_clear_canvas != null:
		stage_clear_canvas.visible = false
	if settings_ui != null:
		settings_ui.call("close_panel")
	if steam_modal_ui != null:
		steam_modal_ui.call("close_modal")
	if mode == Mode.TITLE:
		ui_layer.visible = false
		if title_ui != null:
			title_ui.visible = title_menu_unlocked and title_boot_done
		_refresh_title_buttons()
	if menu_title_label != null:
		menu_title_label.text = title
	if menu_text != null:
		menu_text.text = subtitle
		menu_text.visible = (subtitle != "")
	if menu_btn_box != null:
		menu_btn_box.visible = not items.is_empty()
		var pv_lbl: Label = menu_btn_box.get_node_or_null("CardPreviewStrip") as Label
		CardMenuRendererMod.populate_cards(
			menu_btn_box, items, skill_icons, ui_font,
			func(i_idx: int) -> void:
				_handle_menu_key(int(KEY_1) + i_idx),
			pv_lbl
		)
	menu_panel.size = Vector2(836.0, 0.0)
	menu_panel.visible = true

func _open_settings_menu() -> void:
	var was_open: bool = (active_menu == "settings")
	active_menu = "settings"
	if mode == Mode.TITLE and title_ui != null:
		title_ui.visible = false
		ui_layer.visible = true
	if menu_panel != null:
		menu_panel.visible = false
	if pause_canvas != null:
		pause_canvas.visible = false
	if stage_clear_canvas != null:
		stage_clear_canvas.visible = false
	if skill_tree_canvas != null:
		skill_tree_canvas.visible = false
	if equip_canvas != null:
		equip_canvas.visible = false
	if not was_open:
		_play_sfx("paper_open")
	if settings_ui != null:
		settings_ui.call("open_panel", ui_font, title_font)

func _open_achievements_menu() -> void:
	active_menu = "achievements"
	if settings_ui != null:
		settings_ui.call("close_panel")
	if steam_modal_ui != null:
		steam_modal_ui.call("close_modal")
	if mode == Mode.TITLE:
		ui_layer.visible = false
		if title_ui != null:
			title_ui.visible = title_menu_unlocked and title_boot_done
		_refresh_title_buttons()
	_play_sfx("paper_open")
	var cnt: int = AchievementI18nMod.get_unlocked_count()
	var tot: int = AchievementI18nMod.get_total_count()
	var items: Array[Dictionary] = []
	for i: int in range(AchievementI18nMod.ACHIEVEMENTS.size()):
		var a: Dictionary = AchievementI18nMod.ACHIEVEMENTS[i]
		var aid: String = str(a["id"])
		var ok: bool = AchievementI18nMod.unlocked.has(aid)
		var ttl: String = str(a["en_t"] if AchievementI18nMod.lang == "en" else a["ko_t"])
		var dsc: String = str(a["en_d"] if AchievementI18nMod.lang == "en" else a["ko_d"])
		var tag: String = "달성" if ok else "잠김"
		items.append({
			"text": "%s %s (%s) — %s" % [str(a["icon"]), ttl, tag, dsc],
			"secondary": not ok,
			"disabled": false
		})
	_set_menu_ui("도전과제  ·  %d / %d" % [cnt, tot], "", items)

func _open_arcana_menu() -> void:
	var was_open: bool = (active_menu == "arcana")
	active_menu = "arcana"
	if not was_open:
		_play_sfx("paper_open")
	var used_c: int = GameState.get_arcana_used_cost()
	var title_s: String = "서약의 아르카나 덱  |  코스트 %d / %d" % [used_c, GameState.ARCANA_MAX_COST]
	var sub_s: String = "\"출정 전 10 코스트 안에서 선대 영웅들의 서약 카드를 조합하십시오.\"  (클릭 또는 숫자 1~6 토글)"
	var items: Array[Dictionary] = []
	for i: int in range(GameState.ARCANA_CARDS.size()):
		var card: Dictionary = GameState.ARCANA_CARDS[i]
		var cid: String = str(card["id"])
		var is_eq: bool = GameState.has_arcana(cid)
		var badge: String = "장착됨" if is_eq else "미장착"
		var desc_1l: String = str(card["desc"]).replace("\n", " · ")
		items.append({
			"text": "[%d] %s  (코스트 %d · %s)  —  %s" % [i + 1, str(card["name"]), int(card["cost"]), badge, desc_1l],
			"col": Color(0.36, 0.94, 0.86) if is_eq else Color(0.64, 0.52, 0.36),
			"secondary": not is_eq,
			"disabled": false
		})
	_set_menu_ui(title_s, sub_s, items)

func _open_camp_menu() -> void:
	var was_open: bool = (active_menu == "camp")
	active_menu = "camp"
	if not was_open:
		_play_sfx("shop_open")
	var room: Dictionary = rooms[cur_room_idx]
	var bought: Dictionary = room.get("camp_bought", {}) as Dictionary
	var title_s: String = "방랑 야영 상인  |  보유 %dG" % GameState.gold
	var sub_s: String = "\"심연 한가운데서 만나다니 반갑군. 필요한 보급품이 있으면 챙겨가게.\"  (클릭 또는 숫자 1~3)"
	var items: Array[Dictionary] = []
	for i: int in range(CAMP_ITEMS.size()):
		var it: Dictionary = CAMP_ITEMS[i]
		var iid: String = str(it["id"])
		var is_sold: bool = bool(bought.get(iid, false))
		var cost_g: int = int(it["gold"])
		var can_buy: bool = (not is_sold) and GameState.gold >= cost_g
		var tag_s: String = " [품절]" if is_sold else " (%dG)" % cost_g
		items.append({
			"text": "[%d] %s%s  —  %s" % [i + 1, str(it["name"]), tag_s, str(it["desc"])],
			"col": Color(0.88, 0.68, 0.28) if can_buy else Color(0.55, 0.40, 0.42),
			"secondary": not can_buy,
			"disabled": is_sold
		})
	_set_menu_ui(title_s, sub_s, items)

func _open_scholar_lab() -> void:
	active_menu = "scholar_lab"
	_play_sfx("paper_open")
	var cur_b: String = "없음"
	match scholar_buff_id:
		"stalker_eye": cur_b = "그림자 간파 (치명타 +8%%)"
		"plague_ward": cur_b = "역병 항체 (독/함정/환경 피해 -28%%)"
		"wyrm_stride": cur_b = "대지 감응 (이동속도 +12%%)"
	var body: String = (
		"\"어서 오게, 불씨의 계승자여. 심연에서 새로 목격된 4대 변이 마수들의 생태를 정리해 두었네.\"\n\n"
		+ "• [심연의 그림자 분신수] 4방위 분신 포위 후 돌진 — 본체 예고선 방향을 패링/회피하라!\n"
		+ "• [균열의 염동 사제] 공중 부유 암석과 영혼 사슬 — 그림자를 보고 낙하 지점을 피해라!\n"
		+ "• [역병의 부패 점액체] 잔류 독안개 살포 — 독 구름을 벗어나 원거리나 기습으로 처치하라!\n"
		+ "• [지하 굴착 심연충] 땅속 잠복 후 8자 경고진 분출 — 잠복 중 무적이니 분출 직후 반격하라!\n\n"
		+ "현재 적용 중인 연구 축복: [%s]  (무료 교체 가능)" % cur_b
	)
	var items: Array[Dictionary] = [
		{"text": "[1] 연구 축복: 그림자 간파  —  치명타 확률 +8%% (은신 수풀 기습과 최강 시너지!)", "col": Color(0.55, 0.94, 1.0)},
		{"text": "[2] 연구 축복: 역병 항체  —  독안개·바닥 함정·환경 피해 -28%% 경감", "col": Color(0.48, 0.98, 0.65)},
		{"text": "[3] 연구 축복: 대지 감응  —  전투·탐험 이동속도 +12%% 가속", "col": Color(1.0, 0.88, 0.42)},
		{"text": "[4] 닫기", "col": Color(0.76, 0.78, 0.86), "secondary": true}
	]
	_set_menu_ui("고대 학자 아우렐리아 · 심연 마수 연구소", body, items)

func _interact_evelyn_healer() -> void:
	GameState.recalc_stats(true)
	GameState.potions = maxi(GameState.potions, 3)
	spirit_gauge = maxf(spirit_gauge, 2.0)
	evelyn_shield_hp = roundf(GameState.max_hp * 0.25)
	_play_sfx("fairy")
	_play_sfx("forge_done")
	_spawn_light_pillar(player_pos, 78.0, Color(1.0, 0.92, 0.56), 0.56)
	_spawn_star_flare(evelyn_pos + Vector2(0.0, -18.0), Color(1.0, 0.94, 0.62), 48.0, 0.34)
	_show_toast("치유의 수녀 에블린의 축복! HP 100%%·물약 3개·불씨 2칸 회복 + 성화 보호막(+%d) 부여!" % int(roundf(evelyn_shield_hp)), 4.0)

func _open_shadow_intel() -> void:
	var was_open: bool = (active_menu == "shadow")
	active_menu = "shadow"
	if not was_open:
		_play_sfx("paper_open")
	var st: Dictionary = STAGE_INFO[current_stage_idx]
	var boss_info: Dictionary = BOSS_SIZES[current_stage_idx]
	var lines: PackedStringArray = PackedStringArray()
	lines.append("화염 %d%%  ·  빙결 %d%%  ·  저주 %d%%   |   정복 %d / 5" % [
		GameState.get_resistance("heat"), GameState.get_resistance("cold"), GameState.get_resistance("curse"),
		GameState.cleared_stages
	])
	var items: Array[Dictionary] = []
	for i: int in range(STAGE_INFO.size()):
		var is_cur: bool = (i == current_stage_idx)
		var mark: String = "선택됨" if is_cur else ""
		items.append({
			"text": "%s%s — %s · %s" % [str(STAGE_INFO[i]["title"]), mark, str(STAGE_INFO[i]["env_name"]), str(BOSS_SIZES[i]["name"])],
			"secondary": not is_cur,
			"disabled": false
		})
	_set_menu_ui("정보상 섀도우  ·  출격 관문 선택", "\n".join(lines), items)

func _open_shop() -> void:
	var was_open: bool = (active_menu == "shop")
	active_menu = "shop"
	if not was_open:
		_play_sfx("shop_open")
		_play_bgm("shop")
	var title_s: String = "길드 보급상   ·   %dG" % GameState.gold
	var sub_s: String = ""
	var items: Array[Dictionary] = []
	for i: int in range(SHOP_ITEMS.size()):
		var it: Dictionary = SHOP_ITEMS[i]
		var cnt: int = int(GameState.shop_counts.get(str(it["id"]), 0))
		var max_c: int = int(it["max"])
		var cost_g: int = int(it["gold"])
		var is_max: bool = cnt >= max_c
		var can_buy: bool = (not is_max) and GameState.gold >= cost_g
		var badge: String = "[완료]" if is_max else "[%d/%d · %dG]" % [cnt, max_c, cost_g]
		items.append({
			"text": "[%d] %s  %s  —  %s" % [i + 1, str(it["name"]), badge, str(it["desc"])],
			"col": Color(0.92, 0.72, 0.28) if can_buy else Color(0.54, 0.42, 0.46),
			"secondary": not can_buy,
			"disabled": is_max
		})
	_set_menu_ui(title_s, sub_s, items)

func _open_forge() -> void:
	var was_open: bool = (active_menu == "forge")
	active_menu = "forge"
	if not was_open:
		_play_sfx("forge_hit")
	var title_s: String = "전설의 대장간  |  보유 %dG" % GameState.gold
	var sub_s: String = "군주 전리품 소재로 전설 무구를 단조합니다. (클릭 또는 숫자 1~5)"
	var items: Array[Dictionary] = []
	for i: int in range(FORGE_RECIPES.size()):
		var r: Dictionary = FORGE_RECIPES[i]
		var mat_name: String = str(r["mat"])
		var have: int = int(GameState.materials.get(mat_name, 0))
		var chk: Dictionary = GameState.can_craft_recipe(r)
		var can_craft: bool = bool(chk.get("ok", false))
		var state_s: String = "단조 가능" if can_craft else "재료 부족"
		items.append({
			"text": "[%d] %s  (%dG + %s %d/%d · %s)  |  공+%d 체+%d 방+%d" % [
				i + 1, str(r["name"]), int(r["gold"]), mat_name, have, int(r["cost"]), state_s,
				int(r["atk"]), int(r["hp"]), int(r["def"])
			],
			"col": Color(1.0, 0.76, 0.26) if can_craft else Color(0.52, 0.48, 0.56),
			"secondary": not can_craft,
			"disabled": false
		})
	_set_menu_ui(title_s, sub_s, items)

func _open_pause_menu() -> void:
	var was_open: bool = (active_menu == "pause")
	active_menu = "pause"
	if menu_panel != null:
		menu_panel.visible = false
	if ritual_panel != null:
		ritual_panel.visible = false
	if skill_tree_canvas != null:
		skill_tree_canvas.visible = false
	if equip_canvas != null:
		equip_canvas.visible = false
	if not was_open:
		_play_sfx("paper_open")
		pause_sel_idx = 0
		pause_hover_idx = -1
	if pause_canvas != null:
		pause_canvas.visible = true
		pause_canvas.queue_redraw()

func _get_pause_row_rect(idx: int) -> Rect2:
	return Rect2(106.0, 134.0 + float(idx) * 56.0, 368.0, 48.0)

func _exec_pause_action(idx: int) -> void:
	pause_sel_idx = clampi(idx, 0, 8)
	match idx:
		0:
			_close_active_menu()
		1:
			_open_equip_menu()
		2:
			_open_skill_tree_menu()
		3:
			_open_codex()
		4:
			bgm_vol_level = (bgm_vol_level + 1) % 4
			SettingsManagerMod.bgm_volume = [0.0, 0.3, 0.7, 1.0][bgm_vol_level]
			SettingsManagerMod.apply_all(get_node_or_null("/root/BGMManager"))
			SettingsManagerMod.save_settings()
			_play_sfx("ui_hover")
			pause_flash_msg = "배경음악(BGM) 음량: %d%% (자동 저장)" % SettingsManagerMod.get_bgm_percent()
			pause_flash_t = 1.6
		5:
			sfx_vol_level = (sfx_vol_level + 1) % 4
			SettingsManagerMod.sfx_volume = [0.0, 0.3, 0.7, 1.0][sfx_vol_level]
			SettingsManagerMod.apply_all(get_node_or_null("/root/BGMManager"))
			SettingsManagerMod.save_settings()
			_play_sfx("gem_pick")
			pause_flash_msg = "효과음(SFX) 음량: %d%% (자동 저장)" % SettingsManagerMod.get_sfx_percent()
			pause_flash_t = 1.6
		6:
			SettingsManagerMod.cycle_shake()
			shake_enabled = SettingsManagerMod.shake_scale > 0.05
			_play_sfx("ui_hover")
			pause_flash_msg = "타격 화면 흔들림: %s (자동 저장)" % SettingsManagerMod.get_shake_label()
			pause_flash_t = 1.6
		7:
			SettingsManagerMod.toggle_fullscreen()
			_play_sfx("ui_hover")
			pause_flash_msg = "화면 모드: %s (자동 저장)" % ("전체화면" if SettingsManagerMod.fullscreen else "창모드")
			pause_flash_t = 1.6
		8:
			_close_active_menu()
			if mode == Mode.DUNGEON:
				_enter_tavern()
				_show_toast("여명의 선술집으로 귀환했습니다.", 2.6)
			else:
				GameState.save_game()
				title_menu_unlocked = true
				_enter_title()
	if pause_canvas != null and pause_canvas.visible:
		pause_canvas.queue_redraw()

func _on_pause_gui_input(ev: InputEvent) -> void:
	if active_menu != "pause":
		return
	var save_btn_r: Rect2 = Rect2(956.0, 50.0, 126.0, 32.0)
	var resume_btn_r: Rect2 = Rect2(1092.0, 50.0, 102.0, 32.0)
	if ev is InputEventMouseMotion:
		var mp: Vector2 = (ev as InputEventMouseMotion).position
		pause_hover_idx = -1
		for i_p: int in range(9):
			if _get_pause_row_rect(i_p).has_point(mp):
				pause_hover_idx = i_p
				pause_sel_idx = i_p
				break
		var is_h: bool = (pause_hover_idx >= 0 or save_btn_r.has_point(mp) or resume_btn_r.has_point(mp))
		if pause_canvas != null:
			pause_canvas.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if is_h else Control.CURSOR_ARROW
			pause_canvas.queue_redraw()
		return
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
			return
		var mp2: Vector2 = mb.position
		if resume_btn_r.has_point(mp2):
			_close_active_menu()
			return
		if save_btn_r.has_point(mp2):
			GameState.save_game()
			_play_sfx("fairy")
			pause_flash_msg = "현재 여정·장비·강화 상태 저장 완료!"
			pause_flash_t = 2.0
			if pause_canvas != null:
				pause_canvas.queue_redraw()
			return
		for i_c: int in range(9):
			if _get_pause_row_rect(i_c).has_point(mp2):
				_exec_pause_action(i_c)
				return

func _get_stage_boss_intel(st_idx: int) -> Dictionary:
	match clampi(st_idx, 0, 4):
		0:
			return {
				"boss": "고블린 대군주 그롬 (숲의 약탈왕)",
				"weak": "화염 오일 + 연금 폭발 · [C] 저스트 패링 후 불씨 카운터 러시",
				"tactic": "2페이즈 대도끼 격돌 시 황금 링에 맞춰 [Z / Space] 연타로 밀어내세요.",
				"hazard": "부위 파괴 시 드랍되는 전설 도끼를 [E]로 탈취해 역습하세요."
			}
		1:
			return {
				"boss": "마안군주 리치 로드 (망자의 지배자)",
				"weak": "축복 성수 · 원거리 구체 [C] 패링 반사 & 기력 파괴",
				"tactic": "저주 구체는 [C] 패링으로 반사하고, [Tab] 동료 난입으로 안개 속 빈틈을 찌르세요.",
				"hazard": "저주 내성 장비(반지·목걸이) 장착 권장"
			}
		2:
			return {
				"boss": "흑요석 다크로드 (화산 성채의 수호자)",
				"weak": "빙결·뇌전 초전도 반응 · [X] 점프로 지면 충격파 회피",
				"tactic": "검기 돌진은 [C] 패링으로 받아쳐 불씨 러시를 발동하고 [A/S] 전술 링으로 연계하세요.",
				"hazard": "화염 내성 갑옷·망토 필수 (용암 지대)"
			}
		3:
			return {
				"boss": "설산의 서리 와이번 (만년빙의 폭군)",
				"weak": "화염 오일 점화 · 낙하 충격파 [X] 점프 / [Space] 직전 회피",
				"tactic": "공중 급강하 직후 경직 틈에 [↑+Z] 띄우기 연계와 [1/2] 동료 교대 콤보를 몰아치세요.",
				"hazard": "빙결 내성 장비 및 동상 장판 이탈 필수"
			}
		_:
			return {
				"boss": "고대 적룡왕 이그니스 (잿빛 심연의 최종 군주)",
				"weak": "빙결·초전도 연금 반응 · 부위 파괴 유물 무기 탈취",
				"tactic": "브레스는 석주 뒤로 엄폐하고, 2페이즈 힘싸움 격돌 승리 후 모든 화력을 집중하세요.",
				"hazard": "화염·저주 복합 내성 & +6 이상 강화 장비 권장"
			}

func _draw_pause_canvas() -> void:
	if pause_canvas == null or active_menu != "pause":
		return
	var c: Control = pause_canvas
	var font: Font = ui_font if ui_font != null else ThemeDB.fallback_font
	var tfont: Font = title_font if title_font != null else font
	var hd_p: Dictionary = _get_hero_dict()
	var hid_p: String = _get_hero_id()
	var vis_p: Dictionary = HERO_VISUALS.get(hid_p, HERO_VISUALS["paladin"]) as Dictionary
	var hcol_p: Color = vis_p["w_col"] as Color

	# 1) 풀스크린 다크 시네마틱 딤 (전술 일시정지 분위기)
	c.draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.010, 0.009, 0.018, 0.86))

	# 2) 메인 프레임 (앤틱 골드 이중 테두리 + 4모서리 마름모 문장)
	var panel_r: Rect2 = Rect2(72.0, 36.0, 1136.0, 648.0)
	c.draw_rect(Rect2(panel_r.position + Vector2(0.0, 6.0), panel_r.size), Color(0.0, 0.0, 0.0, 0.74))
	c.draw_rect(panel_r, Color(0.042, 0.038, 0.058, 0.98))
	c.draw_rect(Rect2(panel_r.position.x, panel_r.position.y, panel_r.size.x, 62.0), Color(0.072, 0.056, 0.088, 0.96))
	c.draw_rect(panel_r, Color(0.86, 0.68, 0.32, 0.96), false, 2.2)
	c.draw_rect(Rect2(panel_r.position + Vector2(5.0, 5.0), panel_r.size - Vector2(10.0, 10.0)), Color(0.70, 0.54, 0.26, 0.34), false, 1.0)
	for cn_p: Vector2 in [panel_r.position, Vector2(panel_r.end.x, panel_r.position.y), Vector2(panel_r.position.x, panel_r.end.y), panel_r.end]:
		var dp: PackedVector2Array = PackedVector2Array([
			cn_p + Vector2(0.0, -6.5), cn_p + Vector2(6.5, 0.0), cn_p + Vector2(0.0, 6.5), cn_p + Vector2(-6.5, 0.0)
		])
		c.draw_colored_polygon(dp, Color(0.96, 0.80, 0.38, 0.98))

	# 3) 상단 헤더
	var stage_t: String = str(STAGE_INFO[clampi(current_stage_idx, 0, STAGE_INFO.size() - 1)]["title"])
	c.draw_string(tfont, Vector2(102.0, 68.0), "전술 일시정지  ·  원정 지휘 허브", HORIZONTAL_ALIGNMENT_LEFT, 540.0, 21, Color(1.0, 0.93, 0.68))
	c.draw_string(font, Vector2(104.0, 86.0), "현재 위치: %s   ·   ↑↓/클릭 선택 · [Enter] 실행 · [ESC] 복귀" % (stage_t if mode == Mode.DUNGEON else "여명의 선술집 (안전 거점)"), HORIZONTAL_ALIGNMENT_LEFT, 720.0, 11, Color(0.74, 0.74, 0.82))

	var save_r: Rect2 = Rect2(956.0, 50.0, 126.0, 32.0)
	c.draw_rect(save_r, Color(0.10, 0.14, 0.10, 0.94))
	c.draw_rect(save_r, Color(0.46, 0.92, 0.62, 0.85), false, 1.3)
	c.draw_string(font, Vector2(save_r.position.x, save_r.position.y + 21.0), "즉시 저장", HORIZONTAL_ALIGNMENT_CENTER, save_r.size.x, 12, Color(0.76, 1.0, 0.84))

	var res_r: Rect2 = Rect2(1092.0, 50.0, 102.0, 32.0)
	c.draw_rect(res_r, Color(0.22, 0.14, 0.06, 0.96))
	c.draw_rect(res_r, Color(1.0, 0.84, 0.36, 0.95), false, 1.4)
	c.draw_string(font, Vector2(res_r.position.x, res_r.position.y + 21.0), "복귀", HORIZONTAL_ALIGNMENT_CENTER, res_r.size.x, 12, Color(1.0, 0.94, 0.72))

	c.draw_line(Vector2(90.0, 98.0), Vector2(1190.0, 98.0), Color(0.80, 0.62, 0.28, 0.50), 1.4)

	# 4) 좌측 커맨드 리스트 (9개 전술 명령 + 실시간 오디오 이퀄라이저 & 토글 배지)
	var left_bg: Rect2 = Rect2(92.0, 112.0, 396.0, 552.0)
	c.draw_rect(left_bg, Color(0.032, 0.028, 0.048, 0.94))
	c.draw_rect(left_bg, Color(0.60, 0.48, 0.28, 0.52), false, 1.2)

	var is_fs_p: bool = (DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN)
	var exit_txt: String = "여명의 선술집으로 귀환" if mode == Mode.DUNGEON else "타이틀 화면으로 (저장)"
	var cmd_labels: Array[String] = [
		"전투 및 탐험 계속하기",
		"캐릭터 장비창  [I]",
		"고유 무술 수련  [U]",
		"모험 도감 · SP 축복",
		"배경음악 (BGM)",
		"효과음 (SFX)",
		"타격 화면 흔들림",
		"화면 표시 모드",
		exit_txt
	]
	var pulse_p: float = 0.5 + 0.5 * sin(anim_clock * 5.0)
	for ci_p: int in range(9):
		var rr: Rect2 = _get_pause_row_rect(ci_p)
		var is_sel_p: bool = (ci_p == pause_sel_idx)
		var is_danger: bool = (ci_p == 8)
		var bg_c: Color = Color(0.24, 0.16, 0.07, 0.96) if (is_sel_p and not is_danger) else (
			Color(0.24, 0.09, 0.10, 0.96) if (is_sel_p and is_danger) else Color(0.068, 0.062, 0.098, 0.88)
		)
		var bd_c: Color = Color(1.0, 0.86, 0.36, 0.78 + 0.22 * pulse_p) if (is_sel_p and not is_danger) else (
			Color(1.0, 0.42, 0.36, 0.94) if (is_sel_p and is_danger) else Color(0.42, 0.38, 0.44, 0.52)
		)
		c.draw_rect(rr, bg_c)
		c.draw_rect(rr, bd_c, false, 1.8 if is_sel_p else 1.0)
		if is_sel_p:
			var sl_m: PackedVector2Array = PackedVector2Array([
				Vector2(rr.position.x + 6.0, rr.get_center().y - 5.0),
				Vector2(rr.position.x + 14.0, rr.get_center().y),
				Vector2(rr.position.x + 6.0, rr.get_center().y + 5.0)
			])
			c.draw_colored_polygon(sl_m, Color(1.0, 0.88, 0.38, 0.98) if not is_danger else Color(1.0, 0.48, 0.40, 0.98))
		var num_col: Color = Color(1.0, 0.88, 0.46) if is_sel_p else Color(0.62, 0.62, 0.70)
		c.draw_string(font, Vector2(rr.position.x + 20.0, rr.position.y + 30.0), "[%d]" % (ci_p + 1), HORIZONTAL_ALIGNMENT_LEFT, 28.0, 12, num_col)
		var txt_col: Color = Color(1.0, 0.96, 0.78) if is_sel_p else (Color(0.95, 0.68, 0.66) if is_danger else Color(0.90, 0.90, 0.94))
		c.draw_string(font, Vector2(rr.position.x + 50.0, rr.position.y + 30.0), cmd_labels[ci_p], HORIZONTAL_ALIGNMENT_LEFT, 210.0, 14, txt_col)

		# 우측 실시간 상태 배지 / 오디오 4단 이퀄라이저 바
		if ci_p == 4 or ci_p == 5:
			var lv_v: int = bgm_vol_level if ci_p == 4 else sfx_vol_level
			var pct_s: String = "음소거" if lv_v == 0 else ("%d%%" % [0, 40, 70, 100][clampi(lv_v, 0, 3)])
			for bi_v: int in range(4):
				var bx_v: float = rr.end.x - 104.0 + float(bi_v) * 11.0
				var bh_v: float = 8.0 + float(bi_v) * 4.0
				var active_b: bool = (bi_v < lv_v)
				c.draw_rect(Rect2(bx_v, rr.get_center().y + 10.0 - bh_v, 7.0, bh_v), Color(1.0, 0.84, 0.34, 0.95) if active_b else Color(0.24, 0.24, 0.32, 0.75))
			c.draw_string(font, Vector2(rr.end.x - 56.0, rr.position.y + 30.0), pct_s, HORIZONTAL_ALIGNMENT_RIGHT, 44.0, 11, Color(1.0, 0.90, 0.56) if lv_v > 0 else Color(0.60, 0.58, 0.66))
		elif ci_p == 6:
			var on_s: bool = shake_enabled
			c.draw_string(font, Vector2(rr.end.x - 86.0, rr.position.y + 30.0), "ON · 활성" if on_s else "OFF · 해제", HORIZONTAL_ALIGNMENT_RIGHT, 74.0, 12, Color(0.48, 0.96, 0.68) if on_s else Color(0.62, 0.62, 0.70))
		elif ci_p == 7:
			c.draw_string(font, Vector2(rr.end.x - 86.0, rr.position.y + 30.0), "전체화면" if is_fs_p else "창모드", HORIZONTAL_ALIGNMENT_RIGHT, 74.0, 12, Color(0.72, 0.90, 1.0))

	if pause_flash_t > 0.0 and pause_flash_msg != "":
		var pfa: float = clampf(pause_flash_t * 1.4, 0.0, 1.0)
		c.draw_string(font, Vector2(left_bg.position.x, 654.0), pause_flash_msg, HORIZONTAL_ALIGNMENT_CENTER, left_bg.size.x, 11, Color(0.56, 0.98, 0.74, pfa))

	# 5) 우측 실시간 전술 상황판 (x: 504..1190)
	# 5-A) 영웅 전술 프로필 & 장비 요약 카드
	var hero_card: Rect2 = Rect2(504.0, 112.0, 686.0, 152.0)
	c.draw_rect(hero_card, Color(0.036, 0.032, 0.056, 0.96))
	c.draw_rect(hero_card, Color(0.76, 0.60, 0.30, 0.76), false, 1.4)
	var hp_r: Rect2 = Rect2(520.0, 126.0, 102.0, 124.0)
	c.draw_rect(hp_r, Color(0.02, 0.02, 0.04, 0.98))
	if hero_portraits.has(hid_p):
		c.draw_texture_rect(hero_portraits[hid_p] as Texture2D, hp_r, false)
	elif hero_textures.has(hid_p):
		c.draw_texture_rect(hero_textures[hid_p] as Texture2D, hp_r, false)
	c.draw_rect(hp_r, hcol_p, false, 1.8)

	var eq_cnt_p: int = GameState.equipped_gear.size()
	var ac_p: int = 10 - int(roundf(GameState.def))
	c.draw_string(tfont, Vector2(638.0, 150.0), "%s  (%s · Lv.%d)" % [str(hd_p["name"]), str(hd_p["job"]), GameState.level], HORIZONTAL_ALIGNMENT_LEFT, 530.0, 19, Color(1.0, 0.94, 0.70))
	# HP 바
	var hpb_r: Rect2 = Rect2(638.0, 162.0, 320.0, 18.0)
	c.draw_rect(hpb_r, Color(0.10, 0.04, 0.06, 0.95))
	c.draw_rect(Rect2(hpb_r.position.x + 1.0, hpb_r.position.y + 1.0, (hpb_r.size.x - 2.0) * clampf(GameState.hp / maxf(1.0, GameState.max_hp), 0.0, 1.0), hpb_r.size.y - 2.0), Color(0.84, 0.22, 0.28, 0.95))
	c.draw_rect(hpb_r, Color(0.86, 0.68, 0.36, 0.75), false, 1.0)
	c.draw_string(font, Vector2(hpb_r.position.x, hpb_r.position.y + 13.5), "HP  %d / %d" % [int(roundf(GameState.hp)), int(roundf(GameState.max_hp))], HORIZONTAL_ALIGNMENT_CENTER, hpb_r.size.x, 11, Color(1.0, 0.95, 0.96))
	c.draw_string(font, Vector2(974.0, 175.0), "골드 %dG  ·  SP %d  ·  포션 %d" % [GameState.gold, GameState.sp, GameState.potions], HORIZONTAL_ALIGNMENT_LEFT, 208.0, 11, Color(1.0, 0.86, 0.44))

	c.draw_string(font, Vector2(638.0, 206.0), "ATK %d   ·   DEF %d (AC %d)   ·   CRIT %d%%   ·   SPD %d" % [
		int(roundf(GameState.atk)), int(roundf(GameState.def)), ac_p, int(roundf(GameState.crit * 100.0)), int(roundf(GameState.spd))
	], HORIZONTAL_ALIGNMENT_LEFT, 536.0, 13, Color(0.90, 0.93, 0.98))
	c.draw_string(font, Vector2(638.0, 229.0), "장착 장비: %d / 11 부위  ·  가방 보유: %d / 16   |   내성: 화염 %d%% · 빙결 %d%% · 저주 %d%%" % [
		eq_cnt_p, GameState.inventory_items.size(), GameState.get_resistance("heat"), GameState.get_resistance("cold"), GameState.get_resistance("curse")
	], HORIZONTAL_ALIGNMENT_LEFT, 536.0, 11, Color(0.76, 0.84, 0.92))
	c.draw_string(font, Vector2(638.0, 249.0), "고유 비기 [Q]: %s   ·   누적 토벌: %d 처치" % [str(hd_p["q_name"]), GameState.total_kills], HORIZONTAL_ALIGNMENT_LEFT, 536.0, 11, Color(0.84, 0.78, 0.62))

	# 5-B) 위쳐 3 스타일 「현재 구역 군주 약점 브리핑 카드」
	var intel_r: Rect2 = Rect2(504.0, 276.0, 686.0, 166.0)
	var intel: Dictionary = _get_stage_boss_intel(current_stage_idx)
	c.draw_rect(intel_r, Color(0.044, 0.032, 0.052, 0.96))
	c.draw_rect(Rect2(intel_r.position.x, intel_r.position.y, intel_r.size.x, 34.0), Color(0.16, 0.06, 0.07, 0.88))
	c.draw_rect(intel_r, Color(0.92, 0.44, 0.28, 0.78), false, 1.4)
	c.draw_string(tfont, Vector2(522.0, 300.0), "구역 토벌 첩보 · 군주 약점 브리핑  —  %s" % stage_t, HORIZONTAL_ALIGNMENT_LEFT, 650.0, 14, Color(1.0, 0.86, 0.56))
	c.draw_string(font, Vector2(524.0, 334.0), "대상 군주 :  %s" % str(intel["boss"]), HORIZONTAL_ALIGNMENT_LEFT, 648.0, 13, Color(1.0, 0.94, 0.86))
	c.draw_string(font, Vector2(524.0, 360.0), "핵심 약점 :  %s" % str(intel["weak"]), HORIZONTAL_ALIGNMENT_LEFT, 648.0, 13, Color(0.46, 0.96, 0.74))
	c.draw_string(font, Vector2(524.0, 386.0), "추천 전술 :  %s" % str(intel["tactic"]), HORIZONTAL_ALIGNMENT_LEFT, 648.0, 12, Color(0.96, 0.86, 0.58))
	c.draw_string(font, Vector2(524.0, 412.0), "환경 주의 :  %s" % str(intel["hazard"]), HORIZONTAL_ALIGNMENT_LEFT, 648.0, 12, Color(0.94, 0.62, 0.54))

	# 5-C) 핵심 전투 조작 퀵 레퍼런스 카드
	var key_r: Rect2 = Rect2(504.0, 454.0, 686.0, 210.0)
	c.draw_rect(key_r, Color(0.032, 0.030, 0.050, 0.95))
	c.draw_rect(key_r, Color(0.56, 0.48, 0.32, 0.62), false, 1.2)
	c.draw_string(tfont, Vector2(522.0, 480.0), "핵심 전투 조작 & 시스템 단축키", HORIZONTAL_ALIGNMENT_LEFT, 640.0, 14, Color(1.0, 0.90, 0.58))
	var k_items: Array[Array] = [
		["↑↓←→", "이동 · ←←/→→ 대시 질주"], ["Z / ↑+Z", "3단 연타 · 띄우기 · 공중베기"],
		["X / ↓+X", "점프·2단 점프 · 슬라이딩"], ["C", "방패 막기 · 저스트 패링 러시"],
		["A / S", "전술 링 열기 · 아이템/마법 시전"], ["D", "메가 크러시 (위기 탈출)"],
		["Q", "영웅 고유 비기 (홀드 조준)"], ["Space", "긴급 회피 대시"],
		["Tab / W", "길드 동료 난입 협공"], ["1 / 2", "길드 동료 실시간 태그 교대"],
		["E / R", "처형·유물 무기 탈취 / 회복 물약"], ["I / U / M", "장비 인벤토리 / 무술 / 전체 지도"]
	]
	for ki: int in range(k_items.size()):
		var col_k: int = ki % 2
		var row_k: int = ki / 2
		var kx: float = 522.0 + float(col_k) * 334.0
		var ky: float = 494.0 + float(row_k) * 26.0
		var kcap: Rect2 = Rect2(kx, ky, 66.0, 20.0)
		c.draw_rect(kcap, Color(0.11, 0.10, 0.16, 0.96))
		c.draw_rect(kcap, Color(0.86, 0.70, 0.34, 0.78), false, 1.1)
		c.draw_string(font, Vector2(kcap.position.x, kcap.position.y + 14.5), str(k_items[ki][0]), HORIZONTAL_ALIGNMENT_CENTER, kcap.size.x, 10, Color(1.0, 0.92, 0.58))
		c.draw_string(font, Vector2(kx + 76.0, ky + 14.5), str(k_items[ki][1]), HORIZONTAL_ALIGNMENT_LEFT, 248.0, 11, Color(0.86, 0.88, 0.94))

func _open_stage_clear_screen() -> void:
	# 클래식 캡콤 D&D 2 아케이드 챕터 클리어 정산 결과 화면 (ST1~ST4)
	var st_i: int = clampi(current_stage_idx, 0, STAGE_INFO.size() - 1)
	var st_meta: Dictionary = STAGE_INFO[st_i]
	var roman_ch: Array[String] = ["I", "II", "III", "IV", "V"]
	var elapsed_s: float = maxf(1.0, run_elapsed_sec)
	var kills_s: int = maxi(1, GameState.total_kills - stage_start_kills)
	var hits_s: int = stage_hits_taken
	var combo_s: int = maxi(hit_combo_count, GameState.best_combo)
	var rank_grade: String = "S"
	var rank_col: Color = Color(1.0, 0.86, 0.30)
	var rank_title: String = "완벽한 토벌"
	var bonus_gold: int = 200
	if hits_s <= 2 and elapsed_s <= 210.0:
		rank_grade = "S"
		rank_col = Color(1.0, 0.86, 0.30)
		rank_title = "전설의 토벌"
		bonus_gold = 200
	elif hits_s <= 6 and elapsed_s <= 320.0:
		rank_grade = "A"
		rank_col = Color(0.96, 0.56, 0.24)
		rank_title = "노련한 승리"
		bonus_gold = 120
	elif hits_s <= 12:
		rank_grade = "B"
		rank_col = Color(0.56, 0.86, 0.98)
		rank_title = "관문 돌파"
		bonus_gold = 70
	else:
		rank_grade = "C"
		rank_col = Color(0.76, 0.74, 0.82)
		rank_title = "생존 귀환"
		bonus_gold = 40
	GameState.add_gold(bonus_gold)
	GameState.save_game()
	var boss_list_sc: Array[String] = ["고블린 대군주 그롬", "마안군주 리치 로드", "심연의 다크로드", "빙결 와이번", "고대 적룡왕 이그니스"]
	var boss_name_sc: String = boss_list_sc[clampi(st_i, 0, boss_list_sc.size() - 1)]
	stage_clear_data = {
		"stage_idx": st_i,
		"chapter_roman": roman_ch[st_i],
		"next_roman": roman_ch[mini(4, st_i + 1)],
		"stage_title": str(st_meta["title"]),
		"boss_name": boss_name_sc,
		"elapsed": elapsed_s,
		"kills": kills_s,
		"hits": hits_s,
		"combo": combo_s,
		"rank": rank_grade,
		"rank_col": rank_col,
		"rank_title": rank_title,
		"bonus_gold": bonus_gold
	}
	stage_clear_clock = 0.0
	stage_clear_hover = -1
	active_menu = "stage_clear"
	if menu_panel != null:
		menu_panel.visible = false
	if pause_canvas != null:
		pause_canvas.visible = false
	if stage_clear_canvas != null:
		stage_clear_canvas.visible = true
		stage_clear_canvas.queue_redraw()
	_play_sfx("stage_clear")

func _get_stage_clear_btn_rect(idx: int) -> Rect2:
	if idx == 0:
		return Rect2(262.0, 566.0, 396.0, 52.0)
	return Rect2(678.0, 566.0, 340.0, 52.0)

func _exec_stage_clear_action(idx: int) -> void:
	var st_i: int = int(stage_clear_data.get("stage_idx", current_stage_idx))
	active_menu = ""
	if stage_clear_canvas != null:
		stage_clear_canvas.visible = false
	_play_sfx("ui_click")
	if idx == 0 and st_i < 4:
		# 다음 챕터 즉시 출격 (D&D 2 스테이지 간 자동 휴식·물약/링 보충!)
		GameState.heal_hp(GameState.max_hp)
		GameState.potions = GameState.max_potions
		dnd_ring.restock_at_tavern()
		_start_dungeon(st_i + 1)
	else:
		_enter_tavern()

func _on_stage_clear_gui_input(event: InputEvent) -> void:
	if active_menu != "stage_clear" or stage_clear_canvas == null:
		return
	if event is InputEventMouseMotion:
		var mp_sc: Vector2 = (event as InputEventMouseMotion).position
		var prev_h: int = stage_clear_hover
		stage_clear_hover = -1
		for bi_s: int in range(2):
			if _get_stage_clear_btn_rect(bi_s).has_point(mp_sc):
				stage_clear_hover = bi_s
				break
		stage_clear_canvas.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if stage_clear_hover >= 0 else Control.CURSOR_ARROW
		if prev_h != stage_clear_hover:
			stage_clear_canvas.queue_redraw()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mp_c: Vector2 = (event as InputEventMouseButton).position
		for bi_c: int in range(2):
			if _get_stage_clear_btn_rect(bi_c).has_point(mp_c):
				_exec_stage_clear_action(bi_c)
				return

func _draw_stage_clear_canvas() -> void:
	if stage_clear_canvas == null or active_menu != "stage_clear":
		return
	var c: Control = stage_clear_canvas
	var font: Font = ui_font if ui_font != null else ThemeDB.fallback_font
	var tfont: Font = title_font if title_font != null else font
	var fa: float = clampf(stage_clear_clock / 0.30, 0.0, 1.0)
	var is_en: bool = (SettingsManagerMod.language == "en")

	c.draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.012, 0.010, 0.020, 0.86 * fa))
	var panel: Rect2 = Rect2(170.0, 68.0, 940.0, 584.0)
	c.draw_rect(panel.grow(8.0), Color(0.01, 0.008, 0.016, 0.90 * fa))
	c.draw_rect(panel, Color(0.042, 0.036, 0.060, 0.98 * fa))
	c.draw_rect(panel, Color(0.88, 0.70, 0.32, 0.96 * fa), false, 2.2)
	c.draw_rect(panel.grow(-6.0), Color(0.56, 0.44, 0.24, 0.48 * fa), false, 1.0)

	# 상단 금박 챕터 클리어 헤더
	var ch_rom: String = str(stage_clear_data.get("chapter_roman", "I"))
	var st_ttl: String = str(stage_clear_data.get("stage_title", ""))
	var b_nm: String = str(stage_clear_data.get("boss_name", ""))
	c.draw_rect(Rect2(panel.position.x + 2.0, panel.position.y + 2.0, panel.size.x - 4.0, 108.0), Color(0.10, 0.075, 0.045, 0.56 * fa))
	c.draw_string_outline(tfont, Vector2(panel.position.x, panel.position.y + 52.0), "CHAPTER %s  CLEAR" % ch_rom, HORIZONTAL_ALIGNMENT_CENTER, panel.size.x, 34, 6, Color(0.02, 0.01, 0.02, 0.96 * fa))
	c.draw_string(tfont, Vector2(panel.position.x, panel.position.y + 52.0), "CHAPTER %s  CLEAR" % ch_rom, HORIZONTAL_ALIGNMENT_CENTER, panel.size.x, 34, Color(1.0, 0.92, 0.56, fa))
	var sub_l: String = ("%s  ·  Seal Lord [%s] Defeated" if is_en else "%s  ·  봉인 군주 [%s] 토벌 완료") % [st_ttl, b_nm]
	c.draw_string(font, Vector2(panel.position.x, panel.position.y + 88.0), sub_l, HORIZONTAL_ALIGNMENT_CENTER, panel.size.x, 14, Color(0.90, 0.86, 0.78, 0.94 * fa))
	c.draw_line(Vector2(panel.position.x + 36.0, panel.position.y + 112.0), Vector2(panel.end.x - 36.0, panel.position.y + 112.0), Color(0.88, 0.70, 0.32, 0.65 * fa), 1.4)

	# 좌측: 영웅 초상화 카드
	var hid_c: String = _get_hero_id()
	var hd_c: Dictionary = _get_hero_dict()
	var p_card: Rect2 = Rect2(206.0, 206.0, 206.0, 326.0)
	c.draw_rect(p_card, Color(0.030, 0.026, 0.046, 0.96 * fa))
	c.draw_rect(p_card, Color(0.76, 0.60, 0.30, 0.78 * fa), false, 1.5)
	var pr_c: Rect2 = Rect2(p_card.position.x + 18.0, p_card.position.y + 18.0, 170.0, 202.0)
	if hero_portraits.has(hid_c):
		c.draw_texture_rect(hero_portraits[hid_c] as Texture2D, pr_c, false, Color(1.0, 1.0, 1.0, fa))
	elif hero_textures.has(hid_c):
		c.draw_texture_rect(hero_textures[hid_c] as Texture2D, pr_c, false, Color(1.0, 1.0, 1.0, fa))
	c.draw_rect(pr_c, Color(0.94, 0.78, 0.38, 0.90 * fa), false, 1.6)
	c.draw_string(tfont, Vector2(p_card.position.x, p_card.position.y + 252.0), str(hd_c["name"]), HORIZONTAL_ALIGNMENT_CENTER, p_card.size.x, 16, Color(1.0, 0.94, 0.70, fa))
	c.draw_string(font, Vector2(p_card.position.x, p_card.position.y + 278.0), "%s  ·  Lv.%d" % [str(hd_c["job"]), GameState.level], HORIZONTAL_ALIGNMENT_CENTER, p_card.size.x, 12, Color(0.78, 0.80, 0.88, fa))
	c.draw_string(font, Vector2(p_card.position.x, p_card.position.y + 306.0), "보유 골드  %dG" % GameState.gold, HORIZONTAL_ALIGNMENT_CENTER, p_card.size.x, 12, Color(1.0, 0.86, 0.42, fa))

	# 중앙: D&D 2 전적 정산 테이블
	var tbl_r: Rect2 = Rect2(434.0, 206.0, 392.0, 326.0)
	c.draw_rect(tbl_r, Color(0.030, 0.026, 0.046, 0.94 * fa))
	c.draw_rect(tbl_r, Color(0.56, 0.46, 0.30, 0.62 * fa), false, 1.2)
	c.draw_string(tfont, tbl_r.position + Vector2(20.0, 34.0), "EXPEDITION TALLY" if is_en else "원정 정산 기록", HORIZONTAL_ALIGNMENT_LEFT, 340.0, 15, Color(1.0, 0.88, 0.52, fa))
	c.draw_line(tbl_r.position + Vector2(18.0, 48.0), Vector2(tbl_r.end.x - 18.0, tbl_r.position.y + 48.0), Color(0.72, 0.58, 0.30, 0.45 * fa), 1.1)

	var el_s: float = float(stage_clear_data.get("elapsed", 0.0))
	var el_m: int = int(floor(el_s / 60.0))
	var el_sec: int = int(floor(el_s)) % 60
	var rows_sc: Array[Array] = [
		["클리어 타임" if not is_en else "CLEAR TIME", "%02d:%02d" % [el_m, el_sec], Color(0.95, 0.94, 0.90)],
		["처치한 적" if not is_en else "ENEMIES SLAIN", "%d" % int(stage_clear_data.get("kills", 0)), Color(0.95, 0.94, 0.90)],
		["최고 콤보" if not is_en else "MAX COMBO", "%d HITS" % int(stage_clear_data.get("combo", 0)), Color(1.0, 0.82, 0.38)],
		["피격 횟수" if not is_en else "DAMAGE TAKEN", "%d 회" % int(stage_clear_data.get("hits", 0)) if not is_en else "%d Hits" % int(stage_clear_data.get("hits", 0)), Color(0.55, 0.94, 0.68) if int(stage_clear_data.get("hits", 0)) <= 2 else Color(0.94, 0.66, 0.56)],
		["랭크 보너스" if not is_en else "RANK BONUS", "+%d G" % int(stage_clear_data.get("bonus_gold", 0)), Color(1.0, 0.90, 0.42)]
	]
	for ri_s: int in range(rows_sc.size()):
		var ry_s: float = tbl_r.position.y + 82.0 + float(ri_s) * 48.0
		if ri_s > 0:
			c.draw_line(Vector2(tbl_r.position.x + 20.0, ry_s - 28.0), Vector2(tbl_r.end.x - 20.0, ry_s - 28.0), Color(0.32, 0.28, 0.40, 0.34 * fa), 1.0)
		var rcol_s: Color = rows_sc[ri_s][2] as Color
		c.draw_string(font, Vector2(tbl_r.position.x + 22.0, ry_s), str(rows_sc[ri_s][0]), HORIZONTAL_ALIGNMENT_LEFT, 190.0, 14, Color(0.76, 0.78, 0.86, fa))
		c.draw_string(tfont, Vector2(tbl_r.position.x + 190.0, ry_s), str(rows_sc[ri_s][1]), HORIZONTAL_ALIGNMENT_RIGHT, 180.0, 17, Color(rcol_s.r, rcol_s.g, rcol_s.b, fa))

	# 우측: 단조 황금 랭크 인장 스탬프 (0.45초 쾅! 스탬프 연출)
	var rbox: Rect2 = Rect2(846.0, 206.0, 228.0, 326.0)
	c.draw_rect(rbox, Color(0.034, 0.028, 0.050, 0.96 * fa))
	c.draw_rect(rbox, Color(0.76, 0.60, 0.30, 0.72 * fa), false, 1.4)
	c.draw_string(font, Vector2(rbox.position.x, rbox.position.y + 38.0), "CLEAR RANK", HORIZONTAL_ALIGNMENT_CENTER, rbox.size.x, 12, Color(0.84, 0.78, 0.62, fa))
	var stamp_p: float = clampf((stage_clear_clock - 0.14) / 0.24, 0.0, 1.0)
	var stamp_sc: float = lerpf(2.2, 1.0, stamp_p * stamp_p)
	var rk_col: Color = stage_clear_data.get("rank_col", Color(1.0, 0.86, 0.30)) as Color
	var rk_ctr: Vector2 = Vector2(rbox.get_center().x, rbox.position.y + 168.0)
	if stamp_p > 0.01:
		c.draw_set_transform(rk_ctr, 0.0, Vector2(stamp_sc, stamp_sc))
		c.draw_circle(Vector2.ZERO, 76.0, Color(rk_col.r, rk_col.g, rk_col.b, 0.14 * stamp_p))
		c.draw_circle(Vector2.ZERO, 62.0, Color(0.08, 0.06, 0.05, 0.96 * stamp_p))
		c.draw_arc(Vector2.ZERO, 62.0, 0.0, TAU, 36, Color(rk_col.r, rk_col.g, rk_col.b, 0.96 * stamp_p), 3.0)
		c.draw_arc(Vector2.ZERO, 53.0, 0.0, TAU, 32, Color(rk_col.r, rk_col.g, rk_col.b, 0.48 * stamp_p), 1.3)
		c.draw_string_outline(tfont, Vector2(-50.0, 26.0), str(stage_clear_data.get("rank", "S")), HORIZONTAL_ALIGNMENT_CENTER, 100.0, 72, 6, Color(0.02, 0.01, 0.02, 0.96 * stamp_p))
		c.draw_string(tfont, Vector2(-50.0, 26.0), str(stage_clear_data.get("rank", "S")), HORIZONTAL_ALIGNMENT_CENTER, 100.0, 72, Color(rk_col.r, rk_col.g, rk_col.b, stamp_p))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	c.draw_string(tfont, Vector2(rbox.position.x, rbox.position.y + 278.0), str(stage_clear_data.get("rank_title", "")), HORIZONTAL_ALIGNMENT_CENTER, rbox.size.x, 16, Color(rk_col.r, rk_col.g, rk_col.b, fa))
	c.draw_string(font, Vector2(rbox.position.x + 12.0, rbox.position.y + 306.0), "다음 출격 시 물약·링 자동 보급" if not is_en else "Potions & Ring auto-restocked", HORIZONTAL_ALIGNMENT_CENTER, rbox.size.x - 24.0, 11, Color(0.72, 0.74, 0.82, fa))

	# 하단 2버튼 ([Enter] 다음 관문 출격 / [ESC] 선술집 귀환)
	var b0: Rect2 = _get_stage_clear_btn_rect(0)
	var h0: bool = (stage_clear_hover == 0)
	c.draw_rect(b0, Color(0.36, 0.24, 0.09, 0.98) if h0 else Color(0.24, 0.16, 0.07, 0.96))
	c.draw_rect(b0, Color(1.0, 0.88, 0.42, 1.0) if h0 else Color(0.90, 0.70, 0.30, 0.94), false, 2.2)
	var next_r_s: String = str(stage_clear_data.get("next_roman", "II"))
	var b0_lbl: String = ("NEXT CHAPTER (%s)  [Enter]" if is_en else "다음 관문 출격 · CHAPTER %s  [Enter]") % next_r_s
	c.draw_string(tfont, b0.position + Vector2(0.0, 33.0), b0_lbl, HORIZONTAL_ALIGNMENT_CENTER, b0.size.x, 16, Color(1.0, 0.96, 0.78))

	var b1: Rect2 = _get_stage_clear_btn_rect(1)
	var h1: bool = (stage_clear_hover == 1)
	c.draw_rect(b1, Color(0.16, 0.14, 0.22, 0.96) if h1 else Color(0.09, 0.08, 0.14, 0.94))
	c.draw_rect(b1, Color(0.86, 0.72, 0.38, 0.94) if h1 else Color(0.48, 0.44, 0.56, 0.78), false, 1.6)
	var b1_lbl: String = "RETURN TO TAVERN  [ESC]" if is_en else "여명의 선술집으로 귀환  [ESC]"
	c.draw_string(font, b1.position + Vector2(0.0, 32.0), b1_lbl, HORIZONTAL_ALIGNMENT_CENTER, b1.size.x, 15, Color(0.92, 0.92, 0.96))

func _open_monument_menu() -> void:
	var was_open: bool = (active_menu == "monument")
	active_menu = "monument"
	if not was_open:
		_play_sfx("paper_open")
	var best_t_str: String = "미기록 (ST5 클리어 시 갱신)"
	if GameState.best_clear_sec > 0.0:
		var bm: int = int(floor(GameState.best_clear_sec / 60.0))
		var bs: int = int(floor(GameState.best_clear_sec)) % 60
		best_t_str = "%02d분 %02d초" % [bm, bs]
	var ng_lv: int = GameState.ng_plus_level
	var ng_unlocked: bool = GameState.cleared_stages >= 5
	var ng_desc: String = "기본 난이도 (NG+0)  ·  적 능력치 ×1.00 · 보상 ×1.00"
	if ng_lv > 0:
		ng_desc = "잿빛 각성 NG+%d  ·  적 HP ×%.2f · 적 공격 ×%.2f · 골드/XP ×%.2f · 유물 드롭 +%d%%" % [
			ng_lv, GameState.get_ng_enemy_hp_mult(), GameState.get_ng_enemy_atk_mult(), GameState.get_ng_reward_mult(), ng_lv * 8
		]
	var lines: PackedStringArray = PackedStringArray([
		"━━━  서약의 전당 — 누적 원정 기록  ━━━",
		"· 최단 완주 기록: %s   |   최대 연속 콤보: %d HIT" % [best_t_str, GameState.best_combo],
		"· 누적 처치: %d기   |   정복한 관문: %d / 5" % [GameState.total_kills, GameState.cleared_stages],
		"· 최후의 봉인 처형: %d회   |   SS RANK 토벌: %d회" % [GameState.finisher_kills, GameState.ss_rank_count],
		"· 수집 전설 단조: %d종   |   수집 던전 유물: %d종" % [GameState.forged_items.size(), GameState.collected_relics.size()],
		"",
		"━━━  다회차 잿빛 각성 (NG+1 ~ NG+5)  ━━━",
		"현재 난이도: %s" % ng_desc,
		"NG+ 해금: %s" % ("✅ ST5 적룡왕 이그니스 토벌 완료 — 자유 조절 가능!" if ng_unlocked else "ST5 적룡왕 이그니스 토벌 후 잿빛 각성(NG+1~5) 해금")
	])
	var can_up: bool = ng_unlocked and ng_lv < 5
	var can_down: bool = ng_lv > 0
	var up_lbl: String = "[1] 잿빛 각성 단계 올리기  (NG+%d → NG+%d)" % [ng_lv, mini(5, ng_lv + 1)] if ng_lv < 5 else "[1] 잿빛 각성 최대 단계 도달 (NG+5)"
	if not ng_unlocked:
		up_lbl = "[1] 잿빛 각성 잠김  (ST5 적룡왕 이그니스 토벌 시 해금)"
	var items: Array[Dictionary] = [
		{
			"text": up_lbl,
			"col": Color(1.0, 0.42, 0.24) if can_up else Color(0.46, 0.46, 0.54),
			"secondary": not can_up,
			"disabled": not can_up
		},
		{
			"text": "[2] 잿빛 각성 단계 낮추기  (NG+%d → NG+%d)" % [ng_lv, maxi(0, ng_lv - 1)],
			"col": Color(0.48, 0.88, 1.0) if can_down else Color(0.46, 0.46, 0.54),
			"secondary": not can_down,
			"disabled": not can_down
		},
		{
			"text": "[3] 모험가 도감 (군주·유물·전설 단조 기록)",
			"col": Color(0.96, 0.82, 0.44),
			"secondary": false,
			"disabled": false
		},
		{
			"text": "[4] 비석에서 물러나기  (ESC)",
			"col": Color(0.84, 0.78, 0.66),
			"secondary": true,
			"disabled": false
		}
	]
	_set_menu_ui("서약의 기록 비석  ·  원정 기록  &  잿빛 각성(NG+)", "\n".join(lines), items)

func _apply_bgm_vol_level() -> void:
	var bgm_node: Node = get_node_or_null("/root/BGMManager")
	if bgm_node == null:
		return
	var db_vals: Array[float] = [-25.0, -11.0, -4.5, 0.0]
	bgm_node.set("is_muted", bgm_vol_level <= 0)
	bgm_node.set("user_volume_db", db_vals[clampi(bgm_vol_level, 0, 3)])
	if bgm_node.has_method("_apply_volume"):
		bgm_node.call("_apply_volume", 0.12)

func _open_skill_tree_menu() -> void:
	var was_open: bool = (active_menu == "skills")
	active_menu = "skills"
	if menu_panel != null:
		menu_panel.visible = false
	if ritual_panel != null:
		ritual_panel.visible = false
	if equip_canvas != null:
		equip_canvas.visible = false
	if pause_canvas != null:
		pause_canvas.visible = false
	if stage_clear_canvas != null:
		stage_clear_canvas.visible = false
	if settings_ui != null:
		settings_ui.call("close_panel")
	if steam_modal_ui != null:
		steam_modal_ui.call("close_modal")
	if mode == Mode.TITLE:
		ui_layer.visible = false
		if title_ui != null:
			title_ui.visible = title_menu_unlocked and title_boot_done
		_refresh_title_buttons()
	if not was_open:
		_play_sfx("paper_open")
		skill_tree_hover_idx = -1
		skill_tree_learn_hovered = false
		skill_tree_close_hovered = false
	skill_tree_sel_idx = clampi(skill_tree_sel_idx, 0, 11)
	if skill_tree_canvas != null:
		skill_tree_canvas.visible = true
		skill_tree_canvas.queue_redraw()

func _try_learn_skill_at(idx: int) -> void:
	var sk_defs_h: Array[Dictionary] = GameState.get_hero_skill_defs()
	if idx < 0 or idx >= sk_defs_h.size():
		return
	skill_tree_sel_idx = idx
	var sk_pick: Dictionary = sk_defs_h[idx]
	var sid_p: String = str(sk_pick["id"])
	if GameState.get_khazan_skill_level(sid_p) >= 3:
		_try_train_transcendence()
		return
	var res_sk: Dictionary = GameState.learn_khazan_skill(sid_p)
	if bool(res_sk.get("ok", false)):
		_play_sfx("forge_done")
		skill_tree_flash_idx = idx
		skill_tree_flash_t = 0.72
		_spawn_light_pillar(player_pos, 72.0, sk_pick["col"] as Color, 0.50)
		_trigger_impact_juice(0.42, sk_pick["col"] as Color, 0.14)
	else:
		_play_sfx("shop_deny")
	_show_toast(str(res_sk.get("msg", "")), 2.8)
	if skill_tree_canvas != null:
		skill_tree_canvas.queue_redraw()

func _try_train_transcendence() -> void:
	var res_tr: Dictionary = GameState.train_transcendence_mastery()
	if bool(res_tr.get("ok", false)):
		_play_sfx("forge_done")
		skill_tree_flash_idx = skill_tree_sel_idx
		skill_tree_flash_t = 0.72
		_spawn_light_pillar(player_pos, 84.0, Color(1.0, 0.84, 0.36), 0.55)
		_trigger_impact_juice(0.45, Color(1.0, 0.84, 0.36), 0.14)
	else:
		_play_sfx("shop_deny")
	_show_toast(str(res_tr.get("msg", "")), 3.0)
	if skill_tree_canvas != null:
		skill_tree_canvas.queue_redraw()

func _get_skill_node_rect(ni: int) -> Rect2:
	# PoE 2 스타일 성좌형 패시브 노드 배치 (0~8: 3분기 9노드 / 9~11: 최상단 3대 핵심 키스톤!)
	var centers: Array[Vector2] = [
		Vector2(256.0, 530.0), Vector2(194.0, 424.0), Vector2(262.0, 324.0),
		Vector2(424.0, 512.0), Vector2(424.0, 412.0), Vector2(424.0, 314.0),
		Vector2(592.0, 530.0), Vector2(654.0, 424.0), Vector2(586.0, 324.0),
		Vector2(212.0, 212.0), Vector2(424.0, 204.0), Vector2(636.0, 212.0)
	]
	var idx: int = clampi(ni, 0, centers.size() - 1)
	var sz: float = 68.0 if idx >= 9 else 56.0
	var c: Vector2 = centers[idx]
	return Rect2(c.x - sz * 0.5, c.y - sz * 0.5, sz, sz)

func _get_skill_usage_hint(sid: String) -> String:
	match sid:
		"swift_combo":
			return "[Z] 3단 연타의 피니시 일격이 자동 강화됩니다."
		"swift_pursuit":
			return "[SPACE] 회피·슬라이드 직후 1.6초 내 첫 공격이 고속 추격기로 발동합니다."
		"swift_blood":
			return "[E] 브루탈 처형 적중 시 체력을 회복하고 전술 물자를 보급합니다."
		"guard_brink":
			return "[C] 적 공격 직전 가드(패링) 판정과 기력 파괴력이 상승합니다."
		"guard_reflect":
			return "[C] 직전 패링 성공 직후 반격(달인의 일격) 피해와 충격파가 대폭 증폭됩니다."
		"guard_poise":
			return "[C] 가드 유지 스태미나 소모가 줄고 가드 브레이크 회복 속도가 2배 빨라집니다."
		"spirit_double":
			return "[A/S] 전술 링 투척 아이템과 영창 마법 위력 및 폭발 범위가 대폭 상승합니다."
		"spirit_brutal":
			return "[↑+Z] 띄우기·공중 콤보·급강하 피해가 +30% 증가하고 탈진 [E] 처형이 강화됩니다."
		"spirit_phantom":
			return "[Tab] 길드 동료 난입 쿨타임이 -25% 단축되고 패링 불씨 러시가 +1.5초 연장됩니다."
		"ks_stormweaver":
			return "치명타가 터질 때마다 적들 사이로 보랏빛 연쇄 전격이 자동 튕깁니다."
		"ks_solar_bastion":
			return "[C] 가드·패링 성공 시 황금 태양 화염구 6발이 사방으로 방사됩니다."
		"ks_ashen_nova":
			return "적을 처치할 때마다 화염 시체 폭발이 일어나 주변 적에게 연쇄 피해를 줍니다."
		_:
			return "습득 즉시 영웅의 전투 기술에 영구 반영됩니다."

func _wrap_ko_lines(text: String, max_chars: int) -> Array[String]:
	var out: Array[String] = []
	var paras: PackedStringArray = text.split("\n")
	for p_str: String in paras:
		var cur: String = ""
		var words: PackedStringArray = p_str.split(" ")
		for w: String in words:
			if cur.length() == 0:
				cur = w
			elif cur.length() + 1 + w.length() <= max_chars:
				cur += " " + w
			else:
				out.append(cur)
				cur = w
		if cur.length() > 0:
			out.append(cur)
	return out

func _on_skill_tree_gui_input(ev: InputEvent) -> void:
	if active_menu != "skills":
		return
	var close_r: Rect2 = Rect2(1042.0, 62.0, 134.0, 34.0)
	var learn_r: Rect2 = Rect2(786.0, 540.0, 358.0, 46.0)
	var trans_r: Rect2 = Rect2(786.0, 594.0, 358.0, 36.0)
	var panel_r: Rect2 = Rect2(84.0, 44.0, 1112.0, 632.0)
	if ev is InputEventMouseMotion:
		var mp: Vector2 = (ev as InputEventMouseMotion).position
		var prev_h: int = skill_tree_hover_idx
		skill_tree_hover_idx = -1
		for ni: int in range(12):
			if _get_skill_node_rect(ni).grow(8.0).has_point(mp):
				skill_tree_hover_idx = ni
				break
		if skill_tree_hover_idx != -1 and skill_tree_hover_idx != prev_h:
			_play_sfx("ui_hover")
		skill_tree_learn_hovered = learn_r.has_point(mp)
		skill_tree_trans_hovered = trans_r.has_point(mp)
		skill_tree_close_hovered = close_r.has_point(mp)
		if skill_tree_canvas != null:
			var is_hand: bool = (skill_tree_hover_idx != -1) or skill_tree_learn_hovered or skill_tree_trans_hovered or skill_tree_close_hovered
			skill_tree_canvas.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if is_hand else Control.CURSOR_ARROW
		return
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var mp_c: Vector2 = mb.position
			if close_r.has_point(mp_c) or not panel_r.has_point(mp_c):
				_close_active_menu()
				return
			if trans_r.has_point(mp_c):
				_try_train_transcendence()
				return
			if learn_r.has_point(mp_c):
				_try_learn_skill_at(skill_tree_sel_idx)
				return
			for ni_c: int in range(12):
				if _get_skill_node_rect(ni_c).grow(8.0).has_point(mp_c):
					if skill_tree_sel_idx == ni_c or mb.double_click:
						_try_learn_skill_at(ni_c)
					else:
						skill_tree_sel_idx = ni_c
						_play_sfx("ui_hover")
						if skill_tree_canvas != null:
							skill_tree_canvas.queue_redraw()
					return

func _draw_skill_tree_canvas() -> void:
	if skill_tree_canvas == null or active_menu != "skills":
		return
	var c: Control = skill_tree_canvas
	var font: Font = ui_font if ui_font != null else ThemeDB.fallback_font
	var tfont: Font = title_font if title_font != null else font
	var hd_sk: Dictionary = _get_hero_dict()
	var hid_sk: String = _get_hero_id()
	var vis_sk: Dictionary = HERO_VISUALS.get(hid_sk, HERO_VISUALS["paladin"]) as Dictionary
	var h_col: Color = vis_sk["w_col"] as Color
	var sk_defs: Array[Dictionary] = GameState.get_hero_skill_defs()
	if sk_defs.size() < 9:
		return

	# 1) 풀스크린 다크 비네팅 딤
	c.draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.014, 0.011, 0.022, 0.84))

	# 2) 메인 다크 판타지 무술 전당 패널 (앤틱 골드 이중 프레임 + 4모서리 다이아몬드 장식)
	var panel_r: Rect2 = Rect2(84.0, 44.0, 1112.0, 632.0)
	c.draw_rect(Rect2(panel_r.position + Vector2(0.0, 6.0), panel_r.size), Color(0.0, 0.0, 0.0, 0.72))
	c.draw_rect(panel_r, Color(0.044, 0.039, 0.062, 0.98))
	c.draw_rect(Rect2(panel_r.position.x, panel_r.position.y, panel_r.size.x, 76.0), Color(0.072, 0.056, 0.088, 0.96))
	c.draw_rect(panel_r, Color(0.84, 0.66, 0.30, 0.95), false, 2.2)
	c.draw_rect(Rect2(panel_r.position + Vector2(5.0, 5.0), panel_r.size - Vector2(10.0, 10.0)), Color(0.68, 0.54, 0.28, 0.34), false, 1.0)
	var p_corners: Array[Vector2] = [
		panel_r.position,
		Vector2(panel_r.position.x + panel_r.size.x, panel_r.position.y),
		Vector2(panel_r.position.x, panel_r.position.y + panel_r.size.y),
		panel_r.position + panel_r.size
	]
	for pcn: Vector2 in p_corners:
		var pcd: PackedVector2Array = PackedVector2Array([
			pcn + Vector2(0.0, -6.5), pcn + Vector2(6.5, 0.0),
			pcn + Vector2(0.0, 6.5), pcn + Vector2(-6.5, 0.0)
		])
		c.draw_colored_polygon(pcd, Color(0.95, 0.78, 0.36, 0.98))

	# 3) 상단 헤더: 영웅 초상화 + 타이틀 + SP 문장 + 닫기 버튼
	var port_r: Rect2 = Rect2(108.0, 56.0, 50.0, 50.0)
	c.draw_rect(port_r, Color(0.03, 0.025, 0.05, 0.98))
	if hero_portraits.has(hid_sk):
		c.draw_texture_rect(hero_portraits[hid_sk] as Texture2D, port_r, false)
	elif hero_textures.has(hid_sk):
		c.draw_texture_rect(hero_textures[hid_sk] as Texture2D, port_r, false)
	c.draw_rect(port_r, Color(0.92, 0.74, 0.34, 0.95), false, 1.8)

	var total_sk_lv: int = GameState.get_total_skill_levels()
	var m_rank: int = GameState.mastery_rank
	c.draw_string(tfont, Vector2(172.0, 79.0), "%s  ·  성좌 패시브 스킬트리" % str(hd_sk["name"]), HORIZONTAL_ALIGNMENT_LEFT, 560.0, 21, Color(1.0, 0.92, 0.64))
	c.draw_string(font, Vector2(172.0, 100.0), "무기: %s   ·   성좌 숙련 %d / 36   ·   잿빛 초월 +%d" % [str(hd_sk["weapon"]), total_sk_lv, m_rank], HORIZONTAL_ALIGNMENT_LEFT, 610.0, 12, Color(0.76, 0.75, 0.80))

	# 보유 SP 문장 배지
	var sp_pulse: float = 0.5 + 0.5 * sin(anim_clock * 4.2)
	var sp_box: Rect2 = Rect2(842.0, 60.0, 184.0, 38.0)
	var has_sp: bool = GameState.sp > 0
	c.draw_rect(sp_box, Color(0.14, 0.08, 0.05, 0.96) if has_sp else Color(0.07, 0.065, 0.10, 0.92))
	c.draw_rect(sp_box, Color(1.0, 0.82, 0.34, 0.72 + 0.28 * sp_pulse) if has_sp else Color(0.45, 0.42, 0.48, 0.70), false, 1.8)
	c.draw_string(font, Vector2(sp_box.position.x, sp_box.position.y + 24.0), "보유 SP  :  %d" % GameState.sp, HORIZONTAL_ALIGNMENT_CENTER, sp_box.size.x, 15, Color(1.0, 0.93, 0.56) if has_sp else Color(0.62, 0.62, 0.68))

	# 닫기 버튼
	var close_r: Rect2 = Rect2(1042.0, 62.0, 134.0, 34.0)
	c.draw_rect(close_r, Color(0.18, 0.12, 0.14, 0.96) if skill_tree_close_hovered else Color(0.08, 0.07, 0.11, 0.92))
	c.draw_rect(close_r, Color(0.95, 0.78, 0.38, 0.96) if skill_tree_close_hovered else Color(0.56, 0.46, 0.30, 0.78), false, 1.4)
	c.draw_string(font, Vector2(close_r.position.x, close_r.position.y + 22.0), "✕  닫기 [U]", HORIZONTAL_ALIGNMENT_CENTER, close_r.size.x, 13, Color(0.95, 0.90, 0.78))

	c.draw_line(Vector2(102.0, 120.0), Vector2(1178.0, 120.0), Color(0.78, 0.60, 0.28, 0.52), 1.4)

	# 4) 좌측 PoE 2 스타일 성좌형 패시브 스킬 웹 (x: 108..740, 성운 오라 + 황금 연결망 + 12개 원형 메달 + 3대 키스톤!)
	var tree_bg: Rect2 = Rect2(108.0, 134.0, 632.0, 520.0)
	c.draw_rect(tree_bg, Color(0.018, 0.022, 0.036, 0.97))
	c.draw_rect(tree_bg, Color(0.62, 0.50, 0.28, 0.58), false, 1.4)

	# 성좌 천구 배경 링 & 은하수 성운 클러스터 + 미세 별빛
	var origin_c: Vector2 = Vector2(424.0, 612.0)
	var web_ctr: Vector2 = Vector2(424.0, 396.0)
	c.draw_arc(web_ctr, 232.0, 0.0, TAU, 64, Color(0.54, 0.44, 0.28, 0.14), 1.2)
	c.draw_arc(web_ctr, 152.0, 0.0, TAU, 48, Color(0.46, 0.62, 0.72, 0.12), 1.0)
	c.draw_circle(Vector2(226.0, 340.0), 118.0, Color(0.32, 0.18, 0.58, 0.10))
	c.draw_circle(Vector2(424.0, 310.0), 124.0, Color(0.14, 0.48, 0.56, 0.11))
	c.draw_circle(Vector2(622.0, 340.0), 118.0, Color(0.58, 0.20, 0.12, 0.10))
	for st_i: int in range(32):
		var stx: float = 122.0 + float((st_i * 197) % 604)
		var sty: float = 148.0 + float((st_i * 131) % 492)
		var sta: float = 0.20 + 0.35 * sin(anim_clock * 2.2 + float(st_i))
		c.draw_circle(Vector2(stx, sty), 1.4 if st_i % 3 == 0 else 1.0, Color(0.92, 0.88, 0.72, sta))

	# 3대 분기 상단 엠블럼 타이틀
	var branch_hdrs: Array[Dictionary] = [
		{"x": 212.0, "txt": "폭풍 · 맹공 성좌", "col": Color(0.72, 0.50, 1.0)},
		{"x": 424.0, "txt": "성화 · 수호 성좌", "col": Color(1.0, 0.86, 0.38)},
		{"x": 636.0, "txt": "잿빛 · 불씨 성좌", "col": Color(1.0, 0.46, 0.22)}
	]
	for bh_d: Dictionary in branch_hdrs:
		var bhx: float = float(bh_d["x"])
		var bhc: Color = bh_d["col"] as Color
		c.draw_string_outline(font, Vector2(bhx - 90.0, 158.0), str(bh_d["txt"]), HORIZONTAL_ALIGNMENT_CENTER, 180.0, 12, 3, Color(0.01, 0.01, 0.02, 0.94))
		c.draw_string(font, Vector2(bhx - 90.0, 158.0), str(bh_d["txt"]), HORIZONTAL_ALIGNMENT_CENTER, 180.0, 12, bhc)

	# 성좌 연결망 (Origin -> Tier1 -> Tier2 -> Tier3 -> Keystone + 클러스터 교차선!)
	var web_edges: Array = [
		[-1, 0], [-1, 3], [-1, 6],
		[0, 1], [1, 2], [2, 9], [1, 9],
		[3, 4], [4, 5], [5, 10],
		[6, 7], [7, 8], [8, 11], [7, 11],
		[0, 3], [3, 6], [2, 5], [5, 8]
	]
	for edge_v: Variant in web_edges:
		var ed: Array = edge_v as Array
		var ia: int = int(ed[0])
		var ib: int = int(ed[1])
		var pa: Vector2 = origin_c if ia < 0 else _get_skill_node_rect(ia).get_center()
		var pb: Vector2 = _get_skill_node_rect(ib).get_center()
		var lva: int = 1 if ia < 0 else (GameState.get_khazan_skill_level(str(sk_defs[ia]["id"])) if ia < sk_defs.size() else 0)
		var lvb: int = GameState.get_khazan_skill_level(str(sk_defs[ib]["id"])) if ib < sk_defs.size() else 0
		var is_lit: bool = (lva > 0 and lvb > 0)
		var is_half: bool = (lva > 0 or lvb > 0)
		c.draw_line(pa, pb, Color(0.06, 0.06, 0.09, 0.95), 5.0 if is_lit else 3.0)
		if is_lit:
			c.draw_line(pa, pb, Color(1.0, 0.84, 0.34, 0.42), 4.8)
			c.draw_line(pa, pb, Color(1.0, 0.96, 0.72, 0.96), 2.2)
			var ft_e: float = fmod(anim_clock * 0.75 + float(ia + ib) * 0.19, 1.0)
			c.draw_circle(pa.lerp(pb, ft_e), 3.0, Color(1.0, 0.98, 0.82, 0.96))
		elif is_half:
			c.draw_line(pa, pb, Color(0.76, 0.62, 0.32, 0.48), 1.8)
		else:
			c.draw_line(pa, pb, Color(0.32, 0.34, 0.42, 0.38), 1.3)

	# 하단 중앙 클래스 성좌 원점 (PoE 2 레드/골드 오리진 코어!)
	c.draw_circle(origin_c, 22.0, Color(0.88, 0.22, 0.16, 0.22 + 0.10 * sp_pulse))
	c.draw_circle(origin_c, 15.0, Color(0.18, 0.04, 0.05, 0.98))
	c.draw_arc(origin_c, 15.0, 0.0, TAU, 24, Color(1.0, 0.84, 0.38, 0.96), 2.2)
	c.draw_string(tfont, origin_c + Vector2(-12.0, 6.0), "Ω", HORIZONTAL_ALIGNMENT_CENTER, 24.0, 14, Color(1.0, 0.92, 0.60))

	var roman_tags: Array[String] = ["I", "II", "III"]
	var node_cnt: int = mini(12, sk_defs.size())
	# 12개 원형 성좌 메달 노드 렌더링 (0~8: 영웅 무술 / 9~11: 대형 키스톤!)
	for ni: int in range(node_cnt):
		var sk: Dictionary = sk_defs[ni]
		var sid: String = str(sk["id"])
		var b_col_n: Color = sk["col"] as Color
		var is_ks: bool = bool(sk.get("keystone", false)) or ni >= 9
		var sk_lv: int = GameState.get_khazan_skill_level(sid)
		var is_learned: bool = sk_lv > 0
		var is_maxed: bool = sk_lv >= 3
		var can_up: bool = (not is_maxed) and (GameState.sp >= int(sk.get("cost", 1)))
		var is_sel: bool = (ni == skill_tree_sel_idx)
		var is_hov: bool = (ni == skill_tree_hover_idx)
		var nr: Rect2 = _get_skill_node_rect(ni)
		var nctr: Vector2 = nr.get_center()
		var nrad: float = nr.size.x * 0.5

		if is_ks:
			# 키스톤 대형 오라 후광 + 회전 룬 링!
			c.draw_circle(nctr, nrad + 14.0, Color(b_col_n.r, b_col_n.g, b_col_n.b, (0.24 if is_learned else 0.12) + 0.06 * sp_pulse))
			c.draw_arc(nctr, nrad + 7.0, anim_clock * 0.55, anim_clock * 0.55 + PI * 1.45, 32, Color(1.0, 0.88, 0.42, 0.72 if is_learned else 0.36), 1.6)
		if is_sel:
			c.draw_circle(nctr, nrad + 8.0, Color(1.0, 0.88, 0.38, 0.30 + 0.14 * sp_pulse))
		elif is_hov:
			c.draw_circle(nctr, nrad + 6.0, Color(b_col_n.r, b_col_n.g, b_col_n.b, 0.28))
		elif is_learned:
			c.draw_circle(nctr, nrad + 4.5, Color(1.0, 0.84, 0.34, 0.18))

		if skill_tree_flash_idx == ni and skill_tree_flash_t > 0.0:
			var fp: float = 1.0 - (skill_tree_flash_t / 0.72)
			c.draw_arc(nctr, nrad + fp * 44.0, 0.0, TAU, 32, Color(1.0, 0.90, 0.48, (1.0 - fp) * 0.95), 4.0)

		# 원형 메달 소켓 배경
		c.draw_circle(nctr, nrad, Color(0.035, 0.030, 0.055, 0.98))
		var icon_tex: Texture2D = skill_icons.get(sid, null) as Texture2D
		if icon_tex != null:
			var ir_s: float = nrad * 1.38
			var ic_tint: Color = Color.WHITE if (is_learned or can_up or is_sel or is_hov) else Color(0.56, 0.54, 0.64, 0.88)
			c.draw_texture_rect(icon_tex, Rect2(nctr - Vector2(ir_s * 0.5, ir_s * 0.5), Vector2(ir_s, ir_s)), false, ic_tint)
		else:
			# 키스톤 전용 상징 문장 (번개 / 태양 / 초신성!)
			var ks_sym: String = "" if sid == "ks_stormweaver" else ("" if sid == "ks_solar_bastion" else "")
			c.draw_circle(nctr, nrad * 0.74, Color(b_col_n.r * 0.28, b_col_n.g * 0.24, b_col_n.b * 0.32, 0.95))
			c.draw_string_outline(tfont, nctr + Vector2(-18.0, 9.0), ks_sym, HORIZONTAL_ALIGNMENT_CENTER, 36.0, 22, 4, Color(0.02, 0.01, 0.03, 0.96))
			c.draw_string(tfont, nctr + Vector2(-18.0, 9.0), ks_sym, HORIZONTAL_ALIGNMENT_CENTER, 36.0, 22, Color(1.0, 0.96, 0.80) if (is_learned or can_up) else Color(0.70, 0.68, 0.78))

		var f_col: Color = Color(1.0, 0.90, 0.42, 0.98) if is_maxed else (
			Color(1.0, 0.94, 0.56, 0.98) if is_sel else (
				Color(0.94, 0.78, 0.36, 0.96) if is_learned else (
					Color(b_col_n.r, b_col_n.g, b_col_n.b, 0.88) if (can_up or is_hov) else Color(0.42, 0.40, 0.48, 0.85)
				)
			)
		)
		c.draw_arc(nctr, nrad, 0.0, TAU, 32, f_col, 3.0 if (is_sel or is_ks or is_maxed) else 2.0)
		c.draw_arc(nctr, nrad - 3.5, 0.0, TAU, 28, Color(1.0, 0.96, 0.80, 0.30 if is_learned else 0.14), 1.0)
		if is_ks or is_maxed:
			for ka: float in [0.0, PI * 0.5, PI, PI * 1.5]:
				c.draw_circle(nctr + Vector2(cos(ka), sin(ka)) * nrad, 3.2, Color(1.0, 0.92, 0.52, 0.98))

		# 등급 배지 (우상단)
		if is_learned:
			var lv_c: Vector2 = nctr + Vector2(nrad * 0.72, -nrad * 0.72)
			c.draw_circle(lv_c, 10.5, Color(0.24, 0.15, 0.04, 0.98) if is_maxed else Color(0.08, 0.18, 0.12, 0.98))
			c.draw_arc(lv_c, 10.5, 0.0, TAU, 16, Color(1.0, 0.88, 0.40, 0.98) if is_maxed else Color(0.56, 0.92, 0.66, 0.95), 1.4)
			c.draw_string(font, lv_c + Vector2(-10.0, 3.5), "" if is_maxed else str(sk_lv), HORIZONTAL_ALIGNMENT_CENTER, 20.0, 9, Color(1.0, 0.95, 0.62) if is_maxed else Color(0.76, 0.98, 0.82))
		elif can_up:
			var sp_dot_c: Vector2 = nctr + Vector2(nrad * 0.74, -nrad * 0.74)
			c.draw_circle(sp_dot_c, 4.5 + sp_pulse * 1.3, Color(1.0, 0.84, 0.32, 0.45))
			c.draw_circle(sp_dot_c, 3.2, Color(1.0, 0.92, 0.50, 0.98))

		# 노드 하단 깔끔한 이름 표기
		var nm_col: Color = Color(1.0, 0.95, 0.70) if (is_sel or is_maxed or is_ks) else (Color(0.92, 0.90, 0.86) if (is_learned or can_up) else Color(0.64, 0.64, 0.70))
		var nm_y: float = nctr.y + nrad + (19.0 if is_ks else 15.0)
		c.draw_string_outline(font, Vector2(nctr.x - 74.0, nm_y), str(sk["name"]), HORIZONTAL_ALIGNMENT_CENTER, 148.0, 11 if not is_ks else 12, 3, Color(0.01, 0.01, 0.02, 0.95))
		c.draw_string(font, Vector2(nctr.x - 74.0, nm_y), str(sk["name"]), HORIZONTAL_ALIGNMENT_CENTER, 148.0, 11 if not is_ks else 12, nm_col)

	# 5) 우측 상세 인스펙터 패널 (x: 758..1172)
	var insp_r: Rect2 = Rect2(758.0, 134.0, 414.0, 520.0)
	var sel_sk: Dictionary = sk_defs[clampi(skill_tree_sel_idx, 0, sk_defs.size() - 1)]
	var sel_sid: String = str(sel_sk["id"])
	var sel_bcol: Color = sel_sk["col"] as Color
	var sel_lv: int = GameState.get_khazan_skill_level(sel_sid)
	var sel_maxed: bool = sel_lv >= 3
	var sel_can_up: bool = (not sel_maxed) and (GameState.sp >= int(sel_sk.get("cost", 1)))

	c.draw_rect(insp_r, Color(0.036, 0.032, 0.054, 0.96))
	c.draw_rect(Rect2(insp_r.position.x, insp_r.position.y, insp_r.size.x, 178.0), Color(sel_bcol.r * 0.14, sel_bcol.g * 0.12, sel_bcol.b * 0.16, 0.50))
	c.draw_rect(insp_r, Color(0.78, 0.62, 0.28, 0.82), false, 1.8)
	c.draw_rect(Rect2(insp_r.position + Vector2(4.0, 4.0), insp_r.size - Vector2(8.0, 8.0)), Color(sel_bcol.r, sel_bcol.g, sel_bcol.b, 0.28), false, 1.0)

	# 좌측 84×84 스킬 엠블럼 + 우측 286×120 실시간 라이브 무술 시연 아레나 (갓 오브 워 · 오공 스타일 스킬 프리뷰!)
	var big_c: Vector2 = Vector2(818.0, 208.0)
	c.draw_circle(big_c, 50.0, Color(sel_bcol.r, sel_bcol.g, sel_bcol.b, 0.14 + 0.06 * sp_pulse))
	c.draw_arc(big_c, 48.0, anim_clock * 0.7, anim_clock * 0.7 + PI * 1.35, 28, Color(0.92, 0.74, 0.34, 0.58), 1.5)
	var big_r: Rect2 = Rect2(big_c.x - 40.0, big_c.y - 40.0, 80.0, 80.0)
	c.draw_rect(big_r, Color(0.025, 0.02, 0.04, 0.98))
	var big_tex: Texture2D = skill_icons.get(sel_sid, null) as Texture2D
	if big_tex != null:
		c.draw_texture_rect(big_tex, Rect2(big_r.position + Vector2(4.0, 4.0), big_r.size - Vector2(8.0, 8.0)), false)
	else:
		var ks_sym_b: String = "" if sel_sid == "ks_stormweaver" else ("" if sel_sid == "ks_solar_bastion" else "")
		c.draw_circle(big_c, 32.0, Color(sel_bcol.r * 0.28, sel_bcol.g * 0.24, sel_bcol.b * 0.34, 0.96))
		c.draw_string(tfont, big_c + Vector2(-24.0, 12.0), ks_sym_b, HORIZONTAL_ALIGNMENT_CENTER, 48.0, 30, Color(1.0, 0.96, 0.80))
	c.draw_rect(big_r, Color(1.0, 0.88, 0.42, 0.98) if sel_maxed else sel_bcol, false, 2.4)

	# 실시간 라이브 무술 시연 미니 아레나
	var prev_r: Rect2 = Rect2(870.0, 148.0, 286.0, 120.0)
	c.draw_rect(prev_r, Color(0.024, 0.022, 0.042, 0.96))
	c.draw_rect(prev_r, Color(sel_bcol.r, sel_bcol.g, sel_bcol.b, 0.62), false, 1.4)
	# 바닥 원근 룬 아레나 원판
	var ar_ctr: Vector2 = Vector2(prev_r.get_center().x, prev_r.end.y - 26.0)
	c.draw_set_transform(ar_ctr, 0.0, Vector2(1.0, 0.34))
	c.draw_circle(Vector2.ZERO, 96.0, Color(sel_bcol.r * 0.16, sel_bcol.g * 0.14, sel_bcol.b * 0.20, 0.55))
	c.draw_arc(Vector2.ZERO, 88.0, 0.0, TAU, 36, Color(sel_bcol.r, sel_bcol.g, sel_bcol.b, 0.45), 2.0)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	c.draw_string(font, Vector2(prev_r.position.x + 8.0, prev_r.position.y + 15.0), "실전 모션 미리보기", HORIZONTAL_ALIGNMENT_LEFT, 130.0, 10, Color(1.0, 0.72, 0.36, 0.92))

	# 1.8초 루프 영웅 액션 시연 안무 (9종 스킬별 전용 모션!)
	var lp: float = fmod(anim_clock, 1.8) / 1.8
	var h_base: Vector2 = Vector2(prev_r.position.x + 84.0, prev_r.end.y - 42.0)
	var d_base: Vector2 = Vector2(prev_r.end.x - 74.0, prev_r.end.y - 42.0)
	var h_pos: Vector2 = h_base
	var d_hit: float = 0.0
	if sel_sid == "swift_pursuit":
		var dash_p: float = clampf((lp - 0.15) / 0.25, 0.0, 1.0)
		h_pos = h_base.lerp(d_base - Vector2(36.0, 0.0), dash_p if lp < 0.75 else (1.0 - clampf((lp - 0.75) / 0.25, 0.0, 1.0)))
		if lp >= 0.18 and lp <= 0.46:
			c.draw_line(h_base, h_pos, Color(0.42, 0.88, 1.0, 0.65), 8.0)
		if lp >= 0.36 and lp <= 0.62:
			d_hit = 1.0 - (lp - 0.36) / 0.26
			c.draw_arc(d_base, 36.0, -0.9, 1.1, 16, Color(0.45, 0.94, 1.0, 0.92 * d_hit), 5.0)
	elif sel_sid == "guard_brink" or sel_sid == "guard_reflect" or sel_sid == "guard_poise":
		var atk_in: float = clampf(lp / 0.38, 0.0, 1.0)
		if lp < 0.42:
			var proj_p: Vector2 = d_base.lerp(h_base + Vector2(22.0, 0.0), atk_in)
			c.draw_circle(proj_p, 6.0, Color(1.0, 0.28, 0.24, 0.92))
		else:
			var pf: float = 1.0 - clampf((lp - 0.42) / 0.45, 0.0, 1.0)
			c.draw_arc(h_base + Vector2(12.0, 0.0), 34.0 + (1.0 - pf) * 24.0, -1.2, 1.2, 20, Color(1.0, 0.88, 0.34, 0.95 * pf), 4.2)
			if sel_sid == "guard_reflect" and lp >= 0.50 and lp <= 0.80:
				h_pos = h_base.lerp(d_base - Vector2(34.0, 0.0), clampf((lp - 0.50) / 0.14, 0.0, 1.0))
				d_hit = 1.0 - (lp - 0.50) / 0.30
				c.draw_circle(d_base, 32.0 * (1.2 - d_hit * 0.4), Color(1.0, 0.88, 0.38, 0.42 * d_hit))
	elif sel_sid == "spirit_double" or sel_sid == "spirit_phantom":
		var sw_a: float = clampf((lp - 0.20) / 0.55, 0.0, 1.0)
		h_pos = h_base + Vector2(sin(lp * PI) * 26.0, 0.0)
		if lp >= 0.20 and lp <= 0.82:
			var w_x: float = lerpf(h_pos.x + 18.0, d_base.x + 16.0, sw_a)
			var w_col_p: Color = Color(1.0, 0.52, 0.18, 0.92) if sel_sid == "spirit_phantom" else Color(1.0, 0.74, 0.26, 0.92)
			c.draw_arc(Vector2(w_x, h_pos.y), 28.0, -1.1, 1.1, 18, w_col_p, 5.5)
			if sel_sid == "spirit_double":
				c.draw_arc(Vector2(w_x - 22.0, h_pos.y), 26.0, -1.1, 1.1, 18, Color(1.0, 0.94, 0.54, 0.85), 3.6)
			if absf(w_x - d_base.x) < 32.0:
				d_hit = 0.85
		if sel_sid == "spirit_phantom":
			for oi_p: int in range(7):
				var oa_p: float = anim_clock * 2.6 + float(oi_p) * (TAU / 7.0)
				c.draw_circle(h_pos + Vector2(cos(oa_p) * 28.0, sin(oa_p) * 14.0), 3.0, Color(1.0, 0.82, 0.34, 0.90))
	elif sel_sid == "ks_stormweaver":
		# PoE 2 이미지 1번 스타일: 회전 공격 + 사방 보랏빛 연쇄 전격!
		h_pos = h_base + Vector2(sin(lp * PI) * 22.0, 0.0)
		if lp >= 0.22 and lp <= 0.78:
			d_hit = sin(((lp - 0.22) / 0.56) * PI)
			var pts_k: PackedVector2Array = PackedVector2Array()
			for ki: int in range(7):
				var kf: float = float(ki) / 6.0
				var kp: Vector2 = h_pos.lerp(d_base, kf) + Vector2(0.0, sin(anim_clock * 32.0 + float(ki) * 2.3) * (12.0 if ki > 0 and ki < 6 else 0.0))
				pts_k.append(kp)
			c.draw_polyline(pts_k, Color(0.68, 0.38, 1.0, 0.92 * d_hit), 4.2)
			c.draw_polyline(pts_k, Color(0.95, 0.90, 1.0, 0.96 * d_hit), 1.8)
			c.draw_arc(d_base, 26.0, 0.0, TAU, 18, Color(0.72, 0.44, 1.0, 0.72 * d_hit), 2.2)
	elif sel_sid == "ks_solar_bastion":
		# PoE 2 이미지 7번 스타일: 패링 반격 + 6발 황금 태양 화염구 방사!
		if lp >= 0.25 and lp <= 0.85:
			var sp_p: float = (lp - 0.25) / 0.60
			d_hit = sin(sp_p * PI)
			for oi_s: int in range(6):
				var oa_s: float = float(oi_s) * (TAU / 6.0) + sp_p * 1.4
				var op_s: Vector2 = h_pos + Vector2(cos(oa_s), sin(oa_s) * 0.65) * (16.0 + sp_p * 74.0)
				c.draw_circle(op_s, 8.0, Color(1.0, 0.58, 0.14, 0.48 * d_hit))
				c.draw_circle(op_s, 4.4, Color(1.0, 0.95, 0.66, 0.96 * d_hit))
	elif sel_sid == "ks_ashen_nova":
		# PoE 2 이미지 5번 스타일: 처치 시 화염 시체 대폭발!
		h_pos = h_base.lerp(d_base - Vector2(36.0, 0.0), sin(clampf(lp / 0.45, 0.0, 1.0) * PI))
		if lp >= 0.35 and lp <= 0.90:
			var np_k: float = (lp - 0.35) / 0.55
			d_hit = 1.0 - np_k
			c.draw_circle(d_base, 14.0 + np_k * 52.0, Color(1.0, 0.36, 0.10, 0.36 * d_hit))
			c.draw_arc(d_base, 16.0 + np_k * 54.0, 0.0, TAU, 24, Color(1.0, 0.80, 0.28, 0.92 * d_hit), 3.6)
	else:
		# swift_combo / swift_blood / spirit_brutal
		var lunge: float = sin(clampf((lp - 0.22) / 0.44, 0.0, 1.0) * PI)
		h_pos = h_base.lerp(d_base - Vector2(36.0, 0.0), lunge)
		if lp >= 0.34 and lp <= 0.68:
			d_hit = 1.0 - (lp - 0.34) / 0.34
			c.draw_arc(d_base, 34.0 + (1.0 - d_hit) * 18.0, -1.3, 1.3, 20, Color(sel_bcol.r, sel_bcol.g, sel_bcol.b, 0.95 * d_hit), 5.2)
			if sel_sid == "swift_blood" or sel_sid == "spirit_brutal":
				c.draw_line(d_base + Vector2(-24.0, -24.0), d_base + Vector2(24.0, 24.0), Color(1.0, 0.26, 0.24, 0.95 * d_hit), 3.6)
				c.draw_line(d_base + Vector2(24.0, -24.0), d_base + Vector2(-24.0, 24.0), Color(1.0, 0.90, 0.46, 0.95 * d_hit), 2.8)

	# 적 허수아비 스프라이트(해골 병사) & 피격 플래시
	var d_off: Vector2 = Vector2(d_hit * 8.0, -d_hit * 4.0)
	var d_tint: Color = Color(1.0, 0.55, 0.42, 0.96) if d_hit > 0.1 else Color(0.82, 0.78, 0.92, 0.88)
	var d_tex_p: Texture2D = npc_textures.get("skeleton", null) as Texture2D
	if d_tex_p != null:
		c.draw_texture_rect(d_tex_p, Rect2(d_base + d_off - Vector2(22.0, 26.0), Vector2(44.0, 44.0)), false, d_tint)
	else:
		c.draw_circle(d_base + d_off + Vector2(0.0, -18.0), 10.0, d_tint)
		c.draw_rect(Rect2(d_base + d_off + Vector2(-10.0, -7.0), Vector2(20.0, 26.0)), d_tint)
	if d_hit > 0.15:
		c.draw_string(font, d_base + Vector2(-22.0, -34.0 - (1.0 - d_hit) * 14.0), "CRIT!", HORIZONTAL_ALIGNMENT_CENTER, 44.0, 11, Color(1.0, 0.90, 0.36, d_hit))
	# 영웅 스프라이트 렌더링
	var h_tex_p: Texture2D = hero_textures.get(hid_sk, null) as Texture2D
	if h_tex_p != null:
		c.draw_texture_rect(h_tex_p, Rect2(h_pos - Vector2(24.0, 28.0), Vector2(48.0, 48.0)), false)
	else:
		c.draw_circle(h_pos, 14.0, h_col)

	# 계통 배지 & 스킬 이름 & 숙련도 배지
	var tier_lbl: String = "KEYSTONE  ·  핵심 초월 성좌" if bool(sel_sk.get("keystone", false)) else ("%s 계통  ·  TIER %s" % [str(sel_sk["branch"]), roman_tags[skill_tree_sel_idx % 3]])
	c.draw_string(font, Vector2(insp_r.position.x + 16.0, 294.0), tier_lbl, HORIZONTAL_ALIGNMENT_CENTER, insp_r.size.x - 32.0, 12, sel_bcol)
	c.draw_string(tfont, Vector2(insp_r.position.x + 16.0, 320.0), str(sel_sk["name"]), HORIZONTAL_ALIGNMENT_CENTER, insp_r.size.x - 32.0, 20, Color(1.0, 0.94, 0.72))

	var st_pill: Rect2 = Rect2(insp_r.get_center().x - 102.0, 334.0, 204.0, 24.0)
	var st_bg: Color = Color(0.20, 0.14, 0.05, 0.95) if sel_maxed else (Color(0.10, 0.22, 0.14, 0.92) if sel_lv > 0 else (Color(0.18, 0.11, 0.06, 0.94) if sel_can_up else Color(0.10, 0.09, 0.14, 0.92)))
	var st_bd: Color = Color(1.0, 0.86, 0.38, 0.96) if sel_maxed else (Color(0.52, 0.92, 0.62, 0.90) if sel_lv > 0 else (Color(1.0, 0.82, 0.34, 0.92) if sel_can_up else Color(0.45, 0.44, 0.52, 0.75)))
	var st_txt: String = "Lv.3 극의 완성 (위력 180%)" if sel_maxed else ("Lv.%d / 3  ·  심화 강화 가능" % sel_lv if sel_lv > 0 else ("습득 가능 (SP 1)" if sel_can_up else "SP 부족 (레벨업 획득)"))
	c.draw_rect(st_pill, st_bg)
	c.draw_rect(st_pill, st_bd, false, 1.2)
	c.draw_string(font, Vector2(st_pill.position.x, st_pill.position.y + 16.5), st_txt, HORIZONTAL_ALIGNMENT_CENTER, st_pill.size.x, 11, st_bd)

	c.draw_line(Vector2(insp_r.position.x + 28.0, 370.0), Vector2(insp_r.position.x + insp_r.size.x - 28.0, 370.0), Color(0.76, 0.60, 0.30, 0.42), 1.0)

	# 스킬 상세 효과 본문 + Lv.2/Lv.3 강화 보너스 안내
	c.draw_string(font, Vector2(insp_r.position.x + 28.0, 390.0), "무술 효과  (Lv.2~3 강화 시 영구 스탯 + 위력 상승)", HORIZONTAL_ALIGNMENT_LEFT, 360.0, 11, Color(0.84, 0.72, 0.44))
	var desc_lines: Array[String] = _wrap_ko_lines(str(sel_sk["desc"]), 26)
	for dl_i: int in range(mini(desc_lines.size(), 3)):
		c.draw_string(font, Vector2(insp_r.position.x + 28.0, 412.0 + float(dl_i) * 21.0), desc_lines[dl_i], HORIZONTAL_ALIGNMENT_LEFT, insp_r.size.x - 56.0, 14, Color(0.96, 0.94, 0.88))

	# 전투 활용 팁 박스
	var tip_r: Rect2 = Rect2(insp_r.position.x + 24.0, 476.0, insp_r.size.x - 48.0, 50.0)
	c.draw_rect(tip_r, Color(0.06, 0.052, 0.086, 0.90))
	c.draw_rect(tip_r, Color(h_col.r, h_col.g, h_col.b, 0.34), false, 1.0)
	var tip_lines: Array[String] = _wrap_ko_lines(_get_skill_usage_hint(sel_sid), 28)
	for tl_i: int in range(mini(tip_lines.size(), 2)):
		c.draw_string(font, Vector2(tip_r.position.x + 12.0, tip_r.position.y + 19.0 + float(tl_i) * 18.0), tip_lines[tl_i], HORIZONTAL_ALIGNMENT_LEFT, tip_r.size.x - 24.0, 11, Color(0.80, 0.82, 0.88))

	# 하단 메인 무술 습득 / 심화 강화 버튼 (Lv.1 -> Lv.2 -> Lv.3)
	var learn_r: Rect2 = Rect2(786.0, 540.0, 358.0, 46.0)
	if sel_maxed:
		c.draw_rect(learn_r, Color(0.14, 0.11, 0.05, 0.94))
		c.draw_rect(learn_r, Color(1.0, 0.86, 0.38, 0.82), false, 1.6)
		c.draw_string(font, Vector2(learn_r.position.x, learn_r.position.y + 28.5), "최고 극의 도달 (Lv.3 MAX)", HORIZONTAL_ALIGNMENT_CENTER, learn_r.size.x, 14, Color(1.0, 0.94, 0.62))
	elif sel_can_up:
		var lb_bg: Color = Color(0.32, 0.17, 0.07, 0.98) if skill_tree_learn_hovered else Color(0.22, 0.12, 0.06, 0.96)
		var lb_txt: String = "무술 습득 Lv.1  (SP 1)  [Enter]" if sel_lv == 0 else "심화 강화 Lv.%d → Lv.%d  (SP 1)  [Enter]" % [sel_lv, sel_lv + 1]
		c.draw_rect(learn_r, lb_bg)
		c.draw_rect(learn_r, Color(1.0, 0.90, 0.48, 0.98) if skill_tree_learn_hovered else Color(0.92, 0.72, 0.30, 0.94), false, 2.2)
		c.draw_string(tfont, Vector2(learn_r.position.x, learn_r.position.y + 29.0), lb_txt, HORIZONTAL_ALIGNMENT_CENTER, learn_r.size.x, 15, Color(1.0, 0.96, 0.78))
	else:
		c.draw_rect(learn_r, Color(0.07, 0.065, 0.10, 0.88))
		c.draw_rect(learn_r, Color(0.36, 0.34, 0.42, 0.65), false, 1.4)
		c.draw_string(font, Vector2(learn_r.position.x, learn_r.position.y + 28.5), "SP 부족  (적 토벌·레벨업 시 SP 획득)", HORIZONTAL_ALIGNMENT_CENTER, learn_r.size.x, 13, Color(0.58, 0.58, 0.65))

	# 하단 2번 버튼: 남는 SP 무한 투자 — 잿빛 초월 단련 (공+6 · 체+22 · 방+1 · 치명+1.5%)
	var trans_r: Rect2 = Rect2(786.0, 594.0, 358.0, 36.0)
	var can_trans: bool = GameState.sp >= 1
	var tr_bg: Color = (Color(0.20, 0.10, 0.16, 0.96) if skill_tree_trans_hovered else Color(0.12, 0.07, 0.12, 0.94)) if can_trans else Color(0.055, 0.052, 0.08, 0.84)
	var tr_bd: Color = (Color(1.0, 0.84, 0.42, 0.96) if skill_tree_trans_hovered else Color(0.80, 0.58, 0.32, 0.86)) if can_trans else Color(0.30, 0.28, 0.36, 0.58)
	c.draw_rect(trans_r, tr_bg)
	c.draw_rect(trans_r, tr_bd, false, 1.4)
	c.draw_string(font, Vector2(trans_r.position.x, trans_r.position.y + 23.0), "초월 단련 +%d (SP 1 → 공+6 · 체+22 · 방+1 · 치명+1.5%%)" % m_rank, HORIZONTAL_ALIGNMENT_CENTER, trans_r.size.x, 11, Color(1.0, 0.92, 0.66) if can_trans else Color(0.52, 0.52, 0.58))

	c.draw_string(font, Vector2(insp_r.position.x, 646.0), "클릭 선택 · 더블클릭 / [Enter] / [1~9] 습득·강화 · 남는 SP는 초월 단련", HORIZONTAL_ALIGNMENT_CENTER, insp_r.size.x, 10, Color(0.58, 0.58, 0.66))

# ==============================================================================
# 리니지 클래식 스타일 [I] 11슬롯 캐릭터·장비 장착창 (Paper-Doll + 가방 + 강화)
# ==============================================================================
func _open_equip_menu() -> void:
	var was_open: bool = (active_menu == "equip")
	active_menu = "equip"
	if menu_panel != null:
		menu_panel.visible = false
	if ritual_panel != null:
		ritual_panel.visible = false
	if skill_tree_canvas != null:
		skill_tree_canvas.visible = false
	if pause_canvas != null:
		pause_canvas.visible = false
	if stage_clear_canvas != null:
		stage_clear_canvas.visible = false
	if settings_ui != null:
		settings_ui.call("close_panel")
	if steam_modal_ui != null:
		steam_modal_ui.call("close_modal")
	if mode == Mode.TITLE:
		ui_layer.visible = false
		if title_ui != null:
			title_ui.visible = title_menu_unlocked and title_boot_done
		_refresh_title_buttons()
	if not was_open:
		_play_sfx("paper_open")
		if mode == Mode.TAVERN and tavern_tut_step == 2:
			tavern_tut_step = 3
			GameState.add_gold(100)
			GameState.add_gear_drop_from_relic("교관의 수련 반지", "희귀", 5.0, 20.0, 2.0, 0.04)
			_play_sfx("forge_done")
			equip_flash_msg = "입문 수련 완료 보상! +100G & [교관의 수련 반지] 가방 입고!"
			equip_flash_col = Color(0.48, 1.0, 0.70)
			equip_flash_t = 3.6
		equip_hover_slot = ""
		equip_hover_bag = -1
		equip_btn_hover = ""
		if equip_sel_kind == "bag" and (equip_sel_bag < 0 or equip_sel_bag >= GameState.inventory_items.size()):
			equip_sel_kind = "slot"
			equip_sel_slot = "weapon"
			equip_sel_bag = -1
	if equip_canvas != null:
		equip_canvas.visible = true
		equip_canvas.queue_redraw()

func _get_equip_slot_rect(slot_key: String) -> Rect2:
	var sz: float = 70.0
	match slot_key:
		"helm":
			return Rect2(576.0, 120.0, sz, sz)
		"amulet":
			return Rect2(482.0, 148.0, sz, sz)
		"belt":
			return Rect2(400.0, 234.0, sz, sz)
		"armor":
			return Rect2(492.0, 234.0, sz, sz)
		"cloak":
			return Rect2(584.0, 234.0, sz, sz)
		"ring1":
			return Rect2(392.0, 322.0, sz, sz)
		"gloves":
			return Rect2(488.0, 366.0, sz, sz)
		"ring2":
			return Rect2(576.0, 322.0, sz, sz)
		"shield":
			return Rect2(658.0, 354.0, sz, sz)
		"weapon":
			return Rect2(392.0, 418.0, sz, sz)
		"boots":
			return Rect2(646.0, 566.0, sz, sz)
	return Rect2(492.0, 234.0, sz, sz)

func _get_bag_cell_rect(idx: int) -> Rect2:
	var col_i: int = idx % 4
	var row_i: int = idx / 4
	var sz: float = 56.0
	var gap_x: float = 24.0
	var gap_y: float = 7.0
	var x0: float = 829.0
	var y0: float = 136.0
	return Rect2(x0 + float(col_i) * (sz + gap_x), y0 + float(row_i) * (sz + gap_y), sz, sz)

func _get_gear_rarity_color(rarity: String) -> Color:
	match rarity:
		"고유":
			return Color(0.96, 0.52, 0.18)
		"전설":
			return Color(1.0, 0.78, 0.24)
		"영웅":
			return Color(0.76, 0.46, 1.0)
		"희귀":
			return Color(0.36, 0.76, 1.0)
		_:
			return Color(0.72, 0.74, 0.80)

func _get_equip_slot_icon_key(slot_key: String) -> String:
	match slot_key:
		"ring1", "ring2", "ring":
			return "eq_ring"
		_:
			return "eq_" + slot_key

func _do_equip_selected_bag() -> void:
	if equip_sel_bag < 0 or equip_sel_bag >= GameState.inventory_items.size():
		return
	var res: Dictionary = GameState.equip_inventory_item(equip_sel_bag)
	var ok: bool = bool(res.get("ok", false))
	equip_flash_msg = str(res.get("msg", ""))
	equip_flash_t = 2.4
	if ok:
		_play_sfx("parry")
		equip_flash_col = Color(1.0, 0.88, 0.36)
		equip_sel_kind = "slot"
		equip_sel_slot = str(res.get("slot", "weapon"))
		equip_sel_bag = -1
		_spawn_star_flare(player_pos, Color(1.0, 0.85, 0.36), 34.0, 0.26)
	else:
		_play_sfx("shop_deny")
		equip_flash_col = Color(1.0, 0.40, 0.36)
	if equip_canvas != null:
		equip_canvas.queue_redraw()

func _do_unequip_selected_slot() -> void:
	if equip_sel_slot == "":
		return
	var res: Dictionary = GameState.unequip_slot(equip_sel_slot)
	var ok: bool = bool(res.get("ok", false))
	equip_flash_msg = str(res.get("msg", ""))
	equip_flash_t = 2.2
	if ok:
		_play_sfx("ui_hover")
		equip_flash_col = Color(0.68, 0.86, 1.0)
	else:
		_play_sfx("shop_deny")
		equip_flash_col = Color(1.0, 0.40, 0.36)
	if equip_canvas != null:
		equip_canvas.queue_redraw()

func _do_enchant_selected_slot() -> void:
	if equip_sel_slot == "":
		return
	var res: Dictionary = GameState.enchant_equipped_slot(equip_sel_slot)
	var ok: bool = bool(res.get("ok", false))
	var succ: bool = bool(res.get("success", false))
	equip_flash_msg = str(res.get("msg", ""))
	equip_flash_t = 2.6
	if ok and succ:
		_play_sfx("forge_done")
		equip_flash_col = Color(1.0, 0.90, 0.34)
		_spawn_light_pillar(player_pos, 64.0, Color(1.0, 0.86, 0.32), 0.42)
	elif ok:
		_play_sfx("forge_hit")
		equip_flash_col = Color(0.95, 0.62, 0.34)
	else:
		_play_sfx("shop_deny")
		equip_flash_col = Color(1.0, 0.40, 0.36)
	if equip_canvas != null:
		equip_canvas.queue_redraw()

func _on_equip_gui_input(ev: InputEvent) -> void:
	if active_menu != "equip":
		return
	var codex_r: Rect2 = Rect2(936.0, 50.0, 120.0, 32.0)
	var close_r: Rect2 = Rect2(1066.0, 50.0, 122.0, 32.0)
	var btn_equip_r: Rect2 = Rect2(780.0, 606.0, 394.0, 42.0)
	var btn_enchant_r: Rect2 = Rect2(780.0, 606.0, 224.0, 42.0)
	var btn_unequip_r: Rect2 = Rect2(1014.0, 606.0, 160.0, 42.0)

	if ev is InputEventMouseMotion:
		var mp: Vector2 = (ev as InputEventMouseMotion).position
		equip_hover_slot = ""
		equip_hover_bag = -1
		equip_btn_hover = ""
		for sk_h: String in GameState.EQUIP_SLOT_ORDER:
			if _get_equip_slot_rect(sk_h).has_point(mp):
				equip_hover_slot = sk_h
				break
		if equip_hover_slot == "":
			for bi: int in range(16):
				if _get_bag_cell_rect(bi).has_point(mp):
					equip_hover_bag = bi
					break
		if codex_r.has_point(mp):
			equip_btn_hover = "codex"
		elif close_r.has_point(mp):
			equip_btn_hover = "close"
		elif equip_sel_kind == "bag" and equip_sel_bag >= 0 and equip_sel_bag < GameState.inventory_items.size():
			if btn_equip_r.has_point(mp):
				equip_btn_hover = "equip"
		elif equip_sel_kind == "slot" and GameState.equipped_gear.has(equip_sel_slot):
			if btn_enchant_r.has_point(mp):
				equip_btn_hover = "enchant"
			elif btn_unequip_r.has_point(mp):
				equip_btn_hover = "unequip"
		var is_hand: bool = (equip_hover_slot != "" or (equip_hover_bag >= 0 and equip_hover_bag < GameState.inventory_items.size()) or equip_btn_hover != "")
		if equip_canvas != null:
			equip_canvas.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if is_hand else Control.CURSOR_ARROW
			equip_canvas.queue_redraw()
		return

	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if not mb.pressed:
			return
		var mp2: Vector2 = mb.position
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			for bi_r: int in range(GameState.inventory_items.size()):
				if _get_bag_cell_rect(bi_r).has_point(mp2):
					equip_sel_kind = "bag"
					equip_sel_bag = bi_r
					_do_equip_selected_bag()
					return
			for sk_r: String in GameState.EQUIP_SLOT_ORDER:
				if _get_equip_slot_rect(sk_r).has_point(mp2) and GameState.equipped_gear.has(sk_r):
					equip_sel_kind = "slot"
					equip_sel_slot = sk_r
					_do_unequip_selected_slot()
					return
			return
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if close_r.has_point(mp2):
			_close_active_menu()
			return
		if codex_r.has_point(mp2):
			_open_codex()
			return
		if equip_sel_kind == "bag" and equip_sel_bag >= 0 and equip_sel_bag < GameState.inventory_items.size() and btn_equip_r.has_point(mp2):
			_do_equip_selected_bag()
			return
		if equip_sel_kind == "slot" and GameState.equipped_gear.has(equip_sel_slot):
			if btn_enchant_r.has_point(mp2):
				_do_enchant_selected_slot()
				return
			if btn_unequip_r.has_point(mp2):
				_do_unequip_selected_slot()
				return
		# 장착 슬롯 클릭 / 더블클릭 해제
		for sk_c: String in GameState.EQUIP_SLOT_ORDER:
			if _get_equip_slot_rect(sk_c).has_point(mp2):
				var click_id: String = "slot:" + sk_c
				var is_dbl: bool = mb.double_click or (equip_last_click_id == click_id and (anim_clock - equip_last_click_t) < 0.36)
				equip_last_click_id = click_id
				equip_last_click_t = anim_clock
				equip_sel_kind = "slot"
				equip_sel_slot = sk_c
				equip_sel_bag = -1
				if is_dbl and GameState.equipped_gear.has(sk_c):
					_do_unequip_selected_slot()
				else:
					_play_sfx("ui_hover")
					if equip_canvas != null:
						equip_canvas.queue_redraw()
				return
		# 인벤토리 가방 슬롯 클릭 / 더블클릭 즉시 장착
		for bi_c: int in range(GameState.inventory_items.size()):
			if _get_bag_cell_rect(bi_c).has_point(mp2):
				var click_id2: String = "bag:" + str(bi_c)
				var is_dbl2: bool = mb.double_click or (equip_last_click_id == click_id2 and (anim_clock - equip_last_click_t) < 0.36)
				equip_last_click_id = click_id2
				equip_last_click_t = anim_clock
				equip_sel_kind = "bag"
				equip_sel_bag = bi_c
				if is_dbl2:
					_do_equip_selected_bag()
				else:
					_play_sfx("ui_hover")
					if equip_canvas != null:
						equip_canvas.queue_redraw()
				return

func _draw_equip_canvas() -> void:
	if equip_canvas == null or active_menu != "equip":
		return
	var c: Control = equip_canvas
	var font: Font = ui_font if ui_font != null else ThemeDB.fallback_font
	var tfont: Font = title_font if title_font != null else font
	var hd_eq: Dictionary = _get_hero_dict()
	var hid_eq: String = _get_hero_id()

	# 1) 풀스크린 딤
	c.draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.012, 0.010, 0.020, 0.85))

	# 2) 외곽 다크 판타지 앤틱 골드 메인 프레임
	var panel_r: Rect2 = Rect2(72.0, 36.0, 1136.0, 648.0)
	c.draw_rect(Rect2(panel_r.position + Vector2(0.0, 6.0), panel_r.size), Color(0.0, 0.0, 0.0, 0.74))
	c.draw_rect(panel_r, Color(0.045, 0.042, 0.062, 0.98))
	c.draw_rect(Rect2(panel_r.position.x, panel_r.position.y, panel_r.size.x, 62.0), Color(0.072, 0.058, 0.088, 0.96))
	c.draw_rect(panel_r, Color(0.86, 0.68, 0.32, 0.96), false, 2.4)
	c.draw_rect(Rect2(panel_r.position + Vector2(5.0, 5.0), panel_r.size - Vector2(10.0, 10.0)), Color(0.70, 0.54, 0.26, 0.36), false, 1.0)
	var corners_e: Array[Vector2] = [
		panel_r.position,
		Vector2(panel_r.position.x + panel_r.size.x, panel_r.position.y),
		Vector2(panel_r.position.x, panel_r.position.y + panel_r.size.y),
		panel_r.position + panel_r.size
	]
	for cn_e: Vector2 in corners_e:
		var dm_e: PackedVector2Array = PackedVector2Array([
			cn_e + Vector2(0.0, -6.5), cn_e + Vector2(6.5, 0.0),
			cn_e + Vector2(0.0, 6.5), cn_e + Vector2(-6.5, 0.0)
		])
		c.draw_colored_polygon(dm_e, Color(0.96, 0.80, 0.38, 0.98))

	# 3) 상단 헤더
	var port_r: Rect2 = Rect2(92.0, 46.0, 44.0, 44.0)
	c.draw_rect(port_r, Color(0.03, 0.025, 0.05, 0.98))
	if hero_portraits.has(hid_eq):
		c.draw_texture_rect(hero_portraits[hid_eq] as Texture2D, port_r, false)
	elif hero_textures.has(hid_eq):
		c.draw_texture_rect(hero_textures[hid_eq] as Texture2D, port_r, false)
	c.draw_rect(port_r, Color(0.92, 0.74, 0.34, 0.95), false, 1.8)

	c.draw_string(tfont, Vector2(148.0, 66.0), "%s  ·  캐릭터 장비창" % str(hd_eq["name"]), HORIZONTAL_ALIGNMENT_LEFT, 540.0, 20, Color(1.0, 0.92, 0.66))
	c.draw_string(font, Vector2(148.0, 84.0), "클릭 선택 · 더블클릭/우클릭 즉시 장착·해제 · 주문서로 +9까지 강화", HORIZONTAL_ALIGNMENT_LEFT, 590.0, 11, Color(0.74, 0.74, 0.82))

	# 보유 골드 배지
	var gold_r: Rect2 = Rect2(780.0, 50.0, 146.0, 32.0)
	c.draw_rect(gold_r, Color(0.11, 0.09, 0.05, 0.95))
	c.draw_rect(gold_r, Color(0.92, 0.74, 0.30, 0.85), false, 1.4)
	c.draw_string(font, Vector2(gold_r.position.x, gold_r.position.y + 21.0), "%d G" % GameState.gold, HORIZONTAL_ALIGNMENT_CENTER, gold_r.size.x, 14, Color(1.0, 0.90, 0.45))

	# 도감 / SP 축복 버튼
	var codex_r: Rect2 = Rect2(936.0, 50.0, 120.0, 32.0)
	c.draw_rect(codex_r, Color(0.14, 0.12, 0.22, 0.96) if equip_btn_hover == "codex" else Color(0.08, 0.075, 0.13, 0.92))
	c.draw_rect(codex_r, Color(0.55, 0.84, 1.0, 0.95) if equip_btn_hover == "codex" else Color(0.45, 0.56, 0.72, 0.78), false, 1.4)
	c.draw_string(font, Vector2(codex_r.position.x, codex_r.position.y + 21.0), "도감 / SP", HORIZONTAL_ALIGNMENT_CENTER, codex_r.size.x, 12, Color(0.86, 0.94, 1.0))

	# 닫기 버튼
	var close_r: Rect2 = Rect2(1066.0, 50.0, 122.0, 32.0)
	c.draw_rect(close_r, Color(0.20, 0.12, 0.14, 0.96) if equip_btn_hover == "close" else Color(0.08, 0.07, 0.11, 0.92))
	c.draw_rect(close_r, Color(0.95, 0.78, 0.38, 0.96) if equip_btn_hover == "close" else Color(0.58, 0.48, 0.30, 0.78), false, 1.4)
	c.draw_string(font, Vector2(close_r.position.x, close_r.position.y + 21.0), "✕ 닫기 [I]", HORIZONTAL_ALIGNMENT_CENTER, close_r.size.x, 12, Color(0.96, 0.92, 0.82))

	c.draw_line(Vector2(90.0, 98.0), Vector2(1190.0, 98.0), Color(0.80, 0.62, 0.28, 0.52), 1.4)

	# ==========================================================================
	# 4) 좌+중앙: 리니지 클래식 감성 스톤-슬레이트 캐릭터 장비 시트 (Paper-Doll)
	# ==========================================================================
	var sheet_r: Rect2 = Rect2(90.0, 108.0, 660.0, 558.0)
	c.draw_rect(sheet_r, Color(0.155, 0.158, 0.188, 0.96))
	# 석판 질감 대각선 하이라이트 & 음영 밴드 (리니지 클래식 창 질감 오마주!)
	c.draw_rect(Rect2(sheet_r.position.x, sheet_r.position.y, sheet_r.size.x, 260.0), Color(0.22, 0.225, 0.265, 0.22))
	c.draw_rect(Rect2(sheet_r.position.x + 286.0, sheet_r.position.y + 6.0, 368.0, 546.0), Color(0.11, 0.115, 0.145, 0.36))
	# 중앙 영웅 실루엣 워터마크 (리니지 배경 기사 그림자 감성!)
	if hero_portraits.has(hid_eq):
		var wm_r: Rect2 = Rect2(396.0, 146.0, 316.0, 480.0)
		c.draw_texture_rect(hero_portraits[hid_eq] as Texture2D, wm_r, false, Color(0.75, 0.78, 0.88, 0.14))
	elif hero_textures.has(hid_eq):
		var wm_r2: Rect2 = Rect2(416.0, 180.0, 276.0, 380.0)
		c.draw_texture_rect(hero_textures[hid_eq] as Texture2D, wm_r2, false, Color(0.75, 0.78, 0.88, 0.16))
	# 리니지 시트 황금·청동 베벨 테두리
	c.draw_rect(sheet_r, Color(0.86, 0.68, 0.34, 0.94), false, 2.2)
	c.draw_rect(Rect2(sheet_r.position + Vector2(3.0, 3.0), sheet_r.size - Vector2(6.0, 6.0)), Color(0.32, 0.34, 0.40, 0.62), false, 1.0)

	# 4-A) 시트 좌측 능력치 블록 (리니지 Level & Exp / HP / MP(불씨) / AC / 스탯 / Resistance)
	var lx: float = 108.0
	var box_x: float = 224.0
	var box_w: float = 142.0
	var xp_pct: float = clampf(float(GameState.xp) / maxf(1.0, float(GameState.xp_to_next)) * 100.0, 0.0, 99.99)

	# Level & Exp 헤더 바
	var lv_bar: Rect2 = Rect2(lx, 120.0, 258.0, 30.0)
	c.draw_rect(lv_bar, Color(0.08, 0.085, 0.115, 0.86))
	c.draw_rect(lv_bar, Color(0.42, 0.44, 0.52, 0.75), false, 1.2)
	c.draw_string(font, Vector2(lx + 8.0, 140.0), "Level & Exp.", HORIZONTAL_ALIGNMENT_LEFT, 110.0, 13, Color(0.96, 0.95, 0.90))
	c.draw_string(font, Vector2(lx + 114.0, 140.0), "%d" % GameState.level, HORIZONTAL_ALIGNMENT_LEFT, 48.0, 15, Color(1.0, 0.90, 0.42))
	c.draw_string(font, Vector2(lx + 162.0, 140.0), "%.2f%%" % xp_pct, HORIZONTAL_ALIGNMENT_RIGHT, 88.0, 13, Color(0.84, 0.92, 1.0))

	# Hit Points / Ember Cores / Armor Class (리니지 특유의 음각 슬레이트 박스!)
	var ac_val: int = 10 - int(roundf(GameState.def))
	var top_rows: Array[Dictionary] = [
		{"lbl": "Hit Points", "val": "%d / %d" % [int(roundf(GameState.hp)), int(roundf(GameState.max_hp))], "col": Color(1.0, 0.82, 0.86)},
		{"lbl": "Ember Cores", "val": "%d / 7 불씨" % int(floorf(spirit_gauge)), "col": Color(1.0, 0.76, 0.40)},
		{"lbl": "Armor Class", "val": "%d  (DEF %d)" % [ac_val, int(roundf(GameState.def))], "col": Color(0.82, 0.94, 1.0)}
	]
	for ti: int in range(top_rows.size()):
		var tr_y: float = 160.0 + float(ti) * 32.0
		var tr_d: Dictionary = top_rows[ti]
		c.draw_string(font, Vector2(lx + 2.0, tr_y + 19.0), str(tr_d["lbl"]), HORIZONTAL_ALIGNMENT_LEFT, 112.0, 13, Color(0.95, 0.95, 0.96))
		var vb_r: Rect2 = Rect2(box_x, tr_y, box_w, 26.0)
		c.draw_rect(vb_r, Color(0.095, 0.10, 0.132, 0.92))
		c.draw_rect(vb_r, Color(0.46, 0.48, 0.56, 0.76), false, 1.1)
		c.draw_string(font, Vector2(vb_r.position.x, tr_y + 19.0), str(tr_d["val"]), HORIZONTAL_ALIGNMENT_CENTER, vb_r.size.x, 13, tr_d["col"] as Color)

	c.draw_line(Vector2(lx, 264.0), Vector2(lx + 258.0, 264.0), Color(0.55, 0.56, 0.64, 0.42), 1.0)

	# 장착 장비 합산 통계 계산
	var eq_cnt: int = 0
	var eq_enc_sum: int = 0
	var eq_atk_sum: float = 0.0
	var eq_def_sum: float = 0.0
	var eq_hp_sum: float = 0.0
	for sk_s: String in GameState.EQUIP_SLOT_ORDER:
		if GameState.equipped_gear.has(sk_s) and GameState.equipped_gear[sk_s] is Dictionary:
			var it_s: Dictionary = GameState.equipped_gear[sk_s] as Dictionary
			eq_cnt += 1
			eq_enc_sum += int(it_s.get("enchant", 0))
			var eff_s: Dictionary = GameState.get_gear_effective_stats(it_s)
			eq_atk_sum += float(eff_s["atk"])
			eq_def_sum += float(eff_s["def"])
			eq_hp_sum += float(eff_s["hp"])

	# 핵심 6대 능력치 박스 (리니지 Str/Dex/Con/Int/Wis/Cha 느낌!)
	var stat_rows: Array[Dictionary] = [
		{"lbl": "공격력  ATK", "val": "%d" % int(roundf(GameState.atk)), "col": Color(1.0, 0.74, 0.54)},
		{"lbl": "방어력  DEF", "val": "%d" % int(roundf(GameState.def)), "col": Color(0.72, 0.88, 1.0)},
		{"lbl": "치명타  CRIT", "val": "%d%%" % int(roundf(GameState.crit * 100.0)), "col": Color(1.0, 0.90, 0.44)},
		{"lbl": "이동속도 SPD", "val": "%d" % int(roundf(GameState.spd)), "col": Color(0.66, 0.98, 0.78)},
		{"lbl": "장비 강화합", "val": "+%d" % eq_enc_sum, "col": Color(1.0, 0.82, 0.36)},
		{"lbl": "장착 부위", "val": "%d / 11" % eq_cnt, "col": Color(0.90, 0.90, 0.96)}
	]
	for si: int in range(stat_rows.size()):
		var sy: float = 274.0 + float(si) * 29.0
		var sd: Dictionary = stat_rows[si]
		c.draw_string(font, Vector2(lx + 4.0, sy + 18.0), str(sd["lbl"]), HORIZONTAL_ALIGNMENT_LEFT, 114.0, 13, Color(0.92, 0.92, 0.95))
		var sb_r: Rect2 = Rect2(box_x, sy, box_w, 24.0)
		c.draw_rect(sb_r, Color(0.095, 0.10, 0.132, 0.92))
		c.draw_rect(sb_r, Color(0.46, 0.48, 0.56, 0.72), false, 1.0)
		c.draw_string(font, Vector2(sb_r.position.x, sy + 17.0), str(sd["val"]), HORIZONTAL_ALIGNMENT_CENTER, sb_r.size.x, 13, sd["col"] as Color)

	c.draw_line(Vector2(lx, 456.0), Vector2(lx + 258.0, 456.0), Color(0.55, 0.56, 0.64, 0.42), 1.0)

	# Resistance 영역 (리니지 하단 좌측 Resistance 오마주!)
	c.draw_string(font, Vector2(lx + 2.0, 476.0), "Resistance (원소 내성)", HORIZONTAL_ALIGNMENT_LEFT, 240.0, 13, Color(0.98, 0.92, 0.72))
	var res_rows: Array[Dictionary] = [
		{"lbl": "- 화염 (Fire)", "v": GameState.get_resistance("heat"), "col": Color(1.0, 0.48, 0.24)},
		{"lbl": "- 빙결 (Cold)", "v": GameState.get_resistance("cold"), "col": Color(0.40, 0.84, 1.0)},
		{"lbl": "- 저주 (Curse)", "v": GameState.get_resistance("curse"), "col": Color(0.78, 0.52, 1.0)}
	]
	for ri_r: int in range(res_rows.size()):
		var ry: float = 486.0 + float(ri_r) * 26.0
		var rd: Dictionary = res_rows[ri_r]
		var rv: int = int(rd["v"])
		var rc: Color = rd["col"] as Color
		c.draw_string(font, Vector2(lx + 6.0, ry + 16.0), str(rd["lbl"]), HORIZONTAL_ALIGNMENT_LEFT, 118.0, 12, Color(0.88, 0.88, 0.94))
		var rb: Rect2 = Rect2(box_x, ry + 2.0, box_w, 20.0)
		c.draw_rect(rb, Color(0.085, 0.09, 0.12, 0.92))
		if rv > 0:
			c.draw_rect(Rect2(rb.position.x + 1.0, rb.position.y + 1.0, (rb.size.x - 2.0) * clampf(float(rv) / 100.0, 0.0, 1.0), rb.size.y - 2.0), Color(rc.r, rc.g, rc.b, 0.36))
		c.draw_rect(rb, Color(0.46, 0.48, 0.56, 0.70), false, 1.0)
		c.draw_string(font, Vector2(rb.position.x, ry + 16.0), "%d %%" % rv, HORIZONTAL_ALIGNMENT_CENTER, rb.size.x, 12, rc if rv > 0 else Color(0.70, 0.72, 0.78))

	# 하단 좌측 장비 합산 보너스 요약 박스
	var sum_r: Rect2 = Rect2(lx, 578.0, 258.0, 74.0)
	c.draw_rect(sum_r, Color(0.075, 0.078, 0.108, 0.92))
	c.draw_rect(sum_r, Color(0.72, 0.58, 0.30, 0.65), false, 1.2)
	c.draw_string(font, Vector2(sum_r.position.x + 10.0, sum_r.position.y + 20.0), "장착 장비 합산 보너스", HORIZONTAL_ALIGNMENT_LEFT, 238.0, 12, Color(1.0, 0.88, 0.46))
	c.draw_string(font, Vector2(sum_r.position.x + 10.0, sum_r.position.y + 42.0), "ATK +%d   ·   DEF +%d   ·   HP +%d" % [int(roundf(eq_atk_sum)), int(roundf(eq_def_sum)), int(roundf(eq_hp_sum))], HORIZONTAL_ALIGNMENT_LEFT, 238.0, 12, Color(0.90, 0.95, 1.0))
	c.draw_string(font, Vector2(sum_r.position.x + 10.0, sum_r.position.y + 62.0), "강화 주문서: +4 안전 · 실패 시 장비 보호", HORIZONTAL_ALIGNMENT_LEFT, 238.0, 10, Color(0.64, 0.72, 0.80))

	# 4-B) 중앙 11슬롯 리니지 Paper-Doll 해부학적 연결선 & 슬롯 렌더링
	var paper_links: Array[Array] = [
		["helm", "armor"], ["amulet", "armor"], ["belt", "armor"], ["armor", "cloak"],
		["armor", "gloves"], ["ring1", "weapon"], ["gloves", "weapon"], ["ring2", "shield"], ["gloves", "boots"]
	]
	for pl: Array in paper_links:
		var ra: Rect2 = _get_equip_slot_rect(str(pl[0]))
		var rb2: Rect2 = _get_equip_slot_rect(str(pl[1]))
		c.draw_line(ra.get_center(), rb2.get_center(), Color(0.62, 0.64, 0.72, 0.22), 1.5)

	var sel_pulse: float = 0.5 + 0.5 * sin(anim_clock * 5.2)
	for sk: String in GameState.EQUIP_SLOT_ORDER:
		var sr: Rect2 = _get_equip_slot_rect(sk)
		var has_it: bool = GameState.equipped_gear.has(sk) and GameState.equipped_gear[sk] is Dictionary
		var is_sel: bool = (equip_sel_kind == "slot" and equip_sel_slot == sk)
		var is_hov: bool = (equip_hover_slot == sk)

		# 리니지 클래식 음각 다크 슬레이트 사각형 슬롯!
		c.draw_rect(sr, Color(0.20, 0.22, 0.27, 0.94) if has_it else Color(0.17, 0.19, 0.23, 0.82))
		# 음각 베벨 (상좌 어둡게, 하우 밝게)
		c.draw_line(sr.position, Vector2(sr.end.x, sr.position.y), Color(0.05, 0.06, 0.08, 0.92), 2.0)
		c.draw_line(sr.position, Vector2(sr.position.x, sr.end.y), Color(0.05, 0.06, 0.08, 0.92), 2.0)
		c.draw_line(Vector2(sr.position.x, sr.end.y), sr.end, Color(0.45, 0.48, 0.56, 0.68), 1.6)
		c.draw_line(Vector2(sr.end.x, sr.position.y), sr.end, Color(0.45, 0.48, 0.56, 0.68), 1.6)

		if has_it:
			var eq_it: Dictionary = GameState.equipped_gear[sk] as Dictionary
			var r_col: Color = _get_gear_rarity_color(str(eq_it.get("rarity", "일반")))
			var icon_k: String = str(eq_it.get("icon", _get_equip_slot_icon_key(sk)))
			var enc_v: int = int(eq_it.get("enchant", 0))
			c.draw_rect(Rect2(sr.position + Vector2(2.0, 2.0), sr.size - Vector2(4.0, 4.0)), Color(r_col.r * 0.18, r_col.g * 0.18, r_col.b * 0.22, 0.45))
			if equip_icons.has(icon_k):
				c.draw_texture_rect(equip_icons[icon_k] as Texture2D, Rect2(sr.position + Vector2(5.0, 5.0), sr.size - Vector2(10.0, 10.0)), false)
			c.draw_rect(sr, Color(r_col.r, r_col.g, r_col.b, 0.86), false, 1.8)
			if enc_v > 0:
				var eb_r: Rect2 = Rect2(sr.end.x - 26.0, sr.position.y + 3.0, 23.0, 15.0)
				c.draw_rect(eb_r, Color(0.04, 0.04, 0.08, 0.90))
				c.draw_rect(eb_r, Color(1.0, 0.86, 0.34, 0.90), false, 1.0)
				c.draw_string(font, Vector2(eb_r.position.x, eb_r.position.y + 11.5), "+%d" % enc_v, HORIZONTAL_ALIGNMENT_CENTER, eb_r.size.x, 10, Color(1.0, 0.92, 0.42))
		else:
			var ghost_k: String = _get_equip_slot_icon_key(sk)
			if equip_icons.has(ghost_k):
				c.draw_texture_rect(equip_icons[ghost_k] as Texture2D, Rect2(sr.position + Vector2(12.0, 10.0), sr.size - Vector2(24.0, 24.0)), false, Color(0.65, 0.68, 0.78, 0.18))
			c.draw_string(font, Vector2(sr.position.x, sr.end.y - 8.0), str(GameState.EQUIP_SLOT_NAMES.get(sk, sk)), HORIZONTAL_ALIGNMENT_CENTER, sr.size.x, 11, Color(0.68, 0.70, 0.78, 0.62))

		if is_sel:
			c.draw_rect(Rect2(sr.position - Vector2(2.0, 2.0), sr.size + Vector2(4.0, 4.0)), Color(1.0, 0.86, 0.34, 0.72 + 0.28 * sel_pulse), false, 2.6)
		elif is_hov:
			c.draw_rect(Rect2(sr.position - Vector2(1.0, 1.0), sr.size + Vector2(2.0, 2.0)), Color(0.86, 0.94, 1.0, 0.85), false, 1.8)

	# 리니지 클래식 Lawful 성향 수치 오마주 (부츠 왼쪽, 무기 아래!)
	var lawful_val: int = mini(32767, 12000 + GameState.level * 1850 + GameState.total_kills * 45)
	var law_box: Rect2 = Rect2(468.0, 526.0, 154.0, 28.0)
	c.draw_string(tfont, Vector2(468.0, 518.0), "Lawful", HORIZONTAL_ALIGNMENT_CENTER, 154.0, 19, Color(0.42, 0.90, 1.0))
	c.draw_rect(law_box, Color(0.08, 0.10, 0.16, 0.92))
	c.draw_rect(law_box, Color(0.42, 0.66, 0.95, 0.82), false, 1.3)
	c.draw_string(font, Vector2(law_box.position.x, law_box.position.y + 19.0), "%d" % lawful_val, HORIZONTAL_ALIGNMENT_CENTER, law_box.size.x, 15, Color(0.32, 0.64, 1.0))
	c.draw_string(font, Vector2(452.0, 572.0), "불씨의 수호자 · %s" % str(hd_eq["job"]), HORIZONTAL_ALIGNMENT_CENTER, 186.0, 11, Color(0.76, 0.84, 0.94))

	# ==========================================================================
	# 5) 우측: 4x4 인벤토리 가방 + 아이템 상세 감정 & 실시간 스탯 비교 + 장착/강화 버튼
	# ==========================================================================
	var right_r: Rect2 = Rect2(764.0, 108.0, 426.0, 558.0)
	c.draw_rect(right_r, Color(0.036, 0.032, 0.054, 0.95))
	c.draw_rect(right_r, Color(0.68, 0.54, 0.28, 0.64), false, 1.4)

	c.draw_string(font, Vector2(782.0, 128.0), "인벤토리 가방  (%d / 16)  ·  더블클릭 즉시 장착" % GameState.inventory_items.size(), HORIZONTAL_ALIGNMENT_LEFT, 390.0, 12, Color(1.0, 0.90, 0.56))

	# 4x4 가방 그리드 (16칸)
	for bi: int in range(16):
		var br: Rect2 = _get_bag_cell_rect(bi)
		var has_b: bool = bi < GameState.inventory_items.size()
		var is_bsel: bool = (equip_sel_kind == "bag" and equip_sel_bag == bi)
		var is_bhov: bool = (equip_hover_bag == bi and has_b)
		c.draw_rect(br, Color(0.11, 0.115, 0.16, 0.94) if has_b else Color(0.06, 0.058, 0.085, 0.85))
		if has_b:
			var bit: Dictionary = GameState.inventory_items[bi]
			var br_col: Color = _get_gear_rarity_color(str(bit.get("rarity", "일반")))
			var b_ik: String = str(bit.get("icon", "eq_ring"))
			var b_enc: int = int(bit.get("enchant", 0))
			var b_usable: bool = GameState.can_hero_equip_item(bit)
			var b_req_short: String = GameState.get_gear_req_short(bit)
			var b_is_acc: bool = str(bit.get("req_hero", "all")) == "all"
			c.draw_rect(Rect2(br.position + Vector2(2.0, 2.0), br.size - Vector2(4.0, 4.0)), Color(br_col.r * 0.16, br_col.g * 0.16, br_col.b * 0.22, 0.42))
			if equip_icons.has(b_ik):
				var ic_mod: Color = Color(1.0, 1.0, 1.0, 1.0) if b_usable else Color(0.68, 0.50, 0.52, 0.78)
				c.draw_texture_rect(equip_icons[b_ik] as Texture2D, Rect2(br.position + Vector2(4.0, 4.0), br.size - Vector2(8.0, 8.0)), false, ic_mod)
			if not b_usable:
				c.draw_rect(Rect2(br.position + Vector2(2.0, 2.0), br.size - Vector2(4.0, 4.0)), Color(0.28, 0.04, 0.06, 0.34))
			var border_c: Color = Color(br_col.r, br_col.g, br_col.b, 0.86) if b_usable else Color(0.76, 0.28, 0.30, 0.72)
			c.draw_rect(br, border_c, false, 1.6)
			if b_enc > 0:
				var beb: Rect2 = Rect2(br.end.x - 24.0, br.position.y + 2.0, 22.0, 14.0)
				c.draw_rect(beb, Color(0.04, 0.04, 0.08, 0.92))
				c.draw_string(font, Vector2(beb.position.x, beb.position.y + 11.0), "+%d" % b_enc, HORIZONTAL_ALIGNMENT_CENTER, beb.size.x, 10, Color(1.0, 0.92, 0.42))
			var tag_bg_r: Rect2 = Rect2(br.position.x + 2.0, br.end.y - 14.0, br.size.x - 4.0, 12.0)
			c.draw_rect(tag_bg_r, Color(0.04, 0.04, 0.07, 0.82) if b_usable else Color(0.24, 0.05, 0.07, 0.88))
			var tag_col: Color = Color(0.62, 0.94, 1.0) if b_is_acc else (Color(0.86, 0.96, 0.78) if b_usable else Color(1.0, 0.54, 0.50))
			c.draw_string(font, Vector2(br.position.x + 2.0, br.end.y - 4.0), b_req_short if b_usable else ("" + b_req_short), HORIZONTAL_ALIGNMENT_CENTER, br.size.x - 4.0, 9, tag_col)
		else:
			c.draw_rect(br, Color(0.28, 0.27, 0.34, 0.48), false, 1.0)
		if is_bsel:
			c.draw_rect(Rect2(br.position - Vector2(2.0, 2.0), br.size + Vector2(4.0, 4.0)), Color(1.0, 0.86, 0.34, 0.72 + 0.28 * sel_pulse), false, 2.4)
		elif is_bhov:
			c.draw_rect(Rect2(br.position - Vector2(1.0, 1.0), br.size + Vector2(2.0, 2.0)), Color(0.84, 0.94, 1.0, 0.85), false, 1.6)

	c.draw_line(Vector2(778.0, 392.0), Vector2(1176.0, 392.0), Color(0.76, 0.60, 0.30, 0.45), 1.2)

	# 5-B) 하단 선택 장비 상세 감정 패널
	var sel_item: Dictionary = {}
	var sel_is_bag: bool = false
	if equip_sel_kind == "bag" and equip_sel_bag >= 0 and equip_sel_bag < GameState.inventory_items.size():
		sel_item = GameState.inventory_items[equip_sel_bag]
		sel_is_bag = true
	elif equip_sel_kind == "slot" and GameState.equipped_gear.has(equip_sel_slot) and GameState.equipped_gear[equip_sel_slot] is Dictionary:
		sel_item = GameState.equipped_gear[equip_sel_slot] as Dictionary

	if not sel_item.is_empty():
		var ir_col: Color = _get_gear_rarity_color(str(sel_item.get("rarity", "일반")))
		var ic_r: Rect2 = Rect2(780.0, 404.0, 52.0, 52.0)
		c.draw_rect(ic_r, Color(0.09, 0.09, 0.14, 0.96))
		var s_ik: String = str(sel_item.get("icon", "eq_weapon"))
		if equip_icons.has(s_ik):
			c.draw_texture_rect(equip_icons[s_ik] as Texture2D, Rect2(ic_r.position + Vector2(4.0, 4.0), ic_r.size - Vector2(8.0, 8.0)), false)
		c.draw_rect(ic_r, ir_col, false, 1.8)

		var disp_n: String = GameState.get_gear_display_name(sel_item)
		var slot_tag: String = str(sel_item.get("slot", ""))
		var slot_kr: String = "반지" if slot_tag == "ring" else str(GameState.EQUIP_SLOT_NAMES.get(slot_tag, slot_tag))
		var loc_tag: String = "가방 보유" if sel_is_bag else "현재 장착 중"
		var sel_usable: bool = GameState.can_hero_equip_item(sel_item)
		var sel_req_lbl: String = GameState.get_gear_req_label(sel_item)
		var sel_is_acc: bool = str(sel_item.get("req_hero", "all")) == "all"
		var req_col: Color = Color(0.56, 0.92, 1.0) if sel_is_acc else (Color(0.52, 0.96, 0.66) if sel_usable else Color(1.0, 0.44, 0.42))
		c.draw_string(tfont, Vector2(842.0, 422.0), disp_n, HORIZONTAL_ALIGNMENT_LEFT, 336.0, 15, ir_col)
		c.draw_string(font, Vector2(842.0, 440.0), "[%s · %s] · %s" % [str(sel_item.get("rarity", "일반")), slot_kr, loc_tag], HORIZONTAL_ALIGNMENT_LEFT, 336.0, 11, Color(0.78, 0.80, 0.88))
		c.draw_string(font, Vector2(842.0, 456.0), "착용 조건: %s" % sel_req_lbl, HORIZONTAL_ALIGNMENT_LEFT, 336.0, 11, req_col)

		# 유효 능력치 요약
		var eff: Dictionary = GameState.get_gear_effective_stats(sel_item)
		var stat_parts: Array[String] = []
		if float(eff["atk"]) > 0.0:
			stat_parts.append("ATK +%d" % int(roundf(float(eff["atk"]))))
		if float(eff["def"]) > 0.0:
			stat_parts.append("DEF +%d (AC -%d)" % [int(roundf(float(eff["def"]))), int(roundf(float(eff["def"])))])
		if float(eff["hp"]) > 0.0:
			stat_parts.append("HP +%d" % int(roundf(float(eff["hp"]))))
		if float(eff["spd"]) > 0.0:
			stat_parts.append("SPD +%d" % int(roundf(float(eff["spd"]))))
		if float(eff["crit"]) > 0.0:
			stat_parts.append("CRIT +%d%%" % int(roundf(float(eff["crit"]) * 100.0)))
		var res_parts: Array[String] = []
		if int(sel_item.get("res_heat", 0)) > 0:
			res_parts.append("화염내성 +%d%%" % int(sel_item.get("res_heat", 0)))
		if int(sel_item.get("res_cold", 0)) > 0:
			res_parts.append("빙결내성 +%d%%" % int(sel_item.get("res_cold", 0)))
		if int(sel_item.get("res_curse", 0)) > 0:
			res_parts.append("저주내성 +%d%%" % int(sel_item.get("res_curse", 0)))

		var stat_box: Rect2 = Rect2(780.0, 466.0, 394.0, 62.0)
		c.draw_rect(stat_box, Color(0.068, 0.064, 0.102, 0.94))
		c.draw_rect(stat_box, Color(0.48, 0.44, 0.34, 0.65), false, 1.1)
		c.draw_string(font, Vector2(stat_box.position.x + 10.0, stat_box.position.y + 22.0), " · ".join(stat_parts) if not stat_parts.is_empty() else "기본 장비", HORIZONTAL_ALIGNMENT_LEFT, 374.0, 12, Color(0.98, 0.92, 0.66))
		var line2: String = " · ".join(res_parts) if not res_parts.is_empty() else str(sel_item.get("desc", ""))
		c.draw_string(font, Vector2(stat_box.position.x + 10.0, stat_box.position.y + 44.0), line2, HORIZONTAL_ALIGNMENT_LEFT, 374.0, 11, Color(0.76, 0.84, 0.92))

		# 가방 아이템이면 현재 장착 부위와 실시간 증감 비교!
		if sel_is_bag:
			var cmp_slot: String = slot_tag
			if cmp_slot == "ring":
				cmp_slot = "ring1" if not GameState.equipped_gear.has("ring1") else ("ring2" if not GameState.equipped_gear.has("ring2") else "ring1")
			var cur_atk: float = 0.0
			var cur_def: float = 0.0
			var cur_hp: float = 0.0
			if GameState.equipped_gear.has(cmp_slot) and GameState.equipped_gear[cmp_slot] is Dictionary:
				var cur_eff: Dictionary = GameState.get_gear_effective_stats(GameState.equipped_gear[cmp_slot] as Dictionary)
				cur_atk = float(cur_eff["atk"])
				cur_def = float(cur_eff["def"])
				cur_hp = float(cur_eff["hp"])
			var d_atk: int = int(roundf(float(eff["atk"]) - cur_atk))
			var d_def: int = int(roundf(float(eff["def"]) - cur_def))
			var d_hp: int = int(roundf(float(eff["hp"]) - cur_hp))
			var diff_s: String = "장착 시 변화:  ATK %+d   DEF %+d   HP %+d" % [d_atk, d_def, d_hp]
			var diff_col: Color = Color(0.45, 0.98, 0.62) if (d_atk + d_def + d_hp) >= 0 else Color(1.0, 0.56, 0.48)
			c.draw_string(font, Vector2(784.0, 550.0), diff_s, HORIZONTAL_ALIGNMENT_LEFT, 386.0, 12, diff_col)
			c.draw_string(font, Vector2(784.0, 570.0), str(sel_item.get("desc", "")), HORIZONTAL_ALIGNMENT_LEFT, 386.0, 11, Color(0.70, 0.72, 0.80))

			# 장착 버튼 (클래스 제한 반영)
			var btn_eq: Rect2 = Rect2(780.0, 606.0, 394.0, 42.0)
			if sel_usable:
				c.draw_rect(btn_eq, Color(0.24, 0.18, 0.06, 0.98) if equip_btn_hover == "equip" else Color(0.14, 0.11, 0.05, 0.95))
				c.draw_rect(btn_eq, Color(1.0, 0.86, 0.34, 0.98), false, 1.8)
				c.draw_string(tfont, Vector2(btn_eq.position.x, btn_eq.position.y + 27.0), "이 장비 즉시 장착하기  [Enter]", HORIZONTAL_ALIGNMENT_CENTER, btn_eq.size.x, 15, Color(1.0, 0.95, 0.62))
			else:
				c.draw_rect(btn_eq, Color(0.16, 0.06, 0.08, 0.92))
				c.draw_rect(btn_eq, Color(0.78, 0.30, 0.32, 0.82), false, 1.6)
				c.draw_string(font, Vector2(btn_eq.position.x, btn_eq.position.y + 26.0), "%s  ·  [H] 영웅 교체 후 장착 가능" % sel_req_lbl, HORIZONTAL_ALIGNMENT_CENTER, btn_eq.size.x, 12, Color(1.0, 0.62, 0.58))
		else:
			c.draw_string(font, Vector2(784.0, 550.0), str(sel_item.get("desc", "")), HORIZONTAL_ALIGNMENT_LEFT, 386.0, 11, Color(0.76, 0.78, 0.86))
			var enc_cur: int = int(sel_item.get("enchant", 0))
			var enc_cost: int = 80 + enc_cur * 65
			var enc_rate: int = 100 if enc_cur < 4 else (78 if enc_cur < 6 else (58 if enc_cur < 8 else 42))
			var can_enc: bool = (enc_cur < 9 and GameState.gold >= enc_cost)
			if enc_cur < 9:
				c.draw_string(font, Vector2(784.0, 572.0), "주문서 강화 +%d → +%d  (비용 %dG · 성공률 %d%% · 실패 시 파괴 없음)" % [enc_cur, enc_cur + 1, enc_cost, enc_rate], HORIZONTAL_ALIGNMENT_LEFT, 388.0, 11, Color(1.0, 0.86, 0.44) if can_enc else Color(0.80, 0.52, 0.46))
			else:
				c.draw_string(font, Vector2(784.0, 572.0), "최고 신화 강화 (+9) 달성 완료!", HORIZONTAL_ALIGNMENT_LEFT, 388.0, 12, Color(1.0, 0.88, 0.36))

			# 강화 버튼 & 장착 해제 버튼
			var btn_enc: Rect2 = Rect2(780.0, 606.0, 224.0, 42.0)
			c.draw_rect(btn_enc, Color(0.24, 0.16, 0.05, 0.98) if (equip_btn_hover == "enchant" and can_enc) else (Color(0.14, 0.10, 0.05, 0.94) if can_enc else Color(0.08, 0.08, 0.11, 0.88)))
			c.draw_rect(btn_enc, Color(1.0, 0.82, 0.32, 0.96) if can_enc else Color(0.40, 0.40, 0.48, 0.65), false, 1.6)
			var enc_lbl: String = "강화 +%d (%dG)" % [enc_cur + 1, enc_cost] if enc_cur < 9 else "최고 강화 (+9)"
			c.draw_string(font, Vector2(btn_enc.position.x, btn_enc.position.y + 26.0), enc_lbl, HORIZONTAL_ALIGNMENT_CENTER, btn_enc.size.x, 13, Color(1.0, 0.94, 0.56) if can_enc else Color(0.56, 0.56, 0.64))

			var btn_un: Rect2 = Rect2(1014.0, 606.0, 160.0, 42.0)
			c.draw_rect(btn_un, Color(0.20, 0.12, 0.15, 0.96) if equip_btn_hover == "unequip" else Color(0.10, 0.09, 0.13, 0.92))
			c.draw_rect(btn_un, Color(0.90, 0.64, 0.58, 0.92) if equip_btn_hover == "unequip" else Color(0.56, 0.48, 0.54, 0.72), false, 1.4)
			c.draw_string(font, Vector2(btn_un.position.x, btn_un.position.y + 26.0), "↩ 장착 해제", HORIZONTAL_ALIGNMENT_CENTER, btn_un.size.x, 13, Color(0.96, 0.86, 0.86))
	else:
		var empty_s: String = str(GameState.EQUIP_SLOT_NAMES.get(equip_sel_slot, "장비"))
		c.draw_string(tfont, Vector2(784.0, 434.0), "[%s]  슬롯 비어 있음" % empty_s, HORIZONTAL_ALIGNMENT_LEFT, 380.0, 16, Color(0.76, 0.78, 0.86))
		c.draw_string(font, Vector2(784.0, 464.0), "위의 인벤토리 가방에서 장비를 클릭(또는 더블클릭)하여", HORIZONTAL_ALIGNMENT_LEFT, 384.0, 12, Color(0.70, 0.74, 0.84))
		c.draw_string(font, Vector2(784.0, 484.0), "즉시 장착할 수 있습니다! 던전 유물·보스 단조 시 자동 획득됩니다.", HORIZONTAL_ALIGNMENT_LEFT, 384.0, 12, Color(0.70, 0.74, 0.84))

	# 액션 피드백 배너
	if equip_flash_t > 0.0 and equip_flash_msg != "":
		var fa: float = clampf(equip_flash_t * 1.6, 0.0, 1.0)
		var fl_r: Rect2 = Rect2(780.0, 578.0, 394.0, 24.0)
		c.draw_rect(fl_r, Color(0.05, 0.04, 0.08, 0.90 * fa))
		c.draw_rect(fl_r, Color(equip_flash_col.r, equip_flash_col.g, equip_flash_col.b, 0.88 * fa), false, 1.2)
		c.draw_string(font, Vector2(fl_r.position.x, fl_r.position.y + 16.0), equip_flash_msg, HORIZONTAL_ALIGNMENT_CENTER, fl_r.size.x, 11, Color(equip_flash_col.r, equip_flash_col.g, equip_flash_col.b, fa))

func _open_codex() -> void:
	active_menu = "codex"
	var h: Dictionary = _get_hero_dict()
	var lines: PackedStringArray = PackedStringArray()
	lines.append("현재 영웅: %s (%s) Lv.%d  |  보유 SP: %d  |  무기: %s" % [str(h["name"]), str(h["job"]), int(h["level"]), GameState.sp, str(h["weapon"])])
	lines.append("생명력: %d / %d  |  공격: %d  |  방어: %d  |  이속: %d  |  치명타: %d%%" % [
		int(roundf(float(h["hp"]))), int(roundf(float(h["max_hp"]))),
		int(roundf(float(h["atk"]))), int(roundf(float(h["def"]))),
		int(roundf(float(h["spd"]))), int(roundf(float(h["crit"]) * 100.0))
	])
	lines.append("내성: 화염 %d%%  ·  빙결 %d%%  ·  저주 %d%%   |   비기 [Q]: %s" % [
		GameState.get_resistance("heat"), GameState.get_resistance("cold"), GameState.get_resistance("curse"), str(h["q_name"])
	])
	var gear_s: String = ", ".join(GameState.forged_items) if not GameState.forged_items.is_empty() else "없음 (대장간에서 보스 소재로 단조)"
	var relic_s: String = ", ".join(GameState.collected_relics.slice(maxi(0, GameState.collected_relics.size() - 6))) if not GameState.collected_relics.is_empty() else "없음 (정예·보스·상자 유물 빛기둥 획득)"
	var mat_parts: Array[String] = []
	for mk_v: Variant in GameState.materials.keys():
		var mk: String = str(mk_v)
		var mc: int = int(GameState.materials[mk])
		if mc > 0:
			mat_parts.append("%s ×%d" % [mk, mc])
	var mat_s: String = ", ".join(mat_parts) if not mat_parts.is_empty() else "없음"
	lines.append("")
	lines.append("[전설 단조 장비 (%d)] %s" % [GameState.forged_items.size(), gear_s])
	lines.append("[획득 던전 유물 (%d)] %s" % [GameState.collected_relics.size(), relic_s])
	lines.append("[보유 보스 소재] %s" % mat_s)
	lines.append("")
	lines.append("[핵심 조작] 이동: ↑↓←→ (2연타 질주) | 3단 공격/띄우기: Z / ↑+Z | 점프/슬라이드: X / ↓+X")
	lines.append(" · 방패·패링: [C] | 전술 링: [A/S] | 메가 크러시: [D] | 고유 비기: [Q] | 회피: [Space]")
	lines.append(" · 길드 동료 난입: [Tab/W] | 실시간 교대: [1/2] | 전체 지도: [M] | 장비/무술: [I/U]")
	var items: Array[Dictionary] = [
		{
			"text": "[1] 요정의 축복 스탯 강화 (SP 1 소모 · 보유 SP: %d)  —  랜덤 3종 능력치 영구 상승 (18%% 대성공 2배)" % GameState.sp,
			"col": Color(0.42, 0.96, 0.78) if GameState.sp > 0 else Color(0.48, 0.48, 0.56),
			"secondary": GameState.sp <= 0,
			"disabled": GameState.sp <= 0
		}
	]
	_set_menu_ui("영웅 장비 · 유물 · 소재 · SP 축복 통합 도감  ([ESC] 닫기)", "\n".join(lines), items)

func _handle_menu_key(code: int) -> void:
	var idx: int = code - int(KEY_1)
	if idx < 0:
		return
	if active_menu == "settings":
		match idx:
			0:
				SettingsManagerMod.toggle_fullscreen()
				_play_sfx("ui_click")
				_open_settings_menu()
			1:
				SettingsManagerMod.toggle_vsync()
				_play_sfx("ui_click")
				_open_settings_menu()
			2:
				var next_b: float = 0.0 if SettingsManagerMod.bgm_volume >= 0.99 else minf(1.0, SettingsManagerMod.bgm_volume + 0.1)
				SettingsManagerMod.bgm_volume = snappedf(next_b, 0.1)
				SettingsManagerMod.apply_all(get_node_or_null("/root/BGMManager"))
				SettingsManagerMod.save_settings()
				_play_sfx("ui_hover")
				_open_settings_menu()
			3:
				var next_s: float = 0.0 if SettingsManagerMod.sfx_volume >= 0.99 else minf(1.0, SettingsManagerMod.sfx_volume + 0.1)
				SettingsManagerMod.sfx_volume = snappedf(next_s, 0.1)
				SettingsManagerMod.apply_all(get_node_or_null("/root/BGMManager"))
				SettingsManagerMod.save_settings()
				_play_sfx("gem_pick")
				_open_settings_menu()
			4:
				SettingsManagerMod.cycle_shake()
				shake_enabled = SettingsManagerMod.shake_scale > 0.05
				_play_sfx("ui_hover")
				_open_settings_menu()
			5:
				SettingsManagerMod.gamepad_enabled = not SettingsManagerMod.gamepad_enabled
				SettingsManagerMod.save_settings()
				_play_sfx("ui_click")
				_open_settings_menu()
			6:
				SettingsManagerMod.toggle_language()
				_play_sfx("ui_click")
				_open_settings_menu()
			7:
				_open_achievements_menu()
			8:
				SettingsManagerMod.save_settings()
				_close_active_menu()
		return
	if active_menu == "achievements":
		_close_active_menu()
		return
	if active_menu == "pause":
		match idx:
			0:
				_close_active_menu()
			1:
				bgm_vol_level = (bgm_vol_level + 1) % 4
				_apply_bgm_vol_level()
				_play_sfx("ui_hover")
				_open_pause_menu()
			2:
				sfx_vol_level = (sfx_vol_level + 1) % 4
				_play_sfx("gem_pick")
				_open_pause_menu()
			3:
				shake_enabled = not shake_enabled
				_play_sfx("ui_hover")
				_open_pause_menu()
			4:
				var cur_wm: int = DisplayServer.window_get_mode()
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if cur_wm == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
				_play_sfx("ui_hover")
				_open_pause_menu()
			5:
				_close_active_menu()
				if mode == Mode.DUNGEON:
					_enter_tavern()
					_show_toast("여명의 선술집으로 귀환했습니다.", 2.6)
				else:
					GameState.save_game()
					_enter_title()
		return
	if active_menu == "scholar_lab":
		match idx:
			0:
				scholar_buff_id = "stalker_eye"
				_play_sfx("fairy")
				_spawn_light_pillar(aurelia_pos, 58.0, Color(0.45, 0.94, 1.0), 0.48)
				_show_toast("아우렐리아 연구 축복 [그림자 간파] 활성화! 치명타 확률 +8%% 적용!", 3.2)
				_close_active_menu()
			1:
				scholar_buff_id = "plague_ward"
				_play_sfx("fairy")
				_spawn_light_pillar(aurelia_pos, 58.0, Color(0.45, 0.98, 0.62), 0.48)
				_show_toast("아우렐리아 연구 축복 [역병 항체] 활성화! 독안개·함정·환경 피해 -28%%!", 3.2)
				_close_active_menu()
			2:
				scholar_buff_id = "wyrm_stride"
				_play_sfx("fairy")
				_spawn_light_pillar(aurelia_pos, 58.0, Color(1.0, 0.86, 0.36), 0.48)
				_show_toast("아우렐리아 연구 축복 [대지 감응] 활성화! 영웅 이동속도 +12%%!", 3.2)
				_close_active_menu()
			3:
				_close_active_menu()
		return
	if active_menu == "monument":
		match idx:
			0:
				if GameState.set_ng_plus_level(GameState.ng_plus_level + 1):
					_play_sfx("forge_done")
					_spawn_light_pillar(monument_pos, 72.0, Color(1.0, 0.42, 0.20), 0.55)
					_show_toast("잿빛 각성 NG+%d 활성화! 적들이 더 강해지고 보상과 유물 드롭이 대폭 상승합니다!" % GameState.ng_plus_level, 3.8)
				else:
					_play_sfx("shop_deny")
					_show_toast("ST5 적룡왕 이그니스 토벌 후 잿빛 각성(NG+1~5)을 올릴 수 있습니다." if GameState.cleared_stages < 5 else "이미 최대 단계(NG+5)입니다.", 2.6)
				_open_monument_menu()
			1:
				if GameState.set_ng_plus_level(GameState.ng_plus_level - 1):
					_play_sfx("fairy")
					_show_toast("잿빛 각성 단계를 NG+%d(으)로 조정했습니다." % GameState.ng_plus_level, 2.6)
				else:
					_play_sfx("shop_deny")
				_open_monument_menu()
			2:
				_open_codex()
			3:
				_close_active_menu()
		return
	if active_menu == "lord_result":
		if idx == 0:
			_close_active_menu()
			_start_lord_defense(lord_defense_round + 1)
		elif idx == 1:
			_close_active_menu()
			_enter_tavern()
		return
	if active_menu == "boss_sample_hub":
		if idx >= 0 and idx <= 4:
			_start_boss_sample_fight(idx, false)
		elif idx == 5:
			boss_sample_clears = 0
			_start_boss_sample_fight(0, true)
		elif idx == 6:
			_open_boss_sample_hero_menu()
		elif idx == 7:
			boss_sample_doran_coop = not boss_sample_doran_coop
			_play_sfx("ui_click")
			_open_boss_sample_hub()
		return
	if active_menu == "boss_sample_hero":
		if idx >= 0 and idx < GameState.HERO_ORDER.size():
			GameState.select_hero(GameState.HERO_ORDER[idx])
			_play_sfx("fairy")
			_open_boss_sample_hub()
		else:
			_open_boss_sample_hub()
		return
	if active_menu == "boss_sample_result":
		if idx == 0:
			if boss_sample_last_won and current_stage_idx < 4:
				_start_boss_sample_fight(current_stage_idx + 1, boss_sample_rush_all)
			else:
				_start_boss_sample_fight(current_stage_idx, boss_sample_rush_all)
		elif idx == 1:
			_start_boss_sample_fight(current_stage_idx, boss_sample_rush_all)
		elif idx == 2:
			_open_boss_sample_hero_menu()
		elif idx == 3:
			_open_boss_sample_hub()
		elif idx == 4:
			boss_sample_mode = false
			_close_active_menu()
			_enter_title()
		return
	if active_menu == "veil_result":
		if idx == 0:
			_close_active_menu()
			_start_veil_duel()
		elif idx == 1:
			_close_active_menu()
			_enter_tavern()
		return
	var sk_defs_h: Array[Dictionary] = GameState.get_hero_skill_defs()
	if active_menu == "skills" and idx < sk_defs_h.size():
		_try_learn_skill_at(idx)
		return
	if active_menu == "codex" and idx == 0:
		var res_sp: Dictionary = GameState.roll_fairy_stat_upgrade()
		if bool(res_sp.get("ok", false)):
			_play_sfx("forge_done" if bool(res_sp.get("jackpot", false)) else "fairy")
			_spawn_light_pillar(player_pos, 64.0, Color(0.55, 0.98, 0.80), 0.45)
			_show_toast(str(res_sp.get("msg", "")), 3.6)
		else:
			_play_sfx("shop_deny")
			_show_toast(str(res_sp.get("msg", "SP가 부족합니다.")), 2.0)
		_open_codex()
		return
	if active_menu == "ritual" and idx < pending_ritual_choices.size():
		_choose_ritual_by_index(idx)
		return
	if active_menu == "arcana" and idx < GameState.ARCANA_CARDS.size():
		var card_k: Dictionary = GameState.ARCANA_CARDS[idx]
		var res_a: Dictionary = GameState.toggle_arcana(str(card_k["id"]))
		_play_sfx("fairy" if bool(res_a.get("ok", false)) else "shop_deny")
		_show_toast(str(res_a.get("msg", "")), 2.4)
		_open_arcana_menu()
		return
	if active_menu == "camp" and idx < CAMP_ITEMS.size():
		var it_c: Dictionary = CAMP_ITEMS[idx]
		var iid_c: String = str(it_c["id"])
		var room_c: Dictionary = rooms[cur_room_idx]
		var bought_c: Dictionary = room_c["camp_bought"] as Dictionary
		if bool(bought_c.get(iid_c, false)):
			_play_sfx("shop_deny")
			_show_toast("이미 구입한 물품입니다.")
			return
		var cost_c: int = int(it_c["gold"])
		if GameState.gold < cost_c:
			_play_sfx("shop_deny")
			_show_toast("골드가 부족합니다! (%dG 필요)" % cost_c)
			return
		GameState.add_gold(-cost_c)
		bought_c[iid_c] = true
		match iid_c:
			"camp_heal":
				GameState.heal_hp(GameState.max_hp)
			"camp_potion":
				GameState.potions = mini(GameState.max_potions + 1, GameState.potions + 1)
			"camp_whetstone":
				GameState.add_permanent_bonus(4.0, 0.0, 0.0, 0.02)
		_play_sfx("coin_buy")
		_show_toast("야영 보급 완료: [%s]!" % str(it_c["name"]))
		_open_camp_menu()
		return
	if active_menu == "shadow" and idx < STAGE_INFO.size():
		current_stage_idx = idx
		GameState.current_stage = current_stage_idx + 1
		GameState.save_game()
		_play_sfx("portal")
		_open_shadow_intel()
		_show_toast("섀도우의 안내로 출격지 변경: " + str(STAGE_INFO[current_stage_idx]["title"]))
	elif active_menu == "shop" and idx < SHOP_ITEMS.size():
		var it: Dictionary = SHOP_ITEMS[idx]
		var sid_s: String = str(it["id"])
		var scost: int = int(it["gold"])
		if sid_s == "tavern_feast" or sid_s == "doran_beer" or sid_s == "mystery_pouch" or sid_s.begins_with("ring_"):
			if GameState.gold < scost:
				_play_sfx("shop_deny")
				_show_toast("골드가 부족합니다. (필요: %dG)" % scost, 2.0)
			else:
				GameState.gold -= scost
				_play_sfx("coin_buy")
				if sid_s == "tavern_feast":
					feast_buff_active = true
					GameState.add_permanent_bonus(1.0, 6.0, 0.0, 0.0)
					GameState.heal_hp(GameState.max_hp)
					_spawn_star_flare(player_pos, Color(1.0, 0.86, 0.36), 42.0, 0.28)
					_show_toast("여명의 특선 만찬 완료 — 출격 시 최대 HP +30 · 공격 +5 적용", 3.2)
				elif sid_s == "doran_beer":
					doran_beer_buff = true
					_play_sfx("fairy")
					_show_toast("등불 기사 도란: \"하하! 훌륭한 에일이군. 다음 보스전에서 내 등불이 더욱 밝게 타오를 걸세!\"", 3.8)
				elif sid_s == "ring_oil":
					dnd_ring.add_item_stock("oil", 2)
					_show_toast("전술 링 보급 완료: 화염 오일병 +2", 2.4)
				elif sid_s == "ring_dagger":
					dnd_ring.add_item_stock("dagger", 5)
					_show_toast("전술 링 보급 완료: 투척 단검 +5", 2.4)
				elif sid_s == "ring_holy":
					dnd_ring.add_item_stock("holy_water", 2)
					dnd_ring.add_item_stock("thunder_flask", 2)
					_show_toast("전술 링 보급 완료: 축복 성수 +2 · 뇌전 폭탄 +2", 2.4)
				elif sid_s == "ring_scrolls":
					dnd_ring.refill_all_spells()
					_show_toast("영창 마법 스크롤 전체 보충 완료", 2.4)
				else:
					var mr_v: float = randf()
					if mr_v < 0.35:
						var g_drop: Dictionary = GameState.roll_diablo_gear_drop(maxi(1, current_stage_idx + 1), "chest")
						GameState.add_inventory_item(g_drop)
						_show_toast("미스터리 주머니 보상: [%s · %s] 장비 획득" % [str(g_drop["rarity"]), str(g_drop["name"])], 3.4)
					elif mr_v < 0.72:
						var g_win: int = randi_range(120, 240)
						GameState.add_gold(g_win)
						_show_toast("미스터리 주머니에서 금화 보따리 +%dG 발견" % g_win, 2.8)
					else:
						GameState.potions = mini(GameState.max_potions + 2, GameState.potions + 2)
						_show_toast("미스터리 주머니에서 고급 회복 비약 ×2 획득", 2.8)
			_open_shop()
			return
		var msg: String = GameState.buy_shop_item(it)
		_show_toast(msg)
		if msg.begins_with("구매 완료"):
			_play_sfx("coin_buy")
		else:
			_play_sfx("shop_deny")
		_open_shop()
	elif active_menu == "forge" and idx < FORGE_RECIPES.size():
		var recipe: Dictionary = FORGE_RECIPES[idx]
		var chk: Dictionary = GameState.can_craft_recipe(recipe)
		if not bool(chk.get("ok", false)):
			_show_toast(str(chk.get("msg", "재료가 부족합니다.")))
			_play_sfx("trap")
			return
		forge_pending_recipe = recipe
		active_menu = ""
		menu_panel.visible = false
		forge_stage = 3
		forge_anim_timer = 0.1
		_show_toast("용광로의 불길이 타오릅니다! [%s] 단조 시작!" % str(forge_pending_recipe["name"]))

func _finish_forge() -> void:
	if forge_pending_recipe.is_empty():
		return
	var r_copy: Dictionary = forge_pending_recipe
	var msg: String = GameState.craft_recipe(r_copy)
	GameState.add_gear_drop_from_relic(
		str(r_copy.get("name", "전설 단조 장비")), "전설",
		float(r_copy.get("atk", 12.0)), float(r_copy.get("hp", 35.0)),
		float(r_copy.get("def", 5.0)), float(r_copy.get("crit", 0.04))
	)
	_show_toast(msg + "  ([I] 장비창 가방에서 장착 가능!)", 4.4)
	forge_pending_recipe = {}

func _get_res(rtype: String) -> int:
	return GameState.get_resistance(rtype)

func _get_mage_element_name() -> String:
	var names: Array[String] = ["fire", "ice", "water", "lightning", "wind"]
	return names[clampi(mage_element, 0, names.size() - 1)]

func _get_mage_element_color() -> Color:
	var cols: Array[Color] = [
		Color(1.0, 0.42, 0.16), Color(0.45, 0.92, 1.0),
		Color(0.28, 0.72, 1.0), Color(1.0, 0.92, 0.30), Color(0.55, 0.96, 0.72)
	]
	return cols[clampi(mage_element, 0, cols.size() - 1)]

func _get_element_advantage(p_elem: String, e_elem: String) -> int:
	if (p_elem == "water" or p_elem == "ice") and e_elem == "fire":
		return 1
	if p_elem == "fire" and (e_elem == "ice" or e_elem == "wind"):
		return 1
	if p_elem == "holy" and e_elem == "dark":
		return 1
	if p_elem == "lightning" and e_elem == "water":
		return 1
	if p_elem == "wind" and e_elem == "lightning":
		return 1
	return 0

func _spawn_steam_plume(origin: Vector2, count: int) -> void:
	for i: int in range(count):
		var ml: float = randf_range(0.45, 0.85)
		steam_plumes.append({
			"pos": origin + Vector2(randf_range(-10.0, 10.0), randf_range(-6.0, 6.0)),
			"vel": Vector2(randf_range(-28.0, 38.0), randf_range(-95.0, -52.0)),
			"r": randf_range(9.0, 18.0),
			"life": ml, "max_life": ml
		})

func _spawn_floor_zone(pos: Vector2, kind: String, radius: float, dur: float, col: Color, dps: float) -> void:
	floor_zones.append({"pos": pos, "kind": kind, "r": radius, "life": dur, "max_life": dur, "col": col, "dps": dps, "tick": 0.0})

func _spawn_counter_shield(col: Color, elem: String, radius: float, dur: float, dmg: float) -> void:
	counter_shields.append({"col": col, "elem": elem, "r": radius, "life": dur, "max_life": dur, "dmg": dmg, "ang": 0.0, "tick": 0.0})

func _spawn_decoy(pos: Vector2, hid: String, col: Color, dur: float) -> void:
	decoys.append({"pos": pos, "hid": hid, "col": col, "facing": facing_sign, "life": dur, "max_life": dur})

func _pop_decoy_at(idx: int) -> void:
	if idx < 0 or idx >= decoys.size():
		return
	var dpos: Vector2 = decoys[idx]["pos"] as Vector2
	_spawn_steam_plume(dpos, 5)
	_play_sfx("roll")
	dmg_texts.append({"pos": dpos + Vector2(0.0, -24.0), "txt": "분신 피격!", "col": Color(0.75, 0.92, 1.0), "life": 0.70})
	decoys.remove_at(idx)

func _pop_decoy_near(pt: Vector2) -> void:
	for i: int in range(decoys.size() - 1, -1, -1):
		if (decoys[i]["pos"] as Vector2).distance_to(pt) < 42.0:
			_pop_decoy_at(i)
			return

func _spawn_levitated_rocks(count: int, dmg: float, col: Color) -> void:
	for i: int in range(count):
		var offset: Vector2 = Vector2.RIGHT.rotated(float(i) * (TAU / float(maxi(1, count)))) * 46.0
		levitated_rocks.append({
			"pos": player_pos + offset,
			"lift": 0.0,
			"delay": 0.35 + float(i) * 0.14,
			"launched": false,
			"vel": Vector2.ZERO,
			"dmg": dmg,
			"col": col,
			"life": 2.4
		})

func _start_clash(clash_type: String, enemy_idx: int, p_col: Color, e_col: Color, is_final: bool = false) -> void:
	if enemy_idx < 0 or enemy_idx >= enemies.size():
		return
	clash_cooldown = 45.0
	var en: Dictionary = enemies[enemy_idx]
	en["clash_done"] = true
	var epos: Vector2 = en["pos"] as Vector2
	var axis_pe: Vector2 = (epos - player_pos).normalized() if epos.distance_to(player_pos) > 4.0 else Vector2.RIGHT
	var mid_anchor: Vector2 = player_pos.lerp(epos, 0.5)
	clash_state = {
		"type": clash_type,
		"is_final": is_final,
		"enemy_idx": enemy_idx,
		"enemy_pos": epos,
		"anchor": mid_anchor,
		"axis": axis_pe,
		"sep": clampf(epos.distance_to(player_pos), 76.0, 128.0),
		"ratio": 0.44 if is_final else 0.48,
		"timer": 4.8 if is_final else 4.0,
		"ring_t": 0.0,
		"ring_dur": 0.88 if is_final else 0.96,
		"overpower_cnt": 0,
		"p_col": p_col,
		"e_col": e_col,
		"mash_flash": 1.0,
		"perfect_flash": 0.0,
		"steam_cd": 0.0
	}
	cam_zoom_punch = 0.24 if is_final else 0.20
	shake_power = 10.0 if is_final else 7.5
	_play_sfx("boss_roar")
	_play_sfx("parry")
	if is_final:
		_trigger_impact_juice(0.95, Color(1.0, 0.28, 0.16), 0.28)
		_show_area_banner("최후의 힘겨루기 (FINAL CLASH)", "수축하는 황금 링에 맞춰 [Z / Space]로 적룡왕을 밀어내라", Color(1.0, 0.36, 0.20), 3.6)
	else:
		_show_toast("힘겨루기(POWER CLASH)! 황금 링이 중앙에 닿을 때 [클릭 / Space] → 쇄도 반격!", 3.6)

func _mash_clash_push() -> void:
	if clash_state.is_empty():
		return
	var r_t: float = float(clash_state.get("ring_t", 0.0))
	var in_sweet: bool = (r_t >= 0.70 and r_t <= 0.98)
	var epos: Vector2 = clash_state["enemy_pos"] as Vector2
	var axis_c: Vector2 = clash_state.get("axis", (epos - player_pos).normalized()) as Vector2
	var mid_pt: Vector2 = player_pos.lerp(epos, float(clash_state["ratio"]))
	if in_sweet:
		# 몬헌 와일즈 × 세키로식 타이밍 쇄도! (한 방에 크게 밀어붙이는 묵직한 반격!)
		clash_state["ring_t"] = 0.0
		clash_state["overpower_cnt"] = int(clash_state.get("overpower_cnt", 0)) + 1
		clash_state["ratio"] = clampf(float(clash_state["ratio"]) + 0.27, 0.0, 1.0)
		clash_state["mash_flash"] = 1.0
		clash_state["perfect_flash"] = 1.0
		hitstop_timer = maxf(hitstop_timer, 0.055)
		shake_power = maxf(shake_power, 9.2)
		cam_zoom_punch = maxf(cam_zoom_punch, 0.24)
		cam_kick += axis_c * 14.0
		_impulse_squash(Vector2(1.28, 0.76))
		_play_sfx("brutal")
		_play_sfx("parry")
		_spawn_slash_ring(mid_pt, 128.0, axis_c.angle(), true, Color(1.0, 0.90, 0.34), 0.28)
		_spawn_star_flare(mid_pt, Color(1.0, 0.96, 0.56), 62.0, 0.26)
		_spawn_hit_sparks(mid_pt, axis_c, 18, Color(1.6, 1.28, 0.42))
		_spawn_dust_burst(player_pos + Vector2(0.0, 18.0), 8, -axis_c, 0.95, Color(0.88, 0.80, 0.68, 0.78))
		_trigger_impact_juice(0.75, Color(1.0, 0.88, 0.36), 0.20)
		dmg_texts.append({"pos": mid_pt + Vector2(-56.0, -56.0), "vel": Vector2(0.0, -52.0), "txt": "쇄도!! OVERPOWER!", "col": Color(1.0, 0.94, 0.38), "size": 21, "life": 0.85, "max_life": 0.85})
	else:
		# 일반 버티기 탭 (밀리지 않게 버티며 쇳불꽃 비산)
		var push: float = 0.052 if stamina >= 3.0 else 0.036
		stamina = maxf(0.0, stamina - 3.0)
		clash_state["ratio"] = clampf(float(clash_state["ratio"]) + push, 0.0, 1.0)
		clash_state["mash_flash"] = 0.72
		shake_power = maxf(shake_power, 3.6)
		_play_sfx("guard_block")
		_spawn_hit_sparks(mid_pt, Vector2(-axis_c.y, axis_c.x) * (1.0 if randf() < 0.5 else -1.0), 5, Color(1.4, 1.15, 0.50))

func _update_clash(dt: float) -> void:
	if clash_state.is_empty():
		return
	var eidx: int = int(clash_state["enemy_idx"])
	if eidx < 0 or eidx >= enemies.size():
		clash_state = {}
		return
	var en_c: Dictionary = enemies[eidx]
	clash_state["timer"] = float(clash_state["timer"]) - dt
	clash_state["mash_flash"] = maxf(0.0, float(clash_state["mash_flash"]) - dt * 4.5)
	clash_state["perfect_flash"] = maxf(0.0, float(clash_state.get("perfect_flash", 0.0)) - dt * 3.2)
	# 수축 황금 타이밍 링 진행 (주기적으로 결정타 찬스 제공!)
	var r_dur: float = maxf(0.45, float(clash_state.get("ring_dur", 0.92)))
	var next_rt: float = float(clash_state.get("ring_t", 0.0)) + dt / r_dur
	if next_rt >= 1.0:
		next_rt -= 1.0
	clash_state["ring_t"] = next_rt

	# 보스가 묵직하게 밀어붙임 + 실제 물리 밀림(발바닥이 바닥을 긁으며 앞뒤로 밀림!)
	var push_back: float = 0.25 if bool(clash_state.get("is_final", false)) else 0.21
	var rat: float = clampf(float(clash_state["ratio"]) - push_back * dt, 0.0, 1.0)
	clash_state["ratio"] = rat
	var anchor: Vector2 = clash_state.get("anchor", player_pos) as Vector2
	var axis_c: Vector2 = clash_state.get("axis", Vector2.RIGHT) as Vector2
	var sep: float = float(clash_state.get("sep", 96.0))
	var slide_shift: float = (rat - 0.5) * 92.0
	var vib: Vector2 = Vector2(-axis_c.y, axis_c.x) * sin(anim_clock * 52.0) * 2.6
	var new_p: Vector2 = anchor + axis_c * (slide_shift - sep * 0.5) + vib
	var new_e: Vector2 = anchor + axis_c * (slide_shift + sep * 0.5) - vib
	player_pos = Vector2(clampf(new_p.x, 72.0, ROOM_W - 72.0), clampf(new_p.y, 82.0, ROOM_H - 82.0))
	en_c["pos"] = Vector2(clampf(new_e.x, 72.0, ROOM_W - 72.0), clampf(new_e.y, 82.0, ROOM_H - 82.0))
	clash_state["enemy_pos"] = en_c["pos"] as Vector2
	facing_sign = 1.0 if axis_c.x >= 0.0 else -1.0
	cam_zoom_punch = maxf(cam_zoom_punch, 0.16)

	# 쇠 갈리는 연속 불꽃 & 바닥 미끄럼 흙먼지!
	clash_state["steam_cd"] = float(clash_state["steam_cd"]) - dt
	var clash_pt: Vector2 = player_pos.lerp(en_c["pos"] as Vector2, rat)
	if float(clash_state["steam_cd"]) <= 0.0:
		clash_state["steam_cd"] = 0.065
		var spark_side: Vector2 = Vector2(-axis_c.y, axis_c.x) * (1.0 if randf() < 0.5 else -1.0)
		_spawn_hit_sparks(clash_pt, (spark_side + Vector2(0.0, -0.4)).normalized(), 4, Color(1.5, 1.12, 0.38))
		_spawn_dust_burst(player_pos + Vector2(0.0, 18.0), 2, -axis_c, 0.65, Color(0.84, 0.76, 0.64, 0.62))
		shake_power = maxf(shake_power, 3.2)

	if rat >= 1.0 or (float(clash_state["timer"]) <= 0.0 and rat >= 0.5):
		_finish_clash(true)
	elif rat <= 0.0 or float(clash_state["timer"]) <= 0.0:
		_finish_clash(false)

func _finish_clash(won: bool) -> void:
	var eidx: int = int(clash_state.get("enemy_idx", -1))
	var epos: Vector2 = clash_state.get("enemy_pos", player_pos + aim_dir * 80.0) as Vector2
	var axis_f: Vector2 = clash_state.get("axis", (epos - player_pos).normalized()) as Vector2
	var is_final_c: bool = bool(clash_state.get("is_final", false))
	clash_state = {}
	if is_final_c:
		if won and eidx >= 0 and eidx < enemies.size():
			finisher_reason_title = "용왕 제압 (FINAL CLASH) · TRUE SEAL"
			_start_finisher_seal(eidx)
		else:
			var push_f: Vector2 = (player_pos - epos).normalized() if player_pos.distance_to(epos) > 4.0 else Vector2.LEFT
			player_pos = Vector2(clampf(player_pos.x + push_f.x * 96.0, 62.0, ROOM_W - 62.0), clampf(player_pos.y + push_f.y * 96.0, 72.0, ROOM_H - 72.0))
			_spawn_steam_plume(player_pos, 8)
			_damage_player(22, false)
			if eidx >= 0 and eidx < enemies.size():
				var boss_f: Dictionary = enemies[eidx]
				boss_f["hp"] = roundf(float(boss_f["max_hp"]) * 0.12)
				boss_f["finisher_triggered"] = false
				_spawn_light_pillar(epos, 72.0, Color(1.0, 0.24, 0.14), 0.50)
			_play_sfx("boss_roar")
			_show_area_banner("힘겨루기 패배!", "적룡왕이 분노로 체력 12%%를 회복했습니다! 다시 몰아붙여 제압하라!", Color(1.0, 0.28, 0.20), 3.0)
		return
	if won and eidx >= 0 and eidx < enemies.size():
		var en: Dictionary = enemies[eidx]
		en["groggy"] = 3.2
		en["posture"] = 0.0
		en["exhausted"] = 4.2
		en["pos"] = Vector2(clampf(epos.x + axis_f.x * 112.0, 74.0, ROOM_W - 74.0), clampf(epos.y + axis_f.y * 112.0, 84.0, ROOM_H - 84.0))
		var fly_p: Vector2 = en["pos"] as Vector2
		_spawn_slash_ring(fly_p, 190.0, axis_f.angle() + 0.45, true, Color(1.0, 0.88, 0.34), 0.38)
		_spawn_slash_ring(fly_p, 150.0, axis_f.angle() - 0.45, true, Color(1.0, 0.34, 0.20), 0.34)
		_spawn_fx(fly_p, Color(1.0, 0.88, 0.35), 175.0)
		_spawn_star_flare(fly_p, Color(1.0, 0.96, 0.55), 76.0, 0.42)
		_spawn_hit_sparks(fly_p, axis_f, 24, Color(1.6, 1.25, 0.42))
		_trigger_impact_juice(1.12, Color(1.0, 0.86, 0.34), 0.30)
		_play_sfx("brutal")
		_play_sfx("forge_done")
		hitstop_timer = 0.11
		slowmo_timer = maxf(slowmo_timer, 0.24)
		shake_power = 10.5
		cam_zoom_punch = 0.12
		_add_link_gauge(45.0)
		_add_spirit(1.5)
		_hit_enemy(eidx, GameState.atk * 4.5, true, true)
		_show_area_banner("힘겨루기 압승!!", "군주를 쳐내어 완전 탈진시켰습니다! [F / E] 브루탈 어택 찬스!", Color(1.0, 0.88, 0.34), 3.2)
	else:
		var push_dir: Vector2 = (player_pos - epos).normalized()
		player_pos = Vector2(clampf(player_pos.x + push_dir.x * 84.0, 64.0, ROOM_W - 64.0), clampf(player_pos.y + push_dir.y * 84.0, 74.0, ROOM_H - 74.0))
		_spawn_steam_plume(player_pos, 6)
		_damage_player(16, false)
		_show_toast("힘겨루기에서 밀려났습니다!", 2.2)

func _update_skill_constructs(dt: float) -> void:
	# 1) 바닥 지형 존 (빙결 스케이팅 / 大 화염진 / 여명의 성역)
	for i: int in range(floor_zones.size() - 1, -1, -1):
		var fz: Dictionary = floor_zones[i]
		fz["life"] = float(fz["life"]) - dt
		fz["tick"] = float(fz["tick"]) - dt
		var zpos: Vector2 = fz["pos"] as Vector2
		var zr: float = float(fz["r"])
		var zkind: String = str(fz["kind"])
		if zkind == "sanctuary":
			for ei: int in range(enemy_projs.size() - 1, -1, -1):
				if (enemy_projs[ei]["pos"] as Vector2).distance_to(zpos) < zr:
					_spawn_steam_plume(enemy_projs[ei]["pos"] as Vector2, 2)
					enemy_projs.remove_at(ei)
			if float(fz["tick"]) <= 0.0:
				fz["tick"] = 0.75
				if player_pos.distance_to(zpos) < zr:
					GameState.heal_hp(8.0)
		elif (zkind == "meteor_crater" or zkind == "soul_curse") and float(fz["tick"]) <= 0.0:
			fz["tick"] = 0.45
			for ej: int in range(enemies.size() - 1, -1, -1):
				if (enemies[ej]["pos"] as Vector2).distance_to(zpos) < zr + float(enemies[ej]["r"]):
					_hit_enemy(ej, float(fz["dps"]), false)
		if float(fz["life"]) <= 0.0:
			floor_zones.remove_at(i)

	# 1-B) 낙하 중인 운석 메테오 업데이트 & 착탄 대폭발 (화염/빙결 지원)
	for i: int in range(meteors.size() - 1, -1, -1):
		var mt: Dictionary = meteors[i]
		mt["t"] = float(mt["t"]) + dt
		var prog: float = clampf(float(mt["t"]) / maxf(0.05, float(mt["dur"])), 0.0, 1.0)
		var cur_mpos: Vector2 = (mt["start"] as Vector2).lerp(mt["target"] as Vector2, pow(prog, 1.65))
		var m_kind: String = str(mt.get("kind", "fire"))
		var trail_c: Color = Color(0.45, 0.92, 1.0, 0.78) if m_kind == "ice" else Color(1.0, 0.48, 0.14, 0.75)
		if randf() < 0.75:
			_spawn_dust_burst(cur_mpos, 1, Vector2(0.5, -1.0), 0.6, trail_c)
		if prog >= 1.0:
			var tpos_m: Vector2 = mt["target"] as Vector2
			var mr: float = float(mt["r"])
			if m_kind == "ice":
				_spawn_floor_zone(tpos_m, "ice", mr * 0.95, 6.2, Color(0.42, 0.92, 1.0), 0.0)
				_spawn_fx(tpos_m, Color(0.45, 0.92, 1.0), mr * 1.15)
				_spawn_slash_ring(tpos_m, mr, 0.0, true, Color(0.70, 0.98, 1.0), 0.34)
				_spawn_star_flare(tpos_m, Color(0.85, 0.98, 1.0), 60.0, 0.34)
			else:
				_spawn_floor_zone(tpos_m, "meteor_crater", mr * 0.88, 4.6, Color(1.0, 0.38, 0.12), float(mt["dps"]))
				_spawn_fx(tpos_m, Color(1.0, 0.42, 0.12), mr * 1.15)
				_spawn_slash_ring(tpos_m, mr, 0.0, true, Color(1.0, 0.72, 0.22), 0.34)
				_spawn_star_flare(tpos_m, Color(1.0, 0.85, 0.35), 62.0, 0.34)
			_spawn_steam_plume(tpos_m, 7)
			_play_sfx("boss_roar")
			hitstop_timer = maxf(hitstop_timer, 0.065)
			shake_power = maxf(shake_power, 7.5)
			cam_zoom_punch = maxf(cam_zoom_punch, 0.06)
			_damage_room_props_in_radius(tpos_m, mr)
			for ej: int in range(enemies.size() - 1, -1, -1):
				if (enemies[ej]["pos"] as Vector2).distance_to(tpos_m) <= mr + float(enemies[ej]["r"]):
					if m_kind == "ice":
						enemies[ej]["slow"] = 3.2
					_hit_enemy(ej, float(mt["dmg"]), true)
			meteors.remove_at(i)

	# 2) 4날 회전 카운터 실드 (투사체 요격 + 주변 적 타격)
	for i: int in range(counter_shields.size() - 1, -1, -1):
		var cs: Dictionary = counter_shields[i]
		cs["life"] = float(cs["life"]) - dt
		cs["ang"] = float(cs["ang"]) + dt * 9.5
		cs["tick"] = float(cs["tick"]) - dt
		var sr: float = float(cs["r"])
		for ei: int in range(enemy_projs.size() - 1, -1, -1):
			var epp: Vector2 = enemy_projs[ei]["pos"] as Vector2
			if epp.distance_to(player_pos) <= sr + float(enemy_projs[ei]["r"]) + 8.0:
				_spawn_steam_plume(epp, 3)
				_spawn_star_flare(epp, cs["col"] as Color, 22.0, 0.16)
				_play_sfx("guard_block")
				enemy_projs.remove_at(ei)
		if float(cs["tick"]) <= 0.0:
			cs["tick"] = 0.35
			for ej: int in range(enemies.size() - 1, -1, -1):
				var epos_s: Vector2 = enemies[ej]["pos"] as Vector2
				if epos_s.distance_to(player_pos) <= sr + float(enemies[ej]["r"]):
					var push_s: Vector2 = (epos_s - player_pos).normalized() * 28.0
					enemies[ej]["pos"] = Vector2(clampf(epos_s.x + push_s.x, 62.0, ROOM_W - 62.0), clampf(epos_s.y + push_s.y, 72.0, ROOM_H - 72.0))
					_hit_enemy(ej, float(cs["dmg"]), false)
		if float(cs["life"]) <= 0.0:
			counter_shields.remove_at(i)

	# 3) 분신 미끼 타이머
	for i: int in range(decoys.size() - 1, -1, -1):
		decoys[i]["life"] = float(decoys[i]["life"]) - dt
		if float(decoys[i]["life"]) <= 0.0:
			_spawn_steam_plume(decoys[i]["pos"] as Vector2, 3)
			decoys.remove_at(i)

	# 4) 염동력 부유 바위 (떠올랐다가 조준 지점으로 순차 발사 + 크레이터 충격)
	for i: int in range(levitated_rocks.size() - 1, -1, -1):
		var rk: Dictionary = levitated_rocks[i]
		rk["life"] = float(rk["life"]) - dt
		if not bool(rk["launched"]):
			rk["lift"] = minf(28.0, float(rk["lift"]) + dt * 75.0)
			rk["delay"] = float(rk["delay"]) - dt
			if float(rk["delay"]) <= 0.0:
				rk["launched"] = true
				var mtarget: Vector2 = get_global_mouse_position()
				var rdir: Vector2 = (mtarget - (rk["pos"] as Vector2)).normalized()
				rk["vel"] = rdir * 620.0
				_play_sfx("slash")
		else:
			rk["pos"] = (rk["pos"] as Vector2) + (rk["vel"] as Vector2) * dt
			var rpos: Vector2 = rk["pos"] as Vector2
			var hit_rock: bool = false
			for ej: int in range(enemies.size() - 1, -1, -1):
				if rpos.distance_to(enemies[ej]["pos"] as Vector2) < float(enemies[ej]["r"]) + 20.0:
					_hit_enemy(ej, float(rk["dmg"]), true)
					_spawn_dust_burst(rpos, 6, Vector2.UP, 1.5, Color(0.75, 0.72, 0.68, 0.85))
					_spawn_fx(rpos, rk["col"] as Color, 56.0)
					hit_rock = true
					break
			var max_bx: float = 1260.0 if mode == Mode.TAVERN else (ROOM_W - 20.0)
			var max_by: float = 700.0 if mode == Mode.TAVERN else (ROOM_H - 20.0)
			if hit_rock or rpos.x < 20.0 or rpos.x > max_bx or rpos.y < 20.0 or rpos.y > max_by:
				levitated_rocks.remove_at(i)
				continue
		if float(rk["life"]) <= 0.0:
			levitated_rocks.remove_at(i)

	# 5) 기화 증기 기둥 파티클
	for i: int in range(steam_plumes.size() - 1, -1, -1):
		var sp: Dictionary = steam_plumes[i]
		sp["pos"] = (sp["pos"] as Vector2) + (sp["vel"] as Vector2) * dt
		sp["r"] = float(sp["r"]) + dt * 16.0
		sp["life"] = float(sp["life"]) - dt
		if float(sp["life"]) <= 0.0:
			steam_plumes.remove_at(i)

	# 6) 몬스터·보스·드래곤 고유 스킬 업데이트
	_update_enemy_skills(dt)

func _update_enemy_skills(dt: float) -> void:
	# 6-1) 적/드래곤 낙하 운석 메테오 (화염/서리/암흑 + 착탄 바닥 지형 생성)
	for i: int in range(enemy_meteors.size() - 1, -1, -1):
		if mode != Mode.DUNGEON:
			return
		if i >= enemy_meteors.size():
			continue
		var mt: Dictionary = enemy_meteors[i]
		mt["t"] = float(mt["t"]) + dt
		if float(mt["t"]) < 0.0:
			continue
		var prog: float = clampf(float(mt["t"]) / maxf(0.05, float(mt["dur"])), 0.0, 1.0)
		var tpos: Vector2 = mt["target"] as Vector2
		var mcol: Color = mt["col"] as Color
		var cur_mpos: Vector2 = (mt["start"] as Vector2).lerp(tpos, pow(prog, 1.65))
		if randf() < 0.65:
			_spawn_dust_burst(cur_mpos, 1, Vector2(-0.4, -1.0), 0.6, Color(mcol.r, mcol.g, mcol.b, 0.72))
		if prog >= 1.0:
			var mr: float = float(mt["r"])
			var mkind: String = str(mt.get("kind", "fire"))
			var mdmg: int = int(roundf(float(mt["dmg"])))
			enemy_meteors.remove_at(i)
			_spawn_fx(tpos, mcol, mr * 1.12)
			_spawn_slash_ring(tpos, mr, 0.0, true, mcol, 0.30)
			_spawn_star_flare(tpos, mcol, 48.0, 0.30)
			_spawn_steam_plume(tpos, 5)
			_play_sfx("boss_roar")
			shake_power = maxf(shake_power, 6.2)
			if mkind == "ice":
				enemy_zones.append({"pos": tpos, "kind": "boss_ice", "r": mr * 0.90, "life": 5.5, "col": Color(0.42, 0.90, 1.0), "dps": 0.0, "tick": 0.0})
			elif mkind == "dark":
				enemy_zones.append({"pos": tpos, "kind": "boss_curse", "r": mr * 0.85, "life": 4.8, "col": Color(0.72, 0.28, 0.98), "dps": float(mdmg) * 0.24, "tick": 0.0})
			else:
				enemy_zones.append({"pos": tpos, "kind": "boss_lava", "r": mr * 0.85, "life": 4.5, "col": Color(1.0, 0.38, 0.12), "dps": float(mdmg) * 0.22, "tick": 0.0})
			for dc_i: int in range(decoys.size() - 1, -1, -1):
				if dc_i < decoys.size() and (decoys[dc_i]["pos"] as Vector2).distance_to(tpos) <= mr + 24.0:
					_pop_decoy_at(dc_i)
			if player_pos.distance_to(tpos) <= mr + PLAYER_R:
				_damage_player(mdmg, false)
				if mode != Mode.DUNGEON:
					return

	# 6-2) 몬스터/보스 염동력 부유 바위 투척 (아군 카운터 실드 요격·분신 흡수 지원)
	for i: int in range(enemy_rocks.size() - 1, -1, -1):
		if mode != Mode.DUNGEON:
			return
		if i >= enemy_rocks.size():
			continue
		var rk: Dictionary = enemy_rocks[i]
		rk["life"] = float(rk["life"]) - dt
		if not bool(rk["launched"]):
			rk["lift"] = minf(28.0, float(rk["lift"]) + dt * 72.0)
			rk["delay"] = float(rk["delay"]) - dt
			if float(rk["delay"]) <= 0.0:
				rk["launched"] = true
				var rdir: Vector2 = (player_pos - (rk["pos"] as Vector2)).normalized()
				rk["vel"] = rdir * 440.0
				_play_sfx("slash")
		else:
			rk["pos"] = (rk["pos"] as Vector2) + (rk["vel"] as Vector2) * dt
			var rpos: Vector2 = rk["pos"] as Vector2
			var blocked_rock: bool = false
			for cs: Dictionary in counter_shields:
				if rpos.distance_to(player_pos) <= float(cs["r"]) + 16.0:
					_spawn_steam_plume(rpos, 4)
					_spawn_star_flare(rpos, cs["col"] as Color, 26.0, 0.18)
					_play_sfx("guard_block")
					dmg_texts.append({"pos": rpos + Vector2(0.0, -20.0), "txt": "바위 요격!", "col": cs["col"] as Color, "life": 0.65})
					blocked_rock = true
					break
			if blocked_rock:
				if i < enemy_rocks.size():
					enemy_rocks.remove_at(i)
				continue
			var decoy_hit: bool = false
			for dc_i: int in range(decoys.size() - 1, -1, -1):
				if dc_i < decoys.size() and (decoys[dc_i]["pos"] as Vector2).distance_to(rpos) < 28.0:
					_pop_decoy_at(dc_i)
					_spawn_dust_burst(rpos, 5, Vector2.UP, 1.3, Color(0.75, 0.72, 0.68, 0.85))
					decoy_hit = true
					break
			if decoy_hit:
				if i < enemy_rocks.size():
					enemy_rocks.remove_at(i)
				continue
			if rpos.distance_to(player_pos) < PLAYER_R + 18.0:
				var rk_dmg: int = int(roundf(float(rk["dmg"])))
				var rk_col: Color = rk["col"] as Color
				if i < enemy_rocks.size():
					enemy_rocks.remove_at(i)
				_spawn_dust_burst(rpos, 5, Vector2.UP, 1.3, Color(0.75, 0.72, 0.68, 0.85))
				_spawn_fx(rpos, rk_col, 48.0)
				_damage_player(rk_dmg, false)
				if mode != Mode.DUNGEON:
					return
				continue
			if rpos.x < 20.0 or rpos.x > ROOM_W - 20.0 or rpos.y < 20.0 or rpos.y > ROOM_H - 20.0:
				if i < enemy_rocks.size():
					enemy_rocks.remove_at(i)
				continue
		if i < enemy_rocks.size() and float(rk["life"]) <= 0.0:
			enemy_rocks.remove_at(i)

	# 6-3) 적/드래곤 바닥 장판 (용암 크레이터 / 저주 장판 도트 피해; 점프 체공 시 안전 회피!)
	for i: int in range(enemy_zones.size() - 1, -1, -1):
		if mode != Mode.DUNGEON:
			return
		if i >= enemy_zones.size():
			continue
		var ez: Dictionary = enemy_zones[i]
		ez["life"] = float(ez["life"]) - dt
		ez["tick"] = float(ez["tick"]) - dt
		var ezk: String = str(ez["kind"])
		if (ezk == "boss_lava" or ezk == "boss_curse") and float(ez["tick"]) <= 0.0:
			ez["tick"] = 0.60
			if dnd_action.z < 18.0 and player_pos.distance_to(ez["pos"] as Vector2) <= float(ez["r"]):
				_damage_player(maxi(1, int(roundf(float(ez["dps"])))), false)
				if mode != Mode.DUNGEON:
					return
		if i < enemy_zones.size() and float(ez["life"]) <= 0.0:
			enemy_zones.remove_at(i)

	# 6-4) 보스/드래곤 2페이즈 4날 회전 실드
	for i: int in range(enemy_shields.size() - 1, -1, -1):
		var es: Dictionary = enemy_shields[i]
		var bidx_s: int = int(es["boss_idx"])
		var owner_pos: Vector2 = Vector2.ZERO
		var owner_found: bool = false
		for en_s: Dictionary in enemies:
			if bool(en_s["is_boss"]) and int(en_s.get("boss_idx", -1)) == bidx_s:
				owner_pos = en_s["pos"] as Vector2
				owner_found = true
				break
		if not owner_found:
			enemy_shields.remove_at(i)
			continue
		es["life"] = float(es["life"]) - dt
		es["ang"] = float(es["ang"]) + dt * 8.5
		es["tick"] = float(es["tick"]) - dt
		if float(es["tick"]) <= 0.0:
			es["tick"] = 0.45
			if player_pos.distance_to(owner_pos) <= float(es["r"]) + PLAYER_R:
				_damage_player(maxi(1, int(roundf(float(es["dmg"])))), false)
		if float(es["life"]) <= 0.0:
			enemy_shields.remove_at(i)

	# 6-5) 몬스터/리치 환영 분신 미끼 (아군 투사체 명중 시 안개로 소멸)
	for i: int in range(enemy_decoys.size() - 1, -1, -1):
		var ed: Dictionary = enemy_decoys[i]
		ed["life"] = float(ed["life"]) - dt
		var ed_pos: Vector2 = ed["pos"] as Vector2
		var popped: bool = false
		for pi: int in range(projectiles.size() - 1, -1, -1):
			if (projectiles[pi]["pos"] as Vector2).distance_to(ed_pos) < 28.0 + float(projectiles[pi]["r"]):
				projectiles.remove_at(pi)
				_spawn_steam_plume(ed_pos, 5)
				_play_sfx("roll")
				dmg_texts.append({"pos": ed_pos + Vector2(0.0, -24.0), "txt": "환영 분신!", "col": Color(0.82, 0.52, 1.0), "life": 0.72})
				popped = true
				break
		if popped or float(ed["life"]) <= 0.0:
			if not popped:
				_spawn_steam_plume(ed_pos, 4)
			enemy_decoys.remove_at(i)

func _spawn_fx(pos: Vector2, col: Color, max_r: float) -> void:
	if fx_list.size() >= 36:
		fx_list.remove_at(0)
	fx_list.append({"pos": pos, "col": col, "r": 8.0, "max_r": max_r, "life": 0.28, "max_life": 0.28})

func _spawn_slash_ring(pos: Vector2, radius: float, ang: float, full_ring: bool, col: Color, dur: float) -> void:
	if slash_rings.size() >= 24:
		slash_rings.remove_at(0)
	slash_rings.append({
		"pos": pos, "r": radius, "ang": ang, "full": full_ring,
		"col": col, "life": dur, "max_life": dur
	})

func _spawn_star_flare(pos: Vector2, col: Color, size: float, dur: float) -> void:
	if star_flares.size() >= 36:
		star_flares.remove_at(0)
	star_flares.append({
		"pos": pos, "col": col, "sz": size, "rot": randf_range(-0.25, 0.25),
		"life": dur, "max_life": dur
	})

func _spawn_hit_sparks(origin: Vector2, dir: Vector2, count: int, col: Color) -> void:
	if hit_sparks.size() >= 96:
		return
	var cap_s: int = mini(count, 96 - hit_sparks.size())
	var base_d: Vector2 = dir.normalized() if dir.length() > 0.05 else Vector2.RIGHT
	for i: int in range(cap_s):
		var spread: float = randf_range(-1.15, 1.15)
		var spd: float = randf_range(190.0, 440.0)
		var sv: Vector2 = base_d.rotated(spread) * spd + Vector2(0.0, randf_range(-60.0, 20.0))
		var ml: float = randf_range(0.14, 0.28)
		hit_sparks.append({
			"pos": origin + Vector2(randf_range(-6.0, 6.0), randf_range(-6.0, 6.0)),
			"vel": sv, "col": col, "w": randf_range(1.6, 3.0),
			"life": ml, "max_life": ml
		})

func _spawn_light_pillar(pos: Vector2, width: float, col: Color, dur: float) -> void:
	light_pillars.append({
		"pos": pos, "w": width, "col": col, "life": dur, "max_life": dur
	})

func _spawn_lightning_bolt(from_pos: Vector2, to_pos: Vector2, col: Color, dur: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	var segs: int = 6
	var d_vec: Vector2 = to_pos - from_pos
	var perp: Vector2 = Vector2(-d_vec.y, d_vec.x).normalized() if d_vec.length() > 1.0 else Vector2.UP
	for k: int in range(segs + 1):
		var frac: float = float(k) / float(segs)
		var jitter: float = 0.0 if (k == 0 or k == segs) else randf_range(-16.0, 16.0)
		pts.append(from_pos.lerp(to_pos, frac) + perp * jitter)
	lightning_bolts.append({
		"pts": pts, "col": col, "life": dur, "max_life": dur
	})

func _update_fx(dt: float) -> void:
	for i: int in range(fx_list.size() - 1, -1, -1):
		var f: Dictionary = fx_list[i]
		f["life"] = float(f["life"]) - dt
		if float(f["life"]) <= 0.0:
			fx_list.remove_at(i)
	for i: int in range(slash_rings.size() - 1, -1, -1):
		var sr: Dictionary = slash_rings[i]
		sr["life"] = float(sr["life"]) - dt
		if float(sr["life"]) <= 0.0:
			slash_rings.remove_at(i)
	for i: int in range(star_flares.size() - 1, -1, -1):
		var sf: Dictionary = star_flares[i]
		sf["life"] = float(sf["life"]) - dt
		if float(sf["life"]) <= 0.0:
			star_flares.remove_at(i)
	for i: int in range(light_pillars.size() - 1, -1, -1):
		var lp: Dictionary = light_pillars[i]
		lp["life"] = float(lp["life"]) - dt
		if float(lp["life"]) <= 0.0:
			light_pillars.remove_at(i)
	for i: int in range(lightning_bolts.size() - 1, -1, -1):
		var lb: Dictionary = lightning_bolts[i]
		lb["life"] = float(lb["life"]) - dt
		if float(lb["life"]) <= 0.0:
			lightning_bolts.remove_at(i)
	for i: int in range(beam_fx.size() - 1, -1, -1):
		var bf: Dictionary = beam_fx[i]
		bf["life"] = float(bf["life"]) - dt
		if float(bf["life"]) <= 0.0:
			beam_fx.remove_at(i)
	for i: int in range(death_bursts.size() - 1, -1, -1):
		death_bursts[i]["life"] = float(death_bursts[i]["life"]) - dt
		death_bursts[i]["pos"] = (death_bursts[i]["pos"] as Vector2) + Vector2(0.0, -34.0 * dt)
		if float(death_bursts[i]["life"]) <= 0.0:
			death_bursts.remove_at(i)
	for i: int in range(hit_sparks.size() - 1, -1, -1):
		var hs: Dictionary = hit_sparks[i]
		var hv: Vector2 = hs["vel"] as Vector2
		hs["pos"] = (hs["pos"] as Vector2) + hv * dt
		hs["vel"] = hv * exp(-7.5 * dt) + Vector2(0.0, 220.0 * dt)
		hs["life"] = float(hs["life"]) - dt
		if float(hs["life"]) <= 0.0:
			hit_sparks.remove_at(i)
	while dmg_texts.size() > 40:
		dmg_texts.remove_at(0)
	for i: int in range(dmg_texts.size() - 1, -1, -1):
		var d: Dictionary = dmg_texts[i]
		if d.has("vel"):
			var dv: Vector2 = d["vel"] as Vector2
			d["pos"] = (d["pos"] as Vector2) + dv * dt
			dv.x *= exp(-4.0 * dt)
			dv.y += 185.0 * dt
			d["vel"] = dv
		else:
			d["pos"] = (d["pos"] as Vector2) + Vector2(0.0, -34.0 * dt)
		d["life"] = float(d["life"]) - dt
		if float(d["life"]) <= 0.0:
			dmg_texts.remove_at(i)
	for i: int in range(dash_ghosts.size() - 1, -1, -1):
		var g: Dictionary = dash_ghosts[i]
		g["life"] = float(g["life"]) - dt
		if float(g["life"]) <= 0.0:
			dash_ghosts.remove_at(i)
	for i: int in range(dust_particles.size() - 1, -1, -1):
		var dp: Dictionary = dust_particles[i]
		var vel: Vector2 = dp["vel"] as Vector2
		dp["pos"] = (dp["pos"] as Vector2) + vel * dt
		dp["vel"] = vel * exp(-5.5 * dt) + Vector2(0.0, -16.0 * dt)
		dp["life"] = float(dp["life"]) - dt
		if float(dp["life"]) <= 0.0:
			dust_particles.remove_at(i)
	if mode == Mode.DUNGEON:
		var is_boss_rain: bool = _has_active_boss() and current_stage_idx < 4
		for wp: Dictionary in weather_particles:
			var p: Vector2 = wp["pos"] as Vector2
			var spd: float = float(wp["spd"])
			if is_boss_rain:
				p += Vector2(-spd * 1.4, spd * 4.2) * dt
			elif current_stage_idx == 3:
				p += Vector2(-spd * 0.55 + sin(anim_clock * 2.0 + float(wp["phase"])) * 18.0, spd * 1.1) * dt
			elif current_stage_idx == 2 or current_stage_idx == 4:
				p += Vector2(sin(anim_clock * 2.5 + float(wp["phase"])) * 24.0, -spd * 0.85) * dt
			else:
				p += Vector2(sin(anim_clock * 1.6 + float(wp["phase"])) * 20.0, -spd * 0.25) * dt
			if p.y > ROOM_H + 10.0:
				p.y = -10.0
				p.x = randf_range(0.0, ROOM_W + 120.0)
			elif p.y < -10.0:
				p.y = ROOM_H + 10.0
				p.x = randf_range(0.0, ROOM_W)
			if p.x < -20.0:
				p.x = ROOM_W + 20.0
			elif p.x > ROOM_W + 140.0:
				p.x = -10.0
			wp["pos"] = p

func _update_hud(dt: float) -> void:
	if hud_overlay == null:
		return
	# 실시간 다이내믹 BGM 텐션 연동 (보스 2페이즈·메가 각성: 1 고조 / 던전 빈사 위기: 2 로우패스 긴장 / 평시: 0)
	if BGMManager != null and BGMManager.has_method("set_tension_mode"):
		var t_lv: int = 0
		if mode == Mode.DUNGEON:
			var boss_mega_on: bool = false
			for en_b: Dictionary in enemies:
				if bool(en_b.get("is_boss", false)) and bool(en_b.get("mega_evolved", false)):
					boss_mega_on = true
					break
			if phantom_timer > 0.0 or boss_mega_on:
				t_lv = 1
			elif GameState.max_hp > 0.0 and (GameState.hp / GameState.max_hp) <= 0.25:
				t_lv = 2
		BGMManager.call("set_tension_mode", t_lv)
	var h: Dictionary = _get_hero_dict()
	var hid: String = _get_hero_id()
	var vis: Dictionary = HERO_VISUALS.get(hid, HERO_VISUALS["paladin"]) as Dictionary
	var room_lbl: String = str(rooms[cur_room_idx]["label"]) if (mode == Mode.DUNGEON and cur_room_idx < rooms.size()) else ""
	var ng_suffix: String = "· NG+%d" % GameState.ng_plus_level if GameState.ng_plus_level > 0 else ""
	var loc: String = ("여명의 선술집 · ST%d" % (current_stage_idx + 1) if mode == Mode.TAVERN else "ST%d · %s" % [current_stage_idx + 1, room_lbl]) + ng_suffix
	var r_badges: Array[Dictionary] = []
	for r_def: Dictionary in RITUAL_POOL:
		if active_rituals.has(str(r_def["id"])):
			r_badges.append({"short": str(r_def.get("short", "주술")), "col": r_def["col"] as Color})
	var s_txt: String = ""
	var s_col: Color = Color(1.0, 0.78, 0.25)
	if shrine_buff_timer > 0.0 and shrine_buff_type != "":
		if shrine_buff_type == "frenzy":
			s_txt = "광란의 성소 (%.1fs)" % shrine_buff_timer
			s_col = Color(1.0, 0.40, 0.22)
		elif shrine_buff_type == "haste":
			s_txt = "신속의 성소 (%.1fs)" % shrine_buff_timer
			s_col = Color(0.38, 0.94, 1.0)
		else:
			s_txt = "수호의 성소 (%.1fs)" % shrine_buff_timer
			s_col = Color(1.0, 0.88, 0.38)
	var b_alpha: float = 0.0
	if area_banner_timer > 0.0:
		var elapsed_b: float = area_banner_max - area_banner_timer
		b_alpha = clampf(elapsed_b / 0.35, 0.0, 1.0) * clampf(area_banner_timer / 0.55, 0.0, 1.0)

	var auto_hud_slots: Array[Dictionary] = []
	if mode == Mode.DUNGEON:
		for sk_h: Dictionary in _get_active_auto_skills():
			var sid_h: String = str(sk_h["id"])
			var max_c: float = maxf(0.1, float(sk_h["cd"]))
			var rem_c: float = float(auto_skill_timers.get(sid_h, 0.0))
			auto_hud_slots.append({
				"short": str(sk_h["short"]),
				"col": sk_h["col"] as Color,
				"ratio": 1.0 - clampf(rem_c / max_c, 0.0, 1.0)
			})
	var obj_title: String = ""
	var obj_detail: String = ""
	var r_time_str: String = ""
	if mode == Mode.DUNGEON:
		var mins: int = int(floor(run_elapsed_sec / 60.0))
		var secs: int = int(floor(run_elapsed_sec)) % 60
		r_time_str = "%02d:%02d" % [mins, secs]
		var cur_rm: Dictionary = rooms[cur_room_idx]
		if not capture_ring.is_empty() and not bool(capture_ring["done"]):
			obj_title = "룬 포획기 가동" if bool(capture_ring["active"]) else "중앙 룬 포획기 활성화"
			obj_detail = "영혼 포획: %d / %d  ·  남은 적 %d" % [int(floor(float(capture_ring["cur"]))), int(capture_ring["goal"]), enemies.size() + wave_spawn_left]
		elif not bool(cur_rm["cleared"]):
			obj_title = "군주 토벌" if str(cur_rm["type"]) == "boss" else "호드 섬멸"
			obj_detail = "남은 적: %d  ·  [Tab] 전체 지도" % (enemies.size() + wave_spawn_left)
		else:
			obj_title = "▶ 분기 포탈 개방됨"
			obj_detail = "원하는 루트 포탈로 이동 (또는 클릭)"

	var ctx_prompt: String = ""
	var ctx_col: Color = Color(1.0, 0.86, 0.36)
	if mode == Mode.DUNGEON and active_menu == "":
		for en_ctx: Dictionary in enemies:
			if bool(en_ctx["is_boss"]) and float(en_ctx.get("finisher_ready", 0.0)) > 0.0:
				ctx_prompt = "최후의 봉인 처형 — [E] 눌러 군주를 봉인하세요"
				ctx_col = Color(1.0, 0.26, 0.22)
				break
			if bool(en_ctx["is_boss"]) and float(en_ctx.get("burst_t", 0.0)) > 0.0:
				ctx_prompt = "버스트 어택 경고 — [C] 저스트 패링 카운터"
				ctx_col = Color(1.0, 0.24, 0.28)
				break
			if float(en_ctx.get("exhausted", 0.0)) > 0.0 and (en_ctx["pos"] as Vector2).distance_to(player_pos) <= 250.0 + float(en_ctx["r"]):
				ctx_prompt = "적 탈진 — [E] 브루탈 처형"
				ctx_col = Color(1.0, 0.32, 0.24)
				break
		if ctx_prompt == "" and not corpse_carve.is_empty() and player_pos.distance_to(corpse_carve["pos"] as Vector2) < 135.0:
			ctx_prompt = ("군주의 불씨 흡수 중... %d%%" % int(roundf(ember_absorb_prog * 100.0))) if ember_absorb_active else "군주의 불씨 핵 — [E] 1.2초 길게 눌러 전리품 흡수"
			ctx_col = Color(1.0, 0.72, 0.24)
		if ctx_prompt == "" and dnd_sig != null and not dnd_sig.dropped_relics.is_empty():
			for dr_c: Dictionary in dnd_sig.dropped_relics:
				if (dr_c["pos"] as Vector2).distance_to(player_pos) < 88.0:
					ctx_prompt = "[E] 보스 유물 무기 [%s] 탈취 (12초 공격력 +65%%)" % str(dr_c.get("name", "전설 무기"))
					ctx_col = Color(1.0, 0.88, 0.36)
					break

	var radar_d: Dictionary = {}
	var can_ft: bool = false
	map_hover_idx = -1
	if mode == Mode.DUNGEON and cur_room_idx < rooms.size():
		var cur_r_hud: Dictionary = rooms[cur_room_idx]
		can_ft = bool(cur_r_hud["cleared"])
		if map_mode == 2:
			var vp_m: Vector2 = get_viewport().get_mouse_position()
			for ri_h: int in range(rooms.size()):
				var rm_h: Dictionary = rooms[ri_h]
				if bool(rm_h.get("requires_secret", false)) and not secret_route_unlocked:
					continue
				if not bool(rm_h["visited"]) and not stage_map_bought:
					continue
				var mp_h: Vector2 = rm_h["map_pos"] as Vector2
				var rc_h: Rect2 = Rect2(280.0 + mp_h.x * 180.0 - 67.0, 204.0 + mp_h.y * 124.0 - 33.0, 134.0, 66.0)
				if rc_h.has_point(vp_m):
					map_hover_idx = ri_h
					break
		var r_pillars: Array[Vector2] = []
		for pl_r: Dictionary in room_pillars:
			var pp_r: Vector2 = pl_r["pos"] as Vector2
			r_pillars.append(Vector2(clampf(pp_r.x / ROOM_W, 0.0, 1.0), clampf(pp_r.y / ROOM_H, 0.0, 1.0)))
		var r_enemies: Array[Dictionary] = []
		for en_r: Dictionary in enemies:
			var ep_r: Vector2 = en_r["pos"] as Vector2
			r_enemies.append({
				"p": Vector2(clampf(ep_r.x / ROOM_W, 0.0, 1.0), clampf(ep_r.y / ROOM_H, 0.0, 1.0)),
				"boss": bool(en_r["is_boss"]),
				"elite": str(en_r.get("affix", "")) != ""
			})
		var r_pois: Array[Dictionary] = []
		if not capture_ring.is_empty() and not bool(capture_ring["done"]):
			var crp_r: Vector2 = capture_ring["pos"] as Vector2
			r_pois.append({"p": Vector2(crp_r.x / ROOM_W, crp_r.y / ROOM_H), "col": Color(0.35, 0.96, 1.0), "kind": "ring"})
		if bool(cur_r_hud.get("has_chest", false)) and not bool(cur_r_hud.get("chest_opened", false)):
			var chp_r: Vector2 = cur_r_hud["chest_pos"] as Vector2
			r_pois.append({"p": Vector2(chp_r.x / ROOM_W, chp_r.y / ROOM_H), "col": Color(1.0, 0.86, 0.25), "kind": "dot"})
		if bool(cur_r_hud.get("has_book", false)) and not bool(cur_r_hud.get("book_opened", false)):
			var bkp_r: Vector2 = cur_r_hud["book_pos"] as Vector2
			r_pois.append({"p": Vector2(bkp_r.x / ROOM_W, bkp_r.y / ROOM_H), "col": Color(0.75, 0.48, 1.0), "kind": "dot"})
		if bool(cur_r_hud.get("has_shrine", false)) and not bool(cur_r_hud.get("shrine_used", false)):
			var shp_r: Vector2 = cur_r_hud["shrine_pos"] as Vector2
			r_pois.append({"p": Vector2(shp_r.x / ROOM_W, shp_r.y / ROOM_H), "col": Color(0.45, 0.96, 1.0), "kind": "dot"})
		for ld_r: Dictionary in loot_drops:
			var ldp: Vector2 = ld_r["pos"] as Vector2
			r_pois.append({"p": Vector2(ldp.x / ROOM_W, ldp.y / ROOM_H), "col": ld_r["col"] as Color, "kind": "dot"})
		if not corpse_carve.is_empty():
			var ccp_r: Vector2 = corpse_carve["pos"] as Vector2
			r_pois.append({"p": Vector2(ccp_r.x / ROOM_W, ccp_r.y / ROOM_H), "col": Color(1.0, 0.88, 0.28), "kind": "dot"})
		if bool(cur_r_hud["cleared"]):
			for ex_p: Dictionary in _get_room_exit_portals():
				var exp_pos: Vector2 = ex_p["pos"] as Vector2
				r_pois.append({"p": Vector2(clampf(exp_pos.x / ROOM_W, 0.02, 0.98), clampf(exp_pos.y / ROOM_H, 0.04, 0.96)), "col": ex_p["col"] as Color, "kind": "portal"})
		radar_d = {
			"layout": str(cur_r_hud.get("layout", "plaza")),
			"player": Vector2(clampf(player_pos.x / ROOM_W, 0.0, 1.0), clampf(player_pos.y / ROOM_H, 0.0, 1.0)),
			"aim": aim_dir,
			"doran": Vector2(clampf(doran_pos.x / ROOM_W, 0.0, 1.0), clampf(doran_pos.y / ROOM_H, 0.0, 1.0)),
			"pillars": r_pillars,
			"enemies": r_enemies,
			"pois": r_pois
		}

	var boss_intro_d: Dictionary = {}
	if mode == Mode.DUNGEON and boss_intro_timer > 0.0:
		var bi_st: Dictionary = GameState.get_stage_data(current_stage_idx + 1)
		var bi_tex: Texture2D = null
		if boss_anim_frames.has(current_stage_idx):
			var bf_intro: Array = boss_anim_frames[current_stage_idx] as Array
			if not bf_intro.is_empty():
				bi_tex = bf_intro[0] as Texture2D
		if bi_tex == null and current_stage_idx < boss_textures.size():
			bi_tex = boss_textures[current_stage_idx]
		var hp_tex: Texture2D = hero_portraits.get(hid, null) as Texture2D
		boss_intro_d = {
			"active": true,
			"prog": clampf(1.0 - boss_intro_timer / maxf(0.1, boss_intro_max), 0.0, 1.0),
			"hero_tex": hp_tex,
			"boss_tex": bi_tex,
			"hero_name": str(h["name"]),
			"hero_col": vis["w_col"] as Color,
			"boss_name": str(BOSS_SIZES[current_stage_idx]["name"]),
			"boss_title": str(bi_st.get("boss_title", "심연의 군주")),
			"boss_line": str(BOSS_SIZES[current_stage_idx]["line"])
		}

	var link_cutin_d: Dictionary = {}
	if link_cutin_t > 0.0:
		var lc_tex: Texture2D = hero_portraits.get(hid, null) as Texture2D
		link_cutin_d = {
			"active": true,
			"prog": clampf(1.0 - link_cutin_t / maxf(0.1, link_cutin_max), 0.0, 1.0),
			"hero_tex": lc_tex,
			"hero_name": str(h["name"]),
			"hero_col": vis["w_col"] as Color,
			"title": link_cutin_title,
			"dual": link_burst_dual
		}
	var blood_hud_lbl: String = ""
	if blood_timer > 0.0 and blood_type != "":
		blood_hud_lbl = "%s (%.0fs)" % [_get_blood_essence_label(), blood_timer]

	var mega_cutin_d: Dictionary = {}
	if not mega_cutin_state.is_empty():
		mega_cutin_d = {
			"prog": clampf(float(mega_cutin_state["t"]) / maxf(0.1, float(mega_cutin_state["dur"])), 0.0, 1.0),
			"title": str(mega_cutin_state.get("title", "")),
			"sub": str(mega_cutin_state.get("sub", "")),
			"col": mega_cutin_state.get("col", Color(1.0, 0.86, 0.32)) as Color,
			"tex": mega_cutin_state.get("tex", null),
			"is_boss": bool(mega_cutin_state.get("is_boss", false))
		}
	dnd_ring.sync_potion_count(GameState.potions, GameState.max_potions)
	var dnd_sel_e: Dictionary = dnd_ring.get_selected_entry()
	var dnd_is_en: bool = (SettingsManagerMod.language == "en")
	var dnd_ring_hud_d: Dictionary = {
		"name": str(dnd_sel_e.get("en" if dnd_is_en else "ko", "")),
		"count": int(dnd_sel_e.get("count", 0)),
		"col": dnd_sel_e.get("col", Color(0.95, 0.78, 0.34)) as Color,
		"page_tag": ("ITEMS" if dnd_is_en else "전술 아이템") if dnd_ring.ring_page == 0 else ("SPELLS" if dnd_is_en else "영창 마법")
	}
	var show_go_dnd: bool = (
		mode == Mode.DUNGEON
		and cur_room_idx >= 0
		and cur_room_idx < rooms.size()
		and bool(rooms[cur_room_idx].get("cleared", false))
		and str(rooms[cur_room_idx].get("type", "")) != "boss"
		and special_arena_mode == ""
	)
	hud_overlay.call("update_state", {
		"hp": int(roundf(float(h["hp"]))),
		"max_hp": int(roundf(float(h["max_hp"]))),
		"hurt_vignette": player_hurt_vignette,
		"hurt_dmg_val": last_hurt_dmg,
		"hurt_dmg_pop": last_hurt_pop_t,
		"combat_stance": combat_stance,
		"blood_text": blood_hud_lbl,
		"blood_ratio": clampf(blood_timer / 45.0, 0.0, 1.0),
		"blood_col": _get_blood_essence_color(),
		"link_gauge": link_gauge,
		"link_dual": _is_doran_active_in_room(),
		"link_cutin": link_cutin_d,
		"mega_cutin": mega_cutin_d,
		"stamina_ratio": stamina / maxf(1.0, max_stamina),
		"holy_ratio": holy_gauge / 100.0,
		"xp_ratio": clampf(float(GameState.xp) / maxf(1.0, float(GameState.xp_to_next)), 0.0, 1.0),
		"hero_name": str(h["name"]),
		"level": int(h["level"]),
		"sp": GameState.sp,
		"accent": vis["w_col"] as Color,
		"potions": GameState.potions,
		"max_potions": GameState.max_potions,
		"gold": GameState.gold,
		"q_cd": q_timer,
		"q_max_cd": float(h.get("q_cd", 5.5)),
		"dash_cd": roll_cd,
		"dash_max_cd": DASH_COOLDOWN,
		"is_guarding": is_guarding,
		"parry_active": is_guarding and parry_window > 0.0,
		"guard_flash": guard_hit_flash,
		"icon_potion": skill_icons.get("hud_potion", null),
		"icon_guard": skill_icons.get("guard_brink", null),
		"icon_dash": skill_icons.get("hud_dash", null),
		"icon_q": skill_icons.get("hero_" + hid, null),
		"location": loc,
		"combo_hits": hit_combo_count,
		"combo_dmg": int(roundf(hit_combo_damage)),
		"combo_ratio": clampf(hit_combo_timer / 2.8, 0.0, 1.0),
		"combo_pop": hit_combo_pop,
		"ritual_badges": r_badges,
		"auto_slots": auto_hud_slots,
		"shrine_text": s_txt,
		"shrine_ratio": clampf(shrine_buff_timer / 15.0, 0.0, 1.0),
		"shrine_col": s_col,
		"banner_text": area_banner_text,
		"banner_sub": area_banner_sub,
		"banner_alpha": b_alpha,
		"banner_col": area_banner_col,
		"diablo_map_open": (mode == Mode.DUNGEON and map_mode == 2),
		"corner_map_open": (mode == Mode.DUNGEON and map_mode == 1),
		"diablo_map_rooms": rooms,
		"diablo_map_cur": cur_room_idx,
		"diablo_map_secret": secret_route_unlocked,
		"diablo_map_bought": stage_map_bought,
		"diablo_map_shortcut": shortcut_gate_open,
		"diablo_map_stage_title": str(STAGE_INFO[current_stage_idx]["title"]),
		"diablo_map_stage_idx": current_stage_idx,
		"diablo_map_bg": stage_bg_texs[current_stage_idx] if current_stage_idx < stage_bg_texs.size() else null,
		"diablo_map_env": str(STAGE_INFO[current_stage_idx]["env_name"]),
		"diablo_map_lore": str(STAGE_INFO[current_stage_idx]["lore"]),
		"map_hover_idx": map_hover_idx,
		"can_fast_travel": can_ft,
		"radar_data": radar_d,
		"objective_title": obj_title,
		"objective_detail": obj_detail,
		"run_time_str": r_time_str,
		"spirit_gauge": spirit_gauge,
		"phantom_ratio": clampf(phantom_timer / (15.0 if true_seventh_active else 9.0), 0.0, 1.0),
		"true_seventh": true_seventh_active,
		"context_prompt": ctx_prompt,
		"context_col": ctx_col,
		"onboarding_hints": _build_onboarding_hints(),
		"dnd_ring_hud": dnd_ring_hud_d,
		"dnd_sig_hud": dnd_sig.build_hud_state(hero_portraits, dnd_is_en),
		"mega_crush_cd": dnd_action.mega_crush_cd,
		"show_go_arrow": show_go_dnd,
		"boss_intro": boss_intro_d,
		"lord_mode": ({
			"active": true,
			"boss_name": "황금 면사포의 군주 — " + str(h["name"]),
			"hp_cur": int(roundf(GameState.hp)),
			"hp_max": int(roundf(GameState.max_hp)),
			"hp_ratio": clampf(GameState.hp / maxf(1.0, GameState.max_hp), 0.0, 1.0),
			"round": lord_defense_round,
			"fog_delay": lord_fog_delay,
			"challengers": enemies.size(),
			"kneeling": lord_kneel_taunt
		} if (mode == Mode.DUNGEON and special_arena_mode == "lord_defense") else {}),
		"wipe_t": clampf(screen_wipe_t / 0.56, 0.0, 1.0),
		"wipe_col": screen_wipe_col,
		"ach_toast": AchievementI18nMod.get_active_toast_hud(),
		"hud_keys_hint": AchievementI18nMod.tr_ui("hud_keys"),
		"quest_chapter": str(_get_story_objective().get("chapter", "")),
		"quest_objective": str(_get_story_objective().get("objective", "")),
		"story_dialogue": ({
			"active": true,
			"speaker": str(story_queue[story_idx].get("speaker", "")),
			"role": str(story_queue[story_idx].get("role", "")),
			"text": str(story_queue[story_idx].get("text", "")),
			"col": story_queue[story_idx].get("col", Color(1.0, 0.84, 0.38)) as Color,
			"portrait": _resolve_story_portrait(str(story_queue[story_idx].get("portrait", ""))),
			"vis_chars": int(floor(story_beat_t * 42.0)),
			"elapsed": story_beat_t,
			"idx": story_idx,
			"total": story_queue.size()
		} if (boss_intro_timer <= 0.0 and not story_queue.is_empty() and story_idx < story_queue.size()) else {})
	}, dt)

func _update_floor_sign_hint() -> void:
	var signs: Array[Dictionary] = _get_floor_signs()
	var found: String = ""
	for s: Dictionary in signs:
		if player_pos.distance_to(s["pos"] as Vector2) < 58.0:
			found = str(s["msg"])
			break
	sign_label.visible = found != ""
	sign_label.text = found

func _get_floor_signs() -> Array[Dictionary]:
	# 하단 HUD 링크 오의와 겹치던 구버전 안내 문구 제거 -> 상단 스마트 온보딩 키캡 스트립으로 일원화!
	return []

func _draw_cinematic_wipe() -> void:
	if screen_wipe_t <= 0.0:
		return
	var wt: float = clampf(screen_wipe_t / 0.56, 0.0, 1.0)
	var ease_w: float = clampf(wt * wt * (3.0 - 2.0 * wt), 0.0, 1.0)
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.014, 0.010, 0.020, 0.86 * ease_w))

func _draw() -> void:
	var font: Font = ui_font if ui_font != null else ThemeDB.fallback_font
	var tfont: Font = title_font if title_font != null else font
	if mode == Mode.ENDING:
		_draw_ending(tfont)
		_draw_cinematic_wipe()
		return
	if mode == Mode.TITLE:
		_draw_title(tfont)
		_draw_cinematic_wipe()
		return
	if mode == Mode.PROLOGUE:
		_draw_prologue(tfont)
		_draw_cinematic_wipe()
		return
	if mode == Mode.HERO_SELECT:
		_draw_hero_select(font)
		_draw_cinematic_wipe()
		return
	if mode == Mode.TAVERN:
		_draw_tavern(font)
		_draw_floor_zones()
		_draw_q_aim_telegraph()
		_draw_dust_particles()
		_draw_dash_ghosts()
		_draw_player_hero()
		_draw_skill_constructs()
		_draw_player_projectiles()
		_draw_fx_and_texts(font)
		dnd_ring.draw_world_ring(self, player_pos + Vector2(0.0, -16.0 - dnd_action.z), font, title_font if title_font != null else font, anim_clock, SettingsManagerMod.language == "en")
	else:
		_draw_dungeon_floor_and_props(font)
		_draw_floor_zones()
		_draw_xp_gems()
		_draw_loot_drops(font)
		_draw_q_aim_telegraph()
		_draw_dust_particles()
		_draw_dash_ghosts()
		_draw_ysorted_dungeon_entities(font)
		_draw_skill_constructs()
		_draw_dungeon_projectiles_and_weather()
		_draw_ember_lighting()
		_draw_clash(font)
		_draw_fx_and_texts(font)
		dnd_mouse.draw_world_overlays(self, get_global_mouse_position(), enemies, font, anim_clock, SettingsManagerMod.language == "en")
		dnd_sig.draw_world(self, hero_textures, enemies, font, anim_clock, SettingsManagerMod.language == "en")
		dnd_ring.draw_world_ring(self, player_pos + Vector2(0.0, -16.0 - dnd_action.z), font, title_font if title_font != null else font, anim_clock, SettingsManagerMod.language == "en")
		if room_fade_alpha > 0.01:
			draw_rect(Rect2(-420.0, -420.0, ROOM_W + 840.0, ROOM_H + 840.0), Color(0.015, 0.012, 0.024, clampf(room_fade_alpha, 0.0, 1.0)))

func _draw_world_organic_flame(base_p: Vector2, w: float, h: float, phase: float, is_royal: bool, alpha: float = 1.0) -> void:
	if w < 1.2 or h < 3.0 or alpha <= 0.01:
		return
	var gc: Color = Color(1.0, 0.78, 0.24, 0.22 * alpha) if is_royal else Color(1.0, 0.38, 0.10, 0.20 * alpha)
	draw_circle(base_p + Vector2(0.0, -h * 0.38), w * 2.1, gc)
	var farr: Array[Texture2D] = vfx_flames_gold if is_royal else vfx_flames
	if not farr.is_empty():
		var fidx: int = int(floor(anim_clock * 9.5 + phase * 1.4)) % farr.size()
		var fw: float = w * 2.55
		var fh: float = h * 1.25
		draw_texture_rect(farr[fidx], Rect2(base_p.x - fw * 0.5, base_p.y - fh + 3.0, fw, fh), false, Color(1.0, 1.0, 1.0, alpha))
		return
	var sw_sc: float = minf(1.0, w / 8.0)
	var sw1: float = sin(anim_clock * 9.5 + phase) * sw_sc
	var sw2: float = cos(anim_clock * 13.0 + phase * 1.4) * sw_sc
	var hh: float = h * (0.90 + sw1 * 0.12)
	var o_pts: PackedVector2Array = PackedVector2Array([
		base_p + Vector2(-w * 0.42, 0.0), base_p + Vector2(-w * 0.96, -hh * 0.24),
		base_p + Vector2(-w * 0.80 + sw2 * 1.6, -hh * 0.54), base_p + Vector2(-w * 0.32 + sw1 * 2.2, -hh * 0.80),
		base_p + Vector2(sw1 * 3.8, -hh * 1.08), base_p + Vector2(w * 0.32 + sw2 * 2.0, -hh * 0.78),
		base_p + Vector2(w * 0.80 + sw1 * 1.4, -hh * 0.52), base_p + Vector2(w * 0.96, -hh * 0.22),
		base_p + Vector2(w * 0.42, 0.0)
	])
	draw_colored_polygon(o_pts, Color(1.0, 0.54, 0.10, 0.94 * alpha) if is_royal else Color(0.96, 0.24, 0.06, 0.94 * alpha))
	var m_pts: PackedVector2Array = PackedVector2Array([
		base_p + Vector2(-w * 0.28, 0.0), base_p + Vector2(-w * 0.58, -hh * 0.26),
		base_p + Vector2(sw2 * 2.2, -hh * 0.78), base_p + Vector2(w * 0.58, -hh * 0.26), base_p + Vector2(w * 0.28, 0.0)
	])
	draw_colored_polygon(m_pts, Color(1.0, 0.88, 0.34, 0.96 * alpha) if is_royal else Color(1.0, 0.66, 0.16, 0.96 * alpha))
	var c_pts: PackedVector2Array = PackedVector2Array([
		base_p + Vector2(-w * 0.24, -hh * 0.10), base_p + Vector2(sw1 * 1.0, -hh * 0.46),
		base_p + Vector2(w * 0.24, -hh * 0.10), base_p + Vector2(0.0, -1.0)
	])
	draw_colored_polygon(c_pts, Color(1.0, 0.99, 0.88, 0.98 * alpha))

func _draw_tapered_crescent(ctr: Vector2, rad: float, a0: float, a1: float, thick: float, col_out: Color, col_in: Color) -> void:
	# 평면 선형 호(draw_arc) 탈피 -> 끝이 날카롭게 좁아지는 진짜 다층 검기 초승달 리본!
	var steps: int = 16
	var outer_p: PackedVector2Array = PackedVector2Array()
	var inner_p: PackedVector2Array = PackedVector2Array()
	for si: int in range(steps + 1):
		var f: float = float(si) / float(steps)
		var ang: float = lerpf(a0, a1, f)
		var env: float = sin(f * PI)
		var dir_v: Vector2 = Vector2(cos(ang), sin(ang))
		outer_p.append(ctr + dir_v * (rad + thick * env * 0.65))
		inner_p.append(ctr + dir_v * (rad - thick * env * 0.55))
	var poly: PackedVector2Array = PackedVector2Array()
	for p_o: Vector2 in outer_p:
		poly.append(p_o)
	for ri: int in range(inner_p.size() - 1, -1, -1):
		poly.append(inner_p[ri])
	if poly.size() >= 6:
		draw_colored_polygon(poly, col_out)
	var hi_poly: PackedVector2Array = PackedVector2Array()
	for si2: int in range(steps + 1):
		var f2: float = float(si2) / float(steps)
		var ang2: float = lerpf(a0, a1, f2)
		var env2: float = sin(f2 * PI)
		var dir_v2: Vector2 = Vector2(cos(ang2), sin(ang2))
		hi_poly.append(ctr + dir_v2 * (rad + thick * env2 * 0.28))
	for si3: int in range(steps, -1, -1):
		var f3: float = float(si3) / float(steps)
		var ang3: float = lerpf(a0, a1, f3)
		var env3: float = sin(f3 * PI)
		var dir_v3: Vector2 = Vector2(cos(ang3), sin(ang3))
		hi_poly.append(ctr + dir_v3 * (rad - thick * env3 * 0.18))
	if hi_poly.size() >= 6:
		draw_colored_polygon(hi_poly, col_in)

func _draw_title(font: Font) -> void:
	var tfont: Font = title_font if title_font != null else font
	# 0) 게임 최초 실행 시 AAA 프레스티지 시네마틱 스튜디오 부트 인트로 (엘든 링 × 클레르 옵스퀴르 감성!)
	if not title_boot_done:
		draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.016, 0.014, 0.022))
		var ba: float = clampf(title_boot_t / 0.65, 0.0, 1.0) * clampf((3.15 - title_boot_t) / 0.55, 0.0, 1.0)
		var ease_sc: float = lerpf(0.92, 1.02, clampf(title_boot_t / 3.0, 0.0, 1.0))
		var bctr: Vector2 = Vector2(640.0, 276.0)
		# 배경 회전 고해상도 앤틱 골드 룬 서클 (은은하고 깊이감 있게!)
		if vfx_textures.has("magic_circle"):
			draw_set_transform(bctr, title_boot_t * 0.14, Vector2(ease_sc, ease_sc))
			draw_texture_rect(vfx_textures["magic_circle"] as Texture2D, Rect2(-186.0, -186.0, 372.0, 372.0), false, Color(1.0, 0.88, 0.56, 0.34 * ba))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# 중앙 고해상도 단조 황금 스튜디오 엠블럼 (깨짐·보라 원·어설픈 촛불 완전 제거!)
		if studio_emblem_tex != null:
			var esz: float = 286.0 * ease_sc
			draw_texture_rect(studio_emblem_tex, Rect2(bctr - Vector2(esz * 0.5, esz * 0.5), Vector2(esz, esz)), false, Color(1.0, 0.98, 0.92, ba))
		# 외곽 상단에만 은은하게 떠오르는 미세 금빛 먼지 (문구와 겹치지 않도록 분리!)
		for sp_b: int in range(14):
			var spt_b: float = fmod(title_boot_t * (0.22 + float(sp_b % 4) * 0.06) + float(sp_b) * 0.17, 1.0)
			var is_left_s: bool = (sp_b % 2 == 0)
			var spx_b: float = (90.0 + float((sp_b * 79) % 280)) if is_left_s else (910.0 + float((sp_b * 83) % 280))
			var spy_b: float = 520.0 - spt_b * 400.0
			draw_circle(Vector2(spx_b, spy_b), (1.0 - spt_b) * 2.0 + 0.6, Color(1.0, 0.84, 0.44, (1.0 - spt_b) * 0.52 * ba))
		# 중앙 다이아몬드 문장이 들어간 정제된 황금 헤어라인 구분선
		var rule_a: float = clampf((title_boot_t - 0.25) / 0.55, 0.0, 1.0) * ba
		var rule_w: float = lerpf(80.0, 420.0, clampf(title_boot_t / 0.85, 0.0, 1.0))
		draw_line(Vector2(640.0 - rule_w, 464.0), Vector2(628.0, 464.0), Color(0.86, 0.70, 0.34, 0.52 * rule_a), 1.1)
		draw_line(Vector2(652.0, 464.0), Vector2(640.0 + rule_w, 464.0), Color(0.86, 0.70, 0.34, 0.52 * rule_a), 1.1)
		var dia_b: PackedVector2Array = PackedVector2Array([
			Vector2(640.0, 459.5), Vector2(644.5, 464.0), Vector2(640.0, 468.5), Vector2(635.5, 464.0)
		])
		draw_colored_polygon(dia_b, Color(1.0, 0.86, 0.44, 0.88 * rule_a))
		# 프레스티지 타이포그래피
		var txt_a: float = clampf((title_boot_t - 0.35) / 0.55, 0.0, 1.0) * ba
		draw_string(font, Vector2(0.0, 496.0), "S E V E N T H   E M B E R   S T U D I O", HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 12, Color(0.84, 0.74, 0.48, 0.88 * txt_a))
		draw_string_outline(tfont, Vector2(0.0, 544.0), "잿빛이 식기 전에, 일곱 번째 불씨를 밝혀라", HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 26, 4, Color(0.01, 0.01, 0.015, 0.92 * txt_a))
		draw_string(tfont, Vector2(0.0, 544.0), "잿빛이 식기 전에, 일곱 번째 불씨를 밝혀라", HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 26, Color(0.98, 0.94, 0.82, txt_a))
		draw_string(font, Vector2(0.0, 678.0), "SKIP  [클릭 / SPACE]", HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 10, Color(0.56, 0.55, 0.64, 0.62 * ba))
		return

	# 1) 일체형 다크 판타지 풀-블리드 시네마틱 타이틀 (절단선·세로 밴딩 제거, 7영웅·등불 기사·적룡 전면 개방!)
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.02, 0.015, 0.03))
	if title_cover_tex != null:
		# 1.08배 완만한 호흡 줌 + 미세 마우스 패럴랙스 (우하단 모서리 깔끔하게 크롭, 7인 영웅과 적룡 전원 노출)
		var z: float = 1.08 + sin(title_clock * 0.28) * 0.014
		var sz: Vector2 = Vector2(1280.0, 720.0) * z
		var par_bg: Vector2 = -title_mouse_norm * 10.0
		var pos: Vector2 = Vector2(616.0, 344.0) - sz * 0.5 + par_bg
		draw_texture_rect(title_cover_tex, Rect2(pos, sz), false)

	# GPU 부드러운 대기 그라데이션 (세로 줄무늬 밴딩 ZERO! 좌상단 하늘 & 하단 전경만 은은히 눌러 가독성 확보)
	if title_grad_left != null:
		draw_texture_rect(title_grad_left, Rect2(0.0, 0.0, 560.0, 720.0), false)
	if title_grad_bottom != null:
		draw_texture_rect(title_grad_bottom, Rect2(0.0, 450.0, 1280.0, 270.0), false)

	# 화산 불티 + 대각선 잿빛 빗줄기 + 바람에 흩날리는 불꽃 꽃잎 (다크 판타지 명작 타이틀 대기 연출!)
	for rn_t: int in range(28):
		var rp_t: float = fmod(title_clock * (1.25 + float(rn_t % 4) * 0.22) + float(rn_t) * 0.19, 1.0)
		var rx_t: float = fmod(float(rn_t * 149) + rp_t * -180.0 + 1440.0, 1440.0) - 80.0
		var ry_t: float = lerpf(-30.0, 750.0, rp_t)
		draw_line(Vector2(rx_t, ry_t), Vector2(rx_t - 9.0, ry_t + 26.0), Color(0.74, 0.80, 0.92, 0.14), 1.1)
	for e: Dictionary in embers:
		var ep_t: Vector2 = (e["pos"] as Vector2) + title_mouse_norm * 14.0
		var esz: float = float(e["sz"])
		draw_circle(ep_t, esz * 2.6, Color(1.0, 0.42, 0.14, 0.16))
		draw_circle(ep_t, esz * 0.90, Color(1.0, 0.80, 0.38, 0.78))
	for pi_t: int in range(14):
		var p_prog: float = fmod(title_clock * (0.09 + float(pi_t % 4) * 0.025) + float(pi_t) * 0.137, 1.0)
		var px_t: float = lerpf(-40.0, 1320.0, p_prog)
		var py_t: float = 120.0 + float((pi_t * 53) % 520) + sin(title_clock * 2.2 + float(pi_t)) * 28.0
		var p_ang: float = title_clock * 2.4 + float(pi_t)
		var dir_p: Vector2 = Vector2(cos(p_ang), sin(p_ang)) * 5.5
		draw_line(Vector2(px_t, py_t) - dir_p, Vector2(px_t, py_t) + dir_p, Color(1.0, 0.46, 0.22, 0.56), 2.4)

	# 좌상단 열린 밤하늘 위 일체형 금박 명조 타이틀 로고 (부드러운 다층 성화 광채 + NotoSerifKR Bold!)
	var glow_p: float = 0.92 + sin(title_clock * 2.0) * 0.08
	draw_circle(Vector2(215.0, 144.0), 175.0, Color(1.0, 0.46, 0.14, 0.025 * glow_p))
	draw_circle(Vector2(215.0, 144.0), 125.0, Color(1.0, 0.56, 0.18, 0.032 * glow_p))
	draw_circle(Vector2(215.0, 144.0), 82.0, Color(1.0, 0.70, 0.28, 0.036 * glow_p))
	draw_string_outline(font, Vector2(70.0, 102.0), "THE SEVENTH EMBER", HORIZONTAL_ALIGNMENT_LEFT, 420.0, 12, 3, Color(0.02, 0.01, 0.02, 0.92))
	draw_string(font, Vector2(70.0, 102.0), "THE SEVENTH EMBER", HORIZONTAL_ALIGNMENT_LEFT, 420.0, 12, Color(0.92, 0.78, 0.52, 0.94))

	draw_string_outline(tfont, Vector2(68.0, 158.0), "일곱 번째 불씨", HORIZONTAL_ALIGNMENT_LEFT, 520.0, 52, 8, Color(0.03, 0.012, 0.018, 0.96))
	draw_string(tfont, Vector2(68.0, 158.0), "일곱 번째 불씨", HORIZONTAL_ALIGNMENT_LEFT, 520.0, 52, Color(1.0 * glow_p, 0.90 * glow_p, 0.66))

	# 가느다란 단조 금빛 검날 구분선 + 중앙 작은 마름모 문장
	draw_line(Vector2(68.0, 178.0), Vector2(378.0, 178.0), Color(0.88, 0.66, 0.30, 0.72), 1.6)
	draw_line(Vector2(68.0, 181.0), Vector2(246.0, 181.0), Color(0.96, 0.42, 0.20, 0.50), 1.0)
	var dm_t: PackedVector2Array = PackedVector2Array([
		Vector2(386.0, 173.0), Vector2(391.0, 178.0), Vector2(386.0, 183.0), Vector2(381.0, 178.0)
	])
	draw_colored_polygon(dm_t, Color(1.0, 0.84, 0.44, 0.90))

	draw_string_outline(font, Vector2(70.0, 204.0), "잿빛 심연의 봉인  ·  7인의 계승자", HORIZONTAL_ALIGNMENT_LEFT, 420.0, 14, 3, Color(0.02, 0.01, 0.02, 0.90))
	draw_string(font, Vector2(70.0, 204.0), "잿빛 심연의 봉인  ·  7인의 계승자", HORIZONTAL_ALIGNMENT_LEFT, 420.0, 14, Color(0.84, 0.82, 0.78, 0.90))

	# 2) Press Any Key 점화 게이트 (최초 타이틀 진입 시 일러스트 전면 감상 -> 아무 키/클릭으로 불씨 점화!)
	if not title_menu_unlocked:
		var pulse_k: float = 0.55 + 0.45 * sin(title_clock * 3.4)
		var bar_r: Rect2 = Rect2(370.0, 578.0, 540.0, 44.0)
		draw_rect(bar_r, Color(0.03, 0.02, 0.04, 0.62))
		draw_line(Vector2(380.0, 578.0), Vector2(900.0, 578.0), Color(0.96, 0.76, 0.34, 0.48 + 0.35 * pulse_k), 1.4)
		draw_line(Vector2(380.0, 622.0), Vector2(900.0, 622.0), Color(0.96, 0.76, 0.34, 0.48 + 0.35 * pulse_k), 1.4)
		draw_string_outline(tfont, Vector2(0.0, 608.0), "아무 키나 누르거나 클릭하여 시작", HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 18, 4, Color(0.02, 0.01, 0.02, 0.92))
		draw_string(tfont, Vector2(0.0, 608.0), "아무 키나 누르거나 클릭하여 시작", HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 18, Color(1.0, 0.92, 0.64, 0.62 + 0.38 * pulse_k))
		draw_string(font, Vector2(0.0, 648.0), "PRESS ANY KEY TO IGNITE THE SEVENTH EMBER", HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 11, Color(0.82, 0.76, 0.64, 0.65))
		return

	# 점화 충격파 플래시 (메뉴 해금 직후 0.72초간 화염 파동 확산)
	if title_ignition_t > 0.0:
		var ig_p: float = 1.0 - (title_ignition_t / 0.72)
		var ig_a: float = clampf(title_ignition_t / 0.72, 0.0, 1.0)
		draw_arc(Vector2(214.0, 574.0), 40.0 + ig_p * 420.0, 0.0, TAU, 48, Color(1.0, 0.80, 0.34, 0.62 * ig_a), 3.6 * ig_a)
		draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(1.0, 0.72, 0.28, 0.14 * ig_a))

	# 호버된 버튼 좌측의 절제된 불씨 마커 (새 원정 / 이어받기 / 군주 연전 3버튼 모두 추적!)
	if title_hovered_btn >= 0:
		var hy: float = 514.0 if title_hovered_btn == 0 else (568.0 if title_hovered_btn == 1 else 622.0)
		var mk: PackedVector2Array = PackedVector2Array([
			Vector2(54.0, hy - 5.5), Vector2(61.0, hy), Vector2(54.0, hy + 5.5), Vector2(47.0, hy)
		])
		draw_colored_polygon(mk, Color(1.0, 0.82, 0.38, 0.96))

	# 하단 우측 미니멀 조작 안내
	draw_string_outline(font, Vector2(760.0, 696.0), "BGM 음량 [ / ]  ·  음소거 M  ·  Enter 시작  ·  v1.0", HORIZONTAL_ALIGNMENT_RIGHT, 464.0, 12, 3, Color(0.02, 0.01, 0.02, 0.88))
	draw_string(font, Vector2(760.0, 696.0), "BGM 음량 [ / ]  ·  음소거 M  ·  Enter 시작  ·  v1.0", HORIZONTAL_ALIGNMENT_RIGHT, 464.0, 12, Color(0.74, 0.74, 0.78, 0.82))

func _draw_ending(font: Font) -> void:
	# ST5 고대 적룡왕 이그니스 토벌 — 진엔딩 여명 시네마틱 & 7영웅 고유 에필로그!
	var tfont_e: Font = title_font if title_font != null else font
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.03, 0.02, 0.04))
	var ebg: Texture2D = ending_dawn_tex if ending_dawn_tex != null else (title_cover_tex if title_cover_tex != null else title_art_tex)
	if ebg != null:
		var ez: float = 1.0 + minf(0.06, ending_clock * 0.008)
		var esz: Vector2 = Vector2(1280.0, 720.0) * ez
		draw_texture_rect(ebg, Rect2(Vector2(640.0, 360.0) - esz * 0.5, esz), false, Color(0.95, 0.92, 0.88, 0.92))
	# 상단·하단 시네마틱 그라데이션 비네팅 (중앙 여명 일러스트와 7영웅 실루엣이 선명하게 보이도록!)
	draw_rect(Rect2(0.0, 0.0, 1280.0, 132.0), Color(0.02, 0.015, 0.03, 0.72))
	draw_rect(Rect2(0.0, 412.0, 1280.0, 308.0), Color(0.02, 0.015, 0.03, 0.84))
	for e: Dictionary in embers:
		draw_circle(e["pos"] as Vector2, float(e["sz"]) * 1.25, Color(1.0, 0.80, 0.34, 0.84))

	var fa: float = clampf(ending_clock / 1.0, 0.0, 1.0)
	var is_en: bool = (AchievementI18nMod.lang == "en")
	var hdr_t: String = "THE SEVENTH EMBER HAS ENDED THE DARKNESS" if is_en else "일곱 번째 불씨가 어둠을 끝냈습니다"
	var sub_t: String = "The five-hundred-year volcanic seal is purified, and dawn returns to the realm." if is_en else "오백 년의 화산 봉인이 정화되고, 먼저 떠난 영웅들의 넋 위로 찬란한 여명이 떠오릅니다."
	draw_string_outline(tfont_e, Vector2(0.0, 62.0), hdr_t, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 30, 6, Color(0.02, 0.01, 0.02, 0.96 * fa))
	draw_string(tfont_e, Vector2(0.0, 62.0), hdr_t, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 30, Color(1.0, 0.92, 0.54, fa))
	draw_string_outline(font, Vector2(0.0, 96.0), sub_t, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 15, 3, Color(0.02, 0.01, 0.02, 0.92 * fa))
	draw_string(font, Vector2(0.0, 96.0), sub_t, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 15, Color(0.96, 0.94, 0.88, fa))

	var box: Rect2 = Rect2(140.0, 424.0, 1000.0, 206.0)
	draw_rect(box, Color(0.04, 0.032, 0.058, 0.92 * fa))
	draw_line(Vector2(box.position.x, box.position.y), Vector2(box.position.x + box.size.x, box.position.y), Color(1.0, 0.84, 0.36, 0.95 * fa), 2.2)
	draw_rect(box, Color(0.76, 0.60, 0.28, 0.65 * fa), false, 1.4)
	var hid_e: String = _get_hero_id()
	var ep_d: Dictionary = BossPhase2DirectorMod.get_hero_epilogue(hid_e, AchievementI18nMod.lang)
	if hero_portraits.has(hid_e):
		var pr_e: Rect2 = Rect2(166.0, 444.0, 140.0, 166.0)
		draw_texture_rect(hero_portraits[hid_e] as Texture2D, pr_e, false, Color(1.0, 1.0, 1.0, fa))
		draw_rect(pr_e, Color(1.0, 0.84, 0.38, fa), false, 2.0)
	var mins_e: int = int(floor(run_elapsed_sec / 60.0))
	var secs_e: int = int(floor(run_elapsed_sec)) % 60
	var ach_cnt: int = AchievementI18nMod.get_unlocked_count()
	var ach_tot: int = AchievementI18nMod.get_total_count()
	draw_string(tfont_e, Vector2(334.0, 466.0), "%s  (Lv.%d)" % [str(ep_d["title"]), GameState.level], HORIZONTAL_ALIGNMENT_LEFT, 780.0, 20, Color(1.0, 0.94, 0.62, fa))
	draw_string(font, Vector2(334.0, 496.0), str(ep_d["quote"]), HORIZONTAL_ALIGNMENT_LEFT, 780.0, 15, Color(0.96, 0.94, 0.90, fa))
	draw_line(Vector2(334.0, 514.0), Vector2(1110.0, 514.0), Color(0.76, 0.60, 0.28, 0.45 * fa), 1.2)
	draw_string(font, Vector2(334.0, 542.0), "클리어 %02d:%02d   ·   토벌 %d   ·   최대 %d HIT   ·   전설 단조 %d종   ·   업적 %d/%d" % [mins_e, secs_e, GameState.total_kills, GameState.best_combo, GameState.forged_items.size(), ach_cnt, ach_tot], HORIZONTAL_ALIGNMENT_LEFT, 780.0, 14, Color(0.92, 0.90, 0.84, fa))
	draw_string(font, Vector2(334.0, 574.0), "등불 기사 도란: \"그대와 함께 걸을 수 있어 영광이었소. 이제 [서약의 비석]에서 심연의 승천(NG+1~5)이 열렸소.\"", HORIZONTAL_ALIGNMENT_LEFT, 780.0, 13, Color(1.0, 0.86, 0.46, fa))
	draw_string(font, Vector2(334.0, 604.0), "THE SEVENTH EMBER  ·  THANK YOU FOR PLAYING", HORIZONTAL_ALIGNMENT_LEFT, 780.0, 12, Color(0.76, 0.78, 0.86, fa))

	var btn_e: Rect2 = Rect2(460.0, 646.0, 360.0, 50.0)
	draw_rect(btn_e, Color(0.36, 0.24, 0.10, 0.96) if ending_btn_hovered else Color(0.22, 0.14, 0.08, 0.94))
	draw_rect(btn_e, Color(1.0, 0.88, 0.42, 1.0) if ending_btn_hovered else Color(0.86, 0.66, 0.28, 0.92), false, 2.2)
	var btn_e_txt: String = "RETURN TO TAVERN  [Enter]" if is_en else "여명의 선술집으로 귀환  [Enter]"
	draw_string(font, btn_e.position + Vector2(0.0, 31.0), btn_e_txt, HORIZONTAL_ALIGNMENT_CENTER, btn_e.size.x, 16, Color(1.0, 0.96, 0.76))

func _draw_prologue(font: Font) -> void:
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.03, 0.02, 0.04))
	var slide_tex: Texture2D = title_art_tex
	if prologue_idx == 1:
		if prologue2_tex != null:
			slide_tex = prologue2_tex
		elif stage_bg_texs.size() > 1 and stage_bg_texs[1] != null:
			slide_tex = stage_bg_texs[1]
	elif prologue_idx == 2:
		if prologue3_tex != null:
			slide_tex = prologue3_tex
		elif stage_bg_texs.size() > 2 and stage_bg_texs[2] != null:
			slide_tex = stage_bg_texs[2]
	elif prologue_idx == 3:
		if prologue4_tex != null:
			slide_tex = prologue4_tex
		elif tavern_bg_tex != null:
			slide_tex = tavern_bg_tex

	var fade: float = clampf(prologue_clock / 0.45, 0.0, 1.0)
	var shake_p: Vector2 = Vector2.ZERO
	if prologue_idx == 0 and prologue_clock < 0.65:
		var sp_amt: float = (1.0 - prologue_clock / 0.65) * 7.5
		shake_p = Vector2(sin(prologue_clock * 65.0) * sp_amt, cos(prologue_clock * 52.0) * sp_amt)
	if slide_tex != null:
		var z: float = 1.02 + minf(0.09, prologue_clock * 0.017)
		var pan_x: float = (prologue_clock - 2.5) * (10.0 if (prologue_idx % 2 == 0) else -10.0)
		var sz: Vector2 = Vector2(1280.0, 560.0) * z
		var pos: Vector2 = Vector2(640.0 + pan_x, 315.0) - sz * 0.5 + shake_p
		draw_texture_rect(slide_tex, Rect2(pos, sz), false, Color(1.0, 1.0, 1.0, 0.30 + 0.70 * fade))

	# A안 다크 시네마틱 슬라이드별 전용 분위기 연출 (0:봉인 균열 / 1:붉은 결계 / 2:다섯 군주 인장 / 3:여명의 7영웅)
	if prologue_idx == 0 and prologue_clock < 1.35:
		var fa0: float = clampf(1.0 - prologue_clock / 1.35, 0.0, 1.0)
		var crack: PackedVector2Array = PackedVector2Array([
			Vector2(560.0, 70.0), Vector2(620.0, 185.0), Vector2(590.0, 295.0),
			Vector2(675.0, 410.0), Vector2(640.0, 540.0)
		])
		draw_polyline(crack, Color(1.0, 0.20, 0.14, 0.62 * fa0), 16.0)
		draw_polyline(crack, Color(1.0, 0.92, 0.68, 0.96 * fa0), 3.6)
	elif prologue_idx == 1:
		var b_pulse: float = 0.72 + sin(prologue_clock * 3.8) * 0.22
		draw_arc(Vector2(640.0, 310.0), 175.0, prologue_clock * 0.35, prologue_clock * 0.35 + PI * 1.6, 48, Color(1.0, 0.22, 0.24, 0.42 * b_pulse), 3.4)
		draw_arc(Vector2(640.0, 310.0), 148.0, -prologue_clock * 0.48, -prologue_clock * 0.48 + PI * 1.4, 40, Color(0.95, 0.64, 0.30, 0.32 * b_pulse), 1.8)
	elif prologue_idx == 2:
		var lord_tags: Array[String] = ["I. 그롬", "II. 리치 로드", "III. 다크로드", "IV. 와이번", "V. 이그니스"]
		for li_p: int in range(5):
			var la_p: float = clampf((prologue_clock - 0.15 - float(li_p) * 0.16) * 2.4, 0.0, 0.92)
			if la_p > 0.01:
				var lx_p: float = 240.0 + float(li_p) * 200.0
				var lc_p: Vector2 = Vector2(lx_p, 114.0)
				var d_lord: PackedVector2Array = PackedVector2Array([
					lc_p + Vector2(0.0, -14.0), lc_p + Vector2(14.0, 0.0), lc_p + Vector2(0.0, 14.0), lc_p + Vector2(-14.0, 0.0)
				])
				draw_colored_polygon(d_lord, Color(0.14, 0.03, 0.04, 0.88 * la_p))
				draw_polyline(PackedVector2Array([d_lord[0], d_lord[1], d_lord[2], d_lord[3], d_lord[0]]), Color(1.0, 0.30, 0.22, 0.95 * la_p), 2.0)
				draw_string(font, Vector2(lx_p - 60.0, 144.0), lord_tags[li_p], HORIZONTAL_ALIGNMENT_CENTER, 120.0, 11, Color(1.0, 0.86, 0.62, la_p))
	elif prologue_idx == 3:
		var p_cnt: int = GameState.HERO_ORDER.size()
		for hi_p: int in range(p_cnt):
			var phid: String = GameState.HERO_ORDER[hi_p]
			var show_a: float = clampf((prologue_clock - 0.15 - float(hi_p) * 0.12) * 2.5, 0.0, 0.88)
			if show_a > 0.01 and hero_portraits.has(phid):
				var px_p: float = 210.0 + float(hi_p) * 126.0
				var pr_p: Rect2 = Rect2(px_p, 84.0, 108.0, 128.0)
				draw_rect(pr_p, Color(0.03, 0.025, 0.05, 0.82 * show_a))
				draw_texture_rect(hero_portraits[phid] as Texture2D, pr_p, false, Color(1.0, 1.0, 1.0, show_a))
				draw_rect(pr_p, Color(0.92, 0.72, 0.32, 0.85 * show_a), false, 1.6)

	# 사선 칼날 와이프 전환 (슬라이드 시작 0.38초간 화면을 대각선으로 가르고 열림!)
	if prologue_clock < 0.38:
		var wp_t: float = 1.0 - (prologue_clock / 0.38)
		var cut_x: float = lerpf(1278.0, -140.0, 1.0 - wp_t)
		var cut_x_top: float = minf(cut_x, 1278.0)
		var cut_x_bot: float = minf(cut_x - 220.0, 1278.0)
		var wipe_poly: PackedVector2Array = PackedVector2Array([
			Vector2(cut_x_top, 0.0), Vector2(1280.0, 0.0), Vector2(1280.0, 720.0), Vector2(cut_x_bot, 720.0)
		])
		draw_colored_polygon(wipe_poly, Color(0.025, 0.015, 0.035, 0.94 * wp_t))
		draw_line(Vector2(cut_x, 0.0), Vector2(cut_x - 220.0, 720.0), Color(1.0, 0.34, 0.20, 0.95 * wp_t), 5.0)
		draw_line(Vector2(cut_x, 0.0), Vector2(cut_x - 220.0, 720.0), Color(1.0, 0.94, 0.72, 0.95 * wp_t), 1.8)

	# 상·하단 시네마틱 다층 그라데이션 비네팅
	draw_rect(Rect2(0.0, 0.0, 1280.0, 68.0), Color(0.02, 0.015, 0.03, 0.94))
	draw_rect(Rect2(0.0, 68.0, 1280.0, 26.0), Color(0.02, 0.015, 0.03, 0.45))
	draw_rect(Rect2(0.0, 528.0, 1280.0, 38.0), Color(0.02, 0.015, 0.03, 0.48))
	draw_rect(Rect2(0.0, 566.0, 1280.0, 154.0), Color(0.025, 0.018, 0.032, 0.96))

	# 고풍스러운 금빛 구분선 + 중앙 마름모 문양
	var line_col: Color = Color(0.76, 0.56, 0.24, 0.78)
	var inner_col: Color = Color(0.45, 0.30, 0.16, 0.45)
	draw_line(Vector2(44.0, 566.0), Vector2(624.0, 566.0), line_col, 1.6)
	draw_line(Vector2(656.0, 566.0), Vector2(1236.0, 566.0), line_col, 1.6)
	draw_line(Vector2(64.0, 570.0), Vector2(1216.0, 570.0), inner_col, 1.0)
	var crest: PackedVector2Array = PackedVector2Array([
		Vector2(640.0, 558.0), Vector2(649.0, 566.0), Vector2(640.0, 574.0), Vector2(631.0, 566.0)
	])
	draw_colored_polygon(crest, Color(0.98, 0.72, 0.28, 0.92))
	draw_polyline(PackedVector2Array([crest[0], crest[1], crest[2], crest[3], crest[0]]), Color(1.0, 0.92, 0.62, 0.95), 1.4)

	for e: Dictionary in embers:
		draw_circle(e["pos"] as Vector2, float(e["sz"]), Color(1.0, 0.55, 0.18, 0.68))

	# 고스트 오브 쓰시마 × 클레르 옵스퀴르 감성: 사선 볼류메트릭 빛줄기 & 비산하는 진홍 불꽃 꽃잎
	var ray_a: float = 0.055 * fade
	for ri_p: int in range(3):
		var rx0: float = 210.0 + float(ri_p) * 340.0 + sin(prologue_clock * 0.4 + float(ri_p)) * 30.0
		var ray_poly: PackedVector2Array = PackedVector2Array([
			Vector2(rx0, 68.0), Vector2(rx0 + 92.0, 68.0),
			Vector2(rx0 - 58.0, 566.0), Vector2(rx0 - 150.0, 566.0)
		])
		draw_colored_polygon(ray_poly, Color(1.0, 0.84, 0.48, ray_a))
	for pt_i: int in range(10):
		var pt_prog: float = fmod(prologue_clock * 0.14 + float(pt_i) * 0.11, 1.0)
		var ptx: float = lerpf(-20.0, 1300.0, pt_prog)
		var pty: float = 110.0 + float((pt_i * 47) % 390) + sin(prologue_clock * 2.5 + float(pt_i)) * 24.0
		var pdv: Vector2 = Vector2(cos(prologue_clock * 2.8 + float(pt_i)), sin(prologue_clock * 2.8 + float(pt_i))) * 5.0
		draw_line(Vector2(ptx, pty) - pdv, Vector2(ptx, pty) + pdv, Color(1.0, 0.36, 0.22, 0.65 * fade), 2.5)

	# 사선 챕터 타이틀 배너 (클레르 옵스퀴르 × 명작 시네마틱 좌상단 사선 타이틀 바!)
	var tfont_p: Font = title_font if title_font != null else font
	var act_titles: Array[String] = [
		"ACT I  ·  붕괴된 고대의 봉인",
		"ACT II  ·  심연의 붉은 결계",
		"ACT III  ·  다섯 군주의 관문",
		"ACT IV  ·  일곱 번째 불씨의 서약"
	]
	var act_en: Array[String] = [
		"THE ANCIENT SEAL SHATTERED",
		"CRIMSON BARRIER OF THE ABYSS",
		"THE FIVE ASHEN LORDS",
		"OATH OF THE SEVENTH EMBER"
	]
	var act_i: int = clampi(prologue_idx, 0, act_titles.size() - 1)
	var b_slide: float = lerpf(-340.0, 0.0, clampf(prologue_clock / 0.42, 0.0, 1.0))
	var ch_banner: PackedVector2Array = PackedVector2Array([
		Vector2(b_slide, 14.0), Vector2(b_slide + 382.0, 14.0),
		Vector2(b_slide + 356.0, 62.0), Vector2(b_slide, 62.0)
	])
	draw_colored_polygon(ch_banner, Color(0.05, 0.035, 0.07, 0.90))
	draw_line(Vector2(b_slide, 62.0), Vector2(b_slide + 356.0, 62.0), Color(0.96, 0.74, 0.30, 0.90), 1.8)
	draw_string(font, Vector2(b_slide + 26.0, 31.0), act_en[act_i], HORIZONTAL_ALIGNMENT_LEFT, 330.0, 10, Color(0.86, 0.72, 0.44, 0.88))
	draw_string(tfont_p, Vector2(b_slide + 26.0, 53.0), act_titles[act_i], HORIZONTAL_ALIGNMENT_LEFT, 330.0, 15, Color(1.0, 0.94, 0.72, 0.96))

	# 엘든 링 스타일 명조 세리프 타자기 자막 (한 글자씩 리듬감 있게 출현!)
	var sl: Dictionary = PROLOGUE_SLIDES[prologue_idx]
	var text_a: float = clampf((prologue_clock - 0.06) / 0.35, 0.0, 1.0)
	var main_full: String = str(sl["text"])
	var main_chars: int = clampi(int(floor(maxf(0.0, prologue_clock - 0.10) * 34.0)), 0, main_full.length())
	var main_txt: String = main_full.substr(0, main_chars)
	var sub_full: String = str(sl["sub"])
	var sub_chars: int = clampi(int(floor(maxf(0.0, prologue_clock - 0.85) * 42.0)), 0, sub_full.length())
	var sub_txt: String = sub_full.substr(0, sub_chars)
	draw_string_outline(tfont_p, Vector2(0.0, 614.0), main_txt, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 23, 5, Color(0.01, 0.008, 0.02, 0.92 * text_a))
	draw_string(tfont_p, Vector2(0.0, 614.0), main_txt, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 23, Color(1.0, 0.93, 0.74, text_a))
	draw_string_outline(font, Vector2(0.0, 646.0), sub_txt, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 15, 3, Color(0.01, 0.008, 0.02, 0.86 * text_a))
	draw_string(font, Vector2(0.0, 646.0), sub_txt, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 15, Color(0.86, 0.88, 0.95, text_a * 0.96))

	# 좌측 하단: 불씨 다이아몬드 진행 표시 + 자동 진행 게이지
	var base_x: float = 44.0
	var base_y: float = 684.0
	for i: int in range(PROLOGUE_SLIDES.size()):
		var cx: float = base_x + float(i) * 24.0
		var r_d: float = 6.0 if i == prologue_idx else 4.5
		var dpts: PackedVector2Array = PackedVector2Array([
			Vector2(cx, base_y - r_d), Vector2(cx + r_d, base_y), Vector2(cx, base_y + r_d), Vector2(cx - r_d, base_y)
		])
		if i == prologue_idx:
			draw_colored_polygon(dpts, Color(1.0, 0.78, 0.30, 0.98))
		elif i < prologue_idx:
			draw_colored_polygon(dpts, Color(0.72, 0.52, 0.24, 0.82))
		else:
			draw_polyline(PackedVector2Array([dpts[0], dpts[1], dpts[2], dpts[3], dpts[0]]), Color(0.55, 0.52, 0.60, 0.75), 1.4)

	var prog_ratio: float = clampf(prologue_clock / 5.5, 0.0, 1.0)
	draw_rect(Rect2(142.0, 682.0, 110.0, 4.0), Color(0.18, 0.16, 0.22, 0.85))
	draw_rect(Rect2(142.0, 682.0, 110.0 * prog_ratio, 4.0), Color(0.95, 0.70, 0.26, 0.92))
	draw_string(font, Vector2(266.0, 689.0), "서사 %d / %d  ·  Space 다음  ·  ESC 건너뛰기" % [prologue_idx + 1, PROLOGUE_SLIDES.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.68, 0.68, 0.74))

func _draw_hero_select(font: Font) -> void:
	# 캡콤 《던전 앤 드래곤 2》 × 《드래곤즈 크라운》 스타일 2.5D 선술집 아케이드 캐릭터 셀렉트!
	var sel_hid: String = GameState.HERO_ORDER[select_hero_idx]
	var h_sel: Dictionary = GameState.get_hero(sel_hid)
	var dos: Dictionary = HERO_DOSSIER.get(sel_hid, {}) as Dictionary
	var sel_sc: Dictionary = HERO_SHOWCASE.get(sel_hid, {}) as Dictionary
	var sel_vis: Dictionary = HERO_VISUALS.get(sel_hid, HERO_VISUALS["paladin"]) as Dictionary
	var sel_col: Color = sel_vis["w_col"] as Color
	var intro_e: float = 1.0 - pow(1.0 - select_intro_t, 3.0)
	var tfont_s: Font = title_font if title_font != null else font

	# 1) 2.5D 모험가 길드 선술집 배경 + 따뜻한 촛불 비네팅 & 불티!
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.03, 0.022, 0.025))
	var bg_tex: Texture2D = tavern_bg_tex if tavern_bg_tex != null else (title_cover_tex if title_cover_tex != null else title_art_tex)
	if bg_tex != null:
		draw_texture_rect(bg_tex, Rect2(0.0, 0.0, 1280.0, 720.0), false, Color(0.46, 0.40, 0.38, 0.88))
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.02, 0.015, 0.028, 0.42))
	for e: Dictionary in embers:
		var ep_c: Color = Color(1.0, 0.72, 0.28).lerp(sel_col, 0.38)
		draw_circle(e["pos"] as Vector2, float(e["sz"]), Color(ep_c.r, ep_c.g, ep_c.b, 0.54))

	# 2) 상단 캡콤 D&D 2 클래식 아케이드 배너
	draw_rect(Rect2(0.0, 0.0, 1280.0, 64.0), Color(0.032, 0.022, 0.036, 0.94))
	draw_line(Vector2(0.0, 64.0), Vector2(1280.0, 64.0), Color(0.90, 0.70, 0.30, 0.86), 2.0)
	draw_line(Vector2(0.0, 60.0), Vector2(1280.0, 60.0), Color(0.55, 0.40, 0.18, 0.48), 1.0)
	var back_rect: Rect2 = Rect2(24.0, 15.0, 128.0, 34.0)
	draw_rect(back_rect, Color(0.18, 0.13, 0.16, 0.96) if select_back_hovered else Color(0.08, 0.06, 0.10, 0.90))
	draw_rect(back_rect, Color(1.0, 0.82, 0.38, 0.96) if select_back_hovered else Color(0.64, 0.50, 0.28, 0.78), false, 1.5)
	draw_string(font, back_rect.position + Vector2(0.0, 22.0), "‹  타이틀" if needs_initial_hero_pick else "‹  선술집", HORIZONTAL_ALIGNMENT_CENTER, back_rect.size.x, 13, Color(1.0, 0.94, 0.78))

	draw_string_outline(tfont_s, Vector2(200.0, 32.0), "PLAYER SELECT  ·  모험가 길드 영웅 선택", HORIZONTAL_ALIGNMENT_CENTER, 880.0, 23, 4, Color(0.02, 0.01, 0.01, 0.96))
	draw_string(tfont_s, Vector2(200.0, 32.0), "PLAYER SELECT  ·  모험가 길드 영웅 선택", HORIZONTAL_ALIGNMENT_CENTER, 880.0, 23, Color(1.0, 0.90, 0.52))
	draw_string(font, Vector2(200.0, 52.0), "← → / 클릭 / 1~7: 영웅 선택   ·   [Q / Z]: 액션 미리보기   ·   [Enter / Space]: 던전 모험 출격!", HORIZONTAL_ALIGNMENT_CENTER, 880.0, 11, Color(0.88, 0.84, 0.74))

	# 3) 좌측 대형 고딕 초상화 카드 (클래스 영웅 포트레이트 + 이름·칭호·명대사)
	var port_r: Rect2 = Rect2(42.0, 82.0, 328.0, 458.0)
	var glow_p: float = 0.84 + sin(anim_clock * 3.0) * 0.16
	draw_rect(Rect2(port_r.position - Vector2(4.0, 4.0), port_r.size + Vector2(8.0, 8.0)), Color(0.02, 0.015, 0.03, 0.92))
	draw_rect(port_r, Color(0.065, 0.050, 0.075, 0.96))
	draw_circle(Vector2(port_r.get_center().x, port_r.position.y + 165.0), 140.0 * glow_p, Color(sel_col.r, sel_col.g, sel_col.b, 0.16))
	if hero_portraits.has(sel_hid):
		var p_tex: Texture2D = hero_portraits[sel_hid] as Texture2D
		var tw: float = maxf(1.0, float(p_tex.get_width()))
		var th: float = maxf(1.0, float(p_tex.get_height()))
		var fit_s: float = minf((port_r.size.x - 16.0) / tw, 316.0 / th) * (1.0 + sin(anim_clock * 2.0) * 0.008)
		var dw: float = tw * fit_s
		var dh: float = th * fit_s
		var slide_y: float = (1.0 - intro_e) * 16.0
		var img_pos: Vector2 = Vector2(port_r.get_center().x - dw * 0.5, port_r.position.y + 174.0 - dh * 0.5 + slide_y)
		draw_texture_rect(p_tex, Rect2(img_pos, Vector2(dw, dh)), false, Color(1.0, 1.0, 1.0, 0.40 + 0.60 * intro_e))
	# 하단 명판 & 대사
	draw_rect(Rect2(port_r.position.x, port_r.end.y - 122.0, port_r.size.x, 122.0), Color(0.028, 0.022, 0.038, 0.92))
	draw_line(Vector2(port_r.position.x + 16.0, port_r.end.y - 122.0), Vector2(port_r.end.x - 16.0, port_r.end.y - 122.0), Color(0.90, 0.72, 0.34, 0.72), 1.4)
	draw_string_outline(tfont_s, Vector2(port_r.position.x, port_r.end.y - 84.0), str(h_sel["name"]), HORIZONTAL_ALIGNMENT_CENTER, port_r.size.x, 26, 4, Color(0.02, 0.01, 0.02, 0.96))
	draw_string(tfont_s, Vector2(port_r.position.x, port_r.end.y - 84.0), str(h_sel["name"]), HORIZONTAL_ALIGNMENT_CENTER, port_r.size.x, 26, Color(1.0, 0.95, 0.72))
	draw_string(font, Vector2(port_r.position.x, port_r.end.y - 60.0), "— %s —" % str(dos.get("epithet", str(h_sel["job"]))), HORIZONTAL_ALIGNMENT_CENTER, port_r.size.x, 12, sel_col)
	draw_string(font, Vector2(port_r.position.x + 14.0, port_r.end.y - 26.0), "\"%s\"" % str(sel_sc.get("quote", "")), HORIZONTAL_ALIGNMENT_CENTER, port_r.size.x - 28.0, 11, Color(0.92, 0.88, 0.78))
	draw_rect(port_r, Color(0.92, 0.72, 0.34, 0.96), false, 2.4)
	draw_rect(Rect2(port_r.position + Vector2(5.0, 5.0), port_r.size - Vector2(10.0, 10.0)), Color(sel_col.r, sel_col.g, sel_col.b, 0.45), false, 1.0)
	for cn: Vector2 in [port_r.position, Vector2(port_r.end.x, port_r.position.y), Vector2(port_r.position.x, port_r.end.y), port_r.end]:
		draw_colored_polygon(PackedVector2Array([cn + Vector2(0.0, -6.0), cn + Vector2(6.0, 0.0), cn + Vector2(0.0, 6.0), cn + Vector2(-6.0, 0.0)]), Color(1.0, 0.86, 0.38))

	# 4) 중앙 상단: 2.5D 벨트스크롤 라이브 전투 프리뷰 무대
	var stage_r: Rect2 = Rect2(388.0, 82.0, 378.0, 232.0)
	draw_rect(stage_r, Color(0.032, 0.026, 0.044, 0.98))
	var bg_idx_s: int = select_hero_idx % maxi(1, stage_bg_texs.size())
	if bg_idx_s < stage_bg_texs.size() and stage_bg_texs[bg_idx_s] != null:
		draw_texture_rect(stage_bg_texs[bg_idx_s], stage_r, false, Color(0.84, 0.82, 0.88, 0.92))
	draw_rect(Rect2(stage_r.position.x, stage_r.position.y, stage_r.size.x, 34.0), Color(0.02, 0.015, 0.03, 0.80))
	draw_rect(stage_r, Color(0.86, 0.68, 0.32, 0.94), false, 2.0)

	var demo_lbl: String = "[Q] 고유 비기 미리보기" if select_demo_mode == 0 else "[Z] 3타 콤보 · 어퍼컷 미리보기"
	draw_string(font, Vector2(stage_r.position.x + 12.0, stage_r.position.y + 22.0), demo_lbl, HORIZONTAL_ALIGNMENT_LEFT, 240.0, 11, sel_col)
	var rep_r: Rect2 = Rect2(648.0, 90.0, 110.0, 22.0)
	draw_rect(rep_r, Color(0.20, 0.14, 0.18, 0.96) if select_replay_hovered else Color(0.08, 0.07, 0.12, 0.92))
	draw_rect(rep_r, sel_col if select_replay_hovered else Color(0.70, 0.56, 0.32, 0.85), false, 1.2)
	draw_string(font, rep_r.position + Vector2(0.0, 15.0), "모션 전환 [Q/Z]", HORIZONTAL_ALIGNMENT_CENTER, rep_r.size.x, 10, Color(1.0, 0.94, 0.78))

	var sp_c: Vector2 = Vector2(stage_r.position.x + 132.0, stage_r.position.y + 178.0)
	var tgt_p: Vector2 = Vector2(stage_r.position.x + 266.0, stage_r.position.y + 178.0)
	var p_demo: float = clampf(1.0 - select_showcase_t / 1.65, 0.0, 1.0) if select_showcase_t > 0.0 else fmod(anim_clock * 0.56, 1.0)
	var sc_sp: Vector2 = sel_vis["scale"] as Vector2
	var spr_tex: Texture2D = hero_textures[sel_hid] as Texture2D if hero_textures.has(sel_hid) else null
	if hero_anim_frames.has(sel_hid):
		var ha_s: Array = hero_anim_frames[sel_hid] as Array
		if ha_s.size() >= 8:
			spr_tex = (ha_s[5] as Texture2D) if p_demo < 0.28 else ((ha_s[6] as Texture2D) if p_demo < 0.68 else (ha_s[7] as Texture2D))
		elif ha_s.size() >= 2:
			spr_tex = (ha_s[1] as Texture2D) if (p_demo >= 0.24 and p_demo < 0.78) else (ha_s[0] as Texture2D)
	if sel_hid == "druid" and select_demo_mode == 0:
		var form_cycle: int = (int(floor(anim_clock * 0.85)) % 3) + 1
		if druid_form_textures.has(form_cycle):
			spr_tex = druid_form_textures[form_cycle] as Texture2D

	var demo_lunge_x: float = sin(p_demo * PI) * (54.0 if select_demo_mode == 1 else 36.0)
	var hop_d: float = sin(p_demo * PI) * (18.0 if select_demo_mode == 1 else 10.0)
	var tgt_hit: bool = (p_demo > 0.30 and p_demo < 0.76)
	var tgt_hit_p: float = clampf((p_demo - 0.30) / 0.46, 0.0, 1.0) if tgt_hit else 0.0
	var tgt_kb: float = sin(tgt_hit_p * PI) * 20.0 if tgt_hit else 0.0
	var tgt_air: float = sin(tgt_hit_p * PI) * (42.0 if select_demo_mode == 1 else 14.0) if tgt_hit else 0.0

	# 우측 타격 몬스터 (2.5D 어퍼컷 띄우기 프리뷰!)
	_draw_ellipse_shadow(tgt_p + Vector2(tgt_kb, 24.0), 20.0, 7.5, 0.52)
	var dummy_tex_s: Texture2D = (mob_anim_frames["warrior"] as Array)[0] as Texture2D if mob_anim_frames.has("warrior") else null
	if dummy_tex_s != null:
		var dtint_s: Color = Color(2.4, 2.4, 2.4, 1.0) if (tgt_hit and tgt_hit_p < 0.30) else Color(0.92, 0.88, 0.96, 0.96)
		draw_set_transform(tgt_p + Vector2(tgt_kb, -tgt_air), sin(tgt_hit_p * PI) * 0.28, Vector2(-1.0, 1.0))
		draw_texture_rect(dummy_tex_s, Rect2(-32.0, -34.0, 64.0, 64.0), false, dtint_s)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if tgt_hit:
		var arc_al: float = sin(tgt_hit_p * PI)
		_draw_tapered_crescent(sp_c + Vector2(demo_lunge_x + 36.0, -8.0), 54.0, -1.2, 1.2, 16.0, Color(sel_col.r, sel_col.g, sel_col.b, arc_al * 0.95), Color(1.0, 0.98, 0.84, arc_al))
		draw_string_outline(font, tgt_p + Vector2(-28.0 + tgt_kb, -46.0 - tgt_air), "▲ CRIT!" if select_demo_mode == 1 else "SKILL!", HORIZONTAL_ALIGNMENT_CENTER, 72.0, 12, 3, Color(0.02, 0.01, 0.02, 0.95 * arc_al))
		draw_string(font, tgt_p + Vector2(-28.0 + tgt_kb, -46.0 - tgt_air), "▲ CRIT!" if select_demo_mode == 1 else "SKILL!", HORIZONTAL_ALIGNMENT_CENTER, 72.0, 12, Color(1.0, 0.94, 0.44, arc_al))

	_draw_ellipse_shadow(sp_c + Vector2(demo_lunge_x, 24.0), 22.0, 8.5, 0.54)
	var d_sz: Vector2 = Vector2(78.0 * sc_sp.x, 78.0 * sc_sp.y)
	draw_set_transform(sp_c + Vector2(demo_lunge_x, -hop_d), 0.0, Vector2.ONE)
	if spr_tex != null:
		draw_texture_rect(spr_tex, Rect2(-d_sz * 0.5, d_sz), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 5) 중앙 하단: 자동 편성 길드 파트너 2인 프리뷰 (D&D 2 4인 파티 협동 감성!)
	var part_box: Rect2 = Rect2(388.0, 326.0, 378.0, 214.0)
	draw_rect(part_box, Color(0.045, 0.036, 0.062, 0.95))
	draw_rect(part_box, Color(0.82, 0.64, 0.30, 0.88), false, 1.8)
	draw_rect(Rect2(part_box.position.x, part_box.position.y, part_box.size.x, 32.0), Color(0.14, 0.09, 0.06, 0.82))
	draw_string(font, Vector2(part_box.position.x + 14.0, part_box.position.y + 21.0), "길드 원정 파트너 (2인 자동 동행 · [Tab] 난입 / [1·2] 교대)", HORIZONTAL_ALIGNMENT_LEFT, part_box.size.x - 24.0, 11, Color(1.0, 0.90, 0.52))
	var syn_arr: Array = DndSignatureCombatMod.SYNERGY_PAIRS.get(sel_hid, ["elf", "mage"]) as Array
	for pi_s: int in range(mini(2, syn_arr.size())):
		var pid_s: String = str(syn_arr[pi_s])
		var ph_d: Dictionary = GameState.get_hero(pid_s)
		var pmeta: Dictionary = DndSignatureCombatMod.HERO_ASSIST_META.get(pid_s, DndSignatureCombatMod.HERO_ASSIST_META["elf"]) as Dictionary
		var pcol_s: Color = pmeta["col"] as Color
		var pr_card: Rect2 = Rect2(part_box.position.x + 14.0, part_box.position.y + 42.0 + float(pi_s) * 80.0, part_box.size.x - 28.0, 70.0)
		draw_rect(pr_card, Color(0.068, 0.056, 0.092, 0.95))
		draw_rect(Rect2(pr_card.position.x, pr_card.position.y, 4.0, pr_card.size.y), pcol_s)
		draw_rect(pr_card, Color(pcol_s.r, pcol_s.g, pcol_s.b, 0.62), false, 1.3)
		var pth_r: Rect2 = Rect2(pr_card.position.x + 12.0, pr_card.position.y + 9.0, 52.0, 52.0)
		draw_rect(pth_r, Color(0.025, 0.02, 0.04))
		if hero_portraits.has(pid_s):
			draw_texture_rect(hero_portraits[pid_s] as Texture2D, pth_r, false)
		draw_rect(pth_r, pcol_s, false, 1.5)
		draw_string(font, Vector2(pr_card.position.x + 74.0, pr_card.position.y + 24.0), "[%d] %s" % [pi_s + 1, str(ph_d["name"])], HORIZONTAL_ALIGNMENT_LEFT, 250.0, 13, Color(1.0, 0.95, 0.78))
		draw_string(font, Vector2(pr_card.position.x + 74.0, pr_card.position.y + 44.0), "난입 기술: %s" % str(pmeta["ko"]), HORIZONTAL_ALIGNMENT_LEFT, 250.0, 11, pcol_s)
		draw_string(font, Vector2(pr_card.position.x + 74.0, pr_card.position.y + 61.0), "\"%s\"" % str(pmeta["line_ko"]), HORIZONTAL_ALIGNMENT_LEFT, 250.0, 10, Color(0.80, 0.78, 0.84))

	# 6) 우측: 클래식 D&D 모험가 캐릭터 시트 (5대 능력치 바 + D&D 2 핵심 조작 + 대형 출격 버튼)
	var panel: Rect2 = Rect2(786.0, 82.0, 452.0, 458.0)
	draw_rect(panel, Color(0.048, 0.038, 0.064, 0.96))
	draw_rect(Rect2(panel.position.x, panel.position.y, panel.size.x, 54.0), Color(sel_col.r * 0.22, sel_col.g * 0.18, sel_col.b * 0.20, 0.56))
	draw_rect(panel, Color(0.90, 0.70, 0.32, 0.96), false, 2.2)
	var px: float = panel.position.x + 22.0
	var pw: float = panel.size.x - 44.0
	draw_string(tfont_s, Vector2(px, 108.0), "CLASS SHEET  ·  %s" % str(h_sel["job"]), HORIZONTAL_ALIGNMENT_LEFT, pw, 16, Color(1.0, 0.92, 0.62))
	draw_string(font, Vector2(px, 128.0), "무기: %s  ·  난이도 %s" % [str(h_sel["weapon"]), str(dos.get("diff", ""))], HORIZONTAL_ALIGNMENT_LEFT, pw, 11, Color(0.88, 0.86, 0.82))

	# 클래식 D&D 5대 수평 능력치 바 (HP / ATK / DEF / SPD / CRIT)
	var stat_rows: Array[Dictionary] = [
		{"lbl": "HP  생명력", "val": "%d" % int(roundf(float(h_sel["hp"]))), "rat": select_radar_vals[0], "col": Color(0.92, 0.28, 0.28)},
		{"lbl": "ATK 공격력", "val": "%d" % int(roundf(float(h_sel["atk"]))), "rat": select_radar_vals[1], "col": Color(1.0, 0.56, 0.20)},
		{"lbl": "DEF 방어력", "val": "%d" % int(roundf(float(h_sel["def"]))), "rat": select_radar_vals[2], "col": Color(0.42, 0.76, 1.0)},
		{"lbl": "SPD 기동력", "val": "%d" % int(roundf(float(h_sel["spd"]))), "rat": select_radar_vals[3], "col": Color(0.38, 0.92, 0.56)},
		{"lbl": "CRT 치명타", "val": "%d%%" % int(roundf(float(h_sel["crit"]) * 100.0)), "rat": select_radar_vals[4], "col": Color(1.0, 0.86, 0.32)}
	]
	for si_d: int in range(stat_rows.size()):
		var sd: Dictionary = stat_rows[si_d]
		var sy: float = 148.0 + float(si_d) * 26.0
		var scol_r: Color = sd["col"] as Color
		draw_string(font, Vector2(px, sy + 13.0), str(sd["lbl"]), HORIZONTAL_ALIGNMENT_LEFT, 86.0, 11, Color(0.90, 0.88, 0.84))
		var bar_r: Rect2 = Rect2(px + 92.0, sy + 3.0, pw - 144.0, 12.0)
		draw_rect(bar_r, Color(0.025, 0.02, 0.04, 0.96))
		draw_rect(Rect2(bar_r.position.x, bar_r.position.y, bar_r.size.x * clampf(float(sd["rat"]), 0.08, 1.0), bar_r.size.y), scol_r)
		draw_rect(bar_r, Color(0.76, 0.62, 0.34, 0.65), false, 1.0)
		draw_string(font, Vector2(bar_r.end.x + 8.0, sy + 13.0), str(sd["val"]), HORIZONTAL_ALIGNMENT_RIGHT, 42.0, 11, Color(1.0, 0.95, 0.78))

	# D&D 2 핵심 전투 키트 3줄 카드
	var kit_items: Array[Dictionary] = [
		{"tag": "Z / X", "title": "연타 · ↑+Z 어퍼컷 · ↓+X 슬라이드", "body": str(dos.get("basic", "")), "col": Color(1.0, 0.84, 0.38)},
		{"tag": "Q", "title": "고유 비기 — " + str(h_sel["q_name"]), "body": str(dos.get("q_desc", "")), "col": sel_col},
		{"tag": "A / S", "title": "D&D 전술 링 (아이템 5종 · 마법 5종)", "body": "투척 단검 · 화염 오일병 · 성수 · 파이어볼 · 체인 라이트닝", "col": Color(0.55, 0.90, 1.0)}
	]
	for ki: int in range(kit_items.size()):
		var kd: Dictionary = kit_items[ki]
		var kc: Color = kd["col"] as Color
		var kr: Rect2 = Rect2(px, 286.0 + float(ki) * 58.0, pw, 50.0)
		draw_rect(kr, Color(0.068, 0.056, 0.095, 0.94))
		draw_rect(Rect2(kr.position.x, kr.position.y, 4.0, kr.size.y), kc)
		draw_rect(kr, Color(kc.r, kc.g, kc.b, 0.48), false, 1.2)
		var tag_r: Rect2 = Rect2(kr.position.x + 10.0, kr.position.y + 11.0, 50.0, 28.0)
		draw_rect(tag_r, Color(0.03, 0.025, 0.05))
		draw_rect(tag_r, kc, false, 1.3)
		draw_string(font, tag_r.position + Vector2(0.0, 18.5), str(kd["tag"]), HORIZONTAL_ALIGNMENT_CENTER, tag_r.size.x, 11, Color(1.0, 0.95, 0.78))
		draw_string(font, Vector2(kr.position.x + 68.0, kr.position.y + 20.0), str(kd["title"]), HORIZONTAL_ALIGNMENT_LEFT, pw - 76.0, 11, kc)
		draw_string(font, Vector2(kr.position.x + 68.0, kr.position.y + 39.0), str(kd["body"]), HORIZONTAL_ALIGNMENT_LEFT, pw - 76.0, 10, Color(0.86, 0.85, 0.88))

	# 하단 대작 아케이드 황금 출격 버튼
	var c_btn: Rect2 = Rect2(808.0, 474.0, 408.0, 54.0)
	var btn_bg: Color = Color(0.44, 0.26, 0.09, 0.98) if select_confirm_hovered else Color(0.26, 0.15, 0.07, 0.96)
	draw_rect(c_btn, btn_bg)
	var sheen_p: float = fmod(anim_clock * 0.58, 1.4)
	if sheen_p < 1.0:
		var sx_sh: float = lerpf(c_btn.position.x, c_btn.end.x - 48.0, sheen_p)
		draw_rect(Rect2(sx_sh, c_btn.position.y + 2.0, 48.0, c_btn.size.y - 4.0), Color(1.0, 0.94, 0.56, 0.22))
	draw_rect(c_btn, Color(1.0, 0.90, 0.44, 1.0) if select_confirm_hovered else Color(0.90, 0.68, 0.28, 0.96), false, 2.6)
	draw_string_outline(tfont_s, c_btn.position + Vector2(0.0, 34.0), "모험 출격!  START  [Enter]  ", HORIZONTAL_ALIGNMENT_CENTER, c_btn.size.x, 17, 3, Color(0.04, 0.02, 0.01, 0.95))
	draw_string(tfont_s, c_btn.position + Vector2(0.0, 34.0), "모험 출격!  START  [Enter]  ", HORIZONTAL_ALIGNMENT_CENTER, c_btn.size.x, 17, Color(1.0, 0.96, 0.78))

	# 7) 하단 캡콤 D&D 2 오락실 감성: 7인 영웅 가로 초상화 스트립 + 반짝이는 황금 '1P' 커서!
	draw_rect(Rect2(0.0, 554.0, 1280.0, 166.0), Color(0.02, 0.016, 0.028, 0.76))
	draw_line(Vector2(0.0, 554.0), Vector2(1280.0, 554.0), Color(0.84, 0.66, 0.30, 0.62), 1.4)
	for i: int in range(GameState.HERO_ORDER.size()):
		var hid_l: String = GameState.HERO_ORDER[i]
		var hd_l: Dictionary = GameState.get_hero(hid_l)
		var vis_l: Dictionary = HERO_VISUALS.get(hid_l, HERO_VISUALS["paladin"]) as Dictionary
		var col_l: Color = vis_l["w_col"] as Color
		var is_sel_l: bool = (i == select_hero_idx)
		var is_hov_l: bool = (i == select_hovered_idx)
		var cr: Rect2 = _get_roster_card_rect(i, select_step_prog[i])
		if is_sel_l:
			var p1_bob: float = sin(anim_clock * 7.5) * 3.0
			var p1_c: Vector2 = Vector2(cr.get_center().x, cr.position.y - 12.0 + p1_bob)
			draw_colored_polygon(PackedVector2Array([p1_c + Vector2(0.0, 9.0), p1_c + Vector2(-9.0, -3.0), p1_c + Vector2(9.0, -3.0)]), Color(1.0, 0.88, 0.34))
			draw_string_outline(tfont_s, Vector2(cr.position.x, cr.position.y - 18.0 + p1_bob), "1P", HORIZONTAL_ALIGNMENT_CENTER, cr.size.x, 13, 3, Color(0.04, 0.02, 0.01, 0.96))
			draw_string(tfont_s, Vector2(cr.position.x, cr.position.y - 18.0 + p1_bob), "1P", HORIZONTAL_ALIGNMENT_CENTER, cr.size.x, 13, Color(1.0, 0.92, 0.42))
			draw_rect(Rect2(cr.position - Vector2(3.0, 3.0), cr.size + Vector2(6.0, 6.0)), Color(col_l.r, col_l.g, col_l.b, 0.30))
		draw_rect(cr, Color(0.12, 0.09, 0.14, 0.98) if is_sel_l else (Color(0.09, 0.075, 0.12, 0.94) if is_hov_l else Color(0.05, 0.042, 0.07, 0.92)))
		var thumb_r: Rect2 = Rect2(cr.position.x + 8.0, cr.position.y + 8.0, cr.size.x - 16.0, 74.0)
		draw_rect(thumb_r, Color(0.025, 0.02, 0.04))
		if hero_portraits.has(hid_l):
			var pt_l: Texture2D = hero_portraits[hid_l] as Texture2D
			draw_texture_rect(pt_l, thumb_r, false, Color.WHITE if (is_sel_l or is_hov_l) else Color(0.68, 0.66, 0.72))
		elif hero_textures.has(hid_l):
			draw_texture_rect(hero_textures[hid_l] as Texture2D, thumb_r, false)
		draw_rect(thumb_r, col_l if is_sel_l else Color(0.48, 0.40, 0.28, 0.72), false, 1.6)
		draw_string_outline(font, Vector2(cr.position.x + 4.0, cr.position.y + 98.0), str(hd_l["name"]), HORIZONTAL_ALIGNMENT_CENTER, cr.size.x - 8.0, 12, 2, Color(0.02, 0.01, 0.02, 0.95))
		draw_string(font, Vector2(cr.position.x + 4.0, cr.position.y + 98.0), str(hd_l["name"]), HORIZONTAL_ALIGNMENT_CENTER, cr.size.x - 8.0, 12, Color(1.0, 0.95, 0.72) if is_sel_l else Color(0.84, 0.84, 0.88))
		draw_string(font, Vector2(cr.position.x + 4.0, cr.position.y + 115.0), "[%d] %s" % [i + 1, str(hd_l["job"])], HORIZONTAL_ALIGNMENT_CENTER, cr.size.x - 8.0, 10, col_l if is_sel_l else Color(0.64, 0.62, 0.68))
		draw_rect(cr, Color(1.0, 0.88, 0.38, 1.0) if is_sel_l else (Color(0.84, 0.70, 0.40, 0.84) if is_hov_l else Color(0.42, 0.36, 0.28, 0.74)), false, 2.6 if is_sel_l else 1.2)

func _draw_world_tag(font: Font, pos_top: Vector2, txt: String, col: Color, highlight: bool = false) -> void:
	# 깔끔한 미니멀 명판 + 글로벌 다국어(KO/EN) 자동 번역!
	var lm_w: Node = get_node_or_null("/root/LocaleManager")
	if lm_w != null and lm_w.has_method("tr_ui"):
		txt = str(lm_w.call("tr_ui", txt))
	var fsz: int = 12 if highlight else 11
	var measured_w: float = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	var est_w: float = clampf(measured_w + 22.0, 74.0, 340.0)
	if not highlight:
		var tx_p: Vector2 = Vector2(pos_top.x - est_w * 0.5, pos_top.y - 4.0)
		draw_string_outline(font, tx_p, txt, HORIZONTAL_ALIGNMENT_CENTER, est_w, fsz, 2, Color(0.02, 0.015, 0.03, 0.92))
		draw_string(font, tx_p, txt, HORIZONTAL_ALIGNMENT_CENTER, est_w, fsz, Color(minf(1.0, col.r * 1.15), minf(1.0, col.g * 1.15), minf(1.0, col.b * 1.15), 0.96))
		return
	var r: Rect2 = Rect2(pos_top.x - est_w * 0.5, pos_top.y - 18.0, est_w, 21.0)
	draw_rect(r, Color(0.035, 0.030, 0.052, 0.90))
	draw_rect(r, Color(col.r, col.g, col.b, 0.92), false, 1.3)
	draw_string(font, Vector2(r.position.x, r.position.y + 14.5), txt, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fsz, Color(1.0, 0.96, 0.82))

func _draw_tavern(font: Font) -> void:
	# 1) 풀스크린(1280x720) 꽉 찬 여명의 선술집 배경 (좌우 검은 여백 & 우하단 마크 완전 제거!)
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.05, 0.035, 0.03))
	if tavern_bg_tex != null:
		draw_texture_rect(tavern_bg_tex, Rect2(0.0, 0.0, 1280.0, 720.0), false)
	else:
		draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.18, 0.12, 0.09))

	# 2) 따뜻한 화로·횃불 미세 불티 (거친 평면 원형 디스크 제거 — 원화 조명 + Vulkan 광원 자연스럽게 유지)
	for e_t: Dictionary in embers:
		var ep_t: Vector2 = e_t["pos"] as Vector2
		draw_circle(ep_t, float(e_t["sz"]) * 0.72, Color(1.0, 0.78, 0.38, 0.28))

	# 3) 심연 포탈 (어색한 와이어프레임 원 제거 -> 은은한 아케인 볼류메트릭 발광 + 상승 룬 입자!)
	var p_near: bool = portal_hovered or player_pos.distance_to(portal_pos) < 102.0
	var p_pulse: float = 0.86 + sin(anim_clock * 3.6) * 0.14
	draw_circle(portal_pos, (66.0 if p_near else 56.0) * p_pulse, Color(0.18, 0.64, 0.96, 0.20 if p_near else 0.12))
	draw_circle(portal_pos, (36.0 if p_near else 30.0) * p_pulse, Color(0.45, 0.90, 1.0, 0.24 if p_near else 0.14))
	for pw_i: int in range(6):
		var pwt: float = fmod(anim_clock * 0.65 + float(pw_i) * 0.166, 1.0)
		var pwx: float = portal_pos.x + sin(anim_clock * 2.4 + float(pw_i) * 1.3) * 24.0
		var pwy: float = portal_pos.y + 34.0 - pwt * 76.0
		draw_circle(Vector2(pwx, pwy), (1.0 - pwt) * 3.8 + 1.0, Color(0.62, 0.96, 1.0, (1.0 - pwt) * 0.75))
	var portal_lbl: String = "심연 출격 (CHAPTER %d) [클릭 / E]" % (current_stage_idx + 1)
	_draw_world_tag(font, portal_pos + Vector2(0.0, -58.0), portal_lbl, Color(0.55, 0.94, 1.0), p_near)

	# 4) 서약의 기록 비석 (원정 기록 & 잿빛 각성 NG+ 전용 — 불필요한 아르카나/미니게임 제거!)
	var mon_p: float = 0.5 + 0.5 * sin(anim_clock * 3.2)
	var mon_ng: int = GameState.ng_plus_level
	var mon_glow: Color = Color(1.0, 0.36, 0.16) if mon_ng > 0 else Color(0.95, 0.78, 0.36)
	var mon_near: bool = player_pos.distance_to(monument_pos) < 92.0
	_draw_ellipse_shadow(monument_pos + Vector2(0.0, 32.0), 28.0, 10.0, 0.58)
	draw_circle(monument_pos + Vector2(0.0, 6.0), (42.0 if mon_near else 32.0) + mon_p * 5.0, Color(mon_glow.r, mon_glow.g, mon_glow.b, 0.16 if mon_near else 0.10))
	if prop_textures.has("oath_monument"):
		draw_texture_rect(prop_textures["oath_monument"] as Texture2D, Rect2(monument_pos + Vector2(-42.0, -52.0), Vector2(84.0, 84.0)), false)
	else:
		draw_rect(Rect2(monument_pos + Vector2(-14.0, -28.0), Vector2(28.0, 44.0)), Color(0.24, 0.22, 0.28))
	_draw_world_tag(font, monument_pos + Vector2(0.0, -54.0), "서약의 기록 비석 [E]" if mon_near else "서약의 비석", Color(1.0, 0.88, 0.52), mon_near)
	if mon_ng > 0:
		_draw_world_tag(font, monument_pos + Vector2(0.0, 46.0), "잿빛 각성 NG+%d" % mon_ng, Color(1.0, 0.46, 0.24), true)

	# 5) 핵심 상주 NPC 3인 (섀도우·보급상·대장장이 — 중복 연구소·치유수녀 제거로 동선 집중!)
	var sh_near: bool = shadow_hovered or player_pos.distance_to(shadow_pos) < 88.0
	_draw_ellipse_shadow(shadow_pos + Vector2(0.0, 26.0), 19.0, 7.5, 0.50)
	if sh_near:
		draw_circle(shadow_pos + Vector2(0.0, 18.0), 28.0, Color(0.68, 0.52, 0.98, 0.16))
	_draw_npc(shadow_pos, "shadow", 66.0, Color(0.45, 0.32, 0.68), float(tavern_npc_vis_face.get("shadow", 1.0)), 0.0)
	_draw_world_tag(font, shadow_pos + Vector2(0.0, -38.0), "정보상 섀도우 [E]" if sh_near else "정보상 섀도우", Color(0.84, 0.74, 0.98), sh_near)

	var m_near: bool = player_pos.distance_to(merchant_pos) < 90.0
	_draw_ellipse_shadow(merchant_pos + Vector2(0.0, 26.0), 20.0, 7.5, 0.48)
	_draw_npc(merchant_pos, "merchant", 68.0, Color(0.2, 0.65, 0.35), float(tavern_npc_vis_face.get("merchant", 1.0)), 1.1)
	_draw_world_tag(font, merchant_pos + Vector2(0.0, -40.0), "길드 보급상 [E]" if m_near else "길드 보급상", Color(0.98, 0.84, 0.42), m_near)

	var sm_near: bool = player_pos.distance_to(smith_pos) < 96.0
	var sm_lean: float = sin(anim_clock * 1.9) * 0.035 + (forge_hammer_swing * 0.16 if forge_stage > 0 else 0.0)
	_draw_ellipse_shadow(smith_pos + Vector2(0.0, 28.0), 22.0, 8.0, 0.50)
	_draw_npc(smith_pos, "smith", 74.0, Color(0.85, 0.45, 0.15), float(tavern_npc_vis_face.get("smith", -1.0)), 2.2, sm_lean)
	_draw_world_tag(font, smith_pos + Vector2(0.0, -44.0), "전설의 대장간 [E]" if sm_near else "전설의 대장간", Color(1.0, 0.74, 0.36), sm_near)
	if forge_stage > 0:
		var ang: float = -1.2 + forge_hammer_swing * 1.4
		draw_line(smith_pos + Vector2(-12.0, -10.0), smith_pos + Vector2(-12.0, -10.0) + Vector2(-38.0, 0.0).rotated(ang), Color(0.85, 0.85, 0.92), 5.0)

	# 6) 기사 훈련 허수아비 (자유 공격·패링 연습 & 실시간 DPS 측정!)
	var dm_sway: float = sin(anim_clock * 38.0) * dummy_shake * 0.24
	var dm_near: bool = player_pos.distance_to(dummy_pos) < 110.0
	_draw_ellipse_shadow(dummy_pos + Vector2(0.0, 30.0), 24.0, 9.0, 0.56)
	draw_set_transform(dummy_pos, dm_sway, Vector2.ONE)
	var hit_f: bool = dummy_flash > 0.2
	if prop_textures.has("training_dummy"):
		var dm_tint: Color = Color(1.45, 1.32, 1.15) if hit_f else Color.WHITE
		draw_texture_rect(prop_textures["training_dummy"] as Texture2D, Rect2(-40.0, -52.0, 80.0, 80.0), false, dm_tint)
	else:
		draw_rect(Rect2(-13.0, -14.0, 26.0, 26.0), Color(0.32, 0.30, 0.36))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if dummy_windup > 0.0:
		draw_circle(dummy_pos + Vector2(0.0, -56.0), 12.0, Color(1.0, 0.34, 0.18, 0.58))
		draw_string_outline(font, dummy_pos + Vector2(-12.0, -50.0), "!", HORIZONTAL_ALIGNMENT_CENTER, 24.0, 20, 4, Color(0.02, 0.01, 0.02, 0.95))
		draw_string(font, dummy_pos + Vector2(-12.0, -50.0), "!", HORIZONTAL_ALIGNMENT_CENTER, 24.0, 20, Color(1.0, 0.94, 0.38))
	var tut_lbl: String = "훈련 허수아비 (공격·패링 연습)" if dm_near else "훈련 허수아비"
	_draw_world_tag(font, dummy_pos + Vector2(0.0, -54.0), tut_lbl, Color(0.95, 0.84, 0.52), dm_near)
	if dummy_dps_dmg > 0.0 or dummy_max_hit > 0:
		var dps_val: int = int(roundf(dummy_dps_dmg / maxf(1.0, 3.2 - dummy_dps_timer + 0.5))) if dummy_dps_dmg > 0.0 else 0
		_draw_world_tag(font, dummy_pos + Vector2(0.0, 46.0), "DPS %d · 최대 %d" % [dps_val, dummy_max_hit], Color(1.0, 0.90, 0.50), true)

	# 8) 귀염귀염 둥글둥글 등불 기사 도란 (자연스러운 아장아장 순찰 + 가까이 오면 등불을 들어 반갑게 인사!)
	var td_pos: Vector2 = doran_tavern_pos
	var td_face: float = doran_tavern_vis_face
	var td_moving: bool = doran_tavern_vel.length() > 7.0
	var td_near: bool = player_pos.distance_to(td_pos) < 92.0
	var td_bob: float = ((1.0 - cos(doran_tavern_walk_p * 2.0)) * 0.5 * 2.6) if td_moving else 0.0
	var td_breath: float = sin(anim_clock * 3.0) * 0.022 if not td_moving else 0.0
	var td_sway: float = (clampf(doran_tavern_vel.x / 60.0, -1.0, 1.0) * 0.05 + sin(doran_tavern_walk_p) * 0.032) if td_moving else sin(anim_clock * 2.2) * 0.010
	var td_depth: float = 1.0 + clampf(doran_tavern_vel.y / 60.0, -1.0, 1.0) * 0.025
	_draw_ellipse_shadow(td_pos + Vector2(0.0, 22.0), 19.0, 7.8, 0.48)
	var td_tex: Texture2D = doran_tex
	if doran_anim_frames.size() >= 4:
		if td_near and not td_moving:
			td_tex = doran_anim_frames[3] if int(floor(anim_clock * 1.4)) % 2 == 0 else doran_anim_frames[0]
		elif td_moving:
			var d_seq: Array[int] = [1, 0, 2, 0]
			td_tex = doran_anim_frames[d_seq[int(floor(doran_tavern_walk_p * 1.15)) % 4]]
		else:
			td_tex = doran_anim_frames[0]
	elif not doran_anim_frames.is_empty():
		td_tex = doran_anim_frames[0]
	draw_set_transform(td_pos + Vector2(0.0, 22.0 - td_bob), td_sway, Vector2(td_face * td_depth * (1.0 - td_breath), td_depth * (1.0 + td_breath)))
	if td_tex != null:
		draw_texture_rect(td_tex, Rect2(Vector2(-30.0, -56.0), Vector2(60.0, 60.0)), false)
	else:
		draw_circle(Vector2(0.0, -24.0), 16.0, Color(0.95, 0.78, 0.34))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var td_fdir: float = 1.0 if td_face >= 0.0 else -1.0
	var td_lan: Vector2 = td_pos + Vector2(-td_fdir * 18.0, -14.0 - td_bob)
	var td_flk: float = 0.88 + sin(anim_clock * 9.0) * 0.12
	draw_circle(td_lan, 6.0 * td_flk, Color(1.0, 0.82, 0.36, 0.18))
	draw_circle(td_lan, 2.5 * td_flk, Color(1.0, 0.96, 0.78, 0.65))
	var td_lbl_d: String = "황금 등불 서약 [E]" if GameState.doran_quest_stage == 2 else ("등불 기사 도란 · 맹우 [E]" if GameState.doran_quest_stage >= 3 else ("등불 기사 도란 [E]" if td_near else "등불 기사 도란"))
	_draw_world_tag(font, td_pos + Vector2(0.0, -38.0), td_lbl_d, Color(1.0, 0.90, 0.42) if GameState.doran_quest_stage >= 2 else Color(1.0, 0.86, 0.54), td_near or GameState.doran_quest_stage == 2)
	if td_near:
		var td_msg: String = "황금 등불의 서약을 나누겠소? [E] 키를 눌러 건배합시다!" if GameState.doran_quest_stage == 2 else ("심연 던전에서 위기가 오면 언제든 내가 달려가겠소!" if GameState.doran_quest_stage >= 3 else ("고대 화로를 찾으면 불씨를 함께 되살립시다. [E] 대화" if GameState.doran_quest_stage == 1 else "황혼의 숲에서 곤경에 처한 나를 보면 도와주시게! [E] 대화"))
		var td_r: Rect2 = Rect2(td_pos.x - 166.0, td_pos.y - 80.0, 332.0, 26.0)
		draw_rect(td_r, Color(0.04, 0.035, 0.06, 0.94))
		draw_rect(td_r, Color(0.94, 0.76, 0.34, 0.88), false, 1.3)
		draw_string(font, td_r.position + Vector2(6.0, 17.0), td_msg, HORIZONTAL_ALIGNMENT_CENTER, td_r.size.x - 12.0, 11, Color(1.0, 0.95, 0.80))

	# 대기 중인 동료 영웅 6인 (현재 조작 중인 영웅은 중복 분신 방지를 위해 자리에서 생략!)
	var cur_id: String = _get_hero_id()
	for th: Dictionary in tavern_heroes:
		var hid: String = str(th["id"])
		if hid == cur_id and not needs_initial_hero_pick:
			continue
		var pos: Vector2 = th["pos"] as Vector2
		var ready: float = float(th["ready"])
		var showcase: float = float(th.get("showcase", 0.0))
		var quote_t: float = float(th.get("quote_timer", 0.0))
		var f_sign: float = float(th.get("vis_facing", float(th.get("facing", 1.0))))
		var vis: Dictionary = HERO_VISUALS.get(hid, HERO_VISUALS["paladin"]) as Dictionary
		var sc: Vector2 = vis["scale"] as Vector2
		var wcol: Color = vis["w_col"] as Color

		var is_mv_h: bool = bool(th.get("moving", false))
		var vel_h: Vector2 = th.get("vel", Vector2.ZERO) as Vector2
		var wp_h: float = float(th.get("walk_p", 0.0))
		var breathe: float = sin(anim_clock * 2.4 + pos.y * 0.02) * 0.018
		var hop: float = ((1.0 - cos(wp_h * 2.0)) * 0.5 * 2.2 if is_mv_h else 0.0) + absf(sin(anim_clock * 5.8)) * 2.0 * ready
		var sway: float = (clampf(vel_h.x / 65.0, -1.0, 1.0) * 0.045 + sin(wp_h) * 0.024 if is_mv_h else sin(anim_clock * 1.9 + pos.x * 0.03) * (0.010 + ready * 0.018))
		var h_depth: float = 1.0 + clampf(vel_h.y / 65.0, -1.0, 1.0) * 0.024
		var sc_anim: Vector2 = Vector2((1.0 - breathe) * h_depth, (1.0 + breathe) * h_depth)
		var draw_tex: Texture2D = hero_textures[hid] as Texture2D if hero_textures.has(hid) else null
		if hero_anim_frames.has(hid):
			var th_fr: Array = hero_anim_frames[hid] as Array
			if th_fr.size() >= 8:
				draw_tex = (th_fr[int(floor(wp_h * 0.72)) % 4] as Texture2D) if is_mv_h else (th_fr[4] as Texture2D)

		# 캐릭터별 클릭 시연 모션 (1.45초 — 평면 노랑·파랑 원형 아크 없이 깔끔한 픽셀 동작만 표현!)
		if showcase > 0.0:
			var p: float = clampf(1.0 - showcase / 1.45, 0.0, 1.0)
			var m_type: String = str((HERO_SHOWCASE.get(hid, {}) as Dictionary).get("motion", ""))
			if hero_anim_frames.has(hid):
				var sh_fr: Array = hero_anim_frames[hid] as Array
				if sh_fr.size() >= 8:
					if p < 0.28:
						draw_tex = sh_fr[5] as Texture2D
					elif p < 0.68:
						draw_tex = sh_fr[6] as Texture2D
					else:
						draw_tex = sh_fr[7] as Texture2D
			match m_type:
				"holy_slash":
					hop = sin(minf(1.0, p * 2.0) * PI) * 12.0
					sway = sin(p * TAU * 1.2) * 0.16 * f_sign
				"axe_whirl":
					hop = sin(p * PI) * 14.0
					sway = sin(p * TAU * 2.0) * 0.22 * f_sign
					sc_anim = Vector2(1.10, 0.92)
				"holy_pillar":
					hop = sin(p * PI) * 10.0
					sc_anim = Vector2(0.95, 1.06)
				"wind_shot":
					hop = sin(minf(1.0, p * 2.2) * PI) * 10.0
					sway = -0.15 * f_sign * sin(p * PI)
				"elemental_orbit":
					hop = 4.0 + sin(p * PI) * 8.0
				"beast_spirit":
					hop = sin(p * PI) * 12.0
					sc_anim = Vector2(1.10, 0.92)
					if p > 0.15 and p < 0.72 and druid_form_textures.has(1):
						var wolf_tex: Texture2D = druid_form_textures[1] as Texture2D
						draw_texture_rect(wolf_tex, Rect2(pos + Vector2(-42.0, -56.0), Vector2(84.0, 84.0)), false, Color(0.55, 1.0, 0.68, sin(p * PI) * 0.50))
				"soul_flames":
					hop = 4.0 + sin(p * PI) * 9.0

		var w_sz: Vector2 = Vector2(60.0 * sc.x * sc_anim.x, 60.0 * sc.y * sc_anim.y)
		var is_previewed: bool = (hid == preview_hero_id)
		_draw_ellipse_shadow(pos + Vector2(0.0, w_sz.y * 0.34), 16.0 * sc.x, 6.5 * sc.x, 0.44)

		# 발밑 기준 피벗 회전·호흡 (발이 바닥에서 미끄러지지 않음!)
		draw_set_transform(pos + Vector2(0.0, w_sz.y * 0.5 - hop), sway, Vector2(f_sign, 1.0))
		if draw_tex != null:
			draw_texture_rect(draw_tex, Rect2(-w_sz.x * 0.5, -w_sz.y, w_sz.x, w_sz.y), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		var h_data: Dictionary = GameState.get_hero(hid)
		var h_hov: bool = (hid == hovered_tavern_hero) or is_previewed or (ready > 0.3)
		var tag: String = str(h_data["name"]) + (" [교체]" if h_hov else "")
		var tag_bob: float = sin(anim_clock * 3.0 + pos.x * 0.02) * 1.4
		_draw_world_tag(font, pos + Vector2(0.0, -36.0 + tag_bob), tag, wcol if h_hov else Color(0.84, 0.84, 0.88), h_hov)

		# 클릭 시 머리 위 대사 말풍선
		if quote_t > 0.0:
			var q_txt: String = str((HERO_SHOWCASE.get(hid, {}) as Dictionary).get("quote", ""))
			if q_txt != "":
				var qa: float = clampf(quote_t / 0.5, 0.0, 1.0)
				var bw: float = clampf(float(q_txt.length()) * 9.5 + 26.0, 180.0, 350.0)
				var bx: float = clampf(pos.x - bw * 0.5, 24.0, 1256.0 - bw)
				var by: float = maxf(66.0, pos.y - 84.0)
				var brect: Rect2 = Rect2(bx, by, bw, 32.0)
				draw_rect(brect, Color(0.06, 0.05, 0.09, 0.92 * qa))
				draw_rect(brect, Color(wcol.r, wcol.g, wcol.b, 0.92 * qa), false, 1.6)
				draw_string(font, Vector2(bx + 10.0, by + 21.0), q_txt, HORIZONTAL_ALIGNMENT_CENTER, bw - 20.0, 12, Color(1.0, 0.96, 0.86, qa))

func _draw_ellipse_shadow(center: Vector2, rx: float, ry: float, alpha: float = 0.44) -> void:
	draw_set_transform(center, 0.0, Vector2(1.0, ry / maxf(1.0, rx)))
	draw_circle(Vector2.ZERO, rx, Color(0.0, 0.0, 0.0, alpha))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_stage_biome_details() -> void:
	# 고해상도 32비트 스테이지 배경 원화 위에 덧그리던 거친 벡터 사각형·원·선분 데칼 전면 제거!
	pass

func _draw_dungeon_floor_and_props(font: Font) -> void:
	var room_now: Dictionary = rooms[cur_room_idx]
	var rtype_top: String = str(room_now["type"])
	var cur_rm_lay: String = str(room_now.get("layout", "plaza"))

	# 2.5D 사이드뷰 대작 원화의 풍부한 색감을 100% 살리는 절제된 방 무드 틴트!
	var room_tint: Color = Color(0.96, 0.96, 0.98, 1.0)
	var brazier_col: Color = Color(1.0, 0.50, 0.16)
	var shaft_col: Color = Color(0.84, 0.88, 1.0, 0.045)
	match rtype_top:
		"well":
			room_tint = Color(0.84, 0.96, 1.0, 1.0)
			brazier_col = Color(0.38, 0.92, 1.0)
			shaft_col = Color(0.42, 0.94, 1.0, 0.075)
		"elite":
			room_tint = Color(1.0, 0.82, 0.84, 1.0)
			brazier_col = Color(1.0, 0.24, 0.22)
			shaft_col = Color(1.0, 0.28, 0.24, 0.055)
		"camp":
			room_tint = Color(1.0, 0.92, 0.82, 1.0)
			brazier_col = Color(1.0, 0.62, 0.20)
			shaft_col = Color(1.0, 0.72, 0.32, 0.065)
		"secret", "altar":
			room_tint = Color(0.92, 0.86, 1.0, 1.0)
			brazier_col = Color(0.84, 0.52, 1.0)
			shaft_col = Color(0.95, 0.78, 0.36, 0.075)
		"boss":
			room_tint = Color(1.0, 0.88, 0.86, 1.0)
			brazier_col = Color(1.0, 0.34, 0.14)
			shaft_col = Color(1.0, 0.44, 0.20, 0.065)

	draw_rect(Rect2(-420.0, -420.0, ROOM_W + 840.0, ROOM_H + 840.0), Color(0.022, 0.024, 0.036))
	var bg: Texture2D = stage_bg_texs[current_stage_idx] if current_stage_idx < stage_bg_texs.size() else null
	if bg != null:
		# 신규 16:9 2.5D 사이드뷰 대작 원화 풀블리드 노크롭 렌더!
		draw_texture_rect(bg, Rect2(-80.0, -45.0, ROOM_W + 160.0, ROOM_H + 90.0), false, room_tint)
	else:
		draw_rect(Rect2(0.0, 0.0, ROOM_W, ROOM_H), (STAGE_INFO[current_stage_idx]["bg_tint"] as Color).darkened(0.32))

	# 방 타입별 대각선 볼류메트릭 빛줄기 (요정의 샘 달빛 / 비밀방 성광 / 정예 붉은 빛)
	for ray_r: int in range(3):
		var rx_d: float = 280.0 + float(ray_r) * 380.0 + sin(anim_clock * 0.5 + float(ray_r)) * 24.0
		var ray_p: PackedVector2Array = PackedVector2Array([
			Vector2(rx_d - 60.0, 0.0), Vector2(rx_d + 70.0, 0.0),
			Vector2(rx_d + 220.0, ROOM_H), Vector2(rx_d + 40.0, ROOM_H)
		])
		draw_colored_polygon(ray_p, shaft_col)

	# 방 타입·레이아웃별 고유 건축 환경 변주 & 고품질 32비트 픽셀아트 던전 기믹 렌더링
	RoomRendererMod.draw_room_architecture(self, room_now, current_stage_idx, ROOM_W, ROOM_H, anim_clock)
	StageGimmicksMod.draw_gimmicks(self, room_gimmicks, anim_clock, font, prop_textures)

	# 제단방 및 보스 2페이즈 전용: 은은한 고해상도 32비트 오컬트 불씨 마법진 (선형 와이어프레임 동심원 완전 제거!)
	if rtype_top == "altar":
		var oc_c: Vector2 = Vector2(ROOM_W * 0.50, ROOM_H * 0.50)
		var oc_p: float = 0.80 + sin(anim_clock * 2.2) * 0.20
		if vfx_textures.has("magic_circle"):
			draw_set_transform(oc_c, anim_clock * 0.10, Vector2(1.0, 0.62))
			draw_texture_rect(vfx_textures["magic_circle"] as Texture2D, Rect2(-180.0, -180.0, 360.0, 360.0), false, Color(1.0, 0.68, 0.32, 0.24 * oc_p))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif rtype_top == "boss" and _has_active_boss():
		var is_p2_mc: bool = false
		for en_mc: Dictionary in enemies:
			if bool(en_mc.get("is_boss", false)) and int(en_mc.get("phase", 1)) >= 2:
				is_p2_mc = true
				break
		if is_p2_mc and vfx_textures.has("magic_circle"):
			var oc_b: Vector2 = Vector2(ROOM_W * 0.50, ROOM_H * 0.50)
			var oc_bp: float = 0.78 + sin(anim_clock * 3.0) * 0.22
			draw_set_transform(oc_b, anim_clock * 0.14, Vector2(1.0, 0.62))
			draw_texture_rect(vfx_textures["magic_circle"] as Texture2D, Rect2(-210.0, -210.0, 420.0, 420.0), false, Color(1.0, 0.34, 0.18, 0.26 * oc_bp))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 2.5D 석조 난간 라인을 따라 자연스럽게 배치된 고딕 철제 화로 (허공 배치 0%!)
	var sb_br: Dictionary = _get_stage_arena_bounds()
	var br_y: float = float(sb_br["min_y"]) + 4.0
	var braziers: Array[Vector2] = [
		Vector2(260.0, br_y), Vector2(ROOM_W - 260.0, br_y)
	]
	if rtype_top == "boss":
		braziers.append(Vector2(ROOM_W * 0.50, br_y))
	for bi_f: int in range(braziers.size()):
		var bp_f: Vector2 = braziers[bi_f]
		_draw_ellipse_shadow(bp_f + Vector2(0.0, 20.0), 18.0, 7.5, 0.50)
		if prop_textures.has("iron_brazier"):
			draw_texture_rect(prop_textures["iron_brazier"] as Texture2D, Rect2(bp_f + Vector2(-30.0, -40.0), Vector2(60.0, 60.0)), false)
		else:
			draw_circle(bp_f, 12.0, Color(0.16, 0.14, 0.18, 0.95))
			draw_circle(bp_f + Vector2(0.0, -4.0), 6.5, brazier_col)
	# 하단·상단 유동적 심연 안개 띠 (하데스/할로우나이트식 공간 깊이감!)
	for fog_i: int in range(7):
		var fx: float = fmod(float(fog_i) * (ROOM_W / 6.0) + anim_clock * 18.0, ROOM_W + 160.0) - 80.0
		var fy_w: float = sin(anim_clock * 0.9 + float(fog_i) * 1.4) * 14.0
		draw_set_transform(Vector2(fx, 44.0 + fy_w), 0.0, Vector2(2.4, 0.58))
		draw_circle(Vector2.ZERO, 68.0, Color(0.14, 0.18, 0.28, 0.14))
		draw_set_transform(Vector2(ROOM_W - fx, ROOM_H - 42.0 - fy_w), 0.0, Vector2(2.6, 0.62))
		draw_circle(Vector2.ZERO, 74.0, Color(0.16, 0.14, 0.24, 0.16))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 황금 면사포의 방 / 잿빛 군주 소환전 전용: 왼쪽 벽면 소울라이크 '안개 문 (Fog Gate)' 연출!
	if special_arena_mode == "lord_defense" or special_arena_mode == "veil_duel":
		var fg_y: float = ROOM_H * 0.5
		var fg_p: float = 0.72 + sin(anim_clock * 5.2) * 0.28
		draw_rect(Rect2(44.0, fg_y - 104.0, 34.0, 208.0), Color(0.96, 0.88, 0.64, 0.22 * fg_p))
		for fi_g: int in range(8):
			var my_g: float = fg_y - 86.0 + float(fi_g) * 24.5 + sin(anim_clock * 3.4 + float(fi_g)) * 8.0
			var mx_g: float = 62.0 + cos(anim_clock * 2.8 + float(fi_g) * 1.4) * 10.0
			draw_circle(Vector2(mx_g, my_g), 22.0 + sin(anim_clock * 4.0 + float(fi_g)) * 4.0, Color(0.98, 0.92, 0.74, 0.28 * fg_p))
		draw_line(Vector2(50.0, fg_y - 106.0), Vector2(50.0, fg_y + 106.0), Color(1.0, 0.88, 0.48, 0.92), 4.0)
		var fg_lbl: String = "안개 문 — 도전자 침입 %.1fs" % lord_fog_delay if (special_arena_mode == "lord_defense" and lord_fog_delay > 0.0) else "심연의 안개 문"
		_draw_world_tag(font, Vector2(140.0, fg_y - 106.0), fg_lbl, Color(1.0, 0.90, 0.52), true)

	# 스테이지 1~5 고유 바닥 환경 소품 (숲 포자 / 묘비·안개 / 용암 균열 / 빙하 결정 / 고대 용뼈)
	_draw_stage_biome_details()

	# 절제된 전장의 검흔(거친 빨간 타원·검정 원형 분화구 전면 제거 -> 미세한 석재 균열·칼자국만 유지!)
	for sc_b: Dictionary in battle_scars:
		var scp: Vector2 = sc_b["pos"] as Vector2
		var scd: Vector2 = (sc_b["dir"] as Vector2).normalized()
		if scd.length() < 0.01:
			scd = Vector2.RIGHT
		var scr: float = clampf(float(sc_b["r"]), 10.0, 28.0)
		var sck: String = str(sc_b["kind"])
		if sck == "slash":
			draw_line(scp - scd * scr, scp + scd * scr, Color(0.02, 0.015, 0.03, 0.52), 2.4)
			draw_line(scp - scd * (scr * 0.65), scp + scd * (scr * 0.65), Color(0.32, 0.24, 0.22, 0.26), 1.0)
		elif sck == "crater":
			# 거대 검은 원 제거 -> 날카로운 미세 석재 균열 4갈래만 표현
			for cr_k: int in range(4):
				var cra: float = float(cr_k) * (TAU / 4.0) + 0.35 + scp.x * 0.01
				var p_mid: Vector2 = scp + Vector2.RIGHT.rotated(cra + 0.14) * (scr * 0.45)
				var p_end: Vector2 = scp + Vector2.RIGHT.rotated(cra) * (scr * 0.85)
				draw_line(scp, p_mid, Color(0.03, 0.02, 0.03, 0.48), 1.6)
				draw_line(p_mid, p_end, Color(0.03, 0.02, 0.03, 0.30), 1.1)

	# 폐허 은폐 수풀/안개 구역 (진입 시 은신 & 기습 치명타 +35%!)
	for sp_draw: Dictionary in room_stealth_patches:
		var spp: Vector2 = sp_draw["pos"] as Vector2
		var spr: float = float(sp_draw["r"])
		draw_set_transform(spp, 0.0, Vector2(1.08, 0.68))
		draw_circle(Vector2.ZERO, spr, Color(0.07, 0.22, 0.16, 0.46))
		draw_arc(Vector2.ZERO, spr, 0.0, TAU, 24, Color(0.32, 0.76, 0.56, 0.36), 1.6)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for bi_g: int in range(7):
			var ba_g: float = float(bi_g) * 0.92
			var gp: Vector2 = spp + Vector2(cos(ba_g) * spr * 0.52, sin(ba_g) * spr * 0.30)
			var sw_g: float = sin(anim_clock * 3.0 + float(bi_g)) * 3.0
			draw_line(gp, gp + Vector2(sw_g, -14.0), Color(0.18, 0.54, 0.38, 0.74), 2.4)

	# 비룡 알 둥지 생태계 오브젝트 (ST3~5 — 32비트 픽셀 화산 비룡 알 스프라이트!)
	for nd_v: Dictionary in dragon_egg_nests:
		var np_v: Vector2 = nd_v["pos"] as Vector2
		var ht_v: bool = bool(nd_v["hatched"])
		if not ht_v:
			var wob_e: float = sin(anim_clock * 14.0) * 2.5 if float(nd_v["hatch_t"]) < 4.0 else 0.0
			_draw_ellipse_shadow(np_v + Vector2(0.0, 14.0), 22.0, 9.0, 0.52)
			if vfx_textures.has("dragon_egg"):
				draw_texture_rect(vfx_textures["dragon_egg"] as Texture2D, Rect2(np_v.x - 28.0 + wob_e, np_v.y - 34.0, 56.0, 56.0), false)
			else:
				draw_circle(np_v + Vector2(wob_e, -8.0), 11.0, Color(0.86, 0.34, 0.16, 0.96))
			draw_string_outline(font, np_v + Vector2(-42.0, -34.0), "비룡 알 (%.0fs)" % maxf(0.0, float(nd_v["hatch_t"])), HORIZONTAL_ALIGNMENT_CENTER, 84.0, 10, 3, Color(0.02, 0.01, 0.02, 0.92))
			draw_string(font, np_v + Vector2(-42.0, -34.0), "비룡 알 (%.0fs)" % maxf(0.0, float(nd_v["hatch_t"])), HORIZONTAL_ALIGNMENT_CENTER, 84.0, 10, Color(1.0, 0.82, 0.40))

	# 32비트 단조 강철 팔각 바닥 가시 함정 (구버전 회색 4칸 네모 완전 교체!)
	for fs_d: Dictionary in room_floor_spikes:
		var fsp_d: Vector2 = fs_d["pos"] as Vector2
		var cyc_d: float = fmod(anim_clock + float(fs_d["phase"]), 4.2)
		var is_up: bool = (cyc_d >= 2.8 and cyc_d <= 3.7)
		var is_warn: bool = (cyc_d >= 2.1 and cyc_d < 2.8)
		var sp_key: String = "spike_up" if is_up else "spike_down"
		if vfx_textures.has(sp_key):
			var sp_tint: Color = Color(1.30, 0.88, 0.64, 1.0) if is_warn else Color(0.95, 0.95, 0.98, 0.96)
			var warn_shk: float = sin(anim_clock * 36.0) * 1.4 if is_warn else 0.0
			draw_texture_rect(vfx_textures[sp_key] as Texture2D, Rect2(fsp_d.x - 36.0 + warn_shk, fsp_d.y - 38.0, 72.0, 72.0), false, sp_tint)

	# 적 선딜(Windup) 바닥 진홍 돌진 예고선 (저스트 패링/직전 회피 타이밍 박진감 극대화!)
	for e_w: Dictionary in enemies:
		var wt_e: float = float(e_w.get("windup", 0.0))
		if wt_e > 0.0:
			var wmax_e: float = maxf(0.1, float(e_w.get("windup_max", 0.30)))
			var wp_e: float = clampf(1.0 - wt_e / wmax_e, 0.0, 1.0)
			var ep_w: Vector2 = e_w["pos"] as Vector2
			var wd_e: Vector2 = (e_w.get("windup_dir", Vector2.RIGHT) as Vector2).normalized()
			var wlen: float = 128.0 if str(e_w.get("windup_type", "")) == "charge" else 88.0
			var wperp: Vector2 = Vector2(-wd_e.y, wd_e.x)
			var t_poly: PackedVector2Array = PackedVector2Array([
				ep_w - wperp * 12.0, ep_w + wd_e * (wlen * (0.4 + 0.6 * wp_e)) - wperp * 4.0,
				ep_w + wd_e * (wlen * (0.4 + 0.6 * wp_e)) + wperp * 4.0, ep_w + wperp * 12.0
			])
			draw_colored_polygon(t_poly, Color(1.0, 0.22, 0.16, 0.22 + 0.36 * wp_e))
			draw_line(ep_w, ep_w + wd_e * wlen, Color(1.0, 0.76, 0.36, 0.45 + 0.50 * wp_e), 2.2)

	# 자인언트 슬레이어식 발광 '룬 포획기' 오브젝티브 결계 링 (월드 공간 0/N 진행 바 포함!)
	if not capture_ring.is_empty():
		var cr_pos: Vector2 = capture_ring["pos"] as Vector2
		var cr_r: float = float(capture_ring["r"])
		var cr_act: bool = bool(capture_ring["active"])
		var cr_done: bool = bool(capture_ring["done"])
		var cr_cur: float = float(capture_ring["cur"])
		var cr_goal: float = maxf(1.0, float(capture_ring["goal"]))
		var cr_ratio: float = clampf(cr_cur / cr_goal, 0.0, 1.0)
		draw_set_transform(cr_pos, 0.0, Vector2(1.0, 0.68))
		if cr_done:
			draw_arc(Vector2.ZERO, cr_r, 0.0, TAU, 40, Color(0.35, 0.96, 0.72, 0.32), 2.4)
		elif cr_act:
			# 활성화 상태: 회전하는 톱니 룬 청록 결계 링
			draw_circle(Vector2.ZERO, cr_r, Color(0.18, 0.86, 0.96, 0.12))
			draw_arc(Vector2.ZERO, cr_r, 0.0, TAU, 48, Color(0.35, 0.96, 1.0, 0.92), 3.4)
			draw_arc(Vector2.ZERO, cr_r * 0.86, -anim_clock * 1.4, -anim_clock * 1.4 + TAU * cr_ratio, 36, Color(0.75, 1.0, 0.98, 0.95), 4.2)
			for sp_i: int in range(12):
				var sa_r: float = anim_clock * 0.85 + float(sp_i) * (TAU / 12.0)
				var v_in: Vector2 = Vector2.RIGHT.rotated(sa_r) * (cr_r - 4.0)
				var v_out: Vector2 = Vector2.RIGHT.rotated(sa_r) * (cr_r + 16.0)
				var v_s1: Vector2 = Vector2.RIGHT.rotated(sa_r - 0.09) * cr_r
				var v_s2: Vector2 = Vector2.RIGHT.rotated(sa_r + 0.09) * cr_r
				draw_colored_polygon(PackedVector2Array([v_out, v_s1, v_in, v_s2]), Color(0.45, 0.98, 1.0, 0.88))
		else:
			# 대기 상태: 맥동하는 노란색 활성화 안내 링
			var wp_c: float = 0.75 + sin(anim_clock * 5.0) * 0.25
			draw_circle(Vector2.ZERO, cr_r, Color(1.0, 0.84, 0.26, 0.08 * wp_c))
			draw_arc(Vector2.ZERO, cr_r, 0.0, TAU, 44, Color(1.0, 0.86, 0.30, 0.86 * wp_c), 3.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# 월드 공간 진행 게이지 바 (0/N)
		if not cr_done:
			var bar_w: float = 128.0
			var bx_c: float = cr_pos.x - bar_w * 0.5
			var by_c: float = cr_pos.y + cr_r * 0.68 + 14.0
			draw_rect(Rect2(bx_c, by_c, bar_w, 10.0), Color(0.04, 0.05, 0.08, 0.88))
			draw_rect(Rect2(bx_c + 2.0, by_c + 2.0, (bar_w - 4.0) * cr_ratio, 6.0), Color(0.35, 0.96, 1.0) if cr_act else Color(1.0, 0.86, 0.30))
			draw_rect(Rect2(bx_c, by_c, bar_w, 10.0), Color(0.70, 0.96, 1.0, 0.85), false, 1.2)
			var cr_lbl: String = "룬 포획기 %d / %d" % [int(floor(cr_cur)), int(cr_goal)] if cr_act else "룬 포획기 진입하여 활성화!"
			draw_string(font, Vector2(cr_pos.x - 105.0, by_c + 25.0), cr_lbl, HORIZONTAL_ALIGNMENT_CENTER, 210.0, 12, Color(0.70, 0.98, 1.0) if cr_act else Color(1.0, 0.92, 0.45))

	var room: Dictionary = rooms[cur_room_idx]
	var rtype_cur: String = str(room["type"])

	# 동·서·남·북 4방향 할로우 나이트식 관문 / 철창 숏컷 / 칼로 부수는 숨겨진 균열 벽!
	if bool(room["cleared"]):
		var pulse: float = 0.78 + sin(anim_clock * 4.0) * 0.22
		for p: Dictionary in _get_room_exit_portals():
			var ppos: Vector2 = p["pos"] as Vector2
			var prect: Rect2 = p["rect"] as Rect2
			var pdir: String = str(p.get("dir", "E"))
			var gk: String = str(p.get("gate_kind", "normal"))
			var is_horiz: bool = (pdir == "N" or pdir == "S")
			var in_vec: Vector2 = Vector2(0.0, 1.0) if pdir == "N" else (Vector2(0.0, -1.0) if pdir == "S" else (Vector2(1.0, 0.0) if pdir == "W" else Vector2(-1.0, 0.0)))

			if gk == "secret_wall":
				# 숨겨진 균열 벽: 겉보기엔 석벽이나 미세한 금과 자수정-황금 불씨가 새어 나옴! (3타 파괴)
				var sw_fl: float = secret_wall_flash
				var sw_col: Color = Color(0.95, 0.85, 1.0, 0.85) if sw_fl > 0.1 else Color(0.14, 0.12, 0.18, 0.96)
				draw_rect(prect, sw_col)
				draw_rect(prect, Color(0.46, 0.36, 0.58, 0.72), false, 2.0)
				# 균열 선 (남은 HP가 줄수록 균열이 커지고 빛이 강해짐!)
				var cr_a: float = (0.48 + float(3 - secret_wall_hp) * 0.24) * pulse
				var cr_c: Color = Color(0.86, 0.58, 1.0, cr_a)
				draw_line(ppos + Vector2(-8.0, -28.0), ppos + Vector2(6.0, -4.0), cr_c, 2.2)
				draw_line(ppos + Vector2(6.0, -4.0), ppos + Vector2(-6.0, 22.0), cr_c, 2.2)
				if secret_wall_hp <= 2:
					draw_line(ppos + Vector2(-12.0, 6.0), ppos + Vector2(10.0, -16.0), Color(1.0, 0.88, 0.56, cr_a), 2.4)
				if secret_wall_hp <= 1:
					draw_line(ppos + Vector2(-10.0, -18.0), ppos + Vector2(12.0, 18.0), Color(1.0, 0.94, 0.68, 0.95), 2.8)
				draw_circle(ppos, 18.0 + float(3 - secret_wall_hp) * 8.0, Color(0.76, 0.44, 1.0, 0.10 + float(3 - secret_wall_hp) * 0.08))
				continue

			# 양측 석조 아치 문주(필라스터)
			if is_horiz:
				draw_rect(Rect2(prect.position.x - 14.0, prect.position.y, 14.0, prect.size.y), Color(0.14, 0.13, 0.18, 0.96))
				draw_rect(Rect2(prect.position.x - 14.0, prect.position.y, 14.0, prect.size.y), Color(0.68, 0.56, 0.34, 0.72), false, 1.4)
				draw_rect(Rect2(prect.position.x + prect.size.x, prect.position.y, 14.0, prect.size.y), Color(0.14, 0.13, 0.18, 0.96))
				draw_rect(Rect2(prect.position.x + prect.size.x, prect.position.y, 14.0, prect.size.y), Color(0.68, 0.56, 0.34, 0.72), false, 1.4)
			else:
				draw_rect(Rect2(prect.position.x - 4.0, prect.position.y - 14.0, prect.size.x + 8.0, 14.0), Color(0.14, 0.13, 0.18, 0.96))
				draw_rect(Rect2(prect.position.x - 4.0, prect.position.y - 14.0, prect.size.x + 8.0, 14.0), Color(0.68, 0.56, 0.34, 0.72), false, 1.4)
				draw_rect(Rect2(prect.position.x - 4.0, prect.position.y + prect.size.y, prect.size.x + 8.0, 14.0), Color(0.14, 0.13, 0.18, 0.96))
				draw_rect(Rect2(prect.position.x - 4.0, prect.position.y + prect.size.y, prect.size.x + 8.0, 14.0), Color(0.68, 0.56, 0.34, 0.72), false, 1.4)

			if gk == "shortcut_locked":
				# 잠긴 고딕 철창 숏컷 문
				draw_rect(prect, Color(0.06, 0.05, 0.09, 0.88))
				for bi_g: int in range(5):
					if is_horiz:
						var bx_g: float = prect.position.x + 12.0 + float(bi_g) * 22.0
						draw_line(Vector2(bx_g, prect.position.y), Vector2(bx_g, prect.position.y + prect.size.y), Color(0.46, 0.44, 0.52, 0.95), 4.2)
					else:
						var by_g: float = prect.position.y + 12.0 + float(bi_g) * 22.0
						draw_line(Vector2(prect.position.x, by_g), Vector2(prect.position.x + prect.size.x, by_g), Color(0.46, 0.44, 0.52, 0.95), 4.2)
				draw_rect(prect, Color(0.76, 0.36, 0.28, 0.80), false, 2.0)
				if player_pos.distance_to(ppos) < 130.0:
					_draw_world_tag(font, ppos + in_vec * 48.0, "잠긴 철창 숏컷 (반대편 레버로 개방)", Color(0.95, 0.56, 0.42), true)
			elif gk == "boss":
				# 군주의 안개 문: 강렬한 진홍-황금 안개 커튼 + 빛줄기
				var b_len: float = 96.0
				var perp_b: Vector2 = Vector2(-in_vec.y, in_vec.x)
				var sp_b: PackedVector2Array = PackedVector2Array([
					ppos - perp_b * 48.0, ppos + in_vec * b_len - perp_b * 68.0,
					ppos + in_vec * b_len + perp_b * 68.0, ppos + perp_b * 48.0
				])
				draw_colored_polygon(sp_b, Color(1.0, 0.36, 0.16, 0.15 * pulse))
				for fg: int in range(6):
					var off_f: float = -44.0 + float(fg) * 17.6 + sin(anim_clock * 3.6 + float(fg)) * 5.0
					draw_circle(ppos + perp_b * off_f, 18.0 + sin(anim_clock * 4.2 + float(fg)) * 3.5, Color(1.0, 0.54, 0.20, 0.34 * pulse))
				draw_line(ppos - perp_b * 54.0, ppos + perp_b * 54.0, Color(1.0, 0.84, 0.38, 0.94), 3.4)
			else:
				# 개방 통로 (일반 / 열린 숏컷 / 선술집): 바닥으로 스며드는 룬 빛 + 부유 불티 (스포일러 없음!)
				var g_col: Color = Color(1.0, 0.86, 0.38) if (gk == "shortcut_open" or gk == "tavern") else Color(0.76, 0.86, 0.96)
				var perp_n: Vector2 = Vector2(-in_vec.y, in_vec.x)
				var sp_n: PackedVector2Array = PackedVector2Array([
					ppos - perp_n * 44.0, ppos + in_vec * 82.0 - perp_n * 58.0,
					ppos + in_vec * 82.0 + perp_n * 58.0, ppos + perp_n * 44.0
				])
				draw_colored_polygon(sp_n, Color(g_col.r, g_col.g, g_col.b, 0.12 * pulse))
				for wg: int in range(5):
					var off_w: float = -36.0 + float(wg) * 18.0 + sin(anim_clock * 3.0 + float(wg) * 1.4) * 4.5
					draw_circle(ppos + perp_n * off_w, 13.5, Color(g_col.r, g_col.g, g_col.b, 0.24 * pulse))
				draw_line(ppos - perp_n * 50.0, ppos + perp_n * 50.0, Color(g_col.r, g_col.g, g_col.b, 0.78 * pulse), 2.4)
				for em_g: int in range(3):
					var emt: float = fmod(anim_clock * 0.72 + float(em_g) * 0.33, 1.0)
					var emp: Vector2 = ppos + in_vec * (emt * 52.0) + perp_n * ((float(em_g) - 1.0) * 26.0 + sin(anim_clock * 3.0 + float(em_g)) * 6.0)
					draw_circle(emp, (1.0 - emt) * 3.0 + 1.0, Color(1.0, 0.94, 0.76, (1.0 - emt) * 0.78))
				if gk == "tavern" and player_pos.distance_to(ppos) < 130.0:
					_draw_world_tag(font, ppos + in_vec * 48.0, "여명의 선술집으로 귀환", Color(1.0, 0.88, 0.48), true)

		# 철창 숏컷 레버 렌더링 (32비트 단조 석조·청동 레버 스프라이트!)
		if bool(room.get("has_lever", false)):
			var lvp: Vector2 = room.get("lever_pos", Vector2(ROOM_W * 0.5, ROOM_H - 126.0)) as Vector2
			var lv_near: bool = player_pos.distance_to(lvp) < 105.0
			_draw_ellipse_shadow(lvp + Vector2(0.0, 16.0), 22.0, 8.0, 0.52)
			var lv_key: String = "prop_lever_on" if shortcut_gate_open else "prop_lever_off"
			if prop_textures.has(lv_key):
				draw_texture_rect(prop_textures[lv_key] as Texture2D, Rect2(lvp.x - 26.0, lvp.y - 36.0, 52.0, 52.0), false)
			else:
				draw_rect(Rect2(lvp + Vector2(-14.0, -4.0), Vector2(28.0, 18.0)), Color(0.20, 0.19, 0.24))
			if not shortcut_gate_open:
				_draw_world_tag(font, lvp + Vector2(0.0, -38.0), "철창 숏컷 레버 [E]" if lv_near else "숏컷 레버", Color(1.0, 0.88, 0.44), lv_near)
			else:
				_draw_world_tag(font, lvp + Vector2(0.0, -38.0), "숏컷 개방 완료", Color(0.52, 0.94, 0.64), false)

		# 도란 퀘스트 2단계: 선대 원정대의 고대 화로 (미점화 -> [E] 점화 시 황금 불꽃 점등!)
		if doran_event_kind == "brazier":
			var bz_p: Vector2 = doran_event_pos
			var bz_near: bool = player_pos.distance_to(bz_p) < 116.0
			_draw_ellipse_shadow(bz_p + Vector2(0.0, 18.0), 26.0, 11.0, 0.52)
			var bowl_b: PackedVector2Array = PackedVector2Array([
				bz_p + Vector2(-22.0, -6.0), bz_p + Vector2(22.0, -6.0),
				bz_p + Vector2(15.0, 14.0), bz_p + Vector2(-15.0, 14.0)
			])
			draw_colored_polygon(bowl_b, Color(0.18, 0.16, 0.20, 0.98))
			draw_polyline(PackedVector2Array([bowl_b[0], bowl_b[1], bowl_b[2], bowl_b[3], bowl_b[0]]), Color(0.76, 0.62, 0.34, 0.92), 1.8)
			if doran_event_done_in_room:
				if not vfx_flames_gold.is_empty():
					var bf_i: int = int(floor(anim_clock * 10.0)) % vfx_flames_gold.size()
					draw_texture_rect(vfx_flames_gold[bf_i], Rect2(bz_p.x - 24.0, bz_p.y - 54.0, 48.0, 56.0), false)
				_draw_world_tag(font, bz_p + Vector2(0.0, -48.0), "고대 화로 점화 완료", Color(1.0, 0.90, 0.44), false)
			elif bool(room_now.get("cleared", false)):
				_draw_world_tag(font, bz_p + Vector2(0.0, -34.0), "고대 화로 불씨 점화 [E]" if bz_near else "식어버린 고대 화로", Color(1.0, 0.88, 0.40), bz_near)

		# 보스 관문 직전 바닥: 소울라이크·카잔식 '등불 기사 도란 황금 조력 소환 사인 [E]'!
		if _has_boss_summon_sign_here():
			var sp_g: Vector2 = Vector2(ROOM_W - 156.0, ROOM_H * 0.5 + 96.0)
			var gp_s: float = 0.68 + sin(anim_clock * 4.8) * 0.32
			draw_set_transform(sp_g, 0.0, Vector2(1.0, 0.56))
			draw_circle(Vector2.ZERO, 34.0 * (1.08 if doran_summoned else 0.94), Color(1.0, 0.80, 0.26, (0.28 if doran_summoned else 0.14) * gp_s))
			draw_arc(Vector2.ZERO, 30.0, 0.0, TAU, 28, Color(1.0, 0.88, 0.38, (0.98 if doran_summoned else 0.78) * gp_s), 2.4 if doran_summoned else 1.8)
			draw_arc(Vector2.ZERO, 18.0, anim_clock * 1.8, anim_clock * 1.8 + PI * 1.5, 20, Color(1.0, 0.96, 0.68, 0.85 * gp_s), 1.6)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_line(sp_g + Vector2(-14.0, -3.0), sp_g + Vector2(14.0, 3.0), Color(1.0, 0.94, 0.58, 0.90 * gp_s), 2.0)
			draw_line(sp_g + Vector2(-10.0, 5.0), sp_g + Vector2(10.0, -5.0), Color(1.0, 0.82, 0.32, 0.85 * gp_s), 1.6)
			var sign_txt: String = "도란 조력 대기 중 — 보스방 동행! ([E] 취소)" if doran_summoned else "등불 기사 도란 소환 사인 [E] (보스전 조력)"
			draw_string_outline(font, sp_g + Vector2(-128.0, -30.0), sign_txt, HORIZONTAL_ALIGNMENT_CENTER, 256.0, 11, 3, Color(0.02, 0.01, 0.02, 0.94))
			draw_string(font, sp_g + Vector2(-128.0, -30.0), sign_txt, HORIZONTAL_ALIGNMENT_CENTER, 256.0, 11, Color(1.0, 0.94, 0.52) if doran_summoned else Color(1.0, 0.84, 0.42))

	# 디아블로·엘든링식 고대 룬 석주 엄폐물 (신규 32비트 픽셀 아트 rune_pillar 우선 적용!)
	for pl: Dictionary in room_pillars:
		var plp: Vector2 = pl["pos"] as Vector2
		_draw_ellipse_shadow(plp + Vector2(0.0, 26.0), 32.0, 14.0, 0.56)
		if prop_textures.has("rune_pillar"):
			draw_circle(plp + Vector2(0.0, -8.0), 34.0, Color(0.32, 0.86, 0.92, 0.08))
			draw_texture_rect(prop_textures["rune_pillar"] as Texture2D, Rect2(plp - Vector2(44.0, 68.0), Vector2(88.0, 96.0)), false)
		elif prop_textures.has("pillar"):
			draw_texture_rect(prop_textures["pillar"] as Texture2D, Rect2(plp - Vector2(36.0, 52.0), Vector2(72.0, 86.0)), false)
		else:
			draw_rect(Rect2(plp - Vector2(18.0, 40.0), Vector2(36.0, 62.0)), Color(0.28, 0.26, 0.32))
			draw_rect(Rect2(plp - Vector2(18.0, 40.0), Vector2(36.0, 62.0)), Color(0.54, 0.50, 0.58), false, 2.0)

	# 디아블로식 축복 성소 (32비트 단조 고대 성소 오벨리스크 스프라이트!)
	if bool(room.get("has_shrine", false)):
		var sp_p: Vector2 = room["shrine_pos"] as Vector2
		var used_s: bool = bool(room.get("shrine_used", false))
		var sk: String = str(room.get("shrine_kind", "frenzy"))
		var scol: Color = Color(1.0, 0.38, 0.22) if sk == "frenzy" else (Color(0.38, 0.94, 1.0) if sk == "haste" else Color(1.0, 0.88, 0.38))
		var sname: String = "광란의 성소 [E]" if sk == "frenzy" else ("신속의 성소 [E]" if sk == "haste" else "수호의 성소 [E]")
		_draw_ellipse_shadow(sp_p + Vector2(0.0, 22.0), 26.0, 11.0, 0.48)
		if prop_textures.has("gimmick_soul_lantern"):
			var sh_tint: Color = Color(0.45, 0.44, 0.50, 0.88) if used_s else Color(0.55 + scol.r * 0.65, 0.55 + scol.g * 0.65, 0.55 + scol.b * 0.65, 1.0)
			draw_texture_rect(prop_textures["gimmick_soul_lantern"] as Texture2D, Rect2(sp_p.x - 32.0, sp_p.y - 54.0, 64.0, 74.0), false, sh_tint)
		else:
			draw_rect(Rect2(sp_p + Vector2(-14.0, -18.0), Vector2(28.0, 38.0)), Color(0.20, 0.18, 0.24))
		if not used_s:
			_draw_world_tag(font, sp_p + Vector2(0.0, -58.0), sname, scol, player_pos.distance_to(sp_p) < 110.0)
		else:
			_draw_world_tag(font, sp_p + Vector2(0.0, -54.0), "성소 사용됨", Color(0.62, 0.62, 0.68), false)

	if rtype_cur == "well":
		_draw_ellipse_shadow(Vector2(ROOM_W * 0.5, ROOM_H * 0.5 + 32.0), 42.0, 18.0, 0.45)
		_draw_npc(Vector2(ROOM_W * 0.5, ROOM_H * 0.5), "well", 92.0, Color(0.3, 0.8, 1.0))
		_draw_world_tag(font, Vector2(ROOM_W * 0.5, ROOM_H * 0.5 - 52.0), "축복의 화로 · 요정의 샘 [E]", Color(0.55, 0.95, 1.0), player_pos.distance_to(Vector2(ROOM_W * 0.5, ROOM_H * 0.5)) < 110.0)
	elif rtype_cur == "cartographer":
		# 할로우 나이트 코니퍼 오마주: 방랑 지도 제작자 카르토 + 흩어진 양피지 지도 + 따뜻한 등불!
		var cp_n: Vector2 = Vector2(ROOM_W * 0.52, ROOM_H * 0.44)
		var cp_near: bool = player_pos.distance_to(cp_n) < 115.0
		var cp_flk: float = 0.90 + sin(anim_clock * 6.5) * 0.10
		draw_circle(cp_n, 155.0 * cp_flk, Color(1.0, 0.74, 0.30, 0.14))
		draw_circle(cp_n, 64.0 * cp_flk, Color(1.0, 0.88, 0.46, 0.14))
		# 바닥에 흩어진 양피지 쪽지들
		var scraps: Array[Vector2] = [Vector2(-54.0, 26.0), Vector2(46.0, 22.0), Vector2(-24.0, 46.0), Vector2(68.0, -14.0), Vector2(-72.0, -10.0)]
		for sc_o: Vector2 in scraps:
			draw_rect(Rect2(cp_n + sc_o, Vector2(18.0, 12.0)), Color(0.88, 0.80, 0.60, 0.86))
			draw_rect(Rect2(cp_n + sc_o, Vector2(18.0, 12.0)), Color(0.38, 0.28, 0.16, 0.82), false, 1.0)
		_draw_ellipse_shadow(cp_n + Vector2(0.0, 26.0), 22.0, 9.0, 0.52)
		_draw_npc(cp_n + Vector2(0.0, sin(anim_clock * 2.4) * 2.0), "shadow", 72.0, Color(0.86, 0.74, 0.46))
		var c_lbl: String = "방랑 지도 제작자 카르토 (지도 보유 중)" if stage_map_bought else "방랑 지도 제작자 카르토 [E] (구역 지도 30G)"
		_draw_world_tag(font, cp_n + Vector2(0.0, -44.0), c_lbl, Color(1.0, 0.88, 0.48), cp_near or not stage_map_bought)
	elif rtype_cur == "altar" and not bool(room["altar_used"]):
		var altar_pos: Vector2 = Vector2(ROOM_W * 0.5, ROOM_H * 0.5)
		_draw_ellipse_shadow(altar_pos + Vector2(0.0, 32.0), 40.0, 18.0, 0.48)
		if prop_textures.has("altar"):
			var a_tex: Texture2D = prop_textures["altar"] as Texture2D
			draw_texture_rect(a_tex, Rect2(altar_pos - Vector2(44.0, 44.0), Vector2(88.0, 88.0)), false)
		else:
			draw_circle(altar_pos, 32.0, Color(0.65, 0.08, 0.14))
		draw_string(font, altar_pos + Vector2(-54.0, -52.0), "피의 제단 [E]", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.35, 0.35))
	elif rtype_cur == "camp":
		var camp_c: Vector2 = Vector2(ROOM_W * 0.5, ROOM_H * 0.45)
		# 모닥불 & 야영 양탄자
		draw_rect(Rect2(camp_c + Vector2(-78.0, -14.0), Vector2(156.0, 68.0)), Color(0.38, 0.14, 0.16, 0.82))
		draw_rect(Rect2(camp_c + Vector2(-78.0, -14.0), Vector2(156.0, 68.0)), Color(0.88, 0.68, 0.30, 0.85), false, 2.0)
		var fire_p: float = 12.0 + sin(anim_clock * 11.0) * 3.0
		draw_circle(camp_c + Vector2(-95.0, 14.0), fire_p + 6.0, Color(1.0, 0.45, 0.10, 0.35))
		draw_circle(camp_c + Vector2(-95.0, 14.0), fire_p, Color(1.0, 0.72, 0.22, 0.92))
		_draw_ellipse_shadow(camp_c + Vector2(0.0, -2.0), 26.0, 11.0, 0.44)
		_draw_npc(camp_c + Vector2(0.0, -24.0), "merchant", 68.0, Color(0.25, 0.72, 0.42))
		draw_string(font, camp_c + Vector2(-72.0, -64.0), "방랑 야영 상인 [E]", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.90, 0.48))
	elif rtype_cur == "rescue":
		var r_pos: Vector2 = Vector2(ROOM_W * 0.5, ROOM_H * 0.32)
		_draw_ellipse_shadow(r_pos + Vector2(0.0, 26.0), 28.0, 12.0, 0.44)
		_draw_npc(r_pos, "fairy", 64.0, Color(0.55, 0.96, 1.0))
		if not bool(room.get("rescued", false)):
			draw_rect(Rect2(r_pos + Vector2(-28.0, -30.0), Vector2(56.0, 58.0)), Color(0.68, 0.68, 0.76, 0.88), false, 2.4)
			for bar_i: int in range(-1, 2):
				draw_line(r_pos + Vector2(float(bar_i) * 14.0, -30.0), r_pos + Vector2(float(bar_i) * 14.0, 28.0), Color(0.68, 0.68, 0.76, 0.85), 2.0)
			var r_lbl: String = "정찰병 구출 [E]" if bool(room["cleared"]) else "갇힌 정찰병 (적 처치 필요)"
			draw_string(font, r_pos + Vector2(-72.0, -40.0), r_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.92, 0.45))
		else:
			draw_string(font, r_pos + Vector2(-58.0, -40.0), "구출 완료! (비밀 개방)", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.55, 0.98, 0.75))
	elif rtype_cur == "secret":
		var s_pos: Vector2 = Vector2(ROOM_W * 0.5, ROOM_H * 0.5)
		var sg: float = 0.7 + sin(anim_clock * 5.0) * 0.25
		draw_set_transform(s_pos, 0.0, Vector2(1.0, 0.65))
		draw_arc(Vector2.ZERO, 56.0, 0.0, TAU, 36, Color(0.78, 0.48, 1.0, sg), 3.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if not bool(room.get("secret_claimed", false)):
			draw_circle(s_pos, 22.0, Color(0.75, 0.42, 1.0, 0.55))
			draw_circle(s_pos, 11.0, Color(1.0, 0.92, 1.0, 0.95))
			draw_string(font, s_pos + Vector2(-78.0, -42.0), "고대 비경 성물 [E]", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.90, 0.76, 1.0))
		else:
			draw_string(font, s_pos + Vector2(-56.0, -34.0), "비경 성물 획득 완료", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.72, 0.68, 0.82))

	# 전투/정예/구출 클리어 시 중앙 주술 3택 1 제단 (압솔룸식 주술 체득)
	if bool(room.get("has_ritual", false)) and bool(room["cleared"]) and not bool(room.get("ritual_claimed", false)):
		var rp: Vector2 = Vector2(ROOM_W * 0.5, ROOM_H * 0.52)
		var r_bob: float = sin(anim_clock * 4.5) * 4.0
		draw_set_transform(rp + Vector2(0.0, 14.0), 0.0, Vector2(1.0, 0.58))
		draw_arc(Vector2.ZERO, 30.0, 0.0, TAU, 28, Color(0.42, 0.92, 1.0, 0.85), 2.5)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_circle(rp + Vector2(0.0, -10.0 + r_bob), 16.0, Color(0.35, 0.85, 1.0, 0.45))
		draw_circle(rp + Vector2(0.0, -10.0 + r_bob), 9.0, Color(1.0, 0.98, 0.88, 0.96))
		draw_string(font, rp + Vector2(-72.0, -38.0), "주술 체득 제단 [E]", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.65, 0.98, 1.0))

	if bool(room["has_chest"]) and not bool(room["chest_opened"]):
		var cp: Vector2 = room["chest_pos"] as Vector2
		# 디아블로식 전설 전리품 빛줄기
		draw_rect(Rect2(cp.x - 12.0, cp.y - 165.0, 24.0, 165.0), Color(1.0, 0.84, 0.26, 0.14))
		draw_rect(Rect2(cp.x - 4.0, cp.y - 165.0, 8.0, 165.0), Color(1.0, 0.96, 0.68, 0.34))
		_draw_ellipse_shadow(cp + Vector2(0.0, 20.0), 26.0, 12.0, 0.44)
		if chest_textures.size() > 0:
			draw_texture_rect(chest_textures[0], Rect2(cp - Vector2(28.0, 28.0), Vector2(56.0, 56.0)), false)
		else:
			draw_rect(Rect2(cp - Vector2(18.0, 14.0), Vector2(36.0, 28.0)), Color(0.85, 0.65, 0.2))
		draw_string(font, cp + Vector2(-36.0, -34.0), "보물상자 [E]", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.9, 0.45))

	if bool(room["has_book"]) and not bool(room["book_opened"]):
		var bp: Vector2 = room["book_pos"] as Vector2
		draw_rect(Rect2(bp.x - 10.0, bp.y - 155.0, 20.0, 155.0), Color(0.68, 0.42, 1.0, 0.15))
		draw_rect(Rect2(bp.x - 3.5, bp.y - 155.0, 7.0, 155.0), Color(0.88, 0.78, 1.0, 0.34))
		_draw_ellipse_shadow(bp + Vector2(0.0, 20.0), 22.0, 10.0, 0.40)
		if chest_textures.size() > 2:
			draw_texture_rect(chest_textures[2], Rect2(bp - Vector2(26.0, 26.0), Vector2(52.0, 52.0)), false)
		else:
			draw_rect(Rect2(bp - Vector2(14.0, 16.0), Vector2(28.0, 32.0)), Color(0.45, 0.35, 0.95))
		draw_string(font, bp + Vector2(-42.0, -34.0), "고대 비전서 [E]", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.75, 0.82, 1.0))

	if not corpse_carve.is_empty():
		var cp2: Vector2 = corpse_carve["pos"] as Vector2
		var cb_idx: int = int(corpse_carve.get("boss_idx", current_stage_idx))
		var cb_sz: float = clampf(float(corpse_carve.get("draw", 180.0)) * 0.68, 105.0, 185.0)
		var g_pulse: float = 0.84 + sin(anim_clock * 6.0) * 0.16
		var core_bob: float = sin(anim_clock * 3.8) * 6.5
		var core_p: Vector2 = cp2 + Vector2(0.0, -34.0 + core_bob)
		# 쓰러진 군주 잔재 실루엣 + 떠오르는 진홍·황금 '군주의 불씨 핵'
		_draw_ellipse_shadow(cp2 + Vector2(0.0, 20.0), cb_sz * 0.42, cb_sz * 0.18, 0.48)
		if cb_idx >= 0 and cb_idx < boss_textures.size():
			draw_set_transform(cp2 + Vector2(0.0, 12.0), 0.18, Vector2(1.0, 0.48))
			draw_texture_rect(boss_textures[cb_idx], Rect2(-Vector2(cb_sz * 0.5, cb_sz * 0.5), Vector2(cb_sz, cb_sz)), false, Color(0.30, 0.22, 0.26, 0.58))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# 불씨 핵 HDR 수직 광선 + 회전 룬 링 + 공전 불씨 3개
		draw_rect(Rect2(cp2.x - 24.0, cp2.y - 270.0, 48.0, 270.0), Color(1.0, 0.46, 0.16, 0.16 * g_pulse))
		draw_rect(Rect2(cp2.x - 7.0, cp2.y - 270.0, 14.0, 270.0), Color(1.38, 1.18, 0.68, 0.46 * g_pulse))
		draw_set_transform(cp2 + Vector2(0.0, 10.0), 0.0, Vector2(1.0, 0.58))
		draw_arc(Vector2.ZERO, 58.0 * g_pulse, anim_clock * 1.8, anim_clock * 1.8 + PI * 1.7, 30, Color(1.0, 0.58, 0.20, 0.88), 2.6)
		draw_arc(Vector2.ZERO, 40.0, -anim_clock * 2.4, -anim_clock * 2.4 + PI * 1.5, 24, Color(1.0, 0.90, 0.42, 0.80), 1.8)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# 떠오르는 불씨 핵 본체
		var core_r: float = (18.0 + ember_absorb_prog * 10.0) * g_pulse
		draw_circle(core_p, core_r * 1.75, Color(1.0, 0.34, 0.14, 0.28))
		draw_circle(core_p, core_r, Color(1.35, 0.62, 0.18, 0.94))
		draw_circle(core_p, core_r * 0.52, Color(1.48, 1.40, 1.05, 0.98))
		for sat_i: int in range(3):
			var sa_e: float = anim_clock * (3.8 + ember_absorb_prog * 6.0) + float(sat_i) * (TAU / 3.0)
			var sat_p: Vector2 = core_p + Vector2(cos(sa_e) * 28.0, sin(sa_e) * 14.0)
			draw_circle(sat_p, 4.2, Color(1.42, 1.05, 0.38, 0.95))
		var badge_txt: String = ("불씨 흡수 중... %d%%" % int(roundf(ember_absorb_prog * 100.0))) if ember_absorb_active else ("군주의 불씨 핵  [E 꾹 누르기] (%ds)" % int(ceil(float(corpse_carve["timer"]))))
		var br_c: Rect2 = Rect2(cp2.x - 128.0, cp2.y - 84.0, 256.0, 24.0)
		draw_rect(br_c, Color(0.05, 0.03, 0.06, 0.90))
		draw_rect(br_c, Color(1.0, 0.64, 0.22, 0.95), false, 1.6)
		draw_string(font, br_c.position + Vector2(4.0, 16.5), badge_txt, HORIZONTAL_ALIGNMENT_CENTER, br_c.size.x - 8.0, 12, Color(1.0, 0.92, 0.48))

	# 전사한 선대 영웅의 백골 유해 + 황금 영혼 빛줄기 (출발/1번 방 회수 이벤트)
	if cur_room_idx <= 1 and not GameState.fallen_corpses.is_empty():
		for ci_f: int in range(GameState.fallen_corpses.size()):
			var fc_d: Dictionary = GameState.fallen_corpses[ci_f]
			var fcp: Vector2 = Vector2(ROOM_W * 0.36 + float(ci_f % 3) * 70.0, ROOM_H * 0.58)
			draw_rect(Rect2(fcp.x - 8.0, fcp.y - 140.0, 16.0, 140.0), Color(1.0, 0.90, 0.55, 0.14))
			_draw_ellipse_shadow(fcp + Vector2(0.0, 16.0), 22.0, 10.0, 0.42)
			if prop_textures.has("corpse"):
				draw_texture_rect(prop_textures["corpse"] as Texture2D, Rect2(fcp - Vector2(28.0, 28.0), Vector2(56.0, 56.0)), false)
			else:
				draw_circle(fcp, 16.0, Color(0.86, 0.84, 0.78))
			draw_string(font, fcp + Vector2(-68.0, -32.0), "%s 유해 회수 [E]" % str(fc_d.get("hero_name", "선대 영웅")), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.92, 0.62))

	for tg: Dictionary in telegraphs:
		var c: Color = tg["col"] as Color
		var tpos: Vector2 = tg["pos"] as Vector2
		var tr: float = float(tg["r"])
		draw_set_transform(tpos, 0.0, Vector2(1.0, 0.72))
		draw_circle(Vector2.ZERO, tr, Color(c.r, c.g, c.b, 0.24))
		draw_arc(Vector2.ZERO, tr, 0.0, TAU, 36, Color(c.r, c.g, c.b, 0.95), 2.8)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 선택형 하이리스크 기믹: '심연의 시련 성배' (32비트 룬 제단 혈성배 스프라이트!)
	if bool(room.get("has_trial", false)) and bool(room["cleared"]) and int(room.get("trial_state", 0)) == 0:
		var trp: Vector2 = room["trial_pos"] as Vector2
		var tr_p: float = 0.86 + sin(anim_clock * 4.2) * 0.14
		_draw_ellipse_shadow(trp + Vector2(0.0, 20.0), 28.0, 11.0, 0.52)
		if prop_textures.has("prop_chalice"):
			draw_texture_rect(prop_textures["prop_chalice"] as Texture2D, Rect2(trp.x - 32.0, trp.y - 44.0, 64.0, 64.0), false, Color(1.08 * tr_p, 0.94 * tr_p, 1.06 * tr_p, 1.0))
		_draw_world_tag(font, trp + Vector2(0.0, -48.0), "심연의 시련 성배 [E]", Color(0.96, 0.62, 1.0), player_pos.distance_to(trp) < 110.0)

	# 파괴 가능한 던전 소품 (32비트 단조 흑요석 불씨 항아리 · 고대 광석 수정 · 철테 오크통)
	for rp: Dictionary in room_props:
		var ppos: Vector2 = rp["pos"] as Vector2
		var flash: float = float(rp.get("flash", 0.0))
		_draw_ellipse_shadow(ppos + Vector2(0.0, 14.0), 18.0, 8.0, 0.48)
		var rpk: String = str(rp["kind"])
		if rpk == "ember_pot":
			if prop_textures.has("gimmick_ember_urn"):
				var ep_gl: float = 0.92 + sin(anim_clock * 6.0 + ppos.x * 0.03) * 0.08
				var urn_tint: Color = Color(1.5, 1.4, 1.2, 1.0) if flash > 0.2 else Color(1.06 * ep_gl, 0.98 * ep_gl, 0.92, 1.0)
				draw_texture_rect(prop_textures["gimmick_ember_urn"] as Texture2D, Rect2(ppos.x - 24.0, ppos.y - 32.0, 48.0, 48.0), false, urn_tint)
			else:
				draw_rect(Rect2(ppos + Vector2(-12.0, -14.0), Vector2(24.0, 26.0)), Color(0.24, 0.16, 0.18, 0.96))
		elif rpk == "ore":
			if prop_textures.has("gimmick_soul_lantern"):
				var ore_tint: Color = Color(1.5, 1.5, 1.5, 1.0) if flash > 0.2 else Color(0.76, 1.08, 1.26, 1.0)
				draw_texture_rect(prop_textures["gimmick_soul_lantern"] as Texture2D, Rect2(ppos.x - 24.0, ppos.y - 34.0, 48.0, 50.0), false, ore_tint)
			else:
				draw_rect(Rect2(ppos + Vector2(-10.0, -16.0), Vector2(20.0, 28.0)), Color(0.26, 0.76, 0.94, 0.96))
		else:
			if prop_textures.has("prop_barrel"):
				var bar_tint: Color = Color(1.5, 1.45, 1.35, 1.0) if flash > 0.2 else Color.WHITE
				draw_texture_rect(prop_textures["prop_barrel"] as Texture2D, Rect2(ppos.x - 24.0, ppos.y - 30.0, 48.0, 48.0), false, bar_tint)
			else:
				draw_rect(Rect2(ppos + Vector2(-12.0, -14.0), Vector2(24.0, 26.0)), Color(0.32, 0.20, 0.12))

func _draw_floor_zones() -> void:
	# 보스방 바닥 와이어프레임 대원(430/396) 완전 제거 — 원화 아레나·실시간 광원·보스 본체 연출에 집중!
	# 네크로맨서 릴리스: 처치 지점에 남는 보랏빛 영혼 시체(시체 폭발 대상) & 공전 망령 2기!
	for nc_d: Dictionary in necro_corpses:
		var ncp: Vector2 = nc_d["pos"] as Vector2
		var nca: float = clampf(float(nc_d["life"]) / 1.5, 0.0, 1.0)
		var ncpulse: float = 0.82 + sin(anim_clock * 5.2 + float(nc_d["phase"])) * 0.18
		draw_circle(ncp, 18.0 * ncpulse, Color(0.68, 0.26, 1.0, 0.22 * nca))
		draw_arc(ncp, 15.0 * ncpulse, 0.0, TAU, 18, Color(0.55, 0.98, 0.86, 0.78 * nca), 1.8)
		draw_circle(ncp + Vector2(0.0, -6.0 * ncpulse), 4.5, Color(0.88, 0.54, 1.0, 0.90 * nca))
	if necro_wraiths_t > 0.0 and _get_hero_id() == "necromancer":
		for wi_d: int in range(2):
			var wa_d: float = anim_clock * 4.2 + float(wi_d) * PI
			var wp_d: Vector2 = player_pos + Vector2(cos(wa_d) * 36.0, sin(wa_d) * 20.0 - 10.0)
			draw_circle(wp_d, 13.0, Color(0.66, 0.28, 1.0, 0.28))
			draw_circle(wp_d, 6.2, Color(0.45, 0.98, 0.88, 0.92))
			draw_circle(wp_d + Vector2(0.0, -2.0), 2.5, Color(1.0, 1.0, 1.0, 0.98))
	for fz: Dictionary in floor_zones:
		var zpos: Vector2 = fz["pos"] as Vector2
		var zr: float = float(fz["r"])
		var col: Color = fz["col"] as Color
		var a: float = clampf(float(fz["life"]) / 0.8, 0.0, 1.0)
		var kind: String = str(fz["kind"])
		draw_set_transform(zpos, 0.0, Vector2(1.0, 0.68))
		if kind == "ice":
			draw_circle(Vector2.ZERO, zr, Color(0.35, 0.88, 1.0, 0.28 * a))
			draw_arc(Vector2.ZERO, zr, 0.0, TAU, 36, Color(0.75, 0.98, 1.0, 0.88 * a), 2.8)
			draw_line(Vector2(-zr * 0.6, -zr * 0.2), Vector2(zr * 0.5, zr * 0.3), Color(0.90, 0.98, 1.0, 0.55 * a), 2.0)
			draw_line(Vector2(zr * 0.4, -zr * 0.4), Vector2(-zr * 0.4, zr * 0.4), Color(0.90, 0.98, 1.0, 0.45 * a), 1.6)
		elif kind == "meteor_crater":
			# 메테오 착탄 용암 크레이터 + 균열 화염
			draw_circle(Vector2.ZERO, zr, Color(0.16, 0.05, 0.04, 0.55 * a))
			draw_circle(Vector2.ZERO, zr * 0.72, Color(1.0, 0.34, 0.08, 0.32 * a))
			draw_arc(Vector2.ZERO, zr, 0.0, TAU, 36, Color(1.0, 0.52, 0.16, 0.82 * a), 2.6)
			var fissure_col: Color = Color(1.0, 0.76, 0.24, 0.88 * a)
			for fi: int in range(6):
				var fa: float = float(fi) * (TAU / 6.0) + 0.25
				var mid_f: Vector2 = Vector2.RIGHT.rotated(fa + 0.14) * (zr * 0.45)
				var end_f: Vector2 = Vector2.RIGHT.rotated(fa) * (zr * 0.86)
				draw_line(Vector2.ZERO, mid_f, fissure_col, 3.2)
				draw_line(mid_f, end_f, Color(1.0, 0.46, 0.14, 0.75 * a), 2.0)
		elif kind == "soul_curse":
			draw_circle(Vector2.ZERO, zr, Color(0.24, 0.06, 0.36, 0.38 * a))
			draw_circle(Vector2.ZERO, zr * 0.65, Color(0.68, 0.30, 1.0, 0.24 * a))
			draw_arc(Vector2.ZERO, zr, 0.0, TAU, 36, Color(0.80, 0.45, 1.0, 0.90 * a), 2.8)
			draw_arc(Vector2.ZERO, zr * 0.74, -anim_clock * 2.4, -anim_clock * 2.4 + PI * 1.4, 24, Color(0.45, 0.96, 0.72, 0.72 * a), 2.0)
		else:
			draw_circle(Vector2.ZERO, zr, Color(col.r, col.g, col.b, 0.20 * a))
			draw_arc(Vector2.ZERO, zr, 0.0, TAU, 36, Color(1.0, 0.95, 0.58, 0.90 * a), 3.0)
			draw_arc(Vector2.ZERO, zr * 0.72, anim_clock * 1.5, anim_clock * 1.5 + PI * 1.5, 24, Color(1.0, 0.98, 0.80, 0.65 * a), 2.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 몬스터·보스·드래곤 바닥 장판 (빙결 빙판 / 용암 크레이터 / 암흑 저주진)
	for ez: Dictionary in enemy_zones:
		var ez_pos: Vector2 = ez["pos"] as Vector2
		var ez_r: float = float(ez["r"])
		var ez_a: float = clampf(float(ez["life"]) / 0.8, 0.0, 1.0)
		var ez_kind: String = str(ez["kind"])
		draw_set_transform(ez_pos, 0.0, Vector2(1.0, 0.68))
		if ez_kind == "boss_ice":
			draw_circle(Vector2.ZERO, ez_r, Color(0.28, 0.78, 1.0, 0.30 * ez_a))
			draw_arc(Vector2.ZERO, ez_r, 0.0, TAU, 34, Color(0.70, 0.96, 1.0, 0.90 * ez_a), 2.8)
			draw_line(Vector2(-ez_r * 0.58, -ez_r * 0.22), Vector2(ez_r * 0.52, ez_r * 0.26), Color(0.88, 0.98, 1.0, 0.58 * ez_a), 2.0)
			draw_line(Vector2(ez_r * 0.36, -ez_r * 0.42), Vector2(-ez_r * 0.38, ez_r * 0.40), Color(0.88, 0.98, 1.0, 0.48 * ez_a), 1.6)
		elif ez_kind == "boss_lava":
			draw_circle(Vector2.ZERO, ez_r, Color(0.18, 0.04, 0.04, 0.58 * ez_a))
			draw_circle(Vector2.ZERO, ez_r * 0.72, Color(1.0, 0.30, 0.08, 0.36 * ez_a))
			draw_arc(Vector2.ZERO, ez_r, 0.0, TAU, 34, Color(1.0, 0.42, 0.14, 0.88 * ez_a), 2.8)
			for fi: int in range(6):
				var fa: float = float(fi) * (TAU / 6.0) + 0.18
				var mid_f: Vector2 = Vector2.RIGHT.rotated(fa + 0.15) * (ez_r * 0.44)
				var end_f: Vector2 = Vector2.RIGHT.rotated(fa) * (ez_r * 0.86)
				draw_line(Vector2.ZERO, mid_f, Color(1.0, 0.72, 0.20, 0.88 * ez_a), 3.0)
				draw_line(mid_f, end_f, Color(1.0, 0.38, 0.12, 0.78 * ez_a), 2.0)
		else:
			draw_circle(Vector2.ZERO, ez_r, Color(0.18, 0.05, 0.26, 0.44 * ez_a))
			draw_circle(Vector2.ZERO, ez_r * 0.62, Color(0.68, 0.24, 0.96, 0.26 * ez_a))
			draw_arc(Vector2.ZERO, ez_r, 0.0, TAU, 34, Color(0.82, 0.42, 1.0, 0.90 * ez_a), 2.6)
			draw_arc(Vector2.ZERO, ez_r * 0.74, -anim_clock * 2.2, -anim_clock * 2.2 + PI * 1.4, 22, Color(0.95, 0.72, 1.0, 0.72 * ez_a), 2.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_skill_constructs() -> void:
	# 1) 분신 미끼 (Decoy Clones)
	for dc: Dictionary in decoys:
		var dpos: Vector2 = dc["pos"] as Vector2
		var dhid: String = str(dc["hid"])
		var dcol: Color = dc["col"] as Color
		var da: float = clampf(float(dc["life"]) / 0.6, 0.0, 1.0) * 0.62
		_draw_ellipse_shadow(dpos + Vector2(0.0, 20.0), 16.0, 7.0, 0.30 * da)
		draw_set_transform(dpos, 0.0, Vector2(float(dc["facing"]), 1.0))
		if hero_textures.has(dhid):
			draw_texture_rect(hero_textures[dhid] as Texture2D, Rect2(-Vector2(30.0, 30.0), Vector2(60.0, 60.0)), false, Color(dcol.r, dcol.g, dcol.b, da))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_arc(dpos, 24.0, 0.0, TAU, 20, Color(dcol.r, dcol.g, dcol.b, da * 0.9), 1.6)

	# 2) 4날 회전 카운터 실드 (4-Arm Spinning Pinwheel)
	for cs: Dictionary in counter_shields:
		var sr: float = float(cs["r"])
		var ang: float = float(cs["ang"])
		var ccol: Color = cs["col"] as Color
		var ca: float = clampf(float(cs["life"]) / 0.5, 0.0, 1.0)
		draw_set_transform(player_pos, 0.0, Vector2(1.0, 0.74))
		for k: int in range(4):
			var a0: float = ang + float(k) * (PI * 0.5)
			draw_arc(Vector2.ZERO, sr, a0, a0 + 0.95, 14, Color(ccol.r, ccol.g, ccol.b, 0.85 * ca), 9.0)
			draw_arc(Vector2.ZERO, sr * 0.94, a0 + 0.1, a0 + 0.85, 12, Color(1.0, 0.98, 0.92, 0.92 * ca), 3.6)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 3) 염동력 부유 바위 (땅 그림자 + 보랏빛/초록빛 외곽선 바위)
	for rk: Dictionary in levitated_rocks:
		var rpos: Vector2 = rk["pos"] as Vector2
		var rlift: float = float(rk["lift"])
		var rcol: Color = rk["col"] as Color
		_draw_ellipse_shadow(rpos + Vector2(0.0, 14.0), 16.0, 7.5, 0.45)
		var bpos: Vector2 = rpos + Vector2(0.0, -rlift)
		var poly: PackedVector2Array = PackedVector2Array([
			bpos + Vector2(0.0, -14.0), bpos + Vector2(14.0, -5.0),
			bpos + Vector2(11.0, 11.0), bpos + Vector2(-10.0, 12.0), bpos + Vector2(-14.0, -3.0)
		])
		draw_colored_polygon(poly, Color(0.32, 0.30, 0.36))
		draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[4], poly[0]]), Color(rcol.r, rcol.g, rcol.b, 0.96), 2.4)

	# 4) 물+불 기화 대각선 증기 기둥
	for sp: Dictionary in steam_plumes:
		var st: float = clampf(float(sp["life"]) / maxf(0.01, float(sp["max_life"])), 0.0, 1.0)
		draw_circle(sp["pos"] as Vector2, float(sp["r"]), Color(0.95, 0.97, 1.0, st * 0.42))

	# 5) 낙하 중인 심연 운석 메테오 (화염/서리 지원: 바닥 마법진 예고 + 운석 본체 & 원소 꼬리)
	for mt: Dictionary in meteors:
		var prog: float = clampf(float(mt["t"]) / maxf(0.05, float(mt["dur"])), 0.0, 1.0)
		var tpos_m: Vector2 = mt["target"] as Vector2
		var start_m: Vector2 = mt["start"] as Vector2
		var mpos: Vector2 = start_m.lerp(tpos_m, pow(prog, 1.65))
		var mr: float = float(mt["r"])
		var is_ice_m: bool = str(mt.get("kind", "fire")) == "ice"
		var mc1: Color = Color(0.42, 0.90, 1.0) if is_ice_m else Color(1.0, 0.38, 0.10)
		var mc2: Color = Color(0.82, 0.98, 1.0) if is_ice_m else Color(1.0, 0.78, 0.24)
		var mcore: Color = Color(0.16, 0.34, 0.48, 0.98) if is_ice_m else Color(0.24, 0.12, 0.10, 0.98)
		# 바닥 착탄 마법진
		draw_set_transform(tpos_m, 0.0, Vector2(1.0, 0.68))
		draw_circle(Vector2.ZERO, mr * prog, Color(mc1.r, mc1.g, mc1.b, 0.24))
		draw_arc(Vector2.ZERO, mr, 0.0, TAU, 36, Color(mc1.r, mc1.g, mc1.b, 0.90), 2.6)
		draw_arc(Vector2.ZERO, mr * (1.0 - prog * 0.85), anim_clock * 5.0, anim_clock * 5.0 + PI * 1.5, 24, Color(mc2.r, mc2.g, mc2.b, 0.88), 2.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# 운석 본체 & 꼬리
		var tail_dir: Vector2 = (start_m - tpos_m).normalized()
		draw_line(mpos, mpos + tail_dir * 125.0, Color(mc1.r, mc1.g, mc1.b, 0.55), 34.0)
		draw_line(mpos, mpos + tail_dir * 82.0, Color(mc2.r, mc2.g, mc2.b, 0.86), 18.0)
		draw_circle(mpos, 30.0, Color(mc1.r, mc1.g, mc1.b, 0.70))
		draw_circle(mpos, 21.0, mcore)
		draw_arc(mpos, 21.0, 0.0, TAU, 20, Color(mc2.r, mc2.g, mc2.b, 0.96), 3.0)
		draw_circle(mpos + Vector2(-4.0, 4.0), 8.0, Color(1.0, 0.96, 0.85, 0.92))

	# 6) 몬스터·리치 환영 분신 미끼 (Enemy Decoys)
	for ed: Dictionary in enemy_decoys:
		var ed_pos: Vector2 = ed["pos"] as Vector2
		var ed_sz: float = float(ed.get("draw", 64.0))
		var ed_col: Color = ed["col"] as Color
		var ed_a: float = clampf(float(ed["life"]) / 0.6, 0.0, 1.0) * 0.62
		var ed_kind: String = str(ed.get("kind", "mage"))
		var ed_tex: Texture2D = null
		if ed_kind == "boss":
			var eb_idx: int = int(ed.get("boss_idx", 1))
			if eb_idx >= 0 and eb_idx < boss_textures.size():
				ed_tex = boss_textures[eb_idx]
		elif ed_kind == "book_monster" and chest_textures.size() > 3:
			ed_tex = chest_textures[3]
		elif npc_textures.has(ed_kind):
			ed_tex = npc_textures[ed_kind] as Texture2D
		_draw_ellipse_shadow(ed_pos + Vector2(0.0, ed_sz * 0.30), ed_sz * 0.28, ed_sz * 0.13, 0.28 * ed_a)
		draw_set_transform(ed_pos, 0.0, Vector2(float(ed.get("facing", -1.0)), 1.0))
		if ed_tex != null:
			draw_texture_rect(ed_tex, Rect2(-Vector2(ed_sz * 0.5, ed_sz * 0.5), Vector2(ed_sz, ed_sz)), false, Color(ed_col.r, ed_col.g, ed_col.b, ed_a))
		else:
			draw_circle(Vector2.ZERO, ed_sz * 0.32, Color(ed_col.r, ed_col.g, ed_col.b, ed_a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_arc(ed_pos, ed_sz * 0.38, anim_clock * 3.0, anim_clock * 3.0 + PI * 1.4, 20, Color(ed_col.r, ed_col.g, ed_col.b, ed_a * 0.95), 2.0)

	# 7) 보스·드래곤 2페이즈 4날 회전 실드
	for es: Dictionary in enemy_shields:
		var eb_idx2: int = int(es["boss_idx"])
		var b_center: Vector2 = Vector2.ZERO
		var b_alive: bool = false
		for en_b: Dictionary in enemies:
			if bool(en_b["is_boss"]) and int(en_b.get("boss_idx", -1)) == eb_idx2:
				b_center = en_b["pos"] as Vector2
				b_alive = true
				break
		if not b_alive:
			continue
		var es_r: float = float(es["r"])
		var es_ang: float = float(es["ang"])
		var es_col: Color = es["col"] as Color
		var es_a: float = clampf(float(es["life"]) / 0.5, 0.0, 1.0)
		draw_set_transform(b_center, 0.0, Vector2(1.0, 0.74))
		for k: int in range(4):
			var a0: float = es_ang + float(k) * (PI * 0.5)
			draw_arc(Vector2.ZERO, es_r, a0, a0 + 0.92, 14, Color(es_col.r, es_col.g, es_col.b, 0.88 * es_a), 10.0)
			draw_arc(Vector2.ZERO, es_r * 0.94, a0 + 0.1, a0 + 0.82, 12, Color(1.0, 0.96, 0.88, 0.92 * es_a), 3.8)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 8) 몬스터·보스 염동력 룬 바위 (어색한 단순 오각형 -> 발광 균열 룬 구체 + 공전 파편!)
	for erk: Dictionary in enemy_rocks:
		var erpos: Vector2 = erk["pos"] as Vector2
		var erlift: float = float(erk["lift"])
		var ercol: Color = erk["col"] as Color
		_draw_ellipse_shadow(erpos + Vector2(0.0, 14.0), 16.0, 7.5, 0.45)
		var ebpos: Vector2 = erpos + Vector2(0.0, -erlift)
		draw_circle(ebpos, 18.0, Color(ercol.r, ercol.g, ercol.b, 0.20))
		draw_circle(ebpos, 11.5, Color(0.14, 0.11, 0.18, 0.96))
		draw_arc(ebpos, 12.0, anim_clock * 4.0, anim_clock * 4.0 + PI * 1.6, 18, Color(ercol.r, ercol.g, ercol.b, 0.94), 2.4)
		draw_circle(ebpos, 4.8, Color(ercol.r * 1.2, ercol.g * 1.2, ercol.b * 1.2, 0.95))
		for ri_o: int in range(3):
			var ra_o: float = anim_clock * 6.5 + float(ri_o) * (TAU / 3.0)
			draw_circle(ebpos + Vector2(cos(ra_o) * 16.0, sin(ra_o) * 9.0), 2.6, Color(ercol.r, ercol.g, ercol.b, 0.85))

	# 9) 보스·드래곤 낙하 운석 메테오 (화염 / 서리 / 암흑)
	for emt: Dictionary in enemy_meteors:
		if float(emt["t"]) < 0.0:
			continue
		var eprog: float = clampf(float(emt["t"]) / maxf(0.05, float(emt["dur"])), 0.0, 1.0)
		var etpos: Vector2 = emt["target"] as Vector2
		var estart: Vector2 = emt["start"] as Vector2
		var empos: Vector2 = estart.lerp(etpos, pow(eprog, 1.65))
		var emr: float = float(emt["r"])
		var emcol: Color = emt["col"] as Color
		var emkind: String = str(emt.get("kind", "fire"))
		# 바닥 위험 착탄 마법진
		draw_set_transform(etpos, 0.0, Vector2(1.0, 0.68))
		draw_circle(Vector2.ZERO, emr * eprog, Color(emcol.r, emcol.g, emcol.b, 0.26))
		draw_arc(Vector2.ZERO, emr, 0.0, TAU, 36, Color(emcol.r, emcol.g, emcol.b, 0.94), 2.8)
		draw_arc(Vector2.ZERO, emr * (1.0 - eprog * 0.85), -anim_clock * 5.2, -anim_clock * 5.2 + PI * 1.5, 24, Color(1.0, 0.92, 0.72, 0.88), 2.2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# 낙하 운석 본체 & 원소 꼬리
		var etail: Vector2 = (estart - etpos).normalized()
		draw_line(empos, empos + etail * 120.0, Color(emcol.r, emcol.g, emcol.b, 0.54), 32.0)
		draw_line(empos, empos + etail * 76.0, Color(1.0, 0.94, 0.78, 0.84), 15.0)
		draw_circle(empos, 28.0, Color(emcol.r, emcol.g, emcol.b, 0.70))
		var core_col: Color = Color(0.18, 0.34, 0.46, 0.98) if emkind == "ice" else (Color(0.18, 0.08, 0.24, 0.98) if emkind == "dark" else Color(0.24, 0.10, 0.08, 0.98))
		draw_circle(empos, 20.0, core_col)
		draw_arc(empos, 20.0, 0.0, TAU, 20, Color(emcol.r, emcol.g, emcol.b, 0.98), 3.0)
		draw_circle(empos + Vector2(-4.0, 4.0), 7.5, Color(1.0, 0.96, 0.85, 0.92))

func _draw_clash(font: Font) -> void:
	if clash_state.is_empty():
		return
	var epos: Vector2 = clash_state["enemy_pos"] as Vector2
	var ratio: float = float(clash_state["ratio"])
	var p_col: Color = clash_state["p_col"] as Color
	var e_col: Color = clash_state["e_col"] as Color
	var clash_pt: Vector2 = player_pos.lerp(epos, ratio)
	var flash: float = float(clash_state["mash_flash"])
	var p_flash: float = float(clash_state.get("perfect_flash", 0.0))
	var ring_t: float = float(clash_state.get("ring_t", 0.0))
	var in_sweet: bool = (ring_t >= 0.70 and ring_t <= 0.98)

	# 1) 몬헌 와일즈 × 세키로 시네마틱 스포트라이트 암전 (전장 주변을 어둡게 눌러 격돌 지점에 시선 집중!)
	draw_rect(Rect2(-240.0, -240.0, ROOM_W + 480.0, ROOM_H + 480.0), Color(0.015, 0.010, 0.025, 0.54))
	draw_circle(clash_pt, 175.0, Color(1.0, 0.82, 0.34, 0.14 + p_flash * 0.18))

	# 2) 양측 무기/에너지 맞부딪힘 + 쇄도 파동
	var dir_pe: Vector2 = (epos - player_pos).normalized() if epos.distance_to(player_pos) > 2.0 else Vector2.RIGHT
	var perp: Vector2 = Vector2(-dir_pe.y, dir_pe.x)
	var p_w: float = 16.0 + sin(anim_clock * 38.0) * 3.0 + flash * 7.0 + p_flash * 8.0
	var e_w: float = 16.0 + cos(anim_clock * 34.0) * 3.0
	draw_line(player_pos, clash_pt, Color(p_col.r, p_col.g, p_col.b, 0.60), p_w + 10.0)
	draw_line(player_pos + perp * 4.0, clash_pt, p_col, p_w * 0.65)
	draw_line(player_pos - perp * 4.0, clash_pt, Color(1.0, 1.0, 1.0, 0.94), p_w * 0.36)

	draw_line(epos, clash_pt, Color(e_col.r, e_col.g, e_col.b, 0.60), e_w + 10.0)
	draw_line(epos, clash_pt, e_col, e_w * 0.72)
	draw_line(epos, clash_pt, Color(1.0, 0.92, 0.70, 0.88), e_w * 0.34)

	# 3) 중앙 검격 격돌 스파크 코어 + 수축 황금 타이밍 링 (Sweet-Spot Overpower!)
	var core_r: float = 24.0 + sin(anim_clock * 44.0) * 4.0 + flash * 8.0
	draw_circle(clash_pt, core_r * 1.4, Color(1.0, 0.84, 0.32, 0.34))
	draw_circle(clash_pt, core_r, Color(1.0, 0.96, 0.78, 0.95))
	draw_circle(clash_pt, core_r * 0.52, Color(1.0, 1.0, 1.0, 1.0))

	# 목표 링 (반지름 44px) + 바깥에서 조여오는 수축 링 (130px -> 36px)
	var target_r: float = 44.0
	var shrink_r: float = lerpf(132.0, 34.0, ring_t)
	var ring_col: Color = Color(1.0, 0.96, 0.38, 1.0) if in_sweet else Color(0.95, 0.78, 0.42, 0.78)
	draw_arc(clash_pt, target_r, 0.0, TAU, 36, Color(1.0, 0.92, 0.36, 0.95 if in_sweet else 0.48), 5.0 if in_sweet else 2.2)
	draw_arc(clash_pt, shrink_r, 0.0, TAU, 36, ring_col, 6.0 if in_sweet else 3.2)

	# 4) 직관적인 힘겨루기 줄다리기 게이지 바 (아군 vs 보스 밀어내기 표시)
	var bar_w: float = 220.0
	var bar_r: Rect2 = Rect2(clash_pt.x - bar_w * 0.5, clash_pt.y + 56.0, bar_w, 12.0)
	draw_rect(bar_r.grow(2.0), Color(0.03, 0.02, 0.04, 0.94))
	draw_rect(Rect2(bar_r.position, Vector2(bar_w * ratio, bar_r.size.y)), Color(1.0, 0.84, 0.30, 0.96))
	draw_rect(Rect2(bar_r.position.x + bar_w * ratio, bar_r.position.y, bar_w * (1.0 - ratio), bar_r.size.y), Color(0.92, 0.22, 0.24, 0.94))
	draw_rect(bar_r, Color(1.0, 0.94, 0.72, 0.92), false, 1.6)
	var mk_x: float = bar_r.position.x + bar_w * ratio
	draw_circle(Vector2(mk_x, bar_r.get_center().y), 7.5, Color(1.0, 0.98, 0.88))

	# 5) 실시간 타이밍 콜아웃
	var c_lbl: String = "지금 쳐내라! [Z / Space]" if in_sweet else ("황금 링에 맞춰 연타! [Z / Space]" if bool(clash_state.get("is_final", false)) else "황금 링 타이밍에 [Z / Space]!")
	var c_col: Color = Color(1.0, 0.96, 0.34) if in_sweet else Color(0.96, 0.90, 0.74)
	draw_string_outline(font, clash_pt + Vector2(-160.0, -72.0), c_lbl, HORIZONTAL_ALIGNMENT_CENTER, 320.0, 18 if in_sweet else 15, 4, Color(0.02, 0.01, 0.02, 0.96))
	draw_string(font, clash_pt + Vector2(-160.0, -72.0), c_lbl, HORIZONTAL_ALIGNMENT_CENTER, 320.0, 18 if in_sweet else 15, c_col)

func _draw_ember_lighting() -> void:
	# The Ember Guardian · Emberville 스타일 불씨 & 어둠 조명 대비 연출
	# 1) 던전 외곽 다크 비네팅 프레임
	draw_rect(Rect2(0.0, 0.0, ROOM_W, 46.0), Color(0.01, 0.01, 0.02, 0.42))
	draw_rect(Rect2(0.0, ROOM_H - 46.0, ROOM_W, 46.0), Color(0.01, 0.01, 0.02, 0.42))
	draw_rect(Rect2(0.0, 46.0, 44.0, ROOM_H - 92.0), Color(0.01, 0.01, 0.02, 0.38))
	draw_rect(Rect2(ROOM_W - 44.0, 46.0, 44.0, ROOM_H - 92.0), Color(0.01, 0.01, 0.02, 0.38))

	# 2) 캐릭터/도란 주변 평면 원형 디스크 제거 (부드러운 6스톱 Vulkan PointLight2D 광원만 사용)

	# 3) 보스방 4모서리 일렁이는 화로 횃불 광원 + 인왕 3 지옥 오염 구역 진홍 안개 베일!
	var room: Dictionary = rooms[cur_room_idx]
	if bool(room.get("is_hell_zone", false)) and not bool(room["cleared"]):
		var hp_p: float = 0.78 + sin(anim_clock * 4.5) * 0.22
		draw_rect(Rect2(0.0, 0.0, ROOM_W, ROOM_H), Color(0.42, 0.04, 0.06, 0.16 * hp_p))
		draw_rect(Rect2(0.0, 0.0, ROOM_W, 74.0), Color(0.55, 0.06, 0.08, 0.34 * hp_p))
		draw_rect(Rect2(0.0, ROOM_H - 74.0, ROOM_W, 74.0), Color(0.55, 0.06, 0.08, 0.34 * hp_p))
	if str(room["type"]) == "boss":
		var torches: Array[Vector2] = [
			Vector2(130.0, 110.0), Vector2(ROOM_W - 130.0, 110.0),
			Vector2(130.0, ROOM_H - 110.0), Vector2(ROOM_W - 130.0, ROOM_H - 110.0)
		]
		for ti: int in range(torches.size()):
			var tp: Vector2 = torches[ti]
			var tf: float = 0.90 + sin(anim_clock * 9.0 + float(ti) * 1.7) * 0.12
			draw_circle(tp, 74.0 * tf, Color(1.0, 0.46, 0.14, 0.09))
			draw_circle(tp, 10.0 * tf, Color(1.0, 0.72, 0.24, 0.82))
			draw_circle(tp, 5.0, Color(1.0, 0.95, 0.72, 0.96))

func _draw_tactical_aim_ring() -> void:
	# 카잔식 초미니멀 조준 방향 쐐기만 표시 (바닥 거대 원형 링 제거!)
	var ring_center: Vector2 = player_pos + Vector2(0.0, 14.0)
	var tip: Vector2 = ring_center + Vector2(aim_dir.x * 32.0, aim_dir.y * 20.0)
	var base1: Vector2 = ring_center + Vector2(aim_dir.rotated(0.24).x * 24.0, aim_dir.rotated(0.24).y * 15.0)
	var base2: Vector2 = ring_center + Vector2(aim_dir.rotated(-0.24).x * 24.0, aim_dir.rotated(-0.24).y * 15.0)
	draw_colored_polygon(PackedVector2Array([tip, base1, base2]), Color(1.0, 0.36, 0.24, 0.88) if q_aiming else Color(1.0, 0.86, 0.54, 0.56))

func _draw_q_aim_telegraph() -> void:
	# 기술 사용 시 어색한 노랑·파랑 바닥 원형/부채꼴 도형 완전 제거!
	return

func _draw_ysorted_dungeon_entities(font: Font) -> void:
	# 2.5D 깊이 정렬: 플레이어·AI 동료 도란·적/보스를 Y좌표 순으로 정렬
	var order: Array[Dictionary] = []
	order.append({"kind": "player", "y": player_pos.y, "idx": -1})
	order.append({"kind": "doran", "y": doran_pos.y, "idx": -1})
	for i: int in range(enemies.size()):
		var en: Dictionary = enemies[i]
		order.append({"kind": "enemy", "y": (en["pos"] as Vector2).y, "idx": i})
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["y"]) < float(b["y"])
	)
	for item: Dictionary in order:
		var ik: String = str(item["kind"])
		if ik == "player":
			_draw_player_hero()
		elif ik == "doran":
			_draw_doran_companion(font)
		else:
			var eidx: int = int(item["idx"])
			if eidx >= 0 and eidx < enemies.size():
				_draw_enemy(enemies[eidx], font)

func _draw_doran_companion(font: Font) -> void:
	if not _is_doran_active_in_room():
		return
	var d_mv: bool = doran_vel.length() > 14.0
	var bob_d: float = ((1.0 - cos(doran_walk_p * 2.0)) * 0.5 * 3.0) if d_mv else 0.0
	var breath_d: float = sin(anim_clock * 3.0) * 0.022 if not d_mv else 0.0
	var sway_d: float = (clampf(doran_vel.x / 200.0, -1.0, 1.0) * 0.07 + sin(doran_walk_p) * 0.036) if d_mv else sin(anim_clock * 2.2) * 0.012
	var d_depth: float = 1.0 + clampf(doran_vel.y / 200.0, -1.0, 1.0) * 0.028
	_draw_ellipse_shadow(doran_pos + Vector2(0.0, 22.0), 17.0, 7.5, 0.44)
	draw_set_transform(doran_pos + Vector2(0.0, 22.0 - bob_d), sway_d, Vector2(doran_vis_face * d_depth * (1.0 - breath_d), d_depth * (1.0 + breath_d)))
	var draw_d_tex: Texture2D = doran_tex
	if doran_anim_frames.size() >= 4:
		if doran_atk_anim > 0.0:
			draw_d_tex = doran_anim_frames[3]
		elif d_mv:
			var dd_seq: Array[int] = [1, 0, 2, 0]
			draw_d_tex = doran_anim_frames[dd_seq[int(floor(doran_walk_p * 1.15)) % 4]]
		else:
			draw_d_tex = doran_anim_frames[0]
	elif doran_anim_frames.size() >= 2:
		draw_d_tex = doran_anim_frames[1] if doran_atk_anim > 0.0 else doran_anim_frames[0]
	if draw_d_tex != null:
		draw_texture_rect(draw_d_tex, Rect2(-Vector2(30.0, 56.0), Vector2(60.0, 60.0)), false)
	else:
		draw_circle(Vector2(0.0, -24.0), 15.0, Color(0.95, 0.78, 0.34))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# 황금 등불 미세 광점 (원화 등불을 가리지 않는 절제된 코어 빛)
	var d_fdir: float = 1.0 if doran_vis_face >= 0.0 else -1.0
	var lan_p: Vector2 = doran_pos + Vector2(-d_fdir * 17.0, -14.0 - bob_d)
	draw_circle(lan_p, 6.0, Color(1.0, 0.84, 0.38, 0.20))
	draw_circle(lan_p, 2.5, Color(1.0, 0.96, 0.78, 0.70))
	draw_string(font, doran_pos + Vector2(-44.0, -34.0), "등불 기사 도란", HORIZONTAL_ALIGNMENT_CENTER, 88.0, 10, Color(1.0, 0.90, 0.56))
	if doran_quote_t > 0.0 and doran_quote != "" and area_banner_timer <= 0.6:
		var qa_d: float = clampf(doran_quote_t / 0.5, 0.0, 1.0)
		var d_lines: Array[String] = _wrap_ko_lines(doran_quote, 22)
		var max_dw: float = 170.0
		for dl_s: String in d_lines:
			max_dw = maxf(max_dw, font.get_string_size(dl_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x)
		var bw_d: float = clampf(max_dw + 24.0, 180.0, 380.0)
		var bh_d: float = 12.0 + float(d_lines.size()) * 16.0
		var bx_d: float = clampf(doran_pos.x - bw_d * 0.5, 24.0, ROOM_W - bw_d - 24.0)
		var by_d: float = maxf(88.0, doran_pos.y - 48.0 - bh_d)
		var br_d: Rect2 = Rect2(bx_d, by_d, bw_d, bh_d)
		draw_rect(br_d, Color(0.05, 0.04, 0.08, 0.92 * qa_d))
		draw_rect(br_d, Color(1.0, 0.84, 0.38, 0.92 * qa_d), false, 1.4)
		for dli: int in range(d_lines.size()):
			draw_string(font, br_d.position + Vector2(8.0, 17.0 + float(dli) * 16.0), d_lines[dli], HORIZONTAL_ALIGNMENT_CENTER, bw_d - 16.0, 11, Color(1.0, 0.95, 0.80, qa_d))

func _draw_player_projectiles() -> void:
	# 7영웅 전용 시그니처 32비트 픽셀아트 투사체 VFX!
	var cur_hid_p: String = _get_hero_id()
	for pr: Dictionary in projectiles:
		var pos: Vector2 = pr["pos"] as Vector2
		var vel: Vector2 = pr["vel"] as Vector2
		var col: Color = pr["col"] as Color
		var r: float = float(pr["r"])
		var sig_hid: String = "elf" if bool(pr.get("arrow", false)) else cur_hid_p
		if HeroMasteryFxMod.draw_signature_projectile(self, hero_sig_texs, sig_hid, pos, vel, r, col):
			continue
		var dir: Vector2 = vel.normalized() if vel.length() > 1.0 else Vector2.RIGHT
		draw_line(pos, pos - dir * 30.0, Color(col.r, col.g, col.b, 0.42), r * 1.3)
		draw_circle(pos, r, col)
		draw_circle(pos, r * 0.50, Color(1.0, 1.0, 1.0, 0.96))

func _draw_dungeon_projectiles_and_weather() -> void:
	_draw_player_projectiles()

	for ep: Dictionary in enemy_projs:
		var epos: Vector2 = ep["pos"] as Vector2
		var evel: Vector2 = ep["vel"] as Vector2
		var ecol: Color = ep["col"] as Color
		var er: float = float(ep["r"])
		var edir: Vector2 = evel.normalized() if evel.length() > 1.0 else Vector2.LEFT
		draw_line(epos, epos - edir * 24.0, Color(ecol.r, ecol.g, ecol.b, 0.42), er * 1.2)
		draw_circle(epos, er * 1.4, Color(ecol.r, ecol.g, ecol.b, 0.32))
		draw_circle(epos, er, ecol)
		draw_circle(epos, er * 0.45, Color(1.0, 0.95, 0.85, 0.95))

	# 심연 그림자 분신수: 4방위 회전 잔상 분신 포위 연출!
	var stk_tex: Texture2D = (mob_anim_frames["abyss_stalker"] as Array)[1] as Texture2D if mob_anim_frames.has("abyss_stalker") else null
	for sc_v: Dictionary in stalker_clones:
		var scc: Vector2 = sc_v["center"] as Vector2
		var sca: float = float(sc_v["ang"])
		var scr_v: float = float(sc_v["r"])
		var sct_rat: float = clampf(float(sc_v["t"]) / maxf(0.1, float(sc_v["max_t"])), 0.0, 1.0)
		var scp_v: Vector2 = scc + Vector2(cos(sca) * scr_v, sin(sca) * scr_v * 0.65)
		draw_arc(scc, scr_v * 0.85, sca - 0.5, sca + 0.5, 10, Color(0.84, 0.32, 1.0, 0.38 * sct_rat), 2.0)
		if stk_tex != null:
			draw_set_transform(scp_v, 0.0, Vector2(float(sc_v.get("facing", 1.0)), 1.0))
			draw_texture_rect(stk_tex, Rect2(-28.0, -28.0, 56.0, 56.0), false, Color(0.86, 0.42, 1.0, 0.58 * sct_rat))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 보스 2페이즈 쌍발 교차 레이저 텔레그래프 -> 다층 고에너지 빔!
	for ld_v: Dictionary in boss_dual_lasers:
		var orig_v: Vector2 = ld_v["origin"] as Vector2
		var bang_v: float = float(ld_v["base_ang"])
		var lt_v: float = float(ld_v["t"])
		var ltele_v: float = float(ld_v["tele"])
		var lcol_v: Color = ld_v["col"] as Color
		if lt_v < ltele_v:
			var prog_l: float = clampf(lt_v / maxf(0.1, ltele_v), 0.0, 1.0)
			var cur_sp: float = lerpf(float(ld_v["spread"]), 0.14, prog_l)
			for side_v: float in [-cur_sp, cur_sp]:
				var end_v: Vector2 = orig_v + Vector2.RIGHT.rotated(bang_v + side_v) * 720.0
				draw_line(orig_v, end_v, Color(1.0, 0.18, 0.18, 0.38 + 0.55 * prog_l), 2.5 + prog_l * 3.0)
				draw_line(orig_v, end_v, Color(1.0, 0.86, 0.72, 0.65 * prog_l), 1.2)
		else:
			var fa_l: float = clampf(1.0 - (lt_v - ltele_v) / maxf(0.1, float(ld_v["fire_dur"])), 0.0, 1.0)
			for side_f: float in [-0.14, 0.14]:
				var end_f: Vector2 = orig_v + Vector2.RIGHT.rotated(bang_v + side_f) * 760.0
				draw_line(orig_v, end_f, Color(lcol_v.r, lcol_v.g, lcol_v.b, 0.88 * fa_l), 26.0 * fa_l)
				draw_line(orig_v, end_f, Color(1.0, 0.98, 0.92, 0.96 * fa_l), 9.0 * fa_l)

	# 확장형 파멸 공명 파동
	for dr_v: Dictionary in doom_rings:
		var dr_p: Vector2 = dr_v["pos"] as Vector2
		var dr_r: float = float(dr_v["r"])
		var dr_c: Color = dr_v["col"] as Color
		var dr_a: float = clampf(1.0 - dr_r / maxf(1.0, float(dr_v["max_r"])), 0.0, 1.0)
		draw_arc(dr_p, dr_r, 0.0, TAU, 48, Color(dr_c.r, dr_c.g, dr_c.b, 0.85 * dr_a), 4.5)
		draw_arc(dr_p, dr_r * 0.94, 0.0, TAU, 36, Color(1.0, 1.0, 1.0, 0.45 * dr_a), 1.8)

	# 포켓 라이벌즈식 뾰족 다색 스타버스트 타격 임팩트
	for sb_v: Dictionary in starbursts:
		var sb_p: Vector2 = sb_v["pos"] as Vector2
		var sb_r: float = float(sb_v["r"])
		var sb_c: Color = sb_v["col"] as Color
		var sb_a: float = clampf(float(sb_v["t"]) / maxf(0.05, float(sb_v["max_t"])), 0.0, 1.0)
		var sb_rot: float = float(sb_v["rot"])
		var star_pts: PackedVector2Array = PackedVector2Array()
		var core_pts: PackedVector2Array = PackedVector2Array()
		for sp_k: int in range(16):
			var sa_k: float = sb_rot + float(sp_k) * (TAU / 16.0)
			var rad_k: float = (sb_r * (1.25 - 0.25 * sb_a)) if sp_k % 2 == 0 else (sb_r * 0.36)
			star_pts.append(sb_p + Vector2(cos(sa_k) * rad_k, sin(sa_k) * rad_k))
			core_pts.append(sb_p + Vector2(cos(sa_k) * rad_k * 0.52, sin(sa_k) * rad_k * 0.52))
		draw_colored_polygon(star_pts, Color(sb_c.r, sb_c.g, sb_c.b, 0.86 * sb_a))
		draw_colored_polygon(core_pts, Color(1.0, 1.0, 0.96, 0.96 * sb_a))

	# 아이작식 거친 검정 원형 안개 테두리 제거 — 2.5D 고딕 대성당·숲 원화 시야 100% 확보!

	# 메가 진화 공명 구체 수축 -> 껍질 파쇄 대폭발 + Ω 초월 문장 시퀀스!
	var m_font_b: Font = title_font if title_font != null else (ui_font if ui_font != null else ThemeDB.fallback_font)
	for mb_v: Dictionary in mega_bursts:
		var mbp: Vector2 = mb_v["pos"] as Vector2
		var mbc: Color = mb_v["col"] as Color
		var mbt: float = float(mb_v["t"])
		var mbd: float = maxf(0.1, float(mb_v["dur"]))
		var mb_p: float = clampf(mbt / mbd, 0.0, 1.0)
		if mb_p < 0.34:
			var cp: float = mb_p / 0.34
			var cr: float = lerpf(118.0, 26.0, cp)
			draw_circle(mbp, cr, Color(mbc.r, mbc.g, mbc.b, 0.26 + cp * 0.32))
			draw_arc(mbp, cr, anim_clock * 9.0, anim_clock * 9.0 + TAU * 0.85, 32, Color(1.0, 0.96, 0.78, 0.92), 3.6)
			draw_arc(mbp, cr * 0.68, -anim_clock * 11.0, -anim_clock * 11.0 + TAU * 0.78, 24, mbc, 2.8)
		else:
			var ep_m: float = (mb_p - 0.34) / 0.66
			var ea_m: float = 1.0 - ep_m
			var er_m: float = 28.0 + ep_m * 165.0
			draw_arc(mbp, er_m, 0.0, TAU, 40, Color(mbc.r, mbc.g, mbc.b, 0.92 * ea_m), 5.0 * ea_m + 1.2)
			draw_arc(mbp, er_m * 0.74, 0.0, TAU, 32, Color(1.0, 0.96, 0.82, 0.80 * ea_m), 2.5 * ea_m + 0.8)
			for sh_k: int in range(12):
				var sha_k: float = float(sh_k) * (TAU / 12.0) + ep_m * 0.8
				var shp_k: Vector2 = mbp + Vector2(cos(sha_k), sin(sha_k)) * (36.0 + ep_m * 138.0)
				draw_circle(shp_k, 4.5 * ea_m + 1.0, Color(1.0, 0.94, 0.62, ea_m))
			draw_string_outline(m_font_b, mbp + Vector2(-42.0, -58.0 - ep_m * 28.0), "Ω", HORIZONTAL_ALIGNMENT_CENTER, 84.0, 34, 4, Color(0.04, 0.01, 0.02, 0.94 * ea_m))
			draw_string(m_font_b, mbp + Vector2(-42.0, -58.0 - ep_m * 28.0), "Ω", HORIZONTAL_ALIGNMENT_CENTER, 84.0, 34, Color(mbc.r, mbc.g, mbc.b, ea_m))

	# ST1 적룡왕 이그니스 거대 그림자 비행 복선 (실제 32비트 적룡 날갯짓 3중 소프트 그림자 + 일식 암전 + 돌풍!)
	if ignis_flyby_t > 0.0:
		var fp_ig: float = clampf(1.0 - (ignis_flyby_t / 4.2), 0.0, 1.0)
		var env_ig: float = sin(fp_ig * PI)
		var fx_ig: float = lerpf(-340.0, ROOM_W + 340.0, fp_ig)
		var fy_ig: float = lerpf(ROOM_H * 0.78, ROOM_H * 0.20, fp_ig)
		# 숲 상공을 가리는 은은한 일식(Eclipse) 분위기 암전
		draw_rect(Rect2(0.0, 0.0, ROOM_W, ROOM_H), Color(0.015, 0.018, 0.032, 0.22 * env_ig))
		# 실제 적룡왕 이그니스 32비트 비행 프레임 추출 (날갯짓 4박자 사이클!)
		var ig_tex: Texture2D = null
		if boss_anim_frames.has(4):
			var ig_arr: Array = boss_anim_frames[4] as Array
			if ig_arr.size() >= 3:
				var ig_seq: Array[int] = [0, 1, 2, 1]
				ig_tex = ig_arr[ig_seq[int(floor(anim_clock * 5.2)) % 4]] as Texture2D
		if ig_tex == null and boss_textures.size() > 4:
			ig_tex = boss_textures[4]
		var flap_sc_y: float = 1.0 + sin(anim_clock * 5.2) * 0.14
		var fly_ang: float = -0.38
		if ig_tex != null:
			var sh_w: float = 640.0
			var sh_h: float = 470.0 * flap_sc_y
			# 3중 페넘브라/엄브라 소프트 투영 그림자 (단순 다각형 완전 대체!)
			var sh_layers: Array[Dictionary] = [
				{"off": Vector2(18.0, 22.0), "sc": 1.14, "a": 0.15},
				{"off": Vector2(8.0, 10.0), "sc": 1.06, "a": 0.24},
				{"off": Vector2.ZERO, "sc": 1.00, "a": 0.44}
			]
			for sl_d: Dictionary in sh_layers:
				var sl_off: Vector2 = sl_d["off"] as Vector2
				var sl_sc: float = float(sl_d["sc"])
				var sl_a: float = float(sl_d["a"]) * env_ig
				draw_set_transform(Vector2(fx_ig, fy_ig) + sl_off, fly_ang, Vector2(sl_sc, sl_sc))
				draw_texture_rect(ig_tex, Rect2(-sh_w * 0.5, -sh_h * 0.5, sh_w, sh_h), false, Color(0.01, 0.008, 0.02, sl_a))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# 날개 하강 기류 대각선 바람결 & 불씨 재 입자
		for wi_ig: int in range(7):
			var wt_ig: float = fmod(anim_clock * 2.2 + float(wi_ig) * 0.17, 1.0)
			var wx_ig: float = fx_ig - 260.0 + float(wi_ig) * 78.0 + wt_ig * 140.0
			var wy_ig: float = fy_ig + (float(wi_ig % 3) - 1.0) * 110.0 - wt_ig * 58.0
			var wa_ig: float = sin(wt_ig * PI) * env_ig
			draw_line(Vector2(wx_ig, wy_ig), Vector2(wx_ig + 64.0, wy_ig - 26.0), Color(0.84, 0.90, 0.78, 0.16 * wa_ig), 1.8)
			draw_circle(Vector2(wx_ig + 24.0, wy_ig - 10.0), 2.2, Color(1.0, 0.56, 0.20, 0.55 * wa_ig))

	# 챕터별 환경 날씨 파티클 (보스전 대각선 빗줄기 / 숲 반딧불이 / 묘지 안개 / 성채·화산 불티 / 설산 눈발)
	var is_boss_rain: bool = _has_active_boss() and current_stage_idx < 4
	for wp: Dictionary in weather_particles:
		var p: Vector2 = wp["pos"] as Vector2
		var sz: float = float(wp["sz"])
		if is_boss_rain:
			draw_line(p, p + Vector2(-7.0, 22.0), Color(0.76, 0.88, 1.0, 0.32), 1.3)
		elif current_stage_idx == 0:
			var glow: float = 0.45 + sin(anim_clock * 4.0 + float(wp["phase"])) * 0.35
			draw_circle(p, sz, Color(0.68, 1.0, 0.55, glow * 0.65))
		elif current_stage_idx == 1:
			draw_circle(p, sz * 1.6, Color(0.65, 0.45, 0.95, 0.22))
		elif current_stage_idx == 3:
			draw_circle(p, sz * 0.95, Color(0.88, 0.96, 1.0, 0.68))
		else:
			draw_circle(p, sz, Color(1.0, 0.52, 0.16, 0.62))

	# 고스트 오브 쓰시마 스타일 「인도하는 불씨 바람 (Guiding Ember Wind)」:
	# 방 토벌 완료 후 미탐험/군주 관문 방향으로 은은한 금빛·은빛 바람결이 흘러 자연스럽게 길을 안내!
	if not rooms.is_empty() and cur_room_idx >= 0 and cur_room_idx < rooms.size():
		var cur_rw: Dictionary = rooms[cur_room_idx]
		if bool(cur_rw["cleared"]):
			var portals_w: Array[Dictionary] = _get_room_exit_portals()
			var best_wp: Vector2 = Vector2.ZERO
			var best_sc: int = -1
			for pw: Dictionary in portals_w:
				if str(pw.get("gate_kind", "normal")) == "secret_wall":
					continue
				var tid_w: int = int(pw.get("target", -1))
				var sc_w: int = 1
				if tid_w >= 0 and tid_w < rooms.size():
					var tr_w: Dictionary = rooms[tid_w]
					if str(tr_w.get("type", "")) == "boss":
						sc_w = 5
					elif not bool(tr_w.get("visited", false)):
						sc_w = 4
					elif not bool(tr_w.get("cleared", false)):
						sc_w = 3
				if sc_w > best_sc:
					best_sc = sc_w
					best_wp = pw["pos"] as Vector2
			if best_sc > 0:
				var w_vec: Vector2 = best_wp - player_pos
				var w_dist: float = w_vec.length()
				if w_dist > 110.0:
					var w_dir: Vector2 = w_vec / w_dist
					var w_perp: Vector2 = Vector2(-w_dir.y, w_dir.x)
					for wi: int in range(4):
						var wf: float = fmod(anim_clock * (0.58 + float(wi) * 0.08) + float(wi) * 0.27, 1.0)
						var w_alpha: float = sin(wf * PI) * 0.44
						var lat_off: float = (float(wi) - 1.5) * 28.0 + sin(anim_clock * 3.2 + float(wi) * 1.4) * 10.0
						var start_d: float = lerpf(42.0, minf(w_dist - 40.0, 290.0), wf)
						var pts_w: PackedVector2Array = PackedVector2Array()
						for seg_w: int in range(6):
							var sf: float = float(seg_w) / 5.0
							var d_s: float = start_d + sf * 74.0
							var wave_s: float = sin(sf * PI * 1.5 + anim_clock * 4.5 + float(wi)) * 9.0
							pts_w.append(player_pos + w_dir * d_s + w_perp * (lat_off + wave_s))
						draw_polyline(pts_w, Color(1.0, 0.90, 0.62, w_alpha), 1.8)
						if pts_w.size() >= 6:
							draw_circle(pts_w[5], 2.4, Color(1.0, 0.72, 0.30, w_alpha * 1.35))

func _draw_tactical_crosshair() -> void:
	if active_menu != "":
		return
	var mp: Vector2 = get_global_mouse_position()
	var ccol: Color = Color(0.55, 0.96, 1.0, 0.95) if q_aiming else Color(1.0, 0.94, 0.72, 0.82)
	var r: float = 9.0 if q_aiming else 7.0
	draw_line(mp + Vector2(-r - 4.0, 0.0), mp + Vector2(-r + 2.0, 0.0), ccol, 1.8)
	draw_line(mp + Vector2(r - 2.0, 0.0), mp + Vector2(r + 4.0, 0.0), ccol, 1.8)
	draw_line(mp + Vector2(0.0, -r - 4.0), mp + Vector2(0.0, -r + 2.0), ccol, 1.8)
	draw_line(mp + Vector2(0.0, r - 2.0), mp + Vector2(0.0, r + 4.0), ccol, 1.8)
	draw_circle(mp, 2.0, Color(1.0, 1.0, 1.0, 0.92))

func _draw_dungeon_minimap() -> void:
	if not show_minimap or rooms.is_empty():
		return
	var panel: Rect2 = Rect2(ROOM_W - 252.0, 14.0, 238.0, 92.0)
	draw_rect(panel, Color(0.05, 0.04, 0.08, 0.80))
	draw_rect(panel, Color(0.68, 0.54, 0.28, 0.75), false, 1.4)

	var ox: float = panel.position.x + 18.0
	var oy: float = panel.position.y + 18.0
	var sx: float = 33.0
	var sy: float = 28.0

	# 1) 분기 연결선
	for rm: Dictionary in rooms:
		var p1: Vector2 = rm["map_pos"] as Vector2
		var v1: Vector2 = Vector2(ox + p1.x * sx, oy + p1.y * sy)
		for tid_v: Variant in (rm["next_ids"] as Array):
			var tid: int = int(tid_v)
			if tid >= 0 and tid < rooms.size():
				var t_rm: Dictionary = rooms[tid]
				var p2: Vector2 = t_rm["map_pos"] as Vector2
				var v2: Vector2 = Vector2(ox + p2.x * sx, oy + p2.y * sy)
				var is_locked_edge: bool = bool(t_rm.get("requires_secret", false)) and not secret_route_unlocked
				var lcol: Color = Color(0.40, 0.36, 0.46, 0.45) if is_locked_edge else (Color(0.88, 0.76, 0.42, 0.85) if bool(rm["visited"]) else Color(0.55, 0.56, 0.65, 0.60))
				draw_line(v1, v2, lcol, 2.0)

	# 2) 노드 아이콘 (색상/크기 구분)
	for i: int in range(rooms.size()):
		var rm2: Dictionary = rooms[i]
		var mp: Vector2 = rm2["map_pos"] as Vector2
		var np: Vector2 = Vector2(ox + mp.x * sx, oy + mp.y * sy)
		var rtype: String = str(rm2["type"])
		var locked_n: bool = bool(rm2.get("requires_secret", false)) and not secret_route_unlocked
		var col: Color = Color(0.45, 0.48, 0.55)
		match rtype:
			"start": col = Color(0.85, 0.88, 0.95)
			"well": col = Color(0.35, 0.90, 1.0)
			"camp": col = Color(0.42, 0.88, 0.52)
			"rescue": col = Color(1.0, 0.88, 0.35)
			"altar": col = Color(0.90, 0.30, 0.36)
			"elite": col = Color(1.0, 0.62, 0.24)
			"secret": col = Color(0.35, 0.32, 0.42) if locked_n else Color(0.80, 0.48, 1.0)
			"boss": col = Color(0.98, 0.22, 0.24)
			_: col = Color(0.42, 0.78, 0.48) if bool(rm2["cleared"]) else Color(0.62, 0.42, 0.42)
		var nr: float = 7.5 if (rtype == "boss" or i == cur_room_idx) else 5.5
		draw_circle(np, nr, col)
		if i == cur_room_idx:
			draw_arc(np, nr + 3.2, 0.0, TAU, 18, Color(1.0, 0.94, 0.45, 0.98), 2.0)

func _draw_loot_drops(font: Font) -> void:
	# 디아블로식 전리품 드롭: 등급별 수직 빛기둥 + 회전하는 유물 수정구 + 이름표 배지
	for ld: Dictionary in loot_drops:
		var lp: Vector2 = ld["pos"] as Vector2
		var col: Color = ld["col"] as Color
		var is_rel: bool = (str(ld["kind"]) == "relic")
		var bob_l: float = sin(anim_clock * 5.2 + float(ld["phase"])) * 3.5
		var beam_h: float = 175.0 if is_rel else 96.0
		var beam_w: float = 18.0 if is_rel else 10.0
		# 수직 등급 빛기둥 (전설 황금 / 영웅 보라 / 희귀 하늘 / 보급 초록)
		draw_rect(Rect2(lp.x - beam_w * 0.5, lp.y - beam_h, beam_w, beam_h), Color(col.r, col.g, col.b, 0.16))
		draw_rect(Rect2(lp.x - beam_w * 0.18, lp.y - beam_h, beam_w * 0.36, beam_h), Color(1.0, 0.98, 0.92, 0.36))
		draw_set_transform(lp + Vector2(0.0, 6.0), 0.0, Vector2(1.0, 0.55))
		draw_arc(Vector2.ZERO, 16.0 if is_rel else 11.0, 0.0, TAU, 20, Color(col.r, col.g, col.b, 0.85), 2.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var orb_p: Vector2 = lp + Vector2(0.0, -8.0 + bob_l)
		if is_rel:
			var r_pts: PackedVector2Array = PackedVector2Array([
				orb_p + Vector2(0.0, -10.0), orb_p + Vector2(8.0, 0.0), orb_p + Vector2(0.0, 10.0), orb_p + Vector2(-8.0, 0.0)
			])
			draw_colored_polygon(r_pts, col)
			draw_polyline(PackedVector2Array([r_pts[0], r_pts[1], r_pts[2], r_pts[3], r_pts[0]]), Color(1.0, 0.98, 0.90, 0.96), 1.6)
		else:
			draw_circle(orb_p, 7.5, col)
			draw_circle(orb_p + Vector2(-2.0, -2.0), 2.8, Color(1.0, 1.0, 1.0, 0.92))
		# 플로팅 아이템 이름표 배지 (전투 중 시선 분산 방지: 클리어 후 또는 220px 근접 시에만 표시!)
		var show_tag_l: bool = enemies.is_empty() or lp.distance_to(player_pos) <= 220.0
		if show_tag_l:
			var tag_txt: String = "[%s] %s" % [str(ld["rarity"]), str(ld["name"])] if is_rel else str(ld["name"])
			var tw: float = clampf(float(tag_txt.length()) * 7.2 + 16.0, 104.0, 210.0)
			var trect: Rect2 = Rect2(lp.x - tw * 0.5, lp.y - 38.0 + bob_l * 0.5, tw, 20.0)
			draw_rect(trect, Color(0.04, 0.035, 0.06, 0.88))
			draw_rect(trect, Color(col.r, col.g, col.b, 0.92), false, 1.3)
			draw_string(font, trect.position + Vector2(4.0, 14.0), tag_txt, HORIZONTAL_ALIGNMENT_CENTER, tw - 8.0, 10, col)

func _draw_room_wayfinder(font: Font) -> void:
	# 대형 1480x920 전장 길찾기 나침반: 영웅 주변 궤도 화살표로 출구 포탈·포획기·미개봉 상자/성소/유물 방향 안내!
	if mode != Mode.DUNGEON or rooms.is_empty():
		return
	var room: Dictionary = rooms[cur_room_idx]
	var targets: Array[Dictionary] = []
	if not capture_ring.is_empty() and not bool(capture_ring["done"]) and not bool(capture_ring["active"]):
		targets.append({"pos": capture_ring["pos"] as Vector2, "col": Color(0.35, 0.96, 1.0), "lbl": "포획기"})
	if bool(room["cleared"]):
		for ep_w: Dictionary in _get_room_exit_portals():
			if not bool(ep_w.get("locked", false)):
				var ep_lbl: String = str(ep_w["label"])
				var short_l: String = "군주" if ep_lbl.find("군주") >= 0 else ("비경" if ep_lbl.find("비경") >= 0 else "출구")
				targets.append({"pos": ep_w["pos"] as Vector2, "col": ep_w["col"] as Color, "lbl": short_l})
	if bool(room.get("has_chest", false)) and not bool(room.get("chest_opened", false)):
		targets.append({"pos": room["chest_pos"] as Vector2, "col": Color(1.0, 0.84, 0.25), "lbl": "상자"})
	if bool(room.get("has_shrine", false)) and not bool(room.get("shrine_used", false)):
		targets.append({"pos": room["shrine_pos"] as Vector2, "col": Color(0.45, 0.96, 1.0), "lbl": "성소"})
	for ld_w: Dictionary in loot_drops:
		targets.append({"pos": ld_w["pos"] as Vector2, "col": ld_w["col"] as Color, "lbl": "유물"})
	if not corpse_carve.is_empty():
		targets.append({"pos": corpse_carve["pos"] as Vector2, "col": Color(1.0, 0.88, 0.30), "lbl": "전리품"})

	var pulse_w: float = 0.78 + sin(anim_clock * 6.0) * 0.22
	for tgt: Dictionary in targets:
		var tp: Vector2 = tgt["pos"] as Vector2
		var diff: Vector2 = tp - player_pos
		var d: float = diff.length()
		if d < 250.0:
			continue
		var dir: Vector2 = diff / d
		var perp: Vector2 = Vector2(-dir.y, dir.x)
		var col: Color = tgt["col"] as Color
		var base_p: Vector2 = player_pos + dir * 74.0
		var tip: Vector2 = base_p + dir * 13.0
		var chev: PackedVector2Array = PackedVector2Array([
			tip, base_p + perp * 7.0, base_p + dir * 3.5, base_p - perp * 7.0
		])
		draw_colored_polygon(chev, Color(col.r, col.g, col.b, 0.90 * pulse_w))
		draw_string(font, base_p - dir * 12.0 + Vector2(-24.0, 4.0), str(tgt["lbl"]), HORIZONTAL_ALIGNMENT_CENTER, 48.0, 9, Color(col.r, col.g, col.b, 0.92 * pulse_w))

func _draw_xp_gems() -> void:
	# 소울/XP 젬 · 황금 골드 · D&D 2 구운 고기(Roast Meat) 드롭 렌더링
	for gm: Dictionary in xp_gems:
		var gp: Vector2 = gm["pos"] as Vector2
		var bob_g: float = sin(anim_clock * 6.0 + float(gm["phase"])) * 2.5
		var p: Vector2 = gp + Vector2(0.0, -4.0 + bob_g)
		var gkind: String = str(gm["kind"])
		if gkind == "meat":
			# D&D 2 상징 뼈다귀 구운 고기! (타원 그림자 + 황금빛 육즙 + 양쪽 하얀 뼈 끝 + 따뜻한 김)
			_draw_ellipse_shadow(gp + Vector2(0.0, 9.0), 14.0, 5.5, 0.45)
			draw_circle(p, 14.0, Color(1.0, 0.64, 0.24, 0.18))
			draw_line(p + Vector2(-12.0, 1.0), p + Vector2(12.0, -1.0), Color(0.96, 0.94, 0.86, 0.98), 4.2)
			draw_circle(p + Vector2(-12.0, 0.0), 3.0, Color(0.98, 0.96, 0.90, 0.98))
			draw_circle(p + Vector2(-11.0, 3.0), 2.5, Color(0.96, 0.94, 0.86, 0.98))
			draw_circle(p + Vector2(12.0, -2.0), 3.0, Color(0.98, 0.96, 0.90, 0.98))
			draw_set_transform(p, -0.14, Vector2(1.22, 0.84))
			draw_circle(Vector2.ZERO, 8.2, Color(0.58, 0.22, 0.10, 0.98))
			draw_circle(Vector2(-1.0, -1.5), 6.2, Color(0.84, 0.38, 0.18, 0.98))
			draw_circle(Vector2(-2.5, -2.8), 2.6, Color(1.0, 0.72, 0.42, 0.92))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif gkind == "gold":
			draw_circle(p, 11.0, Color(1.0, 0.80, 0.20, 0.24))
			draw_circle(p, 5.5, Color(1.0, 0.84, 0.24, 0.98))
			draw_circle(p, 2.5, Color(1.0, 0.98, 0.78, 0.98))
		else:
			draw_circle(p, 13.0, Color(0.72, 0.28, 1.0, 0.28))
			var gem_pts: PackedVector2Array = PackedVector2Array([
				p + Vector2(0.0, -7.5), p + Vector2(5.5, 0.0), p + Vector2(0.0, 7.5), p + Vector2(-5.5, 0.0)
			])
			draw_colored_polygon(gem_pts, Color(0.80, 0.42, 1.0, 0.98))
			draw_polyline(PackedVector2Array([gem_pts[0], gem_pts[1], gem_pts[2], gem_pts[3], gem_pts[0]]), Color(0.98, 0.86, 1.0, 0.95), 1.3)

func _draw_floor_signs() -> void:
	if mode == Mode.TAVERN:
		return
	for s: Dictionary in _get_floor_signs():
		var p: Vector2 = s["pos"] as Vector2
		var glow: float = 0.45 + sin(anim_clock * 4.0) * 0.25
		var pts: PackedVector2Array = PackedVector2Array([
			p + Vector2(0.0, -10.0), p + Vector2(12.0, 0.0), p + Vector2(0.0, 10.0), p + Vector2(-12.0, 0.0)
		])
		draw_colored_polygon(pts, Color(1.0, 0.78, 0.30, glow * 0.35))
		draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), Color(1.0, 0.85, 0.42, glow), 1.6)

func _draw_dust_particles() -> void:
	for dp: Dictionary in dust_particles:
		var t: float = clampf(float(dp["life"]) / maxf(0.001, float(dp["max_life"])), 0.0, 1.0)
		var c: Color = dp["col"] as Color
		var radius: float = float(dp["r"]) * (0.4 + 0.6 * t)
		draw_circle(dp["pos"] as Vector2, radius, Color(c.r, c.g, c.b, c.a * t))

func _draw_dash_ghosts() -> void:
	for g: Dictionary in dash_ghosts:
		var t: float = clampf(float(g["life"]) / maxf(0.001, float(g["max_life"])), 0.0, 1.0)
		var alpha: float = pow(t, 1.45) * 0.66
		var col: Color = g["col"] as Color
		var tint: Color = Color(col.r * 0.95, col.g * 0.95, col.b * 0.95, alpha) if (phantom_timer > 0.0 or just_dodge_buff > 0.0) else Color(col.r * 0.55, col.g * 0.55, col.b * 0.58, alpha)
		var pos: Vector2 = g["pos"] as Vector2
		var sz: Vector2 = g["size"] as Vector2
		var sc: Vector2 = g["scale"] as Vector2
		var f_sign: float = float(g["facing"])
		var g_rot: float = float(g.get("rot", 0.0))
		var tex: Texture2D = g["tex"] as Texture2D

		draw_set_transform(pos, g_rot, Vector2(f_sign * sc.x, sc.y))
		if tex != null:
			draw_texture_rect(tex, Rect2(-sz * 0.5, sz), false, tint)
		else:
			draw_circle(Vector2.ZERO, 18.0, tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_npc(pos: Vector2, key: String, sz: float, fallback: Color, face_x: float = 1.0, phase_off: float = 0.0, lean_rad: float = 0.0) -> void:
	# 발바닥 기준 자연스러운 유기적 호흡 신축 + 부드러운 시선 전환 (딱딱한 상하 부유 제거!)
	var breath: float = sin(anim_clock * 2.3 + phase_off) * 0.024
	var foot_anchor: Vector2 = pos + Vector2(0.0, sz * 0.44)
	draw_set_transform(foot_anchor, lean_rad, Vector2(face_x * (1.0 - breath), 1.0 + breath))
	if npc_textures.has(key):
		var tex: Texture2D = npc_textures[key] as Texture2D
		draw_texture_rect(tex, Rect2(Vector2(-sz * 0.5, -sz * 0.94), Vector2(sz, sz)), false)
	else:
		draw_circle(Vector2(0.0, -sz * 0.42), sz * 0.35, fallback)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _get_player_draw_texture(hid: String) -> Texture2D:
	# 대드루이드 노아 변신 4프레임 풀 애니메이션 (0=대기, 1-0-2-0 4박자 질주 / 0-1-2-1 부드러운 날갯짓, 3=공격!)
	if hid == "druid" and GameState.druid_form > 0:
		var df_idx: int = GameState.druid_form
		if druid_form_anim_frames.has(df_idx):
			var dff: Array = druid_form_anim_frames[df_idx] as Array
			if dff.size() >= 4:
				if swing_anim > 0.0 or omega_holding or roll_timer > 0.0:
					return dff[3] as Texture2D
				var is_winged_f: bool = (df_idx == 3 or df_idx == 5 or df_idx == 6)
				if is_winged_f:
					var w_seq: Array[int] = [0, 1, 2, 1]
					var wf_i: int = w_seq[int(floor(anim_clock * (6.4 if player_vel.length() > 18.0 else 4.2))) % 4]
					return dff[wf_i] as Texture2D
				if player_vel.length() > 14.0:
					var g_seq: Array[int] = [1, 0, 2, 0]
					var mf_i: int = g_seq[int(floor(walk_phase * 0.92)) % 4]
					return dff[mf_i] as Texture2D
				return dff[0] as Texture2D
		if druid_form_textures.has(df_idx):
			return druid_form_textures[df_idx] as Texture2D

	# 전 영웅 7인 8프레임 풀 애니메이션 (상하좌우 자연스러운 보폭 동기화!)
	if hero_anim_frames.has(hid):
		var frames: Array = hero_anim_frames[hid] as Array
		if frames.size() >= 8:
			if is_guarding or roll_timer > 0.0 or hurt_invuln > 0.35 or (phantom_timer > 0.0 and swing_anim > 0.72):
				return frames[7] as Texture2D
			if swing_anim > 0.62 or omega_holding:
				return frames[5] as Texture2D
			if swing_anim > 0.0:
				return frames[6] as Texture2D
			if player_vel.length() > 14.0:
				var frame_idx: int = int(floor(walk_phase * 0.68)) % 4
				return frames[frame_idx] as Texture2D
			return frames[4] as Texture2D
		elif frames.size() >= 2:
			if swing_anim > 0.0 or omega_holding or (phantom_timer > 0.0 and is_guarding):
				return frames[1] as Texture2D
			return frames[0] as Texture2D

	if hero_textures.has(hid):
		return hero_textures[hid] as Texture2D
	return null

func _get_belt_depth_scale(world_y: float) -> float:
	if mode != Mode.DUNGEON:
		return 1.0
	var ab: Dictionary = _get_stage_arena_bounds()
	var min_y_d: float = float(ab["min_y"])
	var max_y_d: float = float(ab["max_y"])
	var t_d: float = clampf((world_y - min_y_d) / maxf(1.0, max_y_d - min_y_d), 0.0, 1.0)
	return lerpf(0.92, 1.10, t_d)

func _draw_player_hero() -> void:
	var hid: String = _get_hero_id()
	var vis: Dictionary = HERO_VISUALS.get(hid, HERO_VISUALS["paladin"]) as Dictionary
	var sc: Vector2 = vis["scale"] as Vector2
	var is_druid_beast: bool = (hid == "druid" and GameState.druid_form > 0)
	var df_cur: int = GameState.druid_form if is_druid_beast else 0
	var is_winged_beast: bool = (df_cur == 3 or df_cur == 5 or df_cur == 6)
	var is_moving: bool = player_vel.length() > 14.0 and roll_timer <= 0.0
	var idle_breathe: float = sin(anim_clock * 2.4) * 0.018 if (not is_moving and roll_timer <= 0.0) else 0.0
	var base_bob_amp: float = 2.2 if mode == Mode.TAVERN else 3.0
	var step_bob: float = ((1.0 - cos(walk_phase * 2.0)) * 0.5 * base_bob_amp) if is_moving else 0.0
	if is_winged_beast:
		var vy_glide: float = clampf(-player_vel.y / 240.0, -1.0, 1.0) * 4.5
		step_bob = 9.5 + vy_glide + sin(anim_clock * (6.0 if is_moving else 4.0)) * 4.2
	elif df_cur == 1 and is_moving:
		step_bob = (1.0 - cos(walk_phase * 2.2)) * 0.5 * 4.2
	elif df_cur == 2 and is_moving:
		step_bob = (1.0 - cos(walk_phase * 1.7)) * 0.5 * 2.0
	var combo3_lift: float = (sin((1.0 - swing_anim) * PI) * 10.0) if (swing_anim > 0.0 and combo_step == 3 and roll_timer <= 0.0) else 0.0
	var recoil_p: float = clampf(hurt_recoil_t / 0.28, 0.0, 1.0)
	var hurt_lift: float = sin(recoil_p * PI) * 8.5 if hurt_recoil_t > 0.0 else 0.0
	var total_lift: float = (roll_lift if roll_timer > 0.0 else (step_bob + combo3_lift + hurt_lift)) + dnd_action.z

	var sway_amp: float = 0.022 if mode == Mode.TAVERN else 0.030
	var tilt: float = run_lean + (sin(walk_phase) * sway_amp if (is_moving and not is_winged_beast) else sin(anim_clock * 1.8) * 0.008)
	if is_winged_beast:
		tilt = clampf(player_vel.x / 260.0, -1.0, 1.0) * 0.14
	var gather_crouch: float = 0.0
	if dnd_action.is_sliding():
		gather_crouch = 11.0
		tilt = -0.44 * visual_facing
	elif dnd_action.is_diving:
		tilt = 0.42 * visual_facing
	elif roll_timer > 0.0:
		tilt = roll_angle
	elif hurt_recoil_t > 0.0:
		# 피격 시 뒤로 확 젖혀지는 경직 리코일 포즈!
		tilt = -0.32 * visual_facing * recoil_p
	elif is_guarding:
		gather_crouch = 2.0
		tilt = 0.04 * visual_facing
	elif ember_absorb_active:
		gather_crouch = 4.5 + sin(anim_clock * 16.0) * 1.5
		tilt = 0.16 * facing_sign
	elif special_arena_mode == "lord_defense" and lord_kneel_taunt:
		gather_crouch = 8.5 + sin(anim_clock * 2.4) * 1.0
		tilt = -0.10 * facing_sign
	elif swing_anim > 0.0:
		# 3단계 타격 모션(선딜 뒤로 당김 -> 폭발적 전방 베기 -> 잔심 회수)
		var sw_p: float = 1.0 - swing_anim
		if sw_p < 0.22:
			tilt = -0.22 * facing_sign * (1.0 - sw_p / 0.22)
		else:
			tilt = lerpf(0.26, 0.04, (sw_p - 0.22) / 0.78) * facing_sign * (1.12 if combat_stance == 0 else 1.0)

	var beast_sz_table: Array[float] = [64.0, 78.0, 86.0, 98.0, 92.0, 106.0, 102.0]
	var base_px: float = beast_sz_table[clampi(df_cur, 0, beast_sz_table.size() - 1)] if is_druid_beast else 64.0
	var w_sz: Vector2 = Vector2(base_px, base_px) if is_druid_beast else Vector2(64.0 * sc.x, 64.0 * sc.y)
	var draw_pos: Vector2 = player_pos + Vector2(0.0, -total_lift + gather_crouch)
	var shadow_scale: float = clampf(1.0 - total_lift * 0.020, 0.56, 1.0)
	var sh_rx: float = (base_px * 0.34 if is_druid_beast else 19.0 * sc.x) * shadow_scale
	_draw_ellipse_shadow(player_pos + Vector2(0.0, w_sz.y * 0.34), sh_rx, sh_rx * 0.48, 0.50)

	# 깔끔한 32비트 캐릭터 실루엣 집중 (방패·구르기·스킬 시 어색한 파랑·노랑 원형 아크 전면 제거!)
	if player_doom_t > 0.0:
		var df_p: Font = ui_font if ui_font != null else ThemeDB.fallback_font
		draw_string_outline(df_p, draw_pos + Vector2(-42.0, -52.0), "파멸 %.1f" % player_doom_t, HORIZONTAL_ALIGNMENT_CENTER, 84.0, 13, 3, Color(0.04, 0.01, 0.06, 0.95))
		draw_string(df_p, draw_pos + Vector2(-42.0, -52.0), "파멸 %.1f" % player_doom_t, HORIZONTAL_ALIGNMENT_CENTER, 84.0, 13, Color(0.55, 0.96, 1.0))

	# 《일곱 번째 불씨》 전용 [F] Ω 메가 초월 각성: 32비트 픽셀 황금 천사 날개 + 불티! (평면 원형 링 제거)
	if phantom_timer > 0.0:
		var wf_sc: float = 1.0 + sin(anim_clock * 9.5) * 0.09
		if vfx_textures.has("wing_gold"):
			var ww_h: float = 128.0 * wf_sc
			var wh_h: float = 96.0 * (1.0 / wf_sc)
			draw_texture_rect(vfx_textures["wing_gold"] as Texture2D, Rect2(draw_pos.x - ww_h * 0.5, draw_pos.y - wh_h * 0.58, ww_h, wh_h), false, Color(1.0, 0.96, 0.82, 0.92) if true_seventh_active else Color(1.0, 0.72, 0.45, 0.78))
		var mf_h: Font = ui_font if ui_font != null else ThemeDB.fallback_font
		draw_string_outline(mf_h, draw_pos + Vector2(-18.0, -48.0 - sin(anim_clock * 5.0) * 3.0), "Ω", HORIZONTAL_ALIGNMENT_CENTER, 36.0, 15, 3, Color(0.06, 0.02, 0.02, 0.94))
		draw_string(mf_h, draw_pos + Vector2(-18.0, -48.0 - sin(anim_clock * 5.0) * 3.0), "Ω", HORIZONTAL_ALIGNMENT_CENTER, 36.0, 15, Color(1.0, 0.94, 0.46))
		for em7: int in range(7):
			var ea7: float = anim_clock * 4.2 + float(em7) * (TAU / 7.0)
			var ep7: Vector2 = draw_pos + Vector2(cos(ea7) * 30.0, sin(ea7) * 14.0 - 4.0)
			draw_circle(ep7, 2.4, Color(1.0, 0.90, 0.48, 0.88))
	elif mode == Mode.DUNGEON and hit_combo_count >= 10:
		var em_a: float = clampf(float(hit_combo_count - 8) / 14.0, 0.25, 0.75)
		for ek: int in range(3):
			var ea_k: float = anim_clock * 4.5 + float(ek) * (TAU / 3.0)
			var ep_k: Vector2 = draw_pos + Vector2(cos(ea_k) * 20.0, sin(ea_k) * 12.0 - fmod(anim_clock * 18.0 + float(ek) * 9.0, 22.0))
			draw_circle(ep_k, 2.2, Color(1.42, 0.95, 0.36, 0.78 * em_a))

	var tex: Texture2D = _get_player_draw_texture(hid)
	var hurt_tint: Color = Color.WHITE
	if hurt_flash_white_t > 0.0:
		hurt_tint = Color(2.6, 2.6, 2.6, 1.0)
	elif hurt_recoil_t > 0.0:
		hurt_tint = Color(1.9, 0.48, 0.48, 1.0)
	elif hurt_invuln > 0.0 and int(floor(anim_clock * 22.0)) % 2 == 0:
		hurt_tint = Color(1.5, 0.65, 0.65, 0.72)
	if guard_hit_flash > 0.08:
		hurt_tint = hurt_tint.lerp(Color(1.38, 1.34, 1.24, 1.0), clampf(guard_hit_flash, 0.0, 1.0))
	elif omega_holding and omega_charge >= 0.95:
		hurt_tint = Color(1.22, 1.14, 1.05, 1.0)

	# 드루이드 AAA 자연 변신 모핑: 32비트 마법진 + 정령 불꽃 + 부드러운 크로스페이드!
	var morph_sc: float = 1.0
	if druid_morph_t > 0.0 and hid == "druid":
		var mp: float = clampf(1.0 - druid_morph_t / maxf(0.05, druid_morph_dur), 0.0, 1.0)
		morph_sc = lerpf(0.76, 1.10, minf(1.0, mp * 1.45)) if mp < 0.72 else lerpf(1.10, 1.0, (mp - 0.72) / 0.28)
		var mc: Color = druid_morph_col
		if vfx_textures.has("magic_circle"):
			var mcr: float = lerpf(56.0, 118.0, mp)
			draw_set_transform(player_pos + Vector2(0.0, 16.0), mp * 2.2, Vector2(1.0, 0.58))
			draw_texture_rect(vfx_textures["magic_circle"] as Texture2D, Rect2(-mcr * 0.5, -mcr * 0.5, mcr, mcr), false, Color(mc.r * 1.2, mc.g * 1.2, mc.b * 1.2, (1.0 - mp) * 0.85))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for pl_m: int in range(6):
			var pma: float = mp * TAU * 1.5 + float(pl_m) * (TAU / 6.0)
			var pmp: Vector2 = draw_pos + Vector2(cos(pma) * lerpf(16.0, 52.0, mp), sin(pma) * lerpf(10.0, 28.0, mp) - mp * 26.0)
			if not vfx_flames_gold.is_empty():
				var ftex_m: Texture2D = vfx_flames_gold[int(floor(anim_clock * 12.0 + float(pl_m))) % vfx_flames_gold.size()]
				var fsz_m: float = lerpf(24.0, 10.0, mp)
				draw_texture_rect(ftex_m, Rect2(pmp - Vector2(fsz_m * 0.5, fsz_m * 0.5), Vector2(fsz_m, fsz_m)), false, Color(mc.r * 1.3, mc.g * 1.3, mc.b * 1.3, (1.0 - mp) * 0.92))
		if druid_prev_tex != null and mp < 0.55:
			var prev_a: float = clampf(1.0 - mp / 0.55, 0.0, 1.0)
			var prev_sc: float = lerpf(1.0, 1.22, mp / 0.55)
			draw_set_transform(Vector2(draw_pos.x, draw_pos.y + w_sz.y * 0.5), tilt, Vector2(visual_facing * prev_sc, prev_sc))
			draw_texture_rect(druid_prev_tex, Rect2(-w_sz.x * 0.5, -w_sz.y, w_sz.x, w_sz.y), false, Color(mc.r, mc.g, mc.b, prev_a * 0.68))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		hurt_tint = hurt_tint.lerp(Color(1.0 + mc.r * 0.45, 1.0 + mc.g * 0.45, 1.0 + mc.b * 0.45, 1.0), (1.0 - mp) * 0.62)
	if is_druid_beast and druid_morph_t <= 0.0:
		var amb_cols: Array[Color] = [Color.WHITE, Color(0.48, 0.98, 0.68), Color(0.92, 0.72, 0.36), Color(0.55, 0.96, 1.0), Color(0.26, 0.76, 1.0), Color(0.36, 1.0, 0.58), Color(1.0, 0.76, 0.24)]
		var ac_d: Color = amb_cols[clampi(df_cur, 0, amb_cols.size() - 1)]
		for ai_d: int in range(3):
			var at_d: float = fmod(anim_clock * 0.85 + float(ai_d) * 0.333, 1.0)
			var ap_d: Vector2 = draw_pos + Vector2(sin(anim_clock * 3.2 + float(ai_d) * 2.1) * 30.0, 18.0 - at_d * 50.0)
			draw_circle(ap_d, (1.0 - at_d) * 2.8 + 0.7, Color(ac_d.r, ac_d.g, ac_d.b, (1.0 - at_d) * 0.70))

	# 발밑 기준 피벗 + 2.5D 벨트스크롤 원근감 스케일링 (앞줄 1.10x ↔ 뒷줄 0.92x!)
	var p_persp: float = _get_belt_depth_scale(player_pos.y)
	var guard_sx: float = 1.03 if is_guarding else 1.0
	var guard_sy: float = 0.96 if is_guarding else 1.0
	var sx: float = visual_facing * hero_squash.x * run_pitch_scale.x * (1.0 - idle_breathe) * morph_sc * guard_sx * p_persp
	var sy: float = hero_squash.y * run_pitch_scale.y * (1.0 + idle_breathe) * morph_sc * guard_sy * p_persp
	if roll_timer > 0.0:
		draw_set_transform(draw_pos, tilt, Vector2(sx, sy))
		if tex != null:
			draw_texture_rect(tex, Rect2(-w_sz * 0.5, w_sz), false, hurt_tint)
		else:
			draw_circle(Vector2.ZERO, 18.0 * sc.x, Color(0.35, 0.65, 1.0))
	else:
		draw_set_transform(Vector2(draw_pos.x, draw_pos.y + w_sz.y * 0.5), tilt, Vector2(sx, sy))
		if tex != null:
			draw_texture_rect(tex, Rect2(-w_sz.x * 0.5, -w_sz.y, w_sz.x, w_sz.y), false, hurt_tint)
		else:
			draw_circle(Vector2(0.0, -w_sz.y * 0.5), 18.0 * sc.x, Color(0.35, 0.65, 1.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 역할 역전 '잿빛 군주 소환전': 플레이어 머리 위 황금 면사포(두건)
	if mode == Mode.DUNGEON and special_arena_mode == "lord_defense":
		_draw_golden_veil_turban(draw_pos + Vector2(0.0, -24.0), 1.05)

	# 1번 「불씨 흡수 의식」 연출: 떠오른 군주의 불씨 핵에서 진홍·황금 소용돌이 에너지가 영웅의 손으로 집중 흡수!
	if ember_absorb_prog > 0.02 and not corpse_carve.is_empty():
		var core_origin: Vector2 = (corpse_carve["pos"] as Vector2) + Vector2(0.0, -34.0)
		var hand_pt: Vector2 = draw_pos + Vector2(facing_sign * 18.0, 2.0)
		var mid1: Vector2 = core_origin.lerp(hand_pt, 0.35) + Vector2(0.0, -36.0 + sin(anim_clock * 14.0) * 10.0)
		var mid2: Vector2 = core_origin.lerp(hand_pt, 0.70) + Vector2(0.0, 18.0 + cos(anim_clock * 14.0) * 10.0)
		var stream_pts: PackedVector2Array = PackedVector2Array([core_origin, mid1, mid2, hand_pt])
		draw_polyline(stream_pts, Color(1.25, 0.38, 0.16, 0.56), 10.0 + ember_absorb_prog * 6.0)
		draw_polyline(stream_pts, Color(1.45, 1.28, 0.62, 0.96), 3.0 + ember_absorb_prog * 2.0)
		draw_circle(hand_pt, 8.0 + ember_absorb_prog * 7.0, Color(1.38, 0.82, 0.28, 0.72))

func _draw_hero_cape(col: Color) -> void:
	if hero_cape_pts.size() < 3:
		return
	var n: int = hero_cape_pts.size()
	var body_col: Color = Color(col.r * 0.45, col.g * 0.38, col.b * 0.44, 0.90)
	var trim_col: Color = Color(col.r * 1.18, col.g * 1.12, col.b * 1.04, 0.82)
	var shadow_col: Color = Color(0.03, 0.02, 0.05, 0.78)
	# 급선회·회피 회전 시에도 폴리곤 교차 오류가 절대 없는 테이퍼드 세그먼트 망토 렌더링!
	for i: int in range(n - 1):
		var t: float = float(i) / float(n - 1)
		var w_seg: float = lerpf(16.0, 4.5, t)
		var p0: Vector2 = hero_cape_pts[i]
		var p1: Vector2 = hero_cape_pts[i + 1]
		draw_line(p0, p1, shadow_col, w_seg + 3.0)
		draw_line(p0, p1, body_col, w_seg)
		draw_circle(p1, w_seg * 0.48, body_col)
		draw_line(p0 + Vector2(0.0, -w_seg * 0.34), p1 + Vector2(0.0, -w_seg * 0.34), trim_col, 1.8)

func _draw_tapered_crescent_slash(center: Vector2, radius: float, start_ang: float, end_ang: float, max_w: float, col: Color, alpha: float) -> void:
	# 양 끝이 바늘처럼 뾰족하게 좁아지는 스타일리쉬 초승달 검기 (10세그먼트 최적화 -> 드로우 부하 40% 절감!)
	var segs: int = 10
	var outer_pts: Array[Vector2] = []
	var inner_pts: Array[Vector2] = []
	var core_outer: Array[Vector2] = []
	var core_inner: Array[Vector2] = []
	for i: int in range(segs + 1):
		var t: float = float(i) / float(segs)
		var a: float = lerpf(start_ang, end_ang, t)
		var taper: float = sin(t * PI)
		var w_o: float = maxf(1.5, max_w * pow(taper, 0.85))
		var dir_a: Vector2 = Vector2(cos(a), sin(a))
		outer_pts.append(center + dir_a * (radius + w_o * 0.55))
		inner_pts.append(center + dir_a * maxf(6.0, radius - w_o * 0.75))
		core_outer.append(center + dir_a * (radius + w_o * 0.25))
		core_inner.append(center + dir_a * maxf(6.0, radius - w_o * 0.22))
	var ink_c: Color = Color(0.02, 0.01, 0.03, alpha * 0.78)
	var blade_c: Color = Color(col.r * 1.25, col.g * 1.18, col.b * 1.10, alpha * 0.86)
	var core_c: Color = Color(1.0, 0.98, 0.90, alpha * 0.96)
	for i: int in range(segs):
		var q_blade: PackedVector2Array = PackedVector2Array([outer_pts[i], outer_pts[i + 1], inner_pts[i + 1], inner_pts[i]])
		var q_core: PackedVector2Array = PackedVector2Array([core_outer[i], core_outer[i + 1], core_inner[i + 1], core_inner[i]])
		draw_colored_polygon(q_blade, ink_c)
		draw_colored_polygon(q_blade, blade_c)
		draw_colored_polygon(q_core, core_c)

func _draw_hero_weapon_overlay(hid: String, origin: Vector2, wcol: Color) -> void:
	# 팔라딘(8프레임 전용 시트) 외 6영웅의 독립 무기 동적 모션 · 공격/차징/가드 반응 연출
	var base_dir: Vector2 = swing_dir if swing_anim > 0.0 else aim_dir
	if base_dir.length() < 0.01:
		base_dir = Vector2(facing_sign, 0.0)
	var base_ang: float = base_dir.angle()
	var swing_prog: float = 1.0 - swing_anim
	var dir_sign: float = -1.0 if (combo_step % 2 == 0) else 1.0
	var idle_bob: float = sin(anim_clock * 4.2) * 2.2
	var glow_boost: float = 1.0 + (0.45 if (omega_holding or phantom_timer > 0.0) else 0.0)

	match hid:
		"berserker":
			# 토린: 양손 용암 쌍도끼 (공격 시 교차 회전 베기 + 가드 시 X자 방어)
			for hand: int in range(2):
				var h_sign: float = 1.0 if hand == 0 else -1.0
				var axe_ang: float = base_ang + h_sign * 0.55
				if is_guarding:
					axe_ang = base_ang + h_sign * 0.22
				elif swing_anim > 0.0:
					axe_ang = base_ang + lerpf(-1.25, 1.25, swing_prog) * dir_sign * h_sign
				elif omega_holding:
					axe_ang = base_ang - h_sign * (0.85 + omega_charge * 0.45)
				var hand_pos: Vector2 = origin + Vector2(facing_sign * (8.0 if hand == 0 else -10.0), 4.0 + idle_bob * h_sign)
				var a_dir: Vector2 = Vector2.from_angle(axe_ang)
				var a_perp: Vector2 = Vector2(-a_dir.y, a_dir.x)
				var tip: Vector2 = hand_pos + a_dir * 26.0
				draw_line(hand_pos - a_dir * 6.0, tip, Color(0.42, 0.24, 0.16, 0.96), 3.2)
				var blade: PackedVector2Array = PackedVector2Array([
					tip - a_dir * 5.0 + a_perp * 1.5,
					tip + a_dir * 4.0 + a_perp * (10.5 * h_sign),
					tip - a_dir * 9.0 + a_perp * (9.0 * h_sign),
					tip - a_dir * 11.0 + a_perp * 1.5
				])
				draw_colored_polygon(blade, Color(0.28, 0.25, 0.30, 0.96))
				draw_line(blade[1], blade[2], Color(1.0, 0.42, 0.16, clampf(0.88 * glow_boost, 0.0, 1.0)), 2.6)
		"cleric":
			# 세라: 황금 태양 철퇴 + 머리 위 성광 링
			var m_ang: float = base_ang - 0.35 * facing_sign
			if is_guarding:
				m_ang = base_ang + 0.10
			elif swing_anim > 0.0:
				m_ang = base_ang + lerpf(-1.30, 1.15, swing_prog) * dir_sign
			elif omega_holding:
				m_ang = base_ang - (1.15 + omega_charge * 0.35) * facing_sign
			var m_hand: Vector2 = origin + Vector2(facing_sign * 10.0, 3.0 + idle_bob)
			var m_dir: Vector2 = Vector2.from_angle(m_ang)
			var m_head: Vector2 = m_hand + m_dir * 27.0
			draw_line(m_hand - m_dir * 5.0, m_head, Color(0.82, 0.68, 0.32, 0.96), 3.4)
			draw_circle(m_head, 8.5, Color(1.0, 0.86, 0.36, 0.32 * glow_boost))
			draw_circle(m_head, 5.4, Color(1.0, 0.92, 0.54, 0.98))
			draw_arc(m_head, 7.2, anim_clock * 3.0, anim_clock * 3.0 + PI * 1.3, 12, Color(1.0, 0.98, 0.80, 0.85), 1.8)
		"elf":
			# 카일: 에메랄드 바람 장궁 + 당겨지는 활시위 & 에너지 화살
			var pull: float = omega_charge if omega_holding else (swing_anim * 0.75)
			var b_dir: Vector2 = base_dir.normalized()
			var b_perp: Vector2 = Vector2(-b_dir.y, b_dir.x)
			var bow_c: Vector2 = origin + b_dir * 14.0 + Vector2(0.0, idle_bob * 0.5)
			var top_tip: Vector2 = bow_c - b_dir * 6.0 + b_perp * 18.0
			var bot_tip: Vector2 = bow_c - b_dir * 6.0 - b_perp * 18.0
			var str_mid: Vector2 = bow_c - b_dir * (8.0 + pull * 10.0)
			draw_arc(bow_c - b_dir * 10.0, 21.0, base_ang - 1.05, base_ang + 1.05, 14, Color(0.32, 0.88, 0.52, 0.95), 3.2)
			draw_polyline(PackedVector2Array([top_tip, str_mid, bot_tip]), Color(0.92, 1.0, 0.88, 0.82), 1.5)
			if pull > 0.08 or swing_anim > 0.0:
				draw_line(str_mid, bow_c + b_dir * 16.0, Color(0.70, 1.0, 0.80, 0.96), 2.4)
				draw_circle(bow_c + b_dir * 16.0, 3.8 + pull * 2.4, Color(0.88, 1.0, 0.92, 0.90))
		"mage":
			# 리아: 지팡이 주변으로 은은히 공전하는 5원소 정령구 2개 (중복 막대선 제거!)
			var orb_p: Vector2 = origin + Vector2(facing_sign * 18.0, -10.0 + idle_bob)
			draw_circle(orb_p, 8.5 * glow_boost, Color(wcol.r, wcol.g, wcol.b, 0.24))
			var orbit_spd: float = 9.0 if (swing_anim > 0.0 or omega_holding) else 4.2
			for oi: int in range(2):
				var o_ang: float = anim_clock * orbit_spd + float(oi) * PI
				var m_pt: Vector2 = orb_p + Vector2(cos(o_ang) * 13.0, sin(o_ang) * 7.5)
				draw_circle(m_pt, 3.0, Color(wcol.r, wcol.g, wcol.b, 0.92))
				draw_circle(m_pt, 1.4, Color(1.0, 1.0, 1.0, 0.95))
		"druid":
			# 노아 변신 형태별 자연 오라
			if GameState.druid_form > 0:
				var d_cols_ov: Array[Color] = [
					Color(0.42, 0.94, 0.62), Color(0.48, 0.98, 0.65), Color(0.96, 0.68, 0.32),
					Color(0.45, 0.92, 1.0), Color(0.24, 0.72, 1.0), Color(0.32, 0.98, 0.58), Color(1.0, 0.78, 0.24)
				]
				var f_col: Color = d_cols_ov[clampi(GameState.druid_form, 0, d_cols_ov.size() - 1)]
				var f_r: float = 34.0 + sin(anim_clock * 6.0) * 3.0
				draw_arc(origin, f_r, base_ang - 0.95, base_ang + 0.95, 16, Color(f_col.r, f_col.g, f_col.b, 0.52), 2.2)
				if swing_anim > 0.0:
					draw_arc(origin + base_dir * 14.0, f_r + 10.0, base_ang - 0.9, base_ang + 0.9, 16, Color(1.0, 1.0, 1.0, swing_anim * 0.85), 3.0)
		"necromancer":
			# 릴리스: 자수정 영혼 낫 + 영혼 불꽃
			var n_ang: float = base_ang - 0.45 * facing_sign
			if is_guarding:
				n_ang = base_ang + 0.12
			elif swing_anim > 0.0:
				n_ang = base_ang + lerpf(-1.45, 1.30, swing_prog) * dir_sign
			elif omega_holding:
				n_ang = base_ang - (1.20 + omega_charge * 0.40) * facing_sign
			var n_hand: Vector2 = origin + Vector2(facing_sign * 10.0, 4.0 + idle_bob)
			var n_dir: Vector2 = Vector2.from_angle(n_ang)
			var n_perp: Vector2 = Vector2(-n_dir.y, n_dir.x) * facing_sign
			var n_tip: Vector2 = n_hand + n_dir * 31.0
			draw_line(n_hand - n_dir * 10.0, n_tip, Color(0.32, 0.22, 0.44, 0.96), 3.0)
			var scythe_pts: PackedVector2Array = PackedVector2Array([
				n_tip,
				n_tip + n_dir * 4.0 + n_perp * 13.0,
				n_tip - n_dir * 10.0 + n_perp * 19.0,
				n_tip - n_dir * 4.0 + n_perp * 7.0
			])
			draw_colored_polygon(scythe_pts, Color(0.68, 0.34, 0.96, 0.95))
			draw_line(scythe_pts[1], scythe_pts[2], Color(0.45, 0.98, 0.90, 0.95), 2.4)
			var wisp_p: Vector2 = n_tip + n_perp * 11.0 + Vector2(cos(anim_clock * 5.0) * 4.0, sin(anim_clock * 6.0) * 4.0)
			draw_circle(wisp_p, 4.0, Color(0.45, 0.96, 0.88, 0.65))

func _draw_golden_veil_turban(head_pos: Vector2, sc: float = 1.0) -> void:
	# 《데몬즈 소울》 황금 옷 노인 오마주 — 겹겹이 감긴 높이 솟은 황금 면사포(두건) & 흩날리는 금빛 천!
	var flutter: float = sin(anim_clock * 5.8 + head_pos.x * 0.02) * 5.0 * sc
	draw_circle(head_pos + Vector2(0.0, -14.0 * sc), 24.0 * sc, Color(1.0, 0.78, 0.22, 0.22))
	# 뒤로 흩날리는 황금 비단 꼬리
	var ribbon: PackedVector2Array = PackedVector2Array([
		head_pos + Vector2(-8.0 * sc, -4.0 * sc),
		head_pos + Vector2(-22.0 * sc + flutter, 10.0 * sc),
		head_pos + Vector2(-14.0 * sc + flutter * 1.2, 22.0 * sc),
		head_pos + Vector2(-2.0 * sc, 6.0 * sc)
	])
	draw_colored_polygon(ribbon, Color(0.86, 0.64, 0.14, 0.88))
	# 3단 나선형으로 높이 감긴 황금 두건 실루엣
	var turban: PackedVector2Array = PackedVector2Array([
		head_pos + Vector2(-13.0 * sc, 2.0 * sc),
		head_pos + Vector2(13.0 * sc, 2.0 * sc),
		head_pos + Vector2(16.0 * sc, -13.0 * sc),
		head_pos + Vector2(11.0 * sc, -28.0 * sc),
		head_pos + Vector2(0.0, -36.0 * sc),
		head_pos + Vector2(-11.0 * sc, -28.0 * sc),
		head_pos + Vector2(-16.0 * sc, -13.0 * sc)
	])
	draw_colored_polygon(turban, Color(0.95, 0.76, 0.22, 0.98))
	draw_polyline(PackedVector2Array([turban[0], turban[1], turban[2], turban[3], turban[4], turban[5], turban[6], turban[0]]), Color(1.0, 0.94, 0.56, 0.96), 1.8)
	# 두건 감김 주름선 3줄
	draw_line(head_pos + Vector2(-14.0 * sc, -8.0 * sc), head_pos + Vector2(14.0 * sc, -12.0 * sc), Color(0.58, 0.36, 0.06, 0.85), 2.2)
	draw_line(head_pos + Vector2(-13.0 * sc, -18.0 * sc), head_pos + Vector2(12.0 * sc, -22.0 * sc), Color(0.58, 0.36, 0.06, 0.85), 2.0)
	draw_line(head_pos + Vector2(-8.0 * sc, -27.0 * sc), head_pos + Vector2(8.0 * sc, -30.0 * sc), Color(1.0, 0.96, 0.72, 0.85), 1.6)

func _draw_enemy(en: Dictionary, font: Font) -> void:
	var pos: Vector2 = en["pos"] as Vector2
	var sz: float = float(en["draw"])
	var flash: float = float(en["flash"])
	var kind: String = str(en["kind"])
	# 지하 굴착 심연충 잠복 중: 8자 황금-적색 분출 경고진만 표시!
	var b_rem_d: float = float(en.get("burrow_t", 0.0))
	if b_rem_d > 0.0:
		var bt_pos: Vector2 = en.get("burrow_target", pos) as Vector2
		var b_prog: float = clampf(1.0 - b_rem_d / 1.15, 0.0, 1.0)
		draw_set_transform(bt_pos, 0.0, Vector2(1.0, 0.58))
		draw_circle(Vector2.ZERO, 78.0 * b_prog, Color(1.0, 0.34, 0.14, 0.22))
		draw_arc(Vector2(-24.0, 0.0), 42.0, 0.0, TAU, 24, Color(1.0, 0.72, 0.22, 0.86), 2.4)
		draw_arc(Vector2(24.0, 0.0), 42.0, 0.0, TAU, 24, Color(1.0, 0.34, 0.18, 0.86), 2.4)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var is_boss_e: bool = bool(en["is_boss"])
	var bidx_e: int = int(en.get("boss_idx", 0))
	var f_sign: float = float(en.get("vis_facing", float(en.get("facing", -1.0))))
	var wp: float = float(en.get("walk_p", anim_clock * 6.0))
	var is_flying_dragon: bool = is_boss_e and (bidx_e == 3 or bidx_e == 4)
	var is_floating_mob: bool = (kind == "mage" or kind == "book_monster" or kind == "rift_weaver")
	var evel_d: Vector2 = en.get("vel", Vector2.ZERO) as Vector2
	var windup_t: float = float(en.get("windup", 0.0))
	var windup_max: float = maxf(0.05, float(en.get("windup_max", 0.35)))
	var windup_prog: float = clampf(1.0 - windup_t / windup_max, 0.0, 1.0) if windup_t > 0.0 else 0.0
	var esquash: Vector2 = en.get("squash", Vector2.ONE) as Vector2

	var lift: float = 0.0
	if is_flying_dragon:
		var vy_fl: float = clampf(-evel_d.y / 200.0, -1.0, 1.0) * 6.0
		lift = 14.0 + vy_fl + sin(anim_clock * 4.6 + pos.x * 0.01) * 7.0
	elif is_floating_mob:
		var vy_fm: float = clampf(-evel_d.y / 180.0, -1.0, 1.0) * 3.5
		lift = 6.5 + vy_fm + sin(anim_clock * 3.8 + pos.y * 0.03) * 3.6
	elif evel_d.length() > 12.0:
		lift = (1.0 - cos(wp * 2.0)) * 0.5 * (2.8 if not is_boss_e else 2.2)
	lift += float(en.get("z", 0.0))

	var tilt: float = float(en.get("lean", 0.0))
	if not is_boss_e and float(en.get("knockdown_t", 0.0)) > 0.0:
		tilt = -0.62 * (1.0 if f_sign >= 0.0 else -1.0)
	elif windup_t > 0.0:
		# 공격 선딜 시 뒤로 몸을 젖히는 자연스러운 준비 자세
		tilt = -0.15 * (1.0 if f_sign >= 0.0 else -1.0) * windup_prog
	elif is_flying_dragon:
		tilt = clampf(evel_d.x / 200.0, -1.0, 1.0) * 0.13
	elif not is_floating_mob and evel_d.length() > 12.0:
		tilt += sin(wp) * (0.030 if not is_boss_e else 0.018)

	var biome_c: Color = en.get("biome_tint", Color.WHITE) as Color if not is_boss_e else Color.WHITE
	var tint: Color = Color(2.8, 2.8, 2.8, 1.0) if flash > 0.2 else (Color(1.35 * biome_c.r, 0.88 * biome_c.g, 0.82 * biome_c.b, 1.0) if windup_t > 0.0 else biome_c)
	var sh_sc: float = clampf(1.0 - lift * 0.015, 0.65, 1.0)
	_draw_ellipse_shadow(pos + Vector2(0.0, sz * 0.32), float(en["r"]) * 1.12 * sh_sc, float(en["r"]) * 0.52 * sh_sc, 0.48)
	# 균열 염동 사제: 2.5D 오프셋 그림자가 있는 공중 부유 흑요석 파편 3기 + 점선 영혼 결속 사슬!
	if kind == "rift_weaver":
		for sh_i: int in range(3):
			var sha: float = anim_clock * 2.8 + float(sh_i) * (TAU / 3.0)
			var sh_gx: float = pos.x + cos(sha) * 34.0
			var sh_gy: float = pos.y + sin(sha) * 14.0 + 18.0
			draw_circle(Vector2(sh_gx, sh_gy), 4.2, Color(0.0, 0.0, 0.0, 0.42))
			var sh_air: Vector2 = Vector2(sh_gx, sh_gy - 34.0 - sin(anim_clock * 4.5 + float(sh_i)) * 5.0)
			var rk_poly: PackedVector2Array = PackedVector2Array([sh_air + Vector2(0.0, -6.0), sh_air + Vector2(5.0, 0.0), sh_air + Vector2(0.0, 5.0), sh_air + Vector2(-5.0, 0.0)])
			draw_colored_polygon(rk_poly, Color(0.32, 0.24, 0.42, 0.96))
			draw_polyline(PackedVector2Array([rk_poly[0], rk_poly[1], rk_poly[2], rk_poly[3], rk_poly[0]]), Color(0.84, 0.40, 1.0, 0.92), 1.2)
		if float(en.get("tether_t", 0.0)) > 0.0:
			en["tether_t"] = maxf(0.0, float(en.get("tether_t", 0.0)) - 0.016)
			for dt_i: int in range(1, 10):
				var lerp_pt: Vector2 = pos.lerp(player_pos, float(dt_i) / 10.0)
				draw_circle(lerp_pt, 2.4, Color(0.86, 0.48, 1.0, 0.85))

	# 돌진 마수 선딜 시 바닥 붉은 돌진 궤도 예고선
	if windup_t > 0.0 and str(en.get("windup_type", "")) == "charge":
		var cdir: Vector2 = en.get("windup_dir", Vector2.LEFT) as Vector2
		var cend: Vector2 = pos + cdir * 165.0
		var cperp: Vector2 = Vector2(-cdir.y, cdir.x)
		draw_line(pos, cend, Color(1.0, 0.22, 0.16, 0.38 + windup_prog * 0.42), 24.0)
		draw_line(pos, cend, Color(1.0, 0.80, 0.35, 0.85), 3.0)
		draw_colored_polygon(PackedVector2Array([cend + cdir * 14.0, cend - cdir * 4.0 + cperp * 11.0, cend - cdir * 4.0 - cperp * 11.0]), Color(1.0, 0.32, 0.22, 0.92))

	var affix_e: String = str(en.get("affix", ""))
	if affix_e != "" and not is_boss_e:
		var acol: Color = en.get("affix_col", Color(1.0, 0.80, 0.25)) as Color
		var ap_e: float = 0.85 + sin(anim_clock * 7.0) * 0.15
		draw_set_transform(pos + Vector2(0.0, sz * 0.24), 0.0, Vector2(1.0, 0.56))
		draw_circle(Vector2.ZERO, float(en["r"]) * 1.38 * ap_e, Color(acol.r, acol.g, acol.b, 0.18))
		draw_arc(Vector2.ZERO, float(en["r"]) * 1.34 * ap_e, anim_clock * 2.5, anim_clock * 2.5 + PI * 1.5, 22, Color(acol.r, acol.g, acol.b, 0.88), 2.4)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 보스/드래곤 2페이즈 광폭화 오라
	var is_boss_p2: bool = is_boss_e and int(en.get("phase", 1)) >= 2
	if is_boss_p2:
		var p2_pulse: float = 0.82 + sin(anim_clock * 9.5) * 0.18
		var p2_r: float = float(en["r"]) * 1.48 * p2_pulse
		draw_set_transform(pos + Vector2(0.0, sz * 0.22), 0.0, Vector2(1.0, 0.56))
		draw_circle(Vector2.ZERO, p2_r, Color(1.0, 0.24, 0.14, 0.22))
		draw_arc(Vector2.ZERO, p2_r, 0.0, TAU, 36, Color(1.0, 0.42, 0.18, 0.86), 3.2)
		draw_arc(Vector2.ZERO, p2_r * 0.78, anim_clock * 3.8, anim_clock * 3.8 + PI * 1.4, 24, Color(1.0, 0.84, 0.32, 0.78), 2.2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 어둠 술사 부유 공전 영혼불 2개 + 바닥 마법진 (생동감 있는 원거리 몬스터 연출!)
	if kind == "mage":
		draw_set_transform(pos + Vector2(0.0, sz * 0.28), 0.0, Vector2(1.0, 0.54))
		draw_arc(Vector2.ZERO, 20.0, anim_clock * 2.2, anim_clock * 2.2 + PI * 1.4, 20, Color(0.74, 0.36, 1.0, 0.52), 1.6)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for mw_i: int in range(2):
			var ma_i: float = anim_clock * 4.4 + float(mw_i) * PI
			var mp_i: Vector2 = pos + Vector2(cos(ma_i) * 20.0, -lift - 6.0 + sin(ma_i) * 7.0)
			draw_circle(mp_i, 5.2, Color(0.76, 0.34, 1.0, 0.36))
			draw_circle(mp_i, 2.6, Color(0.96, 0.86, 1.0, 0.95))
	elif kind == "charger" and windup_t > 0.0:
		# 돌진 마수 웅크림 탄성 압축!
		esquash = Vector2(esquash.x * 1.18, esquash.y * 0.82)

	# 공격 선딜 시 적 눈빛/무기 진홍 섬광 글린트 (카잔·세키로식 직관적 위험 신호!)
	if windup_t > 0.0:
		var gl_p: Vector2 = pos + Vector2(f_sign * (sz * 0.14), -lift - sz * 0.24)
		var gl_s: float = 8.0 + windup_prog * 14.0
		draw_line(gl_p + Vector2(-gl_s, 0.0), gl_p + Vector2(gl_s, 0.0), Color(1.0, 0.26, 0.20, 0.95), 2.4)
		draw_line(gl_p + Vector2(0.0, -gl_s * 0.65), gl_p + Vector2(0.0, gl_s * 0.65), Color(1.0, 0.92, 0.62, 0.95), 1.8)

	var atk_anim_t: float = float(en.get("atk_anim", 0.0))
	var exh_t: float = float(en.get("exhausted", 0.0))
	var burst_t_e: float = float(en.get("burst_t", 0.0))
	var breath_e: float = sin(anim_clock * (2.6 if is_boss_e else 3.4) + pos.x * 0.02)
	if exh_t > 0.0:
		# 탈진 상태: 거친 숨 몰아쉬며 웅크림 + 황금 떨림!
		esquash = Vector2(esquash.x * (1.06 + sin(anim_clock * 10.0) * 0.04), esquash.y * (0.90 - sin(anim_clock * 10.0) * 0.04))
		tilt = sin(anim_clock * 18.0) * 0.05
	elif atk_anim_t > 0.0:
		# 공격 직후 전방 팔로우스루 강타 기울기!
		var f_dir_a: float = 1.0 if f_sign >= 0.0 else -1.0
		tilt = lerpf(0.06, 0.24, clampf(atk_anim_t / 0.42, 0.0, 1.0)) * f_dir_a
	elif windup_t <= 0.0 and evel_d.length() <= 14.0:
		# 대기 시 자연스러운 유기적 호흡 신축
		esquash = Vector2(esquash.x * (1.0 - breath_e * 0.024), esquash.y * (1.0 + breath_e * 0.032))

	# 보스 공격 선딜 시 32비트 픽셀아트 마법진 + 직관적인 바닥 위험 범위 예고
	if is_boss_e and (windup_t > 0.0 or burst_t_e > 0.0):
		var tele_p: float = windup_prog if windup_t > 0.0 else clampf(1.0 - burst_t_e / 0.74, 0.0, 1.0)
		var tele_r: float = float(en["r"]) * (1.42 + tele_p * 0.52)
		if vfx_magic_frames.size() >= 2:
			var seal_w: float = tele_r * 2.55
			var seal_h: float = tele_r * 1.38
			draw_texture_rect(vfx_magic_frames[1], Rect2(pos.x - seal_w * 0.5, pos.y + sz * 0.24 - seal_h * 0.5, seal_w, seal_h), false, Color(1.0, 0.92, 0.84, 0.55 + tele_p * 0.42))
		else:
			draw_set_transform(pos + Vector2(0.0, sz * 0.26), 0.0, Vector2(1.0, 0.54))
			draw_circle(Vector2.ZERO, tele_r, Color(1.0, 0.20, 0.16, 0.14 + tele_p * 0.16))
			draw_arc(Vector2.ZERO, tele_r, 0.0, TAU, 36, Color(1.0, 0.34, 0.20, 0.58 + tele_p * 0.38), 2.8)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var tex: Texture2D = null
	if kind == "veil_boss":
		var v_hid: String = str(en.get("hero_id", "paladin"))
		if hero_anim_frames.has(v_hid):
			var vf_arr: Array = hero_anim_frames[v_hid] as Array
			if vf_arr.size() >= 8:
				if windup_t > 0.0:
					tex = vf_arr[5] as Texture2D
				elif atk_anim_t > 0.0:
					tex = vf_arr[6] as Texture2D
				elif evel_d.length() > 16.0:
					tex = vf_arr[int(floor(wp * 0.72)) % 4] as Texture2D
				else:
					tex = vf_arr[4] as Texture2D
		elif hero_textures.has(v_hid):
			tex = hero_textures[v_hid] as Texture2D
	elif is_boss_e:
		# 5대 군주 전용 공격 예비동작(Telegraph) 원화 우선 적용 — 바닥 장판이 아닌 보스 본체 모션으로 공격을 읽을 수 있음!
		if (windup_t > 0.0 or burst_t_e > 0.0) and exh_t <= 0.0 and boss_telegraph_textures.has(bidx_e):
			tex = boss_telegraph_textures[bidx_e] as Texture2D
			esquash = Vector2(esquash.x * (1.06 + windup_prog * 0.10), esquash.y * (1.04 + windup_prog * 0.08))
		elif boss_anim_frames.has(bidx_e):
			var bf_arr: Array = boss_anim_frames[bidx_e] as Array
			if bf_arr.size() >= 8:
				# 8프레임 풀 보스 애니메이션 (ST1 그롬 / ST5 적룡왕 이그니스!)
				if exh_t > 0.0:
					tex = bf_arr[7] as Texture2D
				elif windup_t > 0.0 or burst_t_e > 0.0:
					tex = bf_arr[5] as Texture2D
				elif atk_anim_t > 0.0:
					tex = bf_arr[6] as Texture2D
				elif is_flying_dragon or evel_d.length() > 12.0:
					var bfi: int = int(floor((anim_clock * 5.2 if is_flying_dragon else wp * 0.68))) % 4
					tex = bf_arr[bfi] as Texture2D
				else:
					tex = bf_arr[4] as Texture2D
			elif bf_arr.size() >= 4:
				# 4프레임 중보스 풀 모션 (ST2 리치 로드 / ST3 다크로드 / ST4 서리 와이번 — 4박자 자연 사이클!)
				if atk_anim_t > 0.0 or (windup_t > 0.0 and windup_prog > 0.52) or burst_t_e > 0.0:
					tex = bf_arr[3] as Texture2D
				elif is_flying_dragon or bidx_e == 1:
					var bw_seq: Array[int] = [0, 1, 2, 1]
					tex = bf_arr[bw_seq[int(floor(anim_clock * 5.2)) % 4]] as Texture2D
				elif evel_d.length() > 12.0:
					var bg_seq: Array[int] = [1, 0, 2, 0]
					tex = bf_arr[bg_seq[int(floor(wp * 0.92)) % 4]] as Texture2D
				else:
					tex = bf_arr[0] as Texture2D
			elif bf_arr.size() >= 2:
				tex = (bf_arr[1] as Texture2D) if (atk_anim_t > 0.0 or windup_t > 0.0 or burst_t_e > 0.0) else (bf_arr[0] as Texture2D)
		elif bidx_e >= 0 and bidx_e < boss_textures.size():
			tex = boss_textures[bidx_e]
	elif kind == "goblin" and boss_textures.size() > 5:
		tex = boss_textures[5]
	elif kind == "mimic" and chest_textures.size() > 1:
		tex = chest_textures[1]
	elif kind == "book_monster" and chest_textures.size() > 3:
		tex = chest_textures[3]
	elif mob_anim_frames.has(kind):
		var mf_arr: Array = mob_anim_frames[kind] as Array
		if mf_arr.size() >= 4:
			if atk_anim_t > 0.0 or (windup_t > 0.0 and windup_prog > 0.55):
				tex = mf_arr[3] as Texture2D
			elif is_floating_mob or kind == "abyss_darkrai" or kind == "void_giratina":
				var mf_wseq: Array[int] = [0, 1, 2, 1]
				tex = mf_arr[mf_wseq[int(floor(anim_clock * 5.0)) % 4]] as Texture2D
			elif evel_d.length() > 12.0:
				var mf_gseq: Array[int] = [1, 0, 2, 0]
				tex = mf_arr[mf_gseq[int(floor(wp * 0.95)) % 4]] as Texture2D
			else:
				tex = mf_arr[0] as Texture2D
		elif mf_arr.size() >= 2:
			tex = (mf_arr[1] as Texture2D) if (atk_anim_t > 0.0 or (windup_t > 0.0 and windup_prog > 0.55)) else (mf_arr[0] as Texture2D)
	elif kind == "corrupt_hero" and mob_anim_frames.has("abyss_stalker"):
		var ch_arr: Array = mob_anim_frames["abyss_stalker"] as Array
		var ch_gseq: Array[int] = [1, 0, 2, 0]
		tex = ch_arr[ch_arr.size() - 1 if atk_anim_t > 0.0 else (ch_gseq[int(floor(wp * 0.95)) % 4] if (ch_arr.size() >= 4 and evel_d.length() > 12.0) else 0)] as Texture2D
	elif kind == "baby_drake" and druid_form_textures.has(3):
		tex = druid_form_textures[3] as Texture2D
	elif npc_textures.has(kind):
		tex = npc_textures[kind] as Texture2D

	var is_kneeling_v: bool = (kind == "veil_boss" and bool(en.get("wait_kneel", false)))
	var kneel_off: float = 9.0 if is_kneeling_v else 0.0

	var draw_pos: Vector2 = pos + Vector2(0.0, -lift + kneel_off)
	var v_tint: Color = tint
	if kind == "veil_boss" and flash <= 0.2:
		v_tint = Color(1.16, 0.88, 0.82, 1.0) if is_boss_e else Color(0.84, 0.96, 1.18, 0.96)
	# 발밑 기준 피벗 + 2.5D 벨트스크롤 Y 원근감 스케일 (몬스터·보스 모두 지면 밀착 보행!)
	var e_depth: float = _get_belt_depth_scale(pos.y) * (1.0 + clampf(evel_d.y / 220.0, -1.0, 1.0) * 0.024)
	draw_set_transform(Vector2(draw_pos.x, draw_pos.y + sz * 0.5), tilt, Vector2(f_sign * esquash.x * e_depth, esquash.y * e_depth * (0.86 if is_kneeling_v else 1.0)))
	if tex != null:
		draw_texture_rect(tex, Rect2(-sz * 0.5, -sz, sz, sz), false, v_tint)
	else:
		draw_circle(Vector2(0.0, -sz * 0.5), float(en["r"]), Color(0.85, 0.25, 0.25) if flash <= 0.2 else Color.WHITE)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if kind == "veil_boss":
		if is_boss_e:
			_draw_golden_veil_turban(draw_pos + Vector2(0.0, -sz * 0.34), 1.0)
			if is_kneeling_v:
				draw_string_outline(font, draw_pos + Vector2(-115.0, -sz * 0.82), "...중앙에서 미동도 없이 기다리고 있다...", HORIZONTAL_ALIGNMENT_CENTER, 230.0, 12, 3, Color(0.02, 0.01, 0.02, 0.94))
				draw_string(font, draw_pos + Vector2(-115.0, -sz * 0.82), "...중앙에서 미동도 없이 기다리고 있다...", HORIZONTAL_ALIGNMENT_CENTER, 230.0, 12, Color(1.0, 0.84, 0.34))
		else:
			# 안개 문으로 침입한 도전자 닉네임 + 등급 + 체력바
			var ch_tag: String = "[%s] · %s" % [str(en.get("callsign", "도전자")), str(en.get("tier_label", "원정대"))]
			var ch_col: Color = en.get("tier_col", Color(0.62, 0.94, 1.0)) as Color
			draw_string_outline(font, draw_pos + Vector2(-95.0, -sz * 0.62), ch_tag, HORIZONTAL_ALIGNMENT_CENTER, 190.0, 12, 3, Color(0.02, 0.01, 0.02, 0.95))
			draw_string(font, draw_pos + Vector2(-95.0, -sz * 0.62), ch_tag, HORIZONTAL_ALIGNMENT_CENTER, 190.0, 12, ch_col)
			var ch_hp_r: float = clampf(float(en["hp"]) / maxf(1.0, float(en["max_hp"])), 0.0, 1.0)
			var ch_bar: Rect2 = Rect2(draw_pos.x - 36.0, draw_pos.y - sz * 0.52, 72.0, 6.0)
			draw_rect(ch_bar, Color(0.05, 0.04, 0.08, 0.88))
			draw_rect(Rect2(ch_bar.position + Vector2(1.0, 1.0), Vector2(70.0 * ch_hp_r, 4.0)), Color(0.38, 0.86, 1.0, 0.95))
		if float(en.get("veil_parry_t", 0.0)) > 0.0:
			draw_string_outline(font, draw_pos + Vector2(-84.0, -sz * 0.92), "패링 대기 (Ω강공격 파훼)", HORIZONTAL_ALIGNMENT_CENTER, 168.0, 11, 3, Color(0.02, 0.01, 0.02, 0.94))
			draw_string(font, draw_pos + Vector2(-84.0, -sz * 0.92), "패링 대기 (Ω강공격 파훼)", HORIZONTAL_ALIGNMENT_CENTER, 168.0, 11, Color(1.0, 0.94, 0.44))

	# 공격 직전 패링/회피 타이밍 경고 스파크 (!)
	if windup_t > 0.0:
		var wp_pos: Vector2 = pos + Vector2(0.0, -sz * 0.58 - lift)
		draw_circle(wp_pos, 10.0 + windup_prog * 5.0, Color(1.0, 0.32, 0.18, 0.45))
		draw_string(font, wp_pos + Vector2(-10.0, 6.0), "!", HORIZONTAL_ALIGNMENT_CENTER, 20.0, 18, Color(1.0, 0.94, 0.35))

	# 카잔식 보스 버스트 어택 붉은 룬 예고 링
	var bt_e: float = float(en.get("burst_t", 0.0))
	if bt_e > 0.0:
		var bp_e: float = clampf(1.0 - bt_e / 0.78, 0.0, 1.0)
		draw_set_transform(pos, 0.0, Vector2(1.0, 0.68))
		draw_circle(Vector2.ZERO, 225.0 * bp_e, Color(1.0, 0.14, 0.20, 0.20))
		draw_arc(Vector2.ZERO, 225.0, 0.0, TAU, 44, Color(1.0, 0.20, 0.24, 0.94), 3.4)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var b_mark: Vector2 = pos + Vector2(0.0, -sz * 0.62 - lift)
		draw_circle(b_mark, 18.0 + sin(anim_clock * 26.0) * 3.0, Color(1.0, 0.14, 0.18, 0.55))
		draw_string(font, b_mark + Vector2(-72.0, 6.0), "버스트! [C] 패링", HORIZONTAL_ALIGNMENT_CENTER, 144.0, 14, Color(1.0, 0.92, 0.42))

	# 4번 「최후의 봉인 처형」 대기 룬 (군주가 무릎을 꿇은 채 [E/F] 피니셔 대기!)
	if bool(en["is_boss"]) and float(en.get("finisher_ready", 0.0)) > 0.0:
		var fin_p: float = 1.0 + sin(anim_clock * 14.0) * 0.12
		var fc_e: Vector2 = pos + Vector2(0.0, -10.0)
		draw_circle(fc_e, 52.0 * fin_p, Color(1.0, 0.16, 0.18, 0.24))
		draw_arc(fc_e, 48.0 * fin_p, anim_clock * 2.4, anim_clock * 2.4 + PI * 1.7, 32, Color(1.38, 0.28, 0.24, 0.96), 3.6)
		draw_arc(fc_e, 34.0, -anim_clock * 3.2, -anim_clock * 3.2 + PI * 1.5, 24, Color(1.40, 1.15, 0.42, 0.92), 2.4)
		var f_dia: PackedVector2Array = PackedVector2Array([
			fc_e + Vector2(0.0, -24.0 * fin_p), fc_e + Vector2(24.0 * fin_p, 0.0),
			fc_e + Vector2(0.0, 24.0 * fin_p), fc_e + Vector2(-24.0 * fin_p, 0.0)
		])
		draw_colored_polygon(f_dia, Color(1.0, 0.22, 0.18, 0.92))
		draw_polyline(PackedVector2Array([f_dia[0], f_dia[1], f_dia[2], f_dia[3], f_dia[0]]), Color(1.45, 1.35, 0.65, 0.98), 2.6)
		draw_string_outline(font, fc_e + Vector2(-108.0, -44.0), "[E / F] 최후의 봉인 처형!", HORIZONTAL_ALIGNMENT_CENTER, 216.0, 15, 4, Color(0.02, 0.01, 0.02, 0.95))
		draw_string(font, fc_e + Vector2(-108.0, -44.0), "[E / F] 최후의 봉인 처형!", HORIZONTAL_ALIGNMENT_CENTER, 216.0, 15, Color(1.0, 0.92, 0.42))

	# 카잔식 탈진(EXHAUSTED) 약점 처형 다이아몬드 ([F] 브루탈 어택!)
	if float(en.get("exhausted", 0.0)) > 0.0:
		var ex_p: float = 1.0 + sin(anim_clock * 16.0) * 0.16
		var dr_e: float = 18.0 * ex_p
		var ec: Vector2 = pos + Vector2(0.0, -6.0)
		var d_ex: PackedVector2Array = PackedVector2Array([
			ec + Vector2(0.0, -dr_e), ec + Vector2(dr_e, 0.0), ec + Vector2(0.0, dr_e), ec + Vector2(-dr_e, 0.0)
		])
		draw_circle(ec, dr_e * 1.35, Color(1.0, 0.16, 0.20, 0.30))
		draw_colored_polygon(d_ex, Color(1.0, 0.24, 0.22, 0.92))
		draw_polyline(PackedVector2Array([d_ex[0], d_ex[1], d_ex[2], d_ex[3], d_ex[0]]), Color(1.0, 0.95, 0.55, 0.98), 2.4)
		draw_string(font, ec + Vector2(-68.0, -dr_e - 12.0), "[F] 브루탈 어택!", HORIZONTAL_ALIGNMENT_CENTER, 136.0, 13, Color(1.0, 0.94, 0.45))

	if bool(en["is_boss"]) and int(en.get("phase", 1)) >= 2 and float(en.get("groggy", 0.0)) <= 0.0:
		draw_string(font, pos + Vector2(-58.0, -sz * 0.56), "2페이즈 광폭화", HORIZONTAL_ALIGNMENT_CENTER, 116.0, 12, Color(1.0, 0.45, 0.24))

	if float(en.get("groggy", 0.0)) > 0.0:
		var ga: float = anim_clock * 6.5
		for gi: int in range(3):
			var gp: Vector2 = pos + Vector2(cos(ga + float(gi) * (TAU / 3.0)) * 28.0, -sz * 0.52 + sin(ga + float(gi) * (TAU / 3.0)) * 8.0)
			draw_circle(gp, 4.5, Color(1.0, 0.92, 0.35, 0.96))
		draw_string(font, pos + Vector2(-48.0, -sz * 0.60), "GROGGY (1.5x)", HORIZONTAL_ALIGNMENT_CENTER, 96.0, 12, Color(1.0, 0.92, 0.35))
	var r_marks: int = int(en.get("radiant_marks", 0))
	if r_marks > 0:
		for rmi: int in range(r_marks):
			var rmx: float = pos.x + (float(rmi) - float(r_marks - 1) * 0.5) * 14.0
			var rmy: float = pos.y - sz * 0.54 - lift
			draw_circle(Vector2(rmx, rmy), 5.2, Color(0.38, 1.0, 0.68, 0.45))
			draw_circle(Vector2(rmx, rmy), 2.8, Color(0.92, 1.0, 0.72, 0.98))

	if bool(en["is_boss"]) and kind != "veil_boss" and boss_speech_timer > 0.0 and area_banner_timer <= 0.6 and toast_timer <= 0.0:
		var bline: String = str(BOSS_SIZES[current_stage_idx]["line"])
		var ba: float = clampf(boss_speech_timer / 0.6, 0.0, 1.0)
		var b_lines: Array[String] = _wrap_ko_lines(bline, 26)
		var max_lw: float = 180.0
		for bl_s: String in b_lines:
			max_lw = maxf(max_lw, font.get_string_size(bl_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x)
		var bw_b: float = clampf(max_lw + 28.0, 200.0, 440.0)
		var bh_b: float = 14.0 + float(b_lines.size()) * 18.0
		var bx_b: float = clampf(pos.x - bw_b * 0.5, 24.0, ROOM_W - bw_b - 24.0)
		var by_b: float = maxf(88.0, pos.y - sz * 0.56 - bh_b - 12.0)
		var b_rect: Rect2 = Rect2(bx_b, by_b, bw_b, bh_b)
		draw_rect(b_rect, Color(0.06, 0.035, 0.055, 0.94 * ba))
		draw_rect(b_rect, Color(0.95, 0.36, 0.24, 0.95 * ba), false, 1.8)
		for bli: int in range(b_lines.size()):
			draw_string(font, Vector2(bx_b + 10.0, by_b + 20.0 + float(bli) * 18.0), b_lines[bli], HORIZONTAL_ALIGNMENT_CENTER, bw_b - 20.0, 12, Color(1.0, 0.92, 0.76, ba))

	if not bool(en["is_boss"]):
		var bw: float = maxf(38.0, float(en["r"]) * 1.8)
		var hp_r: float = clampf(float(en["hp"]) / maxf(1.0, float(en["max_hp"])), 0.0, 1.0)
		draw_rect(Rect2(pos.x - bw * 0.5, pos.y - sz * 0.52, bw, 5.0), Color(0.1, 0.1, 0.1, 0.85))
		draw_rect(Rect2(pos.x - bw * 0.5, pos.y - sz * 0.52, bw * hp_r, 5.0), Color(0.92, 0.22, 0.24))
		var mp_mob: float = float(en.get("max_posture", 0.0))
		if mp_mob > 0.0:
			var pr_mob: float = clampf(float(en.get("posture", 0.0)) / mp_mob, 0.0, 1.0)
			draw_rect(Rect2(pos.x - bw * 0.5, pos.y - sz * 0.52 + 6.0, bw, 3.0), Color(0.1, 0.1, 0.12, 0.85))
			draw_rect(Rect2(pos.x - bw * 0.5, pos.y - sz * 0.52 + 6.0, bw * pr_mob, 3.0), Color(0.96, 0.94, 0.86))
		var name_col_e: Color = Color(0.95, 0.9, 0.85)
		var is_special_mob: bool = (str(en.get("affix", "")) != "" or kind == "goblin" or kind == "mimic" or kind == "book_monster")
		if str(en.get("affix", "")) != "":
			name_col_e = en.get("affix_col", Color(1.0, 0.86, 0.35)) as Color
			# 엘리트 챔피언 황금 왕관 심볼
			var cr_y: float = pos.y - sz * 0.58 - 18.0
			var crown: PackedVector2Array = PackedVector2Array([
				Vector2(pos.x - 9.0, cr_y + 6.0), Vector2(pos.x - 10.0, cr_y - 3.0),
				Vector2(pos.x - 4.0, cr_y + 1.0), Vector2(pos.x, cr_y - 6.0),
				Vector2(pos.x + 4.0, cr_y + 1.0), Vector2(pos.x + 10.0, cr_y - 3.0),
				Vector2(pos.x + 9.0, cr_y + 6.0)
			])
			draw_colored_polygon(crown, Color(1.0, 0.84, 0.24, 0.96))
		if is_special_mob:
			draw_string(font, Vector2(pos.x - 64.0, pos.y - sz * 0.56), str(en["name"]), HORIZONTAL_ALIGNMENT_CENTER, 128.0, 11, name_col_e)

func _draw_fx_and_texts(font: Font) -> void:
	# 적 처치 시 블라스퍼머스 II / 엘든링식 32비트 픽셀 잿빛 영혼 분해 + 상승 불티 (검은 타원·원형 링 제거!)
	for db: Dictionary in death_bursts:
		var dt_r: float = clampf(float(db["life"]) / maxf(0.05, float(db["max_life"])), 0.0, 1.0)
		var dp_b: Vector2 = db["pos"] as Vector2
		var dsz_b: float = float(db["sz"])
		var dcol_b: Color = db["col"] as Color
		var prog_d: float = 1.0 - dt_r
		if not vfx_hit_frames.is_empty():
			var d_kind: int = 1 if (dcol_b.r > 0.72 and dcol_b.b < 0.45) else 3
			RoomRendererMod.draw_pixel_burst_vfx(self, vfx_hit_frames, dp_b + Vector2(0.0, -prog_d * 14.0), dsz_b * (0.95 + prog_d * 0.55), prog_d * 0.45, d_kind, dcol_b, dt_r * 0.86)
		# 상승하며 흩어지는 잿빛·불씨 미립자 7개
		for ei_d: int in range(7):
			var ang_e: float = float(ei_d) * 0.92 + dp_b.x * 0.03
			var rad_e: float = (8.0 + float(ei_d % 3) * 8.0) * (0.4 + prog_d * 1.15)
			var ep_d: Vector2 = dp_b + Vector2(cos(ang_e) * rad_e, sin(ang_e) * rad_e * 0.45 - prog_d * (24.0 + float(ei_d % 4) * 10.0))
			var esz_d: float = (3.4 - float(ei_d % 3) * 0.7) * dt_r
			draw_rect(Rect2(ep_d - Vector2(esz_d * 0.5, esz_d * 0.5), Vector2(esz_d, esz_d)), Color(dcol_b.r * 1.25, dcol_b.g * 1.15, dcol_b.b * 1.15, dt_r * 0.90))
	for f: Dictionary in fx_list:
		var t: float = 1.0 - float(f["life"]) / float(f["max_life"])
		var r: float = lerpf(float(f["r"]), float(f["max_r"]), t)
		var c: Color = f["col"] as Color
		var fp: Vector2 = f["pos"] as Vector2
		if not vfx_hit_frames.is_empty():
			# 색상 기반 원소 픽셀아트 폭발 자동 매칭 (0:강철, 1:화염, 2:빙결, 3:번개/어둠)
			var h_kind: int = 1 if (c.r > 0.75 and c.b < 0.45) else (2 if (c.b > 0.78 and c.g > 0.65) else (3 if (c.b > 0.70 and c.r > 0.45) else 0))
			RoomRendererMod.draw_pixel_burst_vfx(self, vfx_hit_frames, fp, r * 2.35, t * 0.65, h_kind, c, (1.0 - t) * 0.96)
		else:
			draw_set_transform(fp, 0.0, Vector2(1.0, 0.72))
			draw_arc(Vector2.ZERO, r, 0.0, TAU, 24, Color(c.r, c.g, c.b, (1.0 - t) * 0.85), 4.0 * (1.0 - t * 0.4))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 32비트 픽셀아트 스프라이트 검기·회전 참격 VFX (벡터 도형 이질감 완전 해소!)
	for sr: Dictionary in slash_rings:
		var t2: float = 1.0 - float(sr["life"]) / float(sr["max_life"])
		var a2: float = pow(1.0 - t2, 1.05)
		var r2: float = float(sr["r"]) * (0.78 + 0.34 * t2)
		var c2: Color = sr["col"] as Color
		var p2: Vector2 = sr["pos"] as Vector2
		var ang2: float = float(sr["ang"]) + t2 * (4.4 if bool(sr["full"]) else 0.55)
		if not vfx_slash_frames.is_empty():
			if bool(sr["full"]):
				RoomRendererMod.draw_pixel_slash_vfx(self, vfx_slash_frames, p2, r2, ang2, t2, c2, a2)
				RoomRendererMod.draw_pixel_slash_vfx(self, vfx_slash_frames, p2, r2 * 0.90, ang2 + PI, t2, Color(1.0, 0.95, 0.78), a2 * 0.88)
			else:
				RoomRendererMod.draw_pixel_slash_vfx(self, vfx_slash_frames, p2, r2, ang2, t2, c2, a2)
		else:
			draw_set_transform(p2, 0.0, Vector2(1.0, 0.72))
			_draw_tapered_crescent_slash(Vector2.ZERO, r2, ang2 - 1.08, ang2 + 1.08, 18.0 * a2, c2, a2 * 0.96)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 32비트 픽셀아트 강철 충돌 스타플레어 폭발 VFX + 예리한 강철 십자 섬광!
	for sf: Dictionary in star_flares:
		var t3: float = 1.0 - float(sf["life"]) / float(sf["max_life"])
		var a3: float = pow(1.0 - t3, 1.15)
		var sz3: float = float(sf["sz"]) * (1.28 + 0.78 * t3)
		var c3: Color = sf["col"] as Color
		var p3: Vector2 = sf["pos"] as Vector2
		var rot3: float = float(sf["rot"])
		if not vfx_hit_frames.is_empty():
			var s_kind: int = 3 if (c3.b > 0.75 and c3.r > 0.45 and c3.g < 0.65) else (2 if (c3.b > 0.82 and c3.g > 0.72 and c3.r < 0.60) else 0)
			RoomRendererMod.draw_pixel_burst_vfx(self, vfx_hit_frames, p3, sz3 * 2.25, rot3 + t3 * 0.4, s_kind, c3, a3)
		# 타격 순간 0.45 동안 날카로운 강철 크로스 섬광(데드셀·하데스식 절삭 임팩트!)
		if t3 < 0.45:
			var gl_a: float = (1.0 - t3 / 0.45) * 0.94
			var gl_len: float = sz3 * (1.10 + t3 * 0.65)
			var dir_a: Vector2 = Vector2.RIGHT.rotated(rot3)
			var dir_b: Vector2 = Vector2(-dir_a.y, dir_a.x)
			draw_line(p3 - dir_a * gl_len, p3 + dir_a * gl_len, Color(c3.r * 1.35, c3.g * 1.35, c3.b * 1.35, gl_a * 0.70), 3.6 * gl_a)
			draw_line(p3 - dir_a * (gl_len * 0.78), p3 + dir_a * (gl_len * 0.78), Color(1.50, 1.46, 1.32, gl_a), 1.6 * gl_a)
			draw_line(p3 - dir_b * (gl_len * 0.56), p3 + dir_b * (gl_len * 0.56), Color(1.45, 1.40, 1.24, gl_a * 0.85), 1.4 * gl_a)

	# 방향성 강철 히트 스파크 (2단 글로우 + 날카로운 테이퍼 백열 팁 -> 묵직한 금속 타격감!)
	for hs: Dictionary in hit_sparks:
		var h_a: float = clampf(float(hs["life"]) / maxf(0.01, float(hs["max_life"])), 0.0, 1.0)
		var hp_s: Vector2 = hs["pos"] as Vector2
		var hv_s: Vector2 = hs["vel"] as Vector2
		var hc: Color = hs["col"] as Color
		var tail: Vector2 = hp_s - hv_s * 0.052
		var mid_t: Vector2 = hp_s - hv_s * 0.022
		var w_s: float = maxf(1.2, float(hs["w"]) * h_a)
		draw_line(tail, hp_s, Color(hc.r * 1.2, hc.g * 1.1, hc.b * 1.0, h_a * 0.68), w_s * 1.65)
		draw_line(mid_t, hp_s, Color(1.48, 1.44, 1.26, h_a * 0.96), maxf(1.0, w_s * 0.72))

	# 32비트 픽셀아트 천벌/심판 빛기둥 + 룬 마법진 (세라·레온·릴리스)
	for lp: Dictionary in light_pillars:
		var lt: float = clampf(float(lp["life"]) / maxf(0.01, float(lp["max_life"])), 0.0, 1.0)
		var lpos: Vector2 = lp["pos"] as Vector2
		var lw: float = float(lp["w"]) * (0.55 + 0.55 * lt)
		var lc: Color = lp["col"] as Color
		if vfx_magic_frames.size() >= 3:
			var p_tint: Color = Color(clampf(0.55 + lc.r * 0.75, 0.0, 1.3), clampf(0.55 + lc.g * 0.75, 0.0, 1.3), clampf(0.55 + lc.b * 0.75, 0.0, 1.3), lt)
			draw_texture_rect(vfx_magic_frames[0], Rect2(lpos.x - lw * 1.1, lpos.y - lw * 0.52, lw * 2.2, lw * 1.15), false, Color(p_tint.r, p_tint.g, p_tint.b, lt * 0.85))
			draw_texture_rect(vfx_magic_frames[2], Rect2(lpos.x - lw * 1.35, lpos.y - 290.0, lw * 2.7, 325.0), false, p_tint)
		else:
			draw_rect(Rect2(lpos.x - lw * 0.48, lpos.y - 380.0, lw * 0.96, 395.0), Color(lc.r * 1.2, lc.g * 1.2, lc.b * 1.2, lt * 0.7))

	# 연쇄 전격 번개 볼트 (대마법사 리아 번개 · HDR 코어)
	for lb: Dictionary in lightning_bolts:
		var bt: float = clampf(float(lb["life"]) / maxf(0.01, float(lb["max_life"])), 0.0, 1.0)
		var bpts: PackedVector2Array = lb["pts"] as PackedVector2Array
		var bc: Color = lb["col"] as Color
		if bpts.size() >= 2:
			draw_polyline(bpts, Color(bc.r * 1.25, bc.g * 1.25, bc.b * 1.25, bt * 0.68), 8.5 * bt)
			draw_polyline(bpts, Color(1.45, 1.45, 1.35, bt * 0.98), 3.0 * bt)

	# 초록 역병 광선 / 직선 빔 이펙트 (자인언트 슬레이어 니드호그 축복 스타일 · HDR 코어)
	for bf: Dictionary in beam_fx:
		var bt_f: float = clampf(float(bf["life"]) / maxf(0.01, float(bf["max_life"])), 0.0, 1.0)
		var b_from: Vector2 = bf["from"] as Vector2
		var b_to: Vector2 = bf["to"] as Vector2
		var b_col: Color = bf["col"] as Color
		var b_w: float = float(bf["w"]) * bt_f
		draw_line(b_from, b_to, Color(b_col.r * 1.2, b_col.g * 1.2, b_col.b * 1.2, bt_f * 0.46), b_w * 2.1)
		draw_line(b_from, b_to, Color(b_col.r * 1.25, b_col.g * 1.25, b_col.b * 1.25, bt_f * 0.92), b_w)
		draw_line(b_from, b_to, Color(1.38, 1.45, 1.34, bt_f * 0.98), b_w * 0.38)

	# 카잔식 브루탈 어택 시네마틱 붉은-순백 HDR 관통 검격!
	if brutal_flash_timer > 0.0:
		var bt_a: float = clampf(brutal_flash_timer / 0.45, 0.0, 1.0)
		draw_line(brutal_slash_from, brutal_slash_to, Color(1.35, 0.18, 0.24, bt_a * 0.78), 30.0 * bt_a)
		draw_line(brutal_slash_from, brutal_slash_to, Color(1.50, 1.42, 1.28, bt_a), 10.0 * bt_a)

	# 상업용 탄성 팝업 & 검은 외곽선 데미지 숫자 (크리티컬/오메가/브루탈 대확대!)
	var tfont_d: Font = title_font if title_font != null else font
	for d: Dictionary in dmg_texts:
		var dpos: Vector2 = d["pos"] as Vector2
		var dtxt: String = str(d["txt"])
		var dcol: Color = d["col"] as Color
		var dlife: float = float(d["life"])
		var dmax: float = maxf(0.25, float(d.get("max_life", 0.78)))
		var age: float = maxf(0.0, dmax - dlife)
		var fsz: int = int(d.get("size", 16))
		var is_big_crit: bool = (fsz >= 20)
		var pop_sc: float = 1.0 + maxf(0.0, 1.0 - age / 0.15) * (0.72 if is_big_crit else 0.56)
		var da: float = clampf(dlife / 0.24, 0.0, 1.0)
		draw_set_transform(dpos, 0.0, Vector2(pop_sc, pop_sc))
		var use_f: Font = tfont_d if is_big_crit else font
		draw_string_outline(use_f, Vector2.ZERO, dtxt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, 7 if is_big_crit else 5, Color(0.02, 0.012, 0.028, 0.96 * da))
		draw_string(use_f, Vector2.ZERO, dtxt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(dcol.r, dcol.g, dcol.b, da))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
