extends CanvasLayer
## Android touch overlay. It feeds key events into Godot's input pipeline so the
## desktop gameplay implementation remains the single source of truth.

var held_keys: Dictionary = {}

func _ready() -> void:
	if OS.get_name() != "Android" and not DisplayServer.is_touchscreen_available():
		return
	layer = 40
	_build_controls()


func _build_controls() -> void:
	var root := Control.new()
	root.name = "MobileControls"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var look_hint := Label.new()
	look_hint.text = "DRAG THE OPEN CENTRE TO LOOK"
	look_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	look_hint.add_theme_font_size_override("font_size", 11)
	look_hint.add_theme_color_override("font_color", Color(0.88, 0.84, 0.69, 0.76))
	look_hint.anchor_left = 0.27
	look_hint.anchor_right = 0.63
	look_hint.anchor_top = 0.0
	look_hint.anchor_bottom = 0.0
	look_hint.offset_top = 18.0
	look_hint.offset_bottom = 38.0
	look_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(look_hint)

	# Left-side movement pad.
	_add_key_button(root, "▲", KEY_W, 78, 194, false, Vector2(58, 54), 18)
	_add_key_button(root, "◀", KEY_A, 16, 132, false, Vector2(58, 54), 18)
	_add_key_button(root, "▼", KEY_S, 78, 132, false, Vector2(58, 54), 18)
	_add_key_button(root, "▶", KEY_D, 140, 132, false, Vector2(58, 54), 18)

	# Right-side combat and interaction cluster.
	_add_key_button(root, "TALK", KEY_E, 208, 192, true, Vector2(66, 54), 12)
	_add_key_button(root, "DODGE", KEY_R, 138, 192, true, Vector2(66, 54), 11)
	_add_key_button(root, "EMBER", KEY_Q, 68, 192, true, Vector2(66, 54), 11)
	_add_key_button(root, "STRIKE", KEY_SPACE, 208, 126, true, Vector2(66, 54), 10)
	_add_key_button(root, "HEAVY", KEY_SHIFT, 138, 126, true, Vector2(66, 54), 11)
	_add_key_button(root, "GUARD", KEY_G, 68, 126, true, Vector2(66, 54), 11)
	# Compact survival and companion row. These commands mirror desktop F/V/H/C keys.
	_add_key_button(root, "RATION", KEY_F, 16, 58, true, Vector2(50, 42), 8)
	_add_key_button(root, "WATER", KEY_V, 72, 58, true, Vector2(50, 42), 8)
	_add_key_button(root, "TONIC", KEY_H, 128, 58, true, Vector2(50, 42), 8)
	_add_key_button(root, "JOURNAL", KEY_TAB, 184, 58, true, Vector2(50, 42), 8)
	_add_key_button(root, "BOND", KEY_C, 240, 58, true, Vector2(50, 42), 8)


func _add_key_button(root: Control, caption: String, key_code: Key, x: float, bottom_gap: float, right_anchor: bool, button_size: Vector2, font_size: int) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.custom_minimum_size = button_size
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color(0.94, 0.91, 0.81))
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.83))
	button.add_theme_color_override("font_pressed_color", Color(0.12, 0.2, 0.16))

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.018, 0.045, 0.04, 0.78)
	normal.border_color = Color(0.68, 0.57, 0.35, 0.82)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(13)
	var pressed_style := normal.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.72, 0.61, 0.36, 0.95)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("pressed", pressed_style)
	button.add_theme_stylebox_override("focus", normal)

	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	if right_anchor:
		button.anchor_left = 1.0
		button.anchor_right = 1.0
		button.offset_left = -x - button_size.x
		button.offset_right = -x
	else:
		button.anchor_left = 0.0
		button.anchor_right = 0.0
		button.offset_left = x
		button.offset_right = x + button_size.x
	button.offset_top = -bottom_gap - button_size.y
	button.offset_bottom = -bottom_gap
	button.button_down.connect(_press_key.bind(key_code))
	button.button_up.connect(_release_key.bind(key_code))
	root.add_child(button)


func _press_key(key_code: Key) -> void:
	if held_keys.get(key_code, false):
		return
	held_keys[key_code] = true
	_send_key(key_code, true)


func _release_key(key_code: Key) -> void:
	if not held_keys.get(key_code, false):
		return
	held_keys.erase(key_code)
	_send_key(key_code, false)


func _send_key(key_code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = key_code
	event.physical_keycode = key_code
	event.pressed = pressed
	event.echo = false
	Input.parse_input_event(event)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		for key_variant in held_keys.keys():
			_send_key(key_variant, false)
		held_keys.clear()
