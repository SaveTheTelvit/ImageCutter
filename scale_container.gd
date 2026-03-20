@tool
extends Container

class_name ScaleContainer

@export var base_size: Vector2 = Vector2.ZERO : set = _set_base_size
@export var base_position: Vector2 = Vector2.ZERO : set = _set_base_position

func _set_base_position(value: Vector2) -> void:
	base_position = value
	try_notify_parent(NOTIFICATION_SORT_CHILDREN)

func _set_base_size(value: Vector2) -> void:
	if value.x < 0: value.x = 0
	if value.y < 0: value.y = 0
	base_size = value
	try_notify_parent(NOTIFICATION_SORT_CHILDREN)

func try_notify_parent(what: int) -> void:
	var parent = get_parent()
	if !(parent is ScaleControllerContainer): return
	parent.propagate_notification(what)

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_SORT_CHILDREN:
			for child in get_children():
				fit_child_in_rect(child, Rect2(Vector2.ZERO, size))
