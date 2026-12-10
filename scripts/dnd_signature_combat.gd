extends RefCounted
class_name DndSignatureCombat

# ==============================================================================
# 《일곱 번째 불씨》 3대 시그니처 대작 전투 시스템 (D&D 2 × 2026 AAA 액션 진화)
# 1) 길드 동료 난입 어시스트([Tab]/[W]) & 실시간 태그 교대([1]/[2]/[3])
# 2) D&D 원소 연금 반응 (지옥불 대화재 · 초전도 연쇄 낙뢰 · 빙결 산산조각)
# 3) 저스트 패링 '불씨 카운터 러시' & 보스 부위 파괴 '전설 무기 바닥 탈취([E])'
# ==============================================================================

const ASSIST_COOLDOWN: float = 4.2
const SWAP_COOLDOWN: float = 2.4

# 현재 원정 파트너 2인 (현재 조작 영웅을 제외한 자동 시너지 2인 편성)
var partner_ids: Array[String] = ["elf", "berserker"]
var partner_cds: Array[float] = [0.0, 0.0]
var next_assist_slot: int = 0
var swap_cd: float = 0.0

# 화면 내 활성 난입 스트라이커 연출 배열
var active_strikers: Array[Dictionary] = []

# 저스트 패링 → 불씨 카운터 러시 (3.5초 공격속도 1.75배 + 치명타 강화 + 황금 잔상)
var ember_rush_t: float = 0.0
var ember_rush_max: float = 3.5

# 보스 부위 파괴 / 정예 토벌 바닥 드롭 전설 무기 픽업 (D&D 2 명검 줍기 로망!)
var dropped_relics: Array[Dictionary] = []
var equipped_relic_id: String = ""
var equipped_relic_name: String = ""
var equipped_relic_col: Color = Color(1.0, 0.72, 0.24)
var equipped_relic_t: float = 0.0
var equipped_relic_max: float = 12.0

# 원소 연금 반응 누적 카운트 & 이펙트 파동
var alchemy_fx: Array[Dictionary] = []

const HERO_ASSIST_META: Dictionary = {
	"paladin": {"ko": "방패 돌진 띄우기", "en": "Shield Uppercut", "col": Color(1.0, 0.86, 0.36), "elem": "holy", "line_ko": "방패로 길을 열겠다!", "line_en": "Shield forward!"},
	"berserker": {"ko": "화염 도끼 찍기", "en": "Blazing Axe Slam", "col": Color(1.0, 0.42, 0.16), "elem": "fire", "line_ko": "다 날려버려주마!", "line_en": "Smash them all!"},
	"cleric": {"ko": "성수 축복 & 치유", "en": "Holy Water & Heal", "col": Color(0.55, 0.94, 1.0), "elem": "wet", "line_ko": "성광이 함께하길!", "line_en": "Light bless you!"},
	"elf": {"ko": "공중 5연발 화살", "en": "Aerial 5-Shot", "col": Color(0.42, 0.96, 0.56), "elem": "pierce", "line_ko": "하늘에서 꿰뚫는다!", "line_en": "Rain of arrows!"},
	"mage": {"ko": "화염구 & 연쇄낙뢰", "en": "Fire & Bolt Burst", "col": Color(0.76, 0.58, 1.0), "elem": "fire_bolt", "line_ko": "마력의 연쇄를 보라!", "line_en": "Arcane surge!"},
	"druid": {"ko": "서리 비룡 급강하", "en": "Frost Wyvern Dive", "col": Color(0.42, 0.92, 1.0), "elem": "ice", "line_ko": "얼어붙어라!", "line_en": "Freeze solid!"},
	"necromancer": {"ko": "사령 낫 집결", "en": "Reaper Pull", "col": Color(0.84, 0.44, 1.0), "elem": "dark", "line_ko": "모두 한곳으로...", "line_en": "Gather in shadow..."}
}

