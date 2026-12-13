class_name CityMapView
extends Control
## Mapa geométrico provisório da cidade.
##
## Desenha bairros, vias e os três serviços essenciais. As medidas instaladas
## aparecem como ícones simples; nenhum asset externo é necessário.

const SERVICE_POSITIONS := {
	"hospital": Vector2(0.23, 0.38),
	"water": Vector2(0.74, 0.31),
	"comms": Vector2(0.53, 0.72),
}

const STATUS_COLORS := {
	"active": Color("62e6a7"),
	"partial": Color("ffc85c"),
	"down": Color("ff6b6b"),
	"": Color(0.62, 0.72, 0.82, 0.55),
}

const STATUS_LABELS := {
	"active": "ATIVO",
	"partial": "PARCIAL",
	"down": "SEM COBERTURA",
}

const BLOCKS := [
	Rect2(0.06, 0.08, 0.17, 0.14),
	Rect2(0.30, 0.08, 0.13, 0.16),
	Rect2(0.48, 0.08, 0.18, 0.12),
	Rect2(0.72, 0.08, 0.19, 0.13),
	Rect2(0.07, 0.57, 0.18, 0.16),
	Rect2(0.31, 0.61, 0.14, 0.17),
	Rect2(0.68, 0.57, 0.20, 0.20),
	Rect2(0.84, 0.34, 0.10, 0.16),
]

var services: Dictionary = {}
var installed_ids: Array[String] = []
var phase: String = "emergency"
var storm_active: bool = false
var _pulse: float = 0.0


func set_state(new_services: Dictionary, new_installed: Array, new_phase: String, storm: bool) -> void:
	services = new_services.duplicate(true)
	installed_ids.clear()
	for id in new_installed:
		installed_ids.append(String(id))
	phase = new_phase
	storm_active = storm
	set_process(storm_active)
	queue_redraw()


func _process(delta: float) -> void:
	_pulse += delta
	queue_redraw()


func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	var view := size
	if view.x < 100.0 or view.y < 100.0:
		return

	draw_rect(Rect2(Vector2.ZERO, view), Color("07131a"))
	_draw_grid(view)
	_draw_storm(view)
	_draw_blocks(view)
	_draw_roads(view)
	_draw_infrastructure(view)
	_draw_services(view, font)
	_draw_storm_overlay(view, font)


func _draw_grid(view: Vector2) -> void:
	for x in range(0, int(view.x), 34):
		draw_line(Vector2(x, 0), Vector2(x, view.y), Color(0.18, 0.55, 0.64, 0.06), 1.0)
	for y in range(0, int(view.y), 34):
		draw_line(Vector2(0, y), Vector2(view.x, y), Color(0.18, 0.55, 0.64, 0.06), 1.0)
	draw_circle(view * Vector2(0.5, 0.5), view.y * 0.46, Color(0.05, 0.22, 0.28, 0.10))


func _draw_blocks(view: Vector2) -> void:
	for block in BLOCKS:
		var rect := Rect2(block.position * view, block.size * view)
		draw_rect(rect, Color(0.09, 0.16, 0.20, 0.72))
		draw_rect(rect, Color(0.22, 0.61, 0.68, 0.18), false, 1.0)
		for index in 3:
			var window_y := rect.position.y + rect.size.y * (0.28 + 0.22 * float(index))
			draw_line(
				Vector2(rect.position.x + rect.size.x * 0.18, window_y),
				Vector2(rect.position.x + rect.size.x * 0.82, window_y),
				Color(0.45, 0.85, 0.86, 0.12),
				1.0
			)


func _draw_roads(view: Vector2) -> void:
	var horizontal := [
		view.y * 0.28,
		view.y * 0.53,
		view.y * 0.82,
	]
	var vertical := [
		view.x * 0.27,
		view.x * 0.50,
		view.x * 0.79,
	]
	for y in horizontal:
		draw_rect(Rect2(0, y - 8.0, view.x, 16.0), Color(0.08, 0.12, 0.14, 0.95))
		draw_line(Vector2(0, y), Vector2(view.x, y), Color(0.34, 0.58, 0.62, 0.32), 1.0)
	for x in vertical:
		draw_rect(Rect2(x - 8.0, 0, 16.0, view.y), Color(0.08, 0.12, 0.14, 0.95))
		draw_line(Vector2(x, 0), Vector2(x, view.y), Color(0.34, 0.58, 0.62, 0.32), 1.0)
	for index in 9:
		var x := view.x * (0.08 + 0.105 * float(index))
		draw_line(Vector2(x, view.y * 0.53), Vector2(x + view.x * 0.04, view.y * 0.53),
			Color(0.82, 0.72, 0.34, 0.35), 2.0)


