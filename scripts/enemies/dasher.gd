extends EnemyBase
## Ímpeto: alterna espera/telegraph e uma investida curta e rápida na
## direção do jogador. O contato é o principal perigo.

const STATE_WINDUP := 0
const STATE_DASH := 1
const WINDUP_TIME := 0.55
const DASH_TIME := 0.35
const BODY_COLOR := Color("b06bff")
const ACCENT_COLOR := Color("ff67c7")
const LABEL_COLOR := Color("ffb3e6")

var _state: int = STATE_WINDUP
var _state_timer: float = 0.0
var _dash_direction: Vector2 = Vector2.DOWN
var _visual_angle: float = PI


func _ready() -> void:
	super._ready()
	_state_timer = randf_range(0.25, WINDUP_TIME)
	_visual_angle = _dash_direction.angle() + PI * 0.5


func _behaviour(delta: float) -> void:
	var player := get_player()
	if _state == STATE_WINDUP:
		velocity = Vector2.ZERO
		if player != null:
			var to_player := player.global_position - global_position
			if to_player.length_squared() > 1.0:
				_dash_direction = to_player.normalized()
				var target_angle := _dash_direction.angle() + PI * 0.5
				_visual_angle = lerp_angle(_visual_angle, target_angle, minf(delta * 14.0, 1.0))
		_state_timer -= delta
		if _state_timer <= 0.0:
			_state = STATE_DASH
			_state_timer = DASH_TIME
		queue_redraw()
		return

	velocity = _dash_direction * move_speed
	move_and_slide()
	_state_timer -= delta
	if _state_timer <= 0.0:
		_state = STATE_WINDUP
		_state_timer = WINDUP_TIME + randf_range(-0.08, 0.10)
	queue_redraw()


func _draw() -> void:
	if _state == STATE_WINDUP:
		var charge := 1.0 - clampf(_state_timer / WINDUP_TIME, 0.0, 1.0)
		var line_color := Color(ACCENT_COLOR.r, ACCENT_COLOR.g, ACCENT_COLOR.b,
				0.12 + charge * 0.45)
		draw_line(Vector2.ZERO, _dash_direction * 190.0, line_color, 2.0, true)
		draw_arc(_dash_direction * 190.0, 5.0 + charge * 4.0, 0.0, TAU, 16,
				Color(ACCENT_COLOR.r, ACCENT_COLOR.g, ACCENT_COLOR.b, 0.35 + charge * 0.4),
				1.5, true)

	draw_set_transform(Vector2.ZERO, _visual_angle, Vector2.ONE)
	var hull := PackedVector2Array([
		Vector2(0.0, -18.0),
		Vector2(14.0, 0.0),
		Vector2(0.0, 18.0),
		Vector2(-14.0, 0.0),
	])
	draw_colored_polygon(hull, Color(0.32, 0.11, 0.44, 0.72))
	draw_polyline(_closed(hull), BODY_COLOR, 2.0, true)
	draw_line(Vector2(0.0, -12.0), Vector2(0.0, 10.0), ACCENT_COLOR, 1.5, true)
	draw_circle(Vector2(0.0, 6.0), 3.0, ACCENT_COLOR)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	_draw_centered_label("INVESTIDOR", 31.0, LABEL_COLOR)
