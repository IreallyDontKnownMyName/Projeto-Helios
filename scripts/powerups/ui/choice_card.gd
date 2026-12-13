extends Button
## Cartão de escolha usado pelas telas de powerup e de recompensa de arma.

const CARD_SIZE := Vector2(300, 380)
const ICON_SIZE := Vector2(96, 96)


func setup(title: String, subtitle: String, body: String, icon_path: String, accent: Color, key_hint: String) -> void:
	custom_minimum_size = CARD_SIZE
	focus_mode = Control.FOCUS_ALL
	text = ""
	_apply_styles(accent)

	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 18)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 10)
	add_child(box)

	var key := _label(key_hint, 16, Color(1, 1, 1, 0.5))
	key.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(key)

	var icon_holder := CenterContainer.new()
	icon_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(icon_holder)
	if ResourceLoader.exists(icon_path):
		var icon_rect := TextureRect.new()
		icon_rect.texture = load(icon_path)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.custom_minimum_size = ICON_SIZE
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_holder.add_child(icon_rect)
	else:
		var swatch := ColorRect.new()
		swatch.color = accent
		swatch.custom_minimum_size = ICON_SIZE
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_holder.add_child(swatch)

	var title_label := _label(title, 26, accent.lightened(0.2))
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title_label)
	if subtitle != "":
		var subtitle_label := _label(subtitle, 16, Color(0.75, 0.78, 0.85))
		subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(subtitle_label)
	var body_label := _label(body, 19, Color(0.95, 0.95, 0.95))
	body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(body_label)


func _label(value: String, size: int, font_color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", font_color)
	return label


func _apply_styles(accent: Color) -> void:
	var normal := _style(Color(0.07, 0.08, 0.12, 0.96), Color(accent, 0.55), 2)
	var hover := _style(Color(0.11, 0.12, 0.18, 0.98), accent, 4)
	var pressed := _style(Color(0.16, 0.17, 0.24, 1.0), accent.lightened(0.3), 4)
	add_theme_stylebox_override("normal", normal)
	add_theme_stylebox_override("hover", hover)
	add_theme_stylebox_override("focus", hover)
	add_theme_stylebox_override("pressed", pressed)
	add_theme_stylebox_override("disabled", normal)


func _style(bg: Color, border: Color, width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(12)
	return style
