extends Control
## Map of city construction and management for the ending on the tempo branch.
##
## The simulation is intentionally independent from combat. The stand-alone
## scene can be opened directly in the editor, and the campaign also instantiates
## it after the failed extraction at Alfa Centauri.

signal menu_requested

const CityModelScript := preload("res://scripts/city/city_model.gd")
const MAIN_MENU_PATH := "res://scenes/ui/MainMenu.tscn"

const COLOR_TEXT := Color(0.88, 0.95, 0.97, 1.0)
const COLOR_MUTED := Color(0.61, 0.74, 0.79, 1.0)
const COLOR_ACCENT := Color(0.97, 0.76, 0.36, 1.0)
const COLOR_TEAL := Color(0.42, 0.86, 0.87, 1.0)
const COLOR_ACTIVE := Color(0.38, 0.9, 0.65, 1.0)
const COLOR_PARTIAL := Color(1.0, 0.78, 0.36, 1.0)
const COLOR_DOWN := Color(1.0, 0.42, 0.42, 1.0)

@onready var _round_chip: Label = $Header/HeaderMargin/HeaderBox/RoundChip
@onready var _budget_value: Label = $Header/HeaderMargin/HeaderBox/BudgetBox/BudgetValue
@onready var _pressure_band: Label = $Header/HeaderMargin/HeaderBox/PressureBox/Row/PressureBand
@onready var _pressure_bar: ProgressBar = $Header/HeaderMargin/HeaderBox/PressureBox/PressureBar
@onready var _pressure_value: Label = $Header/HeaderMargin/HeaderBox/PressureBox/PressureValue
@onready var _map_phase: Label = $Main/LeftCard/LeftMargin/LeftBox/MapHeader/MapPhase
@onready var _city_map: Control = $Main/LeftCard/LeftMargin/LeftBox/CityMap
@onready var _phase_overline: Label = $Main/RightCard/RightMargin/RightBox/PhaseOverline
@onready var _phase_title: Label = $Main/RightCard/RightMargin/RightBox/PhaseTitle
@onready var _phase_body: Label = $Main/RightCard/RightMargin/RightBox/PhaseBody
@onready var _status_strip: HBoxContainer = $Main/RightCard/RightMargin/RightBox/StatusStrip
@onready var _budget_hint: Label = $Main/RightCard/RightMargin/RightBox/BudgetHint
@onready var _measure_list: VBoxContainer = $Main/RightCard/RightMargin/RightBox/MeasureScroll/MeasureList
@onready var _action_button: Button = $Main/RightCard/RightMargin/RightBox/ActionButton
@onready var _hint_label: Label = $Main/RightCard/RightMargin/RightBox/HintLabel
@onready var _result_overlay: Control = $ResultOverlay
@onready var _result_scroll: ScrollContainer = $ResultOverlay/Center/ResultCard/ResultMargin/ResultColumn/ResultScroll
@onready var _result_content: VBoxContainer = $ResultOverlay/Center/ResultCard/ResultMargin/ResultColumn/ResultScroll/ResultContent
@onready var _result_actions: HBoxContainer = $ResultOverlay/Center/ResultCard/ResultMargin/ResultColumn/ResultActions

var model: CityModel

var _previous_result: Dictionary = {}
var _campaign_lines: PackedStringArray = PackedStringArray()
var _current_result: Dictionary = {}
var _result_is_final: bool = false


func _ready() -> void:
	model = CityModelScript.new()
	model.reset()
	_action_button.pressed.connect(_on_action_pressed)
	_style_button(_action_button, true)
	_refresh_all(model.get_measure_ids()[0])
	AudioManager.play_music("victory")


## Recebe as linhas da campanha para o debrief final opcional.
func setup_context(lines: PackedStringArray) -> void:
	_campaign_lines = lines.duplicate()


func get_model() -> CityModel:
	return model


func get_previous_result() -> Dictionary:
	return _previous_result


func get_current_result() -> Dictionary:
	return _current_result


