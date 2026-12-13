extends Control
## Menu de pausa placeholder.
##
## Não altera get_tree().paused: a cena apenas expõe open()/close() e emite
## sinais para o Game decidir o fluxo.

signal resume_requested
signal restart_requested
signal menu_requested

const COLOR_TEXT := Color(0.91, 0.94, 0.98, 1.0)
const COLOR_ACCENT := Color(1.0, 0.62, 0.25, 1.0)
const COLOR_CYAN := Color(0.44, 0.87, 0.98, 1.0)
const COLOR_BORDER := Color(0.24, 0.38, 0.5, 0.9)

@onready var _continue_button: Button = get_node_or_null("Center/Card/Margin/Content/ContinueButton") as Button
@onready var _restart_button: Button = get_node_or_null("Center/Card/Margin/Content/RestartButton") as Button
@onready var _menu_button: Button = get_node_or_null("Center/Card/Margin/Content/MenuButton") as Button


func _ready() -> void:
	_style_button(_continue_button, true)
	_style_button(_restart_button, false)
	_style_button(_menu_button, false)
	if _continue_button != null:
		_continue_button.pressed.connect(_on_continue_pressed)
	if _restart_button != null:
		_restart_button.pressed.connect(_on_restart_pressed)
	if _menu_button != null:
		_menu_button.pressed.connect(_on_menu_pressed)


func open() -> void:
	visible = true
	if is_instance_valid(_continue_button) and _continue_button.is_inside_tree():
		_continue_button.grab_focus()


func close() -> void:
	visible = false


func _on_continue_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	resume_requested.emit()


func _on_restart_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	restart_requested.emit()


func _on_menu_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	menu_requested.emit()


func _style_button(button: Button, primary: bool) -> void:
	if button == null:
		return
	var normal_bg := Color(0.16, 0.085, 0.035, 0.96) if primary else Color(0.045, 0.07, 0.105, 0.96)
	var normal_border := COLOR_ACCENT if primary else COLOR_BORDER
	var normal_text := Color(1.0, 0.87, 0.7, 1.0) if primary else COLOR_TEXT
	button.add_theme_font_size_override("font_size", 14)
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
