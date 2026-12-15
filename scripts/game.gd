extends Node2D

var tuning: MovementTuning
var tuning_defaults: MovementTuning

@onready var player: Player = $Player
@onready var tuning_panel: TuningPanel = $TuningPanel


func _ready() -> void:
	tuning_defaults = preload("res://tuning/movement_tuning.tres").duplicate()
	tuning = tuning_defaults.duplicate()
	player.tuning = tuning
	tuning_panel.setup(tuning, tuning_defaults)
	var spawn := $Sandbox/Spawn as Marker2D
	player.respawn_at(spawn.global_position)
