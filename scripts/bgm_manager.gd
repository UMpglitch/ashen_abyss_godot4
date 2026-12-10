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

var player_a: AudioStreamPlayer = null
var player_b: AudioStreamPlayer = null
var player: AudioStreamPlayer = null
var using_a: bool = true
var current_key: String = ""
var current_path: String = ""
var user_volume_db: float = 0.0
var base_track_db: float = -7.0
var base_pitch: float = 1.0
var is_muted: bool = false
var bgm_bus_name: String = "BGM"
var bgm_bus_idx: int = 0
var lowpass_fx: AudioEffectLowPassFilter = null
var reverb_fx: AudioEffectReverb = null
var eq_fx_ref: AudioEffectEQ6 = null
var current_boss_profile: int = -1
var fade_tween: Tween = null
var tension_tween: Tween = null
var tension_mode: int = 0 # 0: 평시, 1: 보스 2페이즈/메가 초월 고조, 2: 플레이어 빈사 위기
var discovered_files: Array[String] = []
var stream_cache: Dictionary = {}

func _ready() -> void:
	_setup_audio_bus()
	player_a = AudioStreamPlayer.new()
	player_a.bus = StringName(bgm_bus_name)
	player_a.volume_db = -40.0
	add_child(player_a)
	player_a.finished.connect(_on_track_finished_a)

	player_b = AudioStreamPlayer.new()
	player_b.bus = StringName(bgm_bus_name)
	player_b.volume_db = -40.0
	add_child(player_b)
	player_b.finished.connect(_on_track_finished_b)

	player = player_a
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
		# 0번 슬롯: 빈사·따뜻한 실내 머플링 로우패스
		lowpass_fx = AudioEffectLowPassFilter.new()
		lowpass_fx.cutoff_hz = 1280.0
		lowpass_fx.resonance = 0.42
		AudioServer.add_bus_effect(bgm_bus_idx, lowpass_fx, 0)
		AudioServer.set_bus_effect_enabled(bgm_bus_idx, 0, false)
		# 1번 슬롯: 다크판타지 오케스트라 콘서트홀 공간감 리버브
		reverb_fx = AudioEffectReverb.new()
		reverb_fx.room_size = 0.46
		reverb_fx.damping = 0.44
		reverb_fx.spread = 0.90
		reverb_fx.wet = 0.15
		reverb_fx.dry = 0.92
		AudioServer.add_bus_effect(bgm_bus_idx, reverb_fx, 1)
		AudioServer.set_bus_effect_enabled(bgm_bus_idx, 1, true)
		# 2번 슬롯: 6밴드 오케스트라 마스터링 EQ (저역 첼로·팀파니 무게감 + 고역 합창/현악 광채!)
		eq_fx_ref = AudioEffectEQ6.new()
		_apply_eq_profile([2.2, 2.8, -1.0, 0.4, 1.8, 2.2], 0.46, 0.15)
		AudioServer.add_bus_effect(bgm_bus_idx, eq_fx_ref, 2)
		AudioServer.set_bus_effect_enabled(bgm_bus_idx, 2, true)
		# 3번 슬롯: 마스터 글루 컴프레서 (보스전 웅장한 펀치 유지 + 클리핑 방지!)
		var comp_fx: AudioEffectCompressor = AudioEffectCompressor.new()
		comp_fx.threshold = -10.0
		comp_fx.ratio = 2.6
		comp_fx.attack_us = 18000.0
		comp_fx.release_ms = 180.0
		comp_fx.gain = 1.6
		AudioServer.add_bus_effect(bgm_bus_idx, comp_fx, 3)
		AudioServer.set_bus_effect_enabled(bgm_bus_idx, 3, true)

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

func set_tension_mode(mode_lv: int) -> void:
	var clamped: int = clampi(mode_lv, 0, 2)
	if clamped == tension_mode:
		return
	tension_mode = clamped
	if AudioServer.get_bus_effect_count(bgm_bus_idx) > 0:
		AudioServer.set_bus_effect_enabled(bgm_bus_idx, 0, tension_mode == 2)
	if player == null:
		return
	var target_pitch: float = base_pitch * (1.032 if tension_mode == 1 else (0.975 if tension_mode == 2 else 1.0))
	if tension_tween != null and tension_tween.is_valid():
		tension_tween.kill()
	tension_tween = create_tween()
	tension_tween.tween_property(player, "pitch_scale", target_pitch, 0.55)
	_apply_volume(0.45)

