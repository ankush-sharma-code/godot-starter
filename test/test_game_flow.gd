extends GutTest

var _main: Game
var _player: Player


func before_each() -> void:
	_main = preload("res://scenes/main.tscn").instantiate()
	add_child_autofree(_main)
	_player = _main.get_node("Player")


func after_each() -> void:
	for action in ["move_left", "move_right", "move_up", "move_down", "jump", "dash", "next_room", "restart"]:
		Input.action_release(action)


func test_death_respawns_at_spawn_within_half_second() -> void:
	await _start()
	var spawn := _player.global_position
	_player.global_position = _first_spike()
	for _i in 30:
		await wait_physics_frames(1)
		if _player.global_position.distance_to(spawn) < 1.0 and _main.stats.total_deaths() >= 1:
			break
	assert_eq(_main.stats.total_deaths(), 1)
	assert_eq(_main.stats.rooms[0].deaths, 1)
	assert_almost_eq(_player.global_position.x, spawn.x, 1.0)
	assert_almost_eq(_player.global_position.y, spawn.y, 1.0)


func test_exit_loads_the_next_room() -> void:
	await _start()
	var exit := _main.get_node("Room/Exit") as Node2D
	_player.global_position = exit.global_position
	for _i in 20:
		await wait_physics_frames(1)
		if _main.room_index == 1:
			break
	assert_eq(_main.room_index, 1)
	var spawn := _main.get_node("Room/Spawn") as Marker2D
	assert_almost_eq(_player.global_position.x, spawn.global_position.x, 1.0)


func test_next_room_skips() -> void:
	await _start()
	Input.action_press("next_room")
	await wait_physics_frames(5)
	assert_eq(_main.room_index, 1)
	var spawn := _main.get_node("Room/Spawn") as Marker2D
	assert_almost_eq(_player.global_position.x, spawn.global_position.x, 1.0)


func test_falling_out_of_bounds_counts_as_death() -> void:
	await _start()
	var spawn := _player.global_position
	_player.global_position = Vector2(40, 400)
	for _i in 20:
		await wait_physics_frames(1)
		if _main.stats.total_deaths() >= 1 and _player.global_position.distance_to(spawn) < 1.0:
			break
	assert_eq(_main.stats.total_deaths(), 1)
	assert_almost_eq(_player.global_position.y, spawn.y, 1.0)


func test_finishing_the_last_room_shows_two_result_rows() -> void:
	await _start()
	Input.action_press("next_room")
	await wait_physics_frames(3)
	Input.action_release("next_room")
	var exit := _main.get_node("Room/Exit") as Node2D
	_player.global_position = exit.global_position
	for _i in 20:
		await wait_physics_frames(1)
		if _main.screen == Game.Screen.RESULTS:
			break
	assert_eq(_main.screen, Game.Screen.RESULTS)
	var rows := _main.get_node("HUD/Results").find_child("Rows", true, false) as Node
	assert_eq(rows.get_child_count(), 2)


func test_restart_returns_to_the_title() -> void:
	await _start()
	Input.action_press("restart")
	await wait_physics_frames(3)
	assert_eq(_main.screen, Game.Screen.TITLE)
	assert_null(_main.get_node_or_null("Room"))
	assert_true(_main.get_node("HUD/Title").visible)


func _start() -> void:
	Input.action_press("jump")
	await wait_physics_frames(2)
	Input.action_release("jump")
	await wait_physics_frames(2)


func _first_spike() -> Vector2:
	var spikes := _main.get_node("Room/Spikes") as TileMapLayer
	var cell: Vector2i = spikes.get_used_cells()[0]
	return spikes.to_global(spikes.map_to_local(cell))
