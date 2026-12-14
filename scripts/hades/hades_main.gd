extends Node2D

# ==============================================================================
# 《일곱 번째 불씨》 Hades-Style Modular Main Orchestrator
# - Replaces the 887KB monolithic world_controller with 7 focused modules:
#   HadesData · HadesRunState · HadesArena · HadesPlayer · HadesCombat · HadesHud
# - Solo Protagonist Focus: Paladin Leon (Greatsword 3-Hit + Boomerang Shield + Cast)
# - Tactile Camera Lead, Directional Hit Punch, Hitstop, Custom Reticle & Full Audio
# ==============================================================================

@onready var cam: Camera2D = $Camera2D
@onready var ui_layer: CanvasLayer = $UI

var run_state: HadesRunState = HadesRunState.new()
var arena: HadesArena = HadesArena.new()
var player: HadesPlayer = HadesPlayer.new()
var combat: HadesCombat = HadesCombat.new()
var hud: HadesHud = null

var ui_font: Font = null
var title_font: Font = null
var post_mat: ShaderMaterial = null
var sfx_streams: Dictionary = {}
var sfx_pool: Array[AudioStreamPlayer] = []
var sfx_cursor: int = 0

var anim_clock: float = 0.0
var hitstop_t: float = 0.0
var shake_power: float = 0.0
var cam_punch: Vector2 = Vector2.ZERO
var transition_alpha: float = 0.0
var pending_boss_next_region: bool = false

func _ready() -> void:
	randomize()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var typo: Dictionary = VisualPipeline.create_typography()
	ui_font = typo["ui_font"] as Font
	title_font = typo["title_font"] as Font
	var pp: Dictionary = VisualPipeline.setup_post_processing(self)
	post_mat = pp["post_mat"] as ShaderMaterial

	_setup_audio()
	run_state.load_meta()
	run_state.selected_hero_id = "paladin"
	player.configure_hero("paladin", run_state.get_max_dash_charges())

	hud = HadesHud.new()
	hud.setup(ui_font, title_font, run_state, player, arena, combat)
	ui_layer.add_child(hud)
	_connect_hud_signals()

	_enter_hub(false)
	hud.open_overlay("title")
	if BGMManager != null:
		BGMManager.play_track("title")

func _setup_audio() -> void:
	sfx_streams = SfxBank.build_streams()
	for _i: int in range(12):
		var ap: AudioStreamPlayer = AudioStreamPlayer.new()
		ap.volume_db = -5.0
		add_child(ap)
		sfx_pool.append(ap)

func _play_sfx(key: String) -> void:
	if not sfx_streams.has(key):
		return
	var ap: AudioStreamPlayer = sfx_pool[sfx_cursor]
	sfx_cursor = (sfx_cursor + 1) % sfx_pool.size()
	ap.stream = sfx_streams[key] as AudioStream
	ap.pitch_scale = randf_range(0.95, 1.06)
	ap.play()

func _connect_hud_signals() -> void:
	hud.start_game_pressed.connect(_on_start_game)
	hud.quit_game_pressed.connect(_on_quit_game)
	hud.boon_selected.connect(_on_boon_selected)
	hud.pom_selected.connect(_on_pom_selected)
	hud.shop_item_bought.connect(_on_shop_item_bought)
	hud.mirror_upgrade_bought.connect(_on_mirror_upgrade_bought)
	hud.overlay_closed.connect(_on_overlay_closed)
	hud.return_to_hub_pressed.connect(_on_return_to_hub)
	hud.resume_pressed.connect(_on_resume)

func _on_start_game() -> void:
	_play_sfx("ui_click")
	_enter_hub(true)
	hud.open_overlay("none")
	hud.show_toast("잿빛 안식처 — 북쪽 문에서 심연 원정을 시작하세요", 2.8)

func _on_quit_game() -> void:
	run_state.save_meta()
	get_tree().quit()

func _on_resume() -> void:
	_play_sfx("ui_click")
	hud.open_overlay("none")

func _on_overlay_closed() -> void:
	_play_sfx("ui_click")
	hud.open_overlay("none")

func _on_return_to_hub() -> void:
	_play_sfx("portal")
	if run_state.run_active:
		run_state.end_run(false)
	_enter_hub(true)
	hud.open_overlay("none")

