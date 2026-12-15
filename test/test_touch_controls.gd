extends GutTest

var _controls: Control

func before_each() -> void:
	var layer := CanvasLayer.new()
	add_child_autofree(layer)
	_controls = preload("res://scenes/touch_controls.tscn").instantiate()
	layer.add_child(_controls)

func after_each() -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("jump")

func _event_position(button: TouchScreenButton) -> Vector2:
	var canvas_point: Vector2 = button.get_global_transform_with_canvas() * (button.texture_normal.get_size() * 0.5)
	return button.get_viewport().get_final_transform() * canvas_point

func _screen_touch(pos: Vector2, pressed: bool, index: int) -> void:
	var event := InputEventScreenTouch.new()
	event.position = pos
	event.pressed = pressed
	event.index = index
	Input.parse_input_event(event)

func _assert_button_sets_action(node_name: String, action: String, index: int) -> void:
	var button := _controls.get_node(node_name) as TouchScreenButton
	var center := _event_position(button)
	_screen_touch(center, true, index)
	await wait_process_frames(1)
	assert_true(Input.is_action_pressed(action), action + " should be pressed")
	_screen_touch(center, false, index)
	await wait_process_frames(1)
	assert_false(Input.is_action_pressed(action), action + " should be released")

func test_jump_button() -> void:
	await _assert_button_sets_action("Jump", "jump", 0)

func test_left_button() -> void:
	await _assert_button_sets_action("Left", "move_left", 0)

func test_right_button() -> void:
	await _assert_button_sets_action("Right", "move_right", 0)
