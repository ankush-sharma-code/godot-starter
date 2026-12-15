class_name Room
extends Node2D

signal cleared(collected: bool)

var has_collectible := false
var collected := false


func _ready() -> void:
	has_collectible = get_node_or_null("Collectible") != null
	var exit := get_node_or_null("Exit") as Area2D
	if exit != null and not exit.reached.is_connected(_on_exit_reached):
		exit.reached.connect(_on_exit_reached)


func reset() -> void:
	collected = false
	for child in get_children():
		if child.has_method("reset"):
			child.reset()


func _on_exit_reached() -> void:
	cleared.emit(collected)