func _draw_services(view: Vector2, font: Font) -> void:
	for service in SERVICE_POSITIONS:
		var center: Vector2 = SERVICE_POSITIONS[service] * view
		var forecast: Dictionary = services.get(service, {})
		var status := String(forecast.get("status", ""))
		var color: Color = STATUS_COLORS.get(status, STATUS_COLORS[""])
		draw_circle(center, 34.0, Color(color.r, color.g, color.b, 0.09))
		draw_arc(center, 31.0, 0.0, TAU, 32, color, 2.0)
		if status == "active":
			draw_arc(center, 38.0, -_pulse * 1.2, -_pulse * 1.2 + PI * 1.5, 24,
				Color(color.r, color.g, color.b, 0.35), 1.5)
		_draw_service_icon(service, center, color)
		var info: Dictionary = CityModel.SERVICE_INFO.get(service, {})
		var display := String(info.get("short_name", service))
		var status_text := String(STATUS_LABELS.get(status, ""))
		_draw_centered(font, display.to_upper(), center + Vector2(0, 49), 12,
			Color(0.86, 0.93, 0.96, 0.92))
		if not status_text.is_empty():
			status_text += "  %d/%d" % [int(forecast["points"]), int(forecast["threshold"])]
			_draw_centered(font, status_text, center + Vector2(0, 64), 10, color)


func _draw_service_icon(service: String, center: Vector2, color: Color) -> void:
	match service:
		"hospital":
			draw_rect(Rect2(center - Vector2(10, 3), Vector2(20, 6)), color)
			draw_rect(Rect2(center - Vector2(3, 10), Vector2(6, 20)), color)
		"water":
			var drop := PackedVector2Array([
				center + Vector2(0, -14),
				center + Vector2(11, 4),
				center + Vector2(0, 13),
				center + Vector2(-11, 4),
			])
			draw_colored_polygon(drop, Color(color.r, color.g, color.b, 0.75))
			draw_circle(center, 8.0, Color(0.03, 0.12, 0.16, 0.95))
		"comms":
			draw_line(center + Vector2(0, 12), center + Vector2(0, -9), color, 2.0)
			draw_arc(center + Vector2(0, -9), 9.0, -PI * 0.8, -PI * 0.2, 12, color, 2.0)
			draw_arc(center + Vector2(0, -9), 16.0, -PI * 0.82, -PI * 0.18, 16, color, 2.0)
			draw_circle(center + Vector2(0, 12), 4.0, color)


func _draw_infrastructure(view: Vector2) -> void:
	for id in installed_ids:
		match id:
			"hospital_generator":
				_draw_generator(view * Vector2(0.13, 0.28))
			"fuel_reserve":
				_draw_barrel(view * Vector2(0.34, 0.37))
			"water_handpump":
				_draw_handpump(view * Vector2(0.81, 0.46))
			"comms_radio":
				_draw_antenna(view * Vector2(0.63, 0.78))
			"grid_hardening":
				_draw_shield(view * Vector2(0.48, 0.45))
			"solar_trailer":
				_draw_solar_panel(view * Vector2(0.43, 0.85), Color("ffd166"))
			"community_team":
				_draw_people(view * Vector2(0.59, 0.37))
			"solar_microgrid":
				_draw_solar_farm(view * Vector2(0.12, 0.78))
			"efficiency":
				_draw_efficiency(view)
			"reuse":
				_draw_recycle(view * Vector2(0.39, 0.47))
			"community_storage":
				_draw_battery(view * Vector2(0.83, 0.62))
			"smart_grid":
				_draw_smart_grid(view)
			"wind_microgrid":
				_draw_wind_turbines(view)
			"extraction_boost":
				_draw_extraction(view * Vector2(0.88, 0.75))


