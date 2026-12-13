extends EnemyBase
## Torreta Órfã: acompanha a nave e dispara após um breve aviso.

const TURRET_TEXTURE := preload("res://assets/art/enemies/turret.png")

const FIRE_INTERVAL := 1.95
const SHOT_SPEED := 260.0
const TURN_SPEED := 3.0
const BODY_COLOR := Color("f2c94c")
const LABEL_COLOR := Color("ffe89a")

var _fire_timer := 0.0
var _aim_angle := PI * 0.5
var _charge_time := 0.0


func _ready() -> void:
	super._ready()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fire_timer = randf_range(0.9, 1.7)


func _behaviour(delta: float) -> void:
	velocity = Vector2.ZERO
	var player := get_player()
	if player == null:
		return

	var offset := player.global_position - global_position
	if offset.length_squared() > 1.0:
		_aim_angle = rotate_toward(_aim_angle, offset.angle(), TURN_SPEED * delta)

	if _charge_time > 0.0:
		_charge_time = maxf(0.0, _charge_time - delta)
		if _charge_time <= 0.0:
			fire_bullet(Vector2.from_angle(_aim_angle), SHOT_SPEED, 1.0, BODY_COLOR, 5.0)
	else:
		_fire_timer -= delta
		if _fire_timer <= 0.0:
			_fire_timer = FIRE_INTERVAL + randf_range(-0.25, 0.3)
			_charge_time = 0.35
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, _aim_angle - PI * 0.5, Vector2.ONE)
	draw_texture_rect(TURRET_TEXTURE, Rect2(-24, -24, 48, 48), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _charge_time > 0.0:
		var direction := Vector2.from_angle(_aim_angle)
		draw_line(direction * 22.0, direction * 90.0, Color(1.0, 0.8, 0.25, 0.75), 2.0)
		draw_circle(direction * 24.0, 4.0, Color(1.0, 0.95, 0.62, 0.9))
	_draw_centered_label("TORRETA", 35.0, LABEL_COLOR)
