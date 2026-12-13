extends Control
## Tela inicial baseada na arte fornecida pelo autor.

const GAME_PATH := "res://scenes/core/Game.tscn"
const LAVA_FRAMES := 64
const STAR_FRAMES := 66
const FRAME_TIME := 0.08

@onready var _lava_planet: Sprite2D = $LavaPlanet
@onready var _star: Sprite2D = $Star
@onready var _start_button: Button = $IniciarButton
@onready var _settings_button: Button = $ConfiguracoesButton
@onready var _quit_button: Button = $SairButton
@onready var _settings_panel: Control = $SettingsPanel
@onready var _close_settings_button: Button = $SettingsPanel/Center/Card/Margin/Content/CloseButton
@onready var _fullscreen_toggle: CheckButton = $SettingsPanel/Center/Card/Margin/Content/FullscreenToggle

var _elapsed: float = 0.0


func _ready() -> void:
	_start_button.pressed.connect(_on_start_pressed)
	_settings_button.pressed.connect(_on_settings_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)
	_close_settings_button.pressed.connect(_on_close_settings_pressed)
	_fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)
	for button in [_start_button, _settings_button, _quit_button]:
		button.mouse_entered.connect(button.grab_focus)
	_style_hit_button(_start_button)
	_style_hit_button(_settings_button)
	_style_hit_button(_quit_button)
	_style_dialog_button(_close_settings_button)
	_settings_panel.visible = false
	_start_button.grab_focus()
	queue_redraw()


func _process(delta: float) -> void:
	_elapsed += delta
	if is_instance_valid(_lava_planet):
		_lava_planet.frame = int(_elapsed / FRAME_TIME) % LAVA_FRAMES
	if is_instance_valid(_star):
		_star.frame = int(_elapsed / FRAME_TIME) % STAR_FRAMES


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _settings_panel.visible:
		_on_close_settings_pressed()
		get_viewport().set_input_as_handled()


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file(GAME_PATH)


func _on_settings_pressed() -> void:
	_settings_panel.visible = true
	var fullscreen := get_window().mode == Window.MODE_FULLSCREEN
	_fullscreen_toggle.set_pressed_no_signal(fullscreen)
	_close_settings_button.grab_focus()


func _on_close_settings_pressed() -> void:
	_settings_panel.visible = false
	_settings_button.grab_focus()


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_fullscreen_toggled(pressed: bool) -> void:
	get_window().mode = Window.MODE_FULLSCREEN if pressed else Window.MODE_WINDOWED


func _style_hit_button(button: Button) -> void:
	var transparent := StyleBoxEmpty.new()
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(1.0, 0.9, 0.25, 0.07)
	hover.border_color = Color(1.0, 0.9, 0.35, 0.75)
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(3)
	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color(1.0, 0.78, 0.18, 0.14)
	pressed.border_color = Color(1.0, 0.9, 0.4, 0.9)
	pressed.set_border_width_all(1)
	pressed.set_corner_radius_all(3)
	for state in ["normal", "disabled"]:
		button.add_theme_stylebox_override(state, transparent)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color.TRANSPARENT)


func _style_dialog_button(button: Button) -> void:
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_color_override("font_color", Color(1.0, 0.9, 0.62))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color(1.0, 0.78, 0.3))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.03, 0.06, 0.09, 0.97)
	normal.border_color = Color(0.85, 0.7, 0.3, 0.7)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(4)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.08, 0.12, 0.16, 1.0)
	hover.border_color = Color(1.0, 0.9, 0.45, 1.0)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.12, 0.16, 0.2, 1.0)
	pressed.border_color = Color(1.0, 0.78, 0.3, 1.0)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_stylebox_override("pressed", pressed)
