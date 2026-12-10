extends Node

# ==============================================================================
# 《일곱 번째 불씨 (The Seventh Ember)》 글로벌 다국어 엔진 (Autoload: LocaleManager)
# - 스팀 글로벌 출시용 실시간 한국어(KO) ↔ 영어(EN) 전환 (추후 JA/ZH 확장 구조)
# - Exact Match + 동적 패턴(스테이지·남은 적·SP·링크 오의·승천·보스 러시) 자동 번역!
# ==============================================================================

signal language_changed(new_lang: String)

var lang: String = "ko"

const EXACT_EN: Dictionary = {
	# 타이틀 & 메뉴
	"일곱 번째 불씨": "THE SEVENTH EMBER",
	"여정 시작": "NEW JOURNEY",
	"계속하기": "CONTINUE",
	"세이브 슬롯": "SAVE SLOTS",
	"보스 러시": "BOSS RUSH",
	"환경 설정": "SETTINGS",
	"게임 종료": "QUIT",
	"언어: 한국어": "LANG: ENGLISH",
	"건너뛰기  »": "SKIP  »",
	"다음  »": "NEXT  »",
	"닫기 (ESC)": "CLOSE (ESC)",
	"× 닫기 (ESC)": "× CLOSE (ESC)",
	"설정": "SETTINGS",
	"확인": "CONFIRM",
	"취소": "CANCEL",
	"출정하기": "EMBARK",
	"선술집으로 귀환": "RETURN TO TAVERN",
	"여명의 선술집으로 귀환": "Return to Dawn Tavern",
	"여명의 선술집": "Dawn Tavern",

	# 7 영웅 이름 & 칭호
	"성기사 레온": "Paladin Leon",
	"드워프 광전사 토린": "Berserker Torin",
	"대마법사 리아": "Archmage Lia",
	"엘프 명사수 카엘": "Ranger Kael",
	"그림자 암살자 섀도우": "Assassin Shadow",
	"성직자 세라": "Cleric Sera",
	"네크로맨서 릴리스": "Necromancer Lilith",
	"야생 드루이드 실반": "Druid Sylvan",
	"등불 기사 도란": "Lantern Knight Doran",
	"고대 학자 아우렐리아": "Ancient Scholar Aurelia",
	"치유의 수녀 에블린": "Sister Evelyn",
	"대장장이 볼칸": "Blacksmith Volkan",
	"길드 보급상": "Guild Quartermaster",
	"정보상 섀도우": "Informant Shadow",
	"방랑 지도 제작자 카르토": "Cartographer Carto",
	"방랑 야영 상인": "Wandering Merchant",

	# 보스 5군주
	"숲의 군주 볼그": "Forest Lord Volg",
	"마안군주 리치 로드": "Lich Lord Malakor",
	"강철황제 발두르": "Iron Emperor Baldur",
	"서리여왕 프로스트": "Frost Queen Seraphina",
	"고대 적룡왕 이그니스": "Crimson Dragon King Ignis",
	"제1관문 · 숲의 폭군": "GATE I · TYRANT OF THE WOODS",
	"제2관문 · 망자의 지배자": "GATE II · SOVEREIGN OF THE DEAD",
	"제3관문 · 강철 요새의 황제": "GATE III · EMPEROR OF OBSIDIAN",
	"제4관문 · 만년설의 여왕": "GATE IV · QUEEN OF PERMAFROST",
	"최종관문 · 재앙의 고대 적룡": "FINAL GATE · ANCIENT CALAMITY DRAGON",

	# 스테이지 & 방 이름
	"ST1 황혼의 고블린 숲": "ST1 Twilight Goblin Woods",
	"ST2 안개 낀 저주받은 묘지": "ST2 Cursed Mist Graveyard",
	"ST3 불타는 흑요석 성채": "ST3 Burning Obsidian Citadel",
	"ST4 설산의 얼어붙은 신전": "ST4 Frozen Mountain Temple",
	"ST5 화산 심장부 적룡의 둥지": "ST5 Volcanic Dragon Sanctum",
	"ST1 · 심연의 초입": "ST1 · Abyssal Outskirts",
	"ST2 · 심연의 초입": "ST2 · Graveyard Outskirts",
	"ST3 · 심연의 초입": "ST3 · Citadel Gate",
	"ST4 · 심연의 초입": "ST4 · Frost Approach",
	"ST5 · 심연의 초입": "ST5 · Caldera Rim",
	"군주의 알현실": "Lord's Audience Chamber",
	"석주의 교차 회랑": "Pillared Crossroads",
	"무너진 지하 통로": "Collapsed Catacomb",
	"축복의 화로": "Hearth of Blessing",
	"피의 제단": "Altar of Blood",

	# HUD 핵심 라벨
	"우클릭": "RMB",
	"일섬[F]": "Flash[F]",
	"각성[F]": "Awaken[F]",
	"Ω초월[F]": "Ω Surge[F]",
	"초신성[F]": "NOVA[F]",
	"Ω [F]": "Ω [F]",
	"[I] 장비 · [U] 무술 · [O] 설정 · [ESC] 메뉴": "[I] Gear · [U] Skills · [O] Settings · [ESC] Menu",
	"[F] 불씨 해방 (2:일섬 · 4:각성 · 7:Ω)": "[F] Ember Release (2:Flash · 4:Awaken · 7:Ω)",
	"SPACE  계속": "SPACE  Next",
	"ESC  건너뛰기": "ESC  Skip",
	"보물상자 [E]": "Treasure Chest [E]",
	"피의 제단 [E]": "Altar of Blood [E]",
	"축복의 화로 · 요정의 샘 [E]": "Blessing Hearth · Fairy Spring [E]",
	"숏컷 레버": "Shortcut Lever",
	"철창 숏컷 레버 [E]": "Iron Gate Lever [E]",
	"숏컷 개방 완료": "Shortcut Opened",
	"서약의 비석 [E]": "Oath Monument [E]",
	"훈련 허수아비": "Training Dummy",
	"고대 화로 점화 완료": "Ancient Brazier Lit",
	"식어버린 고대 화로": "Cold Ancient Brazier",
	"✦ 고대 화로 불씨 점화 [E]": "✦ Ignite Ancient Brazier [E]",

	# 환경설정 UI
	"디스플레이": "DISPLAY",
	"오디오": "AUDIO",
	"조작 · 접근성": "CONTROLS",
	"키 설정": "KEYBINDS",
	"화면 표시 모드": "Display Mode",
	"창모드": "Windowed",
	"전체화면": "Fullscreen",
	"수직 동기화 (V-Sync)": "Vertical Sync (V-Sync)",
	"배경음악 (BGM)": "Music Volume (BGM)",
	"효과음 (SFX)": "SFX Volume",
	"타격 화면 흔들림": "Combat Screen Shake",
	"강하게 (100%)": "High (100%)",
	"보통 (50%)": "Medium (50%)",
	"끄기 (0%)": "Off (0%)",
	"게임패드 지원": "Gamepad Support",
	"언어 (Language)": "Language",
	"기본값 복원": "Reset Defaults",
	"설정 저장 후 닫기": "Save & Close",
	"새 키를 누르세요...": "Press any key...",

	# 엔드게임 & 세이브 슬롯
	"세이브 슬롯 선택": "SELECT SAVE SLOT",
	"빈 슬롯 — 새 원정 시작": "Empty Slot — Start New Journey",
	"심연의 승천": "ABYSSAL ASCENSION",
	"군주 연전 (보스 러시)": "SEAL LORDS BOSS RUSH",
	"원정 도감": "EXPEDITION COMPENDIUM",
	"스팀 데모 모드": "STEAM DEMO MODE",
	"좌클릭 · 공격": "LMB · Attack",
	"우클릭 · 패링/방어": "RMB · Parry / Guard",
	"SPACE · 회피": "SPACE · Dodge",
	"Q · 영웅 비기": "Q · Hero Skill",
	"F · 불씨 해방": "F · Ember Release",
	"R · 회복 물약": "R · Heal Potion"
}