func _enter_hub(play_bgm: bool) -> void:
	arena.setup_hub()
	combat.setup_hub_dummy()
	run_state.selected_hero_id = "paladin"
	player.configure_hero("paladin", run_state.get_max_dash_charges())
	run_state.max_hp = float(player.hero["hp"]) + float(run_state.get_mirror_level("vitality") * 15)
	run_state.hp = run_state.max_hp
	run_state.death_defiances_max = run_state.get_mirror_level("death_defiance")
	run_state.death_defiances_left = run_state.death_defiances_max
	run_state.wrath = 0.0
	player.reset_for_chamber(Vector2(0.0, 140.0), run_state.get_max_dash_charges())
	cam.position = player.pos
	transition_alpha = 0.75
	if play_bgm and BGMManager != null:
		BGMManager.play_track("tavern")

func _start_run_from_hub() -> void:
	_play_sfx("portal")
	run_state.start_new_run()
	pending_boss_next_region = false
	var first_patrons: Array[String] = ["ignis", "astra", "glacia", "umbra", "solaris"]
	var pat_id: String = first_patrons[randi() % first_patrons.size()]
	_enter_chamber("combat", "boon", pat_id)

func _enter_chamber(kind: String, reward_type: String, reward_patron: String) -> void:
	var reg: Dictionary = run_state.get_current_region()
	var next_is_boss: bool = false
	var next_is_shop: bool = false
	var ch_count: int = int(reg["chambers"])
	if kind != "boss":
		next_is_boss = (run_state.chamber_in_region + 1 == ch_count)
		next_is_shop = (run_state.chamber_in_region + 1 == ch_count - 1) and ch_count >= 4

	arena.setup_chamber(reg, kind, reward_type, reward_patron, next_is_boss, next_is_shop, run_state)
	player.reset_for_chamber(Vector2(0.0, 290.0), run_state.get_max_dash_charges())
	combat.start_chamber_encounter(reg, kind, run_state.region_idx, run_state.total_chamber, arena, player.pos)
	cam.position = player.pos
	transition_alpha = 0.85

	if BGMManager != null:
		if kind == "boss":
			BGMManager.play_track("boss")
		elif kind == "shop":
			BGMManager.play_track("shop")
		else:
			BGMManager.play_track(str(reg["bgm"]))

	if kind == "boss":
		hud.show_toast(str(reg["boss_name"]) + " — " + str(reg["boss_title"]), 3.0)
	elif kind == "shop":
		hud.show_toast("뱃사공의 안식처 — 보스전 전 정비를 마치세요", 2.4)
	else:
		hud.show_toast("%d-%d  %s" % [run_state.region_idx + 1, run_state.chamber_in_region, str(reg["name"])], 1.8)

func _on_boon_selected(card: Dictionary) -> void:
	_play_sfx("level_up")
	run_state.apply_boon_card(card)
	hud.open_overlay("none")
	hud.show_toast("[%s] 은혜를 받았습니다" % str(card["name"]), 2.2)
	if not arena.is_hub and arena.chamber_kind != "shop":
		arena.unlock_doors()
		if pending_boss_next_region:
			pending_boss_next_region = false
			_advance_after_boss()

func _on_pom_selected(boon_id: String) -> void:
	_play_sfx("level_up")
	run_state.upgrade_boon_level(boon_id)
	hud.open_overlay("none")
	hud.show_toast("은혜의 위력이 강화되었습니다", 2.0)
	if not arena.is_hub and arena.chamber_kind != "shop":
		arena.unlock_doors()

func _on_shop_item_bought(item_id: String) -> void:
	if item_id == "heal" and run_state.gold >= 45:
		run_state.gold -= 45
		run_state.heal(roundf(run_state.max_hp * 0.45))
		_play_sfx("potion")
		hud.show_toast("성배로 체력을 회복했습니다", 1.8)
	elif item_id == "heart" and run_state.gold >= 75:
		run_state.gold -= 75
		run_state.gain_max_hp(25.0)
		_play_sfx("level_up")
		hud.show_toast("최대 체력 +25", 1.8)
	elif item_id == "boon" and run_state.gold >= 95:
		run_state.gold -= 95
		_play_sfx("coin_buy")
		var pats: Array[String] = ["ignis", "astra", "glacia", "umbra", "solaris"]
		var pid: String = pats[randi() % pats.size()]
		hud.open_overlay("boon", {"patron_id": pid, "choices": run_state.roll_boon_choices(pid, 3)})
	elif item_id == "pom" and run_state.gold >= 65 and not run_state.boons.is_empty():
		run_state.gold -= 65
		_play_sfx("coin_buy")
		hud.open_overlay("pom", {"choices": run_state.get_pom_upgrade_choices(3)})
	elif item_id == "revive" and run_state.gold >= 160 and run_state.death_defiances_left < run_state.death_defiances_max:
		run_state.gold -= 160
		run_state.death_defiances_left += 1
		_play_sfx("level_up")
		hud.show_toast("죽음 저항 1회가 회복되었습니다", 2.0)
	else:
		_play_sfx("shop_deny")

