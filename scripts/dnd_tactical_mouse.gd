extends RefCounted
class_name DndTacticalMouse

# ==============================================================================
# 《일곱 번째 불씨》 현대 대작식 마우스 전술 시스템 (Dragon's Crown × Hades II 감성)
# - 키보드(방향키+Z/X/C/A/S/D)가 핵심 조작, 마우스는 '전술 심화'로 완벽 공존!
#   1) 마우스 휠: 링 메뉴 아이템/마법 실시간 고속 전환
#   2) 마우스 좌클릭: 숨겨진 배경 보물 반짝임 발굴(드래곤즈 크라운 오마주!) + 링 항목 즉시 사용/정밀 조준
#   3) 마우스 우클릭: 적/보스 전술 타겟 마킹 (동료 도란/소환수 집중 공격 + 마킹 대상 치명타 +15%!)
#   4) 마우스 호버: 적/보스 실시간 약점·기력 전술 스캔 배지 표시
# ==============================================================================

var hidden_caches: Array[Dictionary] = []
var marked_enemy_idx: int = -1
var mark_timer: float = 0.0
var ping_fx: Array[Dictionary] = [] # {"pos": Vector2, "life": float, "max_life": float, "col": Color}
var last_mouse_active_t: float = 0.0

func generate_room_caches(room_w: float, room_h: float, seed_val: int) -> void:
	hidden_caches.clear()
	marked_enemy_idx = -1
	mark_timer = 0.0
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_val * 971 + 31337
	var spots: Array[Vector2] = [
		Vector2(rng.randf_range(290.0, 560.0), rng.randf_range(210.0, 290.0)),
		Vector2(rng.randf_range(760.0, room_w - 280.0), rng.randf_range(room_h - 260.0, room_h - 190.0))
	]
	var kinds: Array[String] = ["gold_pouch", "oil_stash", "dagger_bundle", "holy_vial"]
	for i: int in range(spots.size()):
		hidden_caches.append({
			"pos": spots[i],
			"kind": kinds[rng.randi() % kinds.size()],
			"found": false,
			"phase": rng.randf_range(0.0, TAU)
		})

func notify_mouse_moved(now_t: float) -> void:
	last_mouse_active_t = now_t

func is_mouse_aim_fresh(now_t: float) -> bool:
	return (now_t - last_mouse_active_t) < 2.2

func try_uncover_cache(world_mpos: Vector2) -> Dictionary:
	for c: Dictionary in hidden_caches:
		if bool(c["found"]):
			continue
		var cp: Vector2 = c["pos"] as Vector2
		if cp.distance_to(world_mpos) <= 44.0:
			c["found"] = true
			ping_fx.append({"pos": cp, "life": 0.55, "max_life": 0.55, "col": Color(1.0, 0.88, 0.36)})
			return c
	return {}

func try_mark_enemy(world_mpos: Vector2, enemies: Array[Dictionary]) -> int:
	var best_i: int = -1
	var best_d: float = 68.0
	for i: int in range(enemies.size()):
		var en: Dictionary = enemies[i]
		var ep: Vector2 = en["pos"] as Vector2
		var d: float = ep.distance_to(world_mpos)
		if d < best_d:
			best_d = d
			best_i = i
	if best_i >= 0:
		marked_enemy_idx = best_i
		mark_timer = 10.0
		ping_fx.append({"pos": enemies[best_i]["pos"] as Vector2, "life": 0.50, "max_life": 0.50, "col": Color(1.0, 0.36, 0.24)})
	return best_i

func update(dt: float, enemies_count: int) -> void:
	if mark_timer > 0.0:
		mark_timer = maxf(0.0, mark_timer - dt)
		if mark_timer <= 0.0 or marked_enemy_idx >= enemies_count:
			marked_enemy_idx = -1
	elif marked_enemy_idx >= enemies_count:
		marked_enemy_idx = -1
	for pi: int in range(ping_fx.size() - 1, -1, -1):
		ping_fx[pi]["life"] = float(ping_fx[pi]["life"]) - dt
		if float(ping_fx[pi]["life"]) <= 0.0:
			ping_fx.remove_at(pi)

