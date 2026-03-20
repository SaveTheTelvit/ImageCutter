@tool
extends ScaleContainer

class_name Selector

signal selected
signal position_changed

const KEYS: PackedInt64Array = [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]

@export var base_stylebox: StyleBox = null : set = _set_base_stylebox
@export var selected_stylebox: StyleBox = null : set = _set_selected_stylebox
@export var is_selected: bool = false : set = _set_selection

func _set_base_stylebox(value: StyleBox) -> void:
	base_stylebox = value
	queue_redraw()

func _set_selected_stylebox(value: StyleBox) -> void:
	selected_stylebox = value
	queue_redraw()

func _set_selection(value: bool) -> void:
	is_selected = value
	queue_redraw() 

func _ready() -> void:
	focus_mode = Control.FOCUS_CLICK

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_FOCUS_ENTER:
			queue_redraw()
			selected.emit()
		NOTIFICATION_FOCUS_EXIT:
			queue_redraw()

func get_selection_rect() -> Rect2:
	return Rect2(base_position, base_size)

func _draw() -> void:
	var rect: Rect2 = Rect2(Vector2.ZERO, size)
	if base_stylebox: draw_style_box(base_stylebox, rect)
	if is_selected && selected_stylebox: draw_style_box(selected_stylebox, rect)

func clamp_pos() -> void:
	var max: Vector2 = get_parent().main_container.base_size - base_size
	if base_position.x < 0: base_position.x = 0
	elif base_position.x > max.x: base_position.x = max.x
	if base_position.y < 0: base_position.y = 0
	elif base_position.y > max.y: base_position.y = max.y  

func _input(event: InputEvent) -> void:
	if !is_selected: return
	if event is InputEventKey && event.is_pressed():
		if event.keycode == KEY_DELETE:
			queue_free()
			get_viewport().set_input_as_handled()
			return
		match event.keycode:
			KEY_LEFT: base_position.x -= 1
			KEY_RIGHT: base_position.x += 1
			KEY_UP: base_position.y -= 1
			KEY_DOWN: base_position.y += 1
		if KEYS.has(event.keycode):
			clamp_pos()
			get_viewport().set_input_as_handled()
			position_changed.emit()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton && event.is_pressed():
		if event.button_index == MOUSE_BUTTON_LEFT:
			is_selected = true
			selected.emit()
