@tool
extends Container

class_name ScaleControllerContainer

signal scale_changed

@export var scale_value: Vector2 = Vector2.ONE : set = _set_scale

@onready var main_container: ScaleContainer = $ScaleContainer

func _validate_property(property: Dictionary) -> void:
	if property.name == "scale_value": property.hint = PROPERTY_HINT_LINK

func _set_scale(value: Vector2) -> void:
	if value.x < 0: value.x = 0
	if value.y < 0: value.y = 0
	scale_value = value
	scale_changed.emit()
	_update()

func _get_configuration_warnings() -> PackedStringArray:
	for child in get_children():
		if !(child is ScaleContainer): return ["Only ScaleContainer nodes are allowed"]
	return []

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_SORT_CHILDREN:
			_update()
		NOTIFICATION_ENTER_TREE, NOTIFICATION_EXIT_TREE:
			update_configuration_warnings()

func _update() -> void:
	var new_size : Vector2 = Vector2.ZERO
	for child in get_children():
		if !(child is ScaleContainer): continue
		var rect: Rect2 = Rect2(child.base_position * scale_value, child.base_size * scale_value)
		fit_child_in_rect(child, rect)
		var end: Vector2 = rect.end
		new_size.x = max(new_size.x, end.x)
		new_size.y = max(new_size.y, end.y)
	custom_minimum_size = new_size
