extends Area2D
## Inimigo temporário exclusivo da arena de demonstração.
const PROJECTILE = preload("res://scripts/bosses/enemy_projectile.gd")
var health := 36.0
var fire_timer := 1.5
var player: Node2D
var arena_rect := Rect2(0, 0, 1280, 720)

func get_hit_radius() -> float:
	return 13.0

func _ready() -> void:
	add_to_group("enemies")
	add_to_group("demo_minions")
	collision_layer = 1 << 3
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 13.0
	shape.shape = circle
	add_child(shape)
	player = get_tree().get_first_node_in_group("player") as Node2D

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	var distance := global_position.distance_to(player.global_position)
	if distance > 180.0:
		global_position += global_position.direction_to(player.global_position) * 65.0 * delta
	fire_timer -= delta
	if fire_timer <= 0.0:
		fire_timer = 2.5
		var projectile = PROJECTILE.new()
		projectile.velocity = global_position.direction_to(player.global_position) * 130.0
		projectile.damage = 1
		projectile.bounds = arena_rect
		get_parent().add_child(projectile)
		projectile.global_position = global_position

func take_damage(amount: float, _source_position: Vector2 = Vector2.INF) -> void:
	health -= amount
	if health <= 0.0:
		remove_from_group("enemies")
		remove_from_group("demo_minions")
		queue_free()

func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(0, -13), Vector2(13, 0), Vector2(0, 13), Vector2(-13, 0)]), Color(0.35, 0.85, 0.55))

