extends EnemyBase
## Enxame Solar: pequeno, rápido e tenta cercar o jogador.

const BODY_COLOR := Color("ff6bc1")
const LABEL_COLOR := Color("ffb3e6")
const ORBIT_RADIUS := 76.0

var _orbit_offset := 0.0
var _time := 0.0
var _visual_angle := 0.0


func _ready() -> void:
	super._ready()
	_orbit_offset = randf_range(0.0, TAU)
	_time = randf_range(0.0, TAU)


func _behaviour(delta: float) -> void:
	_time += delta
	var player := get_player()
	if player == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var target := player.global_position + Vector2.from_angle(_orbit_offset + _time * 1.5) * ORBIT_RADIUS
	var to_target := target - global_position
	if to_target.length_squared() > 4.0:
		velocity = to_target.normalized() * move_speed
		move_and_slide()
		_visual_angle = lerp_angle(_visual_angle, velocity.angle() + PI * 0.5, minf(delta * 12.0, 1.0))
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, _visual_angle, Vector2.ONE)
	var hull := PackedVector2Array([Vector2(0, -11), Vector2(8, 0), Vector2(0, 11), Vector2(-8, 0)])
	draw_colored_polygon(hull, Color(0.32, 0.11, 0.28, 0.85))
	draw_polyline(_closed(hull), BODY_COLOR, 1.5, true)
	draw_circle(Vector2.ZERO, 2.5, LABEL_COLOR)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_centered_label("ENXAME", 24.0, LABEL_COLOR)