const SUB_EN: Array = [
	["군주의 알현실", "Lord's Sanctum"],
	["석주의 교차 회랑", "Pillared Crossroads"],
	["무너진 지하 통로", "Collapsed Passage"],
	["심연의 초입", "Abyssal Outskirts"],
	["동쪽 포탈을 따라", "Follow East Portal to"],
	["의 방으로", "'s Chamber"],
	["구역 적 섬멸", "Defeat Enemies"],
	["남은 적", "Left"],
	["진행 중", "IN PROGRESS"],
	["탐험", "EXPLORATION"],
	["링크 오의", "Link Art"],
	["수련", "Skills"],
	["[F] 불씨 해방 (2:일섬 · 4:각성 · 7:Ω)", "[F] Ember (2:Flash · 4:Awaken · 7:Ω)"],
	["성기사 레온", "Paladin Leon"],
	["드워프 광전사 토린", "Berserker Torin"],
	["대마법사 리아", "Archmage Lia"],
	["엘프 명사수 카엘", "Ranger Kael"],
	["그림자 암살자 섀도우", "Assassin Shadow"],
	["성직자 세라", "Cleric Sera"],
	["네크로맨서 릴리스", "Necromancer Lilith"],
	["야생 드루이드 실반", "Druid Sylvan"],
	["숲의 군주 볼그", "Forest Lord Volg"],
	["고블린 대군주 그롬", "Goblin Warlord Grom"],
	["마안군주 리치 로드", "Lich Lord Malakor"],
	["저주받은 흑기사 다크로드", "Abyssal Dark Lord"],
	["강철황제 발두르", "Iron Emperor Baldur"],
	["빙결룡 프로스트 와이번", "Frost Wyvern"],
	["서리여왕 프로스트", "Frost Queen Seraphina"],
	["고대 적룡왕 이그니스", "Dragon King Ignis"],
	["등불 기사 도란", "Lantern Knight Doran"],
	["여명의 선술집으로 귀환", "Return to Dawn Tavern"],
	["광란의 성소", "Shrine of Frenzy"],
	["신속의 성소", "Shrine of Haste"],
	["수호의 성소", "Shrine of Protection"],
	["심연의 시련 성배", "Abyssal Trial Chalice"],
	["철창 숏컷 레버", "Iron Gate Lever"],
	["숏컷 레버", "Shortcut Lever"],
	["숏컷 개방 완료", "Shortcut Opened"],
	["[교체]", "[Switch]"],
	["승천", "Ascension"],
	["보스 러시", "Boss Rush"],
	["2페이즈 광폭화", "PHASE II ENRAGED"],
	["브루탈 어택!", "BRUTAL ATTACK!"],
	["치명타!", "CRIT!"],
	["완벽 패링!", "PERFECT PARRY!"],
	["완벽 회피!", "PERFECT DODGE!"],
	["방어!", "BLOCK!"],
	["처치!", "SLAIN!"],
	["레벨 업!", "LEVEL UP!"],
	["도전 과제 달성", "ACHIEVEMENT UNLOCKED"]
]

func is_en() -> bool:
	return lang == "en"

func set_lang(new_lang: String) -> void:
	var norm: String = "en" if new_lang.to_lower().begins_with("en") else "ko"
	if norm == lang:
		return
	lang = norm
	language_changed.emit(lang)

func toggle_lang() -> String:
	set_lang("en" if lang == "ko" else "ko")
	return lang

func tr_ui(ko_text: String, en_override: String = "") -> String:
	if lang != "en":
		return ko_text
	if en_override != "":
		return en_override
	if EXACT_EN.has(ko_text):
		return str(EXACT_EN[ko_text])
	var out: String = ko_text
	for pair_v: Variant in SUB_EN:
		var pair: Array = pair_v as Array
		var k_s: String = str(pair[0])
		if out.find(k_s) >= 0:
			out = out.replace(k_s, str(pair[1]))
	return out

func pick(ko_text: String, en_text: String) -> String:
	return en_text if lang == "en" else ko_text
