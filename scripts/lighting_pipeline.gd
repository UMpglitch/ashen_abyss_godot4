extends RefCounted
class_name LightingPipelineMod

# ==============================================================================
# 《일곱 번째 불씨》 Godot 4 실시간 2D 동적 광원 파이프라인 (CanvasModulate + PointLight2D)
# - 옥토패스 트래블러 × 다크 판타지 감성: 횃불·화로·포탈·루멘·스킬 폭발이 실시간으로 세계를 비춤!
# - 타이틀·프롤로그·영웅 선택 화면에서는 자동으로 Color.WHITE 유지 (UI 밝기 왜곡 ZERO!)
# ==============================================================================

var ambient_mod: CanvasModulate = null
var hero_light: PointLight2D = null
var companion_light: PointLight2D = null
var burst_light: PointLight2D = null
var env_lights: Array[PointLight2D] = []
var light_tex: GradientTexture2D = null
var burst_energy: float = 0.0
var burst_col: Color = Color(1.0, 0.85, 0.42)

func setup(host: Node2D) -> void:
	light_tex = _create_radial_light_tex()

	ambient_mod = CanvasModulate.new()
	ambient_mod.name = "AmbientLightModulate"
	ambient_mod.color = Color.WHITE
	host.add_child(ambient_mod)

	hero_light = _make_point_light("HeroLanternLight", Color(1.0, 0.86, 0.62), 0.72, 2.2)
	host.add_child(hero_light)

	companion_light = _make_point_light("LumenEmberLight", Color(1.0, 0.66, 0.24), 0.62, 1.05)
	host.add_child(companion_light)

	burst_light = _make_point_light("CombatBurstLight", Color(1.0, 0.88, 0.42), 0.0, 2.6)
	host.add_child(burst_light)

	env_lights.clear()
	for i: int in range(8):
		var el: PointLight2D = _make_point_light("EnvTorchLight_%d" % i, Color(1.0, 0.62, 0.24), 0.0, 1.8)
		host.add_child(el)
		env_lights.append(el)

func _create_radial_light_tex() -> GradientTexture2D:
	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.28, 0.62, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(1.0, 0.96, 0.90, 0.72),
		Color(1.0, 0.90, 0.82, 0.24),
		Color(0.0, 0.0, 0.0, 0.0)
	])
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 256
	tex.height = 256
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	return tex

func _make_point_light(n_name: String, col: Color, energy: float, sc: float) -> PointLight2D:
	var pl: PointLight2D = PointLight2D.new()
	pl.name = n_name
	pl.texture = light_tex
	pl.color = col
	pl.energy = energy
	pl.texture_scale = sc
	pl.blend_mode = Light2D.BLEND_MODE_ADD
	return pl

func trigger_burst(pos: Vector2, col: Color, strength: float = 1.35, scale_val: float = 2.8) -> void:
	if burst_light == null:
		return
	burst_light.position = pos
	burst_col = col
	burst_energy = maxf(burst_energy, clampf(strength, 0.2, 2.4))
	burst_light.texture_scale = scale_val
	burst_light.color = col

func update_lighting(
	dt: float,
	clock: float,
	is_gameplay: bool,
	is_tavern: bool,
	stage_idx: int,
	is_curse_fog: bool,
	player_pos: Vector2,
	companion_pos: Vector2,
	awakened: bool,
	true_seventh: bool,
	env_points: Array[Dictionary]
) -> void:
	if ambient_mod == null:
		return
	if not is_gameplay:
		ambient_mod.color = Color.WHITE
		hero_light.enabled = false
		companion_light.enabled = false
		burst_light.enabled = false
		for el0: PointLight2D in env_lights:
			el0.enabled = false
		return

	# 분위기 있는 실시간 2D 환경광 (선술집은 따뜻한 촛불 톤, 던전은 스테이지별 심연 분위기!)
	var target_amb: Color = Color(0.76, 0.70, 0.66, 1.0)
	if not is_tavern:
		var stage_ambs: Array[Color] = [
			Color(0.64, 0.72, 0.68, 1.0), # ST1 황혼의 숲
			Color(0.60, 0.56, 0.74, 1.0), # ST2 망령 묘지
			Color(0.72, 0.60, 0.56, 1.0), # ST3 흑요석 성채
			Color(0.58, 0.68, 0.78, 1.0), # ST4 만년설 신전
			Color(0.74, 0.56, 0.52, 1.0)  # ST5 적룡 둥지
		]
		target_amb = stage_ambs[clampi(stage_idx, 0, stage_ambs.size() - 1)]
		if is_curse_fog:
			target_amb = Color(0.40, 0.36, 0.48, 1.0)
	ambient_mod.color = ambient_mod.color.lerp(target_amb, clampf(dt * 5.0, 0.0, 1.0))

	# 1) 영웅 등불 + 각성 시 황금 성화 발광!
	hero_light.enabled = true
	hero_light.position = player_pos + Vector2(0.0, -6.0)
	var flk_h: float = 0.94 + sin(clock * 7.2) * 0.06
	if awakened:
		hero_light.color = Color(1.0, 0.84, 0.32) if true_seventh else Color(1.0, 0.58, 0.22)
		hero_light.energy = (1.18 if true_seventh else 0.96) * flk_h
		hero_light.texture_scale = 2.95 if true_seventh else 2.55
	else:
		hero_light.color = Color(1.0, 0.88, 0.68)
		hero_light.energy = (0.68 if is_curse_fog else 0.52) * flk_h
		hero_light.texture_scale = 2.15 if is_curse_fog else 1.85

	# 2) 추종 불씨 정령 '루멘' 온기 광원
	companion_light.enabled = true
	companion_light.position = companion_pos
	companion_light.color = Color(1.0, 0.68, 0.26)
	companion_light.energy = 0.56 * (0.90 + sin(clock * 11.4) * 0.10)
	companion_light.texture_scale = 1.10

	# 3) 전투 폭발·크리티컬·메가 진화 실시간 섬광 광원
	if burst_energy > 0.01:
		burst_energy = maxf(0.0, burst_energy - dt * 3.8)
		burst_light.enabled = true
		burst_light.energy = burst_energy
		burst_light.color = burst_col
	else:
		burst_light.enabled = false

	# 4) 환경 횃불 · 화로 · 포탈 · 치유 제단 동적 광원 풀 (최대 8개)
	for i: int in range(env_lights.size()):
		var el: PointLight2D = env_lights[i]
		if i < env_points.size():
			var ep: Dictionary = env_points[i]
			var flk_e: float = 0.90 + sin(clock * (7.8 + float(i) * 0.9) + float(i) * 1.7) * 0.10
			el.enabled = true
			el.position = ep["pos"] as Vector2
			el.color = ep.get("col", Color(1.0, 0.62, 0.22)) as Color
			el.energy = float(ep.get("energy", 0.72)) * flk_e
			el.texture_scale = float(ep.get("scale", 1.75))
		else:
			el.enabled = false
