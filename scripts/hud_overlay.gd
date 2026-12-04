extends Control

const VisualPipelineMod = preload("res://scripts/visual_pipeline.gd")

var hp_ratio: float = 1.0
var hp_trail_ratio: float = 1.0
var hp_cur: int = 180
var hp_max: int = 180
var stamina_ratio: float = 1.0
var holy_ratio: float = 0.0
var hero_name: String = "성기사 레온"
var hero_level: int = 1
var hero_accent: Color = Color(1.0, 0.86, 0.42)

var potions: int = 3
var max_potions: int = 3
var gold: int = 120
var q_cd: float = 0.0
var q_max_cd: float = 5.5
var dash_cd: float = 0.0
var dash_max_cd: float = 0.42
var is_guarding: bool = false
var parry_active: bool = false
var guard_flash: float = 0.0
var location_text: String = "여명의 선술집 · ST1"
var pulse_clock: float = 0.0
var combo_hits: int = 0
var combo_dmg: int = 0
var combo_ratio: float = 0.0
var combo_pop: float = 0.0
var ritual_badges: Array[Dictionary] = []
var shrine_text: String = ""
var shrine_ratio: float = 0.0
var shrine_col: Color = Color(1.0, 0.78, 0.25)
var banner_text: String = ""
var banner_sub: String = ""
var banner_alpha: float = 0.0
var banner_col: Color = Color(1.0, 0.88, 0.45)
var diablo_map_open: bool = false
var diablo_map_rooms: Array[Dictionary] = []
var diablo_map_cur: int = 0
var diablo_map_secret: bool = false
var diablo_map_bought: bool = false
var diablo_map_shortcut: bool = false
var diablo_map_stage_title: String = ""
var corner_map_open: bool = false
var xp_ratio: float = 0.0
var auto_slots: Array[Dictionary] = []
var objective_title: String = ""
var objective_detail: String = ""
var run_time_str: String = ""
var spirit_gauge: float = 0.0
var phantom_ratio: float = 0.0
var true_seventh: bool = false
var context_prompt: String = ""
var context_col: Color = Color(1.0, 0.86, 0.36)
var radar_data: Dictionary = {}
var map_hover_idx: int = -1
var diablo_map_env: String = ""
var diablo_map_lore: String = ""
var can_fast_travel: bool = false
var boss_intro: Dictionary = {}
var lord_mode: Dictionary = {}
var sp_avail: int = 0
var wipe_t: float = 0.0
var wipe_col: Color = Color(1.0, 0.28, 0.18)
var ui_font: Font = null
var title_font: Font = null
var icon_potion: Texture2D = null
var icon_guard: Texture2D = null
var icon_dash: Texture2D = null
var icon_q: Texture2D = null
var combat_stance: int = 0
var blood_text: String = ""
var blood_ratio: float = 0.0
var blood_col: Color = Color(1.0, 0.28, 0.28)
var link_gauge: float = 0.0
var link_dual: bool = false
var link_cutin: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var typo: Dictionary = VisualPipelineMod.create_typography()
	ui_font = typo["ui_font"] as Font
	title_font = typo["title_font"] as Font

func update_state(data: Dictionary, dt: float) -> void:
	pulse_clock += dt
	hp_cur = int(data.get("hp", 100))
	hp_max = maxi(1, int(data.get("max_hp", 100)))
	hp_ratio = clampf(float(hp_cur) / float(hp_max), 0.0, 1.0)
	if hp_trail_ratio > hp_ratio:
		hp_trail_ratio = maxf(hp_ratio, hp_trail_ratio - dt * 0.48)
	else:
		hp_trail_ratio = hp_ratio

	stamina_ratio = clampf(float(data.get("stamina_ratio", 1.0)), 0.0, 1.0)
	holy_ratio = clampf(float(data.get("holy_ratio", 0.0)), 0.0, 1.0)
	hero_name = str(data.get("hero_name", "성기사 레온"))
	hero_level = int(data.get("level", 1))
	sp_avail = int(data.get("sp", 0))
	hero_accent = data.get("accent", Color(1.0, 0.86, 0.42)) as Color
	potions = int(data.get("potions", 3))
	max_potions = maxi(1, int(data.get("max_potions", 3)))
	gold = int(data.get("gold", 0))
	q_cd = maxf(0.0, float(data.get("q_cd", 0.0)))
	q_max_cd = maxf(0.1, float(data.get("q_max_cd", 5.5)))
	dash_cd = maxf(0.0, float(data.get("dash_cd", 0.0)))
	dash_max_cd = maxf(0.1, float(data.get("dash_max_cd", 0.42)))
	is_guarding = bool(data.get("is_guarding", false))
	parry_active = bool(data.get("parry_active", false))
	guard_flash = clampf(float(data.get("guard_flash", 0.0)), 0.0, 1.0)
	var ip_v: Variant = data.get("icon_potion", null)
	if ip_v is Texture2D:
		icon_potion = ip_v as Texture2D
	var ig_v: Variant = data.get("icon_guard", null)
	if ig_v is Texture2D:
		icon_guard = ig_v as Texture2D
	var id_v: Variant = data.get("icon_dash", null)
	if id_v is Texture2D:
		icon_dash = id_v as Texture2D
	var iq_v: Variant = data.get("icon_q", null)
	if iq_v is Texture2D:
		icon_q = iq_v as Texture2D
	location_text = str(data.get("location", ""))
	combo_hits = int(data.get("combo_hits", 0))
	combo_dmg = int(data.get("combo_dmg", 0))
	combo_ratio = clampf(float(data.get("combo_ratio", 0.0)), 0.0, 1.0)
	combo_pop = maxf(0.0, float(data.get("combo_pop", 0.0)))
	ritual_badges.clear()
	var rb_v: Variant = data.get("ritual_badges", [])
	if rb_v is Array:
		for item_v: Variant in (rb_v as Array):
			if item_v is Dictionary:
				ritual_badges.append(item_v as Dictionary)
	shrine_text = str(data.get("shrine_text", ""))
	shrine_ratio = clampf(float(data.get("shrine_ratio", 0.0)), 0.0, 1.0)
	shrine_col = data.get("shrine_col", Color(1.0, 0.78, 0.25)) as Color
	banner_text = str(data.get("banner_text", ""))
	banner_sub = str(data.get("banner_sub", ""))
	banner_alpha = clampf(float(data.get("banner_alpha", 0.0)), 0.0, 1.0)
	banner_col = data.get("banner_col", Color(1.0, 0.88, 0.45)) as Color
	diablo_map_open = bool(data.get("diablo_map_open", false))
	corner_map_open = bool(data.get("corner_map_open", false))
	diablo_map_cur = int(data.get("diablo_map_cur", 0))
	diablo_map_secret = bool(data.get("diablo_map_secret", false))
	diablo_map_bought = bool(data.get("diablo_map_bought", false))
	diablo_map_shortcut = bool(data.get("diablo_map_shortcut", false))
	diablo_map_stage_title = str(data.get("diablo_map_stage_title", ""))
	xp_ratio = clampf(float(data.get("xp_ratio", 0.0)), 0.0, 1.0)
	objective_title = str(data.get("objective_title", ""))
	objective_detail = str(data.get("objective_detail", ""))
	run_time_str = str(data.get("run_time_str", ""))
	spirit_gauge = clampf(float(data.get("spirit_gauge", 0.0)), 0.0, 7.0)
	phantom_ratio = clampf(float(data.get("phantom_ratio", 0.0)), 0.0, 1.0)
	true_seventh = bool(data.get("true_seventh", false))
	context_prompt = str(data.get("context_prompt", ""))
	context_col = data.get("context_col", Color(1.0, 0.86, 0.36)) as Color
	var rd_v: Variant = data.get("radar_data", {})
	if rd_v is Dictionary:
		radar_data = rd_v as Dictionary
	else:
		radar_data = {}
	map_hover_idx = int(data.get("map_hover_idx", -1))
	diablo_map_env = str(data.get("diablo_map_env", ""))
	diablo_map_lore = str(data.get("diablo_map_lore", ""))
	can_fast_travel = bool(data.get("can_fast_travel", false))
	var bi_v: Variant = data.get("boss_intro", {})
	if bi_v is Dictionary:
		boss_intro = bi_v as Dictionary
	else:
		boss_intro = {}
	var lm_v: Variant = data.get("lord_mode", {})
	if lm_v is Dictionary:
		lord_mode = lm_v as Dictionary
	else:
		lord_mode = {}
	wipe_t = clampf(float(data.get("wipe_t", 0.0)), 0.0, 1.0)
	wipe_col = data.get("wipe_col", Color(1.0, 0.28, 0.18)) as Color
	combat_stance = int(data.get("combat_stance", 0))
	blood_text = str(data.get("blood_text", ""))
	blood_ratio = clampf(float(data.get("blood_ratio", 0.0)), 0.0, 1.0)
	blood_col = data.get("blood_col", Color(1.0, 0.28, 0.28)) as Color
	link_gauge = clampf(float(data.get("link_gauge", 0.0)), 0.0, 100.0)
	link_dual = bool(data.get("link_dual", false))
	var lc_v: Variant = data.get("link_cutin", {})
	if lc_v is Dictionary:
		link_cutin = lc_v as Dictionary
	else:
		link_cutin = {}
	auto_slots.clear()
	var as_v: Variant = data.get("auto_slots", [])
	if as_v is Array:
		for s_v: Variant in (as_v as Array):
			if s_v is Dictionary:
				auto_slots.append(s_v as Dictionary)
	diablo_map_rooms.clear()
	var dm_v: Variant = data.get("diablo_map_rooms", [])
	if dm_v is Array:
		for rm_v: Variant in (dm_v as Array):
			if rm_v is Dictionary:
				diablo_map_rooms.append(rm_v as Dictionary)
	queue_redraw()

func _draw() -> void:
	var font: Font = ui_font if ui_font != null else ThemeDB.fallback_font
	var tfont: Font = title_font if title_font != null else font
	# 2D 카잔 미니멀 다크 액션 HUD (뱀서류 좌측 자동스킬·우상단 레이더/목적지 스포일러 제거!)
	_draw_top_left_bars(font)
	_draw_shrine_buff_bar(font)
	_draw_bottom_left_slots(font)
	_draw_khazan_spirit_orbs(font)
	_draw_top_right_badges(font)
	_draw_combo_counter(font)
	_draw_diablo_automap(font)
	_draw_lord_boss_bar(tfont, font)
	_draw_elden_banner(tfont)
	_draw_link_burst_cutin(tfont, font)
	_draw_boss_intro_cutin(tfont)
	_draw_screen_wipe()

