extends GutTest

const ACTIONS := ["move_left", "move_right", "move_up", "move_down", "jump", "dash"]

# Each room is a list of [frames, action letters]. r/l/u/d move, j jump, x dash.
const ROUTES := [
	[[70, "r"], [30, "rj"], [50, "r"]],
	[[8, "lj"], [4, "l"], [12, "lj"], [40, "r"]],
	[[12, "r"], [8, "rx"], [40, "r"]],
	[[40, "r"], [30, "rj"], [50, "r"]],
	[[8, "lj"], [4, "l"], [12, "lj"], [50, "r"]],
	[[12, "r"], [8, "rx"], [50, "r"]],
	[[40, "r"], [190, ""], [80, "r"]],
	[[90, "r"]],
	[[12, "r"], [10, "rx"], [30, "r"], [24, "rj"], [40, "r"]],
	[[10, "r"], [8, "rx"], [14, "r"], [8, "rx"], [40, "r"]],
]


func after_each() -> void:
	for action in ACTIONS:
		Input.action_release(action)


func test_each_room_route_reaches_the_exit(index = use_parameters([0, 1, 2, 3, 4, 5, 6, 7, 8, 9])) -> void:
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
