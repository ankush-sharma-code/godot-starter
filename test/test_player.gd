extends GutTest

var _level: Node2D
var _player: Player

func before_each() -> void:
	_level = preload("res://scenes/level_01.tscn").instantiate()
	add_child_autofree(_level)
	_player = preload("res://scenes/player.tscn").instantiate()
	add_child_autofree(_player)
	var ground := _level.get_node("Platforms/Ground") as StaticBody2D
	var shape := ground.get_node("CollisionShape2D").shape as RectangleShape2D
	var top := ground.global_position.y - shape.size.y * 0.5
	_player.global_position = Vector2(ground.global_position.x, top - 28.0)

func after_each() -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("jump")

func test_stays_on_floor() -> void:
	await wait_physics_frames(20)
	assert_true(_player.is_on_floor(), "player should land and stay on the floor")
	var y := _player.global_position.y
	await wait_physics_frames(10)
	assert_true(_player.is_on_floor())
	assert_almost_eq(_player.global_position.y, y, 0.5)

func test_jump_leaves_ground() -> void:
	await wait_physics_frames(20)
	assert_true(_player.is_on_floor())
	var start_y := _player.global_position.y
	Input.action_press("jump")
	await wait_physics_frames(5)
	assert_false(_player.is_on_floor())
	assert_lt(_player.global_position.y, start_y)

func test_move_right_increases_x() -> void:
	await wait_physics_frames(20)
	var start_x := _player.global_position.x
	Input.action_press("move_right")
	await wait_physics_frames(5)
	assert_gt(_player.global_position.x, start_x)
