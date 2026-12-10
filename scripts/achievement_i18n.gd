extends RefCounted
class_name AchievementI18n

# 《일곱 번째 불씨》 글로벌 스팀 출시용 도전과제(업적) 15종 + 한국어/영어(KO/EN) 다국어 모듈

const ACH_PATH: String = "user://achievements.json"

static var lang: String = "ko" # "ko" or "en"
static var unlocked: Dictionary = {} # ach_id -> timestamp_str
static var toast_queue: Array[Dictionary] = []
static var active_toast: Dictionary = {}
static var toast_timer: float = 0.0
static var _loaded: bool = false
static var parry_count: int = 0

const ACHIEVEMENTS: Array[Dictionary] = [
	{"id": "first_blood", "icon": "🔥", "ko_t": "첫 번째 불씨", "ko_d": "심연에서 첫 번째 적을 처치했습니다.", "en_t": "First Ember", "en_d": "Defeat your first enemy in the Abyss."},
	{"id": "parry_master", "icon": "🛡", "ko_t": "강철의 간파", "ko_d": "0.25초 저스트 패링 5회 성공!", "en_t": "Iron Deflector", "en_d": "Land 5 perfect parries."},
	{"id": "lord_grom", "icon": "🪓", "ko_t": "숲의 약탈왕 토벌", "ko_d": "제1관문 군주 고블린 대군주 그롬 격파.", "en_t": "Fall of the Warlord", "en_d": "Defeat Goblin Warlord Grom (Ch. I)."},
	{"id": "lord_lich", "icon": "👁", "ko_t": "망자의 안개 돌파", "ko_d": "제2관문 군주 마안군주 리치 로드 격파.", "en_t": "Beyond the Mist", "en_d": "Defeat Eye-Lord Lich (Ch. II)."},
	{"id": "lord_dark", "icon": "⚔", "ko_t": "흑요석 패왕 격파", "ko_d": "제3관문 군주 심연의 다크로드 격파.", "en_t": "Obsidian Breaker", "en_d": "Defeat the Abyssal Dark Lord (Ch. III)."},
	{"id": "lord_wyvern", "icon": "❄", "ko_t": "설산의 날개 절단", "ko_d": "제4관문 군주 빙결 와이번 격파.", "en_t": "Clipped Wings", "en_d": "Defeat the Frost Wyvern (Ch. IV)."},
	{"id": "lord_ignis", "icon": "🐉", "ko_t": "일곱 번째 불씨", "ko_d": "최종 군주 고대 적룡왕 이그니스 토벌!", "en_t": "The Seventh Ember", "en_d": "Slay Ancient Red Dragon Ignis (Ch. V)."},
	{"id": "no_hit_boss", "icon": "👑", "ko_t": "완벽한 무결점", "ko_d": "단 한 번도 피격되지 않고 군주 격파!", "en_t": "Untouchable Legend", "en_d": "Defeat any Seal Lord without taking damage."},
	{"id": "combo_50", "icon": "⚡", "ko_t": "폭풍의 연격", "ko_d": "단일 전투에서 50 HIT 연속 콤보 달성!", "en_t": "Storm of Blades", "en_d": "Reach a 50-HIT combat combo."},
	{"id": "phase2_breaker", "icon": "💥", "ko_t": "각성 분쇄자", "ko_d": "군주의 2페이즈 폭주를 정면으로 견뎌냄!", "en_t": "Awakening Challenger", "en_d": "Trigger and survive a Lord's Phase 2 Awakening."},
	{"id": "master_smith", "icon": "⚒", "ko_t": "전설의 대장장이", "ko_d": "군주의 소재로 전설 장비를 단조했습니다.", "en_t": "Master Forger", "en_d": "Forge a Legendary item at the Smithy."},
	{"id": "skill_savant", "icon": "✦", "ko_t": "무술의 극의", "ko_d": "스킬 트리에서 5개 이상의 무술을 습득.", "en_t": "Martial Savant", "en_d": "Learn 5 or more skills in the Skill Tree."},
	{"id": "druid_shifter", "icon": "🐺", "ko_t": "만물의 주인", "ko_d": "대드루이드 노아로 야수 변신 전투 수행.", "en_t": "Master of Forms", "en_d": "Shapeshift in battle as Archdruid Noah."},
	{"id": "fellowship", "icon": "🕯", "ko_t": "여명의 동지애", "ko_d": "선술집 동료와 대화를 나눠 유대 축복 획득.", "en_t": "Fellowship of Dawn", "en_d": "Bond with a companion hero in the Tavern."},
	{"id": "ng_plus_hero", "icon": "🔥", "ko_t": "잿빛 각성자", "ko_d": "다회차 고난도 심연의 승천 활성화!", "en_t": "Ashen Ascendant", "en_d": "Activate Abyssal Ascension."},
	{"id": "boss_rush_clear", "icon": "⚔", "ko_t": "군주 연전 정복", "ko_d": "보스 러시 5군주 연속 토벌 완료!", "en_t": "Gauntlet Sovereign", "en_d": "Conquer all 5 Seal Lords in Boss Rush."},
	{"id": "ascension_3", "icon": "💀", "ko_t": "심연의 지배자", "ko_d": "심연의 승천 3단계 이상으로 군주 격파!", "en_t": "Master of the Abyss", "en_d": "Defeat a Seal Lord on Ascension III+."},
	{"id": "doran_savior", "icon": "🛡", "ko_t": "꺼지지 않는 등불", "ko_d": "등불 기사 도란의 3단계 연대기를 완결했습니다.", "en_t": "Unextinguished Lantern", "en_d": "Complete Lantern Knight Doran's 3-part chronicle."}
]

