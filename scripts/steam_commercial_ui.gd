extends Control
class_name SteamCommercialUI

# ==============================================================================
# 《일곱 번째 불씨 (The Seventh Ember)》 스팀 상업용 3슬롯 세이브 & 엔드게임 도감/승천 모달
# - 마우스 + 키보드 + 게임패드(D-Pad / A / B / X) 풀 네비게이션 완벽 지원
# - 한국어(KO) / 영어(EN) 실시간 전환 지원
# ==============================================================================

const SettingsManagerMod = preload("res://scripts/settings_manager.gd")

signal slot_chosen(slot_idx: int, is_new: bool)
signal closed
signal sfx_requested(key: String)
signal start_boss_rush
signal ascension_changed(new_lv: int)

var ui_font: Font = null
var title_font: Font = null
var mode_kind: String = "" # "slots" or "compendium"
var focus_idx: int = 0
var hover_idx: int = -1
var hover_del: int = -1
var hover_btn: String = ""
var comp_tab: int = 0 # 0: Bestiary/Lords, 1: Ascension & Boss Rush

const PANEL_RECT: Rect2 = Rect2(220.0, 74.0, 840.0, 572.0)

func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(1280.0, 720.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

func open_save_slots(u_font: Font, t_font: Font) -> void:
	ui_font = u_font
	title_font = t_font
	mode_kind = "slots"
	focus_idx = GameState.active_save_slot
	hover_idx = -1
	hover_del = -1
	hover_btn = ""
	visible = true
	queue_redraw()

func open_compendium(u_font: Font, t_font: Font, initial_tab: int = 0) -> void:
	ui_font = u_font
	title_font = t_font
	mode_kind = "compendium"
	comp_tab = clampi(initial_tab, 0, 1)
	focus_idx = 0
	hover_idx = -1
	hover_btn = ""
	visible = true
	queue_redraw()

func close_modal() -> void:
	visible = false
	mode_kind = ""

func _get_slot_rect(idx: int) -> Rect2:
	return Rect2(PANEL_RECT.position.x + 42.0, PANEL_RECT.position.y + 96.0 + float(idx) * 124.0, PANEL_RECT.size.x - 84.0, 108.0)

func _get_slot_del_rect(idx: int) -> Rect2:
	var sr: Rect2 = _get_slot_rect(idx)
	return Rect2(sr.position.x + sr.size.x - 102.0, sr.position.y + 34.0, 86.0, 38.0)

func _get_close_rect() -> Rect2:
	return Rect2(PANEL_RECT.position.x + PANEL_RECT.size.x - 52.0, PANEL_RECT.position.y + 18.0, 34.0, 34.0)

func _get_comp_tab_rect(idx: int) -> Rect2:
	return Rect2(PANEL_RECT.position.x + 36.0 + float(idx) * 238.0, PANEL_RECT.position.y + 68.0, 224.0, 34.0)

func _get_asc_minus_rect() -> Rect2:
	return Rect2(PANEL_RECT.position.x + 470.0, PANEL_RECT.position.y + 178.0, 44.0, 38.0)

func _get_asc_plus_rect() -> Rect2:
	return Rect2(PANEL_RECT.position.x + 686.0, PANEL_RECT.position.y + 178.0, 44.0, 38.0)

func _get_boss_rush_btn_rect() -> Rect2:
	return Rect2(PANEL_RECT.position.x + 42.0, PANEL_RECT.position.y + 356.0, PANEL_RECT.size.x - 84.0, 62.0)

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var kc: int = int((event as InputEventKey).keycode)
		if kc == KEY_ESCAPE:
			sfx_requested.emit("ui_click")
			close_modal()
			closed.emit()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		var jb: InputEventJoypadButton = event as InputEventJoypadButton
		match jb.button_index:
			JOY_BUTTON_B:
				sfx_requested.emit("ui_click")
				close_modal()
				closed.emit()
				get_viewport().set_input_as_handled()
			JOY_BUTTON_DPAD_UP:
				if mode_kind == "slots":
					focus_idx = (focus_idx + 2) % 3
					sfx_requested.emit("ui_click")
					queue_redraw()
					get_viewport().set_input_as_handled()
			JOY_BUTTON_DPAD_DOWN:
				if mode_kind == "slots":
					focus_idx = (focus_idx + 1) % 3
					sfx_requested.emit("ui_click")
					queue_redraw()
					get_viewport().set_input_as_handled()
			JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER:
				if mode_kind == "compendium":
					comp_tab = 1 - comp_tab
					sfx_requested.emit("ui_click")
					queue_redraw()
					get_viewport().set_input_as_handled()
			JOY_BUTTON_DPAD_LEFT:
				if mode_kind == "compendium" and comp_tab == 1:
					_step_ascension(-1)
					get_viewport().set_input_as_handled()
			JOY_BUTTON_DPAD_RIGHT:
				if mode_kind == "compendium" and comp_tab == 1:
					_step_ascension(1)
					get_viewport().set_input_as_handled()
			JOY_BUTTON_A:
				if mode_kind == "slots":
					_activate_slot(focus_idx)
					get_viewport().set_input_as_handled()
				elif mode_kind == "compendium" and comp_tab == 1:
					sfx_requested.emit("ui_click")
					close_modal()
					start_boss_rush.emit()
					get_viewport().set_input_as_handled()

func _activate_slot(idx: int) -> void:
	var has_s: bool = GameState.has_save_slot(idx)
	GameState.select_save_slot(idx)
	sfx_requested.emit("gem_pick" if has_s else "ui_click")
	close_modal()
	slot_chosen.emit(idx, not has_s)

func _step_ascension(delta: int) -> void:
	var next_lv: int = clampi(GameState.ng_plus_level + delta, 0, 5)
	if next_lv != GameState.ng_plus_level:
		GameState.ng_plus_level = next_lv
		GameState.save_game(true)
		ascension_changed.emit(next_lv)
		sfx_requested.emit("gem_pick")
		queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseMotion:
		var mp: Vector2 = (event as InputEventMouseMotion).position
		hover_idx = -1
		hover_del = -1
		hover_btn = ""
		if _get_close_rect().has_point(mp):
			hover_btn = "close"
		elif mode_kind == "slots":
			for si: int in range(3):
				if GameState.has_save_slot(si) and _get_slot_del_rect(si).has_point(mp):
					hover_del = si
					break
				elif _get_slot_rect(si).has_point(mp):
					hover_idx = si
					focus_idx = si
					break
		elif mode_kind == "compendium":
			if _get_comp_tab_rect(0).has_point(mp):
				hover_btn = "tab0"
			elif _get_comp_tab_rect(1).has_point(mp):
				hover_btn = "tab1"
			elif comp_tab == 1:
				if _get_asc_minus_rect().has_point(mp):
					hover_btn = "asc-"
				elif _get_asc_plus_rect().has_point(mp):
					hover_btn = "asc+"
				elif _get_boss_rush_btn_rect().has_point(mp):
					hover_btn = "rush"
		queue_redraw()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT or not mb.pressed:
			return
		var mp: Vector2 = mb.position
		if not PANEL_RECT.has_point(mp) or _get_close_rect().has_point(mp):
			sfx_requested.emit("ui_click")
			close_modal()
			closed.emit()
			return
		if mode_kind == "slots":
			for si: int in range(3):
				if GameState.has_save_slot(si) and _get_slot_del_rect(si).has_point(mp):
					GameState.delete_save_slot(si)
					sfx_requested.emit("ui_click")
					queue_redraw()
					return
				if _get_slot_rect(si).has_point(mp):
					_activate_slot(si)
					return
		elif mode_kind == "compendium":
			if _get_comp_tab_rect(0).has_point(mp):
				comp_tab = 0
				sfx_requested.emit("ui_click")
				queue_redraw()
				return
			if _get_comp_tab_rect(1).has_point(mp):
				comp_tab = 1
				sfx_requested.emit("ui_click")
				queue_redraw()
				return
			if comp_tab == 1:
				if _get_asc_minus_rect().has_point(mp):
					_step_ascension(-1)
					return
				if _get_asc_plus_rect().has_point(mp):
					_step_ascension(1)
					return
				if _get_boss_rush_btn_rect().has_point(mp):
					sfx_requested.emit("gem_pick")
					close_modal()
					start_boss_rush.emit()
					return

func _draw() -> void:
	if not visible:
		return
	var font: Font = ui_font if ui_font != null else ThemeDB.fallback_font
	var tfont: Font = title_font if title_font != null else font
	var is_en: bool = (SettingsManagerMod.language == "en")

	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.012, 0.009, 0.020, 0.82))
	draw_rect(PANEL_RECT.grow(6.0), Color(0.01, 0.008, 0.016, 0.88))
	draw_rect(PANEL_RECT, Color(0.044, 0.038, 0.062, 0.98))
	draw_rect(PANEL_RECT, Color(0.86, 0.68, 0.30, 0.96), false, 2.0)
	draw_rect(PANEL_RECT.grow(-5.0), Color(0.52, 0.42, 0.24, 0.45), false, 1.0)

	var xr: Rect2 = _get_close_rect()
	draw_rect(xr, Color(0.18, 0.12, 0.14, 0.96) if hover_btn == "close" else Color(0.08, 0.07, 0.10, 0.90))
	draw_rect(xr, Color(0.96, 0.78, 0.36, 0.92) if hover_btn == "close" else Color(0.42, 0.36, 0.30, 0.65), false, 1.2)
	draw_string(font, xr.position + Vector2(0.0, 23.0), "✕", HORIZONTAL_ALIGNMENT_CENTER, xr.size.x, 15, Color(0.94, 0.90, 0.80))

	if mode_kind == "slots":
		var hdr_s: String = "SELECT SAVE SLOT (STEAM CLOUD READY)" if is_en else "원정 기록 슬롯 선택 (3슬롯 · Steam Cloud 지원)"
		draw_string_outline(tfont, PANEL_RECT.position + Vector2(38.0, 44.0), hdr_s, HORIZONTAL_ALIGNMENT_LEFT, 720.0, 22, 4, Color(0.02, 0.01, 0.02, 0.96))
		draw_string(tfont, PANEL_RECT.position + Vector2(38.0, 44.0), hdr_s, HORIZONTAL_ALIGNMENT_LEFT, 720.0, 22, Color(1.0, 0.92, 0.62))
		draw_line(PANEL_RECT.position + Vector2(34.0, 62.0), PANEL_RECT.position + Vector2(PANEL_RECT.size.x - 34.0, 62.0), Color(0.84, 0.66, 0.28, 0.50), 1.3)

		for si: int in range(3):
			var sr: Rect2 = _get_slot_rect(si)
			var has_s: bool = GameState.has_save_slot(si)
			var is_hi: bool = (hover_idx == si or focus_idx == si)
			draw_rect(sr, Color(0.11, 0.095, 0.15, 0.98) if is_hi else Color(0.068, 0.060, 0.096, 0.94))
			draw_rect(sr, Color(1.0, 0.84, 0.36, 0.98) if is_hi else Color(0.42, 0.36, 0.48, 0.65), false, 2.0 if is_hi else 1.2)
			var s_tag: String = ("SLOT %d" if is_en else "슬롯 %d") % (si + 1)
			var cur_mark: String = ("  · ACTIVE" if is_en else "  · 현재 슬롯") if si == GameState.active_save_slot else ""
			draw_string(tfont, sr.position + Vector2(22.0, 32.0), s_tag + cur_mark, HORIZONTAL_ALIGNMENT_LEFT, 360.0, 17, Color(1.0, 0.90, 0.50) if is_hi else Color(0.86, 0.78, 0.56))
			if has_s:
				var sum_raw: String = GameState.get_slot_summary(si)
				var lm: Node = get_node_or_null("/root/LocaleManager")
				var sum_txt: String = str(lm.call("tr_ui", sum_raw)) if (lm != null and lm.has_method("tr_ui")) else sum_raw
				draw_string(font, sr.position + Vector2(22.0, 64.0), sum_txt, HORIZONTAL_ALIGNMENT_LEFT, 580.0, 15, Color(0.95, 0.94, 0.90))
				draw_string(font, sr.position + Vector2(22.0, 90.0), "Click or press A to Continue" if is_en else "클릭 또는 패드 [A]로 이어하기", HORIZONTAL_ALIGNMENT_LEFT, 420.0, 12, Color(0.58, 0.88, 0.74))
				var dr: Rect2 = _get_slot_del_rect(si)
				draw_rect(dr, Color(0.36, 0.12, 0.14, 0.96) if hover_del == si else Color(0.14, 0.08, 0.10, 0.92))
				draw_rect(dr, Color(1.0, 0.42, 0.38, 0.94) if hover_del == si else Color(0.56, 0.30, 0.32, 0.72), false, 1.3)
				draw_string(font, dr.position + Vector2(0.0, 24.0), "Delete" if is_en else "삭제", HORIZONTAL_ALIGNMENT_CENTER, dr.size.x, 12, Color(1.0, 0.80, 0.76))
			else:
				draw_string(font, sr.position + Vector2(22.0, 66.0), "Empty Slot — Start a New Expedition" if is_en else "비어 있는 슬롯 — 새 원정 시작", HORIZONTAL_ALIGNMENT_LEFT, 520.0, 15, Color(0.68, 0.68, 0.76))
		draw_string(font, PANEL_RECT.position + Vector2(42.0, PANEL_RECT.size.y - 26.0), "ESC / B : Back" if is_en else "ESC / 패드 B : 뒤로가기", HORIZONTAL_ALIGNMENT_LEFT, 420.0, 12, Color(0.68, 0.66, 0.74))
		return

	# Compendium / Ascension & Boss Rush 모달
	var chdr: String = "EXPEDITION COMPENDIUM & ENDGAME" if is_en else "원정 도감 · 심연의 승천 · 군주 연전"
	draw_string_outline(tfont, PANEL_RECT.position + Vector2(36.0, 44.0), chdr, HORIZONTAL_ALIGNMENT_LEFT, 720.0, 22, 4, Color(0.02, 0.01, 0.02, 0.96))
	draw_string(tfont, PANEL_RECT.position + Vector2(36.0, 44.0), chdr, HORIZONTAL_ALIGNMENT_LEFT, 720.0, 22, Color(1.0, 0.92, 0.62))

	var t_lbls: Array[String] = ["적 · 봉인 군주 도감", "심연의 승천 · 보스 러시"]
	if is_en:
		t_lbls = ["BESTIARY & LORDS", "ASCENSION & BOSS RUSH"]
	for ti: int in range(2):
		var tr_r: Rect2 = _get_comp_tab_rect(ti)
		var on_t: bool = (comp_tab == ti)
		draw_rect(tr_r, Color(0.24, 0.18, 0.08, 0.98) if on_t else Color(0.08, 0.07, 0.11, 0.90))
		draw_rect(tr_r, Color(1.0, 0.84, 0.38, 0.96) if on_t else Color(0.38, 0.34, 0.44, 0.62), false, 1.6 if on_t else 1.1)
		draw_string(font, tr_r.position + Vector2(0.0, 22.0), t_lbls[ti], HORIZONTAL_ALIGNMENT_CENTER, tr_r.size.x, 13, Color(1.0, 0.95, 0.74) if on_t else Color(0.70, 0.70, 0.78))

	if comp_tab == 0:
		# 5대 군주 토벌 현황 + 누적 기록 카드
		var st_y: float = PANEL_RECT.position.y + 122.0
		var rec_line: String = ("Total Slain: %d  ·  Best Combo: %d  ·  Relics: %d  ·  Stages Cleared: %d / 5" if is_en else "누적 처치: %d  ·  최고 콤보: %d  ·  유물: %d  ·  돌파 관문: %d / 5") % [
			GameState.total_kills, GameState.best_combo, GameState.collected_relics.size(), GameState.cleared_stages
		]
		draw_rect(Rect2(PANEL_RECT.position.x + 36.0, st_y, PANEL_RECT.size.x - 72.0, 42.0), Color(0.08, 0.07, 0.12, 0.94))
		draw_rect(Rect2(PANEL_RECT.position.x + 36.0, st_y, PANEL_RECT.size.x - 72.0, 42.0), Color(0.76, 0.60, 0.28, 0.62), false, 1.2)
		draw_string(font, Vector2(PANEL_RECT.position.x + 52.0, st_y + 26.0), rec_line, HORIZONTAL_ALIGNMENT_LEFT, 740.0, 13, Color(1.0, 0.92, 0.68))

		var boss_names_ko: Array[String] = ["ST1 고블린 대군주 그롬", "ST2 마안군주 리치 로드", "ST3 저주받은 다크로드", "ST4 빙결룡 프로스트 와이번", "ST5 고대 적룡왕 이그니스"]
		var boss_names_en: Array[String] = ["ST1 Goblin Warlord Grom", "ST2 Eye-Lord Lich Malakor", "ST3 Abyssal Dark Lord", "ST4 Frost Wyvern", "ST5 Ancient Dragon King Ignis"]
		for bi: int in range(5):
			var br: Rect2 = Rect2(PANEL_RECT.position.x + 36.0, st_y + 56.0 + float(bi) * 58.0, 460.0, 48.0)
			var cleared_b: bool = (GameState.cleared_stages >= bi + 1)
			draw_rect(br, Color(0.11, 0.085, 0.12, 0.96) if cleared_b else Color(0.06, 0.055, 0.085, 0.88))
			draw_rect(br, Color(0.96, 0.74, 0.30, 0.86) if cleared_b else Color(0.32, 0.30, 0.38, 0.55), false, 1.3)
			var bn: String = boss_names_en[bi] if is_en else boss_names_ko[bi]
			draw_string(font, br.position + Vector2(16.0, 30.0), bn, HORIZONTAL_ALIGNMENT_LEFT, 310.0, 14, Color(1.0, 0.94, 0.76) if cleared_b else Color(0.58, 0.58, 0.66))
			var st_badge: String = ("✦ SLAIN" if is_en else "✦ 토벌 완료") if cleared_b else ("UNCONQUERED" if is_en else "미토벌")
			draw_string(font, br.position + Vector2(332.0, 30.0), st_badge, HORIZONTAL_ALIGNMENT_RIGHT, 112.0, 12, Color(0.46, 0.96, 0.64) if cleared_b else Color(0.54, 0.50, 0.58))

		# 우측: 발견한 일반 몬스터 도감 리스트
		var mr: Rect2 = Rect2(PANEL_RECT.position.x + 514.0, st_y + 56.0, 290.0, 280.0)
		draw_rect(mr, Color(0.06, 0.055, 0.095, 0.94))
		draw_rect(mr, Color(0.54, 0.44, 0.28, 0.65), false, 1.2)
		draw_string(font, mr.position + Vector2(14.0, 26.0), "MONSTER LOG" if is_en else "발견한 몬스터 기록", HORIZONTAL_ALIGNMENT_LEFT, 260.0, 13, Color(1.0, 0.88, 0.52))
		var row_k: int = 0
		for ek_v: Variant in GameState.seen_enemies.keys():
			if row_k >= 9:
				break
			var ent: Dictionary = GameState.seen_enemies[ek_v] as Dictionary
			var ename: String = str(ent.get("name", str(ek_v)))
			var ekills: int = int(ent.get("kills", 0))
			draw_string(font, mr.position + Vector2(14.0, 54.0 + float(row_k) * 24.0), "%s" % ename, HORIZONTAL_ALIGNMENT_LEFT, 196.0, 12, Color(0.88, 0.86, 0.84))
			draw_string(font, mr.position + Vector2(210.0, 54.0 + float(row_k) * 24.0), "×%d" % ekills, HORIZONTAL_ALIGNMENT_RIGHT, 64.0, 12, Color(1.0, 0.84, 0.44))
			row_k += 1
		if row_k == 0:
			draw_string(font, mr.position + Vector2(14.0, 62.0), "Slay monsters to record." if is_en else "던전에서 적을 처치하면 기록됩니다.", HORIZONTAL_ALIGNMENT_LEFT, 262.0, 12, Color(0.60, 0.58, 0.66))
	else:
		# Tab 1: 심연의 승천 (0~5) + 보스 러시(5군주 연전) 진입!
		var asc_lv: int = clampi(GameState.ng_plus_level, 0, 5)
		var card1: Rect2 = Rect2(PANEL_RECT.position.x + 42.0, PANEL_RECT.position.y + 124.0, PANEL_RECT.size.x - 84.0, 206.0)
		draw_rect(card1, Color(0.075, 0.062, 0.105, 0.96))
		draw_rect(card1, Color(0.92, 0.46, 0.24, 0.82) if asc_lv > 0 else Color(0.56, 0.46, 0.30, 0.68), false, 1.6)
		draw_string(tfont, card1.position + Vector2(22.0, 36.0), "ABYSSAL ASCENSION (NG+)" if is_en else "심연의 승천 (고난도 엔드게임)", HORIZONTAL_ALIGNMENT_LEFT, 420.0, 18, Color(1.0, 0.84, 0.42))
		var hp_p: int = int(roundf((GameState.get_ascension_hp_mult() - 1.0) * 100.0))
		var dmg_p: int = int(roundf((GameState.get_ascension_dmg_mult() - 1.0) * 100.0))
		var gold_p: int = int(roundf((GameState.get_ascension_gold_mult() - 1.0) * 100.0))
		var asc_info: String = ("Enemy HP +%d%%  ·  Enemy ATK +%d%%  ·  Gold & Drop +%d%%" if is_en else "적 체력 +%d%%  ·  적 공격력 +%d%%  ·  골드·전설 드랍 +%d%%") % [hp_p, dmg_p, gold_p]
		draw_string(font, card1.position + Vector2(22.0, 82.0), asc_info, HORIZONTAL_ALIGNMENT_LEFT, 700.0, 14, Color(0.96, 0.88, 0.76))
		var asc_tip: String = "Higher Ascension intensifies Seal Lords and rewards greater glory." if is_en else "승천 단계가 오를수록 모든 몬스터와 5대 봉인 군주가 흉포해지며 전리품 보상이 상승합니다."
		draw_string(font, card1.position + Vector2(22.0, 124.0), asc_tip, HORIZONTAL_ALIGNMENT_LEFT, 710.0, 13, Color(0.74, 0.72, 0.80))

		var rm: Rect2 = _get_asc_minus_rect()
		var rp: Rect2 = _get_asc_plus_rect()
		draw_rect(rm, Color(0.24, 0.16, 0.10, 0.96) if hover_btn == "asc-" else Color(0.11, 0.09, 0.14, 0.94))
		draw_rect(rm, Color(1.0, 0.82, 0.36, 0.95) if hover_btn == "asc-" else Color(0.56, 0.46, 0.32, 0.78), false, 1.4)
		draw_string(tfont, rm.position + Vector2(0.0, 27.0), "−", HORIZONTAL_ALIGNMENT_CENTER, rm.size.x, 20, Color(1.0, 0.94, 0.74))
		draw_string(tfont, Vector2(rm.position.x + 52.0, rm.position.y + 27.0), ("ASCENSION %d" if is_en else "승천 %d 단계") % asc_lv, HORIZONTAL_ALIGNMENT_CENTER, 156.0, 17, Color(1.0, 0.56, 0.28) if asc_lv > 0 else Color(0.86, 0.84, 0.82))
		draw_rect(rp, Color(0.24, 0.16, 0.10, 0.96) if hover_btn == "asc+" else Color(0.11, 0.09, 0.14, 0.94))
		draw_rect(rp, Color(1.0, 0.82, 0.36, 0.95) if hover_btn == "asc+" else Color(0.56, 0.46, 0.32, 0.78), false, 1.4)
		draw_string(tfont, rp.position + Vector2(0.0, 27.0), "+", HORIZONTAL_ALIGNMENT_CENTER, rp.size.x, 20, Color(1.0, 0.94, 0.74))

		# 군주 연전 (Boss Rush) 버튼
		var rb: Rect2 = _get_boss_rush_btn_rect()
		draw_rect(rb, Color(0.34, 0.12, 0.10, 0.98) if hover_btn == "rush" else Color(0.20, 0.08, 0.09, 0.96))
		draw_rect(rb, Color(1.0, 0.78, 0.32, 0.98) if hover_btn == "rush" else Color(0.92, 0.44, 0.22, 0.88), false, 2.0)
		var br_title: String = "⚔  LAUNCH SEAL LORDS BOSS RUSH (5 LORDS GAUNTLET)" if is_en else "⚔  군주 연전 (BOSS RUSH — 5대 봉인 군주 연속 토벌) 출정!"
		draw_string(tfont, rb.position + Vector2(0.0, 38.0), br_title, HORIZONTAL_ALIGNMENT_CENTER, rb.size.x, 16, Color(1.0, 0.94, 0.68))

		var rec_br: String = ""
		if GameState.boss_rush_best_sec > 0.1:
			rec_br = ("Best Boss Rush Clear: %.1fs  (Clears: %d)" if is_en else "최고 군주 연전 클리어 기록: %.1f초  (통산 %d회 정복)") % [GameState.boss_rush_best_sec, GameState.boss_rush_clears]
		else:
			rec_br = "Defeat all 5 Seal Lords consecutively to record your speedrun time!" if is_en else "5대 봉인 군주를 연속 격파하고 최단 스피드런 기록에 도전하세요!"
		draw_string(font, Vector2(PANEL_RECT.position.x + 42.0, rb.position.y + 92.0), rec_br, HORIZONTAL_ALIGNMENT_CENTER, PANEL_RECT.size.x - 84.0, 13, Color(0.86, 0.82, 0.74))
