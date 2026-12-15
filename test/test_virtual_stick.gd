extends GutTest

var _stick: VirtualStick


func before_each() -> void:
	_stick = VirtualStick.new()
	_stick.position = Vector2(40, 80)
	_stick.size = Vector2(72, 72)
	add_child_autofree(_stick)


func after_each() -> void:
	for action in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)


func test_drag_up_right_presses_move_actions() -> void:
	await wait_process_frames(1)
	var center: Vector2 = _stick.get_global_rect().get_center()
	var to_screen := _stick.get_viewport().get_final_transform()
	_touch(to_screen * center, true)
	await wait_process_frames(1)
	_drag(to_screen * (center + Vector2(28, -28)))
	await wait_process_frames(1)
	assert_true(Input.is_action_pressed("move_up"), "move_up should be pressed")
	assert_true(Input.is_action_pressed("move_right"), "move_right should be pressed")
	assert_false(Input.is_action_pressed("move_down"))
	assert_false(Input.is_action_pressed("move_left"))
	_touch(to_screen * (center + Vector2(28, -28)), false)
	await wait_process_frames(1)
	assert_false(Input.is_action_pressed("move_up"))
	assert_false(Input.is_action_pressed("move_right"))


func _touch(pos: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = pos
	event.pressed = pressed
	event.index = 0
	Input.parse_input_event(event)


func _drag(pos: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.position = pos
	event.index = 0
	Input.parse_input_event(event)
