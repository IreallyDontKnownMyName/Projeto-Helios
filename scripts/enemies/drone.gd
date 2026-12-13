extends EnemyBase
## Drone de Manutenção: avança devagar e atira em linha reta.

const SHOT_INTERVAL := 1.85
const SHOT_SPEED := 245.0
const BODY_COLOR := Color("5fe6ff")
const LABEL_COLOR := Color("a9f3ff")
const DRONE_TEXTURE := preload("res://assets/art/enemies/maintenance_drone.png")

var _shot_timer := 0.0
var _weave_time := 0.0
var _visual_angle := 0.0


func _ready() -> void:
	super._ready()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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
		AudioManager.play_sfx("drone_shot", -24.0, 0.10)
	queue_redraw()


func _draw() -> void:
	draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 28, Color(0.37, 0.90, 1.0, 0.18), 1.0, true)
	draw_set_transform(Vector2.ZERO, _visual_angle, Vector2.ONE)
	var sprite_size := DRONE_TEXTURE.get_size()
	draw_texture(DRONE_TEXTURE, -sprite_size * 0.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_centered_label("DRONE", 31.0, LABEL_COLOR)
