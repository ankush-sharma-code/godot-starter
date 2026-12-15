extends Node2D

var tuning: MovementTuning

@onready var player: Player = $Player


func _ready() -> void:
	tuning = preload("res://tuning/movement_tuning.tres").duplicate()
	player.tuning = tuning
	var spawn := $Sandbox/Spawn as Marker2D
	player.respawn_at(spawn.global_position)
