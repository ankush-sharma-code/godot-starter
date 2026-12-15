extends Control


func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
	get_viewport().size_changed.connect(_layout)
	_layout()


func _layout() -> void:
	var vp := get_viewport().get_visible_rect().size
	var stick := $VirtualStick as Control
	stick.position = Vector2(8.0, vp.y * 0.5 - 36.0)
	stick.size = Vector2(72, 72)
	var jump := $Jump as TouchScreenButton
	var dash := $Dash as TouchScreenButton
	var gear := $Gear as TouchScreenButton
	# Texture is 96px and the node scale is 0.5, so the visual center sits 24px from position.
	jump.position = Vector2(vp.x - 28.0, vp.y * 0.72) - Vector2(24, 24)
	dash.position = Vector2(vp.x - 28.0, vp.y * 0.40) - Vector2(24, 24)
	gear.position = Vector2(vp.x - 46.0, 4.0)
