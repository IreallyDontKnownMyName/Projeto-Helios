class_name CityModel
extends RefCounted
## Lógica pura da simulação da cidade.
##
## Não conhece UI, cenas ou combate. Pode ser testada no editor ou em modo
## headless. As duas fases do capítulo são:
##   1. hoje  — medidas de emergência para o primeiro apagão;
##   2. +5 anos — investimentos em resiliência para o próximo apagão.
##
## A pressão extrativa é um indicador separado da cobertura dos serviços. Ela
## sobe quando a cidade depende de mais combustível/mineração e cai com
## eficiência, reparo e reaproveitamento.

const PHASE_EMERGENCY := "emergency"
const PHASE_RESILIENCE := "resilience"
const PHASE_RESULT := "result"

const SERVICES: Array[String] = ["hospital", "water", "comms"]
const START_PRESSURE := 20
const EMERGENCY_BUDGET := 8
const RESILIENCE_BUDGET := 8
const EMERGENCY_FULL_POINTS := 2
const RESILIENCE_FULL_POINTS := 3
const FUTURE_CARRY_CAP := 1
const MAX_PRESSURE := 100

const SERVICE_INFO := {
	"hospital": {
		"name": "Hospital",
		"short_name": "Hospital",
		"subtitle": "UTI, pronto-socorro e centro cirúrgico",
	},
	"water": {
		"name": "Abastecimento de água",
		"short_name": "Água",
		"subtitle": "Bombas, reservatórios e postos de distribuição",
	},
	"comms": {
		"name": "Comunicações",
		"short_name": "Comunicações",
		"subtitle": "Alertas, rádio e coordenação dos serviços",
	},
}

const EMERGENCY_MEASURES := {
	"hospital_generator": {
		"title": "Gerador a diesel no hospital",
		"cost": 3,
		"site": "hospital",
		"points": {"hospital": 2},
		"future": {},
		"pressure_delta": 12,
		"summary": "Mantém UTI e centro cirúrgico por algumas horas.",
		"detail": "Depende de combustível entregue durante a crise. Não protege a rede no futuro.",
		"tag": "EMERGÊNCIA",
	},
	"water_handpump": {
		"title": "Bomba manual e reservatório",
		"cost": 2,
		"site": "water",
		"points": {"water": 2},
		"future": {"water": 1},
		"pressure_delta": 1,
		"summary": "Distribui água sem depender da rede elétrica.",
		"detail": "A estrutura e as equipes treinadas continuam úteis nos próximos anos.",
		"tag": "EMERGÊNCIA DURÁVEL",
	},
	"comms_radio": {
		"title": "Rádio de emergência com bateria",
		"cost": 2,
		"site": "comms",
		"points": {"comms": 2},
		"future": {"comms": 1},
		"pressure_delta": 2,
		"summary": "Mantém alertas e coordenação durante o apagão.",
		"detail": "As baterias exigem manutenção e reposição, mas a rede de rádio permanece.",
		"tag": "EMERGÊNCIA DURÁVEL",
	},
	"grid_hardening": {
		"title": "Proteção de transformadores",
		"cost": 3,
		"site": "all",
		"points": {"hospital": 1, "water": 1, "comms": 1},
		"future": {"hospital": 1, "water": 1, "comms": 1},
		"pressure_delta": 0,
		"summary": "Reduz correntes induzidas pela tempestade geomagnética.",
		"detail": "Medidas de proteção ajudam a reduzir a exposição dos equipamentos e a recuperar a rede.",
		"tag": "PROTEÇÃO DE REDE",
	},
	"solar_trailer": {
		"title": "Gerador solar móvel + bateria",
		"cost": 3,
		"site": "all",
		"points": {"hospital": 1, "water": 1, "comms": 1},
		"future": {},
		"pressure_delta": 4,
		"summary": "Alimenta cargas críticas enquanto houver sol e carga.",
		"detail": "A bateria é pequena e o equipamento móvel não substitui uma microrrede.",
		"tag": "EMERGÊNCIA",
	},
	"community_team": {
		"title": "Equipe comunitária de reparo",
		"cost": 2,
		"site": "all",
		"points": {"hospital": 1, "water": 1, "comms": 1},
		"future": {"hospital": 1, "water": 1, "comms": 1},
		"pressure_delta": 0,
		"summary": "Gente treinada e peças locais aceleram a volta dos serviços.",
		"detail": "É uma capacidade durável: conhecimento e manutenção continuam depois do apagão.",
		"tag": "CAPACIDADE LOCAL",
	},
	"fuel_reserve": {
		"title": "Reserva extra de combustível",
		"cost": 2,
		"site": "hospital",
		"points": {"hospital": 1, "water": 1},
		"future": {},
		"pressure_delta": 10,
		"summary": "Estende geradores e bombas por mais algumas horas.",
		"detail": "Compra tempo, mas aumenta a extração e não cria resiliência de longo prazo.",
		"tag": "EMERGÊNCIA",
	},
}

