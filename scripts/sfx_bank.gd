class_name SfxBank
extends RefCounted

const SFX_DIR: String = "res://assets/audio/sfx/"
const MIX_RATE: int = 44100

static func build_streams() -> Dictionary:
	var streams: Dictionary = {
		"slash": _make_steel_slash(0.14, 920.0, 190.0, 0.50),
		"hit": _make_heavy_boom(0.15, 220.0, 48.0, 0.68, false),
		"crit": _make_heavy_boom(0.24, 480.0, 62.0, 0.78, true),
		"brutal": _make_heavy_boom(0.46, 340.0, 34.0, 0.86, true),
		"warn": _make_metal_clash(0.16, 1740.0, 0.42),
		"roll": _make_steel_slash(0.13, 380.0, 110.0, 0.34),
		"just_dodge": _make_harmonic_chime(0.28, 587.33, 880.0, 1174.66, 0.44),
		"magic": _make_arcane_whoosh(0.22, 310.0, 860.0, 0.40),
		"fairy": _make_harmonic_chime(0.38, 659.25, 987.77, 1318.51, 0.40),
		"gem_pick": _make_harmonic_chime(0.16, 1046.50, 1567.98, 2093.0, 0.28),
		"portal": _make_arcane_whoosh(0.32, 260.0, 740.0, 0.42),
		"carve": _make_steel_slash(0.18, 640.0, 320.0, 0.38),
		"forge_hit": _make_metal_clash(0.32, 860.0, 0.56),
		"forge_done": _make_metal_clash(0.52, 680.0, 0.62),
		"boss_roar": _make_heavy_boom(0.56, 148.0, 32.0, 0.72, false),
		"trap": _make_heavy_boom(0.24, 290.0, 74.0, 0.54, false),
		"shop_open": _make_harmonic_chime(0.34, 523.25, 783.99, 1046.50, 0.32),
		"coin_buy": _make_harmonic_chime(0.26, 1174.66, 1479.98, 1760.0, 0.34),
		"shop_deny": _make_heavy_boom(0.16, 190.0, 115.0, 0.36, false),
		"paper_open": _make_steel_slash(0.13, 620.0, 280.0, 0.24),
		"ui_hover": _make_harmonic_chime(0.05, 740.0, 1110.0, 0.0, 0.14),
		"guard_up": _make_metal_clash(0.11, 560.0, 0.30),
		"guard_block": _make_metal_clash(0.20, 480.0, 0.54),
		"parry": _make_metal_clash(0.46, 1320.0, 0.66),
		"boot_ember": _make_boot_ember(1.65, 0.58),
		"mega_evolve": _make_mega_evolve(0.88, 0.72),
		"boss_horn": _make_boss_horn(0.95, 0.70),
		"potion": _make_harmonic_chime(0.32, 587.33, 880.0, 1318.51, 0.38),
		"level_up": _make_harmonic_chime(0.62, 523.25, 783.99, 1046.50, 0.48),
		"ui_click": _make_heavy_boom(0.06, 320.0, 140.0, 0.28, false)
	}
	# Steam 출시용 실녹음 Foley 효과음 자동 로더:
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

static func _pack_pcm16(samples: PackedFloat32Array) -> AudioStreamWAV:
	var count: int = samples.size()
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	for i: int in range(count):
		var s: int = int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	return wav

static func _make_steel_slash(dur: float, f0: float, f1: float, vol: float) -> AudioStreamWAV:
	# 다층 강철 검격: 밴드패스 바람 가르기 + 칼날 고역 쉬머 + 묵직한 저중역 컷!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var ph: float = 0.0
	var edge_ph: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var atk_env: float = clampf(t * 28.0, 0.0, 1.0)
		var env: float = atk_env * exp(-t * 7.8) * vol
		var freq: float = lerpf(f0, f1, pow(t, 0.55))
		ph += TAU * freq / float(MIX_RATE)
		edge_ph += TAU * (freq * 3.15) / float(MIX_RATE)
		var raw_n: float = randf_range(-1.0, 1.0)
		var cut_a: float = clampf(lerpf(0.32, 0.07, t), 0.03, 0.45)
		lp1 += (raw_n - lp1) * cut_a
		lp2 += (lp1 - lp2) * (cut_a * 0.55)
		var whoosh: float = (lp1 - lp2) * 1.85
		var blade: float = sin(ph) * 0.28 + sin(edge_ph) * 0.14 * exp(-t * 14.0)
		out[i] = tanh((whoosh + blade) * 1.45) * env
	return _pack_pcm16(out)

