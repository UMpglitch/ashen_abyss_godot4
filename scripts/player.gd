extends CharacterBody2D

const MOVE_ACCEL: float = 24.0
const MOVE_DECEL: float = 19.0
const DASH_DURATION: float = 0.21
const DASH_COOLDOWN: float = 0.42
const INPUT_BUFFER_TIME: float = 0.12

@export var hero_id: String = "paladin"
@export var move_speed: float = 225.0

var mode_index: int = 0
var dash_timer: float = 0.0
var dash_cd: float = 0.0
var dash_dir: Vector2 = Vector2.RIGHT
var dash_buffer: float = 0.0

func _physics_process(delta: float) -> void:
	dash_cd = maxf(0.0, dash_cd - delta)
	dash_buffer = maxf(0.0, dash_buffer - delta)

	var dir: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if dash_buffer > 0.0 and dash_cd <= 0.0 and dash_timer <= 0.0:
		dash_buffer = 0.0
		_start_dash(dir)

	if dash_timer > 0.0:
		dash_timer = maxf(0.0, dash_timer - delta)
		var progress: float = 1.0 - (dash_timer / DASH_DURATION)
		var dash_spd: float = lerpf(move_speed * 2.85, move_speed * 0.75, pow(clampf(progress, 0.0, 1.0), 1.8))
		velocity = dash_dir * dash_spd
	elif dir.length() > 0.01:
		var weight: float = 1.0 - exp(-MOVE_ACCEL * delta)
		velocity = velocity.lerp(dir.normalized() * move_speed, weight)
	else:
		var decel: float = 1.0 - exp(-MOVE_DECEL * delta)
		velocity = velocity.lerp(Vector2.ZERO, decel)
		if velocity.length() < 6.0:
			velocity = Vector2.ZERO

	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if not kev.pressed or kev.echo:
			return
		match kev.keycode:
			KEY_1:
				switch_mode(0)
			KEY_2:
				switch_mode(1)
			KEY_3:
				switch_mode(2)
			KEY_SHIFT:
				dash_buffer = INPUT_BUFFER_TIME
			KEY_Q:
				cast_signature_beam()
			KEY_E:
				cast_arcane_circle()
	elif event is InputEventMouseButton:
		var mev: InputEventMouseButton = event as InputEventMouseButton
		if not mev.pressed:
			return
		if mev.button_index == MOUSE_BUTTON_LEFT:
			cast_signature_beam()
		elif mev.button_index == MOUSE_BUTTON_RIGHT:
			cast_arcane_circle()

func switch_mode(idx: int) -> void:
	mode_index = clampi(idx, 0, 2)
	print("[%s] 태세/변신 전환 -> 슬롯 %d" % [hero_id, mode_index + 1])

func _start_dash(move_dir: Vector2) -> void:
	if move_dir.length() > 0.01:
		dash_dir = move_dir.normalized()
	else:
		dash_dir = (get_global_mouse_position() - global_position).normalized()
	dash_timer = DASH_DURATION
	dash_cd = DASH_COOLDOWN

func trigger_dash() -> void:
	dash_buffer = INPUT_BUFFER_TIME

func cast_signature_beam() -> void:
	var aim: float = (get_global_mouse_position() - global_position).angle()
	print("Q 필살 빔 발사! 각도: %.2f" % aim)

func cast_arcane_circle() -> void:
	var pos: Vector2 = get_global_mouse_position()
	print("E 마법진 전개! 위치: %s" % str(pos))