const UI_STRINGS: Dictionary = {
	"hud_keys": {"ko": "[I] 장비 · [U] 무술 · [O] 설정 · [ESC] 메뉴", "en": "[I] Gear · [U] Skills · [O] Options · [ESC] Menu"},
	"title_press": {"ko": "✦   아무 키나 누르거나 클릭하여 불씨를 지피세요   ✦", "en": "✦   PRESS ANY KEY OR CLICK TO IGNITE THE EMBER   ✦"},
	"btn_new": {"ko": "✦  새 원정 시작", "en": "✦  NEW EXPEDITION"},
	"btn_cont": {"ko": "✦  원정 이어하기", "en": "✦  CONTINUE RUN"},
	"btn_boss_sample": {"ko": "⚔  보스전 전용 샘플 (Boss Rush)", "en": "⚔  BOSS RUSH SAMPLE"},
	"tavern_portal": {"ko": "✦ 심연 출격 (CHAPTER %d) [클릭 / E]", "en": "✦ ENTER ABYSS (CHAPTER %d) [Click / E]"},
	"ach_banner": {"ko": "도전과제 달성", "en": "ACHIEVEMENT UNLOCKED"}
}

static func tr_ui(key: String) -> String:
	if UI_STRINGS.has(key):
		var d: Dictionary = UI_STRINGS[key] as Dictionary
		return str(d.get(lang, d.get("ko", key)))
	return key

static func load_achievements() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(ACH_PATH):
		return
	var f: FileAccess = FileAccess.open(ACH_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		var d: Dictionary = parsed as Dictionary
		var ul_v: Variant = d.get("unlocked", {})
		if ul_v is Dictionary:
			unlocked = (ul_v as Dictionary).duplicate(true)
		parry_count = maxi(0, int(d.get("parry_count", 0)))

static func save_achievements() -> void:
	var f: FileAccess = FileAccess.open(ACH_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"unlocked": unlocked, "parry_count": parry_count}, "\t"))

static func unlock(ach_id: String) -> bool:
	load_achievements()
	if unlocked.has(ach_id):
		return false
	var meta: Dictionary = {}
	for a: Dictionary in ACHIEVEMENTS:
		if str(a["id"]) == ach_id:
			meta = a
			break
	if meta.is_empty():
		return false
	unlocked[ach_id] = Time.get_datetime_string_from_system()
	save_achievements()
	var ml: MainLoop = Engine.get_main_loop()
	if ml is SceneTree:
		var sb: Node = (ml as SceneTree).root.get_node_or_null("SteamBridge")
		if sb != null and sb.has_method("unlock_achievement"):
			sb.call("unlock_achievement", ach_id)
	toast_queue.append({
		"icon": str(meta["icon"]),
		"title": str(meta["en_t"] if lang == "en" else meta["ko_t"]),
		"desc": str(meta["en_d"] if lang == "en" else meta["ko_d"])
	})
	return true

static func record_parry() -> void:
	load_achievements()
	parry_count += 1
	if parry_count >= 5:
		unlock("parry_master")

static func update_toast(dt: float) -> void:
	if toast_timer > 0.0:
		toast_timer = maxf(0.0, toast_timer - dt)
		if toast_timer <= 0.0:
			active_toast = {}
	if active_toast.is_empty() and not toast_queue.is_empty():
		active_toast = toast_queue.pop_front() as Dictionary
		toast_timer = 3.8

static func get_active_toast_hud() -> Dictionary:
	if active_toast.is_empty() or toast_timer <= 0.0:
		return {}
	return {
		"active": true,
		"header": tr_ui("ach_banner"),
		"icon": str(active_toast.get("icon", "🏆")),
		"title": str(active_toast.get("title", "")),
		"desc": str(active_toast.get("desc", "")),
		"t": toast_timer,
		"max_t": 3.8
	}

static func get_unlocked_count() -> int:
	load_achievements()
	return unlocked.size()

static func get_total_count() -> int:
	return ACHIEVEMENTS.size()