func stop_bgm(fade_sec: float = 0.35) -> void:
	current_key = ""
	if fade_tween != null and fade_tween.is_valid():
		fade_tween.kill()
	for pl: AudioStreamPlayer in [player_a, player_b]:
		if pl == null:
			continue
		if fade_sec <= 0.0:
			pl.stop()
		else:
			var tw: Tween = create_tween()
			tw.tween_property(pl, "volume_db", -50.0, fade_sec)
			tw.tween_callback(func() -> void:
				if pl != null:
					pl.stop()
			)

func _apply_eq_profile(gains: Array[float], room_sz: float, rev_wet: float) -> void:
	if eq_fx_ref != null:
		for bi: int in range(mini(6, gains.size())):
			eq_fx_ref.set_band_gain_db(bi, gains[bi])
	if reverb_fx != null:
		reverb_fx.room_size = room_sz
		reverb_fx.wet = rev_wet

func play_boss_theme(stage_idx: int) -> void:
	# 5대 봉인 군주별 고유 음향 시그니처 (피치·6밴드 EQ·공간 리버브·박력 차별화!)
	var s_idx: int = clampi(stage_idx, 0, 4)
	current_boss_profile = s_idx
	var profiles: Array[Dictionary] = [
		{"pitch": 0.96, "db": -3.2, "eq": [3.5, 4.4, 0.5, 0.2, 1.0, 0.8], "room": 0.34, "wet": 0.12},  # ST1 그롬: 원시 전쟁북 저음
		{"pitch": 0.91, "db": -3.4, "eq": [2.8, 1.6, -1.8, 1.2, 3.0, 3.6], "room": 0.82, "wet": 0.28}, # ST2 리치 로드: 대성당 고딕 오르간
		{"pitch": 1.00, "db": -2.8, "eq": [4.0, 3.6, -0.6, 1.5, 2.8, 1.6], "room": 0.52, "wet": 0.16}, # ST3 다크로드: 흑요석 강철 금관
		{"pitch": 1.05, "db": -3.0, "eq": [1.4, 1.8, -1.6, 1.0, 2.6, 4.8], "room": 0.70, "wet": 0.24}, # ST4 와이번: 만년설 결정 고역
		{"pitch": 1.07, "db": -2.2, "eq": [4.6, 4.2, -0.4, 1.4, 3.4, 3.2], "room": 0.64, "wet": 0.20}  # ST5 적룡왕 이그니스: 최종 심포니
	]
	var pf: Dictionary = profiles[s_idx]
	var eq_arr: Array[float] = []
	for gv: Variant in (pf["eq"] as Array):
		eq_arr.append(float(gv))
	_apply_eq_profile(eq_arr, float(pf["room"]), float(pf["wet"]))
	current_key = ""
	play_track("boss")
	base_pitch = float(pf["pitch"])
	base_track_db = float(pf["db"])
	if player != null:
		player.pitch_scale = base_pitch * (1.036 if tension_mode == 1 else 1.0)
	_apply_volume(0.50)

