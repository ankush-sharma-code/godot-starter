extends GutTest

var _main: Node2D

func before_each() -> void:
	_main = preload("res://scenes/main.tscn").instantiate()
	add_child_autofree(_main)

func after_each() -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("jump")

func test_goal_shows_win_screen() -> void:
	var player := _main.get_node("Player") as Player
	var goal := _main.get_node("Level/Goal") as Area2D
	var win := _main.get_node("HUD/WinScreen") as Control
	player.velocity = Vector2.ZERO
	player.global_position = goal.global_position
	await wait_physics_frames(3)
	assert_true(win.visible)
	assert_eq(_main.state, preload("res://scripts/game.gd").State.WON)
	assert_false(player.input_enabled)