static func _make_metal_clash(dur: float, base_f: float, vol: float) -> AudioStreamWAV:
	# 세키로·카잔식 고공명 강철 패링("깡—!") + 쇳소리 잔향 & 임팩트 펀치!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0
	var p4: float = 0.0
	var sub_p: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		p1 += TAU * base_f / float(MIX_RATE)
		p2 += TAU * (base_f * 2.756) / float(MIX_RATE)
		p3 += TAU * (base_f * 5.404) / float(MIX_RATE)
		p4 += TAU * (base_f * 1.012) / float(MIX_RATE)
		sub_p += TAU * maxf(68.0, base_f * 0.14) / float(MIX_RATE)
		var ring: float = (sin(p1) * 0.36 + sin(p4) * 0.26) * exp(-t * 4.8)
		ring += sin(p2) * 0.24 * exp(-t * 7.6) + sin(p3) * 0.14 * exp(-t * 12.0)
		var punch: float = sin(sub_p) * exp(-t * 22.0) * 0.45
		var spark: float = randf_range(-1.0, 1.0) * exp(-t * 58.0) * 0.85
		out[i] = tanh((ring + punch + spark) * 1.35) * vol
	return _pack_pcm16(out)

static func _make_heavy_boom(dur: float, f0: float, f1: float, vol: float, add_steel: bool) -> AudioStreamWAV:
	# 시네마틱 타격/치명타/브루탈/보스 포효: 45Hz 서브베이스 + 중역 펀치 + 크런치 + (선택)강철 파열음!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var ph: float = 0.0
	var sub_p: float = 0.0
	var st_p: float = 0.0
	var lp_n: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var freq: float = lerpf(f0, f1, pow(t, 0.45))
		ph += TAU * freq / float(MIX_RATE)
		sub_p += TAU * maxf(32.0, freq * 0.46) / float(MIX_RATE)
		st_p += TAU * 1480.0 / float(MIX_RATE)
		var body: float = sin(ph) * 0.50 + sin(sub_p) * 0.58
		lp_n += (randf_range(-1.0, 1.0) - lp_n) * 0.26
		var crunch: float = lp_n * exp(-t * 20.0) * 0.72
		var steel: float = (sin(st_p) * 0.24 + sin(st_p * 2.4) * 0.14) * exp(-t * 11.0) if add_steel else 0.0
		var env: float = clampf(t * 90.0, 0.0, 1.0) * exp(-t * 4.9) * vol
		out[i] = tanh((body + crunch + steel) * 1.55) * env
	return _pack_pcm16(out)

static func _make_arcane_whoosh(dur: float, f0: float, f1: float, vol: float) -> AudioStreamWAV:
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var ph: float = 0.0
	var ph2: float = 0.0
	var lp: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var freq: float = lerpf(f0, f1, t)
		ph += TAU * freq / float(MIX_RATE)
		ph2 += TAU * (freq * 1.505) / float(MIX_RATE)
		lp += (randf_range(-1.0, 1.0) - lp) * 0.14
		var env: float = sin(t * PI) * exp(-t * 2.4) * vol
		out[i] = tanh((sin(ph) * 0.46 + sin(ph2) * 0.30 + lp * 0.48) * 1.25) * env
	return _pack_pcm16(out)

static func _make_harmonic_chime(dur: float, f1: float, f2: float, f3: float, vol: float) -> AudioStreamWAV:
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var s2: int = int(float(count) * 0.22)
	var s3: int = int(float(count) * 0.44)
	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		p1 += TAU * f1 / float(MIX_RATE)
		var sig: float = (sin(p1) * 0.62 + sin(p1 * 2.0) * 0.24 + sin(p1 * 3.0) * 0.08) * exp(-t * 6.0) * 0.65
		if f2 > 1.0 and i >= s2:
			var t2: float = float(i - s2) / float(maxi(1, count - s2))
			p2 += TAU * f2 / float(MIX_RATE)
			sig += (sin(p2) * 0.64 + sin(p2 * 2.0) * 0.22) * exp(-t2 * 5.2) * 0.60
		if f3 > 1.0 and i >= s3:
			var t3: float = float(i - s3) / float(maxi(1, count - s3))
			p3 += TAU * f3 / float(MIX_RATE)
			sig += (sin(p3) * 0.66 + sin(p3 * 2.0) * 0.20) * exp(-t3 * 4.5) * 0.65
		out[i] = clampf(sig * vol, -1.0, 1.0)
	return _pack_pcm16(out)

