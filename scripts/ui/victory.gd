extends Control
## Tela de vitória placeholder.
##
## Mostra as estatísticas recebidas por setup() e emite as intenções dos botões.

signal retry_requested
signal menu_requested

const COLOR_TEXT := Color(0.91, 0.94, 0.98, 1.0)
const COLOR_ACCENT := Color(1.0, 0.8, 0.46, 1.0)
const COLOR_BORDER := Color(0.34, 0.36, 0.28, 0.9)

@onready var _score_value: Label = get_node_or_null(
		"Center/Card/Margin/Content/StatsPanel/StatsMargin/StatsBox/ScoreRow/ScoreValue") as Label
@onready var _kills_value: Label = get_node_or_null(
		"Center/Card/Margin/Content/StatsPanel/StatsMargin/StatsBox/KillsRow/KillsValue") as Label
@onready var _debrief_label: Label = get_node_or_null("Center/Card/Margin/Content/Debrief") as Label
@onready var _retry_button: Button = get_node_or_null("Center/Card/Margin/Content/RetryButton") as Button
@onready var _menu_button: Button = get_node_or_null("Center/Card/Margin/Content/MenuButton") as Button


func _ready() -> void:
	_style_button(_retry_button, true)
	_style_button(_menu_button, false)
	if _retry_button != null:
		_retry_button.pressed.connect(_on_retry_pressed)
		_retry_button.grab_focus()
	if _menu_button != null:
		_menu_button.pressed.connect(_on_menu_pressed)


func setup(score: int, kills: int, loadout: PackedStringArray = PackedStringArray()) -> void:
	if is_instance_valid(_score_value):
		_score_value.text = str(maxi(score, 0))
	if is_instance_valid(_kills_value):
		_kills_value.text = str(maxi(kills, 0))
	if is_instance_valid(_debrief_label):
		_debrief_label.text = "\n".join(loadout)


func _on_retry_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	retry_requested.emit()


func _on_menu_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	menu_requested.emit()


func _style_button(button: Button, primary: bool) -> void:
	if button == null:
		return
	var normal_bg := Color(0.16, 0.12, 0.045, 0.96) if primary else Color(0.045, 0.07, 0.105, 0.96)
	var normal_border := COLOR_ACCENT if primary else COLOR_BORDER
	var normal_text := Color(1.0, 0.9, 0.68, 1.0) if primary else COLOR_TEXT
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", normal_text)
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.84, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(0.94, 0.82, 0.62, 1.0))
	button.add_theme_color_override("font_focus_color", normal_text)
	button.add_theme_stylebox_override("normal", _make_button_style(normal_bg, normal_border, 1))
	button.add_theme_stylebox_override("hover", _make_button_style(
			Color(0.14, 0.11, 0.045, 1.0) if primary else Color(0.07, 0.12, 0.17, 1.0),
			COLOR_ACCENT, 2))
	button.add_theme_stylebox_override("pressed", _make_button_style(
			Color(0.22, 0.17, 0.06, 1.0), COLOR_ACCENT, 2))
	button.add_theme_stylebox_override("focus", _make_button_style(
			Color(0.0, 0.0, 0.0, 0.0), Color(0.44, 0.87, 0.98, 1.0), 2))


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
