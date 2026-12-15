extends GutTest

func after_each() -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("jump")

func test_main_instantiates_player_at_spawn() -> void:
	var main := preload("res://scenes/main.tscn").instantiate()
	add_child_autofree(main)
	var player := main.get_node("Player") as Player
	var spawn := main.get_node("Level/PlayerSpawn") as Marker2D
	assert_not_null(player)
	assert_eq(player.global_position, spawn.global_position)
