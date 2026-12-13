extends Control
## Cena de entrada dimensionada para um mapa lógico de 640 x 360.
signal menu_requested

const Manager := preload("res://scripts/messenger/mission_manager.gd")
const Interactable := preload("res://scenes/messenger/Interactable.tscn")
const WORLD_SIZE := Vector2(640, 360)
const SPEED := 115.0

var manager: Node
var view: SubViewport
var world: Node2D
var pilot: Node2D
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

const ITEMS := [
	["scientist", "CIENTISTA", "npc", Vector2(100, 110)],
	["student", "ESTUDANTE", "npc", Vector2(313, 110)],
	["engineer", "GESTORA", "npc", Vector2(530, 110)],
	["sensor_sun", "SOL", "instrument", Vector2(60, 240)],
	["sensor_wind", "VENTO SOLAR", "instrument", Vector2(190, 275)],
	["sensor_earth", "CAMPO TERRESTRE", "instrument", Vector2(370, 260)],
	["school", "ESCOLA", "alert", Vector2(250, 175)],
	["homes", "MORADIAS", "alert", Vector2(455, 210)],
	["station", "COMUNICACAO", "alert", Vector2(565, 270)],
]
const FACILITIES := [
	["hospital", "Hospital"],
	["water", "Abastecimento de agua"],
	["comms", "Comunicacao de emergencia"],
	["shopping", "Shopping"],
	["billboard", "Painel publicitario"],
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
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(view)
	world = Node2D.new()
	world.set_script(preload("res://scripts/messenger/world.gd"))
	view.add_child(world)

	for item in ITEMS:
		var marker := Interactable.instantiate()
		world.add_child(marker)
		marker.setup(item[0], item[1], item[2], item[3])
		markers.append(marker)
	pilot = Node2D.new()
	pilot.set_script(preload("res://scripts/messenger/pilot.gd"))
	pilot.position = Vector2(320, 205)
	world.add_child(pilot)
	_build_interface()
	_refresh()
	_show_dialogue("UMA SEGUNDA CHANCE", "Elias voltou ao presente com lembrancas de um futuro em crise. A cidade ainda nao acredita nele. Converse com as pessoas, encontre evidencias e ajude a preparar os servicos essenciais.", [
		["Comecar", _close_dialogue],
	])
	AudioManager.play_music("victory")


func _process(delta: float) -> void:
	if dialogue.visible or ended:
		return
	var direction := Vector2(
		float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	pilot.position = (pilot.position + direction.normalized() * SPEED * delta).clamp(Vector2(18, 76), Vector2(622, 336))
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
		hint.text = "E  INTERAGIR" if nearest != null else "WASD / SETAS"


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E and not dialogue.visible and nearest != null and not ended:
			_interact(nearest.item_id)
			get_viewport().set_input_as_handled()


func _interact(id: String) -> void:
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


func _scientist() -> void:
	if manager.done.detect:
		_show_dialogue("CIENTISTA", "Os instrumentos ja registram a atividade solar, o vento solar e o campo magnetico. O alerta ajuda a cidade a agir antes da tempestade.", [["Entendi", _close_dialogue]])
		return
	manager.start_mission("detect")
	_show_dialogue("CIENTISTA", "Uma tempestade geomagnetica pode ocorrer quando material e campos magneticos vindos do Sol perturbam o campo da Terra. Correntes induzidas podem afetar a rede eletrica.", [
		["Como podemos nos preparar?", _scientist_instructions],
	])


func _scientist_instructions() -> void:
	_show_dialogue("CIENTISTA", "Ative os tres instrumentos pelo mapa. Eles acompanham o Sol, o vento solar e o campo terrestre. Esses dados ajudam a emitir alertas e orientar a preparacao.", [["Vou investigar", _close_dialogue]])


func _student() -> void:
	if manager.done.communicate:
		_show_dialogue("ESTUDANTE", "A escola, as familias e a central receberam o alerta. Professores e moradores podem repassar orientacoes.", [["Entendi", _close_dialogue]])
		return
	manager.start_mission("communicate")
	_show_dialogue("ESTUDANTE", "Se o Sol causar uma tempestade, significa que toda a cidade vai ficar sem energia?", [
		["Toda tempestade causa apagao", _student_wrong],
		["Depende da tempestade e da rede", _student_right],
	])


func _student_wrong() -> void:
	_show_dialogue("ESTUDANTE", "Nao necessariamente. O impacto depende da intensidade da tempestade e da vulnerabilidade da rede. Precisamos explicar o risco sem causar panico.", [["Continuar", _student_alerts]])


func _student_right() -> void:
	_show_dialogue("ESTUDANTE", "Isso! Nem toda tempestade causa apagao. Entender o risco ajuda professores, familias e autoridades a planejar.", [["Continuar", _student_alerts]])


func _student_alerts() -> void:
	_show_dialogue("ESTUDANTE", "Distribua alertas na escola, nas moradias e na central. Cada local mostra por que uma queda de energia afeta a cidade.", [["Vou avisar", _close_dialogue]])


func _engineer() -> void:
	if manager.done.prevent:
		_show_dialogue("GESTORA", "As equipes testaram a energia de reserva para hospital, agua e comunicacao. A prefeitura pode coordenar a resposta.", [["Entendi", _close_dialogue]])
		return
	manager.start_mission("prevent")
	_show_dialogue("GESTORA DE INFRAESTRUTURA", "Temos tres unidades de energia emergencial. Cada unidade atende uma instalacao. Quais servicos devem receber prioridade?", [
		["Distribuir energia", _energy_screen],
		["Voltar depois", _close_dialogue],
	])


func _sensor(id: String) -> void:
	if not manager.started.detect:
		_show_dialogue("INSTRUMENTO", "Converse primeiro com a cientista para aprender a interpretar as medicoes.", [["Entendi", _close_dialogue]])
		return
	var activated: bool = manager.activate_instrument(id)
	if not activated:
		_show_dialogue("INSTRUMENTO", "Este instrumento ja esta ativo.", [["Continuar", _close_dialogue]])
		return
	var text := "Instrumento ativo. Dados coletados: %d de 3." % manager.instruments.size()
	if manager.done.detect:
		text = "Os tres instrumentos estao ativos. ALERTA: uma tempestade geomagnetica severa pode atingir a Terra. As equipes precisam se preparar."
	_show_dialogue("MONITORAMENTO", text, [["Continuar", _close_dialogue]])


func _alert(id: String) -> void:
	if not manager.started.communicate:
		_show_dialogue("AVISO", "Converse primeiro com o estudante para combinar como informar a cidade.", [["Entendi", _close_dialogue]])
		return
	if not manager.distribute_alert(id):
		_show_dialogue("AVISO", "Este local ja recebeu o alerta.", [["Continuar", _close_dialogue]])
		return
	var messages := {
		"school": "A escola pode orientar alunos e professores. Uma queda de energia tambem pode interromper sinais e transporte.",
		"homes": "Familias podem planejar a comunicacao e reservar agua. Bombas e abastecimento podem ser afetados.",
		"station": "A central avisa equipes e moradores. Radios e redes de comunicacao tambem dependem de equipamentos e energia.",
	}
	_show_dialogue("ALERTA DISTRIBUIDO", messages[id] + "  Avisos: %d/3." % manager.alerts.size(), [["Continuar", _close_dialogue]])


func _energy_screen() -> void:
	var choices: Array = []
	for facility in FACILITIES:
		var id: String = facility[0]
		var prefix := "[X] " if manager.energy.has(id) else "[ ] "
		choices.append([prefix + facility[1], _toggle_energy.bind(id)])
	choices.append(["Confirmar distribuicao", _confirm_energy])
	choices.append(["Voltar", _close_dialogue])
	var text := "Energia distribuida: %d/3. Selecione para adicionar ou retirar." % manager.energy.size()
	if selection_feedback != "":
		text += "\n" + selection_feedback
	_show_dialogue("ENERGIA DE EMERGENCIA", text, choices)


func _toggle_energy(id: String) -> void:
	selection_feedback = ""
	if not manager.toggle_energy(id):
		selection_feedback = "Limite de 3 unidades. Retire uma escolha para trocar."
	_energy_screen()


func _confirm_energy() -> void:
	if manager.energy.size() != 3:
		selection_feedback = "Escolha tres instalacoes antes de confirmar."
		_energy_screen()
		return
	if manager.validate_energy():
		selection_feedback = ""
		_show_dialogue("PLANO APROVADO", "Hospital, agua e comunicacao protegem vidas e coordenam a resposta. As equipes deixaram a energia de reserva pronta.", [["Continuar", _close_dialogue]])
	else:
		selection_feedback = "Priorize hospital, agua e comunicacao. Retire uma escolha e tente novamente."
		_energy_screen()


func _on_storm_ready() -> void:
	pending_ending = true


func _close_dialogue() -> void:
	dialogue.hide()
	if pending_ending:
		pending_ending = false
		_end_story()


func _end_story() -> void:
	ended = true
	world.storm = true
	world.queue_redraw()
	_show_dialogue("A TEMPESTADE CHEGOU", "A cidade escurece. O hospital, a agua e a comunicacao de emergencia continuam funcionando com a energia reservada. Os alertas ajudaram as equipes e os moradores a agir.", [["Continuar", _final_message]])


func _final_message() -> void:
	_show_dialogue("PREPARAR PARA PROTEGER", "“Não podemos controlar o Sol. Mas podemos controlar o quanto estamos preparados para ele.”\n\nA morte do Sol na primeira parte é ficção. Tempestades geomagnéticas e seus possíveis impactos tecnológicos são reais.", [["Menu principal", _request_menu]])


func _request_menu() -> void:
	if get_signal_connection_list("menu_requested").is_empty():
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
	else:
		menu_requested.emit()


func _refresh() -> void:
	if hud == null:
		return
	hud.text = "PREPARACAO  %d%%" % manager.preparation()
	objective.text = "MONITORAR %d/3   AVISAR %d/3   ENERGIA %s" % [manager.instruments.size(), manager.alerts.size(), "OK" if manager.done.prevent else "0/1"]
	for marker in markers:
		marker.active = manager.instruments.has(marker.item_id) or manager.alerts.has(marker.item_id)
		marker.queue_redraw()


func _build_interface() -> void:
	var layer := CanvasLayer.new()
	view.add_child(layer)
	var top := ColorRect.new()
	top.position = Vector2.ZERO
	top.size = Vector2(640, 58)
	top.color = Color("101b2b")
	layer.add_child(top)
	hud = _make_label("PREPARACAO  0%", 10, Color("ffe396"))
	hud.position = Vector2(14, 8)
	hud.size = Vector2(270, 16)
	layer.add_child(hud)
	objective = _make_label("", 8, Color("a8d8e7"))
	objective.position = Vector2(14, 31)
	objective.size = Vector2(610, 15)
	layer.add_child(objective)
	hint = _make_label("WASD / SETAS", 8, Color("fff2bd"))
	hint.position = Vector2(394, 9)
	hint.size = Vector2(232, 16)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	layer.add_child(hint)

	dialogue = PanelContainer.new()
	dialogue.position = Vector2(55, 65)
	dialogue.size = Vector2(530, 275)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("101624")
	style.border_color = Color("f3c66b")
	style.set_border_width_all(2)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	dialogue.add_theme_stylebox_override("panel", style)
	layer.add_child(dialogue)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	dialogue.add_child(column)
	dialogue_title = _make_label("", 10, Color("ffd878"))
	column.add_child(dialogue_title)
	dialogue_body = _make_label("", 8, Color("e6f0ee"))
	dialogue_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_body.add_theme_constant_override("line_spacing", 3)
	column.add_child(dialogue_body)
	dialogue_buttons = VBoxContainer.new()
	dialogue_buttons.add_theme_constant_override("separation", 3)
	column.add_child(dialogue_buttons)
	dialogue.hide()


func _make_label(value: String, font_size: int, color: Color) -> Label:
	var result := Label.new()
	result.text = value
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_color_override("font_color", color)
	return result


func _show_dialogue(title: String, body: String, choices: Array) -> void:
	for child in dialogue_buttons.get_children():
		dialogue_buttons.remove_child(child)
		child.queue_free()
	dialogue_title.text = title
	dialogue_body.text = body
	for choice in choices:
		var button := Button.new()
		button.text = choice[0]
		button.add_theme_font_size_override("font_size", 8)
		button.custom_minimum_size.y = 23
		button.pressed.connect(choice[1])
		dialogue_buttons.add_child(button)
	dialogue.show()
	if dialogue_buttons.get_child_count() > 0:
		dialogue_buttons.get_child(0).grab_focus()
