class_name RunStats
extends RefCounted

var rooms: Array[RoomStats] = []
var current := 0


func _init(count: int = 2) -> void:
	for _i in count:
		rooms.append(RoomStats.new())


func start_room(index: int, has_collectible: bool) -> void:
	current = index
	rooms[index].has_collectible = has_collectible


func tick(delta: float) -> void:
	rooms[current].time_sec += delta


func record_death() -> void:
	rooms[current].deaths += 1


func complete_room(collected: bool) -> void:
	var room := rooms[current]
	if room.has_collectible and collected:
		room.collected = true


func total_deaths() -> int:
	var total := 0
	for room in rooms:
		total += room.deaths
	return total


func total_time() -> float:
	var total := 0.0
	for room in rooms:
		total += room.time_sec
	return total


func collected_count() -> int:
	var total := 0
	for room in rooms:
		if room.collected:
			total += 1
	return total
