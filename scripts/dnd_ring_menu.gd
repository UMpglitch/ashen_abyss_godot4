extends RefCounted
class_name DndRingMenu

# ==============================================================================
# 《일곱 번째 불씨》 D&D 2: Shadow over Mystara 시그니처 '고딕 전술 링 메뉴'
# - [A] 키: 캐릭터 주위에 원형 링 전개 + 0.22x 전술 슬로우모션!
# - [X / Tab / 마우스 휠]: Ring I (전술 투척 아이템) ↔ Ring II (메모라이즈 마법) 전환!
# - [S] 키 (또는 좌클릭): 선택된 아이템/마법 즉시 발동! (링 닫힌 상태에서도 [S]로 고속 시전!)
# ==============================================================================

var is_open: bool = false
var ring_page: int = 0 # 0: Tactical Items, 1: Memorized Spells
var selected_idx: Array[int] = [0, 0] # page 0 & page 1 각각 마지막 선택 기억
var open_anim: float = 0.0

var item_slots: Array[Dictionary] = []
var spell_slots: Array[Dictionary] = []

func _init() -> void:
	reset_expedition_stock()

func reset_expedition_stock() -> void:
	item_slots = [
		{"id": "dagger", "ko": "투척 단검", "en": "Throwing Dagger", "short_ko": "단검", "short_en": "Dagger", "count": 9, "max": 12, "col": Color(0.84, 0.90, 0.98), "desc_ko": "고속 3연발 관통 투척 · 적 선딜 차단", "desc_en": "3-fan piercing daggers · interrupts windups"},
		{"id": "oil", "ko": "화염 오일병", "en": "Burning Oil", "short_ko": "오일병", "short_en": "Oil", "count": 4, "max": 6, "col": Color(1.0, 0.48, 0.16), "desc_ko": "착탄 지점 4.5초 화염 지대 생성 (D&D2 클래식!)", "desc_en": "Creates a 4.5s burning magma pool on impact"},
		{"id": "holy_water", "ko": "축복 성수", "en": "Holy Water", "short_ko": "성수", "short_en": "Holy", "count": 3, "max": 5, "col": Color(0.45, 0.92, 1.0), "desc_ko": "광역 성광 폭발 · 언데드/보스 기력 대폭 파괴", "desc_en": "Radiant burst · shatters undead & boss posture"},
		{"id": "thunder_flask", "ko": "뇌전 폭탄", "en": "Thunder Flask", "short_ko": "뇌전탄", "short_en": "Spark", "count": 2, "max": 4, "col": Color(0.76, 0.56, 1.0), "desc_ko": "광역 감전 기절 + 연쇄 번개 방출", "desc_en": "AoE shock stun + chain lightning arc"},
		{"id": "potion", "ko": "루비 회복 물약", "en": "Heal Potion", "short_ko": "물약", "short_en": "Potion", "count": 3, "max": 5, "col": Color(0.96, 0.24, 0.30), "desc_ko": "생명력 즉시 38% 회복", "desc_en": "Instantly restores 38% Max HP"}
	]
	spell_slots = [
		{"id": "fireball", "ko": "파이어볼", "en": "Fireball", "short_ko": "화염구", "short_en": "Fireball", "count": 3, "max": 4, "col": Color(1.0, 0.42, 0.14), "desc_ko": "D&D 상징 대형 화염구 폭격", "desc_en": "Iconic massive explosive fireball"},
		{"id": "chain_lightning", "ko": "체인 라이트닝", "en": "Chain Lightning", "short_ko": "연쇄번개", "short_en": "Bolt", "count": 3, "max": 4, "col": Color(0.55, 0.88, 1.0), "desc_ko": "주변 적 최대 5체 고속 연쇄 전격", "desc_en": "Arcs high-voltage lightning across 5 foes"},
		{"id": "ice_storm", "ko": "아이스 스톰", "en": "Ice Storm", "short_ko": "빙결폭풍", "short_en": "Blizzard", "count": 2, "max": 3, "col": Color(0.42, 0.95, 1.0), "desc_ko": "광역 서리 폭풍 · 적 동결 및 감속", "desc_en": "Freezing blizzard zone · chills & slows foes"},
		{"id": "cure_shield", "ko": "성광 치유 & 가호", "en": "Cure & Aegis", "short_ko": "성광치유", "short_en": "Aegis", "count": 2, "max": 3, "col": Color(1.0, 0.92, 0.46), "desc_ko": "HP 30% 치유 + 5초 황금 방어막", "desc_en": "Heal 30% HP + 5s golden damage ward"},
		{"id": "meteor_swarm", "ko": "메테오 스웜", "en": "Meteor Swarm", "short_ko": "메테오", "short_en": "Meteor", "count": 1, "max": 2, "col": Color(1.0, 0.26, 0.18), "desc_ko": "최상위 9서클 마법! 운석 6발 전면 폭격", "desc_en": "9th-Circle Ultimate! Calls down 6 meteors"}
	]