func _draw_generator(position: Vector2) -> void:
	draw_rect(Rect2(position - Vector2(10, 6), Vector2(20, 12)), Color(0.82, 0.52, 0.18, 0.9))
	draw_rect(Rect2(position - Vector2(10, 6), Vector2(20, 12)), Color("ffd166"), false, 1.0)
	draw_polyline(PackedVector2Array([
		position + Vector2(-5, -2), position + Vector2(0, 2), position + Vector2(-2, 4),
		position + Vector2(5, -3),
	]), Color("fff3bd"), 1.5)


func _draw_barrel(position: Vector2) -> void:
	draw_rect(Rect2(position - Vector2(6, 9), Vector2(12, 18)), Color(0.45, 0.3, 0.2, 0.9))
	draw_rect(Rect2(position - Vector2(6, 9), Vector2(12, 18)), Color("ffb45c"), false, 1.0)
	draw_line(position + Vector2(-6, -3), position + Vector2(6, -3), Color("ffb45c"), 1.0)
	draw_line(position + Vector2(-6, 3), position + Vector2(6, 3), Color("ffb45c"), 1.0)


func _draw_handpump(position: Vector2) -> void:
	draw_line(position + Vector2(0, 10), position + Vector2(0, -8), Color("71d7ff"), 3.0)
	draw_line(position + Vector2(0, -8), position + Vector2(10, -3), Color("71d7ff"), 2.0)
	draw_circle(position + Vector2(0, 11), 4.0, Color("71d7ff"))


func _draw_antenna(position: Vector2) -> void:
	draw_line(position + Vector2(0, 10), position + Vector2(0, -12), Color("b6f4ff"), 2.0)
	draw_arc(position + Vector2(0, -12), 7.0, -PI, 0.0, 10, Color("b6f4ff"), 1.5)
	draw_arc(position + Vector2(0, -12), 12.0, -PI, 0.0, 12, Color(0.7, 0.95, 1.0, 0.55), 1.0)


func _draw_shield(position: Vector2) -> void:
	var shield := PackedVector2Array([
		position + Vector2(0, -11), position + Vector2(10, -5), position + Vector2(8, 6),
		position + Vector2(0, 12), position + Vector2(-8, 6), position + Vector2(-10, -5),
	])
	draw_colored_polygon(shield, Color(0.35, 0.88, 0.68, 0.20))
	draw_polyline(_closed(shield), Color("62e6a7"), 1.5, true)


func _draw_solar_panel(position: Vector2, color: Color) -> void:
	draw_rect(Rect2(position - Vector2(13, 8), Vector2(26, 16)), Color(color.r, color.g, color.b, 0.25))
	draw_rect(Rect2(position - Vector2(13, 8), Vector2(26, 16)), color, false, 1.0)
	draw_line(position + Vector2(-13, 0), position + Vector2(13, 0), color, 1.0)
	draw_line(position + Vector2(0, -8), position + Vector2(0, 8), color, 1.0)


func _draw_people(position: Vector2) -> void:
	for offset in [Vector2(-8, 2), Vector2(0, -4), Vector2(8, 2)]:
		draw_circle(position + offset, 3.0, Color("62e6a7"))
		draw_line(position + offset + Vector2(0, 4), position + offset + Vector2(0, 10), Color("62e6a7"), 2.0)


func _draw_solar_farm(position: Vector2) -> void:
	for index in 3:
		_draw_solar_panel(position + Vector2(index * 18, 0), Color("ffd166"))
	draw_line(position + Vector2(-6, 12), position + Vector2(42, 12), Color("ffd166"), 2.0)


func _draw_efficiency(view: Vector2) -> void:
	for block in BLOCKS:
		if block.size.x < 0.15:
			continue
		var rect := Rect2(block.position * view, block.size * view)
		draw_rect(rect.grow(4.0), Color(0.38, 0.9, 0.65, 0.35), false, 2.0)


func _draw_recycle(position: Vector2) -> void:
	draw_arc(position, 10.0, 0.25, 2.4, 16, Color("8ce99a"), 2.0)
	draw_arc(position, 10.0, 3.4, 5.6, 16, Color("8ce99a"), 2.0)
	var arrow := position + Vector2(8.0, 6.0)
	draw_colored_polygon(PackedVector2Array([
		arrow, arrow + Vector2(5, -2), arrow + Vector2(3, 5),
	]), Color("8ce99a"))