func _draw_link_burst_cutin(tfont: Font, font: Font) -> void:
	# 메타포: 리판타지오 × 그랑블루 리링크 스타일 대각선 영웅 포트레이트 오의 컷인!
	if not bool(link_cutin.get("active", false)):
		return
	var prog: float = clampf(float(link_cutin.get("prog", 0.0)), 0.0, 1.0)
	var ease_in: float = 1.0 - pow(1.0 - clampf(prog / 0.24, 0.0, 1.0), 3.0)
	var fade_out: float = clampf((1.0 - prog) / 0.22, 0.0, 1.0)
	var alpha: float = minf(ease_in, fade_out)
	var hcol: Color = link_cutin.get("hero_col", Color(1.0, 0.84, 0.36)) as Color
	var is_dual: bool = bool(link_cutin.get("dual", false))
	var slide_x: float = lerpf(-380.0, 0.0, ease_in)

	# 어두운 시네마틱 암전 + 대각선 사선 배너
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.015, 0.012, 0.028, 0.48 * alpha))
	var band: PackedVector2Array = PackedVector2Array([
		Vector2(0.0, 224.0), Vector2(1280.0, 186.0),
		Vector2(1280.0, 396.0), Vector2(0.0, 434.0)
	])
	draw_colored_polygon(band, Color(0.04, 0.025, 0.06, 0.94 * alpha))
	# 메타포 스타일 선명한 사선 스트라이프 액센트
	var accent_strip: PackedVector2Array = PackedVector2Array([
		Vector2(0.0, 214.0), Vector2(1280.0, 176.0),
		Vector2(1280.0, 186.0), Vector2(0.0, 224.0)
	])
	draw_colored_polygon(accent_strip, Color(1.0, 0.84, 0.30, 0.96 * alpha) if is_dual else Color(hcol.r, hcol.g, hcol.b, 0.95 * alpha))
	var bot_strip: PackedVector2Array = PackedVector2Array([
		Vector2(0.0, 434.0), Vector2(1280.0, 396.0),
		Vector2(1280.0, 405.0), Vector2(0.0, 443.0)
	])
	draw_colored_polygon(bot_strip, Color(1.0, 0.30, 0.22, 0.94 * alpha))

	# 슬라이드 인 영웅 고해상도 초상화
	var htex: Texture2D = link_cutin.get("hero_tex", null) as Texture2D
	if htex != null:
		var pr: Rect2 = Rect2(104.0 + slide_x, 198.0, 210.0, 228.0)
		draw_rect(pr.grow(4.0), Color(1.0, 0.88, 0.38, 0.95 * alpha))
		draw_texture_rect(htex, pr, false, Color(1.0, 1.0, 1.0, alpha))

	# 오의 타이틀 & 영웅 콜아웃
	var tx_c: float = 352.0 - slide_x * 0.45
	var sub_c: String = "DUAL CHAIN BURST · 도란 협공 오의!" if is_dual else "GRANBLUE LINK BURST · 5연타 오의 해방!"
	draw_string(font, Vector2(tx_c, 268.0), sub_c, HORIZONTAL_ALIGNMENT_LEFT, 860.0, 15, Color(1.0, 0.86, 0.38, alpha))
	var ttl_c: String = str(link_cutin.get("title", "✦ LINK BURST"))
	draw_string_outline(tfont, Vector2(tx_c, 326.0), ttl_c, HORIZONTAL_ALIGNMENT_LEFT, 880.0, 32, 5, Color(0.02, 0.01, 0.03, 0.96 * alpha))
	draw_string(tfont, Vector2(tx_c, 326.0), ttl_c, HORIZONTAL_ALIGNMENT_LEFT, 880.0, 32, Color(1.0, 0.96, 0.82, alpha))
	draw_string(font, Vector2(tx_c, 366.0), str(link_cutin.get("hero_name", "영웅")) + "  ·  모든 불씨를 한 점에 집중한다!", HORIZONTAL_ALIGNMENT_LEFT, 840.0, 14, Color(hcol.r, hcol.g, hcol.b, alpha))

func _draw_lord_boss_bar(tfont: Font, font: Font) -> void:
	if not bool(lord_mode.get("active", false)):
		return
	# 《데몬즈 소울》 황금 옷 노인 역할 역전 시점: 화면 하단에 '내 캐릭터 이름의 거대 보스 체력바' 출력!
	var bname: String = str(lord_mode.get("boss_name", "👑 황금 면사포의 군주"))
	var b_hp_cur: int = int(lord_mode.get("hp_cur", hp_cur))
	var b_hp_max: int = maxi(1, int(lord_mode.get("hp_max", hp_max)))
	var b_rat: float = clampf(float(lord_mode.get("hp_ratio", hp_ratio)), 0.0, 1.0)
	var b_round: int = int(lord_mode.get("round", 1))
	var b_fog: float = float(lord_mode.get("fog_delay", 0.0))
	var b_ch: int = int(lord_mode.get("challengers", 0))
	var b_kneel: bool = bool(lord_mode.get("kneeling", false))

	# 상단 중앙 보스 소환 상태 배지
	var top_r: Rect2 = Rect2(410.0, 14.0, 460.0, 28.0)
	draw_rect(top_r, Color(0.06, 0.03, 0.05, 0.88))
	draw_rect(top_r, Color(0.96, 0.76, 0.28, 0.90), false, 1.6)
	var status_s: String = "👑 당신이 보스입니다 · 웨이브 %d · 도전자 침입 %.1fs" % [b_round, b_fog] if b_fog > 0.0 else "👑 당신이 보스입니다 · 웨이브 %d · 침입 도전자 %d명" % [b_round, b_ch]
	draw_string(font, top_r.position + Vector2(0.0, 19.0), status_s, HORIZONTAL_ALIGNMENT_CENTER, top_r.size.x, 12, Color(1.0, 0.90, 0.52))

	# 하단 중앙 거대 소울라이크 보스 체력바 (width 680px)
	var bw: float = 680.0
	var bx: float = (1280.0 - bw) * 0.5
	var by: float = 656.0
	draw_string_outline(tfont, Vector2(bx, by - 10.0), bname, HORIZONTAL_ALIGNMENT_LEFT, bw - 140.0, 18, 4, Color(0.02, 0.01, 0.02, 0.96))
	draw_string(tfont, Vector2(bx, by - 10.0), bname, HORIZONTAL_ALIGNMENT_LEFT, bw - 140.0, 18, Color(1.0, 0.92, 0.62))
	var hp_lbl: String = "%d / %d" % [b_hp_cur, b_hp_max]
	draw_string_outline(font, Vector2(bx + bw - 150.0, by - 10.0), hp_lbl, HORIZONTAL_ALIGNMENT_RIGHT, 150.0, 13, 3, Color(0.02, 0.01, 0.02, 0.95))
	draw_string(font, Vector2(bx + bw - 150.0, by - 10.0), hp_lbl, HORIZONTAL_ALIGNMENT_RIGHT, 150.0, 13, Color(1.0, 0.84, 0.56))

	var bar_r: Rect2 = Rect2(bx, by, bw, 18.0)
	draw_rect(Rect2(bar_r.position + Vector2(-4.0, -3.0), bar_r.size + Vector2(8.0, 6.0)), Color(0.03, 0.02, 0.04, 0.90))
	_draw_bar_frame(bar_r, Color(0.94, 0.72, 0.26, 0.96))
	if hp_trail_ratio > b_rat:
		draw_rect(Rect2(bar_r.position + Vector2(2.0, 2.0), Vector2((bar_r.size.x - 4.0) * hp_trail_ratio, bar_r.size.y - 4.0)), Color(0.96, 0.74, 0.24, 0.90))
	var fill_w: float = (bar_r.size.x - 4.0) * b_rat
	if fill_w > 0.5:
		draw_rect(Rect2(bar_r.position + Vector2(2.0, 2.0), Vector2(fill_w, bar_r.size.y - 4.0)), Color(0.76, 0.10, 0.14, 1.0))
		draw_rect(Rect2(bar_r.position + Vector2(2.0, 2.0), Vector2(fill_w, 5.5)), Color(1.0, 0.34, 0.26, 0.86))
	var hint_k: String = "👑 무릎 꿇고 도전자 대기 중... (WASD 이동 또는 공격 시 즉시 기립!)" if b_kneel else "[E] 무릎 꿇기 도발  ·  [ESC] 일시정지 / 귀환"
	draw_string(font, Vector2(bx, by + 34.0), hint_k, HORIZONTAL_ALIGNMENT_CENTER, bw, 11, Color(0.96, 0.86, 0.62, 0.88))

func _draw_boss_intro_cutin(font: Font) -> void:
	# 카잔 × 하데스 스타일 1.85초 사선 대치 보스 조우 컷인 (Space/클릭 즉시 스킵)
	if not bool(boss_intro.get("active", false)):
		return
	var prog: float = clampf(float(boss_intro.get("prog", 0.0)), 0.0, 1.0)
	var slide_in: float = clampf(prog / 0.22, 0.0, 1.0)
	var ease_in: float = 1.0 - pow(1.0 - slide_in, 3.0)
	var fade_out: float = clampf((1.0 - prog) / 0.18, 0.0, 1.0)
	var alpha: float = minf(ease_in, fade_out)

	# 상하 굵은 영화 레터박스 + 전체 암전
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.015, 0.01, 0.025, 0.62 * alpha))
	draw_rect(Rect2(0.0, 0.0, 1280.0, 118.0), Color(0.01, 0.008, 0.018, 0.96 * alpha))
	draw_rect(Rect2(0.0, 602.0, 1280.0, 118.0), Color(0.01, 0.008, 0.018, 0.96 * alpha))

	var hcol: Color = boss_intro.get("hero_col", Color(1.0, 0.84, 0.36)) as Color
	var lx: float = lerpf(-420.0, 0.0, ease_in)
	var rx: float = lerpf(420.0, 0.0, ease_in)

	# 좌측 사선 영웅 패널
	var lpoly: PackedVector2Array = PackedVector2Array([
		Vector2(lx, 128.0), Vector2(585.0 + lx, 128.0), Vector2(465.0 + lx, 592.0), Vector2(lx, 592.0)
	])
	draw_colored_polygon(lpoly, Color(0.04, 0.045, 0.08, 0.92 * alpha))
	var htex: Texture2D = boss_intro.get("hero_tex", null) as Texture2D
	if htex != null:
		draw_texture_rect(htex, Rect2(86.0 + lx, 162.0, 290.0, 355.0), false, Color(1.0, 1.0, 1.0, alpha))
		draw_rect(Rect2(86.0 + lx, 162.0, 290.0, 355.0), Color(hcol.r, hcol.g, hcol.b, 0.90 * alpha), false, 2.4)
	draw_string(font, Vector2(86.0 + lx, 554.0), str(boss_intro.get("hero_name", "영웅")), HORIZONTAL_ALIGNMENT_LEFT, 320.0, 22, Color(1.0, 0.94, 0.72, alpha))

	# 우측 사선 보스 군주 패널
	var rpoly: PackedVector2Array = PackedVector2Array([
		Vector2(695.0 + rx, 128.0), Vector2(1280.0 + rx, 128.0), Vector2(1280.0 + rx, 592.0), Vector2(575.0 + rx, 592.0)
	])
	draw_colored_polygon(rpoly, Color(0.11, 0.025, 0.04, 0.94 * alpha))
	var btex: Texture2D = boss_intro.get("boss_tex", null) as Texture2D
	if btex != null:
		draw_texture_rect(btex, Rect2(770.0 + rx, 152.0, 360.0, 360.0), false, Color(1.0, 0.92, 0.92, alpha))
	draw_string(font, Vector2(670.0 + rx, 536.0), str(boss_intro.get("boss_title", "심연의 군주")), HORIZONTAL_ALIGNMENT_RIGHT, 520.0, 14, Color(1.0, 0.56, 0.42, alpha))
	draw_string(font, Vector2(670.0 + rx, 570.0), str(boss_intro.get("boss_name", "군주")), HORIZONTAL_ALIGNMENT_RIGHT, 520.0, 30, Color(1.0, 0.88, 0.48, alpha))

	# 중앙 대각선 진홍 검격 분할선 & A안 고대 룬 봉인 인장 (카잔 × 엘든링 다크 시네마틱!)
	draw_line(Vector2(640.0, 124.0), Vector2(520.0, 596.0), Color(1.0, 0.18, 0.16, 0.92 * alpha), 9.0)
	draw_line(Vector2(640.0, 124.0), Vector2(520.0, 596.0), Color(1.0, 0.94, 0.72, 0.96 * alpha), 2.4)
	var seal_c: Vector2 = Vector2(580.0, 360.0)
	draw_circle(seal_c, 46.0, Color(0.04, 0.015, 0.03, 0.92 * alpha))
	draw_arc(seal_c, 46.0, pulse_clock * 1.4, pulse_clock * 1.4 + PI * 1.65, 32, Color(1.0, 0.30, 0.20, 0.94 * alpha), 2.6)
	draw_arc(seal_c, 34.0, -pulse_clock * 2.0, -pulse_clock * 2.0 + PI * 1.4, 24, Color(0.96, 0.78, 0.36, 0.88 * alpha), 1.8)
	var s_dia: PackedVector2Array = PackedVector2Array([
		seal_c + Vector2(0.0, -20.0), seal_c + Vector2(18.0, 0.0), seal_c + Vector2(0.0, 20.0), seal_c + Vector2(-18.0, 0.0)
	])
	draw_colored_polygon(s_dia, Color(0.86, 0.20, 0.18, 0.85 * alpha))
	draw_polyline(PackedVector2Array([s_dia[0], s_dia[1], s_dia[2], s_dia[3], s_dia[0]]), Color(1.0, 0.92, 0.56, 0.96 * alpha), 2.0)

	# 하단 레터박스 보스 도발 대사 & 스킵 안내 + 종료 직전 진홍 섬광 플래시
	draw_string(font, Vector2(40.0, 650.0), str(boss_intro.get("boss_line", "")), HORIZONTAL_ALIGNMENT_CENTER, 1200.0, 17, Color(1.0, 0.92, 0.78, alpha))
	draw_string(font, Vector2(40.0, 684.0), "[Space / 클릭] 즉시 전투 돌입", HORIZONTAL_ALIGNMENT_CENTER, 1200.0, 12, Color(0.76, 0.74, 0.82, 0.85 * alpha))
	if prog > 0.84:
		var fl_a: float = clampf((prog - 0.84) / 0.16, 0.0, 1.0) * (1.0 - prog) * 3.2
		draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(1.0, 0.24, 0.18, clampf(fl_a, 0.0, 0.38)))

