class_name PlayerBullet
extends Area2D
## Projétil do jogador. Placeholder geométrico com contrato de setup().

var damage: float = 10.0
var direction: Vector2 = Vector2.UP
var speed: float = 760.0
var lifetime: float = 1.5
var piercing: int = 0
var bullet_color: Color = Color("8ef6ff")
var bullet_scale: float = 1.0

var _hit_ids: Dictionary = {}
var _spent: bool = false
var _anim_time: float = 0.0

@onready var _collision: CollisionShape2D = $CollisionShape2D
@onready var _art_sprite: Sprite2D = get_node_or_null("ArtSprite") as Sprite2D


func _ready() -> void:
	add_to_group("player_bullets")
	body_entered.connect(_on_body_entered)
	_apply_visual_scale()
	_apply_art()
	queue_redraw()


func setup(p_damage: float, p_direction: Vector2, p_speed: float, p_lifetime: float,
		p_piercing: int, p_color: Color, p_scale: float) -> void:
	damage = maxf(0.0, p_damage)
	direction = p_direction.normalized()
	speed = maxf(0.0, p_speed)
	lifetime = maxf(0.05, p_lifetime)
	piercing = maxi(0, p_piercing)
	bullet_color = p_color
	bullet_scale = maxf(0.3, p_scale)
	if is_node_ready():
		_apply_visual_scale()
		_apply_art()
		queue_redraw()


func _apply_art() -> void:
	if _art_sprite == null:
		return
	_art_sprite.scale = Vector2(2.0, 2.0) * bullet_scale
	_art_sprite.rotation = direction.angle() + PI * 0.5
	if _art_sprite.hframes > 0:
		_art_sprite.frame = int(_anim_time * 10.0) % _art_sprite.hframes


func _apply_visual_scale() -> void:
	if _collision:
		_collision.scale = Vector2.ONE * bullet_scale


func _physics_process(delta: float) -> void:
	if _spent:
		return
	_anim_time += delta
	global_position += direction * speed * delta
	lifetime -= delta
	if _art_sprite != null:
		_apply_art()
	if lifetime <= 0.0 or not _is_inside_playfield():
		queue_free()


func _is_inside_playfield() -> bool:
	var viewport_rect := Rect2(Vector2(-80.0, -80.0), Vector2(1440.0, 880.0))
	return viewport_rect.has_point(global_position)


func _on_body_entered(body: Node) -> void:
	if _spent or not body.is_in_group("enemies") or not body.has_method("take_damage"):
		return
	var body_id := body.get_instance_id()
	if _hit_ids.has(body_id):
		return
	_hit_ids[body_id] = true
	body.call("take_damage", damage)
	if piercing > 0:
		piercing -= 1
	else:
		_spent = true
		set_deferred("monitoring", false)
		queue_free()


func _draw() -> void:
	if _spent:
		return
	if _art_sprite != null and _art_sprite.texture != null:
		draw_line(-direction * 12.0, -direction * 4.0,
				Color(bullet_color.r, bullet_color.g, bullet_color.b, 0.32),
				maxf(1.0, 1.5 * bullet_scale))
		return
	var radius := 5.0 * bullet_scale
	draw_circle(Vector2.ZERO, radius + 2.0, Color(bullet_color.r, bullet_color.g, bullet_color.b, 0.22))
	draw_circle(Vector2.ZERO, radius, bullet_color)
	draw_line(-direction * radius * 2.2, direction * radius * 2.2,
			bullet_color.lightened(0.45), maxf(1.5, 2.0 * bullet_scale))
