class_name Collectible
extends Area2D

signal picked

var taken := false


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if taken or not body is Player:
		return
	taken = true
	visible = false
	set_deferred("monitoring", false)
	var room := get_parent()
	if room is Room:
		room.collected = true
	picked.emit()


func reset() -> void:
	taken = false
	visible = true
	set_deferred("monitoring", true)