const RESILIENCE_MEASURES := {
	"solar_microgrid": {
		"title": "Microrrede solar com armazenamento",
		"cost": 5,
		"site": "all",
		"points": {"hospital": 2, "water": 1, "comms": 1},
		"pressure_delta": -3,
		"summary": "Uma rede local com painéis e baterias pode alimentar cargas críticas separada da rede principal.",
		"detail": "Reduz o uso de combustível. As baterias ainda exigem minerais; combine com reaproveitamento.",
		"tag": "GERAÇÃO LIMPA",
	},
	"efficiency": {
		"title": "Eficiência energética",
		"cost": 2,
		"site": "all",
		"points": {"hospital": 1, "water": 1, "comms": 1},
		"pressure_delta": -3,
		"summary": "Menos demanda para entregar os mesmos serviços.",
		"detail": "Iluminação eficiente, bombas melhores e gestão de carga reduzem a pressão sobre a rede.",
		"tag": "EFICIÊNCIA",
	},
	"reuse": {
		"title": "Reparo e reaproveitamento de materiais",
		"cost": 2,
		"site": "all",
		"points": {"hospital": 1, "water": 1, "comms": 1},
		"pressure_delta": -6,
		"summary": "Oficinas locais recuperam peças, cabos e baterias.",
		"detail": "Diminui a necessidade de extrair e importar material novo para cada reparo.",
		"tag": "CIRCULARIDADE",
	},
	"community_storage": {
		"title": "Armazenamento comunitário",
		"cost": 3,
		"site": "all",
		"points": {"hospital": 1, "water": 2, "comms": 1},
		"pressure_delta": 2,
		"summary": "Baterias e reservatórios distribuídos nos bairros.",
		"detail": "Aumenta a autonomia local. A fabricação de novas baterias tem custo extrativo.",
		"tag": "ARMAZENAMENTO",
	},
	"smart_grid": {
		"title": "Rede inteligente e proteção contra tempestades",
		"cost": 4,
		"site": "all",
		"points": {"hospital": 1, "water": 1, "comms": 2},
		"pressure_delta": -1,
		"summary": "Sensores, religamento automático e transformadores protegidos.",
		"detail": "Isola falhas e reduz o tempo de restauração depois da tempestade.",
		"tag": "REDE",
	},
	"wind_microgrid": {
		"title": "Microrrede eólica com armazenamento",
		"cost": 4,
		"site": "all",
		"points": {"hospital": 1, "water": 2, "comms": 1},
		"pressure_delta": -2,
		"summary": "A geração eólica complementa a solar quando há vento.",
		"detail": "Diversifica a geração local e reduz a dependência de combustível.",
		"tag": "GERAÇÃO LIMPA",
	},
	"extraction_boost": {
		"title": "Expansão extrativa emergencial",
		"cost": 2,
		"site": "all",
		"points": {"hospital": 2, "water": 2, "comms": 0},
		"pressure_delta": 20,
		"summary": "Mais mineração e combustível para sustentar a rede atual.",
		"detail": "Compra continuidade no curto prazo, deixa as comunicações de lado e aumenta a pressão extrativa.",
		"tag": "ARMADILHA",
	},
}

var phase: String = PHASE_EMERGENCY
var budget: int = EMERGENCY_BUDGET
var pressure: int = START_PRESSURE
var emergency_installed: Array[String] = []
var resilience_installed: Array[String] = []
var emergency_result: Dictionary = {}
var resilience_result: Dictionary = {}
var years_advanced: bool = false


func reset() -> void:
	phase = PHASE_EMERGENCY
	budget = EMERGENCY_BUDGET
	pressure = START_PRESSURE
	emergency_installed.clear()
	resilience_installed.clear()
	emergency_result.clear()
	resilience_result.clear()
	years_advanced = false


func is_emergency_phase() -> bool:
	return phase == PHASE_EMERGENCY


func is_resilience_phase() -> bool:
	return phase == PHASE_RESILIENCE


func has_tested_emergency() -> bool:
	return not emergency_result.is_empty()


func has_final_result() -> bool:
	return not resilience_result.is_empty()


func get_pressure() -> int:
	return clampi(pressure, 0, MAX_PRESSURE)