const SYNERGY_PAIRS: Dictionary = {
	"paladin": ["elf", "mage"],
	"berserker": ["cleric", "elf"],
	"cleric": ["paladin", "berserker"],
	"elf": ["paladin", "mage"],
	"mage": ["paladin", "druid"],
	"druid": ["berserker", "mage"],
	"necromancer": ["berserker", "cleric"]
}

const STAGE_RELIC_WEAPONS: Array[Dictionary] = [
	{"id": "goblin_cleaver", "ko": "그롬의 전쟁 대도끼", "en": "Grom's War Cleaver", "col": Color(1.0, 0.62, 0.20), "elem": "fire"},
	{"id": "lich_soulblade", "ko": "마안군주의 영혼검", "en": "Lich's Soulblade", "col": Color(0.74, 0.46, 1.0), "elem": "lightning"},
	{"id": "obsidian_greatsword", "ko": "흑기사의 용암 대검", "en": "Obsidian Lava Greatsword", "col": Color(1.0, 0.36, 0.16), "elem": "fire"},
	{"id": "frost_wyrm_fang", "ko": "빙룡의 만년빙 창", "en": "Frost Wyrm Lance", "col": Color(0.44, 0.94, 1.0), "elem": "ice"},
	{"id": "ignis_dragon_slayer", "ko": "적룡염 드래곤 슬레이어", "en": "Ignis Dragon Slayer", "col": Color(1.0, 0.84, 0.28), "elem": "fire"}
]

func sync_partners_for_leader(leader_id: String) -> void:
	if partner_ids.size() < 2 or partner_ids.has(leader_id) or partner_ids[0] == partner_ids[1]:
		var pair_v: Variant = SYNERGY_PAIRS.get(leader_id, ["elf", "mage"])
		var pair_arr: Array = pair_v as Array
		partner_ids = [str(pair_arr[0]), str(pair_arr[1])]
		partner_cds = [0.0, 0.0]
		next_assist_slot = 0

func reset_room() -> void:
	active_strikers.clear()
	dropped_relics.clear()
	alchemy_fx.clear()

func reset_tavern() -> void:
	reset_room()
	partner_cds = [0.0, 0.0]
	swap_cd = 0.0
	ember_rush_t = 0.0
	equipped_relic_t = 0.0
	equipped_relic_id = ""
	equipped_relic_name = ""

func trigger_ember_rush(extra_sec: float = 0.0) -> void:
	ember_rush_max = 3.5 + maxf(0.0, extra_sec)
	ember_rush_t = ember_rush_max

func is_ember_rush_active() -> bool:
	return ember_rush_t > 0.0

func has_relic_weapon() -> bool:
	return equipped_relic_t > 0.0 and equipped_relic_id != ""

func spawn_boss_relic_drop(pos: Vector2, stage_idx: int) -> Dictionary:
	var meta: Dictionary = STAGE_RELIC_WEAPONS[clampi(stage_idx, 0, STAGE_RELIC_WEAPONS.size() - 1)]
	var item: Dictionary = {
		"id": str(meta["id"]),
		"ko": str(meta["ko"]),
		"en": str(meta["en"]),
		"col": meta["col"] as Color,
		"elem": str(meta["elem"]),
		"pos": pos,
		"life": 24.0,
		"bob_p": 0.0
	}
	dropped_relics.append(item)
	return item

func try_pickup_relic(player_pos: Vector2) -> Dictionary:
	for i: int in range(dropped_relics.size() - 1, -1, -1):
		var dr: Dictionary = dropped_relics[i]
		if (dr["pos"] as Vector2).distance_to(player_pos) <= 78.0:
			equipped_relic_id = str(dr["id"])
			equipped_relic_name = str(dr["ko"])
			equipped_relic_col = dr["col"] as Color
			equipped_relic_t = equipped_relic_max
			dropped_relics.remove_at(i)
			return dr
	return {}

