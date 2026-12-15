extends GutTest


func test_run_has_ten_rooms() -> void:
	var run := preload("res://rooms/run_rooms.tres") as RunRooms
	assert_eq(run.rooms.size(), 10)
	var with_gem := 0
	for index in run.rooms.size():
		var room := run.rooms[index].instantiate() as Room
		add_child_autofree(room)
		var spawn := room.get_node("Spawn") as Marker2D
		var exit := room.get_node("Exit") as Node2D
		assert_not_null(spawn, "room %d spawn" % index)
		assert_not_null(exit, "room %d exit" % index)
		_assert_inside(spawn.position, index, "spawn")
		_assert_inside(exit.position, index, "exit")
		_assert_spawn_clear_of_spikes(room, spawn, index)
		if room.has_collectible:
			with_gem += 1
	assert_eq(with_gem, 3)


func _assert_inside(point: Vector2, index: int, what: String) -> void:
	assert_gte(point.x, 0.0, "room %d %s x" % [index, what])
	assert_lte(point.x, 320.0, "room %d %s x" % [index, what])
	assert_gte(point.y, 0.0, "room %d %s y" % [index, what])
	assert_lte(point.y, 176.0, "room %d %s y" % [index, what])


func _assert_spawn_clear_of_spikes(room: Room, spawn: Marker2D, index: int) -> void:
	var body := Rect2(spawn.position + Vector2(-3, -10), Vector2(6, 10))
	var spikes := room.get_node("Spikes") as TileMapLayer
	for cell in spikes.get_used_cells():
		var center: Vector2 = spikes.map_to_local(cell)
		var spike := Rect2(center - Vector2(2, 2), Vector2(4, 4))
		assert_false(body.intersects(spike), "room %d spawn overlaps a spike" % index)
