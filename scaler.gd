extends Node

class_name Scaler

@export var base_size: Vector2 = Vector2.ZERO
@export var scale: float = 1.0

func _set_base_size(size: Vector2) -> void:
	base_size = size
	update()

func _set_scale(new_value: float) -> void:
	scale = new_value
	update()

func _ready() -> void:
	update()

func update() -> void:
	var parent = get_parent()
	if !(parent is Control): return
	(parent as Control).custom_minimum_size = base_size * scale
