class_name HadesArtForge
extends RefCounted

# ==============================================================================
# 《일곱 번째 불씨》 Handcrafted 16-bit Pixel-Art Biome Texture Forge
# - 256x256 (512px world tile) organic weathered flagstones with low-contrast
#   seams & per-biome organic details (forest moss/soil, crypt ash, obsidian
#   ember veins, frost rime, volcanic fissures) — zero harsh brick grid!
# - Weathered Gothic Stone Archways, Deep Ground Shadows, Radial Torchlight
# ==============================================================================

static func _hash2(x: int, y: int, seed_v: int) -> float:
	var n: int = (x * 374761393 + y * 668265263 + seed_v * 1442695041) & 0x7fffffff
	n = (n ^ (n >> 13)) * 1274126177
	n = n ^ (n >> 16)
	return float(n & 0xffff) / 65535.0

static func _smooth_noise(fx: float, fy: float, seed_v: int) -> float:
	var ix: int = int(floor(fx))
	var iy: int = int(floor(fy))
	var tx: float = fx - float(ix)
	var ty: float = fy - float(iy)
	tx = tx * tx * (3.0 - 2.0 * tx)
	ty = ty * ty * (3.0 - 2.0 * ty)
	var a: float = _hash2(ix & 31, iy & 31, seed_v)
	var b: float = _hash2((ix + 1) & 31, iy & 31, seed_v)
	var c: float = _hash2(ix & 31, (iy + 1) & 31, seed_v)
	var d: float = _hash2((ix + 1) & 31, (iy + 1) & 31, seed_v)
	return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), ty)

static func create_stone_floor_texture(base_col: Color, alt_col: Color, mortar_col: Color, accent_col: Color, seed_v: int, biome_idx: int = -1) -> ImageTexture:
	# 256x256 seamless organic dungeon ground texture (tiled at 2x = 512px world scale)
	var sz: int = 256
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var soft_mortar: Color = base_col.lerp(mortar_col, 0.42)
	var hi_tint: Color = alt_col.lightened(0.08)

	# 1) Organic base ground variation (mossy forest earth / weathered stone / frost / lava basalt)
	for py: int in range(sz):
		for px: int in range(sz):
			var n1: float = _smooth_noise(float(px) / 32.0, float(py) / 32.0, seed_v)
			var n2: float = _smooth_noise(float(px) / 12.0, float(py) / 12.0, seed_v + 17)
			var fine: float = _hash2(px, py, seed_v + 53)
			var blend: float = clampf(n1 * 0.65 + n2 * 0.35, 0.0, 1.0)
			var c: Color = base_col.lerp(alt_col, blend)

			# Subtle pixel grain dithering
			if fine > 0.88:
				c = c.lightened(0.04)
			elif fine < 0.12:
				c = c.darkened(0.05)

			# Soft irregular flagstone seams (much softer than harsh black brick grids!)
			var row: int = int(py / 32)
			var off_x: int = ((row * 19) % 48)
			var sx: int = (px + off_x) % 64
			var sy: int = py % 32
			var wobble: int = int((n2 - 0.5) * 3.0)
			var on_seam: bool = (absi(sy + wobble) <= 1) or (absi(sx + wobble) <= 1)
			if on_seam:
				# Forest biome (0) blends mossy dirt into seams; Volcano (4) hints warm ember ash
				if biome_idx == 0 and n1 > 0.48:
					c = c.lerp(Color(0.14, 0.24, 0.13), 0.55)
				elif biome_idx == 4 and n1 > 0.66:
					c = c.lerp(Color(0.72, 0.22, 0.08), 0.45)
				else:
					c = c.lerp(soft_mortar, 0.58)
			elif sy == 2 or sx == 2:
				c = c.lerp(hi_tint, 0.18)

			# Biome organic ground patches (breaks mechanical repetition completely!)
			if biome_idx == 0 and n1 > 0.68 and n2 > 0.45:
				# Whispering Forest: lush dark-forest moss & soil patches
				c = c.lerp(Color(0.11, 0.20, 0.12), (n1 - 0.68) * 1.9)
				if fine > 0.94:
					c = c.lerp(accent_col, 0.38)
			elif biome_idx == 1 and n1 > 0.72:
				# Ashen Graveyard: pale bone-ash dust drifts
				c = c.lerp(Color(0.20, 0.18, 0.25), 0.35)
			elif biome_idx == 3 and n1 > 0.62:
				# Snow Temple: frosted snow drifts over temple stone
				c = c.lerp(Color(0.24, 0.31, 0.38), (n1 - 0.62) * 1.4)
			elif biome_idx == 4 and n1 > 0.78 and n2 > 0.58:
				# Dragon's Heart: subtle glowing magma crust veins
				c = c.lerp(Color(0.68, 0.18, 0.08), 0.32)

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
			a = a * a * (3.0 - 2.0 * a)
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
			a = pow(a, 1.35) * 0.78
			img.set_pixel(px, py, Color(0.01, 0.01, 0.02, a))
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
				var a: float = clampf((1.0 - d) * (0.42 + 0.34 * n), 0.0, 0.68)
				img.set_pixel(px, py, Color(0.03, 0.02, 0.03, a))
			else:
				img.set_pixel(px, py, Color(0.0, 0.0, 0.0, 0.0))
	return ImageTexture.create_from_image(img)