func get_pressure_delta() -> int:
	return get_pressure() - START_PRESSURE


func get_current_catalog() -> Dictionary:
	if phase == PHASE_RESILIENCE:
		return RESILIENCE_MEASURES
	if phase == PHASE_RESULT:
		return {}
	return EMERGENCY_MEASURES


func get_measure_ids() -> Array[String]:
	var ids: Array[String] = []
	for id in get_current_catalog().keys():
		ids.append(String(id))
	return ids


func get_measure(id: String) -> Dictionary:
	return get_current_catalog().get(id, {})


func is_installed(id: String) -> bool:
	if phase == PHASE_RESILIENCE:
		return resilience_installed.has(id)
	return emergency_installed.has(id)


func can_edit_plan() -> bool:
	return is_resilience_phase() or (is_emergency_phase() and not has_tested_emergency())


func can_install(id: String) -> bool:
	if not can_edit_plan() or not get_current_catalog().has(id) or is_installed(id):
		return false
	return int(get_measure(id).get("cost", 0)) <= budget


func install(id: String) -> bool:
	if not can_install(id):
		return false
	var info := get_measure(id)
	budget -= int(info.get("cost", 0))
	pressure += int(info.get("pressure_delta", 0))
	if phase == PHASE_RESILIENCE:
		resilience_installed.append(id)
	else:
		emergency_installed.append(id)
	return true


func remove_measure(id: String) -> bool:
	if not can_edit_plan() or not is_installed(id):
		return false
	var info := get_measure(id)
	budget += int(info["cost"])
	pressure -= int(info["pressure_delta"])
	var installed := resilience_installed if is_resilience_phase() else emergency_installed
	installed.erase(id)
	return true


func get_service_statuses() -> Dictionary:
	var result := resilience_result if has_final_result() else _build_result(phase)
	var services: Dictionary = result["services"]
	var statuses := {}
	for service in SERVICES:
		statuses[service] = services[service]["status"]
	return statuses


func get_installed_ids(for_phase: String = "") -> Array[String]:
	if for_phase == PHASE_EMERGENCY:
		return emergency_installed.duplicate()
	if for_phase == PHASE_RESILIENCE:
		return resilience_installed.duplicate()
	var all_ids: Array[String] = []
	all_ids.append_array(emergency_installed)
	all_ids.append_array(resilience_installed)
	return all_ids


func get_installed_titles(for_phase: String) -> PackedStringArray:
	var titles := PackedStringArray()
	var source := emergency_installed if for_phase == PHASE_EMERGENCY else resilience_installed
	var catalog := EMERGENCY_MEASURES if for_phase == PHASE_EMERGENCY else RESILIENCE_MEASURES
	for id in source:
		titles.append(String(catalog[id].get("title", id)))
	return titles


func get_choices(for_phase: String) -> Array[Dictionary]:
	var choices: Array[Dictionary] = []
	var source := emergency_installed if for_phase == PHASE_EMERGENCY else resilience_installed
	var catalog := EMERGENCY_MEASURES if for_phase == PHASE_EMERGENCY else RESILIENCE_MEASURES
	for id in source:
		var info: Dictionary = catalog[id]
		choices.append({
			"id": id,
			"title": String(info.get("title", id)),
			"cost": int(info.get("cost", 0)),
			"pressure_delta": int(info.get("pressure_delta", 0)),
		})
	return choices


func get_total_cost(for_phase: String) -> int:
	var total := 0
	for id in get_installed_ids(for_phase):
		var catalog := EMERGENCY_MEASURES if for_phase == PHASE_EMERGENCY else RESILIENCE_MEASURES
		total += int(catalog[id].get("cost", 0))
	return total


func test_emergency_blackout() -> Dictionary:
	if phase != PHASE_EMERGENCY:
		return emergency_result
	emergency_result = _build_result(PHASE_EMERGENCY)
	return emergency_result


func advance_years() -> bool:
	if phase != PHASE_EMERGENCY or emergency_result.is_empty():
		return false
	phase = PHASE_RESILIENCE
	budget = RESILIENCE_BUDGET
	years_advanced = true
	return true


func test_resilience_blackout() -> Dictionary:
	if phase != PHASE_RESILIENCE or not years_advanced:
		return resilience_result
	resilience_result = _build_result(PHASE_RESILIENCE)
	phase = PHASE_RESULT
	return resilience_result


func get_emergency_result() -> Dictionary:
	return emergency_result


func get_final_result() -> Dictionary:
	return resilience_result


