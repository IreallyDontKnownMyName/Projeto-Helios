extends Control
## Tela inicial baseada na arte fornecida pelo autor.

const INTRO := preload("res://scripts/ui/intro.gd")
const GAME_PATH := "res://scenes/ui/UltimateSelect.tscn"
const MESSENGER_PATH := "res://scenes/messenger/Messenger.tscn"
const LAVA_FRAMES := 64
const STAR_FRAMES := 66
const FRAME_TIME := 0.08

@onready var _lava_planet: Sprite2D = $LavaPlanet
@onready var _star: Sprite2D = $Star
@onready var _start_button: Button = $IniciarButton
@onready var _settings_button: Button = $ConfiguracoesButton
@onready var _quit_button: Button = $SairButton
@onready var _tutorial_button: Button = $TutorialButton
@onready var _messenger_button: Button = $MessengerButton
@onready var _tutorial_panel: Control = $TutorialPanel
@onready var _close_tutorial_button: Button = $TutorialPanel/Center/Card/Margin/Content/CloseButton
@onready var _settings_panel: Control = $SettingsPanel
@onready var _close_settings_button: Button = $SettingsPanel/Center/Card/Margin/Content/CloseButton
@onready var _fullscreen_toggle: CheckButton = $SettingsPanel/Center/Card/Margin/Content/OptionsRow/FullscreenToggle
@onready var _reset_button: Button = $SettingsPanel/Center/Card/Margin/Content/OptionsRow/ResetButton
@onready var _master_slider: HSlider = $SettingsPanel/Center/Card/Margin/Content/AudioGrid/MasterSlider
@onready var _music_slider: HSlider = $SettingsPanel/Center/Card/Margin/Content/AudioGrid/MusicSlider
@onready var _sfx_slider: HSlider = $SettingsPanel/Center/Card/Margin/Content/AudioGrid/SfxSlider
@onready var _volume_readout: Label = $SettingsPanel/Center/Card/Margin/Content/VolumeReadout
@onready var _legacy_label: Label = $SettingsPanel/Center/Card/Margin/Content/LegacyLabel

var _elapsed: float = 0.0
var _reset_armed: bool = false


func _ready() -> void:
	_start_button.pressed.connect(_on_start_pressed)
	_settings_button.pressed.connect(_on_settings_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)
	_tutorial_button.pressed.connect(_on_tutorial_pressed)
	_messenger_button.pressed.connect(_on_messenger_pressed)
	_close_tutorial_button.pressed.connect(_on_close_tutorial_pressed)
	_close_settings_button.pressed.connect(_on_close_settings_pressed)
	_fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)
	_reset_button.pressed.connect(_on_reset_pressed)
	_master_slider.value_changed.connect(_on_volume_changed.bind("master"))
	_music_slider.value_changed.connect(_on_volume_changed.bind("music"))
	_sfx_slider.value_changed.connect(_on_volume_changed.bind("sfx"))
	for button in [_start_button, _settings_button, _quit_button]:
		button.mouse_entered.connect(button.grab_focus)
	_style_hit_button(_start_button)
	_style_hit_button(_settings_button)
	_style_hit_button(_quit_button)
	_style_dialog_button(_tutorial_button)
	_style_dialog_button(_messenger_button)
	_style_dialog_button(_close_tutorial_button)
	_style_dialog_button(_close_settings_button)
	_style_dialog_button(_reset_button)
	_settings_panel.visible = false
	_start_button.grab_focus()
	_refresh_settings()
	AudioManager.play_music("menu")
	queue_redraw()


func _process(delta: float) -> void:
	_elapsed += delta
	if is_instance_valid(_lava_planet):
		_lava_planet.frame = int(_elapsed / FRAME_TIME) % LAVA_FRAMES
	if is_instance_valid(_star):
		_star.frame = int(_elapsed / FRAME_TIME) % STAR_FRAMES


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _tutorial_panel.visible:
		_on_close_tutorial_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel") and _settings_panel.visible:
		_on_close_settings_pressed()
		get_viewport().set_input_as_handled()


func _on_tutorial_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	_tutorial_panel.visible = true
	_close_tutorial_button.grab_focus()


func _on_messenger_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	get_tree().change_scene_to_file(MESSENGER_PATH)


func _on_close_tutorial_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	_tutorial_panel.visible = false
	_tutorial_button.grab_focus()


func _on_start_pressed() -> void:
	if _start_button.disabled:
		return
	AudioManager.play_sfx("ui_click", -8.0)
	for child in get_children():
		if child is Button:
			child.disabled = true
	var intro := INTRO.new()
	intro.finished.connect(_on_intro_finished, CONNECT_ONE_SHOT)
	add_child(intro)


func _on_intro_finished() -> void:
	get_tree().change_scene_to_file(GAME_PATH)


func _on_settings_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	_refresh_settings()
	_settings_panel.visible = true
	var fullscreen := get_window().mode == Window.MODE_FULLSCREEN
	_fullscreen_toggle.set_pressed_no_signal(fullscreen)
	_close_settings_button.grab_focus()


func _on_close_settings_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	_settings_panel.visible = false
	_reset_armed = false
	_reset_button.text = "Apagar progresso permanente"
	_settings_button.grab_focus()


func _on_quit_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	AudioManager.shutdown()
	get_tree().quit()


func _on_fullscreen_toggled(pressed: bool) -> void:
	get_window().mode = Window.MODE_FULLSCREEN if pressed else Window.MODE_WINDOWED
	AudioManager.play_sfx("ui_click", -8.0)


func _on_volume_changed(value: float, bus: String) -> void:
	AudioManager.set_bus_volume(bus, value / 100.0)
	_update_volume_readout()


func _on_reset_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	if not _reset_armed:
		_reset_armed = true
		_reset_button.text = "Confirmar: apagar legado"
		get_tree().create_timer(3.0).timeout.connect(_disarm_reset)
		return
	SaveData.reset_progress()
	_reset_armed = false
	_reset_button.text = "Apagar progresso permanente"
	_refresh_legacy()


func _disarm_reset() -> void:
	if not _reset_armed:
		return
	_reset_armed = false
	_reset_button.text = "Apagar progresso permanente"


func _refresh_settings() -> void:
	for pair in [
		[_master_slider, "master"],
		[_music_slider, "music"],
		[_sfx_slider, "sfx"],
	]:
		var slider: HSlider = pair[0]
		var bus: String = pair[1]
		slider.set_block_signals(true)
		slider.value = AudioManager.get_bus_volume(bus) * 100.0
		slider.set_block_signals(false)
	_update_volume_readout()
	_refresh_legacy()


func _refresh_legacy() -> void:
	var summary := SaveData.permanent_summary()
	_legacy_label.text = "\n".join(summary)


func _update_volume_readout() -> void:
	_volume_readout.text = "Geral %d%%  ·  Música %d%%  ·  Efeitos %d%%" % [
		roundi(_master_slider.value),
		roundi(_music_slider.value),
		roundi(_sfx_slider.value),
	]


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
	button.add_theme_font_size_override("font_size", 11)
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
