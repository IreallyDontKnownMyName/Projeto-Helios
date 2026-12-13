extends Area2D
## Projétil independente: camada 5, detecta hurtboxes da camada 2.
var velocity := Vector2.ZERO
var damage: int = 1
var bounds := Rect2()
var lifetime := 8.0
var spent := false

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

func _draw() -> void:
	draw_circle(Vector2.ZERO, 6.0, Color(1.0, 0.25, 0.4))

