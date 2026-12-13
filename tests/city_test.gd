extends Node
## Teste headless do capítulo da cidade, do modelo e da transição final.
##
## Executar:
##   Godot --headless --path . --scene res://tests/CityTest.tscn

const GAME_SCENE := preload("res://scenes/core/Game.tscn")
const CITY_SCENE := preload("res://scenes/city/CitySimulation.tscn")
const EXTRACTION_SCENE := preload("res://scenes/city/ExtractionPrompt.tscn")
const CityModelScript := preload("res://scripts/city/city_model.gd")
const TEST_SAVE_PATH := "user://helios_city_test.cfg"

var _failures: Array[String] = []
var _checks: int = 0


func _ready() -> void:
	_remove_test_save()
	SaveData.use_test_path(TEST_SAVE_PATH)
	await get_tree().process_frame
	await _test_model()
	await _test_extraction_prompt()
	await _test_city_ui()
	await _test_integrated_transition()
	_report()


func _test_model() -> void:
	var model = CityModelScript.new()
	model.reset()
	_check(model.budget == CityModel.EMERGENCY_BUDGET, "modelo começa com orçamento de emergência")
	_check(model.get_pressure() == CityModel.START_PRESSURE, "pressão extrativa começa separada da cobertura")
	_check(model.get_service_statuses()["hospital"] == "down", "previsão inicial mostra hospital sem cobertura")
	_check(model.install("hospital_generator"), "planejamento aceita gerador para o hospital")
	_check(model.get_service_statuses()["hospital"] == "active", "previsão de emergência reage à instalação")
	_check(model.remove_measure("hospital_generator"), "planejamento permite retirar uma medida")
	_check(model.budget == CityModel.EMERGENCY_BUDGET and model.get_pressure() == CityModel.START_PRESSURE,
			"retirar medida devolve orçamento e pressão ao estado anterior")
	_check(model.get_service_statuses()["hospital"] == "down", "previsão de emergência reage à remoção")
	_check(model.install("solar_trailer"), "instala gerador solar móvel")
	_check(model.install("grid_hardening"), "instala proteção de transformadores")
	_check(model.install("community_team"), "instala equipe comunitária")
	_check(not model.install("hospital_generator"), "orçamento impede compra acima do limite")
	var emergency := model.test_emergency_blackout()
	_check(not model.remove_measure("solar_trailer"), "teste de emergência fecha a edição do plano")
	_check(emergency["active_count"] == 3, "estratégia de emergência protege os três serviços")
	_check(String(emergency["services"]["hospital"]["status"]) == "active",
			"hospital fica ativo no primeiro teste")
	_check(String(emergency["services"]["comms"]["status"]) == "active",
			"comunicações ficam ativas no primeiro teste")
	_check(model.get_pressure() == 24, "medidas renováveis elevam menos a pressão extrativa")
	_check(model.advance_years(), "avança cinco anos após o teste")
	_check(model.phase == CityModel.PHASE_RESILIENCE, "fase de resiliência começa após os anos")
	_check(model.budget == CityModel.RESILIENCE_BUDGET, "novo orçamento de resiliência é liberado")
	_check(model.get_service_statuses()["hospital"] == "partial", "previsão futura usa apenas a capacidade durável")
	_check(model.install("efficiency"), "instala eficiência energética")
	_check(model.install("reuse"), "instala reparo e reaproveitamento")
	_check(model.install("community_storage"), "instala armazenamento comunitário")
	var future := model.test_resilience_blackout()
	_check(future["active_count"] == 3, "investimentos mantêm os três serviços no apagão futuro")
	_check(model.get_pressure() == 17, "reaproveitamento e eficiência reduzem a pressão extrativa")
	_check(int(future["pressure_delta"]) < 0, "resultado final registra redução da extração")
	_check(future["lessons"].size() > 0, "resultado final explica as escolhas")
	_check(model.get_campaign_lesson().contains("menos"), "lição final conecta resiliência e extração")

	var conservation := CityModelScript.new()
	conservation.reset()
	conservation.install("grid_hardening")
	conservation.install("community_team")
	var protected := conservation.test_emergency_blackout()
	_check(protected["active_count"] == 3 and protected["pressure"] == CityModel.START_PRESSURE,
			"proteção e equipe local cobrem os três serviços com a pressão inicial")
	conservation.advance_years()
	conservation.install("reuse")
	conservation.install("efficiency")
	conservation.install("smart_grid")
	var sustained := conservation.test_resilience_blackout()
	_check(sustained["active_count"] == 3 and sustained["pressure"] == 10,
			"conservar a rede preserva os serviços e reduz a pressão de 20 para 10")

	var uncovered = CityModelScript.new()
	uncovered.reset()
	uncovered.install("hospital_generator")
	uncovered.install("fuel_reserve")
	uncovered.install("water_handpump")
	var partial := uncovered.test_emergency_blackout()
	_check(int(partial["services"]["comms"]["points"]) == 0,
			"estratégia alternativa deixa comunicações sem cobertura")
	_check(String(partial["services"]["comms"]["status"]) == "down",
			"serviço descoberto aparece como down")
	_check(int(partial["active_count"]) == 2, "teste de emergência registra dois serviços ativos")
	uncovered.advance_years()
	uncovered.install("extraction_boost")
	var bad_future := uncovered.test_resilience_blackout()
	_check(String(bad_future["services"]["comms"]["status"]) == "down",
			"serviço sem cobertura continua descoberto no futuro")
	_check(int(bad_future["pressure_delta"]) > 0,
			"expansão extrativa aumenta a pressão mesmo com continuidade")
	_check(bad_future["lessons"].size() > 0, "resultado negativo também explica os motivos")

	var reset_model = CityModelScript.new()
	reset_model.reset()
	reset_model.install("hospital_generator")
	reset_model.test_emergency_blackout()
	reset_model.reset()
	_check(reset_model.budget == CityModel.EMERGENCY_BUDGET and not reset_model.has_tested_emergency(),
			"reset do modelo limpa orçamento e resultado")


