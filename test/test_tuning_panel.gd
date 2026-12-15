extends GutTest

var _panel: TuningPanel
var _tuning: MovementTuning


func before_each() -> void:
	_tuning = preload("res://tuning/movement_tuning.tres").duplicate()
	_panel = TuningPanel.new()
	add_child_autofree(_panel)
	_panel.setup(_tuning, _tuning.duplicate())


func after_each() -> void:
	Input.action_release("toggle_tuning")


func test_one_slider_per_range_field() -> void:
	var fields := _range_fields(_tuning)
	assert_eq(_panel._fields.size(), fields.size())
	assert_gt(fields.size(), 0)
	for field in fields:
		assert_true(_panel._sliders.has(field), field)


func test_slider_writes_the_resource() -> void:
	var slider := _panel._sliders["gravity"] as HSlider
	slider.value = 1500.0
	assert_almost_eq(_tuning.gravity, 1500.0, 0.001)
	assert_eq((_panel._value_labels["gravity"] as Label).text, "1500")


func test_toggle_shows_and_hides() -> void:
	assert_false(_panel.is_open())
	_press_toggle()
	await wait_process_frames(1)
	assert_true(_panel.is_open())
	_press_toggle()
	await wait_process_frames(1)
	assert_false(_panel.is_open())


func test_copy_text_contains_every_field() -> void:
	(_panel.find_child("Copy", true, false) as Button).pressed.emit()
	var text := _panel.copy_text()
	for field in _range_fields(_tuning):
		assert_string_contains(text, field)
	var box := _panel.find_child("CopyBox", true, false) as TextEdit
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		assert_eq(DisplayServer.clipboard_get(), text)
		assert_false(box.visible)
	else:
		assert_true(box.visible)
		for field in _range_fields(_tuning):
			assert_string_contains(box.text, field)


func _press_toggle() -> void:
	var event := InputEventAction.new()
	event.action = "toggle_tuning"
	event.pressed = true
	Input.parse_input_event(event)


func _range_fields(resource: MovementTuning) -> Array[String]:
	var fields: Array[String] = []
	for prop in resource.get_property_list():
		if prop.type == TYPE_FLOAT and prop.hint == PROPERTY_HINT_RANGE:
			fields.append(String(prop.name))
	return fields
