extends RefCounted
class_name HeroMasteryFx

# 《일곱 번째 불씨》 7영웅 전용 시그니처 픽셀아트 투사체·궁극기 VFX 렌더링 모듈

static func hero_id_to_sig_idx(hid: String) -> int:
	match hid:
		"paladin": return 0
		"berserker": return 1
		"cleric": return 2
		"elf": return 3
		"mage": return 4
		"druid": return 5
		"necromancer": return 6
		_: return 0

static func draw_signature_projectile(canvas: CanvasItem, sig_texs: Array[Texture2D], hid: String, pos: Vector2, vel: Vector2, radius: float, col: Color) -> bool:
	if sig_texs.size() < 7:
		return false
	var idx: int = hero_id_to_sig_idx(hid)
	var tex: Texture2D = sig_texs[idx]
	if tex == null:
		return false
	var ang: float = vel.angle() if vel.length() > 1.0 else 0.0
	var sz: float = maxf(46.0, radius * 4.4)
	canvas.draw_set_transform(pos, ang, Vector2.ONE)
	var tint: Color = Color(
		clampf(0.55 + col.r * 0.65, 0.0, 1.3),
		clampf(0.55 + col.g * 0.65, 0.0, 1.3),
		clampf(0.55 + col.b * 0.65, 0.0, 1.3),
		0.96
	)
	canvas.draw_texture_rect(tex, Rect2(-sz * 0.5, -sz * 0.5, sz, sz), false, tint)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	return true

static func draw_phase2_nova(canvas: CanvasItem, sig_texs: Array[Texture2D], pos: Vector2, radius: float, rot: float, alpha: float) -> bool:
	if sig_texs.size() < 8 or sig_texs[7] == null:
		return false
	var sz: float = maxf(120.0, radius * 2.4)
	canvas.draw_set_transform(pos, rot, Vector2(1.0, 0.68))
	canvas.draw_texture_rect(sig_texs[7], Rect2(-sz * 0.5, -sz * 0.5, sz, sz), false, Color(1.15, 0.95, 0.85, clampf(alpha, 0.0, 1.0)))
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	return true
