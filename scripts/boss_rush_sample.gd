extends Node

func _ready() -> void:
	var main_scn: PackedScene = load("res://scenes/main.tscn") as PackedScene
	if main_scn == null:
		push_error("boss_rush_sample: main.tscn 로드 실패")
		return
	var wc: Node = main_scn.instantiate()
	add_child(wc)
	call_deferred("_launch_boss_sample", wc)

func _launch_boss_sample(wc: Node) -> void:
	if wc != null and wc.has_method("_open_boss_sample_hub"):
		wc.call("_open_boss_sample_hub")
