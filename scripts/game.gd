class_name Game
extends Node2D

enum Screen { TITLE, PLAYING, RESULTS }

const RESPAWN_DELAY := 0.2
const RUN := preload("res://rooms/run_rooms.tres")

var screen := Screen.TITLE
var tuning: MovementTuning
var tuning_defaults: MovementTuning
var stats: RunStats
var room_index := 0

var _room: Room
var _respawn_left := -1.0

@onready var player: Player = $Player
@onready var tuning_panel: TuningPanel = $TuningPanel
@onready var _title: TitleScreen = $HUD/Title
@onready var _run_hud: Hud = $HUD/RunHud
@onready var _results: ResultsScreen = $HUD/Results


func _ready() -> void:
	stats = RunStats.new(RUN.rooms.size())
	tuning_defaults = preload("res://tuning/movement_tuning.tres").duplicate()
	tuning = tuning_defaults.duplicate()
	player.tuning = tuning
	player.set_physics_process(false)
	player.visible = false
	tuning_panel.setup(tuning, tuning_defaults)
	tuning_panel.next_room_requested.connect(_on_next_room)
	player.died.connect(_on_player_died)
	_results.restart_pressed.connect(_restart)
	_title.visible = true
	_run_hud.visible = false
	_results.visible = false


func _physics_process(delta: float) -> void:
	if screen == Screen.TITLE:
		if Input.is_action_just_pressed("jump"):
			_start_run()
		return
	if screen == Screen.RESULTS:
		if Input.is_action_just_pressed("restart"):
			_restart()
		return
	if _respawn_left < 0.0:
		stats.tick(delta)
	_run_hud.set_run(room_index + 1, RUN.rooms.size(), stats.total_deaths(), stats.rooms[room_index].time_sec)
	if _respawn_left >= 0.0:
		_respawn_left -= delta
		if _respawn_left <= 0.0:
			_respawn_left = -1.0
			_room.reset()
			player.set_physics_process(true)
			player.respawn_at(_spawn_position())
		return
	if Input.is_action_just_pressed("restart"):
		_restart()
		return
	if Input.is_action_just_pressed("next_room"):
		_on_next_room()
		return
	if _out_of_bounds():
		_begin_respawn()


func _start_run() -> void:
	screen = Screen.PLAYING
	stats = RunStats.new(RUN.rooms.size())
	room_index = 0
	_respawn_left = -1.0
	_title.visible = false
	_results.visible = false
	_run_hud.visible = true
	player.visible = true
	player.set_physics_process(true)
	_load_room(0)


func _on_player_died() -> void:
	_begin_respawn()


func _begin_respawn() -> void:
	if screen != Screen.PLAYING or _respawn_left >= 0.0:
		return
	stats.record_death()
	player.set_physics_process(false)
	_respawn_left = RESPAWN_DELAY


func _on_next_room() -> void:
	_finish_room(false)


func _on_room_cleared(collected: bool) -> void:
	_finish_room.bind(collected).call_deferred()


func _finish_room(collected: bool) -> void:
	if screen != Screen.PLAYING or _room == null:
		return
	stats.complete_room(collected)
	if room_index + 1 >= RUN.rooms.size():
		_show_results()
		return
	room_index += 1
	_load_room(room_index)


func _show_results() -> void:
	screen = Screen.RESULTS
	player.set_physics_process(false)
	_run_hud.visible = false
	_results.show_stats(stats)


func _restart() -> void:
	if get_tree().current_scene == self:
		get_tree().reload_current_scene()
		return
	screen = Screen.TITLE
	if _room != null:
		if _room.cleared.is_connected(_on_room_cleared):
			_room.cleared.disconnect(_on_room_cleared)
		_room.free()
		_room = null
	player.set_physics_process(false)
	player.visible = false
	_respawn_left = -1.0
	_title.visible = true
	_run_hud.visible = false
	_results.visible = false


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
	stats.start_room(index, _room.has_collectible)
	player.respawn_at(_spawn_position())


func _spawn_position() -> Vector2:
	return (_room.get_node("Spawn") as Node2D).global_position


func _out_of_bounds() -> bool:
	var p := player.global_position
	return p.y > 188.0 or p.y < -24.0 or p.x < -24.0 or p.x > 344.0
