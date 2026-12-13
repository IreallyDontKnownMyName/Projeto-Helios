extends Node2D
## Efeito visual curto desenhado por código (placeholder até a arte final).

enum Kind { BURST, BOLT, SPARK }

var kind: Kind = Kind.SPARK
var color := Color.WHITE
var duration := 0.2
var radius := 12.0
var width := 3.0
## Pontos em coordenadas globais, usados por BOLT.
var points_global := PackedVector2Array()

var _time := 0.0
var _seed := 0.0


func _ready() -> void:
	z_index = 5
	_seed = randf() * TAU


func _process(delta: float) -> void:
	_time += delta
	if _time >= duration:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := clampf(_time / duration, 0.0, 1.0)
	var fade := 1.0 - t
	match kind:
		Kind.BURST:
			var r := radius * (0.35 + 0.65 * t)
			draw_circle(Vector2.ZERO, r, Color(color, 0.28 * fade))
			draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, Color(color, fade), 5.0 * fade + 1.0)
			draw_arc(Vector2.ZERO, r * 0.6, 0.0, TAU, 32, Color(1, 1, 1, 0.6 * fade), 2.0)
		Kind.BOLT:
			var local := PackedVector2Array()
			for point in points_global:
				local.append(to_local(point))
			if local.size() >= 2:
				draw_polyline(local, Color(color, 0.35 * fade), width * 3.0)
				draw_polyline(local, Color(color, fade), width)
				draw_polyline(local, Color(1, 1, 1, fade), maxf(width * 0.4, 1.0))
		Kind.SPARK:
			for i in 6:
				var dir := Vector2.from_angle(_seed + TAU * i / 6.0)
				draw_line(dir * radius * t * 0.5, dir * radius * (0.5 + t), Color(color, fade), 2.0)