func play_track(track_key: String) -> void:
	if player_a == null or player_b == null:
		return
	var key: String = track_key.to_lower().strip_edges()
	if key == "":
		key = "stage1"
	if key != "boss" and current_boss_profile != -1:
		current_boss_profile = -1
		_apply_eq_profile([2.2, 2.8, -1.0, 0.4, 1.8, 2.2], 0.46, 0.15)
	if key == current_key and player != null and player.playing:
		return
	current_key = key

	var use_warm_filter: bool = false
	base_pitch = 1.0
	match key:
		"title":
			base_track_db = -5.5
		"prologue":
			base_track_db = -6.0
		"tavern":
			base_track_db = -7.5
			use_warm_filter = _find_dedicated_track("tavern") == ""
			base_pitch = 0.96 if use_warm_filter else 1.0
		"shop":
			base_track_db = -7.0
		"stage1":
			base_track_db = -6.8
		"stage2":
			base_track_db = -6.8
		"stage3":
			base_track_db = -6.2
		"stage4":
			base_track_db = -6.2
		"stage5":
			base_track_db = -5.8
		"boss":
			base_track_db = -3.0
		_:
			base_track_db = -7.0

	if AudioServer.get_bus_effect_count(bgm_bus_idx) > 0:
		AudioServer.set_bus_effect_enabled(bgm_bus_idx, 0, use_warm_filter or tension_mode == 2)

	var path: String = _resolve_track_path(key)
	if path == "":
		push_warning("BGMManager: 트랙을 찾지 못했습니다 -> %s" % key)
		return

	if path == current_path and player != null and player.playing:
		player.pitch_scale = base_pitch * (1.032 if tension_mode == 1 else 1.0)
		_apply_volume(0.55)
		return

	var stream: AudioStream = _load_audio(path)
	if stream == null:
		push_warning("BGMManager: 오디오 로드 실패 -> %s" % path)
		return

	_enable_stream_loop(stream)
	current_path = path

	# 듀얼 채널 심리스 크로스페이드(1.10초): 이전 곡이 부드럽게 사라지며 새 곡이 자연스럽게 등장!
	var prev_pl: AudioStreamPlayer = player
	using_a = not using_a
	var next_pl: AudioStreamPlayer = player_a if using_a else player_b
	player = next_pl

	next_pl.stream = stream
	next_pl.pitch_scale = base_pitch * (1.032 if tension_mode == 1 else 1.0)
	next_pl.volume_db = -36.0
	next_pl.play()

	if fade_tween != null and fade_tween.is_valid():
		fade_tween.kill()
	var target_db: float = _calc_target_db()
	fade_tween = create_tween()
	fade_tween.set_parallel(true)
	fade_tween.tween_property(next_pl, "volume_db", target_db, 1.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if prev_pl != null and prev_pl != next_pl and prev_pl.playing:
		fade_tween.tween_property(prev_pl, "volume_db", -46.0, 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		fade_tween.chain().tween_callback(func() -> void:
			if prev_pl != null and prev_pl != player:
				prev_pl.stop()
		)

func _calc_target_db() -> float:
	if is_muted:
		return -80.0
	var boost: float = 1.8 if tension_mode == 1 else (-1.2 if tension_mode == 2 else 0.0)
	return clampf(base_track_db + user_volume_db + boost, -40.0, 4.0)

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
	if TRACK_PATHS.has(key):
		var direct: String = str(TRACK_PATHS[key])
		if ResourceLoader.exists(direct) or FileAccess.file_exists(direct):
			return direct
	var dedicated: String = _find_dedicated_track(key)
	if dedicated != "":
		return dedicated
	if TRACK_KEYWORDS.has(key):
		var kws: Array = TRACK_KEYWORDS[key] as Array
		for kw_v: Variant in kws:
			var kw: String = str(kw_v).to_lower()
			for f: String in discovered_files:
				if f.get_file().to_lower().contains(kw):
					return f
	if not discovered_files.is_empty():
		return discovered_files[0]
	return ""

func _load_audio(res_path: String) -> AudioStream:
	# 트랙 전환 시 대용량 MP3 디스크 재로딩 프리징 방지 (메모리 캐시!)
	if stream_cache.has(res_path):
		return stream_cache[res_path] as AudioStream
	var loaded: AudioStream = null
	if ResourceLoader.exists(res_path):
		var res: Resource = load(res_path)
		if res is AudioStream:
			loaded = res as AudioStream
	if loaded == null:
		var abs_path: String = ProjectSettings.globalize_path(res_path)
		if FileAccess.file_exists(abs_path):
			var low: String = res_path.to_lower()
			if low.ends_with(".mp3"):
				loaded = AudioStreamMP3.load_from_file(abs_path)
			elif low.ends_with(".ogg"):
				loaded = AudioStreamOggVorbis.load_from_file(abs_path)
			elif low.ends_with(".wav"):
				loaded = AudioStreamWAV.load_from_file(abs_path)
	if loaded != null:
		stream_cache[res_path] = loaded
	return loaded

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
	var target_db: float = _calc_target_db()
	fade_tween = create_tween()
	fade_tween.tween_property(player, "volume_db", target_db, fade_sec)

func _on_track_finished_a() -> void:
	if player_a != null and player_a == player and player_a.stream != null:
		player_a.play()

func _on_track_finished_b() -> void:
	if player_b != null and player_b == player and player_b.stream != null:
		player_b.play()
