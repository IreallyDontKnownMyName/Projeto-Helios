extends Control
## Segue a mesma apresentacao na partida de Elias e na chegada ao presente.
signal finished

const SUN := preload("res://assets/art/ui/main_menu/planet_lava_sheet.png")
const SUN_FRAMES := 64
const FRAME_TIME := 0.08
const CARD_DURATION := 8.0
const STORY_THEME_PATH := "res://assets/audio/music/story_theme.wav"
const DEPARTURE := [
	["A ERA DA MALHA HELIO", "A humanidade ergueu cidades em orbita. Para mante-las acesas, cobriu o Sol de coletores."],
	["O APAGAO SOLAR", "A Malha Helio extraiu cada vez mais energia. O Sol se tornou instavel e as colonias comecaram a apagar."],
	["RUMO A ALFA CENTAURI", "Elias Varga parte em busca de uma semente estelar capaz de estabilizar o Sol. Para alcanca-la, tera de cruzar as defesas da estrela."],
]
const RETURN := [
	["UMA SEGUNDA CHANCE", "A extracao destruiu Alfa Centauri. A ressonancia trouxe Elias de volta a Terra, nos nossos dias, antes do futuro que ele conheceu."],
	["O PRIMEIRO APAGAO", "A tempestade pode afetar os transformadores. Sem energia, a UTI, as bombas de agua e a central de alertas ficam em risco."],
	["CINCO ANOS PARA PREPARAR A REDE", "Agora e hora de prevenir. Proteja a rede, economize energia e repare equipamentos para evitar que a crise se repita."],
]

var cards: Array = DEPARTURE
var finish_label := "IR PARA A MISSAO"
var _index := 0
var _time := 0.0
var _elapsed := 0.0
var _done := false
var _sun: Sprite2D
var _title: Label
var _body: Label
var _counter: Label
var _next_button: Button
var _theme: AudioStreamPlayer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_sun = Sprite2D.new()
	_sun.texture = SUN
	_sun.hframes = 8
	_sun.vframes = 8
	_sun.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sun.position = Vector2(640, 211)
	_sun.scale = Vector2(2, 2)
	add_child(_sun)

	var panel := VBoxContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -430
	panel.offset_right = 430
	panel.offset_top = 24
	panel.add_theme_constant_override("separation", 17)
	add_child(panel)
	_counter = _add_label(panel, 10, Color("c9a66d"))
	_title = _add_label(panel, 20, Color("ffcf70"))
	_body = _add_label(panel, 13, Color("f7eee0"))
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size.y = 64
	_body.add_theme_constant_override("line_spacing", 7)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 18)
	panel.add_child(actions)
	_next_button = _add_button(actions, "", _advance)
	_add_button(actions, "PULAR [ESC]", _finish)
	_next_button.grab_focus()
	_update_card()
	_play_theme()


func _process(delta: float) -> void:
	_elapsed += delta
	_time += delta
	_sun.frame = int(_elapsed / FRAME_TIME) % SUN_FRAMES
	if _time >= CARD_DURATION:
		_advance()
	queue_redraw()


func _advance() -> void:
	if _index == cards.size() - 1:
		_finish()
		return
	_index += 1
	_time = 0.0
	_update_card()


func _update_card() -> void:
	_title.text = cards[_index][0]
	_body.text = cards[_index][1]
	_counter.text = "%02d / %02d" % [_index + 1, cards.size()]
	_next_button.text = finish_label if _index == cards.size() - 1 else "CONTINUAR"


func _add_label(parent: Control, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


func _add_button(parent: Control, value: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(230, 42)
	button.add_theme_font_size_override("font_size", 10)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("14121d")
	normal.border_color = Color("946a36")
	normal.set_border_width_all(2)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("30201c")
	button.add_theme_stylebox_override("hover", hover)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color("ffcf70")
	focus.set_border_width_all(2)
	button.add_theme_stylebox_override("focus", focus)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("080813"))
	for i in range(110):
		var x := fmod(float(i * 179 + 13), 997.0) / 997.0 * size.x
		var y := fmod(float(i * 283 + 47), 991.0) / 991.0 * size.y
		var alpha := 0.24 + 0.23 * (0.5 + 0.5 * sin(_elapsed * 1.3 + float(i)))
		var width := 1 + i % 3
		draw_rect(Rect2(int(x), int(y), width, width), Color(0.75, 0.82, 1.0, alpha))
	draw_rect(Rect2((size.x - 860) * 0.5, 367, 860, 2), Color("67482c"))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_finish()
		elif event.keycode == KEY_SPACE:
			get_viewport().set_input_as_handled()
			_advance()


func _finish() -> void:
	if _done:
		return
	_done = true
	set_process(false)
	_stop_theme()
	finished.emit()


## Tema da historia: toca uma vez inteiro e para na hora se a tela for pulada.
func _play_theme() -> void:
	if not ResourceLoader.exists(STORY_THEME_PATH):
		return
	var stream := load(STORY_THEME_PATH) as AudioStream
	if stream == null:
		return
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.call("stop_music")
	_theme = AudioStreamPlayer.new()
	_theme.stream = stream
	_theme.bus = "Music"
	_theme.volume_db = -4.0
	add_child(_theme)
	_theme.play()


func _stop_theme() -> void:
	if _theme != null and is_instance_valid(_theme):
		_theme.stop()


func is_theme_playing() -> bool:
	return _theme != null and is_instance_valid(_theme) and _theme.playing


func _exit_tree() -> void:
	_stop_theme()
