extends EnemyBase
## Coletor Avariado: grande, lento e explode em fragmentos ao morrer.

const BODY_COLOR := Color("ff8a3d")
const LABEL_COLOR := Color("ffd0a3")
const FRAGMENT_COUNT := 10
const FRAGMENT_SPEED := 170.0

var _time := 0.0


func _behaviour(delta: float) -> void:
	_time += delta
	var player := get_player()
	if player != null:
		var to_player := player.global_position - global_position
		if to_player.length_squared() > 1.0:
			velocity = to_player.normalized() * move_speed
		else:
			velocity = Vector2.ZERO
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	queue_redraw()


func _on_death() -> void:
	for index in FRAGMENT_COUNT:
		var angle := TAU * float(index) / float(FRAGMENT_COUNT) + _time * 0.3
		fire_bullet(Vector2.from_angle(angle), FRAGMENT_SPEED, 1.0, BODY_COLOR, 6.0)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, _time * 0.35, Vector2.ONE)
	for index in 6:
		var angle := TAU * float(index) / 6.0
		var spoke := Vector2.from_angle(angle)
		draw_line(spoke * 24.0, spoke * 34.0,
				Color(BODY_COLOR.r, BODY_COLOR.g, BODY_COLOR.b, 0.8), 3.0, true)
	draw_circle(Vector2.ZERO, 24.0, Color(0.36, 0.16, 0.06, 0.92))
	draw_arc(Vector2.ZERO, 24.0, 0.0, TAU, 36, BODY_COLOR, 2.5, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_circle(Vector2.ZERO, 12.0, Color(0.52, 0.24, 0.09, 1.0))
	draw_circle(Vector2.ZERO, 6.0, Color("fff0d6"))
	_draw_centered_label("COLETOR", 46.0, LABEL_COLOR)