func _draw_screen_wipe() -> void:
	if wipe_t <= 0.01:
		return
	var ease_w: float = pow(wipe_t, 1.35)
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.015, 0.010, 0.020, 0.88 * ease_w))
	var sx_w: float = lerpf(1460.0, -180.0, 1.0 - wipe_t)
	draw_line(Vector2(sx_w, 0.0), Vector2(sx_w - 260.0, 720.0), Color(wipe_col.r, wipe_col.g, wipe_col.b, 0.92 * wipe_t), 18.0 * wipe_t)
	draw_line(Vector2(sx_w, 0.0), Vector2(sx_w - 260.0, 720.0), Color(1.0, 0.96, 0.82, 0.96 * wipe_t), 4.0 * wipe_t)

func _draw_top_left_bars(font: Font) -> void:
	# 1) 통합 다크 판타지 영웅 크레스트 플레이트 (박스 난잡함 제거 — 하나의 정돈된 UI 유닛!)
	var plate: Rect2 = Rect2(14.0, 12.0, 310.0, 68.0)
	draw_rect(Rect2(plate.position + Vector2(0.0, 2.0), plate.size), Color(0.0, 0.0, 0.0, 0.56))
	draw_rect(plate, Color(0.042, 0.036, 0.062, 0.86))
	draw_line(plate.position, Vector2(plate.end.x, plate.position.y), Color(0.86, 0.68, 0.32, 0.85), 1.6)
	draw_line(Vector2(plate.position.x, plate.end.y), plate.end, Color(0.56, 0.46, 0.28, 0.45), 1.0)
	draw_line(plate.position, Vector2(plate.position.x, plate.end.y), Color(0.86, 0.68, 0.32, 0.65), 1.4)

	# 좌측 레벨 다이아몬드 문장
	var cx: float = 38.0
	var cy: float = 46.0
	var crest: PackedVector2Array = PackedVector2Array([
		Vector2(cx, cy - 18.0), Vector2(cx + 18.0, cy), Vector2(cx, cy + 18.0), Vector2(cx - 18.0, cy)
	])
	draw_colored_polygon(crest, Color(0.08, 0.06, 0.11, 0.96))
	draw_polyline(PackedVector2Array([crest[0], crest[1], crest[2], crest[3], crest[0]]), Color(0.90, 0.72, 0.32, 0.98), 1.8)
	var inner: PackedVector2Array = PackedVector2Array([
		Vector2(cx, cy - 12.5), Vector2(cx + 12.5, cy), Vector2(cx, cy + 12.5), Vector2(cx - 12.5, cy)
	])
	draw_polyline(PackedVector2Array([inner[0], inner[1], inner[2], inner[3], inner[0]]), Color(hero_accent.r, hero_accent.g, hero_accent.b, 0.55), 1.0)
	draw_string(font, Vector2(cx - 14.0, cy + 4.5), str(hero_level), HORIZONTAL_ALIGNMENT_CENTER, 28.0, 13, Color(1.0, 0.94, 0.72))

	# 상단 행: 영웅 이름 (좌) + 인라인 전투 태세 태그 (우 — 튀어나온 별도 박스 제거!)
	var bx: float = 64.0
	draw_string(font, Vector2(bx, 28.0), hero_name, HORIZONTAL_ALIGNMENT_LEFT, 150.0, 13, Color(0.98, 0.93, 0.78))
	var is_swift_h: bool = (combat_stance == 1)
	var st_c: Color = Color(0.42, 0.94, 1.0) if is_swift_h else Color(1.0, 0.68, 0.28)
	var st_txt_h: String = "질풍 [Z]" if is_swift_h else "강공 [Z]"
	draw_circle(Vector2(bx + 184.0, 23.5), 3.2, st_c)
	draw_string(font, Vector2(bx + 191.0, 28.0), st_txt_h, HORIZONTAL_ALIGNMENT_LEFT, 66.0, 11, st_c)

	# 2) 진홍색 HP 바 (광택 하이라이트 + 지연 데미지 잔상)
	var hp_rect: Rect2 = Rect2(bx, 34.0, 248.0, 15.0)
	_draw_bar_frame(hp_rect, Color(0.76, 0.58, 0.28, 0.88))
	if hp_trail_ratio > hp_ratio:
		draw_rect(Rect2(hp_rect.position + Vector2(2.0, 2.0), Vector2((hp_rect.size.x - 4.0) * hp_trail_ratio, hp_rect.size.y - 4.0)), Color(0.95, 0.72, 0.24, 0.90))
	var hp_w: float = (hp_rect.size.x - 4.0) * hp_ratio
	if hp_w > 0.5:
		draw_rect(Rect2(hp_rect.position + Vector2(2.0, 2.0), Vector2(hp_w, hp_rect.size.y - 4.0)), Color(0.72, 0.12, 0.16, 1.0))
		draw_rect(Rect2(hp_rect.position + Vector2(2.0, 2.0), Vector2(hp_w, 4.5)), Color(0.96, 0.32, 0.32, 0.85))
	draw_string(font, Vector2(hp_rect.position.x + hp_rect.size.x - 74.0, hp_rect.position.y + 11.5), "%d / %d" % [hp_cur, hp_max], HORIZONTAL_ALIGNMENT_RIGHT, 70.0, 11, Color(1.0, 0.96, 0.92, 0.94))

	# 3) 에메랄드 스태미나 바 + 성광 게이지 + 슬림 XP 라인
	var st_rect: Rect2 = Rect2(bx, 53.0, 178.0, 9.0)
	var st_border: Color = Color(1.0, 0.92, 0.50, 0.98) if parry_active else (Color(0.55, 0.86, 1.0, 0.95) if is_guarding else Color(0.46, 0.42, 0.32, 0.78))
	_draw_bar_frame(st_rect, st_border)
	var st_w: float = (st_rect.size.x - 4.0) * stamina_ratio
	if st_w > 0.5:
		draw_rect(Rect2(st_rect.position + Vector2(2.0, 2.0), Vector2(st_w, st_rect.size.y - 4.0)), Color(0.16, 0.64, 0.36, 1.0))
		draw_rect(Rect2(st_rect.position + Vector2(2.0, 2.0), Vector2(st_w, 2.2)), Color(0.46, 0.92, 0.58, 0.85))

	# 성광 게이지 미니바 (스태미나 우측 정렬)
	var holy_rect: Rect2 = Rect2(bx + 184.0, 53.0, 64.0, 9.0)
	_draw_bar_frame(holy_rect, Color(0.68, 0.54, 0.26, 0.78))
	var holy_w: float = (holy_rect.size.x - 4.0) * holy_ratio
	if holy_w > 0.5:
		var h_glow: float = 0.86 + sin(pulse_clock * 7.0) * 0.14 if holy_ratio > 0.7 else 1.0
		draw_rect(Rect2(holy_rect.position + Vector2(2.0, 2.0), Vector2(holy_w, holy_rect.size.y - 4.0)), Color(1.0, 0.82 * h_glow, 0.28, 0.96))

	# 하단 슬림 XP 헤어라인
	var xp_r: Rect2 = Rect2(bx, 67.0, 248.0, 3.0)
	draw_rect(xp_r, Color(0.08, 0.06, 0.12, 0.85))
	if xp_ratio > 0.0:
		draw_rect(Rect2(xp_r.position, Vector2(xp_r.size.x * xp_ratio, 3.0)), Color(0.92, 0.62, 0.28, 0.92))

	# 4) 하단 미니멀 상태 칩 (필요 시에만 깔끔한 1줄 반투명 필로 표시!)
	var next_y_tl: float = 84.0
	if sp_avail > 0:
		var sp_p: float = 0.72 + sin(pulse_clock * 5.0) * 0.28
		var sp_r: Rect2 = Rect2(14.0, next_y_tl, 132.0, 19.0)
		draw_rect(sp_r, Color(0.08, 0.05, 0.04, 0.78))
		draw_line(sp_r.position, Vector2(sp_r.position.x, sp_r.end.y), Color(1.0, 0.82, 0.32, 0.72 + 0.28 * sp_p), 2.5)
		draw_string(font, sp_r.position + Vector2(9.0, 13.5), "✦ SP %d  ·  [U] 수련" % sp_avail, HORIZONTAL_ALIGNMENT_LEFT, 120.0, 10, Color(1.0, 0.92, 0.56))
		next_y_tl += 22.0
	if blood_text != "" and blood_ratio > 0.0:
		var bl_r: Rect2 = Rect2(14.0, next_y_tl, 236.0, 19.0)
		draw_rect(bl_r, Color(0.06, 0.025, 0.04, 0.80))
		draw_rect(Rect2(bl_r.position.x, bl_r.end.y - 2.5, bl_r.size.x * blood_ratio, 2.5), blood_col)
		draw_line(bl_r.position, Vector2(bl_r.position.x, bl_r.end.y), blood_col, 2.5)
		draw_string(font, bl_r.position + Vector2(8.0, 13.0), blood_text, HORIZONTAL_ALIGNMENT_LEFT, bl_r.size.x - 10.0, 10, Color(1.0, 0.92, 0.86))

