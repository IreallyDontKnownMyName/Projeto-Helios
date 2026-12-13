extends Node
var failures := 0

func check(ok: bool, description: String) -> void:
	print("OK " if ok else "FALHA ", description)
	if not ok:
		failures += 1


func _ready() -> void:
	var game = load("res://scenes/core/Game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	game.state = "extraction_failed"
	game._show_return_intro()
	game.get_overlay()._finish()
	await get_tree().process_frame
	var city = game.get_city()
	check(city != null and city.view != null, "transicao abre mapa do mensageiro")
	if city == null:
		get_tree().quit(1)
		return
	city._close_dialogue()
	check(not city._interaction_prompt.visible, "exploração começa sem lista fixa de controles")
	var start_position: Vector2 = city.pilot.position
	var move := InputEventKey.new()
	move.keycode = KEY_D
	move.physical_keycode = KEY_D
	move.pressed = true
	Input.parse_input_event(move)
	await get_tree().process_frame
	city._process(0.1)
	move.pressed = false
	Input.parse_input_event(move)
	check(city.pilot.position.x > start_position.x, "WASD movimenta Elias")
	check(city.pilot.facing == Vector2.RIGHT and city.pilot._walking, "Elias vira e caminha na direção da entrada")
	city.pilot.position = Vector2(100, 110)
	city._process(0.0)
	check(city._interaction_prompt.visible and city.hint.text.contains("NARA"), "a dica aparece somente perto da interação")
	var interact := InputEventKey.new()
	interact.keycode = KEY_E
	interact.physical_keycode = KEY_E
	interact.pressed = true
	Input.parse_input_event(interact)
	await get_tree().process_frame
	check(city.manager.started.detect and city.dialogue.visible, "tecla E inicia conversa proxima")
	check(not city.pilot._walking, "abrir um diálogo interrompe a caminhada")
	city._close_dialogue()
	city.manager.started.detect = false
	city._interact("sensor_sun")
	check(city.manager.instruments.size() == 0, "instrumento exige conversa")
	city._close_dialogue()
	city._scientist()
	city._close_dialogue()
	for id in ["sensor_sun", "sensor_wind", "sensor_earth"]:
		city._interact(id)
		city._close_dialogue()
	check(city.manager.done.detect and city.manager.preparation() == 33, "monitoramento conclui uma vez")
	city.manager.activate_instrument("sensor_sun")
	check(city.manager.preparation() == 33, "instrumento nao duplica progresso")
	city._travel("observatory")
	await get_tree().create_timer(0.5).timeout
	check(city.area == "observatory" and city._minimap._area == "observatory", "rota atualiza o cenário e o minimapa")
	check(city.markers.size() == 5, "observatório mostra apenas seus pontos e a saída")
	var marked_locations := 0
	for marker in city.markers:
		if marker.important:
			marked_locations += 1
	check(marked_locations == 2, "instrumentos ficam sem ícone e a saída e o terminal têm pinos")
	city._start_briefing("forecast")
	city._answer(0)
	check(city._question_index == 0 and city.dialogue_title.text == "REVEJA A DECISÃO", "erro explica o conceito e mantém a pergunta")
	_complete_briefing(city, "forecast")
	city._student()
	city._student_alerts()
	city._close_dialogue()
	for id in ["school", "homes", "station"]:
		city._interact(id)
		city._close_dialogue()
	check(city.manager.done.communicate and city.manager.preparation() == 67, "alertas completam segunda missao")
	city._load_area("district", Vector2(122, 280))
	_complete_briefing(city, "broadcast")
	_complete_briefing(city, "safety")
	city._load_area("station", Vector2(320, 150))
	city._engineer()
	city._energy_screen()
	city._toggle_energy("hospital")
	city._toggle_energy("water")
	city._toggle_energy("shopping")
	city._confirm_energy()
	check(not city.manager.done.prevent and city.selection_feedback != "", "escolha incorreta pode ser corrigida")
	city._toggle_energy("shopping")
	city._toggle_energy("comms")
	city._confirm_energy()
	check(city.manager.done.prevent and city.manager.preparation() == 100, "priorizar servicos conclui terceira missao")
	city._close_dialogue()
	check(not city.ended, "tempestade aguarda todos os exercícios")
	_complete_briefing(city, "grid")
	check(city.ended and city.world.storm, "tempestade abre encerramento")
	game.queue_free()
	await get_tree().process_frame
	get_tree().current_scene = null
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
	await get_tree().scene_changed
	var button := get_tree().current_scene.get_node("MessengerButton") as Button
	check(button.visible and not button.disabled, "menu mostra o acesso direto à Parte 2")
	button.pressed.emit()
	await get_tree().scene_changed
	check(get_tree().current_scene.scene_file_path == "res://scenes/messenger/Messenger.tscn", "atalho abre o capítulo do Mensageiro")
	var standalone := get_tree().current_scene
	check(standalone.dialogue.visible and standalone._menu_button.visible, "botão do menu fica visível durante o diálogo")
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	Input.parse_input_event(escape)
	await get_tree().scene_changed
	check(get_tree().current_scene.scene_file_path == "res://scenes/ui/MainMenu.tscn", "Esc sai para o menu mesmo durante o diálogo")
	get_tree().current_scene.get_node("MessengerButton").pressed.emit()
	await get_tree().scene_changed
	standalone = get_tree().current_scene
	standalone._close_dialogue()
	standalone._travel("observatory")
	standalone._menu_button.pressed.emit()
	await get_tree().scene_changed
	check(get_tree().current_scene.scene_file_path == "res://scenes/ui/MainMenu.tscn", "botão volta ao menu mesmo durante a troca de área")
	get_tree().quit(1 if failures else 0)


func _complete_briefing(city: Control, id: String) -> void:
	city._start_briefing(id)
	var questions: Array = city.Briefings.BRIEFINGS[id][1]
	for index in questions.size():
		city._answer(questions[index][2])
		var button := city.dialogue_buttons.get_child(0) as Button
		button.pressed.emit()
	check(city._completed_briefings.has(id), "conclui questionário " + id)
	city._close_dialogue()
