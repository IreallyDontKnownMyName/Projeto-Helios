extends Control
## Abertura visual provisória, exibida ao iniciar uma expedição.
signal finished

const CARD_DURATION := 5.4
const CARDS := [
	["O ÚLTIMO AMANHECER", "A humanidade conquistou as estrelas.\nE deixou a conta de energia para o Sol."],
	["A FOME DA CIVILIZAÇÃO", "Cidades, naves, uma malha de coletores...\nA gente chupou o Sol até a luz acabar."],
	["APAGÃO SOLAR", "Sem luz, os mundos começaram a cair.\nO Sol morreu. A conta venceu."],
	["UMA MISSÃO IMPOSSÍVEL", "Elias Varga tem um plano: correr até a estrela\nmais próxima e trazer seu núcleo para casa."],
	["LIGUE OS MOTORES", "Atravesse o inferno, pegue a semente estelar\ne reacenda o Sol. Fácil. Provavelmente."],
]

var _time := 0.0
var _done := false
var _title: Label
var _body: Label
var _counter: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var panel := VBoxContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -430
	panel.offset_right = 430
	panel.offset_top = -30
	panel.offset_bottom = 190
	panel.add_theme_constant_override("separation", 22)
	add_child(panel)
	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 37)
	_title.add_theme_color_override("font_color", Color("ffcf70"))
	panel.add_child(_title)
	_body = Label.new()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_theme_font_size_override("font_size", 25)
	_body.add_theme_color_override("font_color", Color("f7eee0"))
	panel.add_child(_body)
	_counter = Label.new()
	_counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_counter.add_theme_font_size_override("font_size", 15)
	_counter.add_theme_color_override("font_color", Color("c9a66d"))
	panel.add_child(_counter)
	var skip := Button.new()
	skip.text = "PULAR ABERTURA  ››"
	skip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	skip.offset_left = -240
	skip.offset_right = -30
	skip.offset_top = -75
	skip.offset_bottom = -25
	skip.add_theme_font_size_override("font_size", 16)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.06, 0.07, 0.11, 0.84)
	normal.border_color = Color(0.88, 0.65, 0.3, 0.9)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(4)
	skip.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.23, 0.14, 0.08, 0.96)
	skip.add_theme_stylebox_override("hover", hover)
	skip.add_theme_stylebox_override("focus", hover)
	skip.pressed.connect(_finish)
	add_child(skip)
	skip.grab_focus()
	_update_card()

func _process(delta: float) -> void:
	_time += delta
	if _time >= CARD_DURATION * CARDS.size():
		_finish()
		return
	_update_card()
	queue_redraw()

func _update_card() -> void:
	var index := mini(int(_time / CARD_DURATION), CARDS.size() - 1)
	_title.text = CARDS[index][0]
	_body.text = CARDS[index][1]
	_counter.text = "•  ".repeat(index) + "◆" + "  •".repeat(CARDS.size() - index - 1)
	var local_time := fmod(_time, CARD_DURATION)
	var alpha := minf(clampf(local_time / 0.6, 0.0, 1.0), clampf((CARD_DURATION - local_time) / 0.6, 0.0, 1.0))
	_title.modulate.a = alpha
	_body.modulate.a = alpha

func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color("050711"))
	for i in range(110):
		var x := fmod(float(i * 179 + 13), 997.0) / 997.0 * w
		var y := fmod(float(i * 283 + 47), 991.0) / 991.0 * h
		var twinkle := 0.35 + 0.35 * (0.5 + 0.5 * sin(_time * 1.3 + float(i)))
		draw_circle(Vector2(x, y), 1.0 + float(i % 3) * 0.45, Color(0.75, 0.82, 1.0, twinkle))
	var center := Vector2(w * 0.5, h * 0.10)
	var radius := minf(w, h) * 0.18
	for layer in range(8, 0, -1):
		var r := radius * (1.0 + float(layer) * 0.12)
		draw_circle(center, r, Color(1.0, 0.28 + 0.025 * layer, 0.04, 0.012))
	for ray in range(28):
		var angle := TAU * float(ray) / 28.0 + _time * 0.025
		var direction := Vector2.from_angle(angle)
		var length := radius * (1.35 + 0.15 * sin(_time * 1.4 + float(ray)))
		draw_line(center + direction * radius * 0.8, center + direction * length, Color(1.0, 0.5, 0.12, 0.22), 2.0)
	draw_circle(center, radius, Color("8d2c17"))
	draw_circle(center + Vector2(-radius * 0.12, -radius * 0.08), radius * 0.80, Color("d96521"))
	draw_circle(center + Vector2(-radius * 0.22, -radius * 0.18), radius * 0.55, Color("ffb34b"))
	draw_arc(center, radius * 1.15, 0.1, PI - 0.1, 60, Color(1.0, 0.76, 0.36, 0.65), 2.0)
	draw_line(Vector2(w * 0.17, h * 0.43), Vector2(w * 0.83, h * 0.43), Color(1.0, 0.75, 0.38, 0.34), 1.0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]:
			get_viewport().set_input_as_handled()
			_finish()

func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()