func _draw_bar_frame(rect: Rect2, border_col: Color) -> void:
	draw_rect(Rect2(rect.position + Vector2(0.0, 1.0), rect.size), Color(0.0, 0.0, 0.0, 0.58))
	draw_rect(rect, Color(0.045, 0.04, 0.068, 0.94))
	draw_rect(rect, border_col, false, 1.2)

func _draw_bottom_left_slots(font: Font) -> void:
	# AAA 고딕 액션 독 (물약 · 가드 · 회피 · 비기 · 7불씨 등불 · 링크 게이지 일체형 브론즈 플레이트!)
	var dock_r: Rect2 = Rect2(14.0, 628.0, 666.0, 78.0)
	draw_rect(Rect2(dock_r.position + Vector2(0.0, 3.0), dock_r.size), Color(0.0, 0.0, 0.0, 0.68))
	draw_rect(dock_r, Color(0.036, 0.030, 0.052, 0.90))
	draw_rect(Rect2(dock_r.position.x, dock_r.position.y, dock_r.size.x, 14.0), Color(0.08, 0.065, 0.11, 0.36))
	draw_rect(dock_r, Color(0.74, 0.58, 0.28, 0.78), false, 1.6)
	draw_rect(Rect2(dock_r.position + Vector2(3.0, 3.0), dock_r.size - Vector2(6.0, 6.0)), Color(0.86, 0.72, 0.38, 0.20), false, 1.0)
	# 독 4모서리 브론즈 마름모 리벳
	for dcn: Vector2 in [dock_r.position, Vector2(dock_r.end.x, dock_r.position.y), Vector2(dock_r.position.x, dock_r.end.y), dock_r.end]:
		draw_circle(dcn, 3.2, Color(0.92, 0.74, 0.34, 0.94))

	var base_y: float = 638.0
	var slot_sz: float = 54.0
	var gap: float = 11.0
	var start_x: float = 24.0
	var bronze_edge: Color = Color(0.76, 0.60, 0.30, 0.92)

	# 슬롯 0: 디아블로식 루비 생명의 물약 소켓 [R] (내부 일렁이는 붉은 액체 수위 + 원형 잔량 메달!)
	var r0: Rect2 = Rect2(start_x, base_y, slot_sz, slot_sz)
	var in0: Rect2 = Rect2(r0.position + Vector2(3.5, 3.5), r0.size - Vector2(7.0, 7.0))
	var pot_col: Color = Color(0.92, 0.30, 0.32, 0.96) if potions > 0 else Color(0.36, 0.34, 0.42, 0.76)
	_draw_slot_frame(r0, pot_col, potions > 0 and hp_ratio < 0.42)
	if potions > 0:
		var pot_rat: float = clampf(float(potions) / 3.0, 0.28, 1.0)
		var liq_h: float = in0.size.y * pot_rat * (0.94 + sin(pulse_clock * 3.6) * 0.05)
		draw_rect(Rect2(in0.position.x, in0.end.y - liq_h, in0.size.x, liq_h), Color(0.66, 0.08, 0.14, 0.44))
		draw_line(Vector2(in0.position.x, in0.end.y - liq_h), Vector2(in0.end.x, in0.end.y - liq_h), Color(1.0, 0.52, 0.56, 0.65), 1.4)
	if icon_potion != null:
		draw_texture_rect(icon_potion, Rect2(in0.position + Vector2(2.0, 2.0), in0.size - Vector2(4.0, 4.0)), false, Color.WHITE if potions > 0 else Color(0.42, 0.40, 0.48, 0.80))
	else:
		draw_circle(r0.get_center() + Vector2(0.0, 3.0), 13.0, Color(0.88, 0.16, 0.22, 0.96) if potions > 0 else Color(0.22, 0.16, 0.20, 0.90))
	# 우하단 원형 잔량 메달
	var mc0: Vector2 = Vector2(r0.end.x - 9.0, r0.end.y - 9.0)
	draw_circle(mc0, 9.5, Color(0.04, 0.025, 0.05, 0.96))
	draw_arc(mc0, 9.5, 0.0, TAU, 18, Color(0.95, 0.72, 0.34, 0.92) if potions > 0 else Color(0.44, 0.42, 0.48, 0.78), 1.3)
	draw_string(font, mc0 + Vector2(-9.0, 4.0), str(potions), HORIZONTAL_ALIGNMENT_CENTER, 18.0, 11, Color(1.0, 0.95, 0.80) if potions > 0 else Color(0.55, 0.55, 0.60))
	_draw_keycap(font, Vector2(r0.get_center().x, r0.end.y + 5.0), "R")

	# 슬롯 1: 가드 · 직전 패링 [RMB]
	var r1: Rect2 = Rect2(start_x + (slot_sz + gap) * 1.0, base_y, slot_sz, slot_sz)
	var in1: Rect2 = Rect2(r1.position + Vector2(3.5, 3.5), r1.size - Vector2(7.0, 7.0))
	var shield_glow: bool = is_guarding or parry_active or guard_flash > 0.1
	var s_border: Color = Color(1.0, 0.92, 0.42, 1.0) if parry_active else (Color(0.96, 0.80, 0.38, 0.98) if is_guarding else bronze_edge)
	_draw_slot_frame(r1, s_border, shield_glow)
	if icon_guard != null:
		var gtint: Color = Color(1.20, 1.14, 0.96) if parry_active else (Color(1.06, 1.02, 0.96) if is_guarding else Color(0.94, 0.92, 0.90))
		draw_texture_rect(icon_guard, in1, false, gtint)
	if parry_active or guard_flash > 0.1:
		draw_rect(in1, Color(1.0, 0.92, 0.48, 0.24))
	_draw_keycap(font, Vector2(r1.get_center().x, r1.end.y + 5.0), "RMB")

	# 슬롯 2: 영혼 회피 대시 [SHFT]
	var r2: Rect2 = Rect2(start_x + (slot_sz + gap) * 2.0, base_y, slot_sz, slot_sz)
	var in2: Rect2 = Rect2(r2.position + Vector2(3.5, 3.5), r2.size - Vector2(7.0, 7.0))
	var dash_ready: bool = dash_cd <= 0.0
	_draw_slot_frame(r2, Color(0.45, 0.82, 0.96, 0.90) if dash_ready else Color(0.36, 0.35, 0.42, 0.78), false)
	if icon_dash != null:
		draw_texture_rect(icon_dash, in2, false, Color.WHITE if dash_ready else Color(0.46, 0.46, 0.54, 0.82))
	if not dash_ready:
		var dr: float = clampf(dash_cd / dash_max_cd, 0.0, 1.0)
		draw_rect(Rect2(in2.position + Vector2(0.0, in2.size.y * (1.0 - dr)), Vector2(in2.size.x, in2.size.y * dr)), Color(0.02, 0.02, 0.04, 0.74))
	_draw_keycap(font, Vector2(r2.get_center().x, r2.end.y + 5.0), "SHFT")

	# 슬롯 3: 영웅 고유 비기 [Q] (로열 골드 시그니처 소켓!)
	var r3: Rect2 = Rect2(start_x + (slot_sz + gap) * 3.0, base_y - 2.0, slot_sz + 4.0, slot_sz + 4.0)
	var in3: Rect2 = Rect2(r3.position + Vector2(4.0, 4.0), r3.size - Vector2(8.0, 8.0))
	var q_ready: bool = q_cd <= 0.0
	var q_border: Color = Color(1.0, 0.88, 0.38, 1.0) if q_ready else Color(0.40, 0.38, 0.44, 0.78)
	_draw_slot_frame(r3, q_border, q_ready)
	if icon_q != null:
		draw_texture_rect(icon_q, in3, false, Color.WHITE if q_ready else Color(0.42, 0.40, 0.48, 0.86))
	else:
		draw_circle(r3.get_center(), 12.0, hero_accent if q_ready else Color(0.4, 0.4, 0.4, 0.7))
	if not q_ready:
		var qr: float = clampf(q_cd / q_max_cd, 0.0, 1.0)
		draw_rect(Rect2(in3.position + Vector2(0.0, in3.size.y * (1.0 - qr)), Vector2(in3.size.x, in3.size.y * qr)), Color(0.02, 0.02, 0.04, 0.76))
		draw_string(font, r3.position + Vector2(0.0, 35.0), "%.1f" % q_cd, HORIZONTAL_ALIGNMENT_CENTER, r3.size.x, 14, Color(1.0, 0.94, 0.74))
	_draw_keycap(font, Vector2(r3.get_center().x, r3.end.y + 3.0), "Q")

	# 독 내부 스킬 구역 / 7불씨 화로 구역 세로 구분선
	draw_line(Vector2(288.0, dock_r.position.y + 10.0), Vector2(288.0, dock_r.end.y - 10.0), Color(0.74, 0.58, 0.28, 0.42), 1.2)

func _draw_slot_frame(rect: Rect2, border_col: Color, glow: bool) -> void:
	draw_rect(Rect2(rect.position + Vector2(0.0, 2.0), rect.size), Color(0.0, 0.0, 0.0, 0.76))
	if glow:
		var a: float = 0.20 + sin(pulse_clock * 5.4) * 0.10
		draw_rect(rect.grow(3.0), Color(border_col.r, border_col.g, border_col.b, a))
	draw_rect(rect, Color(0.032, 0.028, 0.052, 0.98))
	# 상단 메탈릭 유리 광택
	draw_rect(Rect2(rect.position + Vector2(2.0, 2.0), Vector2(rect.size.x - 4.0, rect.size.y * 0.34)), Color(1.0, 0.96, 0.88, 0.06))
	draw_rect(rect, border_col, false, 1.9)
	draw_rect(Rect2(rect.position + Vector2(2.5, 2.5), rect.size - Vector2(5.0, 5.0)), Color(1.0, 0.94, 0.76, 0.16), false, 1.0)
	# 4모서리 미세 골드 스터드
	for sc_p: Vector2 in [rect.position, Vector2(rect.end.x, rect.position.y), Vector2(rect.position.x, rect.end.y), rect.end]:
		draw_circle(sc_p, 1.8, border_col)

func _draw_keycap(font: Font, center_pos: Vector2, txt: String) -> void:
	var kw: float = maxf(20.0, float(txt.length()) * 6.8 + 8.0)
	var kr: Rect2 = Rect2(center_pos.x - kw * 0.5, center_pos.y - 7.0, kw, 13.0)
	draw_rect(kr, Color(0.04, 0.035, 0.06, 0.96))
	draw_rect(kr, Color(0.76, 0.62, 0.32, 0.76), false, 1.0)
	draw_string(font, kr.position + Vector2(0.0, 10.0), txt, HORIZONTAL_ALIGNMENT_CENTER, kw, 9, Color(0.98, 0.92, 0.72))

