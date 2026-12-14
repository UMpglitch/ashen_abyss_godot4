class_name HadesArtForge
extends RefCounted

# ==============================================================================
# 《일곱 번째 불씨》 Handcrafted 16-bit Pixel-Art Procedural Texture Forge
# - Zero AI blur / Zero flat vector shapes — crisp pixel-art stone flagstones,
#   masonry cliff walls, carved stone archways, soft radial torchlight, ground
#   shadows, and persistent battle scorch decals that match the pixel sprites.
# ==============================================================================

static func _hash2(x: int, y: int, seed_v: int) -> float:
	var n: int = (x * 374761393 + y * 668265263 + seed_v * 1442695041) & 0x7fffffff
	n = (n ^ (n >> 13)) * 1274126177
	n = n ^ (n >> 16)
	return float(n & 0xffff) / 65535.0

static func create_stone_floor_texture(base_col: Color, alt_col: Color, mortar_col: Color, accent_col: Color, seed_v: int) -> ImageTexture:
	# 128x128 crisp pixel-art medieval flagstone texture (tiled at 2x = 256px world tiles)
	var sz: int = 128
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(mortar_col)

	# Irregular interlocking stone slabs (hand-laid medieval dungeon floor feel)
	var slabs: Array[Rect2i] = [
		Rect2i(1, 1, 40, 30), Rect2i(43, 1, 52, 30), Rect2i(97, 1, 30, 30),
		Rect2i(1, 33, 28, 30), Rect2i(31, 33, 46, 30), Rect2i(79, 33, 48, 30),
		Rect2i(1, 65, 50, 30), Rect2i(53, 65, 38, 30), Rect2i(93, 65, 34, 30),
		Rect2i(1, 97, 34, 30), Rect2i(37, 97, 54, 30), Rect2i(93, 97, 34, 30)
	]

	for s_i: int in range(slabs.size()):
		var r: Rect2i = slabs[s_i]
		var tone_mix: float = _hash2(s_i, seed_v, 7)
		var slab_col: Color = base_col.lerp(alt_col, tone_mix)
		var hi_col: Color = slab_col.lightened(0.14)
		var sh_col: Color = slab_col.darkened(0.22)
		var has_crack: bool = _hash2(s_i, seed_v, 19) > 0.58
		var crack_x: int = r.position.x + int(r.size.x * (0.25 + 0.5 * _hash2(s_i, 3, seed_v)))

		for py: int in range(r.position.y, r.position.y + r.size.y):
			for px: int in range(r.position.x, r.position.x + r.size.x):
				var lx: int = px - r.position.x
				var ly: int = py - r.position.y
				# Chipped corner pixels for weathered stone silhouette
				if (lx == 0 or lx == r.size.x - 1) and (ly == 0 or ly == r.size.y - 1):
					continue
				var c: Color = slab_col
				# Top/left subtle chisel bevel highlight
				if ly == 0 or lx == 0:
					c = hi_col
				elif ly == r.size.y - 1 or lx == r.size.x - 1:
					c = sh_col
				else:
					# Subtle pixel stone grain dithering
					var grain: float = _hash2(px, py, seed_v + 41)
					if grain > 0.86:
						c = slab_col.lightened(0.06)
					elif grain < 0.14:
						c = slab_col.darkened(0.08)

				# Organic stone crack
				if has_crack and ly > 3 and ly < r.size.y - 4:
					var wobble: int = int(sin(float(ly) * 0.45 + float(s_i)) * 2.0)
					if px == crack_x + wobble:
						c = mortar_col.lerp(sh_col, 0.35)

				# Sparse biome moss / ember dust near mortar edges
				if (ly <= 2 or ly >= r.size.y - 3) and _hash2(px, py, seed_v + 99) > 0.92:
					c = c.lerp(accent_col, 0.32)

				img.set_pixel(px, py, c)

	return ImageTexture.create_from_image(img)