func get_status_label(status: String) -> String:
	match status:
		"active":
			return "ATIVO"
		"partial":
			return "PARCIAL"
		"down":
			return "SEM COBERTURA"
		_:
			return "EM PREPARAÇÃO"


func get_pressure_band() -> String:
	var value := get_pressure()
	if value <= 25:
		return "BAIXA"
	if value <= 50:
		return "MODERADA"
	if value <= 75:
		return "ALTA"
	return "CRÍTICA"


func get_campaign_lesson() -> String:
	if has_final_result():
		var result := resilience_result
		if int(result.get("active_count", 0)) == SERVICES.size() and get_pressure_delta() < 0:
			return "A cidade manteve os serviços essenciais ao longo dos anos e passou a depender menos de nova extração."
		if int(result.get("active_count", 0)) == SERVICES.size():
			return "Os três serviços continuam ativos, mas a continuidade ainda tem um custo extrativo. Ganhar tempo não é o mesmo que reduzir a dependência."
		return "Nem todos os serviços continuam ativos. Medidas de emergência compram tempo; sem investimento em infraestrutura, a lacuna volta no próximo apagão."
	return "Medidas de emergência mantêm serviços por horas. A pergunta dos próximos anos é como manter o essencial sem repetir a extração que causou a crise."


func _build_result(kind: String) -> Dictionary:
	var points := {}
	var contributions := {}
	for service in SERVICES:
		points[service] = 0
		contributions[service] = []

	if kind == PHASE_EMERGENCY:
		_add_measure_points(EMERGENCY_MEASURES, emergency_installed, points, contributions, "emergência")
	else:
		_add_carried_points(points, contributions)
		_add_measure_points(RESILIENCE_MEASURES, resilience_installed, points, contributions, "investimento")

	var services := {}
	var active_count := 0
	var partial_count := 0
	var down_count := 0
	var threshold := EMERGENCY_FULL_POINTS if kind == PHASE_EMERGENCY else RESILIENCE_FULL_POINTS
	for service in SERVICES:
		var value := int(points.get(service, 0))
		var status := "down"
		if value >= threshold:
			status = "active"
			active_count += 1
		elif value > 0:
			status = "partial"
			partial_count += 1
		else:
			down_count += 1
		var info: Dictionary = SERVICE_INFO[service]
		services[service] = {
			"points": value,
			"threshold": threshold,
			"status": status,
			"status_label": get_status_label(status),
			"name": String(info.get("name", service)),
			"short_name": String(info.get("short_name", service)),
			"subtitle": String(info.get("subtitle", "")),
			"contributions": contributions[service],
			"reason": _build_reason(service, value, threshold, contributions[service]),
		}

	var choices := get_choices(kind)
	var lessons := _build_lessons(kind, services, active_count)
	var summary := ""
	if kind == PHASE_RESILIENCE:
		if active_count == SERVICES.size() and get_pressure_delta() < 0:
			summary = "A cidade manteve os serviços essenciais ao longo dos anos e passou a depender menos de nova extração."
		elif active_count == SERVICES.size():
			summary = "Os três serviços continuam ativos, mas a continuidade ainda tem um custo extrativo. Ganhar tempo não é o mesmo que reduzir a dependência."
		else:
			summary = "Nem todos os serviços continuam ativos. Medidas de emergência compram tempo; sem investimento em infraestrutura, a lacuna volta no próximo apagão."
	else:
		summary = "O primeiro teste mostra quem tem energia de emergência suficiente para atravessar a tempestade."
	return {
		"kind": kind,
		"year_label": "Hoje" if kind == PHASE_EMERGENCY else "Ano +5",
		"services": services,
		"points": points,
		"active_count": active_count,
		"partial_count": partial_count,
		"down_count": down_count,
		"choices": choices,
		"choice_titles": get_installed_titles(kind),
		"total_cost": get_total_cost(kind),
		"budget_left": budget,
		"pressure": get_pressure(),
		"pressure_band": get_pressure_band(),
		"pressure_start": START_PRESSURE,
		"pressure_delta": get_pressure_delta(),
		"emergency_pressure": emergency_result.get("pressure", get_pressure()),
		"lessons": lessons,
		"summary": summary,
	}


func _add_measure_points(
	catalog: Dictionary,
	installed: Array[String],
	points: Dictionary,
	contributions: Dictionary,
	source_kind: String
) -> void:
	for id in installed:
		var info: Dictionary = catalog[id]
		var effects: Dictionary = info.get("points", {})
		for service in effects:
			var value := int(effects.get(service, 0))
			if value <= 0:
				continue
			points[service] = int(points.get(service, 0)) + value
			contributions[service].append({
				"title": String(info.get("title", id)),
				"points": value,
				"kind": source_kind,
			})