func _on_mirror_upgrade_bought(upg_id: String) -> void:
	if run_state.buy_mirror_upgrade(upg_id):
		_play_sfx("forge_done")
		player.max_dash_charges = run_state.get_max_dash_charges()
		player.dash_charges = player.max_dash_charges
		run_state.max_hp = float(player.hero["hp"]) + float(run_state.get_mirror_level("vitality") * 15)
		run_state.hp = run_state.max_hp
		run_state.death_defiances_max = run_state.get_mirror_level("death_defiance")
		run_state.death_defiances_left = run_state.death_defiances_max
		hud.show_toast("불씨의 거울이 영구 각인되었습니다", 1.8)
	else:
		_play_sfx("shop_deny")

func _advance_after_boss() -> void:
	var cleared_all: bool = run_state.advance_chamber()
	if cleared_all:
		run_state.end_run(true)
		_play_sfx("stage_clear")
		if BGMManager != null:
			BGMManager.play_track("title")
		hud.open_overlay("ending", {"beat": 0})
	else:
		var pats: Array[String] = ["ignis", "astra", "glacia", "umbra", "solaris"]
		_enter_chamber("combat", "boon", pats[randi() % pats.size()])

# ==============================================================================
# INPUT HANDLING
# ==============================================================================

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if not ke.pressed or ke.echo:
			return
		if hud.is_blocking_gameplay():
			hud.handle_overlay_key(ke.keycode)
			return
		if ke.keycode == KEY_ESCAPE:
			hud.open_overlay("pause")
			return
		if ke.keycode == KEY_SPACE or ke.keycode == KEY_SHIFT:
			player.queue_dash()
		elif ke.keycode == KEY_Q:
			player.queue_cast()
		elif ke.keycode == KEY_F:
			var w_ev: Dictionary = player.try_wrath(run_state)
			if bool(w_ev.get("fired", false)):
				combat.handle_player_wrath(w_ev, player, run_state)
		elif ke.keycode == KEY_E:
			_try_interact()

	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if hud.is_blocking_gameplay():
			return
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			player.queue_attack()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				if player.start_shield_hold():
					_play_sfx("guard_up")
			else:
				var rel: Dictionary = player.release_shield_hold(run_state, get_global_mouse_position())
				var rkind: String = str(rel.get("kind", "none"))
				if rkind == "throw":
					var s_ev: Dictionary = rel["ev"] as Dictionary
					combat.handle_player_special(s_ev, player, run_state)
					cam_punch += (s_ev["dir"] as Vector2) * 8.0
				elif rkind == "bull_rush":
					_play_sfx("brutal")
					cam_punch += (rel["dir"] as Vector2) * 12.0

func _get_move_input() -> Vector2:
	var v: Vector2 = Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		v.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		v.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		v.x += 1.0
	return v

