extends EnemyBase
## Torreta Órfã: estacionária, dispara círculos de projéteis que giram.

const FIRE_INTERVAL := 1.95
const BULLET_COUNT := 8
const SHOT_SPEED := 190.0
const BODY_COLOR := Color("f2c94c")
const LABEL_COLOR := Color("ffe89a")

var _fire_timer := 0.0
var _ring_angle := 0.0
var _charge_time := 0.0


func _ready() -> void:
	super._ready()
	_fire_timer = randf_range(0.9, 1.7)


func _behaviour(delta: float) -> void:
	velocity = Vector2.ZERO
	if _charge_time > 0.0:
		_charge_time = maxf(0.0, _charge_time - delta)
		if _charge_time <= 0.0:
			_fire_ring()
		queue_redraw()
		return

	_fire_timer -= delta
	if _fire_timer <= 0.0:
		_fire_timer = FIRE_INTERVAL + randf_range(-0.25, 0.3)
		_charge_time = 0.35
	queue_redraw()


func _fire_ring() -> void:
	if get_player() == null:
		return
	for index in BULLET_COUNT:
		var angle := _ring_angle + TAU * float(index) / float(BULLET_COUNT)
		fire_bullet(Vector2.from_angle(angle), SHOT_SPEED, 1.0, BODY_COLOR, 5.0)
	_ring_angle += 0.35


func _draw() -> void:
	var ring_alpha := 0.15 + (0.35 if _charge_time > 0.0 else 0.0)
	draw_arc(Vector2.ZERO, 26.0, _ring_angle, _ring_angle + TAU * 0.8, 24,
			Color(BODY_COLOR.r, BODY_COLOR.g, BODY_COLOR.b, ring_alpha), 3.0, true)
	var plate := Rect2(-19, -19, 38, 38)
	draw_rect(plate, Color(0.34, 0.27, 0.07, 0.85), true)
	draw_rect(plate, BODY_COLOR, false, 2.0, true)
	draw_rect(Rect2(-13, -13, 26, 26), Color(0.55, 0.44, 0.12, 0.55), true)
	draw_line(Vector2(-11, 0), Vector2(11, 0), BODY_COLOR, 2.0, true)
	draw_line(Vector2(0, -11), Vector2(0, 11), BODY_COLOR, 2.0, true)
	if _charge_time > 0.0:
		draw_circle(Vector2.ZERO, 7.0, Color(1.0, 0.95, 0.62, 0.6))
	_draw_centered_label("TORRE", 35.0, LABEL_COLOR)
