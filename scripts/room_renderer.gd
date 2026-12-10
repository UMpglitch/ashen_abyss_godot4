extends RefCounted
class_name RoomRenderer

# 《일곱 번째 불씨》 방 타입별 건축 환경 변주 & 픽셀아트 VFX 렌더링 모듈 (world_controller.gd에서 분리)

static func draw_room_architecture(canvas: CanvasItem, room: Dictionary, stage_idx: int, room_w: float, room_h: float, anim_clock: float) -> void:
	var lay: String = str(room.get("layout", "plaza"))
	var stage_accents: Array[Color] = [
		Color(0.32, 0.82, 0.36), # ST1 숲
		Color(0.62, 0.42, 0.96), # ST2 묘지
		Color(1.0, 0.44, 0.16),  # ST3 흑요석 성채
		Color(0.38, 0.88, 1.0),  # ST4 설산 신전
		Color(1.0, 0.28, 0.14)   # ST5 화산 적룡 둥지
	]
	var acc: Color = stage_accents[clampi(stage_idx, 0, 4)]

	# 2.5D 사이드뷰 벨트스크롤 원화 존중: 상하 검정 덮개 완전 제거 -> 은은한 대기 불티 입자만 연출!
	for ci: int in range(6):
		var cx: float = 160.0 + float(ci) * 240.0 + sin(anim_clock * 1.1 + float(ci)) * 22.0
		var cy_em: float = 340.0 + sin(anim_clock * 1.6 + float(ci) * 1.7) * 48.0
		var em_a: float = 0.24 + 0.16 * sin(anim_clock * 2.6 + float(ci))
		canvas.draw_rect(Rect2(cx - 1.5, cy_em - 1.5, 3.0, 3.0), Color(acc.r, acc.g, acc.b, em_a))

static func draw_pixel_slash_vfx(canvas: CanvasItem, frames: Array[Texture2D], pos: Vector2, radius: float, ang: float, progress: float, col: Color, alpha: float) -> bool:
	if frames.is_empty():
		return false
	var p_cl: float = clampf(progress, 0.0, 0.999)
	var fidx: int = clampi(int(floor(p_cl * float(frames.size()))), 0, frames.size() - 1)
	var tex: Texture2D = frames[fidx]
	if tex == null:
		return false
	# 2레이어 하데스 II / 데드셀식 선명한 타격 참격 (외곽 색채 검기 + 내부 백열 강철 날!)
	var sz: float = maxf(76.0, radius * 2.28)
	var snap_sc: float = 0.92 + 0.16 * sin(p_cl * PI)
	canvas.draw_set_transform(pos, ang, Vector2(snap_sc, snap_sc * 0.90))
	var tint_outer: Color = Color(
		clampf(0.32 + col.r * 0.95, 0.0, 1.40),
		clampf(0.32 + col.g * 0.95, 0.0, 1.40),
		clampf(0.32 + col.b * 0.95, 0.0, 1.40),
		clampf(alpha * 1.12, 0.0, 1.0)
	)
	canvas.draw_texture_rect(tex, Rect2(-sz * 0.5, -sz * 0.5, sz, sz), false, tint_outer)
	# 초반 65% 동안 백열 강철 심부 하이라이트 레이어 (절삭감·타격 임팩트 극대화!)
	if p_cl < 0.65:
		var core_a: float = (1.0 - p_cl / 0.65) * alpha * 0.72
		var sz_c: float = sz * 0.84
		canvas.draw_texture_rect(tex, Rect2(-sz_c * 0.5, -sz_c * 0.5, sz_c, sz_c), false, Color(1.45, 1.40, 1.24, core_a))
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	return true

static func draw_pixel_burst_vfx(canvas: CanvasItem, frames: Array[Texture2D], pos: Vector2, size: float, rot: float, kind_idx: int, col: Color, alpha: float) -> bool:
	if frames.is_empty():
		return false
	var idx: int = clampi(kind_idx, 0, frames.size() - 1)
	var tex: Texture2D = frames[idx]
	if tex == null:
		return false
	canvas.draw_set_transform(pos, rot, Vector2.ONE)
	var tint: Color = Color(
		clampf(0.42 + col.r * 0.88, 0.0, 1.40),
		clampf(0.42 + col.g * 0.88, 0.0, 1.40),
		clampf(0.42 + col.b * 0.88, 0.0, 1.40),
		clampf(alpha, 0.0, 1.0)
	)
	canvas.draw_texture_rect(tex, Rect2(-size * 0.5, -size * 0.5, size, size), false, tint)
	# 중심 백열 충격 코어 레이어 (크로스 플레어 타격감)
	var core_sz: float = size * 0.56
	canvas.draw_texture_rect(tex, Rect2(-core_sz * 0.5, -core_sz * 0.5, core_sz, core_sz), false, Color(1.50, 1.44, 1.28, clampf(alpha * 0.68, 0.0, 1.0)))
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	return true
