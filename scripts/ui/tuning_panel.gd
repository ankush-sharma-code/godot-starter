class_name TuningPanel
extends CanvasLayer

signal next_room_requested

var tuning: MovementTuning

var _defaults: MovementTuning
var _panel: Control
var _sliders := {}
var _value_labels := {}
var _fields: Array[String] = []


func setup(live: MovementTuning, defaults: MovementTuning) -> void:
	tuning = live
	_defaults = defaults
	if _panel != null:
		_panel.free()
		_panel = null
	_sliders.clear()
	_value_labels.clear()
	_fields.clear()
	_build()


func copy_text() -> String:
	var lines: PackedStringArray = []
	for field in _fields:
		lines.append("%s = %s" % [field, _format(float(tuning.get(field)))])
	return "\n".join(lines)


func is_open() -> bool:
	return _panel != null and _panel.visible


func _ready() -> void:
	layer = 100


func _input(event: InputEvent) -> void:
	if _panel == null:
		return
	if event.is_action_pressed("toggle_tuning"):
		_panel.visible = not _panel.visible
		get_viewport().set_input_as_handled()


func _build() -> void:
	_panel = Control.new()
	_panel.name = "Panel"
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.anchor_bottom = 0.6
	_panel.offset_bottom = 0.0
	_panel.visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_panel)

	var background := ColorRect.new()
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.color = Color(0.05, 0.06, 0.1, 0.92)
	background.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_child(background)

	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 4.0
	column.offset_top = 4.0
	column.offset_right = -4.0
	column.offset_bottom = -4.0
	_panel.add_child(column)

	var buttons := HBoxContainer.new()
	buttons.name = "Buttons"
	buttons.add_theme_constant_override("separation", 4)
	column.add_child(buttons)
	buttons.add_child(_button("Reset", _on_reset))
	buttons.add_child(_button("Copy values", _on_copy))
	buttons.add_child(_button("Next room", _on_next_room))

	var copy_box := TextEdit.new()
	copy_box.name = "CopyBox"
	copy_box.editable = true
	copy_box.custom_minimum_size = Vector2(0, 88)
	copy_box.visible = false
	copy_box.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	copy_box.add_theme_font_size_override("font_size", 8)
	column.add_child(copy_box)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)

	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)

	for prop in tuning.get_property_list():
		if prop.type != TYPE_FLOAT or prop.hint != PROPERTY_HINT_RANGE:
			continue
		var field := String(prop.name)
		_fields.append(field)
		rows.add_child(_row(field, String(prop.hint_string), float(tuning.get(field))))


func _row(field: String, hint: String, current: float) -> Control:
	var parsed := hint.split(",")
	var min_v := float(parsed[0])
	var max_v := float(parsed[1])
	var step := float(parsed[2]) if parsed.size() > 2 else 1.0

	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 48)
	row.add_theme_constant_override("separation", 6)

	var name_label := Label.new()
	name_label.text = field
	name_label.custom_minimum_size = Vector2(132, 48)
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 8)
	row.add_child(name_label)

	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step
	slider.value = current
	slider.custom_minimum_size = Vector2(0, 48)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(_on_slider.bind(field))
	row.add_child(slider)
	_sliders[field] = slider

	var value_label := Label.new()
	value_label.text = _format(current)
	value_label.custom_minimum_size = Vector2(44, 48)
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_font_size_override("font_size", 8)
	row.add_child(value_label)
	_value_labels[field] = value_label
	return row


func _button(text: String, handler: Callable) -> Button:
	var button := Button.new()
	button.name = text.split(" ")[0]
	button.text = text
	button.custom_minimum_size = Vector2(0, 36)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 10)
	button.pressed.connect(handler)
	return button


func _on_slider(value: float, field: String) -> void:
	tuning.set(field, value)
	(_value_labels[field] as Label).text = _format(value)


func _on_reset() -> void:
	for field in _fields:
		var value := float(_defaults.get(field))
		tuning.set(field, value)
		(_sliders[field] as HSlider).set_value_no_signal(value)
		(_value_labels[field] as Label).text = _format(value)


func _on_copy() -> void:
	var text := copy_text()
	if OS.has_feature("web"):
		# writeText has to run inside this tap. The textarea is created in the
		# same call so iOS can still select it if the clipboard promise fails.
		_copy_on_web(text)
		return
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		DisplayServer.clipboard_set(text)
		_set_copy_box("", false)
		return
	_set_copy_box(text, true)


func _copy_on_web(text: String) -> void:
	var quoted := JSON.stringify(text)
	JavaScriptBridge.eval(
		"""
		(function () {
			var text = %s;
			try {
				if (navigator.clipboard && navigator.clipboard.writeText) {
					navigator.clipboard.writeText(text);
				}
			} catch (error) {}
			var box = document.getElementById('godot-copy-box');
			if (!box) {
				box = document.createElement('textarea');
				box.id = 'godot-copy-box';
				box.readOnly = true;
				box.setAttribute('aria-label', 'Tuning values');
				box.style.cssText = 'position:fixed;z-index:99999;left:4%%;right:4%%;top:6%%;height:46%%;box-sizing:border-box;font:15px/1.35 ui-monospace,monospace;padding:10px;border:0;border-radius:8px;background:#111;color:#f4f4f4;';
				document.body.appendChild(box);
			}
			box.value = text;
			box.style.display = 'block';
			box.focus();
			box.select();
		})();
		""" % quoted,
		true
	)
	_set_copy_box(text, true)


func _set_copy_box(text: String, shown: bool) -> void:
	var box := find_child("CopyBox", true, false) as TextEdit
	if box == null:
		return
	box.text = text
	box.visible = shown
	if shown:
		_panel.visible = true
		box.select_all()


func _on_next_room() -> void:
	next_room_requested.emit()


func _format(value: float) -> String:
	if is_equal_approx(value, roundf(value)):
		return str(int(roundf(value)))
	return "%.2f" % value