func _try_interact() -> void:
	# 1) Hub Stations
	if arena.is_hub:
		for st: Dictionary in arena.hub_stations:
			if player.pos.distance_to(st["pos"] as Vector2) <= float(st["r"]) + 42.0:
				var sid: String = str(st["id"])
				if sid == "start_run":
					_start_run_from_hub()
					return
				elif sid == "mirror":
					_play_sfx("shop_open")
					hud.open_overlay("mirror")
					return
				elif sid == "heroes":
					_play_sfx("paper_open")
					hud.open_overlay("armory")
					return

	# 2) Ferryman Shop NPC
	if bool(arena.ferryman_npc.get("active", false)):
		if player.pos.distance_to(arena.ferryman_npc["pos"] as Vector2) <= 115.0:
			_play_sfx("shop_open")
			hud.open_overlay("shop")
			return

	# 3) Center Room Reward Pedestal
	if bool(arena.reward_pedestal.get("active", false)):
		if player.pos.distance_to(arena.reward_pedestal["pos"] as Vector2) <= 105.0:
			var rtype: String = str(arena.reward_pedestal["type"])
			var pid: String = str(arena.reward_pedestal["patron_id"])
			if rtype == "boon":
				_play_sfx("fairy")
				hud.open_overlay("boon", {"patron_id": pid, "choices": run_state.roll_boon_choices(pid, 3)})
			elif rtype == "boss_clear":
				_play_sfx("level_up")
				run_state.heal(roundf(run_state.max_hp * 0.45))
				pending_boss_next_region = true
				hud.open_overlay("boon", {"patron_id": pid, "choices": run_state.roll_boon_choices(pid, 3)})
			elif rtype == "heart":
				_play_sfx("level_up")
				run_state.gain_max_hp(25.0)
				arena.unlock_doors()
				hud.show_toast("불씨의 심장 흡수 — 최대 체력 +25", 2.0)
			elif rtype == "pom":
				var choices: Array[Dictionary] = run_state.get_pom_upgrade_choices(3)
				if choices.is_empty():
					run_state.gold += 70
					arena.unlock_doors()
					hud.show_toast("강화할 은혜가 없어 금화 +70G를 획득했습니다", 2.0)
				else:
					_play_sfx("fairy")
					hud.open_overlay("pom", {"choices": choices})
			elif rtype == "gold":
				_play_sfx("coin_buy")
				run_state.gold += 85
				run_state.heal(roundf(run_state.max_hp * 0.25))
				arena.unlock_doors()
				hud.show_toast("금화 +85G 및 체력 회복", 2.0)
			return

	# 4) Unlocked Exit Doors
	for d: Dictionary in arena.doors:
		if bool(d["unlocked"]) and player.pos.distance_to(d["pos"] as Vector2) <= 118.0:
			_play_sfx("portal")
			var cleared_all: bool = run_state.advance_chamber()
			if cleared_all:
				run_state.end_run(true)
				if BGMManager != null:
					BGMManager.play_track("title")
				hud.open_overlay("ending", {"beat": 0})
				return
			_enter_chamber(str(d["kind"]), str(d["reward_type"]), str(d["patron_id"]))
			return

# ==============================================================================
# FRAME UPDATE & RENDERING
# ==============================================================================

func _process(dt: float) -> void:
	anim_clock += dt
	transition_alpha = maxf(0.0, transition_alpha - dt * 2.2)

	if hud.is_blocking_gameplay():
		queue_redraw()
		return

	if run_state.run_active:
		run_state.run_time_sec += dt

	# Tactile Hitstop freeze-frame
	if hitstop_t > 0.0:
		hitstop_t = maxf(0.0, hitstop_t - dt)
		_update_camera(dt)
		queue_redraw()
		return

	var move_v: Vector2 = _get_move_input()
	var mouse_w: Vector2 = get_global_mouse_position()

	# Drain buffered inputs cleanly every frame (zero dropped clicks/dashes!)
	if player.buf_dash_t > 0.0:
		var d_ev: Dictionary = player.try_dash(move_v, run_state)
		if bool(d_ev.get("dashed", false)):
			combat.handle_player_dash(d_ev, run_state, player)
			cam_punch += (d_ev["dir"] as Vector2) * 7.0
	if player.buf_spec_t > 0.0:
		var s_ev: Dictionary = player.try_special(run_state, mouse_w)
		if bool(s_ev.get("fired", false)):
			combat.handle_player_special(s_ev, player, run_state)
			cam_punch += (s_ev["dir"] as Vector2) * 8.0
	if player.buf_cast_t > 0.0:
		var c_ev: Dictionary = player.try_cast(run_state)
		if bool(c_ev.get("fired", false)):
			combat.handle_player_cast(c_ev, player, run_state)
			cam_punch += (c_ev["dir"] as Vector2) * 5.0
	if player.buf_atk_t > 0.0 or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var a_ev: Dictionary = player.try_attack(run_state)
		if bool(a_ev.get("fired", false)):
			combat.handle_player_attack(a_ev, player, run_state)
			cam_punch += (a_ev["dir"] as Vector2) * (10.0 if int(a_ev["combo_step"]) == 3 else 4.5)

	arena.update(dt)
	player.update(dt, move_v, mouse_w, arena, run_state)
	combat.update(dt, player, arena, run_state)

	# Drain combat events (SFX, Shake, Hitstop, Toasts, Death)
	for sk: String in combat.pending_sfx:
		_play_sfx(sk)
	combat.pending_sfx.clear()
	for dc: Dictionary in combat.pending_decals:
		arena.add_floor_decal(dc["pos"] as Vector2, float(dc["sc"]), dc["col"] as Color)
	combat.pending_decals.clear()

	if combat.pending_shake > 0.0:
		shake_power = maxf(shake_power, combat.pending_shake)
		combat.pending_shake = 0.0
	if combat.pending_hitstop > 0.0:
		hitstop_t = maxf(hitstop_t, combat.pending_hitstop)
		combat.pending_hitstop = 0.0
	if combat.pending_toast != "":
		hud.show_toast(combat.pending_toast, 2.4)
		combat.pending_toast = ""
	if combat.chamber_just_cleared:
		combat.chamber_just_cleared = false
		hud.show_toast("방 정화 완료 — 중앙 제단에서 [E] 보상을 받으세요", 2.4)
	if combat.player_died_flag:
		combat.player_died_flag = false
		run_state.end_run(false)
		hud.open_overlay("summary", {"victory": false})

	_update_camera(dt)
	_update_post_shader()
	queue_redraw()

