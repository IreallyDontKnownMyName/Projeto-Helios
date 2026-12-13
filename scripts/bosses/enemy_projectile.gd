extends Area2D
## Projétil independente: camada 5, detecta hurtboxes da camada 2.
var velocity := Vector2.ZERO
var damage: int = 1
var bounds := Rect2()
var lifetime := 8.0
var spent := false
var _age := 0.0

const SHOT_TEXTURE := preload("res://assets/art/projectiles/basic_shot_sheet.png")
const SHOT_FRAME_SIZE := Vector2(7.0, 17.0)
const SHOT_TINT := Color(1.0, 0.22, 0.25)

func _ready() -> void:
	add_to_group("enemy_projectiles")
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	monitoring = true
	monitorable = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 6.0
	shape.shape = circle
	add_child(shape)
	area_entered.connect(_hit)
	body_entered.connect(_hit)

func _physics_process(delta: float) -> void:
	global_position += velocity * delta
	_age += delta
	queue_redraw()
	lifetime -= delta
	if lifetime <= 0.0 or not bounds.grow(80.0).has_point(global_position):
		remove_projectile()

func _hit(other: Node2D) -> void:
	if spent:
		return
	var target: Node = other
	while target != null and not target.is_in_group("player"):
		target = target.get_parent()
	if target == null or not target.has_method("take_damage"):
		return
	spent = true
	target.call("take_damage", damage)
	remove_projectile()

func remove_projectile() -> void:
	if not is_queued_for_deletion():
		queue_free()

## Mesmo sprite do tiro do jogador, tingido de vermelho e virado na direção do voo.
func _draw() -> void:
	var frame := int(_age * 10.0) % 6
	var region := Rect2(SHOT_FRAME_SIZE.x * float(frame), 0.0, SHOT_FRAME_SIZE.x, SHOT_FRAME_SIZE.y)
	var angle := (velocity.angle() if velocity.length_squared() > 0.01 else -PI * 0.5) + PI * 0.5
	draw_set_transform(Vector2.ZERO, angle, Vector2(2.0, 2.0))
	draw_texture_rect_region(SHOT_TEXTURE, Rect2(-SHOT_FRAME_SIZE * 0.5, SHOT_FRAME_SIZE), region, SHOT_TINT)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