func apply_measure(id: String) -> bool:
	var installed := model.install(id)
	if installed:
		AudioManager.play_sfx("pickup", -6.0)
		_refresh_all(id)
	return installed


func run_blackout_test() -> void:
	_on_action_pressed()


func advance_to_resilience() -> void:
	_on_advance_years()


func restart_simulation() -> void:
	_on_restart_pressed()


func _refresh_all(focus_measure: String = "") -> void:
	var statuses := model.get_service_statuses()
	_refresh_header()
	_refresh_phase_copy()
	_refresh_status_strip(statuses)
	_refresh_measure_cards(focus_measure)
	_city_map.call("set_state", statuses, model.get_installed_ids(), model.phase, true)


func _refresh_header() -> void:
	if model.phase == CityModel.PHASE_RESILIENCE:
		_round_chip.text = "ANO +5"
	elif model.phase == CityModel.PHASE_RESULT:
		_round_chip.text = "RESULTADO"
	else:
		_round_chip.text = "HOJE"
	_budget_value.text = str(model.budget)
	var pressure := model.get_pressure()
	_pressure_bar.value = pressure
	_pressure_band.text = model.get_pressure_band()
	_pressure_band.add_theme_color_override("font_color", _pressure_color(pressure))
	_pressure_value.text = "%d/100 · %s" % [pressure, _pressure_hint(pressure)]


func _refresh_phase_copy() -> void:
	if model.phase == CityModel.PHASE_RESILIENCE:
		_phase_overline.text = "FASE 2 · PRÓXIMOS 5 ANOS"
		_phase_title.text = "Construir resiliência"
		_phase_body.text = "A emergência passou, mas o próximo apagão virá. Invista o novo orçamento em microrredes renováveis com armazenamento, eficiência energética e reparo/reaproveitamento de materiais."
		_action_button.text = "Simular apagão após 5 anos"
		_hint_label.text = "A cobertura de hoje não se converte automaticamente em resiliência. O teste do ano +5 considera apenas o que foi mantido e investido."
		_map_phase.text = "ANO +5 · PREVISÃO"
	elif model.phase == CityModel.PHASE_RESULT:
		_phase_overline.text = "LINHA DO TEMPO CONCLUÍDA"
		_phase_title.text = "Resultado do teste"
		_phase_body.text = "Compare este resultado com a emergência e com a sua tentativa anterior."
		_action_button.text = "Ver resultado"
		_hint_label.text = "Use Jogar de novo na tela de resultado para comparar escolhas."
		_map_phase.text = "RESULTADO"
	else:
		_phase_overline.text = "FASE 1 · HOJE"
		_phase_title.text = "Pronto para o apagão?"
		_phase_body.text = "Uma tempestade geomagnética se aproxima. Instale medidas de emergência com orçamento limitado e teste a rede antes de avançar no tempo."
		_action_button.text = "Testar apagão de emergência"
		_hint_label.text = "Confira a cobertura prevista no mapa. Você pode revisar as medidas até iniciar o teste."
		_map_phase.text = "HOJE · TESTE" if model.has_tested_emergency() else "HOJE · PREVISÃO"
	_action_button.disabled = model.phase == CityModel.PHASE_RESULT
	var budget_limit := CityModel.EMERGENCY_BUDGET if model.is_emergency_phase() else CityModel.RESILIENCE_BUDGET
	_budget_hint.text = "Orçamento: %d de %d · gasto %d" % [model.budget, budget_limit, budget_limit - model.budget]


func _refresh_status_strip(statuses: Dictionary) -> void:
	for child in _status_strip.get_children():
		child.visible = false
		child.queue_free()
	for service in CityModel.SERVICES:
		var info: Dictionary = CityModel.SERVICE_INFO[service]
		var status := String(statuses.get(service, ""))
		var color := _status_color(status)
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = 3
		panel.add_theme_stylebox_override("panel", _make_panel_style(
				Color(0.02, 0.05, 0.065, 0.8),
				Color(color.r, color.g, color.b, 0.55), 1))
		_status_strip.add_child(panel)
		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 6)
		margin.add_theme_constant_override("margin_top", 4)
		margin.add_theme_constant_override("margin_right", 6)
		margin.add_theme_constant_override("margin_bottom", 4)
		panel.add_child(margin)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 0)
		margin.add_child(box)
		var name_label := _make_label(String(info.get("short_name", service)), 10, COLOR_MUTED)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(name_label)
		var status_label := _make_label(
				model.get_status_label(status) if not status.is_empty() else "—",
				12, color)
		status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(status_label)