func _draw_battery(position: Vector2) -> void:
	draw_rect(Rect2(position - Vector2(10, 8), Vector2(20, 16)), Color(0.25, 0.5, 0.45, 0.85))
	draw_rect(Rect2(position - Vector2(10, 8), Vector2(20, 16)), Color("62e6a7"), false, 1.0)
	draw_rect(Rect2(position + Vector2(10, -3), Vector2(3, 6)), Color("62e6a7"))
	draw_polyline(PackedVector2Array([
		position + Vector2(-4, -4), position + Vector2(2, 0), position + Vector2(-2, 1),
		position + Vector2(4, 5),
	]), Color("d8fff0"), 1.5)


func _draw_smart_grid(view: Vector2) -> void:
	var nodes := [
		view * Vector2(0.20, 0.18), view * Vector2(0.50, 0.22),
		view * Vector2(0.80, 0.18), view * Vector2(0.50, 0.48),
	]
	for index in nodes.size() - 1:
		draw_line(nodes[index], nodes[index + 1], Color(0.35, 0.85, 0.9, 0.35), 1.0)
	for node in nodes:
		draw_circle(node, 3.0, Color("8be9fd"))


func _draw_wind_turbines(view: Vector2) -> void:
	for index in 2:
		var base := view * Vector2(0.10 + 0.055 * float(index), 0.20 + 0.04 * float(index))
		draw_line(base, base + Vector2(0, -28), Color("b6f4ff"), 2.0)
		draw_line(base + Vector2(0, -28), base + Vector2(-12, -36), Color("b6f4ff"), 1.5)
		draw_line(base + Vector2(0, -28), base + Vector2(12, -34), Color("b6f4ff"), 1.5)
		draw_line(base + Vector2(0, -28), base + Vector2(2, -14), Color("b6f4ff"), 1.5)


func _draw_extraction(position: Vector2) -> void:
	draw_rect(Rect2(position - Vector2(15, 12), Vector2(30, 24)), Color(0.26, 0.22, 0.22, 0.9))
	draw_rect(Rect2(position - Vector2(15, 12), Vector2(30, 24)), Color("ff7a59"), false, 1.0)
	for index in 2:
		var x := position.x - 7.0 + 14.0 * float(index)
		draw_rect(Rect2(Vector2(x - 3, position.y - 20), Vector2(6, 14)), Color(0.4, 0.33, 0.3, 0.95))
		draw_circle(Vector2(x, position.y - 22), 5.0, Color(0.55, 0.3, 0.25, 0.35))


func _draw_storm(view: Vector2) -> void:
	if not storm_active:
		return
	var alpha := 0.10 + 0.06 * sin(_pulse * 5.0)
	draw_rect(Rect2(Vector2.ZERO, view), Color(0.25, 0.55, 0.80, alpha))


func _draw_storm_overlay(view: Vector2, font: Font) -> void:
	if not storm_active:
		return
	_draw_centered(font, "TEMPESTADE GEOMAGNÉTICA", Vector2(view.x * 0.5, 18.0), 12,
		Color(0.55, 0.86, 1.0, 0.7))
	var flash := 0.42 + 0.22 * sin(_pulse * 9.0)
	var bolt := PackedVector2Array([
		Vector2(view.x * 0.18, 0), Vector2(view.x * 0.15, view.y * 0.16),
		Vector2(view.x * 0.20, view.y * 0.14), Vector2(view.x * 0.12, view.y * 0.36),
	])
	draw_polyline(bolt, Color(0.62, 0.88, 1.0, flash), 2.0)
	var bolt2 := PackedVector2Array([
		Vector2(view.x * 0.86, 0), Vector2(view.x * 0.82, view.y * 0.12),
		Vector2(view.x * 0.88, view.y * 0.10), Vector2(view.x * 0.80, view.y * 0.30),
	])
	draw_polyline(bolt2, Color(0.62, 0.88, 1.0, flash * 0.8), 1.5)


func _draw_centered(font: Font, text: String, center: Vector2, font_size: int, color: Color) -> void:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, center - Vector2(width * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT,
		-1, font_size, color)


func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var closed := points.duplicate()
	if closed.is_empty():
		return closed
	closed.append(closed[0])
	return closed