static func _make_boot_ember(dur: float, vol: float) -> AudioStreamWAV:
	# 부트 오프닝 시네마틱 사운드: 웅장한 다크 오케스트라 D2-A2 저음 드론 + 성화 점화 황금 차임!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var p_d2: float = 0.0
	var p_a2: float = 0.0
	var p_d3: float = 0.0
	var p_ch: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		p_d2 += TAU * 73.42 / float(MIX_RATE)
		p_a2 += TAU * 110.0 / float(MIX_RATE)
		p_d3 += TAU * 146.83 / float(MIX_RATE)
		p_ch += TAU * 587.33 / float(MIX_RATE)
		var env_d: float = clampf(t * 2.4, 0.0, 1.0) * clampf((1.0 - t) * 2.2, 0.0, 1.0)
		var drone: float = (sin(p_d2) * 0.45 + sin(p_d2 * 2.0) * 0.22 + sin(p_a2) * 0.28 + sin(p_d3) * 0.16) * env_d
		var chime: float = 0.0
		if t > 0.36:
			var tc: float = (t - 0.36) / 0.64
			chime = (sin(p_ch) * 0.42 + sin(p_ch * 1.5) * 0.24 + sin(p_ch * 2.0) * 0.14) * exp(-tc * 4.5) * clampf(tc * 30.0, 0.0, 1.0)
		out[i] = tanh((drone + chime) * 1.35) * vol
	return _pack_pcm16(out)

static func _make_mega_evolve(dur: float, vol: float) -> AudioStreamWAV:
	# Ω 메가진화 전용: 수정 공명 상승 아르페지오 + 42Hz 서브베이스 각성 대폭발!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var p_sub: float = 0.0
	var p_riser: float = 0.0
	var p_bell: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var rf: float = lerpf(240.0, 1180.0, pow(t, 1.5))
		p_riser += TAU * rf / float(MIX_RATE)
		var sub_f: float = lerpf(110.0, 38.0, clampf((t - 0.28) * 1.6, 0.0, 1.0))
		p_sub += TAU * sub_f / float(MIX_RATE)
		p_bell += TAU * 880.0 / float(MIX_RATE)
		var riser: float = (sin(p_riser) * 0.34 + sin(p_riser * 1.5) * 0.20) * clampf(t * 5.0, 0.0, 1.0) * clampf((0.42 - t) * 4.0, 0.0, 1.0)
		var boom: float = 0.0
		if t >= 0.28:
			var tb: float = (t - 0.28) / 0.72
			boom = (sin(p_sub) * 0.68 + sin(p_bell) * 0.26 * exp(-tb * 4.2) + sin(p_bell * 1.498) * 0.20 * exp(-tb * 5.0)) * exp(-tb * 3.8)
		out[i] = tanh((riser + boom) * 1.5) * vol
	return _pack_pcm16(out)

static func _make_boss_horn(dur: float, vol: float) -> AudioStreamWAV:
	# 보스 등장 · 심연 메가 폭주 웅장한 브라스 워혼(War Horn)!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var p1: float = 0.0
	var p2: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var f: float = lerpf(68.0, 62.0, t)
		p1 += TAU * f / float(MIX_RATE)
		p2 += TAU * (f * 1.498) / float(MIX_RATE)
		var brass: float = sin(p1) * 0.45 + sin(p1 * 2.0) * 0.32 + sin(p1 * 3.0) * 0.22 + sin(p1 * 4.0) * 0.14 + sin(p2) * 0.26
		var env: float = clampf(t * 8.0, 0.0, 1.0) * exp(-t * 2.1)
		out[i] = tanh(brass * 1.65) * env * vol
	return _pack_pcm16(out)
