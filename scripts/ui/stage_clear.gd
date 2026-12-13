extends Control
## Tela de estágio concluído da fundação.
##
## O Game chama setup() ao terminar um estágio e escuta continue_requested.

signal continue_requested

const COLOR_ACCENT := Color(0.44, 0.87, 0.98, 1.0)

@onready var _stage_label: Label = get_node_or_null("Center/Card/Margin/Content/StageLabel") as Label
@onready var _continue_button: Button = get_node_or_null("Center/Card/Margin/Content/ContinueButton") as Button


func _ready() -> void:
	_style_button(_continue_button)
	if _continue_button != null:
		_continue_button.pressed.connect(_on_continue_pressed)
		_continue_button.grab_focus()


func setup(stage_number: int, stage_name: String) -> void:
	if not is_instance_valid(_stage_label):
		return
	if stage_name.is_empty():
		_stage_label.text = "ESTÁGIO %d" % stage_number
	else:
		_stage_label.text = "ESTÁGIO %d — %s" % [stage_number, stage_name]


func _on_continue_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	continue_requested.emit()


func _style_button(button: Button) -> void:
	if button == null:
		return
	button.add_theme_font_size_override("font_size", 21)
	button.add_theme_color_override("font_color", Color(0.82, 0.97, 1.0, 1.0))
	button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(0.66, 0.9, 1.0, 1.0))
	button.add_theme_color_override("font_focus_color", Color(0.82, 0.97, 1.0, 1.0))
	button.add_theme_stylebox_override("normal", _make_button_style(
			Color(0.035, 0.11, 0.15, 0.96), COLOR_ACCENT, 1))
	button.add_theme_stylebox_override("hover", _make_button_style(
			Color(0.055, 0.17, 0.22, 1.0), COLOR_ACCENT, 2))
	button.add_theme_stylebox_override("pressed", _make_button_style(
			Color(0.08, 0.22, 0.28, 1.0), COLOR_ACCENT, 2))
	button.add_theme_stylebox_override("focus", _make_button_style(
			Color(0.0, 0.0, 0.0, 0.0), Color(1.0, 0.82, 0.48, 1.0), 2))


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
