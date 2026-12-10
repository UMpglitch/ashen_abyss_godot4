extends Control

const VisualPipelineMod = preload("res://scripts/visual_pipeline.gd")
const SettingsManagerMod = preload("res://scripts/settings_manager.gd")

var onboarding_hints: Array[Dictionary] = []
var dnd_ring_hud: Dictionary = {}
var show_go_arrow: bool = false

func _t(ko_s: String) -> String:
	var lm: Node = get_node_or_null("/root/LocaleManager")
	if lm != null and lm.has_method("tr_ui"):
		return str(lm.call("tr_ui", ko_s))
	return ko_s

var hp_ratio: float = 1.0
var hp_trail_ratio: float = 1.0
var hp_trail_hold_t: float = 0.0
var hp_shake_t: float = 0.0
var prev_hp_cur: int = 180
var hurt_vignette: float = 0.0
var hurt_dmg_val: int = 0
var hurt_dmg_pop: float = 0.0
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
var diablo_map_stage_idx: int = 0
var diablo_map_bg: Texture2D = null
var vfx_flames: Array[Texture2D] = []
var vfx_flames_gold: Array[Texture2D] = []
var icon_mega_stone: Texture2D = null
var mega_cutin: Dictionary = {}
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
var quest_chapter: String = ""
var quest_objective: String = ""
var story_dialogue: Dictionary = {}
var ach_toast: Dictionary = {}
var hud_keys_hint: String = "[I] 장비 · [U] 무술 · [O] 설정 · [ESC] 메뉴"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var typo: Dictionary = VisualPipelineMod.create_typography()
	ui_font = typo["ui_font"] as Font
	title_font = typo["title_font"] as Font

func update_state(data: Dictionary, dt: float) -> void:
	pulse_clock += dt
	var new_hp: int = int(data.get("hp", 100))
	hp_max = maxi(1, int(data.get("max_hp", 100)))
	if new_hp < prev_hp_cur and prev_hp_cur <= hp_max:
		hp_shake_t = 0.36
		hp_trail_hold_t = 0.32
	prev_hp_cur = new_hp
	hp_cur = new_hp
	hp_ratio = clampf(float(hp_cur) / float(hp_max), 0.0, 1.0)
	hp_shake_t = maxf(0.0, hp_shake_t - dt)
	hurt_vignette = clampf(float(data.get("hurt_vignette", 0.0)), 0.0, 1.0)
	hurt_dmg_val = int(data.get("hurt_dmg_val", 0))
	hurt_dmg_pop = maxf(0.0, float(data.get("hurt_dmg_pop", 0.0)))
	if hp_trail_ratio > hp_ratio:
		if hp_trail_hold_t > 0.0:
			hp_trail_hold_t = maxf(0.0, hp_trail_hold_t - dt)
		else:
			hp_trail_ratio = maxf(hp_ratio, hp_trail_ratio - dt * 0.36)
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
	var ob_v: Variant = data.get("onboarding_hints", [])
	onboarding_hints.clear()
	if ob_v is Array:
		for ob_it: Variant in (ob_v as Array):
			if ob_it is Dictionary:
				onboarding_hints.append(ob_it as Dictionary)
	var rh_v: Variant = data.get("dnd_ring_hud", {})
	dnd_ring_hud = (rh_v as Dictionary) if (rh_v is Dictionary) else {}
	show_go_arrow = bool(data.get("show_go_arrow", false))
	var rd_v: Variant = data.get("radar_data", {})
	if rd_v is Dictionary:
		radar_data = rd_v as Dictionary
	else:
		radar_data = {}
	map_hover_idx = int(data.get("map_hover_idx", -1))
	diablo_map_env = str(data.get("diablo_map_env", ""))
	diablo_map_lore = str(data.get("diablo_map_lore", ""))
	diablo_map_stage_idx = int(data.get("diablo_map_stage_idx", 0))
	var mbg_v: Variant = data.get("diablo_map_bg", null)
	diablo_map_bg = (mbg_v as Texture2D) if (mbg_v is Texture2D) else null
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
	var mc_v: Variant = data.get("mega_cutin", {})
	if mc_v is Dictionary:
		mega_cutin = mc_v as Dictionary
	else:
		mega_cutin = {}
	quest_chapter = str(data.get("quest_chapter", ""))
	quest_objective = str(data.get("quest_objective", ""))
	var sd_v: Variant = data.get("story_dialogue", {})
	if sd_v is Dictionary:
		story_dialogue = sd_v as Dictionary
	else:
		story_dialogue = {}
	var ac_v: Variant = data.get("ach_toast", {})
	if ac_v is Dictionary:
		ach_toast = ac_v as Dictionary
	else:
		ach_toast = {}
	hud_keys_hint = str(data.get("hud_keys_hint", "[I] 장비 · [U] 무술 · [O] 설정 · [ESC] 메뉴"))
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
	_draw_hurt_vignette()
	# 2D 카잔 미니멀 다크 액션 HUD (뱀서류 좌측 자동스킬·우상단 레이더/목적지 스포일러 제거!)
	_draw_top_left_bars(font)
	_draw_shrine_buff_bar(font)
	_draw_bottom_left_slots(font)
	_draw_khazan_spirit_orbs(font)
	_draw_mega_cutin(tfont, font)
	_draw_top_right_badges(font)
	_draw_combo_counter(font)
	_draw_diablo_automap(font)
	_draw_lord_boss_bar(tfont, font)
	_draw_elden_banner(tfont)
	_draw_link_burst_cutin(tfont, font)
	_draw_boss_intro_cutin(tfont)
	_draw_story_dialogue(tfont, font)
	_draw_achievement_toast(tfont, font)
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

func _draw_hurt_vignette() -> void:
	# 상시 묵직한 다크판타지 외곽 시네마틱 비네트 (화면 전체에 깊이감·중량감 부여!)
	for di_v: int in range(3):
		var d_in: float = float(di_v) * 28.0
		var d_th: float = 30.0
		var d_a: float = 0.26 - float(di_v) * 0.08
		var dark_v: Color = Color(0.010, 0.008, 0.016, d_a)
		draw_rect(Rect2(d_in, d_in, 1280.0 - d_in * 2.0, d_th), dark_v)
		draw_rect(Rect2(d_in, 720.0 - d_in - d_th, 1280.0 - d_in * 2.0, d_th), dark_v)
		draw_rect(Rect2(d_in, d_in + d_th, d_th, 720.0 - (d_in + d_th) * 2.0), dark_v)
		draw_rect(Rect2(1280.0 - d_in - d_th, d_in + d_th, d_th, 720.0 - (d_in + d_th) * 2.0), dark_v)

	# 하데스 II · 디아블로 IV · 할로우 나이트 스타일 피격 화면 외곽 진홍 비네트 + 저체력 심박 경고!
	var low_hp_pulse: float = 0.0
	if hp_ratio < 0.30 and hp_cur > 0:
		low_hp_pulse = (0.35 + 0.30 * absf(sin(pulse_clock * 3.8))) * clampf((0.30 - hp_ratio) / 0.25, 0.35, 1.0)
	var v_a: float = maxf(hurt_vignette * 0.85, low_hp_pulse)
	if v_a <= 0.01:
		return
	for vi: int in range(4):
		var inset: float = float(vi) * 26.0
		var thick: float = 28.0
		var layer_a: float = v_a * (0.28 - float(vi) * 0.062)
		var col_v: Color = Color(0.72, 0.04, 0.06, layer_a)
		draw_rect(Rect2(inset, inset, 1280.0 - inset * 2.0, thick), col_v)
		draw_rect(Rect2(inset, 720.0 - inset - thick, 1280.0 - inset * 2.0, thick), col_v)
		draw_rect(Rect2(inset, inset + thick, thick, 720.0 - (inset + thick) * 2.0), col_v)
		draw_rect(Rect2(1280.0 - inset - thick, inset + thick, thick, 720.0 - (inset + thick) * 2.0), col_v)

func _draw_screen_wipe() -> void:
	if wipe_t <= 0.01:
		return
	# 깔끔한 다크판타지 흑요석 암전 페이드 (화면 가로지르는 대각선 붉은 줄 완전 제거!)
	var ease_w: float = clampf(wipe_t * wipe_t * (3.0 - 2.0 * wipe_t), 0.0, 1.0)
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.014, 0.010, 0.020, 0.86 * ease_w))

func _draw_tapered_bar(pos: Vector2, w: float, h: float, slant: float, fill_ratio: float, bg_col: Color, fill_col: Color, hi_col: Color, border_col: Color, trail_ratio: float = -1.0, trail_col: Color = Color(0.95, 0.72, 0.24, 0.90)) -> void:
	# 딱딱한 90° 직사각형 탈피 -> 검날처럼 우측 끝이 사선으로 깎인 유기적 다크 판타지 게이지 바!
	var sl: float = minf(slant, w * 0.25)
	var bg_pts: PackedVector2Array = PackedVector2Array([
		pos, Vector2(pos.x + w, pos.y), Vector2(pos.x + w - sl, pos.y + h), Vector2(pos.x, pos.y + h)
	])
	var sh_pts: PackedVector2Array = PackedVector2Array([
		pos + Vector2(0.0, 2.0), Vector2(pos.x + w, pos.y + 2.0),
		Vector2(pos.x + w - sl, pos.y + h + 2.0), Vector2(pos.x, pos.y + h + 2.0)
	])
	draw_colored_polygon(sh_pts, Color(0.0, 0.0, 0.0, 0.52))
	draw_colored_polygon(bg_pts, bg_col)
	if trail_ratio > fill_ratio and trail_ratio > 0.01:
		var tw: float = maxf(2.0, (w - 3.0) * clampf(trail_ratio, 0.0, 1.0))
		var tsl: float = sl * clampf(trail_ratio, 0.0, 1.0)
		var t_pts: PackedVector2Array = PackedVector2Array([
			pos + Vector2(1.5, 1.5), Vector2(pos.x + 1.5 + tw, pos.y + 1.5),
			Vector2(pos.x + 1.5 + maxf(1.0, tw - tsl), pos.y + h - 1.5), Vector2(pos.x + 1.5, pos.y + h - 1.5)
		])
		draw_colored_polygon(t_pts, trail_col)
	if fill_ratio > 0.005:
		var fw: float = maxf(2.0, (w - 3.0) * clampf(fill_ratio, 0.0, 1.0))
		var fsl: float = sl * clampf(fill_ratio, 0.0, 1.0)
		var f_pts: PackedVector2Array = PackedVector2Array([
			pos + Vector2(1.5, 1.5), Vector2(pos.x + 1.5 + fw, pos.y + 1.5),
			Vector2(pos.x + 1.5 + maxf(1.0, fw - fsl), pos.y + h - 1.5), Vector2(pos.x + 1.5, pos.y + h - 1.5)
		])
		draw_colored_polygon(f_pts, fill_col)
		var hi_h: float = maxf(2.0, h * 0.34)
		var h_pts: PackedVector2Array = PackedVector2Array([
			pos + Vector2(1.5, 1.5), Vector2(pos.x + 1.5 + fw, pos.y + 1.5),
			Vector2(pos.x + 1.5 + maxf(1.0, fw - fsl * 0.35), pos.y + 1.5 + hi_h), Vector2(pos.x + 1.5, pos.y + 1.5 + hi_h)
		])
		draw_colored_polygon(h_pts, hi_col)
	draw_polyline(PackedVector2Array([bg_pts[0], bg_pts[1], bg_pts[2], bg_pts[3], bg_pts[0]]), border_col, 1.35)