func _draw_top_right_badges(font: Font) -> void:
	# 우상단 통합 미니멀 플레이트 (3단 분산 박스 제거 -> 위치·골드·단축키 일체형!)
	var plate_r: Rect2 = Rect2(1002.0, 12.0, 264.0, 54.0)
	draw_rect(Rect2(plate_r.position + Vector2(0.0, 2.0), plate_r.size), Color(0.0, 0.0, 0.0, 0.54))
	draw_rect(plate_r, Color(0.042, 0.036, 0.062, 0.86))
	draw_line(plate_r.position, Vector2(plate_r.end.x, plate_r.position.y), Color(0.86, 0.68, 0.32, 0.82), 1.6)
	draw_line(Vector2(plate_r.end.x, plate_r.position.y), plate_r.end, Color(0.86, 0.68, 0.32, 0.62), 1.4)
	draw_line(Vector2(plate_r.position.x, plate_r.end.y), plate_r.end, Color(0.56, 0.46, 0.28, 0.42), 1.0)

	# 상단 행: 현재 지역(좌) + 골드(우)
	if location_text != "":
		draw_string(font, Vector2(plate_r.position.x + 10.0, plate_r.position.y + 20.0), location_text, HORIZONTAL_ALIGNMENT_LEFT, 166.0, 11, Color(0.88, 0.88, 0.94))
	var cc: Vector2 = Vector2(plate_r.end.x - 68.0, plate_r.position.y + 15.5)
	draw_circle(cc, 6.2, Color(0.98, 0.78, 0.24, 1.0))
	draw_arc(cc, 6.2, 0.0, TAU, 16, Color(1.0, 0.94, 0.62, 0.95), 1.2)
	draw_string(font, Vector2(plate_r.end.x - 60.0, plate_r.position.y + 20.5), "%d" % gold, HORIZONTAL_ALIGNMENT_RIGHT, 50.0, 14, Color(1.0, 0.92, 0.58))

	# 하단 행: 깔끔한 단축키 바
	draw_line(Vector2(plate_r.position.x + 10.0, plate_r.position.y + 29.0), Vector2(plate_r.end.x - 10.0, plate_r.position.y + 29.0), Color(0.68, 0.56, 0.30, 0.36), 1.0)
	draw_string(font, Vector2(plate_r.position.x + 8.0, plate_r.position.y + 45.5), "[I] 장비   ·   [U] 무술   ·   [ESC] 메뉴", HORIZONTAL_ALIGNMENT_CENTER, plate_r.size.x - 16.0, 10, Color(0.90, 0.84, 0.66))

func _draw_ritual_badges(font: Font) -> void:
	if ritual_badges.is_empty():
		return
	var start_x: float = 58.0
	var y: float = 76.0
	for i: int in range(ritual_badges.size()):
		var rb: Dictionary = ritual_badges[i]
		var col: Color = rb.get("col", Color(0.55, 0.92, 1.0)) as Color
		var short_name: String = str(rb.get("short", "주술"))
		var bx: float = start_x + float(i) * 56.0
		var r: Rect2 = Rect2(bx, y, 52.0, 19.0)
		draw_rect(r, Color(0.06, 0.05, 0.09, 0.88))
		draw_rect(r, Color(col.r, col.g, col.b, 0.90), false, 1.3)
		draw_string(font, r.position + Vector2(2.0, 13.5), short_name, HORIZONTAL_ALIGNMENT_CENTER, 48.0, 10, Color(1.0, 0.96, 0.88))