func restock_at_tavern() -> void:
	for it: Dictionary in item_slots:
		if str(it["id"]) == "dagger":
			it["count"] = maxi(int(it["count"]), 9)
		elif str(it["id"]) == "oil":
			it["count"] = maxi(int(it["count"]), 4)
		elif str(it["id"]) == "holy_water":
			it["count"] = maxi(int(it["count"]), 3)
		elif str(it["id"]) == "thunder_flask":
			it["count"] = maxi(int(it["count"]), 2)
	for sp: Dictionary in spell_slots:
		sp["count"] = int(sp["max"])

func add_item_stock(item_id: String, amt: int) -> void:
	for it: Dictionary in item_slots:
		if str(it["id"]) == item_id:
			it["count"] = mini(int(it["max"]), int(it["count"]) + amt)
			return

func refill_all_spells() -> void:
	for sp: Dictionary in spell_slots:
		sp["count"] = int(sp["max"])

func sync_potion_count(potions_val: int, max_pot: int) -> void:
	for it: Dictionary in item_slots:
		if str(it["id"]) == "potion":
			it["count"] = potions_val
			it["max"] = maxi(3, max_pot)
			return

func get_active_list() -> Array[Dictionary]:
	return item_slots if ring_page == 0 else spell_slots

func get_selected_entry() -> Dictionary:
	var arr: Array[Dictionary] = get_active_list()
	if arr.is_empty():
		return {}
	var idx: int = clampi(selected_idx[ring_page], 0, arr.size() - 1)
	return arr[idx]

func toggle_open() -> bool:
	is_open = not is_open
	return is_open

func switch_page() -> void:
	ring_page = 1 - ring_page

func step_selection(delta: int) -> void:
	var arr: Array[Dictionary] = get_active_list()
	if arr.is_empty():
		return
	var cur: int = selected_idx[ring_page]
	selected_idx[ring_page] = (cur + delta + arr.size()) % arr.size()

func select_by_angle(dir_vec: Vector2) -> void:
	if dir_vec.length() < 0.25:
		return
	var arr: Array[Dictionary] = get_active_list()
	var n: int = arr.size()
	if n <= 0:
		return
	var best_i: int = 0
	var best_dot: float = -2.0
	var nd: Vector2 = dir_vec.normalized()
	for i: int in range(n):
		var a: float = -PI * 0.5 + float(i) * (TAU / float(n))
		var dv: Vector2 = Vector2(cos(a), sin(a))
		var d: float = nd.dot(dv)
		if d > best_dot:
			best_dot = d
			best_i = i
	selected_idx[ring_page] = best_i

func consume_selected() -> Dictionary:
	var ent: Dictionary = get_selected_entry()
	if ent.is_empty():
		return {}
	if int(ent.get("count", 0)) <= 0:
		return {}
	if str(ent["id"]) != "potion":
		ent["count"] = maxi(0, int(ent["count"]) - 1)
	return ent

func update(dt: float) -> void:
	var tgt: float = 1.0 if is_open else 0.0
	open_anim = lerpf(open_anim, tgt, clampf(dt * 16.0, 0.0, 1.0))

