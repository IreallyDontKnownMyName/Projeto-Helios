extends EnemyBase
## Sentinela da Estação: mantém distância e dispara leques mirados.

const FIRE_INTERVAL := 1.65
const SHOT_SPEED := 235.0
const SHOT_COLOR := Color("7df5a0")
const BODY_COLOR := Color("57d97f")
const LABEL_COLOR := Color("b5ffc9")
const MIN_DISTANCE := 230.0
const MAX_DISTANCE := 370.0
const FAN_HALF_ANGLE := deg_to_rad(20.0)
const FAN_BULLETS := 3

var _fire_timer := 0.0
var _strafe_time := 0.0
var _charge := 0.0


func _ready() -> void:
	super._ready()
	_fire_timer = randf_range(1.0, 1.9)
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
	var desired := Vector2.ZERO
	if distance > 1.0:
		var direction := to_player / distance
		if distance < MIN_DISTANCE:
			desired = -direction
		elif distance > MAX_DISTANCE:
			desired = direction
		else:
			desired = direction.orthogonal() * sin(_strafe_time * 1.2)
	velocity = desired.normalized() * move_speed if desired.length_squared() > 0.01 else Vector2.ZERO
	move_and_slide()

	_fire_timer -= delta
	if _fire_timer <= 0.0:
		_fire_timer = FIRE_INTERVAL + randf_range(-0.2, 0.3)
		_charge = 0.2
		if distance > 1.0:
			_fire_fan(to_player / distance)
	_charge = maxf(0.0, _charge - delta)
	queue_redraw()


func _fire_fan(direction: Vector2) -> void:
	for index in FAN_BULLETS:
		var offset := FAN_HALF_ANGLE * (float(index) - (FAN_BULLETS - 1) * 0.5)
		fire_bullet(direction.rotated(offset), SHOT_SPEED, 1.0, SHOT_COLOR, 5.0)


func _draw() -> void:
	var hexagon := PackedVector2Array()
	for index in 6:
		hexagon.append(Vector2.from_angle(-PI * 0.5 + TAU * float(index) / 6.0) * 17.0)
	draw_circle(Vector2.ZERO, 19.0, Color(0.20, 0.62, 0.34, 0.10))
	draw_colored_polygon(hexagon, Color(0.09, 0.34, 0.20, 0.85))
	draw_polyline(_closed(hexagon), BODY_COLOR, 2.0, true)
	draw_circle(Vector2.ZERO, 7.0, Color(0.05, 0.22, 0.13, 1.0))
	draw_circle(Vector2.ZERO, 3.5, SHOT_COLOR)
	if _charge > 0.0:
		draw_circle(Vector2.ZERO, 10.0, Color(SHOT_COLOR.r, SHOT_COLOR.g, SHOT_COLOR.b, 0.25))
	_draw_centered_label("SENTINELA", 34.0, LABEL_COLOR)
