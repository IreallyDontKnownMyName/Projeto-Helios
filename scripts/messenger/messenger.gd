extends Control
## Cena de entrada dimensionada para um mapa lógico de 640 x 360.
signal menu_requested

const Manager := preload("res://scripts/messenger/mission_manager.gd")
const Interactable := preload("res://scenes/messenger/Interactable.tscn")
const Briefings := preload("res://scripts/messenger/briefings.gd")
const DistrictMap := preload("res://scripts/messenger/district_map.gd")
const PixelStyle := preload("res://scripts/messenger/pixel_style.gd")
const Pilot := preload("res://scripts/messenger/pilot.gd")
const SPEED := 145.0
const AREA_NAMES := {"plaza": "Praça central", "observatory": "Observatório", "district": "Bairro e escola", "station": "Subestação"}
const PORTALS := {
	"plaza": [["observatory", Vector2(77, 285)], ["district", Vector2(548, 285)], ["station", Vector2(320, 326)]],
	"observatory": [["plaza", Vector2(570, 285)]],
	"district": [["plaza", Vector2(70, 285)]],
	"station": [["plaza", Vector2(320, 105)]],
}

var manager: Node
var view: SubViewport
var world: Node2D
var pilot: Pilot
var markers: Array[Node2D] = []
var nearest: Node2D
var dialogue: PanelContainer
var dialogue_title: Label
var dialogue_body: Label
var dialogue_buttons: VBoxContainer
var hud: Label
var objective: Label
var hint: Label
var ended := false
var pending_ending := false
var selection_feedback := ""
var area := "plaza"
var _transitioning := false
var _leaving := false
var _fade: ColorRect
var _area_label: Label
var _minimap: Control
var _quiz_id := ""
var _question_index := 0
var _completed_briefings: Dictionary = {}
var _menu_button: Button
var _interaction_prompt: PanelContainer

const ITEMS := {
	"plaza": [
		["scientist", "DRA. NARA", true, Vector2(100, 110)],
		["student", "LIA", true, Vector2(313, 110)],
		["engineer", "JOANA", true, Vector2(451, 122)],
	],
	"observatory": [
		["sensor_sun", "SOL", false, Vector2(110, 193)],
		["sensor_wind", "VENTO SOLAR", false, Vector2(260, 260)],
		["sensor_earth", "CAMPO TERRESTRE", false, Vector2(420, 193)],
		["forecast", "ANALISAR DADOS", true, Vector2(280, 114)],
	],
	"district": [
		["school", "ESCOLA", true, Vector2(179, 154)],
		["homes", "MORADIAS", true, Vector2(436, 154)],
		["station", "CENTRAL DE AVISOS", true, Vector2(342, 288)],
		["safety", "SIMULADO DA ESCOLA", true, Vector2(180, 236)],
		["broadcast", "RÁDIO DO BAIRRO", true, Vector2(505, 245)],
	],
	"station": [
		["energy", "DISTRIBUIR RESERVAS", true, Vector2(320, 213)],
		["grid", "BANCO DE TESTES", true, Vector2(490, 267)],
		["hospital", "HOSPITAL", false, Vector2(126, 248)],
		["water", "ESTAÇÃO DE ÁGUA", false, Vector2(287, 298)],
	],
}
const FACILITIES := [
	["hospital", "Hospital"],
	["water", "Abastecimento de água"],
	["comms", "Comunicação de emergência"],
	["shopping", "Shopping"],
	["billboard", "Painel publicitário"],
]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	manager = Manager.new()
	add_child(manager)
	manager.changed.connect(_refresh)
	manager.storm_ready.connect(_on_storm_ready)

	var container := SubViewportContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	container.stretch_shrink = 2
	container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(container)
	view = SubViewport.new()
	view.size = Vector2i(640, 360)
	view.snap_2d_transforms_to_pixel = true
	view.snap_2d_vertices_to_pixel = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(view)
	world = Node2D.new()
	world.set_script(preload("res://scripts/messenger/world.gd"))
	view.add_child(world)

	pilot = Pilot.new()
	pilot.position = Vector2(320, 205)
	world.add_child(pilot)
	_build_interface()
	_load_area("plaza", Vector2(320, 205))
	_show_dialogue("O MENSAGEIRO DO FUTURO", "Elias acorda na Terra do presente. O rádio da praça anuncia atividade solar intensa. Fale com Nara, Lia e Joana. Use o minimapa para seguir pelas rotas do observatório, do bairro e da subestação.", [
		["Sair para a praça", _close_dialogue],
	])
	AudioManager.play_music("victory")


