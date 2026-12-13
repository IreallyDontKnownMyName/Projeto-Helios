extends Control
## Menu principal placeholder da fundação.
##
## Todo o fundo é desenhado em _draw: gradiente escuro, estrelas, linhas e uma
## silhueta de eclipse. Nenhuma textura, imagem ou fonte externa é usada.

const COLOR_SKY_TOP := Color(0.012, 0.018, 0.038, 1.0)
const COLOR_SKY_BOTTOM := Color(0.03, 0.06, 0.095, 1.0)
const COLOR_TEXT := Color(0.91, 0.94, 0.98, 1.0)
const COLOR_ACCENT := Color(1.0, 0.62, 0.25, 1.0)
const COLOR_CYAN := Color(0.44, 0.87, 0.98, 1.0)
const COLOR_BORDER := Color(0.24, 0.38, 0.5, 0.9)

@onready var _start_button: Button = get_node_or_null("Center/Content/StartButton") as Button
@onready var _controls_button: Button = get_node_or_null("Center/Content/ControlsButton") as Button
@onready var _quit_button: Button = get_node_or_null("Center/Content/QuitButton") as Button
@onready var _controls_panel: PanelContainer = get_node_or_null("Center/Content/ControlsPanel") as PanelContainer

var _stars: Array[Vector3] = []


func _ready() -> void:
	_ensure_stars()
	resized.connect(queue_redraw)
	if _start_button != null:
		_start_button.pressed.connect(_on_start_pressed)
	if _controls_button != null:
		_controls_button.toggled.connect(_on_controls_toggled)
	if _quit_button != null:
		_quit_button.pressed.connect(_on_quit_pressed)
	_style_button(_start_button, true)
	_style_button(_controls_button, false)
	_style_button(_quit_button, false)
	if _start_button != null:
		_start_button.grab_focus()
	queue_redraw()


func _draw() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	_draw_sky()
	_draw_stars()
	_draw_eclipse()
	_draw_geometry()


func _draw_sky() -> void:
	var bands := 24
	var band_height := size.y / float(bands)
	for index in range(bands):
		var ratio := float(index) / float(bands - 1)
		var color := COLOR_SKY_TOP.lerp(COLOR_SKY_BOTTOM, ratio)
		draw_rect(Rect2(0.0, band_height * index, size.x, band_height + 1.0), color)


func _draw_stars() -> void:
	_ensure_stars()
	for star in _stars:
		var point := Vector2(star.x * size.x, star.y * size.y)
		var alpha := 0.16 + star.z * 0.7
		var radius := 0.7 + star.z * 1.5
		draw_circle(point, radius, Color(0.8, 0.9, 1.0, alpha))
		if star.z > 0.88:
			draw_line(point - Vector2(3.0, 0.0), point + Vector2(3.0, 0.0),
					Color(0.65, 0.85, 1.0, alpha * 0.45), 1.0)
			draw_line(point - Vector2(0.0, 3.0), point + Vector2(0.0, 3.0),
					Color(0.65, 0.85, 1.0, alpha * 0.45), 1.0)


func _draw_eclipse() -> void:
	var center := Vector2(size.x * 0.82, size.y * 0.24)
	var radius := minf(size.x, size.y) * 0.19
	draw_circle(center, radius * 1.5, Color(1.0, 0.56, 0.2, 0.035))
	draw_arc(center, radius, 0.0, TAU, 96, Color(1.0, 0.56, 0.22, 0.3), 2.0, true)
	draw_arc(center, radius * 1.32, 0.35, 5.6, 72, Color(0.4, 0.82, 1.0, 0.13), 1.0, true)
	draw_circle(center + Vector2(-radius * 0.24, -radius * 0.18), radius * 0.92,
			Color(0.012, 0.02, 0.04, 0.96))
	var satellite_angle := 0.75
	draw_circle(center + Vector2(cos(satellite_angle), sin(satellite_angle)) * radius * 1.32,
			3.0, COLOR_CYAN)


func _draw_geometry() -> void:
	for index in range(1, 8):
		var y := size.y * (0.08 + float(index) * 0.11)
		draw_line(Vector2(0.0, y), Vector2(size.x, y), Color(0.2, 0.38, 0.5, 0.07), 1.0)
	for index in range(4):
		var offset := float(index) * 24.0
		draw_line(Vector2(size.x * 0.58 + offset, size.y),
				Vector2(size.x, size.y * 0.56 + offset),
				Color(0.35, 0.72, 0.92, 0.07), 1.0)


func _ensure_stars() -> void:
	if not _stars.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261213
	for _index in range(96):
		_stars.append(Vector3(rng.randf(), rng.randf(), rng.randf()))


func _style_button(button: Button, primary: bool) -> void:
	if button == null:
		return
	var normal_bg := Color(0.16, 0.085, 0.035, 0.96) if primary else Color(0.045, 0.07, 0.105, 0.96)
	var normal_border := COLOR_ACCENT if primary else COLOR_BORDER
	var normal_text := Color(1.0, 0.87, 0.7, 1.0) if primary else COLOR_TEXT
	button.add_theme_font_size_override("font_size", 21)
	button.add_theme_color_override("font_color", normal_text)
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.9, 0.74, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(0.94, 0.76, 0.55, 1.0))
	button.add_theme_color_override("font_focus_color", normal_text)
	button.add_theme_stylebox_override("normal", _make_button_style(normal_bg, normal_border, 1))
	button.add_theme_stylebox_override("hover", _make_button_style(
			Color(0.12, 0.085, 0.045, 1.0) if primary else Color(0.07, 0.12, 0.17, 1.0),
			COLOR_ACCENT, 2))
	button.add_theme_stylebox_override("pressed", _make_button_style(
			Color(0.2, 0.11, 0.045, 1.0), COLOR_ACCENT, 2))
	button.add_theme_stylebox_override("focus", _make_button_style(
			Color(0.0, 0.0, 0.0, 0.0), COLOR_CYAN, 2))


func _make_button_style(fill: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.border_width_left = border_width
	style.border_width_top = border_width
	style.border_width_right = border_width
	style.border_width_bottom = border_width
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_right = 4
	style.corner_radius_bottom_left = 4
	style.content_margin_left = 22.0
	style.content_margin_right = 22.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	return style


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/core/Game.tscn")


func _on_controls_toggled(toggled_on: bool) -> void:
	if _controls_panel != null:
		_controls_panel.visible = toggled_on


func _on_quit_pressed() -> void:
	get_tree().quit()
