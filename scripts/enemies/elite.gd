extends EnemyBase
## Elite: perseguidor lento e resistente que dispara uma rajada radial
## de oito projéteis. Funciona como miniameaça de meio de onda.

const FIRE_INTERVAL := 2.8
const CHARGE_TIME := 0.7
const VOLLEY_COUNT := 8
const SHOT_SPEED := 165.0
const SHOT_DAMAGE := 9.0
const SHOT_RADIUS := 7.0
const SHOT_COLOR := Color("ffab5e")
const BODY_COLOR := Color("ff8a3d")
const LABEL_COLOR := Color("ffd0a3")

var _fire_timer: float = 0.0
var _volley_angle: float = 0.0
var _time: float = 0.0


func _ready() -> void:
	super._ready()
	_fire_timer = randf_range(1.4, 2.7)
	_volley_angle = randf_range(0.0, TAU)


func _behaviour(delta: float) -> void:
	_time += delta
	var player := get_player()
	if player != null:
		var to_player := player.global_position - global_position
		if to_player.length_squared() > 70.0 * 70.0:
			velocity = to_player.normalized() * move_speed
		else:
			velocity = Vector2.ZERO
	else:
		velocity = Vector2.ZERO
	move_and_slide()

	_fire_timer -= delta
	if _fire_timer <= 0.0:
		_fire_timer = FIRE_INTERVAL + randf_range(-0.25, 0.35)
		if player != null:
			_volley_angle += PI / float(VOLLEY_COUNT)
			_fire_volley()
	queue_redraw()


func _fire_volley() -> void:
	for index in VOLLEY_COUNT:
		var angle := _volley_angle + TAU * float(index) / float(VOLLEY_COUNT)
		fire_bullet(Vector2.from_angle(angle), SHOT_SPEED, SHOT_DAMAGE, SHOT_COLOR,
				SHOT_RADIUS)


func _draw() -> void:
	var charge := 0.0
	if _fire_timer < CHARGE_TIME:
		charge = 1.0 - clampf(_fire_timer / CHARGE_TIME, 0.0, 1.0)

	if charge > 0.0:
		draw_circle(Vector2.ZERO, 31.0, Color(1.0, 0.56, 0.22, 0.06 + charge * 0.10))
		draw_arc(Vector2.ZERO, 28.0 + charge * 4.0, -PI * 0.5,
				-PI * 0.5 + TAU * charge, 32,
				Color(SHOT_COLOR.r, SHOT_COLOR.g, SHOT_COLOR.b, 0.30 + charge * 0.5),
				3.0, true)

	draw_set_transform(Vector2.ZERO, _time * 0.45, Vector2.ONE)
	for index in 8:
		var spike_angle := TAU * float(index) / 8.0
		var spike_direction := Vector2.from_angle(spike_angle)
		draw_line(spike_direction * 19.0, spike_direction * 30.0,
				Color(BODY_COLOR.r, BODY_COLOR.g, BODY_COLOR.b, 0.85), 3.0, true)
	draw_circle(Vector2.ZERO, 24.0, Color(0.36, 0.16, 0.06, 0.92))
	draw_arc(Vector2.ZERO, 24.0, 0.0, TAU, 36, BODY_COLOR, 2.5, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	draw_circle(Vector2.ZERO, 12.0, Color(0.52, 0.24, 0.09, 1.0))
	draw_circle(Vector2.ZERO, 6.0, SHOT_COLOR)
	draw_circle(Vector2(-2.0, -2.0), 2.0, Color("fff0d6"))

	_draw_centered_label("ELITE", 44.0, LABEL_COLOR)
