class_name SfxBank
extends RefCounted

const SFX_DIR: String = "res://assets/audio/sfx/"

static func build_streams() -> Dictionary:
	var streams: Dictionary = {
		"slash": _make_wave(0.10, 520.0, 105.0, 0.36, true),
		"hit": _make_heavy_boom(0.11, 240.0, 52.0, 0.54),
		"crit": _make_heavy_boom(0.19, 540.0, 85.0, 0.62),
		"brutal": _make_heavy_boom(0.36, 380.0, 38.0, 0.68),
		"warn": _make_metal_clash(0.14, 1680.0, 0.36),
		"roll": _make_wave(0.11, 240.0, 84.0, 0.28, true),
		"just_dodge": _make_two_tone_chime(0.24, 587.33, 1174.66, 0.38),
		"magic": _make_wave(0.15, 290.0, 740.0, 0.32, false),
		"fairy": _make_two_tone_chime(0.30, 783.99, 1318.51, 0.34),
		"gem_pick": _make_two_tone_chime(0.14, 1318.51, 1975.53, 0.24),
		"portal": _make_wave(0.24, 340.0, 820.0, 0.32, false),
		"carve": _make_wave(0.16, 440.0, 680.0, 0.32, false),
		"forge_hit": _make_metal_clash(0.26, 920.0, 0.46),
		"forge_done": _make_metal_clash(0.42, 740.0, 0.48),
		"boss_roar": _make_heavy_boom(0.42, 165.0, 38.0, 0.52),
		"trap": _make_wave(0.22, 260.0, 95.0, 0.42, true),
		"shop_open": _make_two_tone_chime(0.34, 659.25, 987.77, 0.28),
		"coin_buy": _make_two_tone_chime(0.24, 1174.66, 1760.0, 0.30),
		"shop_deny": _make_wave(0.18, 210.0, 140.0, 0.30, false),
		"paper_open": _make_wave(0.14, 520.0, 260.0, 0.20, true),
		"ui_hover": _make_wave(0.04, 620.0, 780.0, 0.09, false),
		"guard_up": _make_wave(0.09, 320.0, 480.0, 0.22, false),
		"guard_block": _make_metal_clash(0.16, 520.0, 0.42),
		"parry": _make_metal_clash(0.38, 1280.0, 0.52)
	}
	# Steam 출시용 실녹음 Foley 효과음 자동 로더:
	# res://assets/audio/sfx/<key>.wav (또는 .ogg / .mp3) 파일이 있으면 합성음을 자동 교체!
	var exts: Array[String] = [".wav", ".ogg", ".mp3"]
	for key_v: Variant in streams.keys():
		var key: String = str(key_v)
		for ext: String in exts:
			var p: String = SFX_DIR + key + ext
			if ResourceLoader.exists(p):
				var res: Resource = load(p)
				if res is AudioStream:
					streams[key] = res as AudioStream
					break
	return streams

static func _make_metal_clash(dur: float, base_f: float, vol: float) -> AudioStreamWAV:
	# 카잔·세키로식 금속 배음("깡—!") 패링·강철 충돌 파형 합성
	var rate: int = 22050
	var count: int = int(dur * float(rate))
	var data: PackedByteArray = PackedByteArray()
	data.resize(count)
	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		p1 += TAU * base_f / float(rate)
		p2 += TAU * (base_f * 2.76) / float(rate)
		p3 += TAU * (base_f * 5.40) / float(rate)
		var ring: float = sin(p1) * 0.52 + sin(p2) * 0.30 + sin(p3) * 0.18
		var crack: float = randf_range(-1.0, 1.0) * exp(-t * 48.0) * 0.75
		var env: float = exp(-t * 7.2) * vol
		var v: int = int(clampf((ring + crack) * env, -1.0, 1.0) * 127.0)
		data[i] = v & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav

static func _make_heavy_boom(dur: float, f0: float, f1: float, vol: float) -> AudioStreamWAV:
	# 저역 서브베이스 + 임팩트 노이즈가 깔리는 묵직한 타격/브루탈/포효 합성
	var rate: int = 22050
	var count: int = int(dur * float(rate))
	var data: PackedByteArray = PackedByteArray()
	data.resize(count)
	var phase: float = 0.0
	var sub_p: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var freq: float = lerpf(f0, f1, pow(t, 0.55))
		phase += TAU * freq / float(rate)
		sub_p += TAU * maxf(36.0, freq * 0.48) / float(rate)
		var body: float = sin(phase) * 0.55 + sin(sub_p) * 0.45
		var snap: float = randf_range(-1.0, 1.0) * exp(-t * 24.0) * 0.55
		var env: float = exp(-t * 5.5) * vol
		var v: int = int(clampf(tanh((body + snap) * 1.4) * env, -1.0, 1.0) * 127.0)
		data[i] = v & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav

static func _make_wave(dur: float, f0: float, f1: float, vol: float, noisy: bool) -> AudioStreamWAV:
	var rate: int = 22050
	var count: int = int(dur * float(rate))
	var data: PackedByteArray = PackedByteArray()
	data.resize(count)
	var phase: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var freq: float = lerpf(f0, f1, t)
		phase += TAU * freq / float(rate)
		var env: float = (1.0 - t) * vol
		var s: float = sin(phase)
		if noisy:
			s = s * 0.55 + randf_range(-1.0, 1.0) * 0.45
		var v: int = int(clampf(s * env, -1.0, 1.0) * 127.0)
		data[i] = v & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav

static func _make_two_tone_chime(dur: float, f1: float, f2: float, vol: float) -> AudioStreamWAV:
	var rate: int = 22050
	var count: int = int(dur * float(rate))
	var split: int = int(float(count) * 0.38)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count)
	var p1: float = 0.0
	var p2: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		p1 += TAU * f1 / float(rate)
		var sig: float = sin(p1) * 0.65 + sin(p1 * 2.0) * 0.25 + sin(p1 * 3.0) * 0.10
		var env1: float = exp(-t * 6.5)
		var total: float = sig * env1 * 0.75
		if i >= split:
			var t2: float = float(i - split) / float(maxi(1, count - split))
			p2 += TAU * f2 / float(rate)
			var sig2: float = sin(p2) * 0.68 + sin(p2 * 2.0) * 0.22 + sin(p2 * 3.0) * 0.10
			var env2: float = exp(-t2 * 5.2)
			total += sig2 * env2 * 0.90
		var v: int = int(clampf(total * vol, -1.0, 1.0) * 127.0)
		data[i] = v & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav
