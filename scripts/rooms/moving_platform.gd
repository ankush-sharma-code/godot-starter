class_name MovingPlatform
extends AnimatableBody2D

@export var travel := Vector2(64, 0)
@export var period := 2.0

var frame_shift := Vector2.ZERO

var _origin := Vector2.ZERO
var _time := 0.0


func _ready() -> void:
	_origin = position
	sync_to_physics = true
	collision_layer = 1
	collision_mask = 0
	add_to_group("moving_platform")


func _physics_process(delta: float) -> void:
	_time += delta
	var u := pingpong(_time / period, 1.0) if period > 0.0 else 0.0
	var next := _origin + travel * u
	frame_shift = next - position
	position = next


func covers_feet(feet: Vector2) -> bool:
	var shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape == null or shape.shape == null:
		return false
	var rect := shape.shape as RectangleShape2D
	if rect == null:
		return false
	var center := global_position - frame_shift
	var top := center.y - rect.size.y * 0.5
	var half_w := rect.size.x * 0.5
	return feet.y <= top + 8.0 and feet.y >= top - 16.0 and absf(feet.x - center.x) <= half_w + 8.0


func reset() -> void:
	_time = 0.0
	frame_shift = Vector2.ZERO
	position = _origin