func _refresh_measure_cards(focus_measure: String) -> void:
	for child in _measure_list.get_children():
		child.visible = false
		child.queue_free()
	if model.phase == CityModel.PHASE_RESULT:
		return
	for id in model.get_measure_ids():
		var card := _make_measure_card(id)
		_measure_list.add_child(card)
		if id == focus_measure:
			var button := card.find_child("MeasureButton", true, false) as Button
			if not button.disabled:
				button.grab_focus()


func _make_measure_card(id: String) -> PanelContainer:
	var info := model.get_measure(id)
	var installed := model.is_installed(id)
	var affordable := model.can_install(id)
	var tag := String(info.get("tag", ""))
	var border := Color(0.24, 0.56, 0.61, 0.42)
	if installed:
		border = COLOR_ACTIVE
	elif tag == "ARMADILHA":
		border = Color(0.78, 0.4, 0.28, 0.65)
	elif tag == "GERAÇÃO LIMPA" or tag == "CIRCULARIDADE" or tag == "EFICIÊNCIA":
		border = Color(0.34, 0.78, 0.57, 0.55)
	var card := PanelContainer.new()
	card.size_flags_horizontal = 3
	card.add_theme_stylebox_override("panel", _make_panel_style(
			Color(0.02, 0.05, 0.065, 0.95), border, 1))
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 9)
	margin.add_theme_constant_override("margin_top", 7)
	margin.add_theme_constant_override("margin_right", 9)
	margin.add_theme_constant_override("margin_bottom", 7)
	card.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	margin.add_child(box)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	box.add_child(head)
	var title := _make_label(String(info.get("title", id)), 14, COLOR_TEXT)
	title.size_flags_horizontal = 3
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.add_child(title)
	var cost := _make_label("%d créditos" % int(info.get("cost", 0)), 12, COLOR_ACCENT)
	cost.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	head.add_child(cost)

	var tag_label := _make_label(tag, 9, _tag_color(tag))
	box.add_child(tag_label)
	var summary := _make_label(String(info.get("summary", "")), 12, COLOR_MUTED)
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(summary)
	var effects := _make_label(_effects_text(info), 11, Color(0.73, 0.88, 0.85, 1))
	effects.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(effects)
	var detail := _make_label(String(info.get("detail", "")), 10, Color(0.52, 0.66, 0.7, 1))
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(detail)
	var pressure_delta := int(info.get("pressure_delta", 0))
	var pressure_text := "Pressão extrativa: %+d" % pressure_delta
	var pressure_label := _make_label(pressure_text, 10,
			COLOR_DOWN if pressure_delta > 0 else (COLOR_ACTIVE if pressure_delta < 0 else COLOR_MUTED))
	box.add_child(pressure_label)

	var install_button := Button.new()
	install_button.name = "MeasureButton"
	install_button.text = "Remover medida" if installed else "Instalar · %d" % int(info.get("cost", 0))
	install_button.disabled = not model.can_edit_plan() if installed else not affordable
	install_button.custom_minimum_size = Vector2(0, 32)
	_style_button(install_button, false)
	install_button.pressed.connect(_on_measure_pressed.bind(id))
	box.add_child(install_button)
	return card


