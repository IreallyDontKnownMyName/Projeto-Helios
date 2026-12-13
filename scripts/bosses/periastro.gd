extends Node2D
## Guardião autocontido. O integrador chama take_damage e conecta defeated.
signal defeated
signal phase_changed(phase: int)
signal health_changed(current: float, maximum: float)

@export var max_health: float = 600.0
@export var player_path: NodePath
@export var arena_rect: Rect2 = Rect2(0, 0, 1280, 720)
@export var projectile_damage: float = 10.0
@export var projectile_speed: float = 180.0

var health: float
var phase: int = 1
var attack_timer: float = 2.0
var elapsed: float = 0.0
var attack_index: int = 0
var warning_time: float = 0.0
var warning_angle: float = 0.0
var warning_kind: int = -1
var bullets: Array[Dictionary] = []
var dead: bool = false
var player: Node2D

func clear_projectiles_in_radius(center: Vector2, radius: float) -> void:
	for i in range(bullets.size() - 1, -1, -1):
		if bullets[i].position.distance_to(center) <= radius:
			bullets.remove_at(i)
	queue_redraw()

func _ready() -> void:
	health = max_health
	if not player_path.is_empty():
		player = get_node_or_null(player_path) as Node2D
	if player == null:
		player = get_tree().get_first_node_in_group("player") as Node2D
	health_changed.emit(health, max_health)
	phase_changed.emit(phase)

func take_damage(amount: float) -> void:
	if dead or amount <= 0.0:
		return
	health = maxf(0.0, health - amount)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		dead = true
		bullets.clear()
		warning_kind = -1
		queue_redraw()
		defeated.emit()
		return
	var next_phase := 1
	if health <= max_health / 3.0:
		next_phase = 3
	elif health <= max_health * 2.0 / 3.0:
		next_phase = 2
	if next_phase != phase:
		phase = next_phase
		attack_timer = maxf(attack_timer, 1.5)
		phase_changed.emit(phase)

func _process(delta: float) -> void:
	if dead:
		return
	elapsed += delta
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node2D
	_update_bullets(delta)
	if warning_kind >= 0:
		warning_time -= delta
		if warning_time <= 0.0:
			_fire_warned()
			warning_kind = -1
			attack_timer = 1.45 if phase < 3 else 1.05
	else:
		attack_timer -= delta
		if attack_timer <= 0.0 and is_instance_valid(player):
			_prepare_attack()
	queue_redraw()

func _prepare_attack() -> void:
	warning_angle = global_position.angle_to_point(player.global_position)
	warning_kind = attack_index % (phase + 1)
	attack_index += 1
	warning_time = 0.9
	if warning_kind == 1:
		warning_time = 1.1

func _fire_warned() -> void:
	match warning_kind:
		0:
			# Anel com abertura larga: o ângulo avisado é o centro da abertura.
			for i in range(18):
				var angle := TAU * float(i) / 18.0 + warning_angle
				if absf(wrapf(angle - warning_angle, -PI, PI)) < 0.52:
					continue
				_spawn(angle, projectile_speed * 0.75)
		1:
			# Leque direcionado; mover lateralmente durante o aviso.
			for i in range(7):
				_spawn(warning_angle + (float(i) - 3.0) * 0.14, projectile_speed)
		2:
			# Tiros espaçados em duas direções; deixa corredores entre eles.
			for i in range(10):
				_spawn(TAU * float(i) / 10.0 + elapsed * 0.3, projectile_speed * 0.85)
		3:
			# Rajada estreita com aviso de linha.
			for i in range(3):
				_spawn(warning_angle + (float(i) - 1.0) * 0.08, projectile_speed * 1.35)

func _spawn(angle: float, speed: float) -> void:
	bullets.append({"position": global_position + Vector2.from_angle(angle) * 42.0,
		"velocity": Vector2.from_angle(angle) * speed, "age": 0.0})

func _update_bullets(delta: float) -> void:
	for i in range(bullets.size() - 1, -1, -1):
		var bullet := bullets[i]
		bullet.position += bullet.velocity * delta
		bullet.age += delta
		if bullet.age > 8.0 or not arena_rect.grow(80.0).has_point(bullet.position):
			bullets.remove_at(i)
			continue
		# Raio de colisão provisório; o jogador pode implementar take_damage(amount).
		if is_instance_valid(player) and bullet.position.distance_to(player.global_position) < 16.0:
			if player.has_method("take_damage"):
				player.call("take_damage", projectile_damage)
			bullets.remove_at(i)

func _draw() -> void:
	var colors := [Color(0.9, 0.55, 0.12), Color(0.95, 0.27, 0.12), Color(0.85, 0.12, 0.35)]
	draw_circle(Vector2.ZERO, 38.0, colors[phase - 1])
	draw_arc(Vector2.ZERO, 45.0, 0.0, TAU, 40, Color.WHITE, 3.0)
	for i in range(phase):
		draw_circle(Vector2.from_angle(elapsed + i * TAU / phase) * 24.0, 5.0, Color.WHITE)
	for bullet in bullets:
		draw_circle(to_local(bullet.position), 6.0, Color(1.0, 0.25, 0.4))
	if warning_kind >= 0:
		var direction := Vector2.from_angle(warning_angle)
		if warning_kind == 0:
			draw_arc(Vector2.ZERO, 70.0, warning_angle - 0.52, warning_angle + 0.52, 20, Color.CYAN, 5.0)
		elif warning_kind == 1:
			draw_line(Vector2.ZERO, direction.rotated(-0.5) * 700.0, Color(1.0, 0.8, 0.2, 0.7), 3.0)
			draw_line(Vector2.ZERO, direction.rotated(0.5) * 700.0, Color(1.0, 0.8, 0.2, 0.7), 3.0)
		elif warning_kind == 3:
			draw_line(Vector2.ZERO, direction * 900.0, Color(1.0, 0.3, 0.3, 0.7), 5.0)
		else:
			draw_arc(Vector2.ZERO, 60.0, 0.0, TAU, 40, Color(1.0, 0.8, 0.2), 3.0)


