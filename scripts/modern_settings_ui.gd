extends Control
class_name ModernSettingsUI

# 《일곱 번째 불씨》 상업용 스팀 환경설정 UI
# - 2탭 구성: [일반 설정 / GENERAL] + [키 설정 / KEYBINDS]
# - 마우스 + 키보드 + 게임패드(D-Pad / LB·RB / A·B) 풀 네비게이션 완벽 지원!

const SettingsManagerMod = preload("res://scripts/settings_manager.gd")
const AchievementI18nMod = preload("res://scripts/achievement_i18n.gd")

signal closed
signal open_achievements
signal sfx_requested(key: String)
signal language_changed(new_lang: String)

var ui_font: Font = null
var title_font: Font = null
var active_tab: int = 0 # 0: General, 1: Keybinds
var hover_row: int = -1
var focus_row: int = 0
var hover_btn: String = ""
var dragging_slider: String = ""
var listening_action: String = "" # 키 리바인딩 대기 중인 액션 ID

const PANEL_RECT: Rect2 = Rect2(260.0, 74.0, 760.0, 572.0)
const TAB_Y: float = 144.0
const ROW_Y0: float = 192.0
const ROW_H: float = 46.0
const CTRL_X: float = 656.0
const CTRL_W: float = 324.0

func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(1280.0, 720.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

func open_panel(u_font: Font, t_font: Font) -> void:
	ui_font = u_font
	title_font = t_font
	hover_row = -1
	focus_row = 0
	hover_btn = ""
	dragging_slider = ""
	listening_action = ""
	visible = true
	queue_redraw()

func close_panel() -> void:
	dragging_slider = ""
	listening_action = ""
	visible = false

func _get_tab_rect(idx: int) -> Rect2:
	var tw: float = 192.0
	return Rect2(PANEL_RECT.position.x + 36.0 + float(idx) * (tw + 10.0), TAB_Y, tw, 34.0)

func _get_slider_rect(row_idx: int) -> Rect2:
	var ry: float = ROW_Y0 + float(row_idx) * ROW_H
	return Rect2(CTRL_X + 6.0, ry + 17.0, 246.0, 12.0)

func _get_switch_rect(row_idx: int) -> Rect2:
	var ry: float = ROW_Y0 + float(row_idx) * ROW_H
	return Rect2(CTRL_X + CTRL_W - 76.0, ry + 10.0, 68.0, 26.0)

func _get_seg_rect(row_idx: int, seg_idx: int, seg_count: int) -> Rect2:
	var ry: float = ROW_Y0 + float(row_idx) * ROW_H
	var gap: float = 6.0
	var sw: float = (CTRL_W - gap * float(seg_count - 1)) / float(seg_count)
	return Rect2(CTRL_X + float(seg_idx) * (sw + gap), ry + 8.0, sw, 30.0)

func _get_keybind_cell_rect(idx: int) -> Rect2:
	var col: int = idx % 2
	var row: int = int(floor(float(idx) / 2.0))
	var cw: float = 334.0
	var ch: float = 34.0
	var cx: float = PANEL_RECT.position.x + 36.0 + float(col) * (cw + 20.0)
	var cy: float = ROW_Y0 + 2.0 + float(row) * (ch + 5.0)
	return Rect2(cx, cy, cw, ch)

func _get_ach_btn_rect() -> Rect2:
	return Rect2(PANEL_RECT.position.x + 36.0, PANEL_RECT.position.y + PANEL_RECT.size.y - 60.0, 232.0, 40.0)

func _get_reset_btn_rect() -> Rect2:
	return Rect2(PANEL_RECT.position.x + 280.0, PANEL_RECT.position.y + PANEL_RECT.size.y - 60.0, 168.0, 40.0)

func _get_done_btn_rect() -> Rect2:
	return Rect2(PANEL_RECT.position.x + PANEL_RECT.size.x - 176.0, PANEL_RECT.position.y + PANEL_RECT.size.y - 60.0, 140.0, 40.0)

func _get_close_x_rect() -> Rect2:
	return Rect2(PANEL_RECT.position.x + PANEL_RECT.size.x - 52.0, PANEL_RECT.position.y + 18.0, 34.0, 34.0)

func _apply_slider_from_x(which: String, mx: float) -> void:
	var ridx: int = 2 if which == "bgm" else 3
	var sr: Rect2 = _get_slider_rect(ridx)
	var ratio: float = clampf((mx - sr.position.x) / maxf(1.0, sr.size.x), 0.0, 1.0)
	var snapped: float = snappedf(ratio, 0.05)
	if which == "bgm":
		if absf(SettingsManagerMod.bgm_volume - snapped) > 0.001:
			SettingsManagerMod.bgm_volume = snapped
			SettingsManagerMod.apply_all(get_node_or_null("/root/BGMManager"))
			SettingsManagerMod.save_settings()
	else:
		if absf(SettingsManagerMod.sfx_volume - snapped) > 0.001:
			SettingsManagerMod.sfx_volume = snapped
			SettingsManagerMod.apply_all(get_node_or_null("/root/BGMManager"))
			SettingsManagerMod.save_settings()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# 키 리바인딩 수신 모드
	if listening_action != "":
		if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
			var ek: InputEventKey = event as InputEventKey
			var kc: int = int(ek.physical_keycode) if ek.physical_keycode != KEY_NONE else int(ek.keycode)
			if kc == KEY_ESCAPE:
				listening_action = ""
			else:
				SettingsManagerMod.set_key_bind(listening_action, kc)
				listening_action = ""
				sfx_requested.emit("gem_pick")
			get_viewport().set_input_as_handled()
			queue_redraw()
			return
		return

	# 게임패드 & 키보드 방향키 풀 네비게이션!
	if event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		var jb: InputEventJoypadButton = event as InputEventJoypadButton
		match jb.button_index:
			JOY_BUTTON_B:
				SettingsManagerMod.save_settings()
				sfx_requested.emit("ui_click")
				closed.emit()
				get_viewport().set_input_as_handled()
			JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER:
				active_tab = 1 - active_tab
				focus_row = 0
				sfx_requested.emit("ui_click")
				queue_redraw()
				get_viewport().set_input_as_handled()
			JOY_BUTTON_DPAD_UP:
				var cnt_u: int = 7 if active_tab == 0 else SettingsManagerMod.KEYBIND_ORDER.size()
				focus_row = (focus_row - 1 + cnt_u) % cnt_u
				sfx_requested.emit("ui_click")
				queue_redraw()
				get_viewport().set_input_as_handled()
			JOY_BUTTON_DPAD_DOWN:
				var cnt_d: int = 7 if active_tab == 0 else SettingsManagerMod.KEYBIND_ORDER.size()
				focus_row = (focus_row + 1) % cnt_d
				sfx_requested.emit("ui_click")
				queue_redraw()
				get_viewport().set_input_as_handled()
			JOY_BUTTON_DPAD_LEFT:
				_adjust_focused_row(-1)
				get_viewport().set_input_as_handled()
			JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_A:
				_adjust_focused_row(1)
				get_viewport().set_input_as_handled()

func _adjust_focused_row(dir: int) -> void:
	if active_tab == 1:
		var idx: int = clampi(focus_row, 0, SettingsManagerMod.KEYBIND_ORDER.size() - 1)
		listening_action = SettingsManagerMod.KEYBIND_ORDER[idx]
		sfx_requested.emit("ui_click")
		queue_redraw()
		return
	match focus_row:
		0:
			SettingsManagerMod.toggle_fullscreen()
		1:
			SettingsManagerMod.toggle_vsync()
		2:
			SettingsManagerMod.step_bgm_volume(0.1 * float(dir), get_node_or_null("/root/BGMManager"))
		3:
			SettingsManagerMod.step_sfx_volume(0.1 * float(dir))
		4:
			SettingsManagerMod.cycle_shake()
		5:
			SettingsManagerMod.toggle_language()
			language_changed.emit(SettingsManagerMod.language)
		6:
			SettingsManagerMod.gamepad_enabled = not SettingsManagerMod.gamepad_enabled
			SettingsManagerMod.save_settings()
	sfx_requested.emit("ui_click")
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if listening_action != "":
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			listening_action = ""
			queue_redraw()
		return
	if event is InputEventMouseMotion:
		var mp: Vector2 = (event as InputEventMouseMotion).position
		if dragging_slider != "":
			_apply_slider_from_x(dragging_slider, mp.x)
			return
		hover_row = -1
		if active_tab == 0:
			for i: int in range(7):
				var rr: Rect2 = Rect2(PANEL_RECT.position.x + 28.0, ROW_Y0 + float(i) * ROW_H, PANEL_RECT.size.x - 56.0, ROW_H)
				if rr.has_point(mp):
					hover_row = i
					focus_row = i
					break
		else:
			for ki: int in range(SettingsManagerMod.KEYBIND_ORDER.size()):
				if _get_keybind_cell_rect(ki).has_point(mp):
					hover_row = ki
					focus_row = ki
					break
		hover_btn = ""
		if _get_ach_btn_rect().has_point(mp):
			hover_btn = "ach"
		elif active_tab == 1 and _get_reset_btn_rect().has_point(mp):
			hover_btn = "reset"
		elif _get_done_btn_rect().has_point(mp):
			hover_btn = "done"
		elif _get_close_x_rect().has_point(mp):
			hover_btn = "close"
		elif _get_tab_rect(0).has_point(mp):
			hover_btn = "tab0"
		elif _get_tab_rect(1).has_point(mp):
			hover_btn = "tab1"
		queue_redraw()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if not mb.pressed:
			if dragging_slider == "sfx":
				sfx_requested.emit("gem_pick")
			dragging_slider = ""
			return
		var mp: Vector2 = mb.position
		if not PANEL_RECT.has_point(mp) or _get_close_x_rect().has_point(mp) or _get_done_btn_rect().has_point(mp):
			SettingsManagerMod.save_settings()
			sfx_requested.emit("ui_click")
			closed.emit()
			return
		if _get_tab_rect(0).has_point(mp):
			active_tab = 0
			focus_row = 0
			sfx_requested.emit("ui_click")
			queue_redraw()
			return
		if _get_tab_rect(1).has_point(mp):
			active_tab = 1
			focus_row = 0
			sfx_requested.emit("ui_click")
			queue_redraw()
			return
		if _get_ach_btn_rect().has_point(mp):
			sfx_requested.emit("ui_click")
			open_achievements.emit()
			return
		if active_tab == 1:
			if _get_reset_btn_rect().has_point(mp):
				SettingsManagerMod.reset_keybinds()
				sfx_requested.emit("gem_pick")
				queue_redraw()
				return
			for ki: int in range(SettingsManagerMod.KEYBIND_ORDER.size()):
				if _get_keybind_cell_rect(ki).has_point(mp):
					listening_action = SettingsManagerMod.KEYBIND_ORDER[ki]
					sfx_requested.emit("ui_click")
					queue_redraw()
					return
			return

		# Tab 0: 일반 설정 클릭 처리
		if _get_seg_rect(0, 0, 2).has_point(mp):
			SettingsManagerMod.fullscreen = false
			SettingsManagerMod.apply_all(get_node_or_null("/root/BGMManager"))
			SettingsManagerMod.save_settings()
			sfx_requested.emit("ui_click")
			queue_redraw()
			return
		if _get_seg_rect(0, 1, 2).has_point(mp):
			SettingsManagerMod.fullscreen = true
			SettingsManagerMod.apply_all(get_node_or_null("/root/BGMManager"))
			SettingsManagerMod.save_settings()
			sfx_requested.emit("ui_click")
			queue_redraw()
			return
		if _get_switch_rect(1).grow(12.0).has_point(mp):
			SettingsManagerMod.toggle_vsync()
			sfx_requested.emit("ui_click")
			queue_redraw()
			return
		if _get_slider_rect(2).grow(14.0).has_point(mp):
			dragging_slider = "bgm"
			_apply_slider_from_x("bgm", mp.x)
			return
		if _get_slider_rect(3).grow(14.0).has_point(mp):
			dragging_slider = "sfx"
			_apply_slider_from_x("sfx", mp.x)
			return
		for si: int in range(3):
			if _get_seg_rect(4, si, 3).has_point(mp):
				var vals: Array[float] = [0.0, 0.5, 1.0]
				SettingsManagerMod.shake_scale = vals[si]
				SettingsManagerMod.save_settings()
				sfx_requested.emit("ui_click")
				queue_redraw()
				return
		if _get_seg_rect(5, 0, 2).has_point(mp):
			SettingsManagerMod.set_language("ko")
			language_changed.emit("ko")
			sfx_requested.emit("ui_click")
			queue_redraw()
			return
		if _get_seg_rect(5, 1, 2).has_point(mp):
			SettingsManagerMod.set_language("en")
			language_changed.emit("en")
			sfx_requested.emit("ui_click")
			queue_redraw()
			return
		if _get_switch_rect(6).grow(12.0).has_point(mp):
			SettingsManagerMod.gamepad_enabled = not SettingsManagerMod.gamepad_enabled
			SettingsManagerMod.save_settings()
			sfx_requested.emit("ui_click")
			queue_redraw()
			return

func _draw_segmented(font: Font, row_idx: int, labels: Array[String], active_idx: int) -> void:
	for i: int in range(labels.size()):
		var r: Rect2 = _get_seg_rect(row_idx, i, labels.size())
		var is_on: bool = (i == active_idx)
		draw_rect(r, Color(0.26, 0.20, 0.09, 0.98) if is_on else Color(0.08, 0.075, 0.11, 0.90))
		draw_rect(r, Color(0.98, 0.80, 0.36, 0.96) if is_on else Color(0.36, 0.32, 0.42, 0.65), false, 1.6 if is_on else 1.1)
		draw_string(font, r.position + Vector2(0.0, 20.0), labels[i], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 12, Color(1.0, 0.95, 0.72) if is_on else Color(0.68, 0.68, 0.76))

func _draw_switch(font: Font, row_idx: int, is_on: bool) -> void:
	var r: Rect2 = _get_switch_rect(row_idx)
	draw_rect(r, Color(0.24, 0.19, 0.09, 0.98) if is_on else Color(0.09, 0.085, 0.12, 0.94))
	draw_rect(r, Color(0.96, 0.78, 0.34, 0.94) if is_on else Color(0.36, 0.34, 0.44, 0.72), false, 1.5)
	var thumb_x: float = (r.position.x + r.size.x - 23.0) if is_on else (r.position.x + 3.0)
	draw_rect(Rect2(thumb_x, r.position.y + 3.0, 20.0, 20.0), Color(1.0, 0.88, 0.44, 1.0) if is_on else Color(0.46, 0.45, 0.54, 0.95))
	var lbl_x: float = (r.position.x + 6.0) if is_on else (r.position.x + 28.0)
	draw_string(font, Vector2(lbl_x, r.position.y + 17.5), "ON" if is_on else "OFF", HORIZONTAL_ALIGNMENT_LEFT, 36.0, 10, Color(1.0, 0.92, 0.58) if is_on else Color(0.58, 0.58, 0.66))

func _draw_slider(font: Font, row_idx: int, value: float) -> void:
	var sr: Rect2 = _get_slider_rect(row_idx)
	var cy: float = sr.position.y + sr.size.y * 0.5
	draw_rect(Rect2(sr.position.x, cy - 3.0, sr.size.x, 6.0), Color(0.11, 0.10, 0.15, 0.96))
	draw_rect(Rect2(sr.position.x, cy - 3.0, sr.size.x, 6.0), Color(0.36, 0.32, 0.40, 0.70), false, 1.0)
	var fw: float = sr.size.x * clampf(value, 0.0, 1.0)
	if fw > 1.0:
		draw_rect(Rect2(sr.position.x, cy - 3.0, fw, 6.0), Color(0.95, 0.74, 0.28, 0.96))
		draw_line(Vector2(sr.position.x, cy - 1.5), Vector2(sr.position.x + fw, cy - 1.5), Color(1.0, 0.94, 0.68, 0.82), 1.4)
	var kx: float = sr.position.x + fw
	var knob: PackedVector2Array = PackedVector2Array([
		Vector2(kx, cy - 9.0), Vector2(kx + 9.0, cy), Vector2(kx, cy + 9.0), Vector2(kx - 9.0, cy)
	])
	draw_colored_polygon(knob, Color(1.0, 0.90, 0.50, 1.0))
	draw_polyline(PackedVector2Array([knob[0], knob[1], knob[2], knob[3], knob[0]]), Color(0.16, 0.10, 0.04, 0.96), 1.6)
	draw_string(font, Vector2(sr.position.x + sr.size.x + 12.0, cy + 5.0), "%d%%" % int(roundf(value * 100.0)), HORIZONTAL_ALIGNMENT_RIGHT, 52.0, 13, Color(1.0, 0.92, 0.62))

func _draw() -> void:
	if not visible:
		return
	var font: Font = ui_font if ui_font != null else ThemeDB.fallback_font
	var tfont: Font = title_font if title_font != null else font
	var is_en: bool = (SettingsManagerMod.language == "en")

	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.014, 0.011, 0.022, 0.80))
	draw_rect(PANEL_RECT.grow(6.0), Color(0.01, 0.008, 0.016, 0.88))
	draw_rect(PANEL_RECT, Color(0.046, 0.040, 0.064, 0.98))
	draw_rect(PANEL_RECT, Color(0.84, 0.66, 0.30, 0.95), false, 2.0)
	draw_rect(PANEL_RECT.grow(-5.0), Color(0.52, 0.42, 0.24, 0.45), false, 1.0)

	var top_cx: float = PANEL_RECT.position.x + PANEL_RECT.size.x * 0.5
	var top_y: float = PANEL_RECT.position.y
	var crest: PackedVector2Array = PackedVector2Array([
		Vector2(top_cx, top_y - 7.0), Vector2(top_cx + 8.0, top_y), Vector2(top_cx, top_y + 7.0), Vector2(top_cx - 8.0, top_y)
	])
	draw_colored_polygon(crest, Color(1.0, 0.84, 0.36, 0.98))

	# 헤더 & Steam 상태 뱃지
	var hdr: String = "SETTINGS" if is_en else "환경 설정"
	draw_string_outline(tfont, PANEL_RECT.position + Vector2(36.0, 44.0), hdr, HORIZONTAL_ALIGNMENT_LEFT, 360.0, 24, 4, Color(0.02, 0.01, 0.02, 0.96))
	draw_string(tfont, PANEL_RECT.position + Vector2(36.0, 44.0), hdr, HORIZONTAL_ALIGNMENT_LEFT, 360.0, 24, Color(1.0, 0.92, 0.62))
	var sb: Node = get_node_or_null("/root/SteamBridge")
	if sb != null and sb.has_method("get_status_label"):
		var st_lbl: String = str(sb.call("get_status_label", SettingsManagerMod.language))
		draw_string(font, PANEL_RECT.position + Vector2(340.0, 40.0), st_lbl, HORIZONTAL_ALIGNMENT_RIGHT, 345.0, 11, Color(0.58, 0.86, 0.72, 0.88))
	draw_line(PANEL_RECT.position + Vector2(32.0, 58.0), PANEL_RECT.position + Vector2(PANEL_RECT.size.x - 32.0, 58.0), Color(0.82, 0.64, 0.28, 0.48), 1.3)

	var xr: Rect2 = _get_close_x_rect()
	draw_rect(xr, Color(0.16, 0.12, 0.14, 0.95) if hover_btn == "close" else Color(0.08, 0.07, 0.10, 0.90))
	draw_rect(xr, Color(0.96, 0.78, 0.36, 0.90) if hover_btn == "close" else Color(0.42, 0.36, 0.30, 0.65), false, 1.2)
	draw_string(font, xr.position + Vector2(0.0, 23.0), "✕", HORIZONTAL_ALIGNMENT_CENTER, xr.size.x, 15, Color(0.94, 0.90, 0.80))

	# 2탭 전환 바 ([일반 설정] | [키 설정])
	var tab_names: Array[String] = ["일반 설정", "키 설정 (리바인딩)"]
	if is_en:
		tab_names = ["GENERAL", "KEYBINDS"]
	for ti: int in range(2):
		var tr_r: Rect2 = _get_tab_rect(ti)
		var is_t_on: bool = (active_tab == ti)
		draw_rect(tr_r, Color(0.24, 0.18, 0.08, 0.98) if is_t_on else Color(0.08, 0.07, 0.11, 0.90))
		draw_rect(tr_r, Color(1.0, 0.84, 0.38, 0.96) if is_t_on else Color(0.38, 0.34, 0.44, 0.62), false, 1.7 if is_t_on else 1.1)
		draw_string(font, tr_r.position + Vector2(0.0, 22.0), tab_names[ti], HORIZONTAL_ALIGNMENT_CENTER, tr_r.size.x, 13, Color(1.0, 0.95, 0.74) if is_t_on else Color(0.70, 0.70, 0.78))
	draw_string(font, Vector2(PANEL_RECT.position.x + 448.0, TAB_Y + 22.0), "LB / RB  Tab" if is_en else "패드 LB / RB 탭 전환", HORIZONTAL_ALIGNMENT_RIGHT, 276.0, 11, Color(0.62, 0.60, 0.68, 0.80))

	if active_tab == 0:
		var row_labels: Array[String] = ["화면 모드", "수직 동기화", "배경음악", "효과음", "화면 흔들림", "언어 (Language)", "컨트롤러"]
		if is_en:
			row_labels = ["Display Mode", "V-Sync", "Music Volume", "SFX Volume", "Screen Shake", "Language", "Controller"]
		for i: int in range(row_labels.size()):
			var ry: float = ROW_Y0 + float(i) * ROW_H
			var rr: Rect2 = Rect2(PANEL_RECT.position.x + 28.0, ry, PANEL_RECT.size.x - 56.0, ROW_H)
			if hover_row == i or focus_row == i:
				draw_rect(rr, Color(0.95, 0.76, 0.32, 0.08))
			if i > 0:
				draw_line(Vector2(rr.position.x + 8.0, ry), Vector2(rr.position.x + rr.size.x - 8.0, ry), Color(0.35, 0.30, 0.40, 0.35), 1.0)
			draw_string(font, Vector2(rr.position.x + 14.0, ry + 29.0), row_labels[i], HORIZONTAL_ALIGNMENT_LEFT, 260.0, 15, Color(0.98, 0.95, 0.88) if (hover_row == i or focus_row == i) else Color(0.86, 0.84, 0.82))

		var disp_opts: Array[String] = ["창모드", "전체화면"]
		if is_en:
			disp_opts = ["Windowed", "Fullscreen"]
		_draw_segmented(font, 0, disp_opts, 1 if SettingsManagerMod.fullscreen else 0)
		_draw_switch(font, 1, SettingsManagerMod.vsync_enabled)
		_draw_slider(font, 2, SettingsManagerMod.bgm_volume)
		_draw_slider(font, 3, SettingsManagerMod.sfx_volume)
		var sh_idx: int = 0 if SettingsManagerMod.shake_scale <= 0.05 else (1 if SettingsManagerMod.shake_scale < 0.75 else 2)
		var sh_opts: Array[String] = ["끄기", "약하게", "강하게"]
		if is_en:
			sh_opts = ["Off", "Mild", "Full"]
		_draw_segmented(font, 4, sh_opts, sh_idx)
		var lang_opts: Array[String] = ["한국어", "English"]
		_draw_segmented(font, 5, lang_opts, 1 if SettingsManagerMod.language == "en" else 0)
		_draw_switch(font, 6, SettingsManagerMod.gamepad_enabled)
		var has_pad: bool = not Input.get_connected_joypads().is_empty()
		var pad_dot_p: Vector2 = Vector2(CTRL_X + 12.0, ROW_Y0 + 6.0 * ROW_H + 23.0)
		draw_circle(pad_dot_p, 4.5, Color(0.38, 0.96, 0.56) if has_pad else Color(0.46, 0.45, 0.54))
		var pad_txt: String = ("Connected" if has_pad else "Not Connected") if is_en else ("연결됨" if has_pad else "미연결")
		draw_string(font, pad_dot_p + Vector2(12.0, 4.5), pad_txt, HORIZONTAL_ALIGNMENT_LEFT, 160.0, 12, Color(0.68, 0.94, 0.74) if has_pad else Color(0.62, 0.62, 0.70))
	else:
		# Tab 1: 11종 커스텀 키 리바인딩 2열 카드 그리드
		for ki: int in range(SettingsManagerMod.KEYBIND_ORDER.size()):
			var act_id: String = SettingsManagerMod.KEYBIND_ORDER[ki]
			var cr: Rect2 = _get_keybind_cell_rect(ki)
			var is_wait: bool = (listening_action == act_id)
			var is_hi: bool = (hover_row == ki or focus_row == ki)
			draw_rect(cr, Color(0.28, 0.14, 0.08, 0.96) if is_wait else (Color(0.11, 0.10, 0.15, 0.96) if is_hi else Color(0.07, 0.065, 0.10, 0.92)))
			draw_rect(cr, Color(1.0, 0.62, 0.24, 0.98) if is_wait else (Color(0.96, 0.78, 0.34, 0.90) if is_hi else Color(0.34, 0.30, 0.42, 0.58)), false, 1.6 if (is_wait or is_hi) else 1.1)
			var lbl_map: Dictionary = SettingsManagerMod.KEYBIND_LABELS_EN if is_en else SettingsManagerMod.KEYBIND_LABELS_KO
			var act_lbl: String = str(lbl_map.get(act_id, act_id))
			draw_string(font, cr.position + Vector2(12.0, 22.0), act_lbl, HORIZONTAL_ALIGNMENT_LEFT, 220.0, 12, Color(0.96, 0.94, 0.88))
			var k_rect: Rect2 = Rect2(cr.position.x + cr.size.x - 92.0, cr.position.y + 4.0, 82.0, 26.0)
			draw_rect(k_rect, Color(0.36, 0.18, 0.08, 0.98) if is_wait else Color(0.16, 0.14, 0.20, 0.98))
			draw_rect(k_rect, Color(1.0, 0.86, 0.40, 0.98) if is_wait else Color(0.66, 0.56, 0.34, 0.84), false, 1.4)
			var k_txt: String = ("PRESS..." if is_en else "입력...") if is_wait else SettingsManagerMod.get_key_label(act_id)
			draw_string(font, k_rect.position + Vector2(0.0, 17.5), k_txt, HORIZONTAL_ALIGNMENT_CENTER, k_rect.size.x, 11, Color(1.0, 0.94, 0.52) if is_wait else Color(1.0, 0.95, 0.82))

	# 하단 액션 바
	draw_line(PANEL_RECT.position + Vector2(32.0, PANEL_RECT.size.y - 74.0), PANEL_RECT.position + Vector2(PANEL_RECT.size.x - 32.0, PANEL_RECT.size.y - 74.0), Color(0.82, 0.64, 0.28, 0.40), 1.2)
	var ar: Rect2 = _get_ach_btn_rect()
	draw_rect(ar, Color(0.16, 0.13, 0.08, 0.96) if hover_btn == "ach" else Color(0.08, 0.075, 0.11, 0.92))
	draw_rect(ar, Color(0.98, 0.82, 0.36, 0.96) if hover_btn == "ach" else Color(0.66, 0.52, 0.28, 0.78), false, 1.5)
	var ach_lbl: String = ("🏆 Achievements  %d / %d" if is_en else "🏆 도전과제  %d / %d") % [AchievementI18nMod.get_unlocked_count(), AchievementI18nMod.get_total_count()]
	draw_string(font, ar.position + Vector2(0.0, 26.0), ach_lbl, HORIZONTAL_ALIGNMENT_CENTER, ar.size.x, 13, Color(1.0, 0.92, 0.58))

	if active_tab == 1:
		var rr_b: Rect2 = _get_reset_btn_rect()
		draw_rect(rr_b, Color(0.24, 0.12, 0.12, 0.96) if hover_btn == "reset" else Color(0.10, 0.08, 0.12, 0.92))
		draw_rect(rr_b, Color(0.95, 0.44, 0.34, 0.92) if hover_btn == "reset" else Color(0.54, 0.34, 0.36, 0.74), false, 1.4)
		draw_string(font, rr_b.position + Vector2(0.0, 26.0), "Reset Defaults" if is_en else "기본 키 복원", HORIZONTAL_ALIGNMENT_CENTER, rr_b.size.x, 13, Color(0.98, 0.82, 0.76))

	var dr: Rect2 = _get_done_btn_rect()
	draw_rect(dr, Color(0.32, 0.23, 0.09, 0.98) if hover_btn == "done" else Color(0.20, 0.15, 0.07, 0.96))
	draw_rect(dr, Color(1.0, 0.86, 0.40, 1.0) if hover_btn == "done" else Color(0.84, 0.66, 0.30, 0.90), false, 1.8)
	draw_string(font, dr.position + Vector2(0.0, 26.0), "Done" if is_en else "완료", HORIZONTAL_ALIGNMENT_CENTER, dr.size.x, 14, Color(1.0, 0.96, 0.78))