func try_call_assist(player_pos: Vector2, facing_sign: float, leader_id: String, cd_mult: float = 1.0) -> Dictionary:
	sync_partners_for_leader(leader_id)
	var pick: int = -1
	if partner_cds[next_assist_slot] <= 0.0:
		pick = next_assist_slot
	elif partner_cds[1 - next_assist_slot] <= 0.0:
		pick = 1 - next_assist_slot
	if pick < 0:
		return {}
	var hid: String = partner_ids[pick]
	partner_cds[pick] = ASSIST_COOLDOWN * clampf(cd_mult, 0.45, 1.0)
	next_assist_slot = 1 - pick
	var meta: Dictionary = HERO_ASSIST_META.get(hid, HERO_ASSIST_META["elf"]) as Dictionary
	var start_p: Vector2 = player_pos + Vector2(-facing_sign * 130.0, -4.0)
	var tgt_p: Vector2 = player_pos + Vector2(facing_sign * 72.0, 0.0)
	var striker: Dictionary = {
		"id": hid,
		"slot": pick,
		"pos": start_p,
		"start_pos": start_p,
		"tgt_pos": tgt_p,
		"facing": facing_sign,
		"z": 68.0 if (hid == "elf" or hid == "druid" or hid == "berserker") else 24.0,
		"t": 0.0,
		"dur": 0.88,
		"fired": false,
		"col": meta["col"] as Color,
		"ko": str(meta["ko"]),
		"en": str(meta["en"]),
		"line_ko": str(meta["line_ko"]),
		"line_en": str(meta["line_en"])
	}
	active_strikers.append(striker)
	return striker

func try_tag_swap(slot_idx: int, current_leader: String) -> String:
	# slot_idx: 0 -> partner 0, 1 -> partner 1
	sync_partners_for_leader(current_leader)
	if swap_cd > 0.0 or slot_idx < 0 or slot_idx >= partner_ids.size():
		return ""
	var new_leader: String = partner_ids[slot_idx]
	if new_leader == "" or new_leader == current_leader:
		return ""
	partner_ids[slot_idx] = current_leader
	swap_cd = SWAP_COOLDOWN
	return new_leader

static func prime_enemy_element(en: Dictionary, elem: String, dur: float = 6.5) -> void:
	match elem:
		"oil":
			en["elem_oil_t"] = maxf(float(en.get("elem_oil_t", 0.0)), dur)
		"wet":
			en["elem_wet_t"] = maxf(float(en.get("elem_wet_t", 0.0)), dur)
		"frozen":
			en["elem_frozen_t"] = maxf(float(en.get("elem_frozen_t", 0.0)), dur)

static func check_alchemy_reaction(en: Dictionary, incoming_elem: String) -> String:
	# Returns reaction id: "inferno" | "superconduct" | "shatter" | ""
	var has_oil: bool = float(en.get("elem_oil_t", 0.0)) > 0.0
	var has_wet: bool = float(en.get("elem_wet_t", 0.0)) > 0.0
	var has_froz: bool = float(en.get("elem_frozen_t", 0.0)) > 0.0
	if incoming_elem == "fire" and has_oil:
		en["elem_oil_t"] = 0.0
		return "inferno"
	if incoming_elem == "lightning" and (has_wet or has_froz):
		en["elem_wet_t"] = 0.0
		en["elem_frozen_t"] = 0.0
		en["def_shred_t"] = 6.5
		return "superconduct"
	if incoming_elem == "heavy" and has_froz:
		en["elem_frozen_t"] = 0.0
		return "shatter"
	return ""

func add_alchemy_wave(pos: Vector2, col: Color, max_r: float) -> void:
	alchemy_fx.append({"pos": pos, "col": col, "r": max_r, "t": 0.0, "dur": 0.42})

