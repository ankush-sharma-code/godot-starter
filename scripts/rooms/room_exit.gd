class_name RoomExit
extends Area2D

signal reached

var _open := true


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if not _open or not body is Player:
		return
	_open = false
	reached.emit()


func reset() -> void:
	_open = true
