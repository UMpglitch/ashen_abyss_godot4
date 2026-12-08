class_name VisualPipeline
extends RefCounted

const FONT_DIR: String = "res://assets/fonts/"

static func _try_load_bundled_font(candidates: Array[String]) -> Font:
	for fname: String in candidates:
		var p: String = FONT_DIR + fname
		if ResourceLoader.exists(p):
			var res: Resource = load(p)
			if res is Font:
				return res as Font
	return null

static func _wrap_variation(base_font: Font, wght: int, glyph_sp: int = 0) -> Font:
	if base_font == null:
		return null
	var fv: FontVariation = FontVariation.new()
	fv.base_font = base_font
	fv.variation_opentype = {"wght": wght}
	if glyph_sp != 0:
		fv.spacing_glyph = glyph_sp
	return fv

static func create_typography() -> Dictionary:
	# Steam/크로스플랫폼 번들 폰트 자동 로더 (NotoSansKR / NotoSerifKR 가변 폰트 굵기·자간 정밀 튜닝!)
	var ui_raw: Font = _try_load_bundled_font([
		"ui.ttf", "ui.otf",
		"Pretendard-Bold.otf", "Pretendard-Bold.ttf",
		"Pretendard-SemiBold.otf", "Pretendard-SemiBold.ttf",
		"NotoSansKR-Bold.otf", "NotoSansKR-Bold.ttf"
	])
	var ui_f: Font = _wrap_variation(ui_raw, 680, 0)
	if ui_f == null:
		var sf_ui: SystemFont = SystemFont.new()
		sf_ui.font_names = PackedStringArray(["Noto Sans KR", "Pretendard", "NanumSquare Neo", "Malgun Gothic", "Apple SD Gothic Neo"])
		sf_ui.font_weight = 700
		sf_ui.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		ui_f = sf_ui

	var title_raw: Font = _try_load_bundled_font([
		"title.ttf", "title.otf",
		"KoPubWorldBatangBold.ttf", "KoPubBatangBold.ttf",
		"NotoSerifKR-Bold.otf", "NotoSerifKR-Bold.ttf",
		"MapoGoldenPier.ttf"
	])
	var title_f: Font = _wrap_variation(title_raw, 780, 1)
	if title_f == null:
		var sf_title: SystemFont = SystemFont.new()
		sf_title.font_names = PackedStringArray(["Noto Serif KR", "KoPubBatang", "Batang", "Gungsuh", "Malgun Gothic"])
		sf_title.font_weight = 700
		sf_title.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		title_f = sf_title

	var theme: Theme = Theme.new()
	theme.default_font = ui_f
	theme.set_font("font", "Button", ui_f)
	theme.set_font("font", "Label", ui_f)
	theme.set_constant("outline_size", "Label", 3)
	theme.set_color("font_outline_color", "Label", Color(0.02, 0.015, 0.03, 0.88))
	theme.set_constant("outline_size", "Button", 2)
	theme.set_color("font_outline_color", "Button", Color(0.02, 0.015, 0.03, 0.82))

	return {
		"ui_font": ui_f,
		"title_font": title_f,
		"ui_theme": theme
	}

static func setup_post_processing(host: Node) -> Dictionary:
	# 1) Godot 4 Forward+ 2D HDR 블룸(Glow) & 시네마틱 콘트라스트/채도 보정
	var world_env: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.glow_enabled = true
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_hdr_threshold = 0.88
	env.glow_intensity = 0.58
	env.glow_strength = 0.90
	env.glow_bloom = 0.14
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.07
	env.adjustment_saturation = 1.10
	env.adjustment_brightness = 1.02
	world_env.environment = env
	host.add_child(world_env)

	# 2) 상업용 화면 후처리 셰이더 (필름 비네팅 · 저체력 진홍 심장박동 · 강타 RGB 색수차 · 스테이지 색감 그레이딩)
	var post_layer: CanvasLayer = CanvasLayer.new()
	post_layer.layer = 30
	host.add_child(post_layer)

	var sh: Shader = Shader.new()
	sh.code = """shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float impact_burst = 0.0;
uniform float low_hp_pulse = 0.0;
uniform float vignette_amt = 0.34;
uniform vec3 grade_tint = vec3(1.0, 0.98, 0.96);
uniform float flash_amt = 0.0;
uniform vec3 flash_col = vec3(1.0, 0.90, 0.65);

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 d = uv - vec2(0.5);
	float dist = length(d);
	vec2 ca_off = d * impact_burst * 0.018;
	float r = texture(screen_tex, clamp(uv + ca_off, vec2(0.001), vec2(0.999))).r;
	float g = texture(screen_tex, uv).g;
	float b = texture(screen_tex, clamp(uv - ca_off, vec2(0.001), vec2(0.999))).b;
	vec3 col = vec3(r, g, b);
	col *= mix(vec3(1.0), grade_tint, 0.18);
	float vig = smoothstep(0.42, 0.96, dist);
	col *= (1.0 - vig * vignette_amt);
	col = mix(col, vec3(0.55, 0.04, 0.07), vig * low_hp_pulse * 0.62);
	col += flash_col * flash_amt * (0.28 + vig * 0.72);
	COLOR = vec4(col, 1.0);
}
"""
	var post_mat: ShaderMaterial = ShaderMaterial.new()
	post_mat.shader = sh
	var post_rect: ColorRect = ColorRect.new()
	post_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	post_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post_rect.material = post_mat
	post_layer.add_child(post_rect)

	return {
		"world_env": world_env,
		"post_layer": post_layer,
		"post_rect": post_rect,
		"post_mat": post_mat
	}
