extends EnemyBase
## Torre: inimiga estacionária que mira devagar, mostra uma linha de mira
## curta e dispara um projétil certeiro.

const FIRE_INTERVAL := 1.6
const TELEGRAPH_TIME := 0.3
const SHOT_SPEED := 235.0
const SHOT_DAMAGE := 8.0
const SHOT_RADIUS := 6.0
const SHOT_COLOR := Color("ffe27a")
const BODY_COLOR := Color("f2c94c")
const LABEL_COLOR := Color("ffe89a")

var _fire_timer: float = 0.0
var _telegraph_timer: float = 0.0
var _aim_angle: float = 0.0


func _ready() -> void:
	super._ready()
	_fire_timer = randf_range(0.7, 1.5)
	_aim_angle = 0.0


func _behaviour(delta: float) -> void:
	var player := get_player()
	if player != null:
		var aim_target := (player.global_position - global_position).angle()
		_aim_angle = lerp_angle(_aim_angle, aim_target, minf(delta * 10.0, 1.0))

	if _telegraph_timer > 0.0:
		if player == null:
			_telegraph_timer = 0.0
			_fire_timer = FIRE_INTERVAL * 0.5
		else:
			_telegraph_timer = maxf(_telegraph_timer - delta, 0.0)
			if _telegraph_timer <= 0.0:
				_fire()
				_fire_timer = maxf(0.35,
						FIRE_INTERVAL - TELEGRAPH_TIME + randf_range(-0.18, 0.28))
		queue_redraw()
		return

	_fire_timer -= delta
	if _fire_timer <= 0.0:
		if player != null:
			_telegraph_timer = TELEGRAPH_TIME
		else:
			_fire_timer = 0.5
	queue_redraw()


func _fire() -> void:
	if get_player() == null:
		return
	fire_bullet(Vector2.from_angle(_aim_angle), SHOT_SPEED, SHOT_DAMAGE, SHOT_COLOR, SHOT_RADIUS)


func _draw() -> void:
	if _telegraph_timer > 0.0:
		var charge := 1.0 - clampf(_telegraph_timer / TELEGRAPH_TIME, 0.0, 1.0)
		var aim_direction := Vector2.from_angle(_aim_angle)
		var line_alpha := 0.14 + charge * 0.46
		draw_line(Vector2.ZERO, aim_direction * 170.0,
				Color(SHOT_COLOR.r, SHOT_COLOR.g, SHOT_COLOR.b, line_alpha), 2.0, true)
		draw_arc(aim_direction * 170.0, 7.0, 0.0, TAU, 16,
				Color(SHOT_COLOR.r, SHOT_COLOR.g, SHOT_COLOR.b, 0.28 + charge * 0.5),
				1.5, true)

	var plate := Rect2(-19.0, -19.0, 38.0, 38.0)
	draw_rect(plate, Color(0.34, 0.27, 0.07, 0.85), true)
	draw_rect(plate, BODY_COLOR, false, 2.0, true)
	draw_rect(Rect2(-13.0, -13.0, 26.0, 26.0), Color(0.55, 0.44, 0.12, 0.55), true)
	draw_line(Vector2(-11.0, 0.0), Vector2(11.0, 0.0), BODY_COLOR, 2.0, true)
	draw_line(Vector2(0.0, -11.0), Vector2(0.0, 11.0), BODY_COLOR, 2.0, true)

	draw_set_transform(Vector2.ZERO, _aim_angle, Vector2.ONE)
	var barrel := Rect2(8.0, -4.0, 20.0, 8.0)
	draw_rect(barrel, Color(0.93, 0.78, 0.28, 1.0), true)
	draw_rect(barrel, Color(1.0, 0.95, 0.62, 1.0), false, 1.5, true)
	draw_circle(Vector2(28.0, 0.0), 3.0, SHOT_COLOR)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	_draw_centered_label("TORRE", 35.0, LABEL_COLOR)