static func create_archway_texture(stone_col: Color, trim_col: Color) -> ImageTexture:
	# 72x56 dark gothic carved stone portal archway (low-saturation weathered masonry)
	var w: int = 72
	var h: int = 56
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var base: Color = stone_col.darkened(0.32)
	var dark: Color = base.darkened(0.55)
	var hi: Color = base.lightened(0.18)
	var void_c: Color = Color(0.02, 0.02, 0.04, 1.0)

	for py: int in range(h):
		for px: int in range(w):
			# Gothic pointed arch outer profile
			var dx: float = absf(float(px) - 35.5) / 33.0
			var dy: float = maxf(0.0, 24.0 - float(py)) / 22.0
			var in_outer: bool = (py >= 24) or (dx * 0.92 + dy * dy * 0.78 <= 1.02)
			if not in_outer:
				continue
			# Gothic pointed inner portal opening
			var idx: float = absf(float(px) - 35.5) / 20.0
			var idy: float = maxf(0.0, 28.0 - float(py)) / 18.0
			var in_doorway: bool = (py >= 28 and absf(float(px) - 35.5) < 20.0) or (py < 28 and idx * 0.95 + idy * idy * 0.85 < 0.98)
			if in_doorway:
				img.set_pixel(px, py, void_c)
				continue

			var row: int = int(py / 8)
			var off: int = 6 if (row & 1) == 1 else 0
			var is_mortar: bool = (py % 8 == 0) or ((px + off) % 13 == 0)
			var grain: float = _hash2(px, py, 91)
			var c: Color = dark if is_mortar else base
			if not is_mortar:
				if py % 8 == 1:
					c = hi
				elif grain < 0.22:
					c = base.darkened(0.14)
				elif grain > 0.86:
					c = base.lightened(0.08)
			# Subtle carved rune inlay along inner arch rim
			var near_rim: bool = (py >= 26 and absf(absf(float(px) - 35.5) - 21.0) < 1.5)
			if near_rim and (py % 6 == 2):
				c = base.lerp(trim_col, 0.55)
			# Outer dark pixel outline for crisp silhouette
			if px == 2 or px == w - 3 or py == 2:
				c = dark
			img.set_pixel(px, py, c)
	return ImageTexture.create_from_image(img)

static func create_sun_shield_texture() -> ImageTexture:
	# 32x32 crisp pixel-art Paladin Sun Shield (steel body, gold trim, radiant solar boss)
	var sz: int = 32
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var outline: Color = Color(0.09, 0.08, 0.13, 1.0)
	var gold_hi: Color = Color(1.0, 0.90, 0.44, 1.0)
	var gold_mid: Color = Color(0.86, 0.64, 0.22, 1.0)
	var gold_sh: Color = Color(0.56, 0.38, 0.12, 1.0)
	var steel_hi: Color = Color(0.76, 0.80, 0.88, 1.0)
	var steel_mid: Color = Color(0.46, 0.50, 0.60, 1.0)
	var steel_sh: Color = Color(0.24, 0.27, 0.36, 1.0)
	var sun_core: Color = Color(1.0, 0.96, 0.72, 1.0)

	var cx: float = 15.5
	var cy: float = 15.5
	for py: int in range(sz):
		for px: int in range(sz):
			var dx: float = float(px) - cx
			var dy: float = float(py) - cy
			var dist: float = sqrt(dx * dx + dy * dy)
			if dist > 14.2:
				continue
			if dist > 13.0:
				img.set_pixel(px, py, outline)
			elif dist > 10.6:
				# Ornate gold rim with bevel lighting
				var rim_c: Color = gold_hi if (dx + dy < -2.0) else (gold_sh if (dx + dy > 5.0) else gold_mid)
				img.set_pixel(px, py, rim_c)
			elif dist > 9.6:
				img.set_pixel(px, py, outline)
			else:
				# Brushed steel face + 8-point golden sun emblem
				var ang: float = atan2(dy, dx)
				var ray: float = absf(cos(ang * 4.0))
				var is_ray: bool = dist < (4.2 + ray * 4.8)
				if dist < 3.4:
					img.set_pixel(px, py, sun_core if (dx + dy < 0.5) else gold_hi)
				elif is_ray:
					img.set_pixel(px, py, gold_hi if dist < 6.2 else gold_mid)
				else:
					var st_c: Color = steel_hi if (dx + dy < -2.5) else (steel_sh if (dx + dy > 3.5) else steel_mid)
					img.set_pixel(px, py, st_c)
	return ImageTexture.create_from_image(img)
