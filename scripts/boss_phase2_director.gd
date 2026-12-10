extends RefCounted
class_name BossPhase2Director

# 《일곱 번째 불씨》 5대 군주 2페이즈 각성 연출 · 시그니처 패턴 · 7영웅 고유 엔딩 에필로그 모듈

static func get_phase2_meta(boss_idx: int) -> Dictionary:
	var is_en: bool = false
	var ml: MainLoop = Engine.get_main_loop()
	if ml is SceneTree:
		var lm: Node = (ml as SceneTree).root.get_node_or_null("LocaleManager")
		if lm != null and lm.has_method("is_en"):
			is_en = bool(lm.call("is_en"))
	match boss_idx:
		0:
			return {
				"title": "BLOOD WARLORD · GROM" if is_en else "피의 광전사 · 대군주 그롬",
				"sub": "Molten fury ignites his greataxe, shattering the earth" if is_en else "용암빛 분노가 대도끼에 깃들며 대지가 갈라집니다",
				"quote": "RAAAGH!! I'll crush your bones to ash!! Taste the Blood Greataxe!!" if is_en else "크아아악!! 뼈째로 갈아버려 주마!! 피의 대도끼를 받아라!!",
				"col": Color(0.96, 0.44, 0.20),
				"pattern": "seismic_ring"
			}
		1:
			return {
				"title": "EYE OF THE ABYSS · LICH LORD" if is_en else "심연의 진안 · 리치 로드",
				"sub": "The Forbidden Eye opens as cursed souls spiral outward" if is_en else "금단의 진안이 열리며 저주받은 영혼들이 소용돌이칩니다",
				"quote": "Foolish mortal... rot forever beneath the Abyssal Eye!" if is_en else "어리석은 필멸자여... 심연의 진안 앞에서 영원히 썩어가라!",
				"col": Color(0.76, 0.44, 0.96),
				"pattern": "soul_spiral"
			}
		2:
			return {
				"title": "OBSIDIAN TYRANT · DARK LORD" if is_en else "흑요석의 폭군 · 다크로드",
				"sub": "Black flames of the citadel condense upon his greatsword" if is_en else "성채의 검은 불길이 대검 끝에 응축됩니다",
				"quote": "Return to ash! My Obsidian Blade shall cleave the sky!" if is_en else "재로 돌아갈 시간이다! 나의 흑요석 검이 하늘을 가르리라!",
				"col": Color(0.96, 0.30, 0.24),
				"pattern": "obsidian_cross"
			}
		3:
			return {
				"title": "ABSOLUTE ZERO · FROST WYVERN" if is_en else "절대영도의 날개 · 프로스트 와이번",
				"sub": "A permafrost tempest freezes the entire sanctum" if is_en else "만년설의 폭풍이 신전 전체를 얼어붙게 만듭니다",
				"quote": "SKREEE—!! Not a single breath shall escape eternal frost!" if is_en else "키이이이익—!! 숨결 하나 남기지 않고 영원한 얼음 속에 가두리라!",
				"col": Color(0.46, 0.90, 1.0),
				"pattern": "blizzard_barrage"
			}
		_:
			return {
				"title": "AVATAR OF RUIN · DRAGON KING IGNIS" if is_en else "종말의 화신 · 고대 적룡왕 이그니스",
				"sub": "The volcanic heart awakens in primordial hellfire" if is_en else "화산의 심장이 깨어나며 태초의 업화가 쏟아집니다",
				"quote": "Endure five centuries of wrath!! World, return to ash!!" if is_en else "오백 년의 분노를 온몸으로 받아내라!! 세상이여, 재로 돌아가라!!",
				"col": Color(0.98, 0.32, 0.18),
				"pattern": "cataclysm_ring"
			}