func _draw_combo_counter(font: Font) -> void:
	if combo_hits < 2 or combo_ratio <= 0.0:
		return
	var tier_col: Color = Color(0.96, 0.95, 0.90)
	var rank_txt: String = ""
	if combo_hits >= 20:
		tier_col = Color(1.0, 0.35, 0.42)
		rank_txt = "✦ 심연 학살 · 치명+12%"
	elif combo_hits >= 10:
		tier_col = Color(1.0, 0.62, 0.20)
		rank_txt = "✦ 불꽃 연격 · 치명+12%"
	elif combo_hits >= 5:
		tier_col = Color(1.0, 0.88, 0.36)
		rank_txt = "연계 타격"

	var cx: float = 1138.0
	var cy: float = 316.0
	var sc: float = 1.0 + combo_pop * 0.24
	draw_set_transform(Vector2(cx, cy), 0.0, Vector2(sc, sc))
	var hit_str: String = "%d HITS" % combo_hits
	draw_string(font, Vector2(-118.0, 2.0), hit_str, HORIZONTAL_ALIGNMENT_RIGHT, 220.0, 30, Color(0.0, 0.0, 0.0, 0.85))
	draw_string(font, Vector2(-120.0, 0.0), hit_str, HORIZONTAL_ALIGNMENT_RIGHT, 220.0, 30, tier_col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var dmg_str: String = "%d DMG" % combo_dmg
	draw_string(font, Vector2(1020.0, cy + 20.0), dmg_str, HORIZONTAL_ALIGNMENT_RIGHT, 220.0, 14, Color(0.94, 0.90, 0.82, 0.95))
	if rank_txt != "":
		draw_string(font, Vector2(1000.0, cy + 37.0), rank_txt, HORIZONTAL_ALIGNMENT_RIGHT, 240.0, 12, tier_col)

	# 콤보 유지 게이지 바
	var bar_x: float = 1110.0
	var bar_y: float = cy + 43.0
	draw_rect(Rect2(bar_x, bar_y, 130.0, 4.0), Color(0.12, 0.10, 0.16, 0.85))
	draw_rect(Rect2(bar_x, bar_y, 130.0 * combo_ratio, 4.0), tier_col)

func _draw_shrine_buff_bar(font: Font) -> void:
	if shrine_text == "" or shrine_ratio <= 0.0:
		return
	var sy: float = 79.0
	if sp_avail > 0:
		sy += 25.0
	if blood_text != "" and blood_ratio > 0.0:
		sy += 25.0
	var r: Rect2 = Rect2(58.0, sy, 210.0, 22.0)
	draw_rect(r, Color(0.06, 0.05, 0.09, 0.86))
	draw_rect(Rect2(r.position.x + 2.0, r.position.y + r.size.y - 3.5, (r.size.x - 4.0) * shrine_ratio, 2.5), shrine_col)
	draw_rect(r, Color(shrine_col.r, shrine_col.g, shrine_col.b, 0.92), false, 1.3)
	draw_string(font, r.position + Vector2(8.0, 14.5), shrine_text, HORIZONTAL_ALIGNMENT_LEFT, 194.0, 11, Color(1.0, 0.96, 0.86))

func _draw_elden_banner(font: Font) -> void:
	if banner_text == "" or banner_alpha <= 0.01:
		return
	var a: float = banner_alpha
	var y_mid: float = 210.0
	var band: Rect2 = Rect2(0.0, y_mid - 42.0, 1280.0, 84.0)
	draw_rect(band, Color(0.02, 0.015, 0.03, 0.76 * a))
	draw_line(Vector2(180.0, y_mid - 42.0), Vector2(1100.0, y_mid - 42.0), Color(banner_col.r, banner_col.g, banner_col.b, 0.80 * a), 1.6)
	draw_line(Vector2(180.0, y_mid + 42.0), Vector2(1100.0, y_mid + 42.0), Color(banner_col.r, banner_col.g, banner_col.b, 0.80 * a), 1.6)
	draw_string(font, Vector2(2.0, y_mid + 4.0), banner_text, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 32, Color(0.0, 0.0, 0.0, 0.90 * a))
	draw_string(font, Vector2(0.0, y_mid + 2.0), banner_text, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 32, Color(banner_col.r, banner_col.g, banner_col.b, a))
	if banner_sub != "":
		draw_string(font, Vector2(0.0, y_mid + 28.0), banner_sub, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 13, Color(0.90, 0.88, 0.84, 0.92 * a))

func _get_full_map_card_rect(rm: Dictionary) -> Rect2:
	var mp: Vector2 = rm["map_pos"] as Vector2
	var cx: float = 280.0 + mp.x * 180.0
	var cy: float = 204.0 + mp.y * 124.0
	return Rect2(cx - 67.0, cy - 33.0, 134.0, 66.0)

func _get_room_type_color(rtype: String, cleared: bool, locked: bool) -> Color:
	match rtype:
		"start": return Color(0.84, 0.86, 0.92)
		"well": return Color(0.42, 0.92, 0.98)
		"cartographer": return Color(1.0, 0.86, 0.44)
		"camp": return Color(0.96, 0.72, 0.36)
		"rescue": return Color(0.95, 0.84, 0.42)
		"altar": return Color(0.92, 0.34, 0.40)
		"elite": return Color(1.0, 0.46, 0.24)
		"secret": return Color(0.38, 0.34, 0.48) if locked else Color(0.84, 0.54, 1.0)
		"boss": return Color(0.98, 0.26, 0.24)
		_: return Color(0.56, 0.82, 0.62) if cleared else Color(0.76, 0.46, 0.44)

func _draw_diablo_automap(font: Font) -> void:
	if not diablo_map_open or diablo_map_rooms.is_empty():
		return
	# 할로우 나이트식 안개(Fog of War) 다크 양피지 탐험 지도!
	# 직접 발로 밟은 방만 잉크로 기록되고, 열려 있는 미탐험 통로는 '?' 스텁으로 표시!
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.012, 0.010, 0.020, 0.72))
	var panel: Rect2 = Rect2(130.0, 68.0, 1020.0, 558.0)
	draw_rect(panel, Color(0.052, 0.044, 0.062, 0.97))
	draw_rect(Rect2(panel.position + Vector2(10.0, 64.0), Vector2(panel.size.x - 20.0, 396.0)), Color(0.072, 0.060, 0.078, 0.92))
	draw_rect(panel, Color(0.82, 0.64, 0.30, 0.94), false, 2.2)
	draw_rect(panel.grow(-5.0), Color(0.62, 0.48, 0.26, 0.42), false, 1.0)

	# 양피지 지도 세피아 미세 격자
	for gx_i: int in range(1, 14):
		var gx: float = panel.position.x + float(gx_i) * (panel.size.x / 14.0)
		draw_line(Vector2(gx, panel.position.y + 66.0), Vector2(gx, panel.position.y + 458.0), Color(0.76, 0.64, 0.42, 0.06), 1.0)
	for gy_i: int in range(1, 7):
		var gy: float = panel.position.y + 66.0 + float(gy_i) * 56.0
		draw_line(Vector2(panel.position.x + 12.0, gy), Vector2(panel.position.x + panel.size.x - 12.0, gy), Color(0.76, 0.64, 0.42, 0.06), 1.0)

	# 탐험률 집계 (숨겨진 비밀 방은 발견 전엔 전체 분모에서 숨김)
	var visited_cnt: int = 0
	var total_known: int = 0
	for rm_s: Dictionary in diablo_map_rooms:
		var is_hid_s: bool = bool(rm_s.get("requires_secret", false)) and not diablo_map_secret
		if is_hid_s:
			continue
		total_known += 1
		if bool(rm_s.get("visited", false)):
			visited_cnt += 1
	var pct: int = int(roundf(100.0 * float(visited_cnt) / float(maxi(1, total_known))))

	# 상단 헤더 바 + 4방위 나침반 로즈
	draw_rect(Rect2(panel.position.x, panel.position.y, panel.size.x, 58.0), Color(0.068, 0.056, 0.084, 0.96))
	draw_line(Vector2(panel.position.x + 14.0, panel.position.y + 58.0), Vector2(panel.position.x + panel.size.x - 14.0, panel.position.y + 58.0), Color(0.82, 0.64, 0.30, 0.65), 1.4)
	var map_badge: String = "  ·  카르토 초안 지도 적용됨" if diablo_map_bought else "  ·  발로 밟은 구역만 기록됨"
	draw_string(font, panel.position + Vector2(22.0, 28.0), "✦  %s  —  심연 탐험 양피지 지도" % diablo_map_stage_title, HORIZONTAL_ALIGNMENT_LEFT, 680.0, 18, Color(1.0, 0.90, 0.56))
	var env_txt: String = "환경: %s  ·  탐험률 %d%% (%d/%d)%s  ·  [Tab / ESC] 닫기" % [diablo_map_env, pct, visited_cnt, total_known, map_badge]
	draw_string(font, panel.position + Vector2(22.0, 48.0), env_txt, HORIZONTAL_ALIGNMENT_LEFT, 860.0, 12, Color(0.78, 0.78, 0.84))

	var comp_c: Vector2 = panel.position + Vector2(panel.size.x - 42.0, 30.0)
	draw_arc(comp_c, 16.0, 0.0, TAU, 24, Color(0.84, 0.66, 0.32, 0.70), 1.2)
	draw_line(comp_c + Vector2(0.0, -19.0), comp_c + Vector2(0.0, 19.0), Color(0.95, 0.82, 0.42, 0.84), 1.4)
	draw_line(comp_c + Vector2(-19.0, 0.0), comp_c + Vector2(19.0, 0.0), Color(0.95, 0.82, 0.42, 0.58), 1.2)
	draw_string(font, comp_c + Vector2(-5.0, -18.0), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.88, 0.42))

	# 1) 동·서·남·북 잉크 통로 & 미탐험 열린 출구 '?' 스텁!
	var stub_pulse: float = 0.62 + 0.38 * sin(pulse_clock * 4.5)
	for r_idx: int in range(diablo_map_rooms.size()):
		var rm: Dictionary = diablo_map_rooms[r_idx]
		var vis_a: bool = bool(rm.get("visited", false))
		var hid_a: bool = bool(rm.get("requires_secret", false)) and not diablo_map_secret
		if hid_a or (not vis_a and not diablo_map_bought):
			continue
		var r1: Rect2 = _get_full_map_card_rect(rm)
		var c1: Vector2 = r1.get_center()
		var exits_m: Dictionary = rm.get("exits", {}) as Dictionary
		var sc_d: String = str(rm.get("shortcut_dir", ""))
		var sw_d: String = str(rm.get("secret_wall_dir", ""))
		for dk_v: Variant in exits_m.keys():
			var dir_k: String = str(dk_v)
			var tid: int = int(exits_m[dk_v])
			if tid < 0 or tid >= diablo_map_rooms.size():
				continue
			if dir_k == sw_d and not diablo_map_secret:
				continue
			var t_rm: Dictionary = diablo_map_rooms[tid]
			var vis_b: bool = bool(t_rm.get("visited", false))
			var is_sc_edge: bool = (dir_k == sc_d)
			var r2: Rect2 = _get_full_map_card_rect(t_rm)
			var c2: Vector2 = r2.get_center()
			if vis_a and vis_b:
				if r_idx < tid:
					var lcol: Color = Color(0.92, 0.34, 0.28, 0.90) if (is_sc_edge and not diablo_map_shortcut) else (Color(1.0, 0.86, 0.36, 0.95) if is_sc_edge else Color(0.84, 0.74, 0.52, 0.86))
					draw_line(c1, c2, Color(0.02, 0.02, 0.03, 0.85), 8.0)
					draw_line(c1, c2, lcol, 4.0)
					if is_sc_edge and not diablo_map_shortcut:
						var mid_sc: Vector2 = c1.lerp(c2, 0.5)
						draw_rect(Rect2(mid_sc - Vector2(10.0, 6.0), Vector2(20.0, 12.0)), Color(0.18, 0.05, 0.06, 0.96))
						draw_rect(Rect2(mid_sc - Vector2(10.0, 6.0), Vector2(20.0, 12.0)), Color(1.0, 0.42, 0.30, 0.95), false, 1.4)
			elif vis_a and not vis_b:
				# 할로우 나이트 핵심 디테일: 가본 방에서 아직 안 가본 열린 통로 방향에 '?' 스텁 표시!
				var dv: Vector2 = (c2 - c1).normalized()
				var edge_start: Vector2 = c1 + Vector2(dv.x * (r1.size.x * 0.5), dv.y * (r1.size.y * 0.5))
				var stub_end: Vector2 = edge_start + dv * 24.0
				var st_c: Color = Color(0.92, 0.36, 0.30, 0.85) if (is_sc_edge and not diablo_map_shortcut) else Color(1.0, 0.84, 0.38, stub_pulse)
				draw_line(edge_start, stub_end, st_c, 3.2)
				draw_circle(stub_end, 7.5, Color(0.06, 0.05, 0.08, 0.94))
				draw_arc(stub_end, 7.5, 0.0, TAU, 16, st_c, 1.4)
				draw_string(font, stub_end + Vector2(-6.0, 4.0), "×" if (is_sc_edge and not diablo_map_shortcut) else "?", HORIZONTAL_ALIGNMENT_CENTER, 12.0, 10, st_c)
			elif diablo_map_bought and not vis_a and not vis_b and r_idx < tid:
				draw_line(c1, c2, Color(0.54, 0.46, 0.36, 0.28), 2.0)

	# 2) 방문한 방(잉크 챔버) + 카르토 초안 스케치 방 렌더링 (미탐험 방은 안개 속!)
	for i: int in range(diablo_map_rooms.size()):
		var rm2: Dictionary = diablo_map_rooms[i]
		var hid_n: bool = bool(rm2.get("requires_secret", false)) and not diablo_map_secret
		if hid_n:
			continue
		var visited_n: bool = bool(rm2["visited"])
		if not visited_n and not diablo_map_bought:
			continue
		var card: Rect2 = _get_full_map_card_rect(rm2)
		var rtype: String = str(rm2["type"])
		var cleared_n: bool = bool(rm2["cleared"])
		var is_cur: bool = (i == diablo_map_cur)
		var is_hov: bool = (i == map_hover_idx)
		var col: Color = _get_room_type_color(rtype, cleared_n, false)

		if not visited_n:
			# 카르토 지도로 윤곽만 보이는 미탐험 초안 스케치 방 (내용 스포일러 없음!)
			draw_rect(card, Color(0.06, 0.055, 0.075, 0.56))
			draw_rect(card, Color(0.68, 0.58, 0.40, 0.36), false, 1.2)
			draw_string(font, card.position + Vector2(0.0, 38.0), "?", HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 18, Color(0.68, 0.60, 0.44, 0.55))
			continue

		if is_cur:
			var gp_c: float = 0.55 + sin(pulse_clock * 6.5) * 0.35
			draw_rect(card.grow(5.0), Color(1.0, 0.88, 0.36, 0.36 * gp_c))
		elif is_hov:
			draw_rect(card.grow(3.5), Color(col.r, col.g, col.b, 0.28))

		var bg_c: Color = Color(0.14, 0.11, 0.14, 0.98) if is_cur else (Color(0.11, 0.095, 0.13, 0.96) if is_hov else Color(0.085, 0.074, 0.098, 0.95))
		draw_rect(card, bg_c)
		draw_rect(Rect2(card.position.x, card.position.y, card.size.x, 4.0), Color(col.r, col.g, col.b, 0.94))
		var b_col: Color = Color(1.0, 0.92, 0.42, 1.0) if is_cur else (Color(1.0, 0.95, 0.70, 0.96) if is_hov else Color(col.r, col.g, col.b, 0.82))
		draw_rect(card, b_col, false, 2.4 if (is_cur or is_hov) else 1.6)

		var lbl_txt: String = str(rm2["label"])
		draw_string(font, card.position + Vector2(5.0, 26.0), lbl_txt, HORIZONTAL_ALIGNMENT_CENTER, card.size.x - 10.0, 12, Color(1.0, 0.96, 0.84))
		var state_txt: String = "◆ 현재 위치" if is_cur else ("✓ 정복 완료" if cleared_n else "미정복")
		var st_col: Color = Color(1.0, 0.90, 0.42) if is_cur else (Color(0.56, 0.92, 0.64) if cleared_n else Color(0.95, 0.52, 0.44))
		draw_string(font, card.position + Vector2(5.0, 48.0), state_txt, HORIZONTAL_ALIGNMENT_CENTER, card.size.x - 10.0, 10, st_col)

		# 미개봉 상자/성소/미당긴 레버 미니 아이콘 점
		var dot_x: float = card.position.x + card.size.x - 9.0
		if bool(rm2.get("has_chest", false)) and not bool(rm2.get("chest_opened", false)):
			draw_circle(Vector2(dot_x, card.position.y + 12.0), 3.4, Color(1.0, 0.84, 0.25))
			dot_x -= 9.0
		if bool(rm2.get("has_shrine", false)) and not bool(rm2.get("shrine_used", false)):
			draw_circle(Vector2(dot_x, card.position.y + 12.0), 3.4, Color(0.38, 0.94, 1.0))
			dot_x -= 9.0
		if bool(rm2.get("has_lever", false)) and not diablo_map_shortcut:
			draw_circle(Vector2(dot_x, card.position.y + 12.0), 3.4, Color(1.0, 0.42, 0.24))

	# 3) 하단 선택 구역 상세 인스펙터 + 탐험 팁
	var foot_r: Rect2 = Rect2(panel.position.x + 18.0, panel.position.y + 466.0, panel.size.x - 36.0, 76.0)
	draw_rect(foot_r, Color(0.056, 0.048, 0.076, 0.94))
	draw_rect(foot_r, Color(0.76, 0.60, 0.30, 0.58), false, 1.2)

	var inspect_idx: int = map_hover_idx if (map_hover_idx >= 0 and map_hover_idx < diablo_map_rooms.size()) else diablo_map_cur
	var irm: Dictionary = diablo_map_rooms[inspect_idx]
	var ivis: bool = bool(irm.get("visited", false)) or inspect_idx == diablo_map_cur
	var ilay: String = str(irm.get("layout", "plaza"))
	var lay_kr: String = "심연 석교" if ilay == "bridge" else ("십자 석판 회랑" if ilay == "crossroads" else "고대 룬 광장")
	var ft_ok: bool = can_fast_travel and inspect_idx != diablo_map_cur and ivis and bool(irm["cleared"])
	var info_line: String = "[%s]  지형: %s" % [str(irm["label"]) if ivis else "??? (미탐험 구역)", lay_kr if ivis else "직접 발로 찾아야 합니다"]
	if ivis and bool(irm.get("has_chest", false)) and not bool(irm.get("chest_opened", false)):
		info_line += "  ·  미개봉 상자 있음"
	if ivis and bool(irm.get("has_lever", false)) and not diablo_map_shortcut:
		info_line += "  ·  철창 숏컷 레버 있음"
	if ft_ok:
		info_line += "   ✦ [좌클릭: 빠른 이동!]"
	elif inspect_idx == diablo_map_cur:
		info_line += "   (동·서·남·북 열린 통로와 '?' 표시를 따라 미궁을 탐험하세요)"
	draw_string(font, foot_r.position + Vector2(14.0, 26.0), info_line, HORIZONTAL_ALIGNMENT_LEFT, foot_r.size.x - 28.0, 13, Color(1.0, 0.92, 0.48) if ft_ok else Color(0.95, 0.92, 0.84))

	var legend_s: String = "탐험 안내:  ? 미탐험 열린 통로   ·   × 잠긴 철창 숏컷(레버 개방)   ·   방랑 지도 제작자 카르토(초안 지도)   ·   균열된 벽 3타 파괴(비밀 비경)"
	draw_string(font, foot_r.position + Vector2(14.0, 54.0), legend_s, HORIZONTAL_ALIGNMENT_LEFT, foot_r.size.x - 28.0, 11, Color(0.76, 0.74, 0.80))