func _update_camera(dt: float) -> void:
	var mouse_w: Vector2 = get_global_mouse_position()
	var mouse_lead: Vector2 = (mouse_w - player.pos).limit_length(180.0) * 0.13
	var target: Vector2 = player.pos + mouse_lead + cam_punch
	cam.position = cam.position.lerp(target, clampf(dt * 11.0, 0.0, 1.0))
	cam_punch = cam_punch.lerp(Vector2.ZERO, clampf(dt * 14.0, 0.0, 1.0))

	if shake_power > 0.1:
		cam.offset = Vector2(randf_range(-shake_power, shake_power), randf_range(-shake_power, shake_power))
		shake_power = lerpf(shake_power, 0.0, clampf(dt * 14.0, 0.0, 1.0))
	else:
		cam.offset = Vector2.ZERO

func _update_post_shader() -> void:
	if post_mat == null:
		return
	var low_hp: float = 0.0
	if run_state.max_hp > 0.0 and (run_state.hp / run_state.max_hp) < 0.30:
		low_hp = 0.45 + 0.35 * sin(anim_clock * 5.2)
	post_mat.set_shader_parameter("low_hp_pulse", low_hp)
	post_mat.set_shader_parameter("impact_burst", clampf(shake_power * 0.08, 0.0, 0.65))
	post_mat.set_shader_parameter("vignette_amt", 0.36)

func _draw() -> void:
	arena.draw_floor_layer(self, anim_clock)
	combat.draw_ground_layer(self, anim_clock, arena)

	# True Y-Sorted Depth Layer (Pillars, Braziers, Altars, Dummy, Leon, Enemies, Bosses)
	var draw_list: Array[Dictionary] = arena.get_y_sort_items()
	draw_list.append({"y": player.pos.y, "kind": "player", "data": null})
	for en: Dictionary in combat.enemies:
		draw_list.append({"y": (en["pos"] as Vector2).y, "kind": "enemy", "data": en})
	draw_list.sort_custom(_sort_by_y)

	for item: Dictionary in draw_list:
		var k: String = str(item["kind"])
		if k == "player":
			player.draw_player(self, run_state, arena)
		elif k == "enemy":
			combat.draw_single_enemy(self, item["data"] as Dictionary, anim_clock, arena)
		else:
			arena.draw_y_sort_item(self, item, anim_clock, combat.dummy_shake, combat.dummy_flash_t)

	combat.draw_vfx_layer(self, anim_clock, ui_font, arena)
	arena.draw_lighting_and_prompts(self, player.pos, anim_clock, ui_font)

	# Crisp in-world custom aim reticle
	if not hud.is_blocking_gameplay():
		var mp: Vector2 = get_global_mouse_position()
		var r: float = 10.0 if player.atk_cd <= 0.0 else 14.0
		var col: Color = Color(1.0, 0.90, 0.62, 0.85)
		draw_line(mp + Vector2(-r, 0.0), mp + Vector2(-4.0, 0.0), col, 1.8)
		draw_line(mp + Vector2(4.0, 0.0), mp + Vector2(r, 0.0), col, 1.8)
		draw_line(mp + Vector2(0.0, -r), mp + Vector2(0.0, -4.0), col, 1.8)
		draw_line(mp + Vector2(0.0, 4.0), mp + Vector2(0.0, r), col, 1.8)
		draw_circle(mp, 1.8, Color(1.0, 0.96, 0.86, 0.9))

	if transition_alpha > 0.01:
		draw_rect(Rect2(cam.position - Vector2(1200.0, 800.0), Vector2(2400.0, 1600.0)), Color(0.03, 0.02, 0.04, transition_alpha))

func _sort_by_y(a: Dictionary, b: Dictionary) -> bool:
	return float(a["y"]) < float(b["y"])
