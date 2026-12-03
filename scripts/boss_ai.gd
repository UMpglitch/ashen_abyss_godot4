extends CharacterBody2D

@export var boss_arch: String = "dragon" # warlord | beholder | darkknight | dragon
@export var max_hp: float = 3600.0
var hp: float = 3600.0
var phase: int = 1
var groggy_timer: float = 0.0
var stagger_acc: float = 0.0

func _physics_process(delta: float) -> void:
	if groggy_timer > 0.0:
		groggy_timer = maxf(0.0, groggy_timer - delta)

func take_damage(amount: float) -> void:
	var mult: float = 1.5 if groggy_timer > 0.0 else 1.0
	var dmg: float = amount * mult
	hp = maxf(0.0, hp - dmg)
	if phase == 1 and hp <= max_hp * 0.5:
		phase = 2
		print("보스 2페이즈 광폭화!")
	if groggy_timer <= 0.0:
		stagger_acc += dmg
		if stagger_acc >= max_hp * 0.28:
			stagger_acc = 0.0
			groggy_timer = 2.2
			print("GROGGY! 2.2초간 피해 1.5배!")