func _test_extraction_prompt() -> void:
	var prompt := EXTRACTION_SCENE.instantiate() as Control
	add_child(prompt)
	await get_tree().process_frame
	_check(prompt.call("get_state") == "prompt", "prompt de extração começa na ação")
	var failed := [false]
	var went_to_city := [false]
	prompt.connect("extraction_requested", func() -> void: failed[0] = true)
	prompt.connect("city_requested", func() -> void: went_to_city[0] = true)
	prompt.call("_on_primary_pressed")
	_check(prompt.call("get_state") == "failure", "tentativa de extração falha")
	_check(failed[0], "falha de extração emite sinal")
	prompt.call("_on_primary_pressed")
	_check(went_to_city[0], "segundo clique pede a cidade")
	prompt.queue_free()
	await get_tree().process_frame


func _test_city_ui() -> void:
	var city := CITY_SCENE.instantiate() as Control
	add_child(city)
	await get_tree().process_frame
	_check(city.get_model() != null, "cena da cidade instancia o modelo")
	_check(city.get_model().budget == CityModel.EMERGENCY_BUDGET, "cena começa com orçamento de emergência")
	for id in ["solar_trailer", "grid_hardening", "community_team"]:
		_check(city.call("apply_measure", id), "cena instala medida %s" % id)
	city.call("run_blackout_test")
	await get_tree().process_frame
	_check(city.get_node("ResultOverlay").visible, "teste de apagão abre o resultado")
	var focused := get_viewport().gui_get_focus_owner() as Button
	_check(focused != null and focused.text == "Avançar 5 anos", "resultado permite avançar com Enter")
	_check(city.get_model().get_emergency_result()["active_count"] == 3,
			"resultado da cena protege os três serviços")
	city.call("advance_to_resilience")
	_check(city.get_model().phase == CityModel.PHASE_RESILIENCE, "cena avança para resiliência")
	for id in ["efficiency", "reuse", "community_storage"]:
		_check(city.call("apply_measure", id), "cena instala investimento %s" % id)
	city.call("run_blackout_test")
	await get_tree().process_frame
	_check(city.get_model().has_final_result(), "cena conclui o teste final")
	_check(city.get_model().get_final_result()["active_count"] == 3,
			"cena mostra os três serviços ativos no futuro")
	city.call("restart_simulation")
	await get_tree().process_frame
	_check(city.get_model().phase == CityModel.PHASE_EMERGENCY, "reinício volta ao presente")
	_check(city.get_model().budget == CityModel.EMERGENCY_BUDGET, "reinício restaura o orçamento")
	_check(not city.get_previous_result().is_empty(), "reinício guarda a tentativa anterior para comparação")
	_check(not city.get_node("ResultOverlay").visible, "reinício fecha o resultado")
	city.queue_free()
	await get_tree().process_frame


