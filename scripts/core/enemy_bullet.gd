class_name EnemyBullet
extends Area2D
## Projétil inimigo. Placeholder geométrico com contrato de setup().

var damage: float = 8.0
var direction: Vector2 = Vector2.DOWN
var speed: float = 220.0
var lifetime: float = 5.0
var bullet_color: Color = Color("ff7a59")
var bullet_radius: float = 6.0

var _spent: bool = false

@onready var _collision: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	add_to_group("enemy_projectiles")
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)
	_apply_visual_scale()
	queue_redraw()


func setup(p_damage: float, p_direction: Vector2, p_speed: float, p_lifetime: float,
		p_color: Color, p_radius: float) -> void:
	damage = maxf(0.0, p_damage)
	direction = p_direction.normalized()
	speed = maxf(0.0, p_speed)
	lifetime = maxf(0.05, p_lifetime)
	bullet_color = p_color
	bullet_radius = clampf(p_radius, 2.0, 30.0)
	if is_node_ready():
		_apply_visual_scale()
		queue_redraw()


func _apply_visual_scale() -> void:
	if _collision:
		_collision.scale = Vector2.ONE * (bullet_radius / 6.0)


func _physics_process(delta: float) -> void:
	if _spent:
		return
	global_position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0 or not _is_inside_playfield():
		queue_free()


func _is_inside_playfield() -> bool:
	var viewport_rect := Rect2(Vector2(-100.0, -100.0), Vector2(1480.0, 920.0))
	return viewport_rect.has_point(global_position)


func _on_body_entered(body: Node) -> void:
	if _spent:
		return
	if not body.is_in_group("player"):
		return
	if body.has_method("take_damage"):
		body.call("take_damage", 1)
	_spent = true
	set_deferred("monitoring", false)
	queue_free()


func _draw() -> void:
	if _spent:
		return
	var radius := bullet_radius
	var points := PackedVector2Array([
		Vector2(0.0, -radius * 1.15),
		Vector2(radius * 0.8, 0.0),
		Vector2(0.0, radius * 1.15),
		Vector2(-radius * 0.8, 0.0),
	])
	draw_colored_polygon(points, Color(bullet_color.r, bullet_color.g, bullet_color.b, 0.28))
	draw_circle(Vector2.ZERO, radius * 0.62, bullet_color)
	draw_circle(Vector2.ZERO, radius * 0.25, bullet_color.lightened(0.55))
