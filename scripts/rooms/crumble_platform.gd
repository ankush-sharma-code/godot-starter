class_name CrumblePlatform
extends AnimatableBody2D

const SHAKE_TIME := 0.4
const GONE_TIME := 2.0

var _origin := Vector2.ZERO
var _state := 0
var _timer := 0.0


func _ready() -> void:
	_origin = position
	sync_to_physics = true
	collision_layer = 1
	collision_mask = 0
	var top := get_node_or_null("Top") as Area2D
	if top != null:
		top.collision_layer = 0
		top.collision_mask = 2
		top.monitoring = true
		top.monitorable = true
		top.body_entered.connect(_on_top_body)


func _physics_process(delta: float) -> void:
	if _state == 0:
		var top := get_node_or_null("Top") as Area2D
		if top != null:
			for body in top.get_overlapping_bodies():
				_try_touch(body)
		return
	_timer -= delta
	if _state == 1:
		position = _origin + Vector2(sin(_timer * 70.0), 0.0)
		if _timer <= 0.0:
			_state = 2
			_timer = GONE_TIME
			_set_solid(false)
			position = _origin
	elif _timer <= 0.0:
		reset()


func reset() -> void:
	_state = 0
	_timer = 0.0
	position = _origin
	visible = true
	modulate.a = 1.0
	_set_solid(true)


func _on_top_body(body: Node) -> void:
	_try_touch(body)


func _try_touch(body: Node) -> void:
	if _state != 0 or not body is Player:
		return
	if (body as Node2D).global_position.y > global_position.y:
		return
	_state = 1
	_timer = SHAKE_TIME


func _set_solid(solid: bool) -> void:
	var shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape != null:
		shape.disabled = not solid
	visible = solid
	modulate.a = 1.0 if solid else 0.35