func _draw_diamond_auto_slots(font: Font) -> void:
	# 자인언트 슬레이어식 좌측 세로 6칸 45° 마름모 자동 스킬 슬롯 + XP 진행 바
	if xp_ratio > 0.0:
		var xp_r: Rect2 = Rect2(58.0, 68.0, 198.0, 5.0)
		draw_rect(xp_r, Color(0.08, 0.05, 0.14, 0.88))
		draw_rect(Rect2(xp_r.position.x + 1.0, xp_r.position.y + 1.0, (xp_r.size.x - 2.0) * xp_ratio, 3.0), Color(0.78, 0.40, 1.0, 0.96))

	if auto_slots.is_empty():
		return
	var cx: float = 36.0
	var start_y: float = 172.0
	for i: int in range(mini(6, auto_slots.size())):
		var sk: Dictionary = auto_slots[i]
		var col: Color = sk.get("col", Color(0.35, 0.96, 0.55)) as Color
		var ratio: float = clampf(float(sk.get("ratio", 1.0)), 0.0, 1.0)
		var short_n: String = str(sk.get("short", "축복"))
		var cy: float = start_y + float(i) * 56.0
		var r: float = 20.0
		var dpts: PackedVector2Array = PackedVector2Array([
			Vector2(cx, cy - r), Vector2(cx + r, cy), Vector2(cx, cy + r), Vector2(cx - r, cy)
		])
		draw_colored_polygon(dpts, Color(0.05, 0.05, 0.09, 0.90))
		var fill_r: float = r * (0.30 + 0.62 * ratio)
		var fpts: PackedVector2Array = PackedVector2Array([
			Vector2(cx, cy - fill_r), Vector2(cx + fill_r, cy), Vector2(cx, cy + fill_r), Vector2(cx - fill_r, cy)
		])
		draw_colored_polygon(fpts, Color(col.r, col.g, col.b, 0.36 if ratio < 0.95 else 0.72))
		draw_polyline(PackedVector2Array([dpts[0], dpts[1], dpts[2], dpts[3], dpts[0]]), Color(col.r, col.g, col.b, 0.96), 2.0)
		draw_string(font, Vector2(cx + 25.0, cy + 4.0), short_n, HORIZONTAL_ALIGNMENT_LEFT, 72.0, 10, Color(0.92, 0.94, 0.96, 0.90))

func _draw_corner_minimap_and_objective(font: Font) -> void:
	# 상단 중앙 원정 타이머 (자인언트 슬레이어식)
	if run_time_str != "":
		var tr: Rect2 = Rect2(594.0, 12.0, 92.0, 26.0)
		draw_rect(tr, Color(0.04, 0.04, 0.07, 0.78))
		draw_rect(tr, Color(0.68, 0.54, 0.28, 0.70), false, 1.2)
		draw_string(font, tr.position + Vector2(0.0, 18.0), run_time_str, HORIZONTAL_ALIGNMENT_CENTER, tr.size.x, 14, Color(0.96, 0.92, 0.80))

	# 우상단 2단 실시간 전술 레이더 미니맵 (방 내부 실시간 위치/적/상자/포탈 + 하단 스테이지 경로)
	if corner_map_open and not diablo_map_rooms.is_empty():
		var panel: Rect2 = Rect2(1014.0, 82.0, 248.0, 148.0)
		draw_rect(panel, Color(0.035, 0.038, 0.065, 0.88))
		draw_rect(panel, Color(0.76, 0.58, 0.28, 0.86), false, 1.6)

		# 상단 레이더 헤더
		draw_rect(Rect2(panel.position.x, panel.position.y, panel.size.x, 18.0), Color(0.07, 0.06, 0.11, 0.95))
		draw_string(font, panel.position + Vector2(7.0, 13.0), "N · 실시간 전장 레이더", HORIZONTAL_ALIGNMENT_LEFT, 150.0, 10, Color(1.0, 0.88, 0.52))
		draw_string(font, panel.position + Vector2(158.0, 13.0), "[Tab] 지도", HORIZONTAL_ALIGNMENT_RIGHT, 82.0, 10, Color(0.55, 0.92, 1.0))

		# 1) 방 내부 실시간 전술 레이더 (232x96)
		var rr: Rect2 = Rect2(panel.position.x + 8.0, panel.position.y + 22.0, 232.0, 96.0)
		draw_rect(rr, Color(0.025, 0.035, 0.055, 0.94))
		# 지형 실루엣 표시
		var r_lay: String = str(radar_data.get("layout", "plaza"))
		if r_lay == "bridge":
			draw_rect(Rect2(rr.position.x + 4.0, rr.position.y + 26.0, rr.size.x - 8.0, 44.0), Color(0.18, 0.24, 0.32, 0.55))
		elif r_lay == "crossroads":
			draw_rect(Rect2(rr.position.x + 4.0, rr.position.y + 34.0, rr.size.x - 8.0, 28.0), Color(0.18, 0.24, 0.32, 0.52))
			draw_rect(Rect2(rr.position.x + rr.size.x * 0.42, rr.position.y + 4.0, 38.0, rr.size.y - 8.0), Color(0.18, 0.24, 0.32, 0.52))
		else:
			draw_circle(rr.get_center(), 30.0, Color(0.16, 0.22, 0.30, 0.45))
			draw_arc(rr.get_center(), 30.0, 0.0, TAU, 24, Color(0.35, 0.62, 0.74, 0.35), 1.0)
		draw_rect(rr, Color(0.38, 0.46, 0.58, 0.52), false, 1.0)

		# 석주 표시
		var pil_v: Variant = radar_data.get("pillars", [])
		if pil_v is Array:
			for pp_v: Variant in (pil_v as Array):
				var pp: Vector2 = pp_v as Vector2
				var sp_r: Vector2 = Vector2(rr.position.x + pp.x * rr.size.x, rr.position.y + pp.y * rr.size.y)
				draw_rect(Rect2(sp_r - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), Color(0.45, 0.46, 0.56, 0.85))

		# POI (포획기/상자/성소/포탈/전리품/도란)
		var poi_v: Variant = radar_data.get("pois", [])
		if poi_v is Array:
			for pv: Variant in (poi_v as Array):
				if pv is Dictionary:
					var pd: Dictionary = pv as Dictionary
					var np: Vector2 = pd["p"] as Vector2
					var col_p: Color = pd.get("col", Color(1.0, 0.86, 0.35)) as Color
					var pk_s: String = str(pd.get("kind", "dot"))
					var rpt: Vector2 = Vector2(rr.position.x + np.x * rr.size.x, rr.position.y + np.y * rr.size.y)
					if pk_s == "ring":
						draw_arc(rpt, 14.0, 0.0, TAU, 20, col_p, 1.6)
					elif pk_s == "portal":
						draw_circle(rpt, 4.5, Color(col_p.r, col_p.g, col_p.b, 0.38))
						draw_circle(rpt, 2.8, col_p)
					else:
						var dm: PackedVector2Array = PackedVector2Array([
							rpt + Vector2(0.0, -3.5), rpt + Vector2(3.5, 0.0), rpt + Vector2(0.0, 3.5), rpt + Vector2(-3.5, 0.0)
						])
						draw_colored_polygon(dm, col_p)

		# 적 위치 (일반 빨강 / 정예 주황금 / 보스 맥동 진홍)
		var en_v: Variant = radar_data.get("enemies", [])
		if en_v is Array:
			for ev: Variant in (en_v as Array):
				if ev is Dictionary:
					var ed: Dictionary = ev as Dictionary
					var ep_n: Vector2 = ed["p"] as Vector2
					var ept: Vector2 = Vector2(rr.position.x + ep_n.x * rr.size.x, rr.position.y + ep_n.y * rr.size.y)
					if bool(ed.get("boss", false)):
						draw_arc(ept, 6.0 + sin(pulse_clock * 8.0) * 1.5, 0.0, TAU, 16, Color(1.0, 0.24, 0.24, 0.95), 1.8)
						draw_circle(ept, 3.8, Color(1.0, 0.32, 0.28))
					elif bool(ed.get("elite", false)):
						draw_circle(ept, 3.4, Color(1.0, 0.72, 0.22))
					else:
						draw_circle(ept, 2.3, Color(0.98, 0.30, 0.34, 0.92))

		# 동료 도란 (황금 등불 점)
		if radar_data.has("doran"):
			var dn: Vector2 = radar_data["doran"] as Vector2
			var dpt: Vector2 = Vector2(rr.position.x + dn.x * rr.size.x, rr.position.y + dn.y * rr.size.y)
			draw_circle(dpt, 2.8, Color(1.0, 0.88, 0.42))

		# 플레이어 실시간 방향 화살표 (시안/순백 셰브론)
		if radar_data.has("player"):
			var pn: Vector2 = radar_data["player"] as Vector2
			var pdir: Vector2 = (radar_data.get("aim", Vector2.RIGHT) as Vector2).normalized()
			var pperp: Vector2 = Vector2(-pdir.y, pdir.x)
			var ppt: Vector2 = Vector2(rr.position.x + pn.x * rr.size.x, rr.position.y + pn.y * rr.size.y)
			var tri: PackedVector2Array = PackedVector2Array([
				ppt + pdir * 6.5, ppt - pdir * 4.2 + pperp * 4.2, ppt - pdir * 4.2 - pperp * 4.2
			])
			draw_colored_polygon(tri, Color(0.42, 0.98, 1.0, 0.98))

		# 2) 하단 초압축 10노드 스테이지 미니 경로 바
		var bar_y: float = panel.position.y + 123.0
		var ox: float = panel.position.x + 16.0
		var sx_m: float = 34.0
		for i_m: int in range(diablo_map_rooms.size()):
			var rm_m: Dictionary = diablo_map_rooms[i_m]
			var mp_m: Vector2 = rm_m["map_pos"] as Vector2
			var np_m: Vector2 = Vector2(ox + mp_m.x * sx_m, bar_y + (mp_m.y - 1.0) * 8.5 + 8.0)
			var lk_m: bool = bool(rm_m.get("requires_secret", false)) and not diablo_map_secret
			var col_m: Color = _get_room_type_color(str(rm_m["type"]), bool(rm_m["cleared"]), lk_m)
			draw_circle(np_m, 4.0 if i_m == diablo_map_cur else 2.8, col_m)
			if i_m == diablo_map_cur:
				draw_arc(np_m, 6.2, 0.0, TAU, 14, Color(1.0, 0.94, 0.42, 0.98), 1.5)

	# 자인언트 슬레이어식 우상단 목표 트래커 (레이더와 겹치지 않도록 자동 배치)
	if objective_title != "":
		var oy_t: float = 236.0 if corner_map_open else 82.0
		var orect: Rect2 = Rect2(1014.0, oy_t, 248.0, 46.0)
		draw_rect(orect, Color(0.04, 0.05, 0.08, 0.84))
		draw_rect(orect, Color(0.35, 0.86, 0.96, 0.78), false, 1.2)
		draw_string(font, orect.position + Vector2(10.0, 18.0), objective_title, HORIZONTAL_ALIGNMENT_LEFT, 228.0, 12, Color(0.55, 0.96, 1.0))
		draw_string(font, orect.position + Vector2(10.0, 36.0), objective_detail, HORIZONTAL_ALIGNMENT_LEFT, 228.0, 11, Color(0.92, 0.92, 0.90))

