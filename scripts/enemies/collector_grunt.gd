extends EnemyBase

const ENEMY_ART := preload("res://assets/placeholders/enemies/enemies_atlas.png")
## Coletor Avariado: grande, lento e explode em fragmentos ao morrer.

const BODY_COLOR := Color("ff8a3d")
const LABEL_COLOR := Color("ffd0a3")
const FRAGMENT_COUNT := 10
const FRAGMENT_SPEED := 215.0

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
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	draw_texture_rect_region(ENEMY_ART, Rect2(-34.0, -34.0, 68, 68), Rect2(30, 50, 400, 350))
	_draw_centered_label("COLETOR", 46.0, LABEL_COLOR)
