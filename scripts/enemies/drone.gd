extends EnemyBase
## Drone: perseguidor leve com zigue-zague suave. Contato corpo a corpo.

const BODY_COLOR := Color("5fe6ff")
const CORE_COLOR := Color("e4fcff")
const LABEL_COLOR := Color("a9f3ff")

var _weave_time: float = 0.0
var _visual_angle: float = 0.0


func _ready() -> void:
	super._ready()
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
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var chase_direction := to_player.normalized()
	var weave := sin(_weave_time * 3.6) * 0.55
	var move_direction := (chase_direction + chase_direction.orthogonal() * weave).normalized()
	velocity = move_direction * move_speed
	move_and_slide()

	var target_angle := chase_direction.angle() + PI * 0.5
	_visual_angle = lerp_angle(_visual_angle, target_angle, minf(delta * 10.0, 1.0))
	queue_redraw()


func _draw() -> void:
	draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 28, Color(0.37, 0.90, 1.0, 0.18), 1.0, true)

	draw_set_transform(Vector2.ZERO, _visual_angle, Vector2.ONE)
	var hull := PackedVector2Array([
		Vector2(0.0, -18.0),
		Vector2(15.0, 13.0),
		Vector2(-15.0, 13.0),
	])
	draw_colored_polygon(hull, Color(0.08, 0.42, 0.52, 0.62))
	draw_polyline(_closed(hull), BODY_COLOR, 2.0, true)

	var core := PackedVector2Array([
		Vector2(0.0, -8.0),
		Vector2(6.0, 7.0),
		Vector2(-6.0, 7.0),
	])
	draw_colored_polygon(core, CORE_COLOR)
	draw_circle(Vector2(0.0, 11.0), 2.5, BODY_COLOR)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	_draw_centered_label("DRONE", 31.0, LABEL_COLOR)
