class_name VirtualStick
extends Control

const RADIUS := 36.0

var _index := -1
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO


func _ready() -> void:
	custom_minimum_size = Vector2(RADIUS * 2.0, RADIUS * 2.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _index == -1 and get_global_rect().has_point(touch.position):
			_index = touch.index
			_origin = touch.position
			_apply(Vector2.ZERO)
		elif not touch.pressed and touch.index == _index:
			_index = -1
			_release()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _index:
			_apply(drag.position - _origin)


func _apply(delta: Vector2) -> void:
	var snapped := InputSnap.eight_way(delta / RADIUS)
	_set_action("move_left", snapped.x < 0)
	_set_action("move_right", snapped.x > 0)
	_set_action("move_up", snapped.y < 0)
	_set_action("move_down", snapped.y > 0)
	_knob = delta.limit_length(RADIUS)
	queue_redraw()


func _release() -> void:
	for action in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)
	_knob = Vector2.ZERO
	queue_redraw()


func _set_action(action: String, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADIUS, Color(1, 1, 1, 0.16))
	draw_arc(center, RADIUS, 0, TAU, 24, Color(1, 1, 1, 0.45), 1.5, true)
	draw_circle(center + _knob, 14.0, Color(1, 1, 1, 0.85))