func _draw_top_left_bars(font: Font) -> void:
	# 엘든 링 × 하데스 스타일: 외곽 사각 박스 완전 제거! 원형 황금 문장 + 사선 검날형 게이지 바!
	var cx: float = 38.0
	var cy: float = 42.0
	# 문장 뒤 은은한 암전 후광 (사각 박스 없음!)
	draw_circle(Vector2(cx, cy), 30.0, Color(0.015, 0.012, 0.024, 0.56))
	draw_circle(Vector2(cx, cy), 20.5, Color(0.055, 0.042, 0.078, 0.96))
	draw_arc(Vector2(cx, cy), 20.5, 0.0, TAU, 32, Color(0.90, 0.72, 0.34, 0.96), 2.0)
	draw_arc(Vector2(cx, cy), 16.5, 0.0, TAU, 28, Color(hero_accent.r, hero_accent.g, hero_accent.b, 0.45), 1.1)
	# 4방위 미세 황금 세공 점
	for ang_c: float in [0.0, PI * 0.5, PI, PI * 1.5]:
		draw_circle(Vector2(cx + cos(ang_c) * 20.5, cy + sin(ang_c) * 20.5), 2.1, Color(1.0, 0.88, 0.46, 0.96))
	draw_string_outline(font, Vector2(cx - 14.0, cy + 5.0), str(hero_level), HORIZONTAL_ALIGNMENT_CENTER, 28.0, 14, 3, Color(0.02, 0.01, 0.02, 0.95))
	draw_string(font, Vector2(cx - 14.0, cy + 5.0), str(hero_level), HORIZONTAL_ALIGNMENT_CENTER, 28.0, 14, Color(1.0, 0.94, 0.72))

	# 상단 행: 영웅 이름 (불필요한 태세 잡키 제거 -> 깔끔한 다크판타지 타이포!)
	var bx: float = 64.0
	var hn_t: String = _t(hero_name)
	draw_string_outline(font, Vector2(bx, 24.0), hn_t, HORIZONTAL_ALIGNMENT_LEFT, 220.0, 14, 3, Color(0.02, 0.01, 0.02, 0.94))
	draw_string(font, Vector2(bx, 24.0), hn_t, HORIZONTAL_ALIGNMENT_LEFT, 220.0, 14, Color(0.98, 0.93, 0.78))

	# 1) 검날형 진홍 HP 바 (피격 시 흔들림 + 백금 잔상 지연 감소 + '-XX' 즉시 표시!)
	var shk_p: float = clampf(hp_shake_t / 0.36, 0.0, 1.0)
	var hp_off: Vector2 = Vector2(sin(pulse_clock * 64.0) * 5.0 * shk_p, cos(pulse_clock * 52.0) * 2.4 * shk_p) if shk_p > 0.0 else Vector2.ZERO
	var hp_fill_c: Color = Color(1.0, 0.34, 0.30, 0.98) if shk_p > 0.45 else Color(0.76, 0.12, 0.16, 0.98)
	var hp_border_c: Color = Color(1.0, 0.92, 0.84, 0.98) if shk_p > 0.35 else (Color(1.0, 0.30, 0.28, 0.95) if hp_ratio < 0.30 else Color(0.86, 0.68, 0.32, 0.88))
	_draw_tapered_bar(
		Vector2(bx, 29.0) + hp_off, 258.0, 15.0, 11.0, hp_ratio,
		Color(0.04, 0.025, 0.045, 0.88), hp_fill_c, Color(0.98, 0.36, 0.34, 0.72),
		hp_border_c, hp_trail_ratio, Color(1.0, 0.92, 0.56, 0.96)
	)
	draw_string_outline(font, Vector2(bx + 174.0, 40.5) + hp_off, "%d / %d" % [hp_cur, hp_max], HORIZONTAL_ALIGNMENT_RIGHT, 70.0, 11, 2, Color(0.02, 0.01, 0.02, 0.92))
	draw_string(font, Vector2(bx + 174.0, 40.5) + hp_off, "%d / %d" % [hp_cur, hp_max], HORIZONTAL_ALIGNMENT_RIGHT, 70.0, 11, Color(1.0, 0.56, 0.52, 1.0) if shk_p > 0.25 else Color(1.0, 0.96, 0.92, 0.96))
	if hurt_dmg_pop > 0.0 and hurt_dmg_val > 0:
		var pop_a: float = clampf(hurt_dmg_pop / 0.45, 0.0, 1.0)
		var pop_y: float = 41.0 - (1.05 - hurt_dmg_pop) * 14.0
		draw_string_outline(font, Vector2(bx + 264.0, pop_y), "-%d" % hurt_dmg_val, HORIZONTAL_ALIGNMENT_LEFT, 68.0, 15, 3, Color(0.02, 0.005, 0.01, 0.96 * pop_a))
		draw_string(font, Vector2(bx + 264.0, pop_y), "-%d" % hurt_dmg_val, HORIZONTAL_ALIGNMENT_LEFT, 68.0, 15, Color(1.0, 0.32, 0.28, pop_a))

	# 2) 검날형 에메랄드 스태미나 바 + 성광 바
	var st_border: Color = Color(1.0, 0.92, 0.48, 0.98) if parry_active else (Color(0.55, 0.88, 1.0, 0.95) if is_guarding else Color(0.52, 0.46, 0.32, 0.76))
	_draw_tapered_bar(
		Vector2(bx, 48.0), 184.0, 9.0, 7.0, stamina_ratio,
		Color(0.035, 0.04, 0.05, 0.86), Color(0.16, 0.66, 0.36, 0.98), Color(0.48, 0.94, 0.60, 0.72), st_border
	)
	var h_glow: float = 0.86 + sin(pulse_clock * 7.0) * 0.14 if holy_ratio > 0.7 else 1.0
	_draw_tapered_bar(
		Vector2(bx + 186.0, 48.0), 58.0, 9.0, 7.0, holy_ratio,
		Color(0.05, 0.04, 0.03, 0.86), Color(1.0, 0.82 * h_glow, 0.28, 0.96), Color(1.0, 0.96, 0.68, 0.68), Color(0.76, 0.60, 0.28, 0.78)
	)
	# 슬림 XP 불씨 선
	draw_line(Vector2(bx, 61.5), Vector2(bx + 236.0, 61.5), Color(0.08, 0.06, 0.10, 0.72), 2.5)
	if xp_ratio > 0.0:
		draw_line(Vector2(bx, 61.5), Vector2(bx + 236.0 * xp_ratio, 61.5), Color(0.95, 0.66, 0.28, 0.94), 2.5)

	# 3) 리본형 상태 칩 (사각 박스 없이 깔끔한 사선 리본!)
	var next_y_tl: float = 69.0
	if sp_avail > 0:
		var sp_p: float = 0.72 + sin(pulse_clock * 5.0) * 0.28
		var sp_poly: PackedVector2Array = PackedVector2Array([
			Vector2(bx, next_y_tl), Vector2(bx + 132.0, next_y_tl),
			Vector2(bx + 122.0, next_y_tl + 18.0), Vector2(bx, next_y_tl + 18.0)
		])
		draw_colored_polygon(sp_poly, Color(0.07, 0.04, 0.03, 0.76))
		draw_line(Vector2(bx, next_y_tl), Vector2(bx, next_y_tl + 18.0), Color(1.0, 0.84, 0.34, 0.72 + 0.28 * sp_p), 2.5)
		var u_key_s: String = SettingsManagerMod.get_key_label("skill_tree_u")
		var sp_txt: String = _t("✦ SP %d · [%s] 수련" % [sp_avail, u_key_s])
		draw_string(font, Vector2(bx + 8.0, next_y_tl + 13.0), sp_txt, HORIZONTAL_ALIGNMENT_LEFT, 124.0, 10, Color(1.0, 0.92, 0.56))
		next_y_tl += 21.0
	if blood_text != "" and blood_ratio > 0.0:
		var bl_poly: PackedVector2Array = PackedVector2Array([
			Vector2(bx, next_y_tl), Vector2(bx + 238.0, next_y_tl),
			Vector2(bx + 228.0, next_y_tl + 18.0), Vector2(bx, next_y_tl + 18.0)
		])
		draw_colored_polygon(bl_poly, Color(0.06, 0.02, 0.035, 0.78))
		draw_line(Vector2(bx, next_y_tl + 17.0), Vector2(bx + 228.0 * blood_ratio, next_y_tl + 17.0), blood_col, 2.2)
		draw_line(Vector2(bx, next_y_tl), Vector2(bx, next_y_tl + 18.0), blood_col, 2.5)
		draw_string(font, Vector2(bx + 8.0, next_y_tl + 12.5), blood_text, HORIZONTAL_ALIGNMENT_LEFT, 222.0, 10, Color(1.0, 0.92, 0.86))

func _draw_bar_frame(rect: Rect2, border_col: Color) -> void:
	draw_rect(Rect2(rect.position + Vector2(0.0, 1.0), rect.size), Color(0.0, 0.0, 0.0, 0.58))
	draw_rect(rect, Color(0.045, 0.04, 0.068, 0.94))
	draw_rect(rect, border_col, false, 1.2)

func _draw_oct_socket(ctr: Vector2, rad: float, border_col: Color, glow: bool, is_royal: bool = false) -> void:
	# 딱딱한 정사각형 대신 8각 모따기 고딕 메달 소켓 (디아블로 IV × 하데스 감성!)
	var c_cut: float = rad * 0.42
	var pts: PackedVector2Array = PackedVector2Array([
		ctr + Vector2(-rad + c_cut, -rad), ctr + Vector2(rad - c_cut, -rad),
		ctr + Vector2(rad, -rad + c_cut), ctr + Vector2(rad, rad - c_cut),
		ctr + Vector2(rad - c_cut, rad), ctr + Vector2(-rad + c_cut, rad),
		ctr + Vector2(-rad, rad - c_cut), ctr + Vector2(-rad, -rad + c_cut)
	])
	var sh_pts: PackedVector2Array = PackedVector2Array()
	for p_s: Vector2 in pts:
		sh_pts.append(p_s + Vector2(0.0, 3.0))
	draw_colored_polygon(sh_pts, Color(0.0, 0.0, 0.0, 0.65))
	if glow:
		var ga: float = 0.20 + sin(pulse_clock * 5.2) * 0.10
		draw_circle(ctr, rad * 1.28, Color(border_col.r, border_col.g, border_col.b, ga))
	draw_colored_polygon(pts, Color(0.032, 0.026, 0.052, 0.94))
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[4], pts[5], pts[6], pts[7], pts[0]]), border_col, 2.2 if is_royal else 1.8)
	if is_royal:
		# 로열 골드 Q 비기 4방위 다이아몬드 세공
		for r_off: Vector2 in [Vector2(0.0, -rad - 2.0), Vector2(rad + 2.0, 0.0), Vector2(0.0, rad + 2.0), Vector2(-rad - 2.0, 0.0)]:
			draw_circle(ctr + r_off, 2.6, Color(1.0, 0.92, 0.48, 0.96))