func _effects_text(info: Dictionary) -> String:
	var parts := PackedStringArray()
	var effects: Dictionary = info.get("points", {})
	for service in CityModel.SERVICES:
		if not effects.has(service):
			continue
		var short_name := String(CityModel.SERVICE_INFO[service].get("short_name", service))
		parts.append("%s +%d" % [short_name, int(effects[service])])
	var text := "Cobertura: " + ", ".join(parts)
	var future: Dictionary = info.get("future", {})
	if not future.is_empty():
		var future_parts := PackedStringArray()
		for service in CityModel.SERVICES:
			if future.has(service):
				var short_name := String(CityModel.SERVICE_INFO[service].get("short_name", service))
				future_parts.append("%s +%d" % [short_name, int(future[service])])
		text += " · Base durável: " + ", ".join(future_parts)
	return text


func _on_measure_pressed(id: String) -> void:
	if not model.is_installed(id):
		apply_measure(id)
	elif model.remove_measure(id):
		AudioManager.play_sfx("ui_click", -8.0)
		_refresh_all(id)


func _on_action_pressed() -> void:
	if model.phase == CityModel.PHASE_EMERGENCY and not model.has_tested_emergency():
		var result := model.test_emergency_blackout()
		_refresh_all()
		_show_result(result, false)
	elif model.phase == CityModel.PHASE_RESILIENCE and not model.has_final_result():
		var result := model.test_resilience_blackout()
		_refresh_all()
		_show_result(result, true)


func _on_advance_years() -> void:
	if not model.advance_years():
		return
	AudioManager.play_sfx("ui_click", -8.0)
	_result_overlay.visible = false
	_refresh_all(model.get_measure_ids()[0])


func _on_restart_pressed() -> void:
	if _current_result.is_empty():
		return
	_previous_result = _current_result.duplicate(true)
	AudioManager.play_sfx("ui_click", -8.0)
	_current_result = {}
	_result_is_final = false
	_result_overlay.visible = false
	model.reset()
	_refresh_all(model.get_measure_ids()[0])


func _on_menu_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	if get_signal_connection_list("menu_requested").is_empty():
		get_tree().change_scene_to_file(MAIN_MENU_PATH)
	else:
		menu_requested.emit()


# --- Resultado ---------------------------------------------------------------

func _show_result(result: Dictionary, final: bool) -> void:
	_current_result = result
	_result_is_final = final
	for child in _result_content.get_children():
		child.visible = false
		child.queue_free()
	for child in _result_actions.get_children():
		child.visible = false
		child.queue_free()

	_add_result_overlines(result, final)
	_add_pressure_section(result, final)
	_add_service_rows(result)
	if final:
		_add_comparison_over_time(result)
	_add_choices_section(final)
	_add_lessons_section(result, final)
	_add_comparison_section(result, final)
	_add_campaign_section(final)
	_add_education_note()

	var primary_button: Button
	if final:
		var active := int(result.get("active_count", 0))
		AudioManager.play_sfx("victory" if active == CityModel.SERVICES.size() else "defeat", -5.0)
		primary_button = _add_result_button("Jogar de novo", true, _on_restart_pressed)
		_add_result_button("Menu principal", false, _on_menu_pressed)
	else:
		AudioManager.play_sfx("pickup", -4.0)
		primary_button = _add_result_button("Avançar 5 anos", true, _on_advance_years)
		_add_result_button("Menu principal", false, _on_menu_pressed)

	_result_overlay.visible = true
	primary_button.grab_focus.call_deferred()
	_result_scroll.set_deferred("scroll_vertical", 0)


func _add_result_overlines(result: Dictionary, final: bool) -> void:
	var overline := "TESTE DE APAGÃO · ANO +5" if final else "TESTE DE APAGÃO · HOJE"
	_add_label(_result_content, overline, 12, COLOR_ACCENT)
	var active := int(result.get("active_count", 0))
	var total := CityModel.SERVICES.size()
	var title := "%d DE %d SERVIÇOS ATIVOS" % [active, total]
	var color := COLOR_ACTIVE if active == total else (COLOR_PARTIAL if active > 0 else COLOR_DOWN)
	_add_label(_result_content, title, 32, color)
	var subtitle := _make_label(String(result.get("summary", "")), 15, COLOR_TEXT)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_content.add_child(subtitle)
	var counts := "Ativos: %d · Parciais: %d · Sem cobertura: %d" % [
		active,
		int(result.get("partial_count", 0)),
		int(result.get("down_count", 0)),
	]
	_add_label(_result_content, counts, 12, COLOR_MUTED)


