extends GutTest


func test_main_loads_sandbox_at_spawn() -> void:
	var main := preload("res://scenes/main.tscn").instantiate()
	add_child_autofree(main)
	var player := main.get_node("Player") as Player
	var spawn := main.get_node("Sandbox/Spawn") as Marker2D
	assert_not_null(player)
	assert_not_null(spawn)
	assert_eq(player.global_position, spawn.global_position)
	assert_not_null(main.get_node("Sandbox/Camera2D"))
