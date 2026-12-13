extends Node2D
## Efeito visual curto desenhado por código (placeholder até a arte final).

enum Kind { BURST, BOLT, SPARK }

const SMALL_EXPLOSION := preload("res://assets/art/effects/explosion_small.png")
const LARGE_EXPLOSION := preload("res://assets/art/effects/explosion_large.png")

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
			texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			draw_texture_rect(LARGE_EXPLOSION, Rect2(-radius, -radius, radius * 2, radius * 2), false)
		Kind.BOLT:
			var local := PackedVector2Array()
			for point in points_global:
				local.append(to_local(point))
			if local.size() >= 2:
				draw_polyline(local, Color(color, 0.35 * fade), width * 3.0)
				draw_polyline(local, Color(color, fade), width)
				draw_polyline(local, Color(1, 1, 1, fade), maxf(width * 0.4, 1.0))
		Kind.SPARK:
			texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			draw_texture_rect(SMALL_EXPLOSION, Rect2(-radius * 0.5, -radius * 0.5, radius, radius), false)