func draw_world_overlays(canvas: CanvasItem, world_mpos: Vector2, enemies: Array[Dictionary], font: Font, clock: float, is_en: bool) -> void:
	# 1) 드래곤즈 크라운식 숨겨진 배경 보물 반짝임 (마우스 좌클릭 발굴!)
	for c: Dictionary in hidden_caches:
		if bool(c["found"]):
			continue
		var cp: Vector2 = c["pos"] as Vector2
		var ph: float = float(c["phase"])
		var tw: float = 0.45 + 0.55 * pow(0.5 + 0.5 * sin(clock * 3.8 + ph), 3.0)
		var hover_c: bool = cp.distance_to(world_mpos) <= 44.0
		var sz: float = (13.0 if hover_c else 8.5) * (0.75 + 0.35 * tw)
		var col_s: Color = Color(1.0, 0.94, 0.52, (0.96 if hover_c else 0.72) * tw)
		canvas.draw_line(cp + Vector2(-sz, 0.0), cp + Vector2(sz, 0.0), col_s, 1.8 if hover_c else 1.2)
		canvas.draw_line(cp + Vector2(0.0, -sz), cp + Vector2(0.0, sz), col_s, 1.8 if hover_c else 1.2)
		canvas.draw_circle(cp, 2.4, Color(1.0, 1.0, 0.88, tw))
		if hover_c:
			var h_lbl: String = "✦ Click: Hidden Cache!" if is_en else "✦ 클릭: 숨겨진 보물 발굴!"
			canvas.draw_string_outline(font, cp + Vector2(-78.0, -18.0), h_lbl, HORIZONTAL_ALIGNMENT_CENTER, 156.0, 11, 2, Color(0.02, 0.01, 0.02, 0.95))
			canvas.draw_string(font, cp + Vector2(-78.0, -18.0), h_lbl, HORIZONTAL_ALIGNMENT_CENTER, 156.0, 11, Color(1.0, 0.92, 0.48))

	# 2) 전술 타겟 마킹 (마우스 우클릭 대상: 도란 집중 + 치명타 +15%!)
	if marked_enemy_idx >= 0 and marked_enemy_idx < enemies.size():
		var en_m: Dictionary = enemies[marked_enemy_idx]
		var mp: Vector2 = (en_m["pos"] as Vector2) + Vector2(0.0, -float(en_m.get("z", 0.0)))
		var mr: float = maxf(24.0, float(en_m.get("r", 20.0)) + 8.0)
		var rot_m: float = clock * 2.2
		for ci: int in range(4):
			var a: float = rot_m + float(ci) * (PI * 0.5)
			var p_in: Vector2 = mp + Vector2(cos(a), sin(a)) * (mr - 5.0)
			var p_out: Vector2 = mp + Vector2(cos(a), sin(a)) * (mr + 5.0)
			canvas.draw_line(p_in, p_out, Color(1.0, 0.36, 0.24, 0.94), 2.2)
		var mk_lbl: String = "TARGET +15% CRIT" if is_en else "집중 타겟 · 치명타+15%"
		canvas.draw_string_outline(font, mp + Vector2(-70.0, -mr - 18.0), mk_lbl, HORIZONTAL_ALIGNMENT_CENTER, 140.0, 10, 2, Color(0.02, 0.01, 0.02, 0.94))
		canvas.draw_string(font, mp + Vector2(-70.0, -mr - 18.0), mk_lbl, HORIZONTAL_ALIGNMENT_CENTER, 140.0, 10, Color(1.0, 0.52, 0.36))

	# 3) 마우스 호버 적 전술 스캔 (약점·HP·기력 1줄 미니 툴팁)
	for i: int in range(enemies.size()):
		var en_h: Dictionary = enemies[i]
		var ep_h: Vector2 = en_h["pos"] as Vector2
		if ep_h.distance_to(world_mpos) <= maxf(30.0, float(en_h.get("r", 22.0)) + 12.0):
			var hp_v: int = maxi(1, int(roundf(float(en_h.get("hp", 1.0)))))
			var mhp_v: int = maxi(1, int(roundf(float(en_h.get("max_hp", 1.0)))))
			var scan_s: String = "%s  ·  HP %d/%d  ·  [RMB: Mark]" % [str(en_h.get("name", "Enemy")), hp_v, mhp_v] if is_en else "%s  ·  HP %d/%d  ·  [우클릭: 집중 마킹]" % [str(en_h.get("name", "적")), hp_v, mhp_v]
			var sr: Rect2 = Rect2(world_mpos.x - 110.0, world_mpos.y - 42.0, 220.0, 22.0)
			canvas.draw_rect(sr, Color(0.035, 0.030, 0.055, 0.88))
			canvas.draw_rect(sr, Color(0.86, 0.68, 0.34, 0.72), false, 1.1)
			canvas.draw_string(font, sr.position + Vector2(4.0, 15.0), scan_s, HORIZONTAL_ALIGNMENT_CENTER, sr.size.x - 8.0, 10, Color(0.98, 0.94, 0.82))
			break

	# 4) 룬 핑 파동 이펙트
	for pf: Dictionary in ping_fx:
		var t_p: float = 1.0 - clampf(float(pf["life"]) / maxf(0.01, float(pf["max_life"])), 0.0, 1.0)
		var pp: Vector2 = pf["pos"] as Vector2
		var pc: Color = pf["col"] as Color
		canvas.draw_arc(pp, lerpf(8.0, 38.0, t_p), 0.0, TAU, 24, Color(pc.r, pc.g, pc.b, (1.0 - t_p) * 0.92), 2.2)