func _draw_bottom_left_slots(font: Font) -> void:
	# 외곽 네모 박스 완전 제거! 바닥에 은은한 암전 페이드 위로 둥근 물약 구슬 + 8각 스킬 메달 부유!
	draw_rect(Rect2(0.0, 622.0, 700.0, 98.0), Color(0.015, 0.010, 0.022, 0.36))
	draw_line(Vector2(18.0, 708.0), Vector2(656.0, 708.0), Color(0.76, 0.58, 0.28, 0.28), 1.0)

	var cy: float = 666.0

	# 슬롯 0: 디아블로 스타일 '원형 루비 생명 물약 구슬' [R] (네모 틀 ZERO!)
	var c0: Vector2 = Vector2(46.0, cy)
	var orb_r: float = 27.0
	draw_circle(c0 + Vector2(0.0, 3.0), orb_r + 2.0, Color(0.0, 0.0, 0.0, 0.68))
	if potions > 0 and hp_ratio < 0.42:
		draw_circle(c0, orb_r + 6.0 + sin(pulse_clock * 7.0) * 2.5, Color(1.0, 0.22, 0.24, 0.26))
	draw_circle(c0, orb_r, Color(0.055, 0.020, 0.036, 0.96))
	if potions > 0:
		# 구슬 내부 일렁이는 붉은 물약 액체
		var pot_rat: float = clampf(float(potions) / 3.0, 0.32, 1.0)
		var liq_r: float = orb_r - 3.0
		var slosh: float = sin(pulse_clock * 3.4) * 1.5
		var top_y: float = c0.y + liq_r - (liq_r * 2.0) * pot_rat + slosh
		var liq_pts: PackedVector2Array = PackedVector2Array()
		for ai: int in range(25):
			var ang: float = lerpf(0.0, TAU, float(ai) / 24.0)
			var vx: float = c0.x + cos(ang) * liq_r
			var vy: float = maxf(top_y, c0.y + sin(ang) * liq_r)
			liq_pts.append(Vector2(vx, vy))
		if liq_pts.size() >= 3:
			draw_colored_polygon(liq_pts, Color(0.72, 0.09, 0.16, 0.62))
	if icon_potion != null:
		draw_texture_rect(icon_potion, Rect2(c0 - Vector2(20.0, 20.0), Vector2(40.0, 40.0)), false, Color.WHITE if potions > 0 else Color(0.42, 0.40, 0.46, 0.78))
	# 유리 구슬 반사 하이라이트 + 금빛 세공 원형 링
	draw_arc(c0, orb_r - 3.5, -2.55, -1.45, 14, Color(1.0, 0.92, 0.94, 0.42), 2.2)
	var p_rim: Color = Color(0.94, 0.36, 0.34, 0.96) if potions > 0 else Color(0.44, 0.40, 0.46, 0.80)
	draw_arc(c0, orb_r, 0.0, TAU, 36, p_rim, 2.2)
	draw_arc(c0, orb_r + 2.5, -0.5, PI + 0.5, 24, Color(0.86, 0.68, 0.32, 0.72), 1.4)
	# 원형 잔량 진주 메달
	var mc0: Vector2 = c0 + Vector2(18.0, 17.0)
	draw_circle(mc0, 9.5, Color(0.04, 0.025, 0.05, 0.98))
	draw_arc(mc0, 9.5, 0.0, TAU, 18, Color(0.96, 0.76, 0.34, 0.95) if potions > 0 else Color(0.44, 0.42, 0.48, 0.78), 1.4)
	draw_string(font, mc0 + Vector2(-9.0, 4.0), str(potions), HORIZONTAL_ALIGNMENT_CENTER, 18.0, 11, Color(1.0, 0.95, 0.80) if potions > 0 else Color(0.55, 0.55, 0.60))
	_draw_keycap(font, Vector2(c0.x, cy + 38.0), SettingsManagerMod.get_key_label("potion_r"))

	# 슬롯 1: 8각 가드·직전 패링 메달 [RMB]
	var c1: Vector2 = Vector2(114.0, cy)
	var shield_glow: bool = is_guarding or parry_active or guard_flash > 0.1
	var s_border: Color = Color(1.0, 0.92, 0.42, 1.0) if parry_active else (Color(0.96, 0.80, 0.38, 0.98) if is_guarding else Color(0.80, 0.64, 0.32, 0.92))
	_draw_oct_socket(c1, 25.0, s_border, shield_glow, false)
	if icon_guard != null:
		var gtint: Color = Color(1.20, 1.14, 0.96) if parry_active else (Color(1.06, 1.02, 0.96) if is_guarding else Color(0.94, 0.92, 0.90))
		draw_texture_rect(icon_guard, Rect2(c1 - Vector2(19.0, 19.0), Vector2(38.0, 38.0)), false, gtint)
	if parry_active or guard_flash > 0.1:
		draw_circle(c1, 21.0, Color(1.0, 0.92, 0.48, 0.24))
	_draw_keycap(font, Vector2(c1.x, cy + 38.0), SettingsManagerMod.get_key_label("guard_c"))

	# 슬롯 2: 8각 영혼 회피 대시 메달 [SPACE] (Shift 호환)
	var c2: Vector2 = Vector2(174.0, cy)
	var dash_ready: bool = dash_cd <= 0.0
	_draw_oct_socket(c2, 25.0, Color(0.46, 0.84, 0.98, 0.92) if dash_ready else Color(0.38, 0.36, 0.44, 0.78), false, false)
	if icon_dash != null:
		draw_texture_rect(icon_dash, Rect2(c2 - Vector2(19.0, 19.0), Vector2(38.0, 38.0)), false, Color.WHITE if dash_ready else Color(0.45, 0.45, 0.54, 0.78))
	if not dash_ready:
		var dr: float = clampf(dash_cd / dash_max_cd, 0.0, 1.0)
		draw_arc(c2, 20.0, -PI * 0.5, -PI * 0.5 + TAU * dr, 24, Color(0.42, 0.86, 1.0, 0.88), 3.2)
		draw_string_outline(font, c2 + Vector2(-20.0, 5.0), "%.1f" % dash_cd, HORIZONTAL_ALIGNMENT_CENTER, 40.0, 13, 3, Color(0.02, 0.01, 0.02, 0.95))
		draw_string(font, c2 + Vector2(-20.0, 5.0), "%.1f" % dash_cd, HORIZONTAL_ALIGNMENT_CENTER, 40.0, 13, Color(0.75, 0.96, 1.0))
	_draw_keycap(font, Vector2(c2.x, cy + 38.0), SettingsManagerMod.get_key_label("dash"))

	# 슬롯 3: 8각 로열 골드 영웅 고유 비기 [Q]
	var c3: Vector2 = Vector2(238.0, cy - 1.0)
	var q_ready: bool = q_cd <= 0.0
	var q_border: Color = Color(1.0, 0.88, 0.38, 1.0) if q_ready else Color(0.42, 0.40, 0.46, 0.78)
	_draw_oct_socket(c3, 27.0, q_border, q_ready, true)
	if icon_q != null:
		draw_texture_rect(icon_q, Rect2(c3 - Vector2(20.0, 20.0), Vector2(40.0, 40.0)), false, Color.WHITE if q_ready else Color(0.42, 0.40, 0.48, 0.82))
	else:
		draw_circle(c3, 12.0, hero_accent if q_ready else Color(0.4, 0.4, 0.4, 0.7))
	if not q_ready:
		var qr: float = clampf(q_cd / q_max_cd, 0.0, 1.0)
		draw_arc(c3, 22.0, -PI * 0.5, -PI * 0.5 + TAU * qr, 28, Color(1.0, 0.82, 0.34, 0.90), 3.4)
		draw_string_outline(font, c3 + Vector2(-22.0, 5.0), "%.1f" % q_cd, HORIZONTAL_ALIGNMENT_CENTER, 44.0, 14, 3, Color(0.02, 0.01, 0.02, 0.95))
		draw_string(font, c3 + Vector2(-22.0, 5.0), "%.1f" % q_cd, HORIZONTAL_ALIGNMENT_CENTER, 44.0, 14, Color(1.0, 0.94, 0.74))
	_draw_keycap(font, Vector2(c3.x, cy + 38.0), SettingsManagerMod.get_key_label("skill_q"))

func _draw_slot_frame(rect: Rect2, border_col: Color, glow: bool) -> void:
	_draw_oct_socket(rect.get_center(), rect.size.x * 0.48, border_col, glow, false)

func _draw_keycap(font: Font, center_pos: Vector2, txt: String) -> void:
	var kw: float = maxf(24.0, float(txt.length()) * 6.8 + 8.0)
	draw_string_outline(font, Vector2(center_pos.x - kw * 0.5, center_pos.y + 3.0), txt, HORIZONTAL_ALIGNMENT_CENTER, kw, 10, 3, Color(0.02, 0.01, 0.02, 0.95))
	draw_string(font, Vector2(center_pos.x - kw * 0.5, center_pos.y + 3.0), txt, HORIZONTAL_ALIGNMENT_CENTER, kw, 10, Color(0.96, 0.90, 0.72))

func _draw_top_right_badges(font: Font) -> void:
	# 우상단 사각 박스 완전 제거 -> 엘든 링 × 고스트 오브 쓰시마 미니멀 골드 언더라인 & 오픈 타이포!
	var rx: float = 1006.0
	var rw: float = 256.0
	if location_text != "":
		var loc_t: String = _t(location_text)
		draw_string_outline(font, Vector2(rx, 28.0), loc_t, HORIZONTAL_ALIGNMENT_LEFT, 168.0, 12, 3, Color(0.02, 0.01, 0.02, 0.94))
		draw_string(font, Vector2(rx, 28.0), loc_t, HORIZONTAL_ALIGNMENT_LEFT, 168.0, 12, Color(0.92, 0.90, 0.94))
	var cc: Vector2 = Vector2(rx + rw - 64.0, 23.0)
	draw_circle(cc, 7.2, Color(0.98, 0.78, 0.24, 1.0))
	draw_arc(cc, 7.2, 0.0, TAU, 18, Color(1.0, 0.95, 0.64, 0.96), 1.3)
	draw_string_outline(font, Vector2(rx + rw - 54.0, 28.5), "%d" % gold, HORIZONTAL_ALIGNMENT_RIGHT, 52.0, 15, 3, Color(0.02, 0.01, 0.02, 0.94))
	draw_string(font, Vector2(rx + rw - 54.0, 28.5), "%d" % gold, HORIZONTAL_ALIGNMENT_RIGHT, 52.0, 15, Color(1.0, 0.92, 0.56))
	# 유려한 금빛 구분선 + 중앙 마름모
	draw_line(Vector2(rx, 36.0), Vector2(rx + rw, 36.0), Color(0.86, 0.68, 0.32, 0.72), 1.3)
	draw_circle(Vector2(rx + rw, 36.0), 2.2, Color(1.0, 0.88, 0.44, 0.94))
	var kh_t: String = _t(hud_keys_hint)
	draw_string_outline(font, Vector2(rx - 44.0, 52.0), kh_t, HORIZONTAL_ALIGNMENT_RIGHT, rw + 44.0, 10, 3, Color(0.02, 0.01, 0.02, 0.92))
	draw_string(font, Vector2(rx - 44.0, 52.0), kh_t, HORIZONTAL_ALIGNMENT_RIGHT, rw + 44.0, 10, Color(0.88, 0.82, 0.64))
	# 요즘 게임 스타일 미니멀 현재 챕터·목표 트래커 (우상단 1줄 내비게이션!)
	if quest_objective != "" and not bool(story_dialogue.get("active", false)):
		var qy: float = 68.0
		var qr_w: float = 316.0
		var qr_x: float = 1262.0 - qr_w
		draw_rect(Rect2(qr_x, qy, qr_w, 36.0), Color(0.03, 0.024, 0.042, 0.66))
		draw_line(Vector2(qr_x + qr_w, qy + 2.0), Vector2(qr_x + qr_w, qy + 34.0), Color(0.98, 0.78, 0.32, 0.92), 2.5)
		var q_pulse: float = 0.72 + 0.28 * sin(pulse_clock * 3.8)
		var dm_q: PackedVector2Array = PackedVector2Array([
			Vector2(qr_x + 12.0, qy + 13.0), Vector2(qr_x + 17.0, qy + 18.0),
			Vector2(qr_x + 12.0, qy + 23.0), Vector2(qr_x + 7.0, qy + 18.0)
		])
		draw_colored_polygon(dm_q, Color(1.0, 0.84, 0.36, q_pulse))
		if quest_chapter != "":
			var qc_t: String = _t(quest_chapter)
			draw_string_outline(font, Vector2(qr_x + 24.0, qy + 14.0), qc_t, HORIZONTAL_ALIGNMENT_LEFT, qr_w - 32.0, 10, 2, Color(0.02, 0.01, 0.02, 0.94))
			draw_string(font, Vector2(qr_x + 24.0, qy + 14.0), qc_t, HORIZONTAL_ALIGNMENT_LEFT, qr_w - 32.0, 10, Color(1.0, 0.84, 0.42))
		var qo_t: String = _t(quest_objective)
		draw_string_outline(font, Vector2(qr_x + 24.0, qy + 30.0), qo_t, HORIZONTAL_ALIGNMENT_LEFT, qr_w - 32.0, 12, 3, Color(0.02, 0.01, 0.02, 0.95))
		draw_string(font, Vector2(qr_x + 24.0, qy + 30.0), qo_t, HORIZONTAL_ALIGNMENT_LEFT, qr_w - 32.0, 12, Color(0.95, 0.94, 0.90))

