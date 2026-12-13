extends EnemyBase
## Drone de Manutenção: avança devagar e atira em linha reta.

const SHOT_INTERVAL := 2.4
const SHOT_SPEED := 200.0
const BODY_COLOR := Color("5fe6ff")
const LABEL_COLOR := Color("a9f3ff")

var _shot_timer := 0.0
var _weave_time := 0.0
var _visual_angle := 0.0


func _ready() -> void:
	super._ready()
	_shot_timer = randf_range(0.9, 1.8)
	_weave_time = randf_range(0.0, TAU)


func _behaviour(delta: float) -> void:
	_weave_time += delta
	var player := get_player()
	if player == null:
		velocity = Vector2.ZERO
		move_and_slide()
		queue_redraw()
		return

	var to_player := player.global_position - global_position
	if to_player.length_squared() < 1.0:
		return
	var chase := to_player.normalized()
	var move_direction := (chase + chase.orthogonal() * sin(_weave_time * 2.0) * 0.28).normalized()
	velocity = move_direction * move_speed
	move_and_slide()

	_visual_angle = lerp_angle(_visual_angle, chase.angle() + PI * 0.5, minf(delta * 8.0, 1.0))
	_shot_timer -= delta
	if _shot_timer <= 0.0:
		_shot_timer = SHOT_INTERVAL + randf_range(-0.25, 0.35)
		fire_bullet(chase, SHOT_SPEED, 1.0, BODY_COLOR, 5.0)
	queue_redraw()


func _draw() -> void:
	draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 28, Color(0.37, 0.90, 1.0, 0.18), 1.0, true)
	draw_set_transform(Vector2.ZERO, _visual_angle, Vector2.ONE)
	var hull := PackedVector2Array([Vector2(0, -18), Vector2(15, 13), Vector2(-15, 13)])
	draw_colored_polygon(hull, Color(0.08, 0.42, 0.52, 0.62))
	draw_polyline(_closed(hull), BODY_COLOR, 2.0, true)
	draw_circle(Vector2.ZERO, 4.0, Color("e4fcff"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_centered_label("DRONE", 31.0, LABEL_COLOR)
