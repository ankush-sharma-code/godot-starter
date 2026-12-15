extends GutTest


func test_main_loads_first_room() -> void:
	var main := preload("res://scenes/main.tscn").instantiate()
	add_child_autofree(main)
	var player := main.get_node("Player") as Player
	var spawn := main.get_node("Room/Spawn") as Marker2D
	assert_not_null(player)
	assert_not_null(spawn)
	assert_eq(player.global_position, spawn.global_position)
	assert_not_null(main.get_node("Room/Camera2D"))