func _draw_story_dialogue(tfont: Font, font: Font) -> void:
	if not bool(story_dialogue.get("active", false)):
		return
	var elapsed: float = maxf(0.0, float(story_dialogue.get("elapsed", 0.0)))
	var fade: float = clampf(elapsed / 0.22, 0.0, 1.0)
	var slide_y: float = lerpf(24.0, 0.0, 1.0 - pow(1.0 - fade, 3.0))
	var accent: Color = story_dialogue.get("col", Color(0.92, 0.76, 0.38)) as Color
	var gold: Color = Color(0.84, 0.68, 0.36)
	var speaker: String = str(story_dialogue.get("speaker", ""))
	var role: String = str(story_dialogue.get("role", ""))
	var full_txt: String = str(story_dialogue.get("text", ""))
	var vis_chars: int = int(story_dialogue.get("vis_chars", full_txt.length()))
	var shown_txt: String = full_txt.substr(0, clampi(vis_chars, 0, full_txt.length()))
	var cur_i: int = int(story_dialogue.get("idx", 0))
	var total_i: int = maxi(1, int(story_dialogue.get("total", 1)))
	var done_typing: bool = vis_chars >= full_txt.length()

	# 부드러운 하단 그라데이션 시네마틱 비네팅 (투박한 검은 직사각형 띠 제거!)
	for gi: int in range(6):
		var gf: float = float(gi + 1) / 6.0
		draw_rect(Rect2(0.0, 480.0 + float(gi) * 40.0, 1280.0, 42.0), Color(0.012, 0.010, 0.020, 0.14 * gf * fade))

	# 디아블로 IV × 하데스 II 스타일 중앙 부유 조각 흑요석-금박 대화판 (좌우 여백 + 이중 필리그리 프레임!)
	var box: Rect2 = Rect2(190.0, 534.0 + slide_y, 900.0, 152.0)
	# 부드러운 외곽 드롭 섀도우
	draw_rect(Rect2(box.position + Vector2(-4.0, 6.0), box.size + Vector2(8.0, 6.0)), Color(0.0, 0.0, 0.0, 0.56 * fade))
	# 다층 흑요석 글래스 바탕
	draw_rect(box, Color(0.048, 0.040, 0.064, 0.94 * fade))
	draw_rect(Rect2(box.position.x, box.position.y, box.size.x, 42.0), Color(0.09, 0.072, 0.115, 0.42 * fade))
	# 이중 앤티크 골드 필리그리 테두리
	draw_rect(box, Color(gold.r, gold.g, gold.b, 0.72 * fade), false, 1.5)
	draw_rect(box.grow(-4.0), Color(gold.r, gold.g, gold.b, 0.24 * fade), false, 1.0)
	# 4모서리 브론즈 다이아몬드 세공 브래킷
	var corners: Array[Vector2] = [
		box.position, Vector2(box.end.x, box.position.y),
		box.end, Vector2(box.position.x, box.end.y)
	]
	for cp_d: Vector2 in corners:
		var dm_c: PackedVector2Array = PackedVector2Array([
			cp_d + Vector2(0.0, -4.0), cp_d + Vector2(4.0, 0.0),
			cp_d + Vector2(0.0, 4.0), cp_d + Vector2(-4.0, 0.0)
		])
		draw_colored_polygon(dm_c, Color(0.95, 0.80, 0.44, 0.92 * fade))
	# 상단 중앙 문장 다이아몬드
	var mid_top: Vector2 = Vector2(box.get_center().x, box.position.y)
	draw_line(mid_top + Vector2(-90.0, 0.0), mid_top + Vector2(90.0, 0.0), Color(accent.r, accent.g, accent.b, 0.85 * fade), 2.0)
	draw_colored_polygon(PackedVector2Array([
		mid_top + Vector2(0.0, -5.0), mid_top + Vector2(6.0, 0.0),
		mid_top + Vector2(0.0, 5.0), mid_top + Vector2(-6.0, 0.0)
	]), Color(1.0, 0.90, 0.56, 0.96 * fade))

	# 좌측 돌출형 조각 초상화 메달 프레임 (화자 클래스 은은한 후광 + 이중 브론즈 베벨!)
	var tx_start: float = box.position.x + 34.0
	var ptex: Texture2D = story_dialogue.get("portrait", null) as Texture2D
	if ptex != null:
		var pr: Rect2 = Rect2(box.position.x + 24.0, box.position.y - 20.0, 126.0, 150.0)
		draw_rect(Rect2(pr.position + Vector2(0.0, 6.0), pr.size + Vector2(4.0, 4.0)), Color(0.0, 0.0, 0.0, 0.62 * fade))
		draw_rect(pr.grow(4.0), Color(0.035, 0.028, 0.048, 0.98 * fade))
		draw_rect(pr, Color(0.075, 0.062, 0.105, 0.96 * fade))
		draw_texture_rect(ptex, pr, false, Color(1.0, 1.0, 1.0, fade))
		# 초상화 하단 은은한 암전 그라데이션 & 이중 금테
		draw_rect(Rect2(pr.position.x, pr.end.y - 24.0, pr.size.x, 24.0), Color(0.02, 0.015, 0.03, 0.46 * fade))
		draw_rect(pr.grow(4.0), Color(gold.r, gold.g, gold.b, 0.84 * fade), false, 1.6)
		draw_rect(pr, Color(accent.r, accent.g, accent.b, 0.58 * fade), false, 1.2)
		tx_start = box.position.x + 174.0

	# 화자 이름 & 세련된 반투명 직함 칩 + 하단 헤어라인 구분선
	var title_y: float = box.position.y + 34.0
	draw_string_outline(tfont, Vector2(tx_start, title_y), speaker, HORIZONTAL_ALIGNMENT_LEFT, 420.0, 19, 3, Color(0.02, 0.01, 0.02, 0.96 * fade))
	draw_string(tfont, Vector2(tx_start, title_y), speaker, HORIZONTAL_ALIGNMENT_LEFT, 420.0, 19, Color(0.98, 0.92, 0.74, fade))
	if role != "":
		var sp_w: float = tfont.get_string_size(speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		var pill_x: float = tx_start + sp_w + 14.0
		var role_w: float = clampf(font.get_string_size(role, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 18.0, 64.0, 260.0)
		var pill_r: Rect2 = Rect2(pill_x, title_y - 16.0, role_w, 20.0)
		draw_rect(pill_r, Color(accent.r * 0.24, accent.g * 0.20, accent.b * 0.16, 0.65 * fade))
		draw_rect(pill_r, Color(accent.r, accent.g, accent.b, 0.45 * fade), false, 1.0)
		draw_string(font, Vector2(pill_x, title_y - 2.5), role, HORIZONTAL_ALIGNMENT_CENTER, role_w, 11, Color(0.94, 0.88, 0.76, 0.92 * fade))
	draw_line(Vector2(tx_start, box.position.y + 44.0), Vector2(box.end.x - 28.0, box.position.y + 44.0), Color(gold.r, gold.g, gold.b, 0.28 * fade), 1.0)

	# 대사 본문 (축복/보상 줄 '✦'는 고급 반투명 골드 칩 배지로 자동 스타일링!)
	var body_w: float = box.end.x - tx_start - 30.0
	var lines: PackedStringArray = shown_txt.split("\n")
	var line_y: float = box.position.y + 70.0
	for li: int in range(mini(3, lines.size())):
		var lstr: String = lines[li].strip_edges()
		if lstr.begins_with("✦"):
			var chip_w: float = clampf(font.get_string_size(lstr, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 24.0, 140.0, body_w)
			var chip_r: Rect2 = Rect2(tx_start, line_y + float(li) * 26.0 - 16.0, chip_w, 23.0)
			draw_rect(chip_r, Color(0.24, 0.18, 0.08, 0.72 * fade))
			draw_rect(chip_r, Color(0.92, 0.76, 0.38, 0.62 * fade), false, 1.1)
			draw_string(font, Vector2(tx_start + 10.0, line_y + float(li) * 26.0 - 0.5), lstr, HORIZONTAL_ALIGNMENT_LEFT, chip_w - 16.0, 13, Color(1.0, 0.92, 0.62, fade))
		else:
			draw_string_outline(font, Vector2(tx_start, line_y + float(li) * 26.0), lstr, HORIZONTAL_ALIGNMENT_LEFT, body_w, 15, 3, Color(0.015, 0.01, 0.02, 0.96 * fade))
			draw_string(font, Vector2(tx_start, line_y + float(li) * 26.0), lstr, HORIZONTAL_ALIGNMENT_LEFT, body_w, 15, Color(0.98, 0.96, 0.91, fade))

	# 하단 페이지 다이아몬드 마커 & 키캡 스타일 조작 가이드
	var dot_x0: float = tx_start + 4.0
	var dot_y: float = box.end.y - 16.0
	for di: int in range(total_i):
		var active_d: bool = (di == cur_i)
		var dc: Vector2 = Vector2(dot_x0 + float(di) * 15.0, dot_y)
		var dr: float = 4.2 if active_d else 2.8
		draw_colored_polygon(PackedVector2Array([
			dc + Vector2(0.0, -dr), dc + Vector2(dr, 0.0), dc + Vector2(0.0, dr), dc + Vector2(-dr, 0.0)
		]), Color(0.96, 0.82, 0.44, 0.96 * fade) if active_d else Color(0.46, 0.44, 0.52, 0.50 * fade))
	var p_blink: float = 0.66 + 0.34 * sin(pulse_clock * 4.6) if done_typing else 0.52
	var next_act: String = "계속" if cur_i + 1 < total_i else "닫기"
	var kc_r1: Rect2 = Rect2(box.end.x - 210.0, box.end.y - 26.0, 52.0, 18.0)
	draw_rect(kc_r1, Color(0.14, 0.12, 0.18, 0.86 * fade))
	draw_rect(kc_r1, Color(gold.r, gold.g, gold.b, 0.56 * fade), false, 1.0)
	draw_string(font, Vector2(kc_r1.position.x, kc_r1.position.y + 13.0), "SPACE", HORIZONTAL_ALIGNMENT_CENTER, kc_r1.size.x, 10, Color(1.0, 0.92, 0.64, p_blink * fade))
	draw_string(font, Vector2(kc_r1.end.x + 6.0, kc_r1.position.y + 13.0), next_act, HORIZONTAL_ALIGNMENT_LEFT, 48.0, 11, Color(0.92, 0.88, 0.78, p_blink * fade))
	var kc_r2: Rect2 = Rect2(box.end.x - 104.0, box.end.y - 26.0, 34.0, 18.0)
	draw_rect(kc_r2, Color(0.12, 0.10, 0.16, 0.76 * fade))
	draw_rect(kc_r2, Color(0.54, 0.50, 0.60, 0.45 * fade), false, 1.0)
	draw_string(font, Vector2(kc_r2.position.x, kc_r2.position.y + 13.0), "ESC", HORIZONTAL_ALIGNMENT_CENTER, kc_r2.size.x, 10, Color(0.76, 0.76, 0.82, 0.84 * fade))
	draw_string(font, Vector2(kc_r2.end.x + 6.0, kc_r2.position.y + 13.0), "건너뛰기", HORIZONTAL_ALIGNMENT_LEFT, 60.0, 11, Color(0.70, 0.70, 0.78, 0.82 * fade))

func _draw_achievement_toast(tfont: Font, font: Font) -> void:
	if not bool(ach_toast.get("active", false)):
		return
	var rem: float = float(ach_toast.get("t", 0.0))
	var max_t: float = maxf(0.5, float(ach_toast.get("max_t", 3.8)))
	var age: float = max_t - rem
	var fade: float = clampf(age / 0.25, 0.0, 1.0) * clampf(rem / 0.35, 0.0, 1.0)
	var slide_x: float = lerpf(360.0, 0.0, 1.0 - pow(1.0 - clampf(age / 0.32, 0.0, 1.0), 3.0))
	# 우하단 Steam · 디아블로 IV 스타일 독립 글래스 토스트 (상단 배너·대화창과 겹침 0%!)
	var box: Rect2 = Rect2(916.0 + slide_x, 616.0, 344.0, 74.0)
	draw_rect(Rect2(box.position + Vector2(-2.0, 4.0), box.size + Vector2(4.0, 4.0)), Color(0.0, 0.0, 0.0, 0.54 * fade))
	draw_rect(box, Color(0.048, 0.040, 0.064, 0.94 * fade))
	draw_rect(Rect2(box.position.x, box.position.y, box.size.x, 22.0), Color(0.14, 0.11, 0.07, 0.32 * fade))
	draw_rect(box, Color(0.84, 0.68, 0.34, 0.76 * fade), false, 1.3)
	draw_rect(Rect2(box.position.x + 1.0, box.position.y + 1.0, 3.5, box.size.y - 2.0), Color(0.95, 0.78, 0.36, 0.92 * fade))
	# 좌측 단조 브론즈-골드 문장 메달 (시스템 이모지 클리핑 완전 제거!)
	var mc_a: Vector2 = box.position + Vector2(36.0, 37.0)
	draw_circle(mc_a, 20.0, Color(0.10, 0.075, 0.055, 0.96 * fade))
	draw_arc(mc_a, 20.0, 0.0, TAU, 26, Color(0.88, 0.72, 0.36, 0.86 * fade), 1.5)
	draw_arc(mc_a, 15.0, 0.0, TAU, 22, Color(0.96, 0.82, 0.42, 0.36 * fade), 1.0)
	# 중앙 단조 황금 다이아몬드 성화 심볼
	draw_colored_polygon(PackedVector2Array([
		mc_a + Vector2(0.0, -9.0), mc_a + Vector2(6.5, 0.0),
		mc_a + Vector2(0.0, 9.0), mc_a + Vector2(-6.5, 0.0)
	]), Color(1.0, 0.86, 0.42, 0.96 * fade))
	draw_colored_polygon(PackedVector2Array([
		mc_a + Vector2(0.0, -4.5), mc_a + Vector2(3.2, 0.0),
		mc_a + Vector2(0.0, 4.5), mc_a + Vector2(-3.2, 0.0)
	]), Color(1.0, 0.97, 0.82, 0.96 * fade))
	var hdr_raw: String = str(ach_toast.get("header", "도전과제 달성")).replace("🏆", "").replace("!", "").strip_edges()
	draw_string(font, box.position + Vector2(68.0, 21.0), hdr_raw, HORIZONTAL_ALIGNMENT_LEFT, 264.0, 10, Color(0.90, 0.76, 0.42, 0.92 * fade))
	draw_string_outline(tfont, box.position + Vector2(68.0, 42.0), str(ach_toast.get("title", "")), HORIZONTAL_ALIGNMENT_LEFT, 264.0, 15, 2, Color(0.02, 0.01, 0.02, 0.94 * fade))
	draw_string(tfont, box.position + Vector2(68.0, 42.0), str(ach_toast.get("title", "")), HORIZONTAL_ALIGNMENT_LEFT, 264.0, 15, Color(0.98, 0.95, 0.86, fade))
	draw_string(font, box.position + Vector2(68.0, 61.0), str(ach_toast.get("desc", "")), HORIZONTAL_ALIGNMENT_LEFT, 264.0, 11, Color(0.76, 0.76, 0.84, 0.90 * fade))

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
	if banner_text == "" or banner_alpha <= 0.01 or diablo_map_open:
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
	var tfont_m: Font = title_font if title_font != null else font
	# PoE 2 아틀라스 월드 맵 스타일: 외곽 고대 성채 성벽 테두리 + 상단 ACT 1~5 탭 + 실제 바이옴 지형도 + 황금 점선 경로 + 발광 원형 웨이포인트!
	var panel: Rect2 = Rect2(130.0, 68.0, 1020.0, 558.0)
	var map_area: Rect2 = Rect2(panel.position + Vector2(12.0, 66.0), Vector2(panel.size.x - 24.0, 392.0))
	draw_rect(panel.grow(5.0), Color(0.015, 0.012, 0.020, 0.96))
	draw_rect(panel, Color(0.048, 0.042, 0.056, 0.98))
	# 실제 스테이지 바이옴 지형 배경 (어두운 위성 지형도 질감!)
	if diablo_map_bg != null:
		draw_texture_rect(diablo_map_bg, map_area, false, Color(0.42, 0.44, 0.48, 0.72))
		draw_rect(map_area, Color(0.022, 0.026, 0.036, 0.56))
	else:
		draw_rect(map_area, Color(0.052, 0.058, 0.072, 0.95))
	# 외곽 성채 성벽 2중 프레임 + 등고선 아틀라스 링
	draw_rect(panel, Color(0.84, 0.66, 0.30, 0.96), false, 2.6)
	draw_rect(panel.grow(-5.0), Color(0.56, 0.44, 0.24, 0.55), false, 1.4)
	draw_rect(map_area, Color(0.76, 0.60, 0.30, 0.68), false, 1.5)
	var mc_ctr: Vector2 = map_area.get_center()
	draw_arc(mc_ctr, 145.0, 0.0, TAU, 48, Color(0.86, 0.72, 0.40, 0.10), 1.2)
	draw_arc(mc_ctr, 265.0, 0.0, TAU, 56, Color(0.86, 0.72, 0.40, 0.08), 1.0)

	# 탐험률 집계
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

	# 상단 헤더 바 + PoE 2 스타일 중앙 WORLD ATLAS 금박 배너 + ACT 1~5 탭 스트립
	draw_rect(Rect2(panel.position.x, panel.position.y, panel.size.x, 62.0), Color(0.044, 0.036, 0.058, 0.98))
	draw_line(Vector2(panel.position.x + 12.0, panel.position.y + 62.0), Vector2(panel.position.x + panel.size.x - 12.0, panel.position.y + 62.0), Color(0.86, 0.68, 0.32, 0.76), 1.6)
	draw_string_outline(tfont_m, panel.position + Vector2(20.0, 29.0), "✦ WORLD ATLAS  ·  %s" % diablo_map_stage_title, HORIZONTAL_ALIGNMENT_LEFT, 600.0, 18, 4, Color(0.02, 0.01, 0.02, 0.96))
	draw_string(tfont_m, panel.position + Vector2(20.0, 29.0), "✦ WORLD ATLAS  ·  %s" % diablo_map_stage_title, HORIZONTAL_ALIGNMENT_LEFT, 600.0, 18, Color(1.0, 0.92, 0.60))
	var map_badge: String = " · 카르토 지도 적용" if diablo_map_bought else ""
	draw_string(font, panel.position + Vector2(22.0, 50.0), "BIOME: %s  ·  탐험률 %d%% (%d/%d)%s  ·  [Tab / ESC] 닫기" % [diablo_map_env, pct, visited_cnt, total_known, map_badge], HORIZONTAL_ALIGNMENT_LEFT, 640.0, 11, Color(0.82, 0.82, 0.88))

	# 우상단 ACT 1~5 챕터 아틀라스 탭 배지
	var act_names: Array[String] = ["ACT 1", "ACT 2", "ACT 3", "ACT 4", "ACT 5"]
	for ai_m: int in range(5):
		var ax_m: float = panel.position.x + 638.0 + float(ai_m) * 64.0
		var ar_m: Rect2 = Rect2(ax_m, panel.position.y + 16.0, 58.0, 28.0)
		var is_act: bool = (ai_m == diablo_map_stage_idx)
		draw_rect(ar_m, Color(0.24, 0.16, 0.06, 0.96) if is_act else Color(0.06, 0.055, 0.085, 0.90))
		draw_rect(ar_m, Color(1.0, 0.86, 0.36, 0.98) if is_act else Color(0.46, 0.40, 0.30, 0.56), false, 1.6 if is_act else 1.0)
		draw_string(font, ar_m.position + Vector2(0.0, 18.0), act_names[ai_m], HORIZONTAL_ALIGNMENT_CENTER, ar_m.size.x, 10, Color(1.0, 0.95, 0.72) if is_act else Color(0.66, 0.66, 0.74))

	var comp_c: Vector2 = panel.position + Vector2(panel.size.x - 32.0, 31.0)
	draw_arc(comp_c, 15.0, 0.0, TAU, 24, Color(0.86, 0.68, 0.34, 0.75), 1.3)
	draw_line(comp_c + Vector2(0.0, -18.0), comp_c + Vector2(0.0, 18.0), Color(0.96, 0.84, 0.44, 0.88), 1.4)
	draw_line(comp_c + Vector2(-18.0, 0.0), comp_c + Vector2(18.0, 0.0), Color(0.96, 0.84, 0.44, 0.62), 1.2)
	draw_string(font, comp_c + Vector2(-5.0, -17.0), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.90, 0.46))

	# 1) PoE 2 스타일 황금 점선 경로(Dashed Atlas Routes) & 미탐험 '?' 스텁!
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
					var lcol: Color = Color(0.98, 0.34, 0.28, 0.92) if (is_sc_edge and not diablo_map_shortcut) else Color(0.96, 0.84, 0.42, 0.88)
					var dist_e: float = c1.distance_to(c2)
					var segs: int = maxi(4, int(dist_e / 14.0))
					for si_d: int in range(segs):
						if si_d % 2 == 1:
							continue
						var p_s: Vector2 = c1.lerp(c2, float(si_d) / float(segs))
						var p_e: Vector2 = c1.lerp(c2, minf(1.0, float(si_d + 1) / float(segs)))
						draw_line(p_s, p_e, Color(0.02, 0.02, 0.03, 0.88), 5.0)
						draw_line(p_s, p_e, lcol, 2.4)
					if is_sc_edge and not diablo_map_shortcut:
						var mid_sc: Vector2 = c1.lerp(c2, 0.5)
						draw_circle(mid_sc, 9.0, Color(0.20, 0.05, 0.06, 0.96))
						draw_arc(mid_sc, 9.0, 0.0, TAU, 16, Color(1.0, 0.40, 0.30, 0.96), 1.6)
						draw_string(font, mid_sc + Vector2(-6.0, 4.0), "×", HORIZONTAL_ALIGNMENT_CENTER, 12.0, 10, Color(1.0, 0.62, 0.50))
			elif vis_a and not vis_b:
				var dv: Vector2 = (c2 - c1).normalized()
				var edge_start: Vector2 = c1 + dv * 28.0
				var stub_end: Vector2 = edge_start + dv * 30.0
				var st_c: Color = Color(0.95, 0.36, 0.30, 0.88) if (is_sc_edge and not diablo_map_shortcut) else Color(0.45, 0.82, 1.0, stub_pulse)
				draw_line(edge_start, stub_end, st_c, 2.6)
				draw_circle(stub_end, 8.5, Color(0.04, 0.06, 0.11, 0.96))
				draw_arc(stub_end, 8.5, 0.0, TAU, 16, st_c, 1.5)
				draw_string(font, stub_end + Vector2(-6.0, 4.0), "×" if (is_sc_edge and not diablo_map_shortcut) else "?", HORIZONTAL_ALIGNMENT_CENTER, 12.0, 10, st_c)
			elif diablo_map_bought and not vis_a and not vis_b and r_idx < tid:
				draw_line(c1, c2, Color(0.76, 0.68, 0.44, 0.24), 1.4)

	# 2) PoE 2 발광 원형 웨이포인트 메달 (초록=클리어 · 파랑=도전/현재 · 진홍=군주 보스 · 황금=성소/비밀!)
	for i: int in range(diablo_map_rooms.size()):
		var rm2: Dictionary = diablo_map_rooms[i]
		var hid_n: bool = bool(rm2.get("requires_secret", false)) and not diablo_map_secret
		if hid_n:
			continue
		var visited_n: bool = bool(rm2["visited"])
		if not visited_n and not diablo_map_bought:
			continue
		var card: Rect2 = _get_full_map_card_rect(rm2)
		var nctr: Vector2 = card.get_center()
		var rtype: String = str(rm2["type"])
		var cleared_n: bool = bool(rm2["cleared"])
		var is_cur: bool = (i == diablo_map_cur)
		var is_hov: bool = (i == map_hover_idx)
		var is_boss_n: bool = (rtype == "boss")
		var is_spec_n: bool = (rtype == "fountain" or rtype == "secret" or rtype == "shrine")
		var nrad: float = 25.0 if is_boss_n else (22.0 if is_cur else 19.0)

		if not visited_n:
			draw_circle(nctr, 15.0, Color(0.05, 0.05, 0.08, 0.72))
			draw_arc(nctr, 15.0, 0.0, TAU, 20, Color(0.68, 0.58, 0.38, 0.42), 1.2)
			draw_string(font, nctr + Vector2(-10.0, 4.0), "?", HORIZONTAL_ALIGNMENT_CENTER, 20.0, 12, Color(0.72, 0.66, 0.48, 0.65))
			continue

		# PoE 2 노드 발광 색상: 초록(클리어) / 파랑(진입·현재) / 진홍(보스) / 황금(비밀·성소)
		var w_col: Color = Color(1.0, 0.28, 0.24) if is_boss_n else (
			Color(1.0, 0.84, 0.32) if is_spec_n else (
				Color(0.28, 0.94, 0.50) if cleared_n else Color(0.32, 0.72, 1.0)
			)
		)
		var glow_m: float = 0.62 + 0.38 * sin(pulse_clock * 5.8) if is_cur else (0.75 if is_hov else 0.45)
		draw_circle(nctr, nrad + (14.0 if is_cur else 9.0), Color(w_col.r, w_col.g, w_col.b, 0.26 * glow_m))
		if is_cur:
			draw_arc(nctr, nrad + 6.0, pulse_clock * 1.4, pulse_clock * 1.4 + PI * 1.5, 24, Color(1.0, 0.92, 0.44, 0.96), 2.2)

		# 원형 웨이포인트 받침 & 코어
		draw_circle(nctr, nrad, Color(0.035, 0.032, 0.052, 0.96))
		draw_circle(nctr, nrad - 5.0, Color(w_col.r, w_col.g, w_col.b, 0.32 if cleared_n or is_cur else 0.22))
		draw_arc(nctr, nrad, 0.0, TAU, 28, Color(1.0, 0.94, 0.52) if (is_cur or is_hov) else w_col, 2.6 if (is_cur or is_boss_n) else 1.8)

		var sym_n: String = "👑" if is_boss_n else ("✦" if is_spec_n else ("◆" if is_cur else ("✓" if cleared_n else "⚔")))
		draw_string_outline(font, nctr + Vector2(-14.0, 5.5), sym_n, HORIZONTAL_ALIGNMENT_CENTER, 28.0, 14 if is_boss_n else 12, 3, Color(0.02, 0.01, 0.02, 0.96))
		draw_string(font, nctr + Vector2(-14.0, 5.5), sym_n, HORIZONTAL_ALIGNMENT_CENTER, 28.0, 14 if is_boss_n else 12, Color(1.0, 0.96, 0.84) if (is_cur or is_boss_n) else w_col)

		# 웨이포인트 하단 명판
		var lbl_txt: String = str(rm2["label"])
		draw_string_outline(font, Vector2(nctr.x - 66.0, nctr.y + nrad + 14.0), lbl_txt, HORIZONTAL_ALIGNMENT_CENTER, 132.0, 11, 3, Color(0.01, 0.01, 0.02, 0.96))
		draw_string(font, Vector2(nctr.x - 66.0, nctr.y + nrad + 14.0), lbl_txt, HORIZONTAL_ALIGNMENT_CENTER, 132.0, 11, Color(1.0, 0.94, 0.66) if is_cur else Color(0.94, 0.92, 0.88))

		# 미개봉 상자/성소/레버 미니 골드 마커
		var dot_x: float = nctr.x + nrad - 2.0
		if bool(rm2.get("has_chest", false)) and not bool(rm2.get("chest_opened", false)):
			draw_circle(Vector2(dot_x, nctr.y - nrad + 4.0), 4.0, Color(1.0, 0.84, 0.24))
			dot_x -= 9.0
		if bool(rm2.get("has_shrine", false)) and not bool(rm2.get("shrine_used", false)):
			draw_circle(Vector2(dot_x, nctr.y - nrad + 4.0), 4.0, Color(0.38, 0.96, 1.0))
			dot_x -= 9.0
		if bool(rm2.get("has_lever", false)) and not diablo_map_shortcut:
			draw_circle(Vector2(dot_x, nctr.y - nrad + 4.0), 4.0, Color(1.0, 0.42, 0.24))

	# 3) 하단 PoE 2 스타일 중앙 바이옴 인스펙터 카드 (이미지 9번 FORGE / BIOME 카드 감성!)
	var foot_r: Rect2 = Rect2(panel.position.x + 18.0, panel.position.y + 464.0, panel.size.x - 36.0, 80.0)
	draw_rect(foot_r, Color(0.036, 0.030, 0.048, 0.96))
	draw_rect(foot_r, Color(0.84, 0.66, 0.30, 0.78), false, 1.5)
	draw_line(foot_r.position + Vector2(12.0, 4.0), Vector2(foot_r.end.x - 12.0, foot_r.position.y + 4.0), Color(1.0, 0.86, 0.38, 0.28), 1.0)

	var inspect_idx: int = map_hover_idx if (map_hover_idx >= 0 and map_hover_idx < diablo_map_rooms.size()) else diablo_map_cur
	var irm: Dictionary = diablo_map_rooms[inspect_idx]
	var ivis: bool = bool(irm.get("visited", false)) or inspect_idx == diablo_map_cur
	var ilay: String = str(irm.get("layout", "plaza"))
	var lay_kr: String = "심연 석교" if ilay == "bridge" else ("십자 석판 회랑" if ilay == "crossroads" else "고대 룬 광장")
	var ft_ok: bool = can_fast_travel and inspect_idx != diablo_map_cur and ivis and bool(irm["cleared"])
	var r_title_m: String = str(irm["label"]) if ivis else "??? (미탐험 아틀라스 구역)"
	draw_string_outline(tfont_m, foot_r.position + Vector2(18.0, 27.0), "%s   ·   BIOME: %s (%s)" % [r_title_m, diablo_map_env, lay_kr if ivis else "미확인"], HORIZONTAL_ALIGNMENT_LEFT, foot_r.size.x - 240.0, 15, 3, Color(0.02, 0.01, 0.02, 0.94))
	draw_string(tfont_m, foot_r.position + Vector2(18.0, 27.0), "%s   ·   BIOME: %s (%s)" % [r_title_m, diablo_map_env, lay_kr if ivis else "미확인"], HORIZONTAL_ALIGNMENT_LEFT, foot_r.size.x - 240.0, 15, Color(1.0, 0.92, 0.62))
	var ft_lbl: String = "✦ [좌클릭 빠른 이동]" if ft_ok else ("◆ 현재 탐험 중" if inspect_idx == diablo_map_cur else "● 초록:정화 · 파랑:진입 · 진홍:군주")
	draw_string(font, Vector2(foot_r.end.x - 260.0, foot_r.position.y + 26.0), ft_lbl, HORIZONTAL_ALIGNMENT_RIGHT, 242.0, 11, Color(1.0, 0.92, 0.44) if ft_ok else Color(0.76, 0.84, 0.92))

	var lore_line: String = diablo_map_lore if diablo_map_lore != "" else "열린 통로와 황금 점선 경로를 따라 심연의 군주에게 도달하십시오."
	if ivis and bool(irm.get("has_chest", false)) and not bool(irm.get("chest_opened", false)):
		lore_line = "✦ 미개봉 보물상자가 남아 있습니다!  ·  " + lore_line
	elif ivis and bool(irm.get("has_lever", false)) and not diablo_map_shortcut:
		lore_line = "✦ 철창 숏컷 레버가 있습니다!  ·  " + lore_line
	draw_string(font, foot_r.position + Vector2(18.0, 56.0), lore_line, HORIZONTAL_ALIGNMENT_LEFT, foot_r.size.x - 36.0, 11, Color(0.84, 0.78, 0.68))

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

func _draw_organic_flame(base_p: Vector2, w_rad: float, h_len: float, phase: float, is_royal: bool, intensity: float) -> void:
	# 딱딱한 네모 상자 ZERO! 곡선형 다층 불꽃 혀 + 측면 불길 + 백열 핵 + 피어오르는 불티!
	var sw1: float = sin(pulse_clock * (10.5 if is_royal else 8.6) + phase)
	var sw2: float = cos(pulse_clock * 13.8 + phase * 1.4)
	var sc_i: float = clampf(intensity, 0.15, 1.2)
	var h: float = h_len * sc_i * (0.90 + sw1 * 0.12)
	var w: float = w_rad * (0.65 + 0.35 * sc_i)

	# 1) 부드러운 다층 발광 후광 (경계선 없는 온기!)
	var glow_c: Color = Color(1.0, 0.78, 0.22, 0.22 * sc_i) if is_royal else Color(1.0, 0.36, 0.08, 0.20 * sc_i)
	draw_circle(base_p + Vector2(0.0, -h * 0.38), w * 2.5, Color(glow_c.r, glow_c.g, glow_c.b, glow_c.a * 0.45))
	draw_circle(base_p + Vector2(0.0, -h * 0.34), w * 1.65, glow_c)

	# 2) 외곽 진홍-주황 유기적 불꽃 본체 (곡선 10점 실루엣)
	var outer_pts: PackedVector2Array = PackedVector2Array([
		base_p + Vector2(-w * 0.42, 1.0),
		base_p + Vector2(-w * 0.96, -h * 0.22),
		base_p + Vector2(-w * 0.86 + sw2 * 1.6, -h * 0.50),
		base_p + Vector2(-w * 0.38 + sw1 * 2.4, -h * 0.78),
		base_p + Vector2(sw1 * 4.2, -h * 1.06),
		base_p + Vector2(w * 0.38 + sw2 * 2.2, -h * 0.76),
		base_p + Vector2(w * 0.86 + sw1 * 1.5, -h * 0.48),
		base_p + Vector2(w * 0.96, -h * 0.20),
		base_p + Vector2(w * 0.42, 1.0)
	])
	var col_outer: Color = Color(1.0, 0.56, 0.10, 0.94) if is_royal else Color(0.96, 0.24, 0.06, 0.94)
	draw_colored_polygon(outer_pts, col_outer)

	# 3) 좌우로 흩날리는 작은 보조 불길 혀 (진짜 불꽃 같은 역동성!)
	if sc_i >= 0.75:
		var side_l: PackedVector2Array = PackedVector2Array([
			base_p + Vector2(-w * 0.85, -h * 0.24),
			base_p + Vector2(-w * 1.28 + sw2 * 2.2, -h * 0.62),
			base_p + Vector2(-w * 0.42, -h * 0.44)
		])
		var side_r: PackedVector2Array = PackedVector2Array([
			base_p + Vector2(w * 0.85, -h * 0.24),
			base_p + Vector2(w * 1.25 + sw1 * 2.2, -h * 0.58),
			base_p + Vector2(w * 0.42, -h * 0.44)
		])
		draw_colored_polygon(side_l, Color(1.0, 0.44, 0.10, 0.80))
		draw_colored_polygon(side_r, Color(1.0, 0.48, 0.12, 0.80))

	# 4) 중간 밝은 황금 불꽃
	var mid_pts: PackedVector2Array = PackedVector2Array([
		base_p + Vector2(-w * 0.30, 0.0),
		base_p + Vector2(-w * 0.62, -h * 0.24),
		base_p + Vector2(-w * 0.34 + sw2 * 1.6, -h * 0.54),
		base_p + Vector2(sw2 * 2.6, -h * 0.80),
		base_p + Vector2(w * 0.34 + sw1 * 1.6, -h * 0.52),
		base_p + Vector2(w * 0.62, -h * 0.24),
		base_p + Vector2(w * 0.30, 0.0)
	])
	draw_colored_polygon(mid_pts, Color(1.0, 0.88, 0.34, 0.98) if is_royal else Color(1.0, 0.66, 0.16, 0.98))

	# 5) 백열 순백-노랑 불꽃 심장
	var core_pts: PackedVector2Array = PackedVector2Array([
		base_p + Vector2(-w * 0.28, -h * 0.12),
		base_p + Vector2(sw1 * 1.2, -h * 0.46),
		base_p + Vector2(w * 0.28, -h * 0.12),
		base_p + Vector2(0.0, -1.0)
	])
	draw_colored_polygon(core_pts, Color(1.0, 0.99, 0.86, 0.98))

	# 6) 위로 솟아오르는 불티 입자 2개
	if sc_i >= 0.65:
		for si_f: int in range(2):
			var sp_t: float = fmod(pulse_clock * (1.45 + float(si_f) * 0.35) + phase * 0.3 + float(si_f) * 0.5, 1.0)
			var sp_x: float = base_p.x + sin(pulse_clock * 5.2 + phase + float(si_f) * 2.1) * (w * 0.75)
			var sp_y: float = base_p.y - h * 0.72 - sp_t * 20.0
			draw_circle(Vector2(sp_x, sp_y), (1.0 - sp_t) * 2.2 + 0.6, Color(1.0, 0.86, 0.36, (1.0 - sp_t) * 0.92))

func _draw_khazan_spirit_orbs(font: Font) -> void:
	# 《일곱 번째 불씨》 전용: 네모 틀 없는 초승달 화로 위 '진짜 자유롭게 타오르는 7불씨 불꽃' + 사선 링크 검날 바!
	var base_x: float = 298.0
	var base_y: float = 682.0
	var full_embers: int = int(floor(spirit_gauge))
	var partial: float = spirit_gauge - float(full_embers)

	if phantom_ratio > 0.0:
		var pr_pos: Vector2 = Vector2(base_x - 10.0, base_y - 68.0)
		var bar_c: Color = Color(1.0, 0.82, 0.24, 0.98) if true_seventh else Color(1.0, 0.44, 0.16, 0.96)
		_draw_tapered_bar(pr_pos, 232.0, 16.0, 10.0, phantom_ratio, Color(0.10, 0.03, 0.03, 0.92), bar_c, Color(1.0, 0.96, 0.72, 0.55), Color(1.0, 0.92, 0.46, 0.96))
		var p_txt: String = "✦ 진(眞) 일곱 번째 불씨 · [F] 초신성!" if true_seventh else "🔥 불씨 점화 · 처치연장 · [F] 초신성"
		draw_string(font, pr_pos + Vector2(0.0, 12.0), p_txt, HORIZONTAL_ALIGNMENT_CENTER, 224.0, 10, Color(0.12, 0.05, 0.02) if true_seventh else Color(1.0, 0.98, 0.88))

	for oi: int in range(7):
		var is_seventh: bool = (oi == 6)
		var lx: float = base_x + float(oi) * 29.0 + (8.0 if is_seventh else 0.0)
		var ly: float = base_y
		var bw: float = 15.0 if is_seventh else 11.0
		var filled: bool = oi < full_embers
		var is_cur: bool = (oi == full_embers and partial > 0.04)

		# 1) 초승달형 단조 청동 화로 받침대 (네모 박스 ZERO!)
		var bowl_pts: PackedVector2Array = PackedVector2Array([
			Vector2(lx - bw, ly - 2.0), Vector2(lx + bw, ly - 2.0),
			Vector2(lx + bw * 0.65, ly + 4.5), Vector2(lx - bw * 0.65, ly + 4.5)
		])
		var rim_c: Color = Color(1.0, 0.88, 0.38, 0.98) if (is_seventh and filled) else (Color(0.92, 0.68, 0.30, 0.94) if filled else (Color(0.76, 0.62, 0.32, 0.82) if is_seventh else Color(0.44, 0.38, 0.38, 0.74)))
		draw_colored_polygon(bowl_pts, Color(0.14, 0.10, 0.11, 0.96))
		draw_polyline(PackedVector2Array([bowl_pts[0], bowl_pts[1], bowl_pts[2], bowl_pts[3], bowl_pts[0]]), rim_c, 1.4)
		if is_seventh:
			# 7번째 불씨 전용 날개 장식
			draw_line(Vector2(lx - bw - 4.0, ly - 5.0), Vector2(lx - bw, ly - 1.0), rim_c, 1.6)
			draw_line(Vector2(lx + bw + 4.0, ly - 5.0), Vector2(lx + bw, ly - 1.0), rim_c, 1.6)

		# 2) 32비트 픽셀 아트 불꽃 애니메이션 (점화: 타오르는 픽셀 불꽃 / 충전중: 자라나는 불씨 / 미점화: 잔불 숯)
		var f_arr: Array[Texture2D] = vfx_flames_gold if is_seventh else vfx_flames
		var f_idx: int = int(floor(pulse_clock * 9.5 + float(oi) * 1.3)) % maxi(1, f_arr.size())
		if filled:
			var glow_r_f: float = 20.0 if is_seventh else 15.0
			draw_circle(Vector2(lx, ly - 14.0), glow_r_f, Color(1.0, 0.78, 0.24, 0.20) if is_seventh else Color(1.0, 0.40, 0.10, 0.18))
			if f_arr.size() > 0:
				var fw_p: float = 34.0 if is_seventh else 26.0
				var fh_p: float = 52.0 if is_seventh else 38.0
				draw_texture_rect(f_arr[f_idx], Rect2(lx - fw_p * 0.5, ly - fh_p + 2.0, fw_p, fh_p), false)
			else:
				_draw_organic_flame(Vector2(lx, ly - 2.0), 13.0 if is_seventh else 9.8, 48.0 if is_seventh else 35.0, float(oi) * 1.7, is_seventh, 1.0)
		elif is_cur:
			var sc_p: float = 0.36 + partial * 0.60
			if f_arr.size() > 0:
				var fw_c: float = (34.0 if is_seventh else 26.0) * sc_p
				var fh_c: float = (52.0 if is_seventh else 38.0) * sc_p
				draw_texture_rect(f_arr[f_idx], Rect2(lx - fw_c * 0.5, ly - fh_c + 2.0, fw_c, fh_c), false, Color(1.0, 1.0, 1.0, 0.88))
			else:
				_draw_organic_flame(Vector2(lx, ly - 2.0), 10.5 if is_seventh else 8.2, 38.0 if is_seventh else 28.0, float(oi) * 1.7, is_seventh, 0.28 + partial * 0.68)
		else:
			draw_circle(Vector2(lx, ly - 3.5), 4.8 if is_seventh else 3.4, Color(0.55, 0.18, 0.08, 0.58))
			draw_circle(Vector2(lx, ly - 3.5), 2.2 if is_seventh else 1.7, Color(1.0, 0.44, 0.14, 0.62))

	var res_pct: int = full_embers * 3
	var f_lbl: String = SettingsManagerMod.get_key_label("awakening_f")
	var hint_s: String = _t("[%s] 불씨 해방 (2:일섬 · 4:각성 · 7:Ω) · +%d%%" % [f_lbl, res_pct])
	draw_string_outline(font, Vector2(base_x - 10.0, base_y + 20.0), hint_s, HORIZONTAL_ALIGNMENT_LEFT, 246.0, 10, 3, Color(0.02, 0.01, 0.02, 0.94))
	draw_string(font, Vector2(base_x - 10.0, base_y + 20.0), hint_s, HORIZONTAL_ALIGNMENT_LEFT, 246.0, 10, Color(1.0, 0.90, 0.42) if full_embers >= 7 else (Color(1.0, 0.78, 0.36) if full_embers >= 4 else Color(0.82, 0.78, 0.76)))

	# 전용 'Ω 성화 공명석(메가 스톤)' 원형 발동 메달 (클릭 또는 [F]/[V] 즉시 발동!)
	var ms_c: Vector2 = Vector2(534.0, 668.0)
	var ms_r: float = 24.0
	var mega_ready: bool = (spirit_gauge >= 7.0 and phantom_ratio <= 0.0)
	var ignite_ready: bool = (spirit_gauge >= 4.0 and phantom_ratio <= 0.0)
	var slash_ready: bool = (spirit_gauge >= 2.0 and phantom_ratio <= 0.0)
	var is_mega_on: bool = (phantom_ratio > 0.0)
	var ms_pulse: float = 0.84 + sin(pulse_clock * (12.0 if mega_ready or is_mega_on else 5.0)) * 0.16
	if mega_ready or is_mega_on:
		draw_circle(ms_c, (ms_r + 12.0) * ms_pulse, Color(1.0, 0.78, 0.24, 0.24))
		draw_circle(ms_c, (ms_r + 6.0) * ms_pulse, Color(0.92, 0.36, 1.0, 0.22))
		for sp_m: int in range(4):
			var sma: float = pulse_clock * 2.8 + float(sp_m) * (PI * 0.5)
			var smp: Vector2 = ms_c + Vector2(cos(sma), sin(sma)) * (ms_r + 6.0)
			draw_circle(smp, 2.6, Color(1.0, 0.96, 0.74, 0.96))
	elif ignite_ready:
		draw_circle(ms_c, ms_r + 6.0, Color(1.0, 0.48, 0.16, 0.20))
	draw_circle(ms_c, ms_r, Color(0.05, 0.03, 0.08, 0.96))
	if icon_mega_stone != null:
		var ms_tint: Color = Color(1.22, 1.15, 1.0, 1.0) if (mega_ready or is_mega_on) else (Color(1.06, 0.96, 0.84, 0.96) if ignite_ready else (Color(0.96, 0.90, 0.80, 0.92) if slash_ready else Color(0.70, 0.64, 0.58, 0.84)))
		draw_texture_rect(icon_mega_stone, Rect2(ms_c - Vector2(20.0, 20.0), Vector2(40.0, 40.0)), false, ms_tint)
	var ms_arc_rat: float = phantom_ratio if is_mega_on else clampf(spirit_gauge / 7.0, 0.0, 1.0)
	var ms_arc_col: Color = Color(1.0, 0.90, 0.34, 0.98) if (mega_ready or is_mega_on) else (Color(1.0, 0.56, 0.18, 0.92) if ignite_ready else Color(0.68, 0.56, 0.38, 0.78))
	draw_arc(ms_c, ms_r, 0.0, TAU, 32, Color(0.26, 0.22, 0.30, 0.78), 2.0)
	if ms_arc_rat > 0.01:
		draw_arc(ms_c, ms_r, -PI * 0.5, -PI * 0.5 + TAU * ms_arc_rat, 32, ms_arc_col, 2.8)
	var d_k_lbl: String = SettingsManagerMod.get_key_label("awakening_f")
	var ms_lbl: String = ("NOVA[%s]" if SettingsManagerMod.language == "en" else "초신성[%s]") % d_k_lbl if is_mega_on else ((("Ω[%s]" if SettingsManagerMod.language == "en" else "Ω초월[%s]") % d_k_lbl) if mega_ready else ((("Awaken[%s]" if SettingsManagerMod.language == "en" else "각성[%s]") % d_k_lbl) if ignite_ready else ((("Crush[%s]" if SettingsManagerMod.language == "en" else "메가[%s]") % d_k_lbl))))
	draw_string_outline(font, Vector2(ms_c.x - 36.0, 704.0), ms_lbl, HORIZONTAL_ALIGNMENT_CENTER, 72.0, 10, 3, Color(0.02, 0.01, 0.02, 0.95))
	draw_string(font, Vector2(ms_c.x - 36.0, 704.0), ms_lbl, HORIZONTAL_ALIGNMENT_CENTER, 72.0, 10, Color(1.0, 0.94, 0.44) if (mega_ready or is_mega_on) else (Color(1.0, 0.76, 0.36) if ignite_ready else Color(0.84, 0.80, 0.78)))

	# D&D 2 시그니처 상시 장착 '전술 링 슬롯' 카드 ([A] 링 열기 · [S] 즉시 사용 · 마우스 휠 전환!)
	if not dnd_ring_hud.is_empty():
		var rr_x: float = 752.0
		var rr_y: float = 642.0
		var rr_rect: Rect2 = Rect2(rr_x, rr_y, 206.0, 52.0)
		var rcol: Color = dnd_ring_hud.get("col", Color(1.0, 0.62, 0.24)) as Color
		var rcnt: int = int(dnd_ring_hud.get("count", 0))
		var rname: String = str(dnd_ring_hud.get("name", ""))
		var rtag: String = str(dnd_ring_hud.get("page_tag", "ITEM"))
		draw_rect(rr_rect, Color(0.042, 0.036, 0.062, 0.92))
		draw_rect(rr_rect, Color(rcol.r, rcol.g, rcol.b, 0.88 if rcnt > 0 else 0.38), false, 1.5)
		draw_line(Vector2(rr_x, rr_y), Vector2(rr_x, rr_y + 52.0), Color(rcol.r, rcol.g, rcol.b, 0.96), 3.0)
		var dr_c: Vector2 = Vector2(rr_x + 24.0, rr_y + 26.0)
		draw_circle(dr_c, 14.0, Color(0.09, 0.075, 0.12, 0.96))
		draw_arc(dr_c, 14.0, 0.0, TAU, 20, rcol, 1.6)
		draw_colored_polygon(PackedVector2Array([
			dr_c + Vector2(0.0, -7.0), dr_c + Vector2(7.0, 0.0),
			dr_c + Vector2(0.0, 7.0), dr_c + Vector2(-7.0, 0.0)
		]), rcol if rcnt > 0 else Color(0.42, 0.40, 0.46))
		var k_a: String = SettingsManagerMod.get_key_label("ring_a")
		var k_s: String = SettingsManagerMod.get_key_label("use_s")
		draw_string(font, Vector2(rr_x + 44.0, rr_y + 18.0), "%s · [%s] Ring / [%s] Use" % [rtag, k_a, k_s], HORIZONTAL_ALIGNMENT_LEFT, 156.0, 9, Color(0.82, 0.78, 0.68))
		draw_string_outline(font, Vector2(rr_x + 44.0, rr_y + 39.0), "%s  ×%d" % [rname, rcnt], HORIZONTAL_ALIGNMENT_LEFT, 156.0, 13, 3, Color(0.02, 0.01, 0.02, 0.94))
		draw_string(font, Vector2(rr_x + 44.0, rr_y + 39.0), "%s  ×%d" % [rname, rcnt], HORIZONTAL_ALIGNMENT_LEFT, 156.0, 13, Color(1.0, 0.94, 0.72) if rcnt > 0 else Color(0.62, 0.42, 0.42))

	# D&D 2 아케이드 대작 감성: 구역 섬멸 완료 시 우측 상단 황금 'GO! ❯❯' 진행 화살표!
	if show_go_arrow and not bool(story_dialogue.get("active", false)):
		var go_p: float = 0.55 + 0.45 * sin(pulse_clock * 7.5)
		var go_x: float = 1138.0 + sin(pulse_clock * 6.0) * 6.0
		var go_y: float = 148.0
		var arrow_pts: PackedVector2Array = PackedVector2Array([
			Vector2(go_x, go_y - 16.0), Vector2(go_x + 68.0, go_y - 16.0),
			Vector2(go_x + 68.0, go_y - 26.0), Vector2(go_x + 102.0, go_y),
			Vector2(go_x + 68.0, go_y + 26.0), Vector2(go_x + 68.0, go_y + 16.0),
			Vector2(go_x, go_y + 16.0)
		])
		draw_colored_polygon(arrow_pts, Color(0.24, 0.14, 0.05, 0.82 * go_p))
		draw_polyline(PackedVector2Array([arrow_pts[0], arrow_pts[1], arrow_pts[2], arrow_pts[3], arrow_pts[4], arrow_pts[5], arrow_pts[6], arrow_pts[0]]), Color(1.0, 0.84, 0.32, 0.96 * go_p), 2.0)
		draw_string_outline(font, Vector2(go_x + 8.0, go_y + 6.0), "GO! ❯", HORIZONTAL_ALIGNMENT_LEFT, 74.0, 17, 4, Color(0.04, 0.02, 0.01, 0.96 * go_p))
		draw_string(font, Vector2(go_x + 8.0, go_y + 6.0), "GO! ❯", HORIZONTAL_ALIGNMENT_LEFT, 74.0, 17, Color(1.0, 0.94, 0.54, go_p))

	# 우측 사선 검날형 링크 오의 게이지 ([E] 스마트 통합 / 클릭 발동!)
	var link_pos: Vector2 = Vector2(578.0, 660.0)
	var link_rat: float = clampf(link_gauge / 100.0, 0.0, 1.0)
	var link_rdy: bool = link_gauge >= 100.0
	var lp_p: float = 0.82 + sin(pulse_clock * 10.0) * 0.18 if link_rdy else 1.0
	var lf_col: Color = Color(1.0, 0.84, 0.24, 0.98 * lp_p) if link_rdy else Color(0.28, 0.76, 1.0, 0.92)
	var lhi_col: Color = Color(1.0, 0.98, 0.78, 0.55) if link_rdy else Color(0.76, 0.96, 1.0, 0.45)
	_draw_tapered_bar(
		link_pos, 152.0, 21.0, 14.0, link_rat,
		Color(0.035, 0.032, 0.062, 0.88), lf_col, lhi_col,
		Color(1.0, 0.92, 0.44, 0.98 * lp_p) if link_rdy else Color(0.72, 0.58, 0.32, 0.82)
	)
	var l_txt: String = _t(("✦ [E] 합동 오의!" if link_dual else "✦ [E] 링크 오의!") if link_rdy else ("링크 오의 %d%%" % int(roundf(link_gauge))))
	draw_string_outline(font, link_pos + Vector2(0.0, 14.5), l_txt, HORIZONTAL_ALIGNMENT_CENTER, 144.0, 11, 2, Color(0.02, 0.01, 0.02, 0.90))
	draw_string(font, link_pos + Vector2(0.0, 14.5), l_txt, HORIZONTAL_ALIGNMENT_CENTER, 144.0, 11, Color(0.10, 0.05, 0.02) if link_rdy else Color(0.94, 0.96, 1.0))

	# 첫 5분 자연 온보딩 미니멀 키캡 스트립 (각 동작 1회 실행 시 자동 소멸 — 설명서 텍스트 0%!)
	if not onboarding_hints.is_empty() and not bool(story_dialogue.get("active", false)):
		var ob_y: float = 598.0
		var chip_w: float = 136.0
		var gap_o: float = 10.0
		var tot_w: float = float(onboarding_hints.size()) * chip_w + float(maxi(0, onboarding_hints.size() - 1)) * gap_o
		var ox0: float = 640.0 - tot_w * 0.5
		for oi_h: int in range(onboarding_hints.size()):
			var oh: Dictionary = onboarding_hints[oi_h]
			var cr_o: Rect2 = Rect2(ox0 + float(oi_h) * (chip_w + gap_o), ob_y, chip_w, 24.0)
			draw_rect(cr_o, Color(0.035, 0.030, 0.052, 0.78))
			draw_rect(cr_o, Color(0.86, 0.70, 0.34, 0.62), false, 1.1)
			var k_s: String = str(oh.get("key", ""))
			var l_s: String = _t(str(oh.get("label", "")))
			draw_string(font, cr_o.position + Vector2(8.0, 16.5), k_s, HORIZONTAL_ALIGNMENT_LEFT, 48.0, 10, Color(1.0, 0.88, 0.44))
			draw_string(font, cr_o.position + Vector2(54.0, 16.5), l_s, HORIZONTAL_ALIGNMENT_LEFT, chip_w - 60.0, 10, Color(0.92, 0.90, 0.86))

	# 전투 중 상황별 스마트 키 프롬프트
	if context_prompt != "":
		var cp_p: float = 0.78 + sin(pulse_clock * 11.0) * 0.22
		var cp_pos: Vector2 = Vector2(440.0, 560.0)
		_draw_tapered_bar(cp_pos, 400.0, 32.0, 16.0, 1.0, Color(0.05, 0.03, 0.06, 0.88 * cp_p), Color(0.06, 0.035, 0.075, 0.84 * cp_p), Color(context_col.r, context_col.g, context_col.b, 0.14), Color(context_col.r, context_col.g, context_col.b, 0.96 * cp_p))
		draw_string(font, cp_pos + Vector2(0.0, 21.0), _t(context_prompt), HORIZONTAL_ALIGNMENT_CENTER, 390.0, 14, Color(1.0, 0.96, 0.84))

func _draw_mega_cutin(tfont: Font, font: Font) -> void:
	if mega_cutin.is_empty():
		return
	var prog: float = clampf(float(mega_cutin.get("prog", 0.0)), 0.0, 1.0)
	var ease_in: float = 1.0 - pow(1.0 - clampf(prog / 0.22, 0.0, 1.0), 3.0)
	var fade_out: float = clampf((1.0 - prog) / 0.26, 0.0, 1.0)
	var a: float = minf(ease_in, fade_out)
	if a <= 0.02:
		return
	var col: Color = mega_cutin.get("col", Color(0.94, 0.76, 0.36)) as Color
	var is_boss_m: bool = bool(mega_cutin.get("is_boss", false))
	var y_mid: float = 216.0
	var line_hw: float = lerpf(160.0, 390.0, ease_in)
	# 엘든 링 × 블라스퍼머스 II 스타일 풀폭 수묵 페더드 시네마틱 레터박스 (투박한 사선 붉은 박스·이모지·네모 썸네일 완전 제거!)
	for bi: int in range(5):
		var pad_b: float = float(bi) * 14.0
		var ba: float = (0.28 - float(bi) * 0.045) * a
		draw_rect(Rect2(0.0, y_mid - 42.0 - pad_b, 1280.0, 84.0 + pad_b * 2.0), Color(0.024, 0.012, 0.018, ba) if is_boss_m else Color(0.018, 0.016, 0.028, ba))
	# 중앙 은은한 진홍/황금 대기 잔광
	draw_circle(Vector2(640.0, y_mid), 180.0, Color(col.r, col.g, col.b, 0.06 * a))
	# 상·하단 테이퍼드 앤티크 골드-진홍 필리그리 라인 + 중앙 다이아몬드 문장
	var top_y: float = y_mid - 42.0
	var bot_y: float = y_mid + 44.0
	draw_line(Vector2(640.0 - line_hw, top_y), Vector2(640.0 + line_hw, top_y), Color(col.r, col.g, col.b, 0.78 * a), 1.4)
	draw_line(Vector2(640.0 - line_hw * 0.72, bot_y), Vector2(640.0 + line_hw * 0.72, bot_y), Color(0.86, 0.72, 0.42, 0.64 * a), 1.2)
	for dy_m: float in [top_y, bot_y]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(640.0, dy_m - 4.5), Vector2(645.5, dy_m),
			Vector2(640.0, dy_m + 4.5), Vector2(634.5, dy_m)
		]), Color(1.0, 0.88, 0.54, 0.94 * a))
	# 상단 절제된 영문 마이크로 키커
	var kicker: String = "PHASE II  ·  AWAKENING" if is_boss_m else "SEVENTH EMBER  ·  ASCENSION"
	draw_string(font, Vector2(240.0, y_mid - 22.0), kicker, HORIZONTAL_ALIGNMENT_CENTER, 800.0, 10, Color(0.92, 0.78, 0.48, 0.88 * a))
	# 중앙 대형 세리프 타이틀 & 시적 부제
	var title_m: String = str(mega_cutin.get("title", "성화 초월 각성")).replace("🐉", "").replace("🔥", "").replace("⚔", "").replace("❄", "").replace("👁", "").strip_edges()
	var sub_m: String = str(mega_cutin.get("sub", ""))
	draw_string_outline(tfont, Vector2(140.0, y_mid + 12.0), title_m, HORIZONTAL_ALIGNMENT_CENTER, 1000.0, 30, 5, Color(0.015, 0.008, 0.014, 0.96 * a))
	draw_string(tfont, Vector2(140.0, y_mid + 12.0), title_m, HORIZONTAL_ALIGNMENT_CENTER, 1000.0, 30, Color(0.98, 0.90, 0.78, a) if is_boss_m else Color(1.0, 0.94, 0.68, a))
	if sub_m != "":
		draw_string_outline(font, Vector2(180.0, y_mid + 34.0), sub_m, HORIZONTAL_ALIGNMENT_CENTER, 920.0, 13, 3, Color(0.02, 0.01, 0.02, 0.94 * a))
		draw_string(font, Vector2(180.0, y_mid + 34.0), sub_m, HORIZONTAL_ALIGNMENT_CENTER, 920.0, 13, Color(0.86, 0.82, 0.78, 0.92 * a))