func _test_integrated_transition() -> void:
	GameState.ultimate_id = &"pulse"
	var game := GAME_SCENE.instantiate() as SolarGame
	add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame
	var wins_before := SaveData.runs_won
	game.call("_load_stage", 2)
	await get_tree().process_frame
	await get_tree().process_frame
	var stage: Stage = game.get_stage()
	_check(stage != null and game.current_stage_index == 2, "teste entra no estágio final")
	if stage == null:
		game.queue_free()
		return
	stage.debug_spawn_boss_now()
	await get_tree().process_frame
	var boss := stage.get_boss()
	_check(boss != null, "Guardião do Periastro aparece para a transição")
	if boss != null:
		boss.call("take_damage", 1000000000.0)
	await get_tree().process_frame
	await get_tree().process_frame
	var legacy := _find_modal(stage)
	_check(legacy != null, "último Legado Solar aparece após o Guardião")
	if legacy != null:
		legacy.set("_delay", 0.0)
		legacy.call("_select", 0)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(game.state == "extraction", "legado final leva à tentativa de extração")
	_check(SaveData.runs_won == wins_before + 1 and not GameState.run_active,
			"vitória do combate fica registrada antes de entrar na cidade")
	var prompt := game.get_overlay()
	_check(prompt != null, "ação de extrair a semente aparece")
	if prompt != null:
		prompt.call("_on_primary_pressed")
		_check(prompt.call("get_state") == "failure", "extração integrada falha")
		prompt.call("_on_primary_pressed")
		_check(game.state == "return_intro", "extração abre a introdução do presente")
		if game.state == "return_intro":
			game.get_overlay().call("_finish")
	await get_tree().process_frame
	await get_tree().process_frame
	_check(game.state == "city", "falha integrada leva ao mapa da cidade")
	_check(SaveData.runs_won == wins_before + 1, "entrar na cidade não duplica o recorde do combate")
	_check(game.get_city() != null, "Game instancia a cidade no desfecho")
	_check(game.get_city() != null and game.get_city().get_model() != null,
			"cidade integrada tem simulação utilizável")
	_check(not game.get_node("UI/HUD").visible, "HUD de combate fica oculto na cidade")
	game.queue_free()
	await get_tree().process_frame


func _find_modal(stage: Stage) -> CanvasLayer:
	for child in stage.get_children():
		if child is CanvasLayer and not child.is_queued_for_deletion():
			return child as CanvasLayer
	return null


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if condition:
		print("OK: ", message)
	else:
		_failures.append(message)
		push_error("FALHA: " + message)


func _remove_test_save() -> void:
	var absolute := ProjectSettings.globalize_path(TEST_SAVE_PATH)
	if FileAccess.file_exists(absolute):
		DirAccess.remove_absolute(absolute)


func _report() -> void:
	_remove_test_save()
	print("---------------------------------------------")
	print("City test: %d verificações, %d falhas." % [_checks, _failures.size()])
	if _failures.is_empty():
		print("RESULTADO: PASSOU")
		get_tree().quit(0)
	else:
		for failure in _failures:
			print("FALHOU: ", failure)
		print("RESULTADO: FALHOU")
		get_tree().quit(1)
