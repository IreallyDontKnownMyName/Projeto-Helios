extends Control
## Escolha da ultimate antes da expedição.

const GAME_PATH := "res://scenes/core/Game.tscn"
const MENU_PATH := "res://scenes/ui/MainMenu.tscn"

const ULTIMATES := {
	"pulse": {
		"name": "Pulso Solar",
		"text": "PULSO SOLAR\nDano em área ao redor da nave e limpeza de projéteis próximos.",
	},
	"beam": {
		"name": "Raio Solar",
		"text": "RAIO SOLAR\nFeixe largo e forte na direção da mira.",
	},
	"shield": {
		"name": "Escudo Solar",
		"text": "ESCUDO SOLAR\nProteção extra temporária aplicada ao escudo.",
	},
}

@onready var _pulse_button: Button = get_node_or_null("Center/Content/Options/PulseButton") as Button
@onready var _beam_button: Button = get_node_or_null("Center/Content/Options/BeamButton") as Button
@onready var _shield_button: Button = get_node_or_null("Center/Content/Options/ShieldButton") as Button
@onready var _back_button: Button = get_node_or_null("Center/Content/BackButton") as Button


func _ready() -> void:
	AudioManager.play_music("menu")
	_style_button(_pulse_button, Color("ffcf5c"))
	_style_button(_beam_button, Color("ff7a59"))
	_style_button(_shield_button, Color("58c8ff"))
	_style_button(_back_button, Color("5f7890"))
	if _pulse_button != null:
		_pulse_button.pressed.connect(_select.bind("pulse"))
		_pulse_button.grab_focus()
	if _beam_button != null:
		_beam_button.pressed.connect(_select.bind("beam"))
	if _shield_button != null:
		_shield_button.pressed.connect(_select.bind("shield"))
	if _back_button != null:
		_back_button.pressed.connect(_back)


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_1:
			_select("pulse")
		KEY_2:
			_select("beam")
		KEY_3:
			_select("shield")
		KEY_ESCAPE:
			_back()


func _select(id: String) -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	GameState.ultimate_id = StringName(id)
	get_tree().change_scene_to_file(GAME_PATH)


func _back() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	get_tree().change_scene_to_file(MENU_PATH)


func _style_button(button: Button, accent: Color) -> void:
	if button == null:
		return
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_color_override("font_color", accent.lightened(0.2))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", accent)
	button.add_theme_color_override("font_focus_color", accent.lightened(0.2))
	button.add_theme_stylebox_override("normal", _make_style(
			Color(0.035, 0.07, 0.11, 0.97), Color(accent, 0.55), 1))
	button.add_theme_stylebox_override("hover", _make_style(
			Color(0.07, 0.12, 0.17, 1.0), accent, 2))
	button.add_theme_stylebox_override("pressed", _make_style(
			Color(0.12, 0.18, 0.23, 1.0), accent.lightened(0.25), 2))
	button.add_theme_stylebox_override("focus", _make_style(
			Color(0.05, 0.09, 0.13, 1.0), Color("ffcf5c"), 2))


func _make_style(fill: Color, border: Color, width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(6)
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 18.0
	style.content_margin_bottom = 18.0
	return style
