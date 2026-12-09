extends RefCounted
class_name CardMenuRenderer

# 《일곱 번째 불씨》 통일된 미니멀 다크-골드 카드 UI 빌더 (무지개 테두리·개발자 숫자괄호 제거!)

static func build_card_style(is_gold_active: bool, hovered: bool, disabled: bool, secondary: bool) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	if disabled:
		sb.bg_color = Color(0.048, 0.044, 0.062, 0.78)
		sb.border_color = Color(0.26, 0.24, 0.32, 0.55)
	elif hovered:
		sb.bg_color = Color(0.14, 0.11, 0.08, 0.98)
		sb.border_color = Color(0.98, 0.82, 0.38, 1.0)
	elif is_gold_active and not secondary:
		sb.bg_color = Color(0.078, 0.068, 0.092, 0.96)
		sb.border_color = Color(0.68, 0.54, 0.28, 0.84)
	else:
		sb.bg_color = Color(0.060, 0.055, 0.078, 0.92)
		sb.border_color = Color(0.38, 0.34, 0.42, 0.68)
	sb.border_width_left = 3 if (hovered or (is_gold_active and not disabled)) else 1
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb

static func strip_num_prefix(s: String) -> String:
	var t: String = s.strip_edges()
	if t.begins_with("["):
		var close_i: int = t.find("]")
		if close_i > 1 and close_i <= 4:
			var inner: String = t.substr(1, close_i - 1)
			if inner.is_valid_int():
				return t.substr(close_i + 1).strip_edges()
	return t

static func format_card_text(raw_text: String) -> Dictionary:
	var cleaned: String = strip_num_prefix(raw_text)
	var split_pos: int = cleaned.find("—")
	if split_pos < 0:
		split_pos = cleaned.find(" - ")
	if split_pos >= 0:
		var head: String = cleaned.substr(0, split_pos).strip_edges()
		var tail: String = cleaned.substr(split_pos + (1 if cleaned.substr(split_pos, 1) == "—" else 3)).strip_edges()
		return {"title": head, "detail": tail}
	return {"title": cleaned, "detail": ""}

static func populate_cards(parent_box: VBoxContainer, items: Array[Dictionary], skill_icons: Dictionary, ui_font: Font, on_click_idx: Callable, _preview_lbl: Label = null) -> void:
	for child: Node in parent_box.get_children():
		child.queue_free()
	if items.is_empty():
		return

	var use_two_cols: bool = items.size() >= 4
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2 if use_two_cols else 1
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	parent_box.add_child(grid)

	var card_w: float = 382.0 if use_two_cols else 774.0
	var card_h: float = 58.0 if items.size() <= 8 else 50.0

	for i: int in range(items.size()):
		var it: Dictionary = items[i]
		var parsed: Dictionary = format_card_text(str(it.get("text", "")))
		var head_t: String = str(parsed["title"])
		var detail_t: String = str(parsed["detail"])
		var is_sec: bool = bool(it.get("secondary", false))
		var is_dis: bool = bool(it.get("disabled", false))

		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(card_w, card_h)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.clip_text = true
		btn.disabled = is_dis
		btn.text = head_t if detail_t == "" else (head_t + "\n" + detail_t)

		var ic_key: String = str(it.get("icon", ""))
		if ic_key != "" and skill_icons.has(ic_key):
			btn.icon = skill_icons[ic_key] as Texture2D
			btn.expand_icon = true

		if ui_font != null:
			btn.add_theme_font_override("font", ui_font)
		btn.add_theme_font_size_override("font_size", 12 if use_two_cols else 13)
		btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.84) if not is_sec else Color(0.76, 0.76, 0.82))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 0.94, 0.68))
		btn.add_theme_color_override("font_disabled_color", Color(0.46, 0.45, 0.52))
		btn.add_theme_stylebox_override("normal", build_card_style(not is_sec, false, is_dis, is_sec))
		btn.add_theme_stylebox_override("hover", build_card_style(true, true, is_dis, is_sec))
		btn.add_theme_stylebox_override("pressed", build_card_style(true, true, is_dis, false))
		btn.add_theme_stylebox_override("disabled", build_card_style(false, false, true, true))

		var idx_capture: int = i
		btn.pressed.connect(func() -> void:
			on_click_idx.call(idx_capture)
		)
		grid.add_child(btn)
