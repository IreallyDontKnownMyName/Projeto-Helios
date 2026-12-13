extends EnemyBase

const ENEMY_ART := preload("res://assets/placeholders/enemies/enemies_atlas.png")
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
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	draw_texture_rect_region(ENEMY_ART, Rect2(-14.0, -14.0, 28, 28), Rect2(1000, 145, 220, 215))
	_draw_centered_label("ENXAME", 24.0, LABEL_COLOR)