func _add_service_rows(result: Dictionary) -> void:
	_add_section_title("SERVIÇOS ESSENCIAIS")
	var services: Dictionary = result.get("services", {})
	for service in CityModel.SERVICES:
		if not services.has(service):
			continue
		var info: Dictionary = services[service]
		var status := String(info.get("status", ""))
		var color := _status_color(status)
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", _make_panel_style(
				Color(0.015, 0.04, 0.052, 0.9), Color(color.r, color.g, color.b, 0.45), 1))
		_result_content.add_child(row)
		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 10)
		margin.add_theme_constant_override("margin_top", 7)
		margin.add_theme_constant_override("margin_right", 10)
		margin.add_theme_constant_override("margin_bottom", 7)
		row.add_child(margin)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 2)
		margin.add_child(box)
		var head := HBoxContainer.new()
		box.add_child(head)
		var dot := ColorRect.new()
		dot.custom_minimum_size = Vector2(6, 20)
		dot.color = color
		head.add_child(dot)
		var name_label := _make_label(String(info.get("name", service)), 15, COLOR_TEXT)
		name_label.size_flags_horizontal = 3
		head.add_child(name_label)
		var status_label := _make_label(String(info.get("status_label", "")), 12, color)
		head.add_child(status_label)
		var reason := _make_label(String(info.get("reason", "")), 11, COLOR_MUTED)
		reason.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(reason)


func _add_comparison_over_time(result: Dictionary) -> void:
	_add_section_title("HOJE × ANO +5")
	var today := model.get_emergency_result()
	if today.is_empty():
		return
	var today_line := "Hoje: " + _status_line(today)
	var future_line := "Ano +5: " + _status_line(result)
	_add_label(_result_content, today_line, 13, Color(0.8, 0.82, 0.72, 1))
	_add_label(_result_content, future_line, 13, Color(0.72, 0.93, 0.9, 1))
	_add_label(_result_content,
		"Energia de emergência mantém serviços por horas. Resiliência é a capacidade de mantê-los ao longo dos anos. No teste futuro, contam a proteção da rede, a equipe local e investimentos como eficiência e reaproveitamento.",
		12, COLOR_MUTED, true)


func _add_pressure_section(result: Dictionary, final: bool) -> void:
	_add_section_title("PRESSÃO EXTRATIVA")
	var start := int(result.get("pressure_start", CityModel.START_PRESSURE))
	var current := int(result.get("pressure", start))
	var text := ""
	if final:
		var emergency_pressure := int(result.get("emergency_pressure", start))
		text = "Presente %d → emergência %d → ano +5 %d de 100" % [start, emergency_pressure, current]
	else:
		text = "Presente %d → depois das medidas %d de 100" % [start, current]
	_add_label(_result_content, text, 17, _pressure_color(current))
	var delta := int(result.get("pressure_delta", 0))
	if delta < 0:
		_add_label(_result_content,
			"A cidade reduziu a pressão extrativa em %d pontos. Menos combustível e menos material novo significam menos dependência de extração." % -delta,
			12, COLOR_ACTIVE, true)
	elif delta > 0:
		_add_label(_result_content,
			"A pressão extrativa subiu %d pontos. A continuidade foi comprada com mais extração, o que aumenta a vulnerabilidade no futuro." % delta,
			12, COLOR_DOWN, true)
	else:
		_add_label(_result_content,
			"A pressão extrativa ficou no mesmo nível. Houve continuidade, mas não redução da dependência de extração.",
			12, COLOR_MUTED, true)


