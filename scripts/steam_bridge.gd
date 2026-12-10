extends Node

# ==============================================================================
# 《일곱 번째 불씨 (The Seventh Ember)》 Steamworks SDK 브리지 (Autoload: SteamBridge)
# - GodotSteam 익스포트 템플릿 탑재 시 자동으로 Steam 초기화·업적·Steam Cloud·Rich Presence 동기화!
# - 일반 Godot 4.7.2 에디터/로컬 빌드에서도 에러 없이 안전하게 폴백 동작 (100% Zero-Crash)
# ==============================================================================

const STEAM_APP_ID: int = 480 # 스팀 파트너스 정식 AppID 발급 후 교체 (480 = Spacewar 테스트 ID)

var is_steam_ready: bool = false
var steam_user_name: String = ""
var steam_user_id: int = 0
var _steam_obj: Object = null
var _last_presence: String = ""

func _ready() -> void:
	_init_steam()

func _process(_delta: float) -> void:
	if is_steam_ready and _steam_obj != null:
		if _steam_obj.has_method("run_callbacks"):
			_steam_obj.call("run_callbacks")

func _init_steam() -> void:
	if not Engine.has_singleton("Steam"):
		is_steam_ready = false
		return
	_steam_obj = Engine.get_singleton("Steam")
	if _steam_obj == null:
		is_steam_ready = false
		return
	if _steam_obj.has_method("steamInitEx"):
		var init_res: Variant = _steam_obj.call("steamInitEx", false, STEAM_APP_ID)
		if init_res is Dictionary:
			var status_code: int = int((init_res as Dictionary).get("status", 1))
			is_steam_ready = (status_code == 0)
	elif _steam_obj.has_method("steamInit"):
		var init_v: Variant = _steam_obj.call("steamInit", false)
		if init_v is Dictionary:
			is_steam_ready = int((init_v as Dictionary).get("status", 1)) == 0
		else:
			is_steam_ready = bool(init_v)
	if is_steam_ready:
		if _steam_obj.has_method("getPersonaName"):
			steam_user_name = str(_steam_obj.call("getPersonaName"))
		if _steam_obj.has_method("getSteamID"):
			steam_user_id = int(_steam_obj.call("getSteamID"))
		set_rich_presence("In Title Screen")

func unlock_achievement(ach_id: String) -> void:
	if ach_id == "" or not is_steam_ready or _steam_obj == null:
		return
	var steam_key: String = "ACH_" + ach_id.to_upper()
	if _steam_obj.has_method("setAchievement"):
		_steam_obj.call("setAchievement", steam_key)
	if _steam_obj.has_method("storeStats"):
		_steam_obj.call("storeStats")

func set_rich_presence(status_text: String) -> void:
	if status_text == _last_presence:
		return
	_last_presence = status_text
	if not is_steam_ready or _steam_obj == null:
		return
	if _steam_obj.has_method("setRichPresence"):
		_steam_obj.call("setRichPresence", "status", status_text)

func cloud_write_json(cloud_filename: String, json_text: String) -> bool:
	if not is_steam_ready or _steam_obj == null:
		return false
	if _steam_obj.has_method("isCloudEnabledForApp") and not bool(_steam_obj.call("isCloudEnabledForApp")):
		return false
	if _steam_obj.has_method("fileWrite"):
		var raw: PackedByteArray = json_text.to_utf8_buffer()
		return bool(_steam_obj.call("fileWrite", cloud_filename, raw, raw.size()))
	return false

func cloud_read_json(cloud_filename: String) -> String:
	if not is_steam_ready or _steam_obj == null:
		return ""
	if _steam_obj.has_method("fileExists") and not bool(_steam_obj.call("fileExists", cloud_filename)):
		return ""
	if _steam_obj.has_method("getFileSize") and _steam_obj.has_method("fileRead"):
		var sz: int = int(_steam_obj.call("getFileSize", cloud_filename))
		if sz <= 0:
			return ""
		var res: Variant = _steam_obj.call("fileRead", cloud_filename, sz)
		if res is Dictionary and bool((res as Dictionary).get("ret", false)):
			var buf: Variant = (res as Dictionary).get("buf", PackedByteArray())
			if buf is PackedByteArray:
				return (buf as PackedByteArray).get_string_from_utf8()
	return ""

func get_status_label(lang: String = "ko") -> String:
	if is_steam_ready:
		return ("Steam 연동됨 (%s)" % steam_user_name) if lang == "ko" else ("Steam Connected (%s)" % steam_user_name)
	return "로컬 모드 (Steam Cloud 자동 대비)" if lang == "ko" else "Local Mode (Steam Cloud Ready)"
