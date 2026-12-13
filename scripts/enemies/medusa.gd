extends EnemyBase

const MEDUSA_ART := preload("res://assets/art/enemies/medusa.png")
## Medusa de Plasma: flutua devagar e solta anéis de projéteis que se expandem.

const FIRE_INTERVAL := 2.45
const BULLET_COUNT := 12
const SHOT_SPEED := 185.0
const SHOT_COLOR := Color("c28aff")
const BODY_COLOR := Color("9d6bff")
const LABEL_COLOR := Color("d9c4ff")

var _fire_timer := 0.0
var _time := 0.0
var _ring_angle := 0.0


func _ready() -> void:
	super._ready()
	_fire_timer = randf_range(1.4, 2.5)


func _behaviour(delta: float) -> void:
	_time += delta
	var player := get_player()
	if player != null:
		var to_player := player.global_position - global_position
		if to_player.length_squared() > 1.0:
			var direction := to_player.normalized()
			var drift := direction.orthogonal() * sin(_time * 1.1) * 0.6
			velocity = (direction * 0.65 + drift).normalized() * move_speed
		else:
			velocity = Vector2.ZERO
	else:
		velocity = Vector2.ZERO
	move_and_slide()

	_fire_timer -= delta
	if _fire_timer <= 0.0:
		_fire_timer = FIRE_INTERVAL + randf_range(-0.3, 0.3)
		_fire_ring()
	queue_redraw()


func _fire_ring() -> void:
	for index in BULLET_COUNT:
		var angle := _ring_angle + TAU * float(index) / float(BULLET_COUNT)
		fire_bullet(Vector2.from_angle(angle), SHOT_SPEED, 1.0, SHOT_COLOR, 6.0)
	_ring_angle += 0.22


func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	draw_texture_rect(MEDUSA_ART, Rect2(-25, -25, 50, 50), false)
	_draw_centered_label("MEDUSA", 38.0, LABEL_COLOR)
