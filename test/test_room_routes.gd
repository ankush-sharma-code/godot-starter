extends GutTest

const ACTIONS := ["move_left", "move_right", "move_up", "move_down", "jump", "dash"]

# Each room is a list of [frames, action letters]. r/l/u/d move, j jump, x dash.
const ROUTES := [
	[[8, "lj"], [4, "l"], [12, "lj"], [36, "r"], [18, "rj"], [36, "r"], [8, "rx"], [40, "r"]],
	[[28, "r"], [22, "rj"], [70, "r"]],
]


func after_each() -> void:
	for action in ACTIONS:
		Input.action_release(action)


func test_each_room_route_reaches_the_exit(index = use_parameters([0, 1])) -> void:
	var run := preload("res://rooms/run_rooms.tres") as RunRooms
	var root := Node2D.new()
	add_child_autofree(root)
	var room := run.rooms[index].instantiate() as Room
	root.add_child(room)
	var player := preload("res://scenes/player.tscn").instantiate() as Player
	player.tuning = preload("res://tuning/movement_tuning.tres").duplicate()
	root.add_child(player)
	player.respawn_at((room.get_node("Spawn") as Node2D).global_position)
	var won := [false]
	room.cleared.connect(func(_collected: bool) -> void: won[0] = true)
	await wait_physics_frames(8)
	for step in ROUTES[index]:
		if won[0]:
			break
		await _hold(int(step[0]), String(step[1]))
	for _i in 20:
		if won[0]:
			break
		await wait_physics_frames(1)
	for action in ACTIONS:
		Input.action_release(action)
	assert_true(won[0], "room %d not cleared, player at %s" % [index + 1, player.global_position])


func _hold(frames: int, letters: String) -> void:
	var pressed := _actions(letters)
	for action in ACTIONS:
		if pressed.has(action):
			Input.action_press(action)
		else:
			Input.action_release(action)
	await wait_physics_frames(frames)


func _actions(letters: String) -> Dictionary:
	var map := {
		"r": "move_right", "l": "move_left", "u": "move_up", "d": "move_down",
		"j": "jump", "x": "dash",
	}
	var pressed := {}
	for i in letters.length():
		pressed[map[letters[i]]] = true
	return pressed