func _add_carried_points(points: Dictionary, contributions: Dictionary) -> void:
	var carried := {}
	for service in SERVICES:
		carried[service] = 0
	for id in emergency_installed:
		var info: Dictionary = EMERGENCY_MEASURES[id]
		var future: Dictionary = info.get("future", {})
		for service in future:
			var room := FUTURE_CARRY_CAP - int(carried.get(service, 0))
			var value := mini(int(future.get(service, 0)), room)
			if value <= 0:
				continue
			carried[service] = int(carried.get(service, 0)) + value
			points[service] = int(points.get(service, 0)) + value
			contributions[service].append({
				"title": "Base durável: %s" % String(info.get("title", id)),
				"points": value,
				"kind": "capacidade local",
			})


func _build_reason(service: String, points: int, threshold: int, contributions: Array) -> String:
	var parts := PackedStringArray()
	for contribution in contributions:
		parts.append("%s (+%d)" % [String(contribution.get("title", "Medida")), int(contribution.get("points", 0))])
	var contributors := ""
	if not parts.is_empty():
		contributors = " Contribuíram: " + ", ".join(parts) + "."
	var service_name := String(SERVICE_INFO.get(service, {}).get("name", service))
	if points >= threshold:
		return "Ativo: %s alcançou %d de %d pontos de cobertura.%s" % [service_name, points, threshold, contributors]
	if points > 0:
		return "Parcial: %s tem %d de %d pontos. Faltou uma fonte própria ou armazenamento para fechar a lacuna.%s" % [service_name, points, threshold, contributors]
	return "Sem cobertura: nenhuma medida durável protegeu %s. Um gerador a diesel isolado não conta como resiliência depois de cinco anos." % service_name


func _build_lessons(kind: String, services: Dictionary, active_count: int) -> PackedStringArray:
	var lessons := PackedStringArray()
	if kind == PHASE_EMERGENCY:
		lessons.append("Energia de emergência mantém o essencial por horas. Ela compra tempo, mas depende de combustível, baterias e equipes.")
		var emergency_pressure := 0
		for id in emergency_installed:
			emergency_pressure += int(EMERGENCY_MEASURES[id].get("pressure_delta", 0))
		if emergency_pressure > 0:
			lessons.append("As medidas escolhidas aumentaram a pressão extrativa em %d pontos." % emergency_pressure)
		else:
			lessons.append("As medidas escolhidas não aumentaram a pressão extrativa.")
		if active_count < SERVICES.size():
			lessons.append("Um serviço sem cobertura hoje é um alerta: a cidade precisa decidir o que não pode ficar sem energia.")
		return lessons

	lessons.append("Resiliência é a capacidade de manter os serviços ao longo dos anos, com manutenção, peças e geração local.")
	for id in resilience_installed:
		var info: Dictionary = RESILIENCE_MEASURES[id]
		var delta := int(info.get("pressure_delta", 0))
		if delta < 0:
			lessons.append("%s reduziu a pressão extrativa em %d pontos." % [String(info.get("title", id)), -delta])
		elif delta > 0:
			lessons.append("%s aumentou a pressão extrativa em %d pontos." % [String(info.get("title", id)), delta])
	for id in emergency_installed:
		var info: Dictionary = EMERGENCY_MEASURES[id]
		var future: Dictionary = info.get("future", {})
		var future_total := 0
		for value in future.values():
			future_total += int(value)
		if future_total == 0:
			lessons.append("%s protegeu serviços hoje, mas não foi contado como resiliência depois de cinco anos." % String(info.get("title", id)))
	for service in SERVICES:
		if String(services[service].get("status", "")) == "active":
			continue
		lessons.append("No ano +5, %s ainda não tem cobertura plena. A emergência não foi convertida em infraestrutura." % String(services[service].get("name", service)))
	var final_delta := get_pressure_delta()
	if final_delta < 0:
		lessons.append("No total, a cidade reduziu a pressão extrativa em %d pontos em relação ao presente." % -final_delta)
	elif final_delta > 0:
		lessons.append("No total, a pressão extrativa subiu %d pontos. A continuidade foi comprada com mais extração." % final_delta)
	else:
		lessons.append("A pressão extrativa ficou no mesmo nível do presente: houve continuidade, mas não redução da dependência.")
	if active_count == SERVICES.size():
		lessons.append("Os três serviços continuam ativos no teste do ano +5. O resultado veio das escolhas de longo prazo, não só do gerador de emergência.")
	return lessons