func update(dt: float, enemies: Array[Dictionary], on_striker_fire: Callable) -> void:
	for i: int in range(partner_cds.size()):
		if partner_cds[i] > 0.0:
			partner_cds[i] = maxf(0.0, partner_cds[i] - dt)
	if swap_cd > 0.0:
		swap_cd = maxf(0.0, swap_cd - dt)
	if ember_rush_t > 0.0:
		ember_rush_t = maxf(0.0, ember_rush_t - dt)
	if equipped_relic_t > 0.0:
		equipped_relic_t = maxf(0.0, equipped_relic_t - dt)
		if equipped_relic_t <= 0.0:
			equipped_relic_id = ""
			equipped_relic_name = ""

	# 적 원소 프라임 / 방어력 파쇄 타이머 갱신
	for en: Dictionary in enemies:
		for tk: String in ["elem_oil_t", "elem_wet_t", "elem_frozen_t", "def_shred_t"]:
			var tv: float = float(en.get(tk, 0.0))
			if tv > 0.0:
				en[tk] = maxf(0.0, tv - dt)

	# 난입 길드 동료 스트라이커 이동·발동·퇴장 연출
	for si: int in range(active_strikers.size() - 1, -1, -1):
		var st: Dictionary = active_strikers[si]
		st["t"] = float(st["t"]) + dt
		var p: float = clampf(float(st["t"]) / maxf(0.1, float(st["dur"])), 0.0, 1.0)
		var sp: Vector2 = st["start_pos"] as Vector2
		var tp: Vector2 = st["tgt_pos"] as Vector2
		if p < 0.28:
			var ep: float = 1.0 - pow(1.0 - (p / 0.28), 3.0)
			st["pos"] = sp.lerp(tp, ep)
			st["z"] = lerpf(64.0, 12.0 if str(st["id"]) != "elf" else 76.0, ep)
		elif p < 0.72:
			st["pos"] = tp
			if not bool(st["fired"]):
				st["fired"] = true
				on_striker_fire.call(st)
		else:
			var rp: float = (p - 0.72) / 0.28
			st["pos"] = tp.lerp(sp + Vector2(-float(st["facing"]) * 70.0, 0.0), rp * rp)
			st["z"] = lerpf(12.0, 95.0, rp)
		if p >= 1.0:
			active_strikers.remove_at(si)

	# 바닥 드롭 전설 무기
	for ri: int in range(dropped_relics.size() - 1, -1, -1):
		var dr: Dictionary = dropped_relics[ri]
		dr["life"] = float(dr["life"]) - dt
		dr["bob_p"] = float(dr["bob_p"]) + dt * 4.5
		if float(dr["life"]) <= 0.0:
			dropped_relics.remove_at(ri)

	# 원소 연금 파동 FX
	for fi: int in range(alchemy_fx.size() - 1, -1, -1):
		alchemy_fx[fi]["t"] = float(alchemy_fx[fi]["t"]) + dt
		if float(alchemy_fx[fi]["t"]) >= float(alchemy_fx[fi]["dur"]):
			alchemy_fx.remove_at(fi)

func build_hud_state(hero_portraits: Dictionary, is_en: bool) -> Dictionary:
	var p_list: Array[Dictionary] = []
	for i: int in range(partner_ids.size()):
		var pid: String = partner_ids[i]
		var meta: Dictionary = HERO_ASSIST_META.get(pid, HERO_ASSIST_META["elf"]) as Dictionary
		p_list.append({
			"id": pid,
			"tex": hero_portraits.get(pid, null),
			"cd": partner_cds[i],
			"max_cd": ASSIST_COOLDOWN,
			"col": meta["col"] as Color,
			"skill": str(meta["en"] if is_en else meta["ko"]),
			"next": (i == next_assist_slot)
		})
	return {
		"partners": p_list,
		"swap_cd": swap_cd,
		"ember_rush_ratio": clampf(ember_rush_t / maxf(0.1, ember_rush_max), 0.0, 1.0),
		"relic_name": equipped_relic_name,
		"relic_col": equipped_relic_col,
		"relic_ratio": clampf(equipped_relic_t / maxf(0.1, equipped_relic_max), 0.0, 1.0)
	}

