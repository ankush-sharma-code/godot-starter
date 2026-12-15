extends Node2D

const RESPAWN_DELAY := 0.2
const RUN := preload("res://rooms/run_rooms.tres")

var tuning: MovementTuning
var tuning_defaults: MovementTuning
var room_index := 0
var deaths := 0

var _room: Room
var _respawn_left := -1.0

@onready var player: Player = $Player
@onready var tuning_panel: TuningPanel = $TuningPanel


func _ready() -> void:
	tuning_defaults = preload("res://tuning/movement_tuning.tres").duplicate()
	tuning = tuning_defaults.duplicate()
	player.tuning = tuning
	tuning_panel.setup(tuning, tuning_defaults)
	tuning_panel.next_room_requested.connect(_advance)
	player.died.connect(_on_player_died)
	_load_room(0)


func _physics_process(delta: float) -> void:
	if _respawn_left >= 0.0:
		_respawn_left -= delta
		if _respawn_left <= 0.0:
			_respawn_left = -1.0
			_room.reset()
			player.set_physics_process(true)
			player.respawn_at(_spawn_position())
		return
	if Input.is_action_just_pressed("next_room"):
		_advance()
		return
	if _out_of_bounds():
		_begin_respawn()


func _on_player_died() -> void:
	_begin_respawn()


func _begin_respawn() -> void:
	if _respawn_left >= 0.0:
		return
	deaths += 1
	player.set_physics_process(false)
	_respawn_left = RESPAWN_DELAY


func _advance() -> void:
	if _respawn_left >= 0.0:
		return
	if room_index + 1 >= RUN.rooms.size():
		return
	room_index += 1
	_load_room(room_index)


func _on_room_cleared(_collected: bool) -> void:
	_advance.call_deferred()


func _load_room(index: int) -> void:
	if _room != null:
		if _room.cleared.is_connected(_on_room_cleared):
			_room.cleared.disconnect(_on_room_cleared)
		_room.free()
		_room = null
	_room = RUN.rooms[index].instantiate() as Room
	_room.name = "Room"
	add_child(_room)
	move_child(_room, 0)
	_room.cleared.connect(_on_room_cleared)
	player.respawn_at(_spawn_position())


func _spawn_position() -> Vector2:
	return (_room.get_node("Spawn") as Node2D).global_position


func _out_of_bounds() -> bool:
	var p := player.global_position
	return p.y > 188.0 or p.y < -24.0 or p.x < -24.0 or p.x > 344.0
