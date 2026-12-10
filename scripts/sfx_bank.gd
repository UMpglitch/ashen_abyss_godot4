class_name SfxBank
extends RefCounted

const SFX_DIR: String = "res://assets/audio/sfx/"
const MIX_RATE: int = 44100

static func build_streams() -> Dictionary:
	var streams: Dictionary = {
		# 핵심 근접/타격 사운드 (묵직한 35~75Hz 서브베이스 + 무거운 강철 절삭음 + 다크 던전 잔향!)
		"slash": _make_steel_slash(0.20, 780.0, 118.0, 0.66),
		"sword_heavy": _make_steel_slash(0.30, 520.0, 82.0, 0.82),
		"hit": _make_layered_combat_hit(0.24, 185.0, 36.0, 0.90, false),
		"crit": _make_layered_combat_hit(0.38, 420.0, 38.0, 0.98, true),
		"brutal": _make_heavy_boom(0.60, 310.0, 28.0, 0.98, true),
		"hurt": _make_layered_combat_hit(0.28, 165.0, 34.0, 0.92, true),
		"footstep": _make_heavy_boom(0.085, 130.0, 48.0, 0.24, false),
		"land_thump": _make_heavy_boom(0.16, 150.0, 38.0, 0.56, false),
		"warn": _make_metal_clash(0.20, 1480.0, 0.54),
		"roll": _make_steel_slash(0.20, 320.0, 78.0, 0.48),
		"just_dodge": _make_harmonic_chime(0.32, 587.33, 880.0, 1318.51, 0.52),
		"magic": _make_arcane_whoosh(0.28, 300.0, 960.0, 0.52),
		"fairy": _make_harmonic_chime(0.42, 659.25, 987.77, 1318.51, 0.46),
		"gem_pick": _make_harmonic_chime(0.16, 1046.50, 1567.98, 2093.0, 0.30),
		"portal": _make_arcane_whoosh(0.38, 240.0, 820.0, 0.52),
		"carve": _make_steel_slash(0.20, 660.0, 300.0, 0.44),
		"forge_hit": _make_metal_clash(0.36, 880.0, 0.62),
		"forge_done": _make_metal_clash(0.58, 690.0, 0.68),
		"boss_roar": _make_boss_roar(0.76, 0.84),
		"trap": _make_heavy_boom(0.26, 300.0, 68.0, 0.62, false),
		"shop_open": _make_harmonic_chime(0.34, 523.25, 783.99, 1046.50, 0.34),
		"coin_buy": _make_harmonic_chime(0.26, 1174.66, 1479.98, 1760.0, 0.38),
		"shop_deny": _make_heavy_boom(0.16, 190.0, 115.0, 0.38, false),
		"paper_open": _make_steel_slash(0.13, 620.0, 280.0, 0.26),
		"ui_hover": _make_harmonic_chime(0.05, 740.0, 1110.0, 0.0, 0.16),
		"guard_up": _make_metal_clash(0.16, 460.0, 0.48),
		"guard_block": _make_metal_clash(0.30, 390.0, 0.78),
		"parry": _make_metal_clash(0.62, 1180.0, 0.88),
		"boot_ember": _make_boot_ember(1.65, 0.64),
		"mega_evolve": _make_mega_evolve(0.96, 0.82),
		"boss_horn": _make_boss_horn(1.08, 0.80),
		"potion": _make_harmonic_chime(0.34, 587.33, 880.0, 1318.51, 0.44),
		"level_up": _make_harmonic_chime(0.68, 523.25, 783.99, 1046.50, 0.56),
		"ui_click": _make_parchment_anvil_click(0.085, 0.38),
		"boss_rush_fanfare": _make_harmonic_chime(0.95, 293.66, 440.0, 587.33, 0.72),
		# 신규 스킬 임팩트 전용 스튜디오급 효과음 8종!
		"chain_impact": _make_chain_impact(0.52, 0.86),
		"fire_meteor": _make_fire_meteor(0.66, 0.84),
		"ice_shatter": _make_ice_shatter(0.46, 0.74),
		"lightning_strike": _make_lightning_strike(0.50, 0.82),
		"holy_pillar": _make_holy_pillar(0.62, 0.78),
		"dark_explode": _make_dark_explode(0.58, 0.80),
		"beast_morph": _make_beast_morph(0.54, 0.78),
		"arrow_volley": _make_arrow_volley(0.34, 0.68),
		# D&D 2 아케이드 액션 전용 Foley & 스테이지 클리어 팡파르
		"dash": _make_steel_slash(0.18, 480.0, 140.0, 0.46),
		"jump": _make_arcane_whoosh(0.15, 220.0, 560.0, 0.42),
		"slide": _make_steel_slash(0.24, 420.0, 95.0, 0.48),
		"eat_food": _make_harmonic_chime(0.34, 440.0, 659.25, 880.0, 0.46),
		"stage_clear": _make_stage_clear_fanfare(1.25, 0.72)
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

static func _make_layered_combat_hit(dur: float, f0: float, f1: float, vol: float, is_crit: bool) -> AudioStreamWAV:
	# 3레이어 오가닉 타격 Foley: (1) 36~70Hz 묵직한 흉곽 서브펀치 + (2) 가죽/갑옷 크런치 노이즈 + (3) 강철 잔향 링!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var p_sub: float = 0.0
	var p_ring1: float = 0.0
	var p_ring2: float = 0.0
	var lp: float = 0.0
	var bp: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var freq: float = lerpf(f0, f1, pow(t, 0.42))
		p_sub += TAU * freq / float(MIX_RATE)
		p_ring1 += TAU * (1420.0 if is_crit else 960.0) / float(MIX_RATE)
		p_ring2 += TAU * (2180.0 if is_crit else 1480.0) / float(MIX_RATE)
		var raw: float = randf_range(-1.0, 1.0)
		lp += (raw - lp) * 0.24
		bp += (lp - bp) * 0.14
		var crunch: float = (lp - bp) * (1.35 if is_crit else 1.05) * exp(-t * 28.0)
		var snap: float = raw * exp(-t * 62.0) * (1.10 if is_crit else 0.78)
		var sub: float = sin(p_sub) * 0.84 * exp(-t * (5.2 if is_crit else 7.2))
		var steel: float = (sin(p_ring1) * 0.26 + sin(p_ring2) * 0.16) * exp(-t * (7.5 if is_crit else 14.0)) * (1.0 if is_crit else 0.42)
		var attack: float = clampf(t * 180.0, 0.0, 1.0)
		out[i] = tanh((sub + crunch + snap + steel) * 1.55) * attack * vol
	return _pack_pcm16(out)

static func _make_parchment_anvil_click(dur: float, vol: float) -> AudioStreamWAV:
	# 다크판타지 UI 클릭: 짧은 흑요석·황동 탭 + 미세 고역 금속 반짝임
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var p1: float = 0.0
	var p2: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		p1 += TAU * lerpf(520.0, 190.0, t) / float(MIX_RATE)
		p2 += TAU * 1840.0 / float(MIX_RATE)
		var tap: float = sin(p1) * 0.65 * exp(-t * 32.0)
		var brass: float = sin(p2) * 0.24 * exp(-t * 22.0)
		var grit: float = randf_range(-1.0, 1.0) * 0.22 * exp(-t * 55.0)
		out[i] = clampf((tap + brass + grit) * vol, -1.0, 1.0)
	return _pack_pcm16(out)

static func _pack_pcm16(samples: PackedFloat32Array) -> AudioStreamWAV:
	var count: int = samples.size()
	# 스튜디오급 스테레오 3-탭 다크 던전 공간 잔향(Early Reflection + Stereo Haas Widening)
	var tap1: int = int(0.017 * float(MIX_RATE))
	var tap2: int = int(0.039 * float(MIX_RATE))
	var tap3: int = int(0.078 * float(MIX_RATE))
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 4) # Stereo 16-bit PCM
	for i: int in range(count):
		var dry: float = samples[i]
		var vl: float = dry
		var vr: float = dry
		if i >= tap1:
			vl += samples[i - tap1] * 0.19
			vr += samples[i - int(tap1 * 0.72)] * 0.15
		if i >= tap2:
			vr += samples[i - tap2] * 0.14
			vl += samples[i - int(tap2 * 0.85)] * 0.09
		if i >= tap3:
			vl += samples[i - tap3] * 0.07
			vr += samples[i - int(tap3 * 0.92)] * 0.07
		var sl: int = int(clampf(tanh(vl * 1.12), -1.0, 1.0) * 32767.0)
		var sr: int = int(clampf(tanh(vr * 1.12), -1.0, 1.0) * 32767.0)
		var off: int = i * 4
		data[off] = sl & 0xFF
		data[off + 1] = (sl >> 8) & 0xFF
		data[off + 2] = sr & 0xFF
		data[off + 3] = (sr >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = true
	wav.data = data
	return wav

static func _make_steel_slash(dur: float, f0: float, f1: float, vol: float) -> AudioStreamWAV:
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var ph: float = 0.0
	var edge_ph: float = 0.0
	var sub_ph: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var atk_env: float = clampf(t * 36.0, 0.0, 1.0)
		var env: float = atk_env * exp(-t * 6.8) * vol
		var freq: float = lerpf(f0, f1, pow(t, 0.52))
		ph += TAU * freq / float(MIX_RATE)
		edge_ph += TAU * (freq * 3.22) / float(MIX_RATE)
		sub_ph += TAU * lerpf(160.0, 58.0, t) / float(MIX_RATE)
		var raw_n: float = randf_range(-1.0, 1.0)
		var cut_a: float = clampf(lerpf(0.38, 0.07, t), 0.03, 0.48)
		lp1 += (raw_n - lp1) * cut_a
		lp2 += (lp1 - lp2) * (cut_a * 0.52)
		var whoosh: float = (lp1 - lp2) * 2.15
		var blade: float = sin(ph) * 0.30 + sin(edge_ph) * 0.18 * exp(-t * 12.0) + sin(sub_ph) * 0.28 * exp(-t * 11.0)
		out[i] = tanh((whoosh + blade) * 1.55) * env
	return _pack_pcm16(out)

static func _make_metal_clash(dur: float, base_f: float, vol: float) -> AudioStreamWAV:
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
		p4 += TAU * (base_f * 1.014) / float(MIX_RATE)
		sub_p += TAU * maxf(58.0, base_f * 0.12) / float(MIX_RATE)
		var ring: float = (sin(p1) * 0.40 + sin(p4) * 0.30) * exp(-t * 4.2)
		ring += sin(p2) * 0.26 * exp(-t * 7.0) + sin(p3) * 0.16 * exp(-t * 11.5)
		var punch: float = sin(sub_p) * exp(-t * 18.0) * 0.56
		var spark: float = randf_range(-1.0, 1.0) * exp(-t * 52.0) * 0.95
		out[i] = tanh((ring + punch + spark) * 1.48) * vol
	return _pack_pcm16(out)

static func _make_heavy_boom(dur: float, f0: float, f1: float, vol: float, add_steel: bool) -> AudioStreamWAV:
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var ph: float = 0.0
	var sub_p: float = 0.0
	var st_p: float = 0.0
	var lp_n: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var freq: float = lerpf(f0, f1, pow(t, 0.42))
		ph += TAU * freq / float(MIX_RATE)
		sub_p += TAU * maxf(30.0, freq * 0.44) / float(MIX_RATE)
		st_p += TAU * 1580.0 / float(MIX_RATE)
		var body: float = sin(ph) * 0.54 + sin(sub_p) * 0.68
		lp_n += (randf_range(-1.0, 1.0) - lp_n) * 0.28
		var crack: float = randf_range(-1.0, 1.0) * exp(-t * 68.0) * 0.85
		var crunch: float = lp_n * exp(-t * 16.0) * 0.78
		var steel: float = (sin(st_p) * 0.28 + sin(st_p * 2.42) * 0.16) * exp(-t * 9.5) if add_steel else 0.0
		var env: float = clampf(t * 110.0, 0.0, 1.0) * exp(-t * 4.4) * vol
		out[i] = tanh((body + crunch + crack + steel) * 1.65) * env
	return _pack_pcm16(out)

static func _make_boss_roar(dur: float, vol: float) -> AudioStreamWAV:
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var p1: float = 0.0
	var p2: float = 0.0
	var pm: float = 0.0
	var lp: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var f: float = lerpf(118.0, 44.0, pow(t, 0.65))
		pm += TAU * lerpf(28.0, 14.0, t) / float(MIX_RATE)
		var growl_mod: float = 1.0 + sin(pm) * 0.22
		p1 += TAU * (f * growl_mod) / float(MIX_RATE)
		p2 += TAU * (f * 1.498) / float(MIX_RATE)
		lp += (randf_range(-1.0, 1.0) - lp) * 0.16
		var env: float = clampf(t * 14.0, 0.0, 1.0) * exp(-t * 2.5) * vol
		var sig: float = sin(p1) * 0.56 + sin(p1 * 2.0) * 0.28 + sin(p2) * 0.30 + lp * 0.72
		out[i] = tanh(sig * 1.85) * env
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
		lp += (randf_range(-1.0, 1.0) - lp) * 0.16
		var env: float = sin(t * PI) * exp(-t * 2.1) * vol
		out[i] = tanh((sin(ph) * 0.48 + sin(ph2) * 0.34 + lp * 0.54) * 1.38) * env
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
		var sig: float = (sin(p1) * 0.62 + sin(p1 * 2.0) * 0.24 + sin(p1 * 3.0) * 0.08) * exp(-t * 5.6) * 0.65
		if f2 > 1.0 and i >= s2:
			var t2: float = float(i - s2) / float(maxi(1, count - s2))
			p2 += TAU * f2 / float(MIX_RATE)
			sig += (sin(p2) * 0.64 + sin(p2 * 2.0) * 0.22) * exp(-t2 * 4.8) * 0.60
		if f3 > 1.0 and i >= s3:
			var t3: float = float(i - s3) / float(maxi(1, count - s3))
			p3 += TAU * f3 / float(MIX_RATE)
			sig += (sin(p3) * 0.66 + sin(p3 * 2.0) * 0.20) * exp(-t3 * 4.2) * 0.65
		out[i] = clampf(sig * vol, -1.0, 1.0)
	return _pack_pcm16(out)

static func _make_chain_impact(dur: float, vol: float) -> AudioStreamWAV:
	# ⚡ 스킬 연계 폭렬: 지진급 42Hz 서브 드롭 + 고압 번개 크랙 + 강철 링 공명!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var ps: float = 0.0
	var pm: float = 0.0
	var pb: float = 0.0
	var lp: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		ps += TAU * lerpf(185.0, 36.0, pow(t, 0.36)) / float(MIX_RATE)
		pm += TAU * lerpf(1680.0, 920.0, t) / float(MIX_RATE)
		pb += TAU * 1320.0 / float(MIX_RATE)
		var raw: float = randf_range(-1.0, 1.0)
		lp += (raw - lp) * 0.24
		var snap: float = raw * exp(-t * 48.0) * 1.15
		var sub: float = sin(ps) * 0.78 * exp(-t * 3.8)
		var ring: float = (sin(pm) * 0.26 + sin(pb) * 0.22 + sin(pb * 1.5) * 0.16) * exp(-t * 5.8)
		var zap: float = (raw - lp) * 0.65 * exp(-t * 14.0)
		out[i] = tanh((sub + snap + ring + zap) * 1.6) * clampf(t * 140.0, 0.0, 1.0) * vol
	return _pack_pcm16(out)

static func _make_fire_meteor(dur: float, vol: float) -> AudioStreamWAV:
	# 🔥 화염 메테오·폭발: 저역 용암 폭발 + 치솟는 화염 크래클!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var ps: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		ps += TAU * lerpf(150.0, 32.0, pow(t, 0.5)) / float(MIX_RATE)
		var n: float = randf_range(-1.0, 1.0)
		lp1 += (n - lp1) * lerpf(0.28, 0.06, t)
		lp2 += (lp1 - lp2) * 0.12
		var crackle: float = (n * 0.55 if absf(n) > 0.90 else 0.0) * exp(-t * 3.2)
		var rumble: float = (sin(ps) * 0.68 + lp2 * 1.35) * exp(-t * 3.2)
		var whoosh: float = (lp1 - lp2) * 1.10 * exp(-t * 5.4)
		out[i] = tanh((rumble + whoosh + crackle) * 1.55) * clampf(t * 60.0, 0.0, 1.0) * vol
	return _pack_pcm16(out)

static func _make_ice_shatter(dur: float, vol: float) -> AudioStreamWAV:
	# ❄ 빙결 파쇄: 고배음 크리스탈 공명 + 날카로운 얼음 파열 크런치!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0
	var lp: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		p1 += TAU * 2093.0 / float(MIX_RATE)
		p2 += TAU * 3135.96 / float(MIX_RATE)
		p3 += TAU * 4434.92 / float(MIX_RATE)
		var n: float = randf_range(-1.0, 1.0)
		lp += (n - lp) * 0.35
		var hp: float = n - lp
		var shards: float = hp * (exp(-t * 22.0) * 0.95 + exp(-absf(t - 0.14) * 38.0) * 0.55)
		var crystal: float = (sin(p1) * 0.34 + sin(p2) * 0.28 + sin(p3) * 0.18) * exp(-t * 6.5)
		out[i] = tanh((shards + crystal) * 1.42) * clampf(t * 100.0, 0.0, 1.0) * vol
	return _pack_pcm16(out)

static func _make_lightning_strike(dur: float, vol: float) -> AudioStreamWAV:
	# ⚡ 낙뢰·연쇄 전격: 즉각적 방전 스냅 + 천둥 저역 울림!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var pt: float = 0.0
	var pz: float = 0.0
	var lp: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		pt += TAU * lerpf(98.0, 34.0, t) / float(MIX_RATE)
		pz += TAU * lerpf(2400.0, 460.0, pow(t, 0.35)) / float(MIX_RATE)
		var n: float = randf_range(-1.0, 1.0)
		lp += (n - lp) * 0.14
		var snap: float = n * exp(-t * 36.0) * 1.25
		var arc_buzz: float = (1.0 if sin(pz) >= 0.0 else -1.0) * 0.24 * exp(-t * 14.0)
		var thunder: float = (sin(pt) * 0.62 + lp * 1.10) * exp(-t * 3.4)
		out[i] = tanh((snap + arc_buzz + thunder) * 1.60) * vol
	return _pack_pcm16(out)

static func _make_holy_pillar(dur: float, vol: float) -> AudioStreamWAV:
	# ✦ 성광 심판·천벌 빛기둥: 대성당 종소리 화음 + 웅장한 하강 성광!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0
	var ps: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		p1 += TAU * 523.25 / float(MIX_RATE)
		p2 += TAU * 783.99 / float(MIX_RATE)
		p3 += TAU * 1046.50 / float(MIX_RATE)
		ps += TAU * lerpf(130.81, 65.41, t) / float(MIX_RATE)
		var bell: float = (sin(p1) * 0.38 + sin(p2) * 0.32 + sin(p3) * 0.24 + sin(p3 * 2.0) * 0.12) * exp(-t * 3.6)
		var sub: float = sin(ps) * 0.56 * exp(-t * 4.2)
		var flash_n: float = randf_range(-1.0, 1.0) * exp(-t * 32.0) * 0.55
		out[i] = tanh((bell + sub + flash_n) * 1.45) * clampf(t * 70.0, 0.0, 1.0) * vol
	return _pack_pcm16(out)

static func _make_dark_explode(dur: float, vol: float) -> AudioStreamWAV:
	# 💀 시체 폭발·심연 영혼 파열: 짧은 흡입 리버스 -> 공허한 저음 파열!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var p_in: float = 0.0
	var p_sub: float = 0.0
	var lp: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		p_in += TAU * lerpf(210.0, 620.0, minf(1.0, t / 0.22)) / float(MIX_RATE)
		p_sub += TAU * lerpf(135.0, 34.0, clampf((t - 0.18) / 0.82, 0.0, 1.0)) / float(MIX_RATE)
		lp += (randf_range(-1.0, 1.0) - lp) * 0.18
		var sig: float = 0.0
		if t < 0.20:
			var tin: float = t / 0.20
			sig = (sin(p_in) * 0.36 + lp * 0.45) * pow(tin, 1.8)
		else:
			var tb: float = (t - 0.20) / 0.80
			sig = (sin(p_sub) * 0.72 + sin(p_sub * 1.414) * 0.28 + lp * 0.92) * exp(-tb * 4.0)
		out[i] = tanh(sig * 1.65) * vol
	return _pack_pcm16(out)

static func _make_beast_morph(dur: float, vol: float) -> AudioStreamWAV:
	# 🐺 드루이드 자연 변신: 원초적 야수 포효 + 휘감기는 자연 바람 + 영험한 변신 화음!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var pg: float = 0.0
	var pc1: float = 0.0
	var pc2: float = 0.0
	var lp: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		pg += TAU * lerpf(145.0, 56.0, pow(t, 0.6)) / float(MIX_RATE)
		pc1 += TAU * lerpf(392.0, 587.33, t) / float(MIX_RATE)
		pc2 += TAU * lerpf(587.33, 880.0, t) / float(MIX_RATE)
		lp += (randf_range(-1.0, 1.0) - lp) * 0.16
		var growl: float = (sin(pg) * 0.52 + sin(pg * 2.0) * 0.24) * exp(-t * 4.2)
		var swirl: float = lp * sin(t * PI) * 0.72
		var nature: float = (sin(pc1) * 0.26 + sin(pc2) * 0.22) * exp(-t * 3.8)
		out[i] = tanh((growl + swirl + nature) * 1.48) * clampf(t * 40.0, 0.0, 1.0) * vol
	return _pack_pcm16(out)

static func _make_arrow_volley(dur: float, vol: float) -> AudioStreamWAV:
	# 🏹 카일 활시위 탄성 + 다중 광휘 화살 바람 가르기!
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var ps: float = 0.0
	var pw: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		ps += TAU * lerpf(260.0, 145.0, minf(1.0, t * 4.0)) / float(MIX_RATE)
		pw += TAU * lerpf(1850.0, 620.0, t) / float(MIX_RATE)
		var n: float = randf_range(-1.0, 1.0)
		lp1 += (n - lp1) * 0.34
		lp2 += (lp1 - lp2) * 0.16
		var twang: float = (sin(ps) * 0.48 + sin(ps * 2.0) * 0.20) * exp(-t * 16.0)
		var whistle: float = ((lp1 - lp2) * 1.65 + sin(pw) * 0.22) * exp(-t * 5.6)
		out[i] = tanh((twang + whistle) * 1.45) * clampf(t * 95.0, 0.0, 1.0) * vol
	return _pack_pcm16(out)

static func _make_boot_ember(dur: float, vol: float) -> AudioStreamWAV:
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
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var p_sub: float = 0.0
	var p_riser: float = 0.0
	var p_bell: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var rf: float = lerpf(240.0, 1320.0, pow(t, 1.45))
		p_riser += TAU * rf / float(MIX_RATE)
		var sub_f: float = lerpf(125.0, 34.0, clampf((t - 0.26) * 1.6, 0.0, 1.0))
		p_sub += TAU * sub_f / float(MIX_RATE)
		p_bell += TAU * 880.0 / float(MIX_RATE)
		var riser: float = (sin(p_riser) * 0.36 + sin(p_riser * 1.5) * 0.22) * clampf(t * 5.0, 0.0, 1.0) * clampf((0.40 - t) * 4.0, 0.0, 1.0)
		var boom: float = 0.0
		if t >= 0.26:
			var tb: float = (t - 0.26) / 0.74
			boom = (sin(p_sub) * 0.76 + sin(p_bell) * 0.30 * exp(-tb * 4.0) + sin(p_bell * 1.498) * 0.24 * exp(-tb * 4.6)) * exp(-tb * 3.4)
		out[i] = tanh((riser + boom) * 1.6) * vol
	return _pack_pcm16(out)

static func _make_boss_horn(dur: float, vol: float) -> AudioStreamWAV:
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var f: float = lerpf(66.0, 58.0, t)
		p1 += TAU * f / float(MIX_RATE)
		p2 += TAU * (f * 1.498) / float(MIX_RATE)
		p3 += TAU * (f * 2.004) / float(MIX_RATE)
		var brass: float = sin(p1) * 0.48 + sin(p1 * 2.0) * 0.34 + sin(p1 * 3.0) * 0.24 + sin(p1 * 4.0) * 0.16 + sin(p2) * 0.28 + sin(p3) * 0.18
		var env: float = clampf(t * 8.0, 0.0, 1.0) * exp(-t * 1.9)
		out[i] = tanh(brass * 1.75) * env * vol
	return _pack_pcm16(out)

static func _make_stage_clear_fanfare(dur: float, vol: float) -> AudioStreamWAV:
	# 클래식 아케이드 스테이지 클리어 4음 영웅 팡파르 (C5 -> E5 -> G5 -> C6 하모닉 브라스 + 하프)
	var count: int = int(dur * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var notes: Array[float] = [523.25, 659.25, 783.99, 1046.50]
	var starts: Array[float] = [0.0, 0.14, 0.28, 0.44]
	var phases: Array[float] = [0.0, 0.0, 0.0, 0.0]
	var bass_p: float = 0.0
	for i: int in range(count):
		var t_sec: float = float(i) / float(MIX_RATE)
		var mix_v: float = 0.0
		for ni: int in range(4):
			if t_sec >= starts[ni]:
				var lt: float = t_sec - starts[ni]
				phases[ni] = phases[ni] + TAU * notes[ni] / float(MIX_RATE)
				var ph: float = phases[ni]
				var decay: float = 2.4 if ni == 3 else 5.2
				var env_n: float = clampf(lt * 55.0, 0.0, 1.0) * exp(-lt * decay)
				var w_n: float = sin(ph) * 0.56 + sin(ph * 2.0) * 0.24 + sin(ph * 3.0) * 0.12
				mix_v += w_n * env_n * (0.42 if ni == 3 else 0.30)
		if t_sec >= 0.44:
			var lb: float = t_sec - 0.44
			bass_p += TAU * 261.63 / float(MIX_RATE)
			mix_v += (sin(bass_p) * 0.34 + sin(bass_p * 1.5) * 0.18) * clampf(lb * 24.0, 0.0, 1.0) * exp(-lb * 2.2)
		out[i] = tanh(mix_v * 1.35) * vol
	return _pack_pcm16(out)
