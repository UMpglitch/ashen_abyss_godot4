extends RefCounted
class_name SettingsManager

const SETTINGS_PATH: String = "user://settings.json"

static var fullscreen: bool = false
static var vsync_enabled: bool = true
static var bgm_volume: float = 0.85
static var sfx_volume: float = 0.90
static var shake_scale: float = 1.0
static var gamepad_enabled: bool = true
static var language: String = "ko"
static var _loaded: bool = false

static func load_settings() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(SETTINGS_PATH):
		apply_all()
		return
	var f: FileAccess = FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if f == null:
		apply_all()
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		var d: Dictionary = parsed as Dictionary
		fullscreen = bool(d.get("fullscreen", false))
		vsync_enabled = bool(d.get("vsync_enabled", true))
		bgm_volume = clampf(float(d.get("bgm_volume", 0.85)), 0.0, 1.0)
		sfx_volume = clampf(float(d.get("sfx_volume", 0.90)), 0.0, 1.0)
		shake_scale = clampf(float(d.get("shake_scale", 1.0)), 0.0, 1.0)
		gamepad_enabled = bool(d.get("gamepad_enabled", true))
		language = str(d.get("language", "ko"))
		AchievementI18n.lang = language
	apply_all()

static func save_settings() -> void:
	var data: Dictionary = {
		"fullscreen": fullscreen,
		"vsync_enabled": vsync_enabled,
		"bgm_volume": bgm_volume,
		"sfx_volume": sfx_volume,
		"shake_scale": shake_scale,
		"gamepad_enabled": gamepad_enabled,
		"language": language
	}
	var f: FileAccess = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data, "\t"))

static func apply_all(bgm_node: Node = null) -> void:
	# 1. 디스플레이 모드 (전체화면 / 창모드) — 헤드리스 실행 시 안전 스킵
	if DisplayServer.get_name() != "headless":
		var want_mode: int = DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != want_mode:
			DisplayServer.window_set_mode(want_mode)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync_enabled else DisplayServer.VSYNC_DISABLED)

	# 2. SFX 오디오 버스 볼륨 적용
	var sfx_idx: int = AudioServer.get_bus_index("SFX")
	if sfx_idx != -1:
		AudioServer.set_bus_mute(sfx_idx, sfx_volume <= 0.01)
		AudioServer.set_bus_volume_db(sfx_idx, linear_to_db(maxf(0.001, sfx_volume)))

	# 3. BGM 매니저 볼륨 적용
	if bgm_node != null:
		var is_m: bool = bgm_volume <= 0.01
		bgm_node.set("is_muted", is_m)
		bgm_node.set("user_volume_db", linear_to_db(maxf(0.001, bgm_volume)))
		if bgm_node.has_method("_apply_volume"):
			bgm_node.call("_apply_volume", 0.10)

static func get_bgm_percent() -> int:
	return int(roundf(bgm_volume * 100.0))

static func get_sfx_percent() -> int:
	return int(roundf(sfx_volume * 100.0))

static func get_shake_label() -> String:
	if shake_scale <= 0.05:
		return "끄기 (0%)"
	if shake_scale < 0.75:
		return "약하게 (50%)"
	return "강하게 (100%)"

static func cycle_shake() -> void:
	if shake_scale >= 0.9:
		shake_scale = 0.5
	elif shake_scale >= 0.4:
		shake_scale = 0.0
	else:
		shake_scale = 1.0
	save_settings()

static func step_bgm_volume(delta_step: float, bgm_node: Node = null) -> void:
	bgm_volume = clampf(snappedf(bgm_volume + delta_step, 0.1), 0.0, 1.0)
	apply_all(bgm_node)
	save_settings()

static func step_sfx_volume(delta_step: float) -> void:
	sfx_volume = clampf(snappedf(sfx_volume + delta_step, 0.1), 0.0, 1.0)
	apply_all()
	save_settings()

static func toggle_fullscreen() -> void:
	fullscreen = not fullscreen
	apply_all()
	save_settings()

static func toggle_vsync() -> void:
	vsync_enabled = not vsync_enabled
	apply_all()
	save_settings()

static func toggle_language() -> void:
	language = "en" if language == "ko" else "ko"
	AchievementI18n.lang = language
	save_settings()

static func get_gamepad_move_vector() -> Vector2:
	if not gamepad_enabled:
		return Vector2.ZERO
	var pads: Array[int] = Input.get_connected_joypads()
	if pads.is_empty():
		return Vector2.ZERO
	var dev: int = pads[0]
	var lx: float = Input.get_joy_axis(dev, JOY_AXIS_LEFT_X)
	var ly: float = Input.get_joy_axis(dev, JOY_AXIS_LEFT_Y)
	var v: Vector2 = Vector2(lx, ly)
	if v.length() < 0.22:
		return Vector2.ZERO
	return v.normalized() * clampf((v.length() - 0.22) / 0.78, 0.0, 1.0)

static func get_gamepad_aim_vector() -> Vector2:
	if not gamepad_enabled:
		return Vector2.ZERO
	var pads: Array[int] = Input.get_connected_joypads()
	if pads.is_empty():
		return Vector2.ZERO
	var dev: int = pads[0]
	var rx: float = Input.get_joy_axis(dev, JOY_AXIS_RIGHT_X)
	var ry: float = Input.get_joy_axis(dev, JOY_AXIS_RIGHT_Y)
	var v: Vector2 = Vector2(rx, ry)
	if v.length() < 0.30:
		return Vector2.ZERO
	return v.normalized()

static func is_gamepad_guard_held() -> bool:
	if not gamepad_enabled:
		return false
	var pads: Array[int] = Input.get_connected_joypads()
	if pads.is_empty():
		return false
	var dev: int = pads[0]
	return Input.is_joy_button_pressed(dev, JOY_BUTTON_LEFT_SHOULDER) or Input.get_joy_axis(dev, JOY_AXIS_TRIGGER_LEFT) > 0.45

static func get_connected_gamepad_name() -> String:
	var pads: Array[int] = Input.get_connected_joypads()
	if pads.is_empty():
		return "미연결 (Xbox / DualSense 연결 시 자동 인식)"
	return Input.get_joy_name(pads[0])