func _draw_khazan_spirit_orbs(font: Font) -> void:
	# 《일곱 번째 불씨》 전용 '살아 숨 쉬는 7불씨 불꽃 등불(Flame Lanterns)' + 링크 오의 전도체 바!
	var base_x: float = 310.0
	var base_y: float = 668.0
	var full_embers: int = int(floor(spirit_gauge))
	var partial: float = spirit_gauge - float(full_embers)

	if phantom_ratio > 0.0:
		var pr: Rect2 = Rect2(base_x - 14.0, base_y - 62.0, 236.0, 17.0)
		draw_rect(pr, Color(0.10, 0.03, 0.03, 0.94))
		var bar_c: Color = Color(1.0, 0.82, 0.24, 0.98) if true_seventh else Color(1.0, 0.44, 0.16, 0.96)
		draw_rect(Rect2(pr.position.x + 2.0, pr.position.y + 2.0, (pr.size.x - 4.0) * phantom_ratio, 13.0), bar_c)
		draw_rect(pr, Color(1.0, 0.94, 0.48, 0.98) if true_seventh else Color(1.0, 0.86, 0.38, 0.96), false, 1.4)
		var p_txt: String = "✦ 진(眞) 일곱 번째 불씨 · [V] 초신성!" if true_seventh else "🔥 불씨 점화 · 처치연장 · [V] 초신성"
		draw_string(font, pr.position + Vector2(0.0, 12.5), p_txt, HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, 10, Color(0.12, 0.05, 0.02) if true_seventh else Color(1.0, 0.98, 0.88))

	# 7개의 고딕 철제 등불 화로 — 채워질수록 액체 화염이 차오르고, 점화 시 3중 춤추는 불꽃 + 불티 상승!
	for oi: int in range(7):
		var is_seventh: bool = (oi == 6)
		var lx: float = base_x + float(oi) * 28.0 + (7.0 if is_seventh else 0.0)
		var ly: float = base_y - 2.0
		var lw: float = 22.0 if is_seventh else 16.0
		var lh: float = 34.0 if is_seventh else 26.0
		var filled: bool = oi < full_embers
		var is_cur: bool = (oi == full_embers and partial > 0.03)
		var glass_r: Rect2 = Rect2(lx - lw * 0.5, ly - lh * 0.5, lw, lh)

		# 등불 유리창 배경 & 하단/상단 단조 철제 갓
		draw_rect(glass_r, Color(0.06, 0.035, 0.05, 0.96))
		# 갓(지붕) & 받침대
		var cap_p: PackedVector2Array = PackedVector2Array([
			Vector2(lx - lw * 0.65, glass_r.position.y), Vector2(lx, glass_r.position.y - (7.0 if is_seventh else 5.0)),
			Vector2(lx + lw * 0.65, glass_r.position.y)
		])
		var frame_c: Color = Color(1.0, 0.86, 0.36, 0.98) if (is_seventh and filled) else (Color(0.92, 0.68, 0.30, 0.94) if filled else (Color(0.76, 0.62, 0.32, 0.82) if is_seventh else Color(0.46, 0.40, 0.38, 0.80)))
		draw_colored_polygon(cap_p, Color(0.14, 0.11, 0.12, 0.98))
		draw_polyline(PackedVector2Array([cap_p[0], cap_p[1], cap_p[2], cap_p[0]]), frame_c, 1.3)
		draw_rect(Rect2(lx - lw * 0.62, glass_r.end.y, lw * 1.24, 3.5), Color(0.18, 0.14, 0.14, 0.98))
		draw_line(Vector2(lx - lw * 0.62, glass_r.end.y), Vector2(lx + lw * 0.62, glass_r.end.y), frame_c, 1.3)

		if filled:
			# 춤추는 살아있는 3중 불꽃 (외곽 주황 광륜 -> 진홍 불길 -> 황금 속불 -> 순백 불꽃 핵 + 상승 불티!)
			var sw: float = sin(pulse_clock * (10.5 if is_seventh else 8.4) + float(oi) * 1.9)
			var sw2: float = cos(pulse_clock * 13.0 + float(oi) * 2.5)
			var h_flk: float = 0.88 + sw * 0.14
			var halo_c: Color = Color(1.0, 0.82, 0.22, 0.34) if is_seventh else Color(1.0, 0.44, 0.12, 0.26)
			draw_circle(Vector2(lx, ly), (lw * 0.95) * h_flk, halo_c)
			# 등불 내부 가득 찬 용암 화염 베이스
			draw_rect(Rect2(glass_r.position + Vector2(1.5, 4.0), glass_r.size - Vector2(3.0, 5.0)), Color(0.92, 0.32, 0.08, 0.62) if not is_seventh else Color(1.0, 0.64, 0.14, 0.72))
			# 외곽 불꽃 혀 (유리 위로 살짝 타오름!)
			var fb_y: float = glass_r.end.y - 2.0
			var fh: float = lh * (1.05 if is_seventh else 0.94) * h_flk
			var outer_f: PackedVector2Array = PackedVector2Array([
				Vector2(lx - lw * 0.40, fb_y),
				Vector2(lx - lw * 0.34 + sw * 1.6, fb_y - fh * 0.52),
				Vector2(lx + sw * 3.0, fb_y - fh),
				Vector2(lx + lw * 0.34 + sw2 * 1.4, fb_y - fh * 0.52),
				Vector2(lx + lw * 0.40, fb_y)
			])
			draw_colored_polygon(outer_f, Color(1.0, 0.78, 0.20, 0.96) if is_seventh else Color(1.0, 0.38, 0.10, 0.96))
			# 중간 황금 불길
			var mid_f: PackedVector2Array = PackedVector2Array([
				Vector2(lx - lw * 0.25, fb_y - 1.0),
				Vector2(lx + sw2 * 2.0, fb_y - fh * 0.74),
				Vector2(lx + lw * 0.25, fb_y - 1.0)
			])
			draw_colored_polygon(mid_f, Color(1.0, 0.96, 0.58, 0.98) if is_seventh else Color(1.0, 0.76, 0.24, 0.98))
			# 순백 불꽃 코어
			draw_circle(Vector2(lx + sw * 0.8, fb_y - fh * 0.26), 3.2 if is_seventh else 2.2, Color(1.0, 0.99, 0.88, 0.98))
			# 위로 피어오르는 미세 불티
			var sp_t: float = fmod(pulse_clock * 1.35 + float(oi) * 0.37, 1.0)
			var sp_p: Vector2 = Vector2(lx + sin(pulse_clock * 5.0 + float(oi)) * 4.0, glass_r.position.y - sp_t * 14.0)
			draw_circle(sp_p, (1.0 - sp_t) * 2.1 + 0.6, Color(1.0, 0.86, 0.36, (1.0 - sp_t) * 0.88))
		elif is_cur:
			# 불꽃이 서서히 차오르는 액체 화염 연출!
			var fill_h: float = maxf(3.0, (lh - 3.0) * partial)
			var fy: float = glass_r.end.y - 1.5 - fill_h
			draw_rect(Rect2(glass_r.position.x + 1.5, fy, lw - 3.0, fill_h), Color(0.96, 0.42, 0.12, 0.80))
			draw_line(Vector2(glass_r.position.x + 1.5, fy), Vector2(glass_r.end.x - 1.5, fy), Color(1.0, 0.88, 0.42, 0.95), 1.8)
			draw_circle(Vector2(lx + sin(pulse_clock * 9.0) * 2.0, fy - 2.0), 2.0, Color(1.0, 0.76, 0.28, 0.78))
		else:
			# 미점화 잔불 숯
			draw_circle(Vector2(lx, glass_r.end.y - 4.0), 2.4, Color(0.42, 0.18, 0.12, 0.55))

		# 철제 창살 외곽선
		draw_rect(glass_r, frame_c, false, 1.6 if is_seventh else 1.2)
		draw_line(Vector2(lx, glass_r.position.y), Vector2(lx, glass_r.end.y), Color(frame_c.r, frame_c.g, frame_c.b, 0.24), 1.0)

	# 간결한 하단 캡션
	var res_pct: int = full_embers * 3
	var hint_s: String = "[C] 방출   ·   [V] 각성   ·   공명 +%d%%" % res_pct
	draw_string(font, Vector2(base_x - 14.0, base_y + 29.0), hint_s, HORIZONTAL_ALIGNMENT_LEFT, 224.0, 10, Color(1.0, 0.90, 0.42) if full_embers >= 7 else (Color(1.0, 0.76, 0.36) if full_embers >= 4 else Color(0.74, 0.72, 0.78)))

	# 세로 구분선 & 우측 링크 오의 전도체 바 ([G])
	draw_line(Vector2(508.0, 638.0), Vector2(508.0, 696.0), Color(0.74, 0.58, 0.28, 0.42), 1.2)
	var link_r: Rect2 = Rect2(520.0, 650.0, 148.0, 24.0)
	var link_rat: float = clampf(link_gauge / 100.0, 0.0, 1.0)
	var link_rdy: bool = link_gauge >= 100.0
	var lp_p: float = 0.80 + sin(pulse_clock * 10.0) * 0.20 if link_rdy else 1.0
	draw_rect(link_r, Color(0.04, 0.035, 0.068, 0.96))
	if link_rat > 0.01:
		var lf_col: Color = Color(1.0, 0.84, 0.24, 0.96 * lp_p) if link_rdy else Color(0.32, 0.78, 1.0, 0.88)
		var lfw: float = (link_r.size.x - 4.0) * link_rat
		draw_rect(Rect2(link_r.position + Vector2(2.0, 2.0), Vector2(lfw, link_r.size.y - 4.0)), lf_col)
		draw_rect(Rect2(link_r.position + Vector2(2.0, 2.0), Vector2(lfw, 6.0)), Color(1.0, 0.98, 0.82, 0.32))
	for nt_i: int in range(1, 4):
		var nx_l: float = link_r.position.x + link_r.size.x * (float(nt_i) * 0.25)
		draw_line(Vector2(nx_l, link_r.position.y + 1.0), Vector2(nx_l, link_r.end.y - 1.0), Color(0.05, 0.04, 0.08, 0.65), 1.2)
	draw_rect(link_r, Color(1.0, 0.92, 0.44, 0.98 * lp_p) if link_rdy else Color(0.66, 0.54, 0.32, 0.82), false, 1.8 if link_rdy else 1.3)
	var l_txt: String = ("✦ [G] 합동 오의!" if link_dual else "✦ [G] LINK BURST!") if link_rdy else ("LINK %d%%" % int(roundf(link_gauge)))
	draw_string(font, link_r.position + Vector2(0.0, 16.0), l_txt, HORIZONTAL_ALIGNMENT_CENTER, link_r.size.x, 11, Color(0.08, 0.05, 0.02) if link_rdy else Color(0.92, 0.95, 1.0))
	draw_string(font, Vector2(link_r.position.x, link_r.end.y + 14.0), "[G] 연쇄 오의 게이지", HORIZONTAL_ALIGNMENT_CENTER, link_r.size.x, 9, Color(0.70, 0.72, 0.80))

	# 전투 중 상황별 스마트 키 프롬프트
	if context_prompt != "":
		var cp_p: float = 0.78 + sin(pulse_clock * 11.0) * 0.22
		var cpr: Rect2 = Rect2(440.0, 578.0, 400.0, 32.0)
		draw_rect(cpr, Color(0.05, 0.03, 0.06, 0.88 * cp_p))
		draw_rect(cpr, Color(context_col.r, context_col.g, context_col.b, 0.96 * cp_p), false, 2.0)
		draw_string(font, cpr.position + Vector2(0.0, 21.0), context_prompt, HORIZONTAL_ALIGNMENT_CENTER, cpr.size.x, 14, Color(1.0, 0.96, 0.84))