func _add_choices_section(final: bool) -> void:
	_add_section_title("ESCOLHAS")
	var emergency_choices := model.get_choices(CityModel.PHASE_EMERGENCY)
	_add_choice_list("Hoje · emergência", emergency_choices)
	if final:
		var resilience_choices := model.get_choices(CityModel.PHASE_RESILIENCE)
		_add_choice_list("Ano +5 · resiliência", resilience_choices)
	if emergency_choices.is_empty() and (not final or model.get_choices(CityModel.PHASE_RESILIENCE).is_empty()):
		_add_label(_result_content, "Nenhuma medida foi instalada. O orçamento ficou intacto, mas os serviços ficaram sem cobertura.", 12, COLOR_MUTED, true)


func _add_choice_list(title: String, choices: Array[Dictionary]) -> void:
	if choices.is_empty():
		_add_label(_result_content, title + ": nenhuma medida instalada.", 12, COLOR_MUTED)
		return
	var parts := PackedStringArray()
	for choice in choices:
		var delta := int(choice.get("pressure_delta", 0))
		parts.append("%s (%d créditos, pressão %+d)" % [
			String(choice.get("title", "Medida")),
			int(choice.get("cost", 0)),
			delta,
		])
	_add_label(_result_content, title + ": " + "; ".join(parts) + ".", 12, COLOR_MUTED, true)


func _add_lessons_section(result: Dictionary, final: bool) -> void:
	_add_section_title("POR QUE ESTE RESULTADO")
	var lessons: PackedStringArray = result.get("lessons", PackedStringArray())
	for lesson in lessons:
		_add_label(_result_content, "• " + lesson, 12, COLOR_TEXT, true)
	if not final:
		_add_label(_result_content,
			"O próximo passo é transformar parte dessa emergência em infraestrutura: microrredes, eficiência e materiais reaproveitados.",
			12, COLOR_TEAL, true)


func _add_comparison_section(result: Dictionary, final: bool) -> void:
	if not final:
		return
	_add_section_title("COMPARAÇÃO")
	if _previous_result.is_empty():
		_add_label(_result_content,
			"Primeira tentativa registrada. Use “Jogar de novo” para testar outra estratégia e comparar serviços ativos, pressão extrativa e escolhas.",
			12, COLOR_MUTED, true)
		return
	var previous_active := int(_previous_result.get("active_count", 0))
	var current_active := int(result.get("active_count", 0))
	var previous_pressure := int(_previous_result.get("pressure", 0))
	var current_pressure := int(result.get("pressure", 0))
	var comparison := "Tentativa anterior: %d/%d serviços ativos, pressão %d/100. Agora: %d/%d serviços ativos, pressão %d/100." % [
		previous_active, CityModel.SERVICES.size(), previous_pressure,
		current_active, CityModel.SERVICES.size(), current_pressure,
	]
	if current_active > previous_active:
		comparison += " A nova estratégia protegeu mais serviços."
	elif current_active < previous_active:
		comparison += " A nova estratégia protegeu menos serviços."
	elif current_pressure < previous_pressure:
		comparison += " A cobertura ficou igual, mas com menos pressão extrativa."
	elif current_pressure > previous_pressure:
		comparison += " A cobertura ficou igual, mas com mais pressão extrativa."
	else:
		comparison += " O resultado ficou equivalente."
	_add_label(_result_content, comparison, 12, COLOR_TEXT, true)


func _add_campaign_section(final: bool) -> void:
	if not final or _campaign_lines.is_empty():
		return
	_add_section_title("REGISTRO DA CAMPANHA")
	for line in _campaign_lines:
		_add_label(_result_content, line, 11, Color(0.68, 0.8, 0.82, 1), true)


func _add_education_note() -> void:
	_add_section_title("NOTA EDUCATIVA")
	_add_label(_result_content,
		"A Malha Hélio e a viagem no tempo são ficção científica desta história. O risco real explorado aqui é a tempestade geomagnética: correntes induzidas em linhas longas podem danificar transformadores e interromper serviços. A simulação é simplificada para fins educativos; as soluções reais exigem estudo de rede, manutenção, armazenamento, eficiência e planejamento local.",
		11, Color(0.62, 0.74, 0.78, 1), true)


