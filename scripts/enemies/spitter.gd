extends EnemyBase
## Cuspidor: mantém distância e dispara um leque de três projéteis.

const FIRE_INTERVAL := 2.2
const SHOT_SPEED := 190.0
const SHOT_DAMAGE := 7.0
const SHOT_RADIUS := 6.0
const SHOT_COLOR := Color("7df5a0")
const BODY_COLOR := Color("57d97f")
const LABEL_COLOR := Color("b5ffc9")
const MIN_DISTANCE := 230.0
const MAX_DISTANCE := 360.0
const FAN_HALF_ANGLE := deg_to_rad(17.0)

var _fire_timer: float = 0.0
var _strafe_time: float = 0.0
var _mouth_glow: float = 0.0


func _ready() -> void:
	super._ready()
	_fire_timer = randf_range(1.0, 2.1)
	_strafe_time = randf_range(0.0, TAU)


func _behaviour(delta: float) -> void:
	_strafe_time += delta
	var player := get_player()
	if player == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var to_player := player.global_position - global_position
	var distance := to_player.length()
	var direction := Vector2.ZERO
	if distance > 1.0:
		direction = to_player / distance
		var desired := Vector2.ZERO
		if distance < MIN_DISTANCE:
			desired = -direction
		elif distance > MAX_DISTANCE:
			desired = direction
		else:
			desired = direction.orthogonal() * sin(_strafe_time * 1.3)
		if desired.length_squared() > 0.01:
			velocity = desired.normalized() * move_speed
		else:
			velocity = Vector2.ZERO
	else:
		velocity = Vector2.ZERO
	move_and_slide()

	_fire_timer -= delta
	if _fire_timer <= 0.0:
		_fire_timer = FIRE_INTERVAL + randf_range(-0.25, 0.35)
		if distance > 1.0:
			_fire_fan(direction)
	queue_redraw()


func _fire_fan(direction: Vector2) -> void:
	for index in 3:
		var spread := FAN_HALF_ANGLE * (float(index) - 1.0)
		fire_bullet(direction.rotated(spread), SHOT_SPEED, SHOT_DAMAGE, SHOT_COLOR,
				SHOT_RADIUS)


func _draw() -> void:
	var hexagon := PackedVector2Array()
	for index in 6:
		var angle := -PI * 0.5 + TAU * float(index) / 6.0
		hexagon.append(Vector2.from_angle(angle) * 17.0)

	draw_circle(Vector2.ZERO, 19.0, Color(0.20, 0.62, 0.34, 0.10))
	draw_colored_polygon(hexagon, Color(0.09, 0.34, 0.20, 0.85))
	draw_polyline(_closed(hexagon), BODY_COLOR, 2.0, true)
	draw_arc(Vector2.ZERO, 11.0, PI * 0.55, PI * 1.45, 14,
			Color(BODY_COLOR.r, BODY_COLOR.g, BODY_COLOR.b, 0.7), 1.5, true)

	_mouth_glow = 0.0
	if _fire_timer < 0.45:
		_mouth_glow = 1.0 - clampf(_fire_timer / 0.45, 0.0, 1.0)
	if _mouth_glow > 0.0:
		draw_circle(Vector2.ZERO, 8.0 + _mouth_glow * 3.0,
				Color(0.49, 0.96, 0.63, 0.12 + _mouth_glow * 0.20))
	draw_circle(Vector2.ZERO, 6.0, Color(0.05, 0.22, 0.13, 1.0))
	draw_circle(Vector2.ZERO, 3.5, SHOT_COLOR)

	_draw_centered_label("CUSPIDOR", 34.0, LABEL_COLOR)