func _process(delta: float) -> void:
	if dialogue.visible or ended or _transitioning:
		return
	var direction := Vector2(
		float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	var before := pilot.position
	pilot.position = (before + direction.normalized() * SPEED * delta).clamp(Vector2(18, 76), Vector2(622, 336))
	pilot.update_motion(pilot.position - before, delta)
	_minimap.set_player_position(pilot.position)
	var closest: Node2D = null
	var distance := 34.0
	for marker in markers:
		var candidate: float = pilot.position.distance_to(marker.position)
		if candidate < distance:
			closest = marker
			distance = candidate
	if closest != nearest:
		nearest = closest
		for marker in markers:
			marker.nearest = marker == nearest
			marker.queue_redraw()
		_update_hint()


func _update_hint() -> void:
	_interaction_prompt.visible = nearest != null and not dialogue.visible
	if nearest == null:
		return
	hint.text = "E  ·  " + nearest.label
	if nearest.active:
		hint.text += "  OK"


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_request_menu()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E and not dialogue.visible and nearest != null and not ended and not _transitioning:
			_interact(nearest.item_id)
			get_viewport().set_input_as_handled()


func _interact(id: String) -> void:
	if id.begins_with("route:"):
		_travel(id.trim_prefix("route:"))
		return
	if Briefings.BRIEFINGS.has(id):
		_start_briefing(id)
		return
	match id:
		"scientist":
			_scientist()
		"student":
			_student()
		"engineer":
			_engineer()
		"sensor_sun", "sensor_wind", "sensor_earth":
			_sensor(id)
		"school", "homes", "station":
			_alert(id)
		"energy":
			_engineer()
		"hospital":
			_show_dialogue("A RESERVA DO HOSPITAL", "Geradores e baterias têm autonomia limitada. A equipe prioriza equipamentos vitais e mantém um plano para transferir pacientes, se for necessário.", [["Voltar", _close_dialogue]])
		"water":
			_show_dialogue("QUANDO A BOMBA PARA", "A reserva de água dá tempo para agir. Quando bombas ficam sem energia, alguns bairros podem perder o abastecimento antes de outros.", [["Voltar", _close_dialogue]])


func _load_area(next_area: String, spawn: Vector2) -> void:
	for marker in markers:
		world.remove_child(marker)
		marker.queue_free()
	markers.clear()
	nearest = null
	area = next_area
	world.area = area
	world.queue_redraw()
	for item in ITEMS[area]:
		_add_marker(item)
	for portal in PORTALS[area]:
		_add_marker(["route:" + portal[0], AREA_NAMES[portal[0]].to_upper(), true, portal[1]])
	pilot.position = spawn
	_area_label.text = AREA_NAMES[area].to_upper()
	_minimap.set_area(area)
	_minimap.set_player_position(spawn)
	_refresh()


func _add_marker(item: Array) -> void:
	var marker := Interactable.instantiate()
	world.add_child(marker)
	marker.setup(item[0], item[1], item[2], item[3])
	markers.append(marker)


func _travel(destination: String) -> void:
	if _transitioning or not AREA_NAMES.has(destination):
		return
	_transitioning = true
	pilot.stop()
	var spawn := Vector2(320, 205)
	for portal in PORTALS[destination]:
		if portal[0] == area:
			var point: Vector2 = portal[1]
			spawn = point.move_toward(Vector2(320, 200), 43.0)
			break
	AudioManager.play_sfx("ui_click", -11.0)
	var transition := create_tween()
	transition.tween_property(_fade, "color:a", 1.0, 0.17)
	transition.tween_callback(_load_area.bind(destination, spawn))
	transition.tween_property(_fade, "color:a", 0.0, 0.24)
	transition.finished.connect(func() -> void: _transitioning = false)


func _start_briefing(id: String) -> void:
	if id == "forecast" and not manager.done.detect:
		_show_dialogue("TERMINAL SEM DADOS", "Ative os três instrumentos do observatório. A análise usa as medições do Sol, do vento solar e do campo terrestre.", [["Voltar ao mapa", _close_dialogue]])
		return
	if id == "broadcast" and not manager.done.communicate:
		_show_dialogue("RÁDIO DO BAIRRO", "Entregue os avisos à escola, às moradias e à central antes de testar a comunicação de emergência.", [["Voltar ao mapa", _close_dialogue]])
		return
	_quiz_id = id
	_question_index = 0
	_show_question()


func _show_question() -> void:
	var briefing: Array = Briefings.BRIEFINGS[_quiz_id]
	var questions: Array = briefing[1]
	var question: Array = questions[_question_index]
	var choices: Array = []
	for index in question[1].size():
		choices.append([question[1][index], _answer.bind(index)])
	choices.append(["Voltar ao mapa", _close_dialogue])
	var title := "%s  ·  %d/%d" % [briefing[0], _question_index + 1, questions.size()]
	_show_dialogue(title, question[0], choices)


func _answer(choice: int) -> void:
	var questions: Array = Briefings.BRIEFINGS[_quiz_id][1]
	var question: Array = questions[_question_index]
	if choice != int(question[2]):
		_show_dialogue("REVEJA A DECISÃO", question[3], [["Tentar de novo", _show_question], ["Voltar ao mapa", _close_dialogue]])
		return
	_question_index += 1
	var next := _show_question if _question_index < questions.size() else _finish_briefing
	_show_dialogue("BOA DECISÃO", question[3], [["Continuar", next]])


func _finish_briefing() -> void:
	_completed_briefings[_quiz_id] = true
	_refresh()
	_check_ready()
	_show_dialogue("EXERCÍCIO CONCLUÍDO", "A equipe registrou suas decisões. Confira no painel o que ainda falta antes da tempestade.", [["Continuar", _close_dialogue]])


func _scientist() -> void:
	if manager.done.detect:
		_show_dialogue("DRA. NARA", "Os instrumentos já registram a atividade solar, o vento solar e o campo magnético. O alerta ajuda a cidade a agir antes da tempestade.", [["Entendi", _close_dialogue]])
		return
	manager.start_mission("detect")
	_show_dialogue("DRA. NARA", "Uma tempestade geomagnética pode ocorrer quando material e campos magnéticos vindos do Sol perturbam o campo da Terra. Correntes induzidas podem afetar a rede elétrica.", [
		["Como podemos nos preparar?", _scientist_instructions],
	])


func _scientist_instructions() -> void:
	_show_dialogue("DRA. NARA", "Siga pela saída oeste para o observatório. Ative os instrumentos do Sol, do vento solar e do campo terrestre. Depois, use o terminal para interpretar os dados.", [["Vou investigar", _close_dialogue]])


func _student() -> void:
	if manager.done.communicate:
		_show_dialogue("LIA", "A escola, as famílias e a central receberam o alerta. Professores e moradores podem repassar orientações.", [["Entendi", _close_dialogue]])
		return
	manager.start_mission("communicate")
	_show_dialogue("LIA", "Se o Sol causar uma tempestade, significa que toda a cidade vai ficar sem energia?", [
		["Toda tempestade causa apagão", _student_wrong],
		["Depende da tempestade e da rede", _student_right],
	])


func _student_wrong() -> void:
	_show_dialogue("LIA", "Não necessariamente. O impacto depende da intensidade da tempestade e da vulnerabilidade da rede. Precisamos explicar o risco sem causar pânico.", [["Continuar", _student_alerts]])


func _student_right() -> void:
	_show_dialogue("LIA", "Isso! Nem toda tempestade causa apagão. Entender o risco ajuda professores, famílias e autoridades a planejar.", [["Continuar", _student_alerts]])


func _student_alerts() -> void:
	_show_dialogue("LIA", "Siga pela saída leste para o bairro. Leve o alerta à escola, às moradias e à central. Faça também os exercícios do rádio e da escola para preparar quem vai receber os avisos.", [["Vou avisar", _close_dialogue]])


func _engineer() -> void:
	if manager.done.prevent:
		_show_dialogue("JOANA", "As equipes testaram a energia de reserva para hospital, água e comunicação. A prefeitura pode coordenar a resposta.", [["Entendi", _close_dialogue]])
		return
	manager.start_mission("prevent")
	if area != "station":
		_show_dialogue("JOANA · INFRAESTRUTURA", "Temos três unidades de energia de reserva. Siga pela saída sul para decidir o que proteger e testar seu plano na subestação.", [["Ir à subestação", _close_dialogue]])
		return
	_energy_screen()


func _sensor(id: String) -> void:
	if not manager.started.detect:
		_show_dialogue("INSTRUMENTO", "Converse primeiro com a cientista para aprender a interpretar as medições.", [["Entendi", _close_dialogue]])
		return
	var activated: bool = manager.activate_instrument(id)
	if not activated:
		_show_dialogue("INSTRUMENTO", "Este instrumento já está ativo.", [["Continuar", _close_dialogue]])
		return
	var observations := {
		"sensor_sun": "A câmera registrou uma nuvem de material saindo do Sol.",
		"sensor_wind": "A sonda acompanha partículas e o campo magnético que chegam da direção do Sol.",
		"sensor_earth": "O magnetômetro acompanha alterações no campo magnético terrestre.",
	}
	var text := "%s  Medições: %d/3." % [observations[id], manager.instruments.size()]
	if manager.done.detect:
		text += " Com os três dados, use o terminal para avaliar o alerta."
	_show_dialogue("MONITORAMENTO", text, [["Continuar", _close_dialogue]])


func _alert(id: String) -> void:
	if not manager.started.communicate:
		_show_dialogue("AVISO", "Converse primeiro com o estudante para combinar como informar a cidade.", [["Entendi", _close_dialogue]])
		return
	if not manager.distribute_alert(id):
		_show_dialogue("AVISO", "Este local já recebeu o alerta.", [["Continuar", _close_dialogue]])
		return
	var messages := {
		"school": "A escola combina um ponto de encontro e mantém a turma com os professores. Sem semáforos, a travessia pode demorar.",
		"homes": "As famílias anotam contatos e conferem água e lanternas. Se as bombas pararem, nem todos os bairros terão a mesma reserva.",
		"station": "A central prepara avisos no rádio e em murais da cidade. Uma conexão instável não pode deixar parte do bairro sem informação.",
	}
	_show_dialogue("ALERTA DISTRIBUÍDO", messages[id] + "  Avisos: %d/3." % manager.alerts.size(), [["Continuar", _close_dialogue]])


func _energy_screen() -> void:
	var choices: Array = []
	for facility in FACILITIES:
		var id: String = facility[0]
		var prefix := "[X] " if manager.energy.has(id) else "[ ] "
		choices.append([prefix + facility[1], _toggle_energy.bind(id)])
	choices.append(["Confirmar distribuição", _confirm_energy])
	choices.append(["Voltar", _close_dialogue])
	var text := "Energia distribuída: %d/3. Selecione para adicionar ou retirar." % manager.energy.size()
	if selection_feedback != "":
		text += "\n" + selection_feedback
	_show_dialogue("ENERGIA DE EMERGÊNCIA", text, choices)


func _toggle_energy(id: String) -> void:
	selection_feedback = ""
	if not manager.toggle_energy(id):
		selection_feedback = "Limite de 3 unidades. Retire uma escolha para trocar."
	_energy_screen()


func _confirm_energy() -> void:
	if manager.energy.size() != 3:
		selection_feedback = "Escolha três instalações antes de confirmar."
		_energy_screen()
		return
	if manager.validate_energy():
		selection_feedback = ""
		_show_dialogue("PLANO APROVADO", "Hospital, água e comunicação protegem vidas e coordenam a resposta. As equipes deixaram a energia de reserva pronta.", [["Continuar", _close_dialogue]])
	else:
		selection_feedback = "Priorize hospital, água e comunicação. Retire uma escolha e tente novamente."
		_energy_screen()


func _on_storm_ready() -> void:
	_check_ready()


func _check_ready() -> void:
	pending_ending = manager.preparation() == 100 and _completed_briefings.size() == Briefings.BRIEFINGS.size()


func _close_dialogue() -> void:
	dialogue.hide()
	_minimap.show()
	_update_hint()
	if pending_ending:
		pending_ending = false
		_end_story()


func _end_story() -> void:
	ended = true
	world.storm = true
	world.queue_redraw()
	AudioManager.play_sfx("boss_warning", -9.0, 0.0)
	_show_dialogue("A REDE CAIU", "Os letreiros apagam. A reserva sustenta os equipamentos prioritários do hospital e a estação mantém o bombeamento essencial. Na central, Lia ouve a primeira atualização pelo rádio.", [["Ouvir o boletim", _show_recovery]])


func _show_recovery() -> void:
	_show_dialogue("O BAIRRO AINDA PRECISA DE AJUDA", "Lia avisa que a praça voltou a ter energia, mas algumas ruas continuam no escuro. Joana mantém a equipe de emergência de prontidão até verificar os serviços de cada bairro.", [["Continuar", _final_message]])


func _final_message() -> void:
	_show_dialogue("PREPARAR PARA PROTEGER", "“Não podemos controlar o Sol. Mas podemos controlar o quanto estamos preparados para ele.”\n\nA morte do Sol na primeira parte é ficção. Tempestades geomagnéticas e seus possíveis impactos tecnológicos são reais.", [["Menu principal", _request_menu]])


func _request_menu() -> void:
	if _leaving:
		return
	_leaving = true
	if get_signal_connection_list("menu_requested").is_empty():
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
	else:
		menu_requested.emit()


func _refresh() -> void:
	if hud == null:
		return
	hud.text = "OPERAÇÃO APAGÃO"
	objective.text = "MEDIÇÕES %d/3   AVISOS %d/3   RESERVA %s   EXERCÍCIOS %d/4" % [manager.instruments.size(), manager.alerts.size(), "OK" if manager.done.prevent else "0/1", _completed_briefings.size()]
	for marker in markers:
		marker.active = manager.instruments.has(marker.item_id) or manager.alerts.has(marker.item_id) \
			or _completed_briefings.has(marker.item_id) or (marker.item_id == "energy" and manager.done.prevent)
		marker.queue_redraw()
	_update_hint()


func _build_interface() -> void:
	var layer := CanvasLayer.new()
	view.add_child(layer)
	var top := ColorRect.new()
	top.position = Vector2.ZERO
	top.size = Vector2(640, 58)
	top.color = Color("101b2b")
	layer.add_child(top)
	_area_label = _make_label("", 8, Color("88dedc"))
	_area_label.position = Vector2(14, 25)
	layer.add_child(_area_label)
	hud = _make_label("OPERAÇÃO APAGÃO", PixelStyle.TEXT_SIZE, Color("ffe396"))
	hud.position = Vector2(14, 8)
	hud.size = Vector2(270, 16)
	layer.add_child(hud)
	objective = _make_label("", 8, Color("a8d8e7"))
	objective.position = Vector2(14, 42)
	objective.size = Vector2(610, 15)
	layer.add_child(objective)
	_menu_button = Button.new()
	_menu_button.text = "MENU"
	_menu_button.tooltip_text = "Voltar à tela inicial"
	_menu_button.position = Vector2(520, 5)
	PixelStyle.style_button(_menu_button)
	_menu_button.custom_minimum_size = Vector2(106, 24)
	_menu_button.pressed.connect(_request_menu)
	layer.add_child(_menu_button)
	_menu_button.reset_size.call_deferred()
	_minimap = DistrictMap.new()
	_minimap.position = Vector2(485, 64)
	_minimap.size = Vector2(146, 100)
	layer.add_child(_minimap)
	_interaction_prompt = PanelContainer.new()
	_interaction_prompt.position = Vector2(165, 337)
	_interaction_prompt.size = Vector2(310, 18)
	_interaction_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hint_style := StyleBoxFlat.new()
	hint_style.bg_color = Color("102135")
	hint_style.border_color = PixelStyle.TEAL
	hint_style.set_border_width_all(1)
	hint_style.anti_aliasing = false
	_interaction_prompt.add_theme_stylebox_override("panel", hint_style)
	hint = _make_label("", PixelStyle.TEXT_SIZE, Color("fff2bd"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interaction_prompt.add_child(hint)
	layer.add_child(_interaction_prompt)
	_interaction_prompt.hide()

	dialogue = PanelContainer.new()
	dialogue.position = Vector2(55, 65)
	dialogue.custom_minimum_size = Vector2(530, 90)
	dialogue.size = Vector2(530, 270)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.045, 0.075, 0.12, 0.98)
	style.border_color = Color("f3c66b")
	style.set_border_width_all(2)
	style.anti_aliasing = false
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	dialogue.add_theme_stylebox_override("panel", style)
	layer.add_child(dialogue)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	dialogue.add_child(column)
	dialogue_title = _make_label("", PixelStyle.TEXT_SIZE, Color("ffd878"))
	dialogue_title.add_theme_constant_override("line_spacing", 5)
	column.add_child(dialogue_title)
	dialogue_body = _make_label("", 8, Color("e6f0ee"))
	dialogue_body.add_theme_constant_override("line_spacing", 6)
	column.add_child(dialogue_body)
	dialogue_buttons = VBoxContainer.new()
	dialogue_buttons.add_theme_constant_override("separation", 3)
	column.add_child(dialogue_buttons)
	dialogue.hide()
	_fade = ColorRect.new()
	_fade.size = Vector2(640, 360)
	_fade.color = Color(0.025, 0.045, 0.07, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)


func _make_label(value: String, font_size: int, color: Color) -> Label:
	var result := Label.new()
	result.text = value
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_font_override("font", PixelStyle.font())
	result.add_theme_color_override("font_color", color)
	return result


func _show_dialogue(title: String, body: String, choices: Array) -> void:
	pilot.stop()
	for child in dialogue_buttons.get_children():
		dialogue_buttons.remove_child(child)
		child.queue_free()
	dialogue_title.text = _wrap_text(title, 480)
	dialogue_body.text = _wrap_text(body, 480)
	for choice in choices:
		var button := Button.new()
		button.text = _wrap_text(choice[0], 460)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		PixelStyle.style_button(button)
		button.custom_minimum_size.y = 23
		button.pressed.connect(choice[1])
		dialogue_buttons.add_child(button)
	dialogue.show()
	_fit_dialogue.call_deferred()
	_minimap.hide()
	_interaction_prompt.hide()
	if dialogue_buttons.get_child_count() > 0:
		dialogue_buttons.get_child(0).grab_focus()


func _fit_dialogue() -> void:
	var minimum := dialogue.get_combined_minimum_size()
	dialogue.size = Vector2(530, maxf(112, minimum.y))


func _wrap_text(value: String, width: float) -> String:
	var lines := PackedStringArray()
	var font := PixelStyle.font()
	for paragraph in value.split("\n"):
		var line := ""
		for word in paragraph.split(" ", false):
			var candidate := word if line.is_empty() else line + " " + word
			if not line.is_empty() and font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelStyle.TEXT_SIZE).x > width:
				lines.append(line)
				line = word
			else:
				line = candidate
		lines.append(line)
	return "\n".join(lines)
