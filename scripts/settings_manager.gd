extends RefCounted
class_name SettingsManager

const SETTINGS_PATH: String = "user://settings.json"
const CONTROL_SCHEME_VER: int = 2 # v2: D&D 2 방향키 이동 + Z/X/C/A/S/D 키보드 액션 표준

static var fullscreen: bool = false
static var vsync_enabled: bool = true
static var bgm_volume: float = 0.85
static var sfx_volume: float = 0.90
static var shake_scale: float = 1.0
static var gamepad_enabled: bool = true
static var language: String = "ko"
static var _loaded: bool = false

# D&D 2 현대화 키보드 중심 기본 조작 (오른손 방향키 이동 + 왼손 Z/X/C/A/S/D 아케이드 전투!)
const DEFAULT_KEYBINDS: Dictionary = {
	"move_up": KEY_UP,
	"move_down": KEY_DOWN,
	"move_left": KEY_LEFT,
	"move_right": KEY_RIGHT,
	"attack_z": KEY_Z,
	"jump_x": KEY_X,
	"guard_c": KEY_C,
	"ring_a": KEY_A,
	"use_s": KEY_S,
	"awakening_f": KEY_D,
	"skill_q": KEY_Q,
	"dash": KEY_SPACE,
	"interact_e": KEY_E,
	"potion_r": KEY_R,
	"inventory_i": KEY_I,
	"skill_tree_u": KEY_U
}

const KEYBIND_ORDER: Array[String] = [
	"move_up", "move_down", "move_left", "move_right",
	"attack_z", "jump_x", "guard_c", "ring_a",
	"use_s", "awakening_f", "skill_q", "dash",
	"interact_e", "potion_r", "inventory_i", "skill_tree_u"
]

const KEYBIND_LABELS_KO: Dictionary = {
	"move_up": "위로 이동",
	"move_down": "아래로 이동",
	"move_left": "왼쪽 이동 (2연타 질주)",
	"move_right": "오른쪽 이동 (2연타 질주)",
	"attack_z": "공격 / ↑+Z 띄우기 / 공중베기",
	"jump_x": "점프 / ↓+X 슬라이딩",
	"guard_c": "방어 / 저스트 패링",
	"ring_a": "D&D 전술 링 메뉴",
	"use_s": "링 아이템·마법 사용",
	"awakening_f": "메가 크러시 (무적 탈출)",
	"skill_q": "영웅 고유 비기",
	"dash": "긴급 회피 대시",
	"interact_e": "상호작용 / 유물 무기 탈취",
	"potion_r": "회복 물약",
	"inventory_i": "장비 / 인벤토리",
	"skill_tree_u": "무술 수련 (스킬트리)"
}

const KEYBIND_LABELS_EN: Dictionary = {
	"move_up": "Move Up",
	"move_down": "Move Down",
	"move_left": "Move Left (2x Dash)",
	"move_right": "Move Right (2x Dash)",
	"attack_z": "Attack / Up+Z Launch",
	"jump_x": "Jump / Down+X Slide",
	"guard_c": "Guard / Parry",
	"ring_a": "D&D Ring Menu",
	"use_s": "Use Ring Item/Spell",
	"awakening_f": "Mega-Crush (Escape)",
	"skill_q": "Hero Skill",
	"dash": "Dodge Roll",
	"interact_e": "Interact / Grab Relic",
	"potion_r": "Heal Potion",
	"inventory_i": "Gear / Inventory",
	"skill_tree_u": "Skill Tree"
}

static var keybinds: Dictionary = DEFAULT_KEYBINDS.duplicate(true)

static func _sync_locale_node() -> void:
	AchievementI18n.lang = language
	var ml: MainLoop = Engine.get_main_loop()
	if ml is SceneTree:
		var lm: Node = (ml as SceneTree).root.get_node_or_null("LocaleManager")
		if lm != null and lm.has_method("set_lang"):
			lm.call("set_lang", language)

