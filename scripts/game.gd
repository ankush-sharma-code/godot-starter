extends Node2D

enum State { PLAYING, WON }

var state := State.PLAYING

@onready var player: Player = $Player
@onready var win_screen: Control = $HUD/WinScreen

func _ready() -> void:
	var spawn := $Level/PlayerSpawn as Marker2D
	player.global_position = spawn.global_position
	player.respawn_position = spawn.global_position
	($Level/Goal as Area2D).reached.connect(_on_goal_reached)

func _on_goal_reached() -> void:
	if state == State.WON:
		return
	state = State.WON
	player.input_enabled = false
	win_screen.show()

func _on_play_again_pressed() -> void:
	get_tree().reload_current_scene()
