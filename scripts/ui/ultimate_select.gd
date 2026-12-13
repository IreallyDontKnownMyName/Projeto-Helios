extends Control
## Escolha da ultimate antes da expedição.

const GAME_PATH := "res://scenes/core/Game.tscn"
const MENU_PATH := "res://scenes/ui/MainMenu.tscn"

const ICON_PATH := "res://assets/placeholders/items/%s.svg"


@onready var _pulse_button: Button = get_node_or_null("Center/Content/Options/PulseButton") as Button
@onready var _beam_button: Button = get_node_or_null("Center/Content/Options/BeamButton") as Button
@onready var _shield_button: Button = get_node_or_null("Center/Content/Options/ShieldButton") as Button
@onready var _back_button: Button = get_node_or_null("Center/Content/BackButton") as Button


func _ready() -> void:
	AudioManager.play_music("menu")
	_setup_choice(_pulse_button, "pulse", "Pulso Solar", "Causa dano ao redor da nave e dissipa projéteis.", "weapon_containment_ring", Color("ffcf5c"), "1")
	_setup_choice(_beam_button, "beam", "Raio Solar", "Dispara um feixe forte na direção da mira.", "weapon_laser_lance", Color("ff7a59"), "2")
	_setup_choice(_shield_button, "shield", "Escudo Solar", "Reforça o escudo por um breve período.", "powerup_shield", Color("58c8ff"), "3")
	_pulse_button.grab_focus()
	_style_button(_back_button, Color("5f7890"))
	_back_button.pressed.connect(_back)


func _setup_choice(button: Button, id: String, title: String, body: String, icon: String, color: Color, key: String) -> void:
	button.setup(title, "", body, ICON_PATH % icon, color, key)
	button.pressed.connect(_select.bind(id))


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
	button.add_theme_font_size_override("font_size", 13)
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
			Color.TRANSPARENT, Color("ffcf5c"), 2))


func _make_style(fill: Color, border: Color, width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(0)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style