func draw_world_ring(canvas: CanvasItem, center: Vector2, font: Font, tfont: Font, clock: float, is_en: bool) -> void:
	if open_anim <= 0.03:
		return
	var arr: Array[Dictionary] = get_active_list()
	var n: int = arr.size()
	if n <= 0:
		return
	var a_vis: float = open_anim
	var rad: float = lerpf(32.0, 96.0, a_vis)
	var sel_i: int = clampi(selected_idx[ring_page], 0, n - 1)

	# 은은한 흑요석 전술 원판 + 앤티크 골드 이중 링 (어두운 던전 조명에서도 또렷한 휘도 보정)
	canvas.draw_circle(center, rad + 26.0, Color(0.015, 0.012, 0.026, 0.68 * a_vis))
	canvas.draw_arc(center, rad, 0.0, TAU, 48, Color(1.35, 1.08, 0.52, 0.90 * a_vis), 2.2)
	canvas.draw_arc(center, rad - 16.0, 0.0, TAU, 40, Color(0.88, 0.68, 0.36, 0.52 * a_vis), 1.0)

	# 상단 링 페이지 탭 헤더 (RING I: ITEMS | RING II: SPELLS)
	var page_hdr: String = ("RING I · ITEMS  [X/Wheel: Spells]" if ring_page == 0 else "RING II · SPELLS  [X/Wheel: Items]") if is_en else ("링 I · 전술 아이템  [X/휠: 마법 전환]" if ring_page == 0 else "링 II · 메모라이즈 마법  [X/휠: 아이템 전환]")
	var hdr_col: Color = Color(1.55, 1.34, 0.68, a_vis) if ring_page == 0 else Color(0.95, 1.38, 1.55, a_vis)
	canvas.draw_string_outline(font, center + Vector2(-160.0, -rad - 44.0), page_hdr, HORIZONTAL_ALIGNMENT_CENTER, 320.0, 12, 3, Color(0.02, 0.01, 0.02, 0.98 * a_vis))
	canvas.draw_string(font, center + Vector2(-160.0, -rad - 44.0), page_hdr, HORIZONTAL_ALIGNMENT_CENTER, 320.0, 12, hdr_col)

	for i: int in range(n):
		var ang: float = -PI * 0.5 + float(i) * (TAU / float(n))
		var sp: Vector2 = center + Vector2(cos(ang), sin(ang)) * rad
		var ent: Dictionary = arr[i]
		var cnt: int = int(ent.get("count", 0))
		var col: Color = ent.get("col", Color.WHITE) as Color
		var is_sel: bool = (i == sel_i)
		var slot_r: float = (27.0 + sin(clock * 8.0) * 1.6) if is_sel else 21.0

		canvas.draw_circle(sp, slot_r + 2.0, Color(0.0, 0.0, 0.0, 0.72 * a_vis))
		canvas.draw_circle(sp, slot_r, Color(0.24, 0.18, 0.10, 0.98 * a_vis) if is_sel else Color(0.08, 0.07, 0.12, 0.94 * a_vis))
		var rim_c: Color = Color(1.55, 1.32, 0.58, a_vis) if is_sel else Color(col.r * 1.15, col.g * 1.15, col.b * 1.15, 0.88 * a_vis)
		canvas.draw_arc(sp, slot_r, 0.0, TAU, 24, rim_c, 2.6 if is_sel else 1.5)

		# 중앙 원소 코어 다이아몬드 심볼
		var dr: float = 9.0 if is_sel else 6.8
		var sym_c: Color = Color(col.r * 1.4, col.g * 1.4, col.b * 1.4, (1.0 if cnt > 0 else 0.35) * a_vis)
		canvas.draw_colored_polygon(PackedVector2Array([
			sp + Vector2(0.0, -dr - 3.0), sp + Vector2(dr, -3.0),
			sp + Vector2(0.0, dr - 3.0), sp + Vector2(-dr, -3.0)
		]), sym_c)

		# 짧은 라벨 + 잔여 횟수
		var sh_lbl: String = str(ent["short_en"] if is_en else ent["short_ko"])
		canvas.draw_string_outline(font, sp + Vector2(-28.0, 14.0), sh_lbl, HORIZONTAL_ALIGNMENT_CENTER, 56.0, 10, 2, Color(0.01, 0.01, 0.02, 0.96 * a_vis))
		canvas.draw_string(font, sp + Vector2(-28.0, 14.0), sh_lbl, HORIZONTAL_ALIGNMENT_CENTER, 56.0, 10, Color(1.50, 1.42, 1.15, a_vis) if is_sel else Color(1.25, 1.22, 1.28, a_vis))

		# 우상단 수량 배지
		var bp: Vector2 = sp + Vector2(slot_r * 0.68, -slot_r * 0.68)
		canvas.draw_circle(bp, 9.0, Color(0.04, 0.03, 0.06, 0.98 * a_vis))
		canvas.draw_arc(bp, 9.0, 0.0, TAU, 14, rim_c, 1.4)
		canvas.draw_string(font, bp + Vector2(-8.0, 3.8), str(cnt), HORIZONTAL_ALIGNMENT_CENTER, 16.0, 10, Color(1.55, 1.44, 0.88, a_vis) if cnt > 0 else Color(0.85, 0.36, 0.36, a_vis))

	# 하단 선택 항목 상세 툴팁 카드
	var cur_e: Dictionary = arr[sel_i]
	var cname: String = str(cur_e["en"] if is_en else cur_e["ko"])
	var cdesc: String = str(cur_e["desc_en"] if is_en else cur_e["desc_ko"])
	var tip_r: Rect2 = Rect2(center.x - 160.0, center.y + rad + 26.0, 320.0, 50.0)
	canvas.draw_rect(tip_r, Color(0.05, 0.04, 0.08, 0.96 * a_vis))
	canvas.draw_rect(tip_r, Color(1.42, 1.14, 0.56, 0.94 * a_vis), false, 1.6)
	canvas.draw_string(tfont, tip_r.position + Vector2(0.0, 20.0), "%s  (%d/%d)  ·  [S / Click]" % [cname, int(cur_e["count"]), int(cur_e["max"])], HORIZONTAL_ALIGNMENT_CENTER, tip_r.size.x, 12, Color(1.55, 1.40, 0.84, a_vis))
	canvas.draw_string(font, tip_r.position + Vector2(8.0, 39.0), cdesc, HORIZONTAL_ALIGNMENT_CENTER, tip_r.size.x - 16.0, 10, Color(1.32, 1.30, 1.26, a_vis))