static func spawn_phase2_signature_attack(boss_idx: int, bpos: Vector2, player_pos: Vector2, atk_val: float, enemy_projs: Array[Dictionary], enemy_zones: Array[Dictionary]) -> void:
	var to_p: Vector2 = (player_pos - bpos).normalized()
	if to_p.length() < 0.05:
		to_p = Vector2.LEFT
	match boss_idx:
		0:
			# 그롬 2페이즈: 8방위 지진 충격파 탄막 + 대지 화염 장판
			for i: int in range(8):
				var a: float = float(i) * (TAU / 8.0) + 0.2
				var d: Vector2 = Vector2(cos(a), sin(a))
				enemy_projs.append({"pos": bpos + d * 24.0, "vel": d * 290.0, "dmg": atk_val * 0.92, "r": 12.0, "col": Color(1.0, 0.48, 0.16), "life": 2.4, "kind": "fire"})
			enemy_zones.append({"pos": bpos, "kind": "boss_lava", "r": 118.0, "life": 3.5, "col": Color(1.0, 0.36, 0.14), "dps": atk_val * 0.32, "tick": 0.45})
		1:
			# 리치 로드 2페이즈: 10발 보랏빛 저주 영혼 나선탄
			for i: int in range(10):
				var a: float = to_p.angle() + float(i) * (TAU / 10.0)
				var d: Vector2 = Vector2(cos(a), sin(a))
				enemy_projs.append({"pos": bpos + d * 22.0, "vel": d * 265.0, "dmg": atk_val * 0.88, "r": 11.0, "col": Color(0.78, 0.36, 1.0), "life": 2.8, "kind": "curse"})
		2:
			# 다크로드 2페이즈: 5갈래 고속 흑요석 관통 검기
			for k: int in range(-2, 3):
				var d: Vector2 = to_p.rotated(float(k) * 0.24)
				enemy_projs.append({"pos": bpos + d * 26.0, "vel": d * 390.0, "dmg": atk_val * 1.05, "r": 13.0, "col": Color(1.0, 0.24, 0.22), "life": 2.1, "kind": "dark"})
		3:
			# 빙결 와이번 2페이즈: 9갈래 서리 창 탄막 + 플레이어 위치 빙결 장판
			for k: int in range(-4, 5):
				var d: Vector2 = to_p.rotated(float(k) * 0.18)
				enemy_projs.append({"pos": bpos + d * 24.0, "vel": d * 340.0, "dmg": atk_val * 0.90, "r": 11.0, "col": Color(0.45, 0.94, 1.0), "life": 2.5, "kind": "ice"})
			enemy_zones.append({"pos": player_pos, "kind": "boss_ice", "r": 96.0, "life": 4.2, "col": Color(0.42, 0.90, 1.0), "dps": atk_val * 0.28, "tick": 0.45})
		_:
			# 적룡왕 이그니스 최종 각성: 12갈래 종말 화염구 링 + 용암 장판 2곳
			for i: int in range(12):
				var a: float = to_p.angle() + float(i) * (TAU / 12.0)
				var d: Vector2 = Vector2(cos(a), sin(a))
				enemy_projs.append({"pos": bpos + d * 32.0, "vel": d * 320.0, "dmg": atk_val * 0.96, "r": 13.0, "col": Color(1.0, 0.36, 0.14), "life": 3.0, "kind": "fire"})
			enemy_zones.append({"pos": player_pos + Vector2(-70.0, 0.0), "kind": "boss_lava", "r": 84.0, "life": 4.5, "col": Color(1.0, 0.30, 0.12), "dps": atk_val * 0.35, "tick": 0.45})
			enemy_zones.append({"pos": player_pos + Vector2(70.0, 0.0), "kind": "boss_lava", "r": 84.0, "life": 4.5, "col": Color(1.0, 0.30, 0.12), "dps": atk_val * 0.35, "tick": 0.45})

static func get_hero_epilogue(hero_id: String, lang: String = "ko") -> Dictionary:
	var data: Dictionary = {
		"paladin": {
			"ko_t": "여명의 성기사 레온",
			"ko_q": "\"부서진 방패 너머로 마침내 새벽이 밝았군. 먼저 떠난 전우들이여, 이제 편히 쉬게.\"",
			"en_t": "Leon, Paladin of Dawn",
			"en_q": "\"Beyond my shattered shield, dawn rises at last. Rest in peace, fallen comrades.\""
		},
		"berserker": {
			"ko_t": "불멸의 화염 광전사 토린",
			"ko_q": "\"크하하! 용왕의 목을 따고도 내 도끼는 아직 뜨겁다! 술통부터 가져와라!\"",
			"en_t": "Torin, Undying Flame Berserker",
			"en_q": "\"Hah! Even after slaying the Dragon King, my axe still burns! Bring the ale!\""
		},
		"cleric": {
			"ko_t": "성화의 수호자 세라",
			"ko_q": "\"잿빛으로 덮였던 대지에 다시 생명의 기도가 울려 퍼집니다. 빛은 결코 꺼지지 않아요.\"",
			"en_t": "Sera, Keeper of Sacred Light",
			"en_q": "\"Prayers of life echo once more across the ash. The light shall never fade.\""
		},
		"elf": {
			"ko_t": "바람의 감시자 카일",
			"ko_q": "\"불타던 숲 위로 맑은 바람이 돌아왔어. 이제 내 활시위도 잠시 내려놓을 수 있겠군.\"",
			"en_t": "Kyle, Watcher of the Wind",
			"en_q": "\"Clean winds return to the scorched forest. At last, I may unstring my bow.\""
		},
		"mage": {
			"ko_t": "다섯 원소의 대마법사 리아",
			"ko_q": "\"고대 봉인의 진리는 결국 우리 안에 있었네. 이제 새로운 시대의 마법을 기록해야지.\"",
			"en_t": "Ria, Archmage of Five Elements",
			"en_q": "\"The truth of the ancient seal lived within us all along. Now begins a new era.\""
		},
		"druid": {
			"ko_t": "대자연의 화신 노아",
			"ko_q": "\"늑대와 곰, 서리비룡의 숨결이 하나로 모여 용의 재앙을 잠재웠다. 숲이 다시 숨 쉬는군.\"",
			"en_t": "Noah, Avatar of the Wild",
			"en_q": "\"Wolf, Bear, and Frost Wyvern stood as one. The wilds breathe freely again.\""
		},
		"necromancer": {
			"ko_t": "영혼의 해방자 릴리스",
			"ko_q": "\"용왕의 저주에 묶여 있던 수많은 영혼을 드디어 해방했어... 이제 모두 안식처로.\"",
			"en_t": "Lilith, Liberator of Souls",
			"en_q": "\"Countless souls bound by the Dragon's curse are finally free to rest.\""
		}
	}
	var entry: Dictionary = data.get(hero_id, data["paladin"]) as Dictionary
	return {
		"title": str(entry["en_t"] if lang == "en" else entry["ko_t"]),
		"quote": str(entry["en_q"] if lang == "en" else entry["ko_q"])
	}