func draw_world(canvas: CanvasItem, hero_textures: Dictionary, enemies: Array[Dictionary], font: Font, clock: float, is_en: bool) -> void:
	# 1) 바닥 드롭 보스 전설 무기 (빛나는 황금 검기 기둥 + [E] 탈취 태그!)
	for dr: Dictionary in dropped_relics:
		var dp: Vector2 = dr["pos"] as Vector2
		var dcol: Color = dr["col"] as Color
		var bob: float = sin(float(dr["bob_p"])) * 5.0
		var pulse: float = 0.80 + 0.20 * sin(clock * 7.5)
		canvas.draw_set_transform(dp + Vector2(0.0, 14.0), 0.0, Vector2(1.0, 0.42))
		canvas.draw_circle(Vector2.ZERO, 24.0 * pulse, Color(dcol.r, dcol.g, dcol.b, 0.28))
		canvas.draw_arc(Vector2.ZERO, 22.0 * pulse, 0.0, TAU, 20, Color(dcol.r, dcol.g, dcol.b, 0.88), 2.0)
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# 수직 황금 빛기둥 + 빛나는 대검 실루엣
		canvas.draw_line(dp + Vector2(0.0, 8.0), dp + Vector2(0.0, -78.0), Color(dcol.r, dcol.g, dcol.b, 0.24 * pulse), 16.0)
		canvas.draw_line(dp + Vector2(0.0, 8.0), dp + Vector2(0.0, -78.0), Color(1.0, 0.96, 0.82, 0.55 * pulse), 3.0)
		var wp: Vector2 = dp + Vector2(0.0, -18.0 + bob)
		canvas.draw_line(wp + Vector2(-14.0, 14.0), wp + Vector2(16.0, -16.0), Color(1.0, 0.96, 0.84), 4.2)
		canvas.draw_line(wp + Vector2(-14.0, 14.0), wp + Vector2(16.0, -16.0), dcol, 2.2)
		canvas.draw_line(wp + Vector2(-10.0, 2.0), wp + Vector2(2.0, 14.0), Color(1.0, 0.86, 0.36), 3.2)
		var rlbl: String = "[E] %s" % str(dr["en"] if is_en else dr["ko"])
		canvas.draw_string_outline(font, dp + Vector2(-95.0, -46.0), rlbl, HORIZONTAL_ALIGNMENT_CENTER, 190.0, 11, 3, Color(0.02, 0.01, 0.02, 0.96))
		canvas.draw_string(font, dp + Vector2(-95.0, -46.0), rlbl, HORIZONTAL_ALIGNMENT_CENTER, 190.0, 11, Color(1.0, 0.94, 0.62))

	# 2) 적 머리 위 원소 연금 프라임 배지 (오일/습기/빙결/방어파쇄 — 2차 폭발 유도!)
	for en: Dictionary in enemies:
		var ep: Vector2 = en["pos"] as Vector2
		var tags: Array[String] = []
		var tcol: Color = Color(1.0, 0.88, 0.44)
		if float(en.get("elem_oil_t", 0.0)) > 0.0:
			tags.append("OIL")
			tcol = Color(1.0, 0.56, 0.18)
		if float(en.get("elem_wet_t", 0.0)) > 0.0:
			tags.append("WET")
			tcol = Color(0.42, 0.88, 1.0)
		if float(en.get("elem_frozen_t", 0.0)) > 0.0:
			tags.append("FROST")
			tcol = Color(0.68, 0.96, 1.0)
		if float(en.get("def_shred_t", 0.0)) > 0.0:
			tags.append("DEF-40%")
			tcol = Color(0.86, 0.54, 1.0)
		if not tags.is_empty():
			var ez: float = float(en.get("z", 0.0))
			var sz: float = float(en.get("draw", 56.0))
			var joined: String = " · ".join(tags)
			var tp: Vector2 = ep + Vector2(-56.0, -sz * 0.64 - ez - 12.0)
			canvas.draw_string_outline(font, tp, joined, HORIZONTAL_ALIGNMENT_CENTER, 112.0, 9, 2, Color(0.02, 0.01, 0.03, 0.95))
			canvas.draw_string(font, tp, joined, HORIZONTAL_ALIGNMENT_CENTER, 112.0, 9, tcol)

	# 3) 난입 길드 동료 스트라이커 (2.5D Z축 점프 그림자 + 반짝이는 난입 오라 + 대사!)
	for st: Dictionary in active_strikers:
		var sid: String = str(st["id"])
		var sp: Vector2 = st["pos"] as Vector2
		var sz_l: float = float(st["z"])
		var sf: float = float(st["facing"])
		var scol: Color = st["col"] as Color
		var prog: float = clampf(float(st["t"]) / maxf(0.1, float(st["dur"])), 0.0, 1.0)
		var alpha: float = clampf(1.0 - maxf(0.0, (prog - 0.78) / 0.22), 0.0, 1.0)
		# 바닥 접지 그림자
		canvas.draw_set_transform(sp + Vector2(0.0, 22.0), 0.0, Vector2(1.0, 0.42))
		canvas.draw_circle(Vector2.ZERO, 22.0 * clampf(1.0 - sz_l * 0.004, 0.5, 1.0), Color(0.0, 0.0, 0.0, 0.48 * alpha))
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# 난입 오라 링
		canvas.draw_circle(sp + Vector2(0.0, -sz_l), 36.0, Color(scol.r, scol.g, scol.b, 0.22 * alpha))
		var htex: Texture2D = hero_textures.get(sid, null) as Texture2D
		if htex != null:
			var draw_p: Vector2 = sp + Vector2(0.0, -sz_l)
			canvas.draw_set_transform(draw_p, 0.0, Vector2(sf, 1.0))
			canvas.draw_texture_rect(htex, Rect2(-44.0, -56.0, 88.0, 88.0), false, Color(1.22, 1.18, 1.12, alpha))
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var sline: String = str(st["line_en"] if is_en else st["line_ko"])
		canvas.draw_string_outline(font, sp + Vector2(-90.0, -sz_l - 62.0), sline, HORIZONTAL_ALIGNMENT_CENTER, 180.0, 11, 3, Color(0.02, 0.01, 0.02, 0.94 * alpha))
		canvas.draw_string(font, sp + Vector2(-90.0, -sz_l - 62.0), sline, HORIZONTAL_ALIGNMENT_CENTER, 180.0, 11, Color(scol.r * 1.2, scol.g * 1.2, scol.b * 1.2, alpha))

	# 4) 원소 연금 폭발 충격파 링
	for fx: Dictionary in alchemy_fx:
		var fp: Vector2 = fx["pos"] as Vector2
		var fc: Color = fx["col"] as Color
		var prog_f: float = clampf(float(fx["t"]) / maxf(0.05, float(fx["dur"])), 0.0, 1.0)
		var rad_f: float = lerpf(18.0, float(fx["r"]), 1.0 - pow(1.0 - prog_f, 3.0))
		var al_f: float = 1.0 - prog_f
		canvas.draw_set_transform(fp, 0.0, Vector2(1.0, 0.56))
		canvas.draw_arc(Vector2.ZERO, rad_f, 0.0, TAU, 36, Color(fc.r * 1.3, fc.g * 1.3, fc.b * 1.3, 0.92 * al_f), 4.5 * al_f + 1.0)
		canvas.draw_arc(Vector2.ZERO, rad_f * 0.72, 0.0, TAU, 28, Color(1.0, 0.96, 0.80, 0.72 * al_f), 2.2 * al_f)
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