static func create_glow_texture(size: int = 128) -> ImageTexture:
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var half: float = float(size) * 0.5
	for py: int in range(size):
		for px: int in range(size):
			var dx: float = (float(px) + 0.5 - half) / half
			var dy: float = (float(py) + 0.5 - half) / half
			var d: float = sqrt(dx * dx + dy * dy)
			var a: float = clampf(1.0 - d, 0.0, 1.0)
			a = a * a * (3.0 - 2.0 * a) # Smooth cubic falloff
			img.set_pixel(px, py, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)

static func create_shadow_texture(w: int = 64, h: int = 32) -> ImageTexture:
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var hw: float = float(w) * 0.5
	var hh: float = float(h) * 0.5
	for py: int in range(h):
		for px: int in range(w):
			var dx: float = (float(px) + 0.5 - hw) / hw
			var dy: float = (float(py) + 0.5 - hh) / hh
			var d: float = sqrt(dx * dx + dy * dy)
			var a: float = clampf(1.0 - d, 0.0, 1.0)
			a = pow(a, 1.6) * 0.62
			img.set_pixel(px, py, Color(0.02, 0.01, 0.04, a))
	return ImageTexture.create_from_image(img)

static func create_scorch_texture(size: int = 64) -> ImageTexture:
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var half: float = float(size) * 0.5
	for py: int in range(size):
		for px: int in range(size):
			var dx: float = (float(px) + 0.5 - half) / half
			var dy: float = (float(py) + 0.5 - half) / half
			var ang: float = atan2(dy, dx)
			var jagged: float = 0.80 + 0.20 * sin(ang * 7.0) * cos(ang * 3.0)
			var d: float = sqrt(dx * dx + dy * dy) / maxf(0.2, jagged)
			if d < 1.0:
				var n: float = _hash2(px, py, 313)
				var a: float = clampf((1.0 - d) * (0.45 + 0.35 * n), 0.0, 0.72)
				img.set_pixel(px, py, Color(0.04, 0.03, 0.04, a))
			else:
				img.set_pixel(px, py, Color(0.0, 0.0, 0.0, 0.0))
	return ImageTexture.create_from_image(img)

static func create_archway_texture(stone_col: Color, trim_col: Color) -> ImageTexture:
	# 64x48 pixel-art carved stone dungeon gate arch
	var w: int = 64
	var h: int = 48
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var dark: Color = stone_col.darkened(0.45)
	var hi: Color = stone_col.lightened(0.20)
	var void_c: Color = Color(0.03, 0.02, 0.04, 1.0)

	for py: int in range(h):
		for px: int in range(w):
			# Rounded top arch silhouette
			var dx: float = (float(px) - 31.5) / 30.0
			var dy: float = (float(py) - 20.0) / 20.0
			var in_outer: bool = (py >= 20) or (dx * dx + dy * dy <= 1.0)
			if not in_outer:
				continue
			var idx: float = (float(px) - 31.5) / 19.0
			var idy: float = (float(py) - 24.0) / 16.0
			var in_doorway: bool = (py >= 24 and absf(float(px) - 31.5) < 19.0) or (py < 24 and idx * idx + idy * idy < 1.0)
			if in_doorway:
				img.set_pixel(px, py, void_c)
				continue

			# Stone brick pattern
			var brick_row: int = int(py / 7)
			var off: int = 5 if (brick_row & 1) == 1 else 0
			var is_mortar: bool = (py % 7 == 0) or ((px + off) % 11 == 0)
			var c: Color = dark if is_mortar else stone_col
			if not is_mortar:
				if py % 7 == 1:
					c = hi
				elif _hash2(px, py, 77) < 0.18:
					c = stone_col.darkened(0.14)
			# Carved keystone trim at top center
			if py >= 2 and py <= 10 and px >= 27 and px <= 36:
				c = trim_col if (py > 3 and py < 9 and px > 28 and px < 35) else hi
			img.set_pixel(px, py, c)
	return ImageTexture.create_from_image(img)
