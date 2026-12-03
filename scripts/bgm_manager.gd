extends Node

const BGM_DIR: String = "res://assets/audio/bgm"
const AUDIO_ROOT_DIR: String = "res://assets/audio"

const TRACK_PATHS: Dictionary = {
	"title": "res://assets/audio/bgm/title.mp3",
	"prologue": "res://assets/audio/bgm/prologue.mp3",
	"tavern": "res://assets/audio/bgm/tavern.mp3",
	"shop": "res://assets/audio/bgm/shop.mp3",
	"stage1": "res://assets/audio/bgm/stage1_forest.mp3",
	"stage2": "res://assets/audio/bgm/stage2_graveyard.mp3",
	"stage3": "res://assets/audio/bgm/stage3_fortress.mp3",
	"stage4": "res://assets/audio/bgm/stage4_snow_temple.mp3",
	"stage5": "res://assets/audio/bgm/stage5_volcano.mp3",
	"boss": "res://assets/audio/bgm/boss_battle.mp3"
}

const TRACK_KEYWORDS: Dictionary = {
	"title": ["title", "heroic", "overture"],
	"prologue": ["prologue", "lament", "intro"],
	"tavern": ["tavern", "inn", "hub"],
	"shop": ["shop", "merchant", "bard", "tavern"],
	"stage1": ["stage1", "forest"],
	"stage2": ["stage2", "graveyard"],
	"stage3": ["stage3", "fortress"],
	"stage4": ["stage4", "snow", "temple"],
	"stage5": ["stage5", "volcano"],
	"boss": ["boss", "battle"]
}

var player: AudioStreamPlayer = null
var current_key: String = ""
var current_path: String = ""
var user_volume_db: float = 0.0
var base_track_db: float = -7.0
var is_muted: bool = false
var bgm_bus_name: String = "BGM"
var bgm_bus_idx: int = 0
var lowpass_fx: AudioEffectLowPassFilter = null
var fade_tween: Tween = null
var discovered_files: Array[String] = []

func _ready() -> void:
	_setup_audio_bus()
	player = AudioStreamPlayer.new()
	player.bus = StringName(bgm_bus_name)
	player.volume_db = -30.0
	add_child(player)
	player.finished.connect(_on_track_finished)
	_refresh_audio_index()

func _setup_audio_bus() -> void:
	var idx: int = AudioServer.get_bus_index(bgm_bus_name)
	if idx == -1:
		AudioServer.add_bus()
		idx = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(idx, bgm_bus_name)
		AudioServer.set_bus_send(idx, &"Master")
	bgm_bus_idx = idx
	if AudioServer.get_bus_effect_count(bgm_bus_idx) == 0:
		lowpass_fx = AudioEffectLowPassFilter.new()
		lowpass_fx.cutoff_hz = 1450.0
		lowpass_fx.resonance = 0.45
		AudioServer.add_bus_effect(bgm_bus_idx, lowpass_fx, 0)
	AudioServer.set_bus_effect_enabled(bgm_bus_idx, 0, false)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_ev: InputEventKey = event as InputEventKey
		if not key_ev.pressed or key_ev.echo:
			return
		var pk: Key = key_ev.physical_keycode
		if pk == KEY_M or key_ev.keycode == KEY_M:
			toggle_mute()
		elif pk == KEY_BRACKETLEFT or key_ev.keycode == KEY_BRACKETLEFT:
			adjust_volume(-2.5)
		elif pk == KEY_BRACKETRIGHT or key_ev.keycode == KEY_BRACKETRIGHT:
			adjust_volume(2.5)

func toggle_mute() -> bool:
	is_muted = not is_muted
	_apply_volume(0.18)
	return is_muted

func adjust_volume(delta_db: float) -> void:
	user_volume_db = clampf(user_volume_db + delta_db, -25.0, 6.0)
	is_muted = false
	_apply_volume(0.15)

func stop_bgm(fade_sec: float = 0.35) -> void:
	if player == null:
		return
	current_key = ""
	if fade_tween != null and fade_tween.is_valid():
		fade_tween.kill()
	if fade_sec <= 0.0:
		player.stop()
		return
	fade_tween = create_tween()
	fade_tween.tween_property(player, "volume_db", -50.0, fade_sec)
	fade_tween.tween_callback(func() -> void:
		if player != null:
			player.stop()
	)