func _status_line(result: Dictionary) -> String:
	var parts := PackedStringArray()
	var services: Dictionary = result.get("services", {})
	for service in CityModel.SERVICES:
		if not services.has(service):
			continue
		var info: Dictionary = services[service]
		parts.append("%s %s" % [
			String(info.get("short_name", service)),
			String(info.get("status_label", "")),
		])
	return " · ".join(parts)


func _add_section_title(text: String) -> void:
	_add_label(_result_content, text, 13, COLOR_TEAL)
	var line := HSeparator.new()
	_result_content.add_child(line)


func _add_result_button(text: String, primary: bool, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(250, 46)
	button.pressed.connect(callback)
	_style_button(button, primary)
	_result_actions.add_child(button)
	return button


func _add_label(parent: Node, text: String, font_size: int, color: Color, wrap: bool = false) -> Label:
	var label := _make_label(text, font_size, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	parent.add_child(label)
	return label


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _status_color(status: String) -> Color:
	match status:
		"active":
			return COLOR_ACTIVE
		"partial":
			return COLOR_PARTIAL
		"down":
			return COLOR_DOWN
		_:
			return Color(0.55, 0.66, 0.7, 0.8)


func _pressure_color(value: int) -> Color:
	if value <= 25:
		return COLOR_ACTIVE
	if value <= 50:
		return COLOR_PARTIAL
	return COLOR_DOWN


func _pressure_hint(value: int) -> String:
	if value <= 25:
		return "extração sob controle"
	if value <= 50:
		return "a extração ainda pesa"
	if value <= 75:
		return "dependência alta"
	return "pressão crítica"


func _tag_color(tag: String) -> Color:
	match tag:
		"EMERGÊNCIA":
			return Color(1.0, 0.7, 0.38, 1)
		"EMERGÊNCIA DURÁVEL", "CAPACIDADE LOCAL":
			return Color(0.55, 0.9, 0.72, 1)
		"PROTEÇÃO DE REDE", "GERAÇÃO LIMPA", "EFICIÊNCIA", "CIRCULARIDADE", "ARMAZENAMENTO", "REDE":
			return Color(0.5, 0.86, 0.9, 1)
		"ARMADILHA":
			return COLOR_DOWN
	return COLOR_MUTED


func _style_button(button: Button, primary: bool) -> void:
	if button == null:
		return
	var normal_bg := Color(0.18, 0.13, 0.045, 0.96) if primary else Color(0.03, 0.075, 0.095, 0.96)
	var normal_border := COLOR_ACCENT if primary else Color(0.3, 0.58, 0.62, 0.8)
	var normal_text := Color(1.0, 0.9, 0.68, 1.0) if primary else COLOR_TEXT
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", normal_text)
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.97, 0.86, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(0.95, 0.82, 0.6, 1.0))
	button.add_theme_color_override("font_focus_color", normal_text)
	button.add_theme_color_override("font_disabled_color", Color(0.5, 0.58, 0.6, 0.8))
	button.add_theme_stylebox_override("normal", _make_button_style(normal_bg, normal_border, 1))
	button.add_theme_stylebox_override("hover", _make_button_style(
			Color(0.15, 0.12, 0.05, 1.0) if primary else Color(0.06, 0.13, 0.16, 1.0),
			COLOR_ACCENT if primary else COLOR_TEAL, 2))
	button.add_theme_stylebox_override("pressed", _make_button_style(
			Color(0.24, 0.18, 0.06, 1.0), COLOR_ACCENT, 2))
	button.add_theme_stylebox_override("focus", _make_button_style(
			Color(0.0, 0.0, 0.0, 0.0), COLOR_TEAL, 2))
	button.add_theme_stylebox_override("disabled", _make_button_style(
			Color(0.02, 0.04, 0.05, 0.75), Color(0.2, 0.3, 0.32, 0.5), 1))


func _make_button_style(fill: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(4)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style


func _make_panel_style(fill: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(4)
	return style