static func load_settings() -> void:
	if _loaded:
		return
	_loaded = true
	keybinds = DEFAULT_KEYBINDS.duplicate(true)
	if not FileAccess.file_exists(SETTINGS_PATH):
		_sync_locale_node()
		apply_all()
		return
	var f: FileAccess = FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if f == null:
		_sync_locale_node()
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
		var sch_ver: int = int(d.get("control_scheme_ver", 1))
		if sch_ver >= CONTROL_SCHEME_VER:
			var kb_v: Variant = d.get("keybinds", {})
			if kb_v is Dictionary:
				var kb_d: Dictionary = kb_v as Dictionary
				for k_id: String in DEFAULT_KEYBINDS.keys():
					if kb_d.has(k_id):
						var code_v: int = int(kb_d[k_id])
						if code_v > 0:
							keybinds[k_id] = code_v
		else:
			# v1(WASD)에서 v2(D&D 2 방향키+Z/X/C/A/S/D)로 자동 업그레이드 마이그레이션!
			keybinds = DEFAULT_KEYBINDS.duplicate(true)
			save_settings()
	_sync_locale_node()
	apply_all()

static func save_settings() -> void:
	var data: Dictionary = {
		"control_scheme_ver": CONTROL_SCHEME_VER,
		"fullscreen": fullscreen,
		"vsync_enabled": vsync_enabled,
		"bgm_volume": bgm_volume,
		"sfx_volume": sfx_volume,
		"shake_scale": shake_scale,
		"gamepad_enabled": gamepad_enabled,
		"language": language,
		"keybinds": keybinds
	}
	var f: FileAccess = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data, "\t"))

static func get_key_code(act: String) -> int:
	if keybinds.has(act):
		return int(keybinds[act])
	return int(DEFAULT_KEYBINDS.get(act, 0))

static func set_key_bind(act: String, keycode: int) -> void:
	if not DEFAULT_KEYBINDS.has(act) or keycode <= 0 or keycode == KEY_ESCAPE:
		return
	var prev_code: int = get_key_code(act)
	for other: String in KEYBIND_ORDER:
		if other != act and get_key_code(other) == keycode:
			keybinds[other] = prev_code
	keybinds[act] = keycode
	save_settings()

static func reset_keybinds() -> void:
	keybinds = DEFAULT_KEYBINDS.duplicate(true)
	save_settings()

static func matches_key(act: String, keycode: int) -> bool:
	return keycode == get_key_code(act)

static func is_action_pressed(act: String) -> bool:
	var kc: int = get_key_code(act)
	if kc > 0 and Input.is_physical_key_pressed(kc as Key):
		return true
	return false

static func get_key_label(act: String) -> String:
	var kc: int = get_key_code(act)
	match kc:
		KEY_UP:
			return "↑"
		KEY_DOWN:
			return "↓"
		KEY_LEFT:
			return "←"
		KEY_RIGHT:
			return "→"
		KEY_SPACE:
			return "SPACE"
		KEY_SHIFT:
			return "SHIFT"
		KEY_TAB:
			return "TAB"
	var s: String = OS.get_keycode_string(kc as Key)
	return s if s != "" else "?"

static func apply_all(bgm_node: Node = null) -> void:
	if DisplayServer.get_name() != "headless":
		var want_mode: int = DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != want_mode:
			DisplayServer.window_set_mode(want_mode)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync_enabled else DisplayServer.VSYNC_DISABLED)

	var sfx_idx: int = AudioServer.get_bus_index("SFX")
	if sfx_idx != -1:
		AudioServer.set_bus_mute(sfx_idx, sfx_volume <= 0.01)
		AudioServer.set_bus_volume_db(sfx_idx, linear_to_db(maxf(0.001, sfx_volume)))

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
		return "Off (0%)" if language == "en" else "끄기 (0%)"
	if shake_scale < 0.75:
		return "Mild (50%)" if language == "en" else "약하게 (50%)"
	return "Full (100%)" if language == "en" else "강하게 (100%)"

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

static func set_language(new_lang: String) -> void:
	language = "en" if new_lang == "en" else "ko"
	_sync_locale_node()
	save_settings()

static func toggle_language() -> void:
	set_language("en" if language == "ko" else "ko")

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
		return "Not Connected (Xbox / DualSense Auto-Detect)" if language == "en" else "미연결 (Xbox / DualSense 연결 시 자동 인식)"
	return Input.get_joy_name(pads[0])
