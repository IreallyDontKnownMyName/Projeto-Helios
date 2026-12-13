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
	city.pilot.position = Vector2(100, 110)
	city._process(0.0)
	var interact := InputEventKey.new()
	interact.keycode = KEY_E
	interact.physical_keycode = KEY_E
	interact.pressed = true
	Input.parse_input_event(interact)
	await get_tree().process_frame
	check(city.manager.started.detect and city.dialogue.visible, "tecla E inicia conversa proxima")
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
	city._student()
	city._student_alerts()
	city._close_dialogue()
	for id in ["school", "homes", "station"]:
		city._interact(id)
		city._close_dialogue()
	check(city.manager.done.communicate and city.manager.preparation() == 67, "alertas completam segunda missao")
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
	check(city.ended and city.world.storm, "tempestade abre encerramento")
	game.queue_free()
	await get_tree().process_frame
	get_tree().quit(1 if failures else 0)