func play_track(track_key: String) -> void:
	if player == null:
		return
	var key: String = track_key.to_lower().strip_edges()
	if key == "":
		key = "stage1"
	if key == current_key and player.playing:
		return
	current_key = key

	var use_warm_filter: bool = false
	var pitch: float = 1.0
	match key:
		"title":
			base_track_db = -6.0
		"prologue":
			base_track_db = -6.5
		"tavern":
			base_track_db = -8.0
			use_warm_filter = _find_dedicated_track("tavern") == ""
			pitch = 0.96 if use_warm_filter else 1.0
		"shop":
			base_track_db = -7.5
			use_warm_filter = false
			pitch = 1.0
		"stage1":
			base_track_db = -7.0
		"stage2":
			base_track_db = -7.0
		"stage3":
			base_track_db = -6.5
		"stage4":
			base_track_db = -6.5
		"stage5":
			base_track_db = -6.0
		"boss":
			base_track_db = -4.5
		_:
			base_track_db = -7.0

	if AudioServer.get_bus_effect_count(bgm_bus_idx) > 0:
		AudioServer.set_bus_effect_enabled(bgm_bus_idx, 0, use_warm_filter)

	var path: String = _resolve_track_path(key)
	if path == "":
		push_warning("BGMManager: 트랙을 찾지 못했습니다 -> %s" % key)
		return

	player.pitch_scale = pitch
	if path == current_path and player.playing:
		_apply_volume(0.55)
		return

	var stream: AudioStream = _load_audio(path)
	if stream == null:
		push_warning("BGMManager: 오디오 로드 실패 -> %s" % path)
		return

	_enable_stream_loop(stream)
	current_path = path
	player.stream = stream
	player.volume_db = -26.0
	player.play()
	_apply_volume(0.85)

func get_status_text() -> String:
	if is_muted:
		return "음소거"
	var pct: int = int(roundf(clampf((user_volume_db + 25.0) / 31.0, 0.0, 1.0) * 100.0))
	return "%d%%" % pct

func _refresh_audio_index() -> void:
	discovered_files.clear()
	_scan_audio_dir(BGM_DIR)
	_scan_audio_dir(AUDIO_ROOT_DIR)

func _scan_audio_dir(dir_path: String) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var file_name: String = dir.get_next()
	while file_name != "":
		if not file_name.begins_with(".") and not file_name.to_lower().contains("backup"):
			var full: String = dir_path.path_join(file_name)
			if dir.current_is_dir():
				if full != BGM_DIR:
					_scan_audio_dir(full)
			else:
				var cleaned: String = full.trim_suffix(".remap").trim_suffix(".import")
				var low: String = cleaned.to_lower()
				if (low.ends_with(".mp3") or low.ends_with(".ogg") or low.ends_with(".wav")) and not discovered_files.has(cleaned):
					discovered_files.append(cleaned)
		file_name = dir.get_next()
	dir.list_dir_end()

func _find_dedicated_track(prefix: String) -> String:
	var low_prefix: String = prefix.to_lower()
	for f: String in discovered_files:
		if f.get_file().to_lower().begins_with(low_prefix):
			return f
	return ""

func _resolve_track_path(key: String) -> String:
	if discovered_files.is_empty():
		_refresh_audio_index()

	# 1) 기본 내장 챕터별 전용 오케스트라 경로 우선 확인
	if TRACK_PATHS.has(key):
		var direct: String = str(TRACK_PATHS[key])
		if ResourceLoader.exists(direct) or FileAccess.file_exists(direct):
			return direct

	# 2) 전용 접두어 파일 검색
	var dedicated: String = _find_dedicated_track(key)
	if dedicated != "":
		return dedicated

	# 3) 키워드 기반 탐색 폴백
	if TRACK_KEYWORDS.has(key):
		var kws: Array = TRACK_KEYWORDS[key] as Array
		for kw_v: Variant in kws:
			var kw: String = str(kw_v).to_lower()
			for f: String in discovered_files:
				if f.get_file().to_lower().contains(kw):
					return f

	# 4) 최후 폴백
	if not discovered_files.is_empty():
		return discovered_files[0]
	return ""

func _load_audio(res_path: String) -> AudioStream:
	if ResourceLoader.exists(res_path):
		var res: Resource = load(res_path)
		if res is AudioStream:
			return res as AudioStream
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(abs_path):
		var low: String = res_path.to_lower()
		if low.ends_with(".mp3"):
			return AudioStreamMP3.load_from_file(abs_path)
		if low.ends_with(".ogg"):
			return AudioStreamOggVorbis.load_from_file(abs_path)
	return null

func _enable_stream_loop(stream: AudioStream) -> void:
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true

func _apply_volume(fade_sec: float) -> void:
	if player == null:
		return
	if fade_tween != null and fade_tween.is_valid():
		fade_tween.kill()
	var target_db: float = -80.0 if is_muted else (base_track_db + user_volume_db)
	fade_tween = create_tween()
	fade_tween.tween_property(player, "volume_db", target_db, fade_sec)

func _on_track_finished() -> void:
	if player != null and player.stream != null:
		player.play()
