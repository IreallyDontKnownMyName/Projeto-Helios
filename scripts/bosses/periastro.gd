extends Node2D

const BOSS_ART := preload("res://assets/placeholders/enemies/enemies_atlas.png")
const SHIELD_PANEL_ART := preload("res://assets/art/bosses/boss_shield_panel.png")
const SHIELD_GLOW_ART := preload("res://assets/art/bosses/boss_shield_glow.png")
const SHIELD_PANEL_RADIUS := 76.0
const SHIELD_PANEL_SCALE := 1.0
## Metade do ângulo coberto pelo sprite (30 px de meia largura a 76 px do centro).
const SHIELD_PANEL_HALF_ANGLE := 0.38
const PROJECTILE_SCRIPT = preload("res://scripts/bosses/enemy_projectile.gd")
const SPIRAL_STEPS := 18
const SPIRAL_ANGLE_STEP := 0.12
const SPIRAL_INTERVAL := 0.12
## Guardião autocontido. O integrador chama take_damage e conecta defeated.
signal defeated
signal phase_changed(phase: int)
signal health_changed(current: float, maximum: float)

@export var max_health: float = 600.0
const ATTACK_CROSS := 5

@export var player_path: NodePath
@export var arena_rect: Rect2 = Rect2(0, 0, 1280, 720)
@export var projectile_damage: int = 1
@export var projectile_speed: float = 180.0
@export_range(0.3, 1.0, 0.05) var attack_recovery_scale := 1.0
## Movimento lateral em px/s (0 desliga). O chefe desliza de um lado a outro.
@export var sway_speed: float = 0.0
## Distância máxima para cada lado a partir da posição inicial.
@export var sway_range: float = 360.0
## Abaixo desta fração de vida o chefe entra em fúria.
@export var enrage_threshold: float = 0.25
## Na fúria, a pausa entre ataques é multiplicada por isto e o movimento acelera.
@export var enrage_recovery_scale: float = 0.65
@export var enrage_sway_scale: float = 1.6

var health: float
var phase: int = 1
var attack_timer: float = 0.5
var elapsed: float = 0.0
var attack_index: int = 0
var warning_time: float = 0.0
var warning_angle: float = 0.0
var warning_kind: int = -1
var bullets: Array[Node2D] = []
var dead: bool = false
var player: Node2D
var enraged := false
var _sway_origin_x := 0.0
var _sway_phase := 0.0
var _sway_ready := false
var phase_time := 0.0
var flame_damage_timer := 0.0
var spiral_timer := 0.0
var spiral_remaining := 0
var spiral_angle := 0.0
var spiral_base_angle := 0.0

func get_hit_radius() -> float:
	return 38.0

func clear_projectiles_in_radius(center: Vector2, radius: float) -> void:
	for i in range(bullets.size() - 1, -1, -1):
		var bullet := bullets[i]
		if not is_instance_valid(bullet):
			bullets.remove_at(i)
		elif bullet.global_position.distance_to(center) <= radius:
			bullet.queue_free()
			bullets.remove_at(i)
	queue_redraw()

func _ready() -> void:
	add_to_group("enemies")
	var hurtbox := BossHurtbox.new()
	hurtbox.name = "BossHurtbox"
	hurtbox.boss = self
	add_child(hurtbox)
	health = max_health
	if not player_path.is_empty():
		player = get_node_or_null(player_path) as Node2D
	if player == null:
		player = get_tree().get_first_node_in_group("player") as Node2D
	health_changed.emit(health, max_health)
	phase_changed.emit(phase)

func take_damage(amount: float, source_position: Vector2 = Vector2.INF) -> void:
	if dead or amount <= 0.0:
		return
	# Ataques com origem conhecida podem ser bloqueados por dois painéis orbitais.
	if phase == 2 and source_position != Vector2.INF:
		var source_angle := global_position.angle_to_point(source_position)
		if absf(wrapf(source_angle - elapsed, -PI, PI)) < SHIELD_PANEL_HALF_ANGLE or absf(wrapf(source_angle - elapsed - PI, -PI, PI)) < SHIELD_PANEL_HALF_ANGLE:
			return
	# Na terceira fase, o núcleo pulsa por 2 segundos em cada ciclo de 8.
	if phase == 3 and fmod(phase_time, 8.0) < 2.0:
		amount *= 1.5
	health = maxf(0.0, health - amount)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		dead = true
		_disable_hurtbox()
		_clear_all_projectiles()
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
		_on_enter_phase()
		phase_changed.emit(phase)

func _on_enter_phase() -> void:
	phase_time = 0.0
	spiral_remaining = 0
	warning_kind = -1
	warning_time = 0.0
	attack_timer = 0.6
	if phase == 3:
		spiral_base_angle = global_position.angle_to_point(player.global_position) if is_instance_valid(player) else 0.0

func _process(delta: float) -> void:
	if dead:
		self_modulate = Color.WHITE
		return
	elapsed += delta
	phase_time += delta
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node2D
	_prune_projectiles()
	_update_sway(delta)
	_update_enrage()
	_update_telegraph()
	if phase == 3:
		_update_final_phase(delta)
	if warning_kind >= 0:
		warning_time -= delta
		if warning_time <= 0.0:
			_fire_warned()
			warning_kind = -1
			# O próximo aviso espera a espiral atual terminar.
			attack_timer = (1.45 if phase < 3 else 2.4) * attack_recovery_scale * (enrage_recovery_scale if enraged else 1.0)
	else:
		attack_timer -= delta
		if attack_timer <= 0.0 and spiral_remaining == 0 and is_instance_valid(player):
			_prepare_attack()
	queue_redraw()

## Desliza de um lado a outro (seno suave), sem sair da arena.
func _update_sway(delta: float) -> void:
	if sway_speed <= 0.0 or sway_range <= 0.0:
		return
	if not _sway_ready:
		_sway_origin_x = position.x
		_sway_ready = true
	var speed := sway_speed * (enrage_sway_scale if enraged else 1.0)
	_sway_phase += delta * speed / sway_range
	var x := _sway_origin_x + sin(_sway_phase) * sway_range
	var margin := get_hit_radius()
	var parent_x := global_position.x - position.x
	position.x = clampf(x, arena_rect.position.x + margin - parent_x, arena_rect.end.x - margin - parent_x)


## Fúria: abaixo de enrage_threshold ataca mais rápido, se move mais rápido e fica avermelhado.
func _update_enrage() -> void:
	if not enraged and health <= max_health * enrage_threshold:
		enraged = true
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null:
			audio.call("play_sfx", "boss_phase", -4.0, 0.0)
	if enraged:
		var pulse := 0.5 + 0.5 * sin(elapsed * 9.0)
		modulate = Color(1.0 + 0.35 * pulse, 0.75 - 0.2 * pulse, 0.7 - 0.2 * pulse)



## Aviso de ataque: o sprite do boss pisca em branco-dourado enquanto carrega o golpe.
func _update_telegraph() -> void:
	if _is_telegraphing():
		var flash := 0.55 + 0.45 * sin(elapsed * 30.0)
		self_modulate = Color(1.0 + 0.9 * flash, 1.0 + 0.75 * flash, 1.0 + 0.45 * flash)
	else:
		self_modulate = Color.WHITE


func _is_telegraphing() -> bool:
	return warning_kind >= 0


func _prepare_attack() -> void:
	warning_angle = spiral_base_angle if phase == 3 else global_position.angle_to_point(player.global_position)
	if phase == 1:
		warning_kind = [0, 1, ATTACK_CROSS][attack_index % 3]
	else:
		warning_kind = 3 if phase == 3 else 2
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
			_fire_plasma_ring(warning_angle, projectile_speed * 0.62)
		ATTACK_CROSS:
			for arm in range(4):
				var angle := warning_angle + arm * PI * 0.5
				for offset in [-0.10, 0.10]:
					_spawn(angle + offset, projectile_speed * 0.92)
		3:
			# Dois braços abertos, espaçados e emitidos ao longo do tempo.
			spiral_angle = warning_angle
			spiral_remaining = SPIRAL_STEPS
			spiral_timer = 0.0

func _fire_plasma_ring(angle: float, speed: float) -> void:
	for i in range(20):
		_spawn(angle + TAU * float(i) / 20.0, speed)

func _safe_arena() -> Rect2:
	# Três segundos de aviso; depois encolhe gradualmente e para em 60%.
	var progress := clampf((phase_time - 3.0) / 40.0, 0.0, 1.0)
	var inset := arena_rect.size * (0.2 * progress)
	return Rect2(arena_rect.position + inset, arena_rect.size - inset * 2.0)

func _update_final_phase(delta: float) -> void:
	if spiral_remaining > 0:
		spiral_timer -= delta
		if spiral_timer <= 0.0:
			_spawn(spiral_angle, projectile_speed * 0.8)
			_spawn(spiral_angle + PI, projectile_speed * 0.8)
			spiral_angle += SPIRAL_ANGLE_STEP
			spiral_remaining -= 1
			spiral_timer += SPIRAL_INTERVAL
	flame_damage_timer -= delta
	if phase_time >= 3.0 and is_instance_valid(player) and not _safe_arena().has_point(player.global_position) and flame_damage_timer <= 0.0:
		if player.has_method("take_damage"):
			player.call("take_damage", projectile_damage)
		flame_damage_timer = 1.0

func _spawn(angle: float, speed: float) -> void:
	var bullet = PROJECTILE_SCRIPT.new()
	bullet.velocity = Vector2.from_angle(angle) * speed
	bullet.damage = projectile_damage
	bullet.bounds = arena_rect
	if get_tree().current_scene != null:
		get_tree().current_scene.add_child(bullet)
	else:
		get_parent().add_child(bullet)
	bullet.global_position = global_position + Vector2.from_angle(angle) * 42.0
	bullets.append(bullet)

func _prune_projectiles() -> void:
	for i in range(bullets.size() - 1, -1, -1):
		if not is_instance_valid(bullets[i]) or bullets[i].is_queued_for_deletion():
			bullets.remove_at(i)

func _clear_all_projectiles() -> void:
	for bullet in bullets:
		if is_instance_valid(bullet):
			bullet.queue_free()
	bullets.clear()

func _disable_hurtbox() -> void:
	remove_from_group("enemies")
	var hurtbox := get_node_or_null("BossHurtbox") as Area2D
	if hurtbox != null:
		hurtbox.set_deferred("collision_layer", 0)

func _exit_tree() -> void:
	_clear_all_projectiles()

func _draw() -> void:
	var colors := [Color(0.9, 0.55, 0.12), Color(0.95, 0.27, 0.12), Color(0.85, 0.12, 0.35)]
	_draw_body(colors[phase - 1])
	if phase == 2 and _show_panels():
		for offset in [0.0, PI]:
			_draw_shield_panel(elapsed + offset)
	if phase == 3:
		var safe := _safe_arena()
		var flame := Color(1.0, 0.18, 0.03, 0.24)
		draw_rect(Rect2(to_local(arena_rect.position), Vector2(arena_rect.size.x, safe.position.y - arena_rect.position.y)), flame)
		draw_rect(Rect2(to_local(Vector2(arena_rect.position.x, safe.end.y)), Vector2(arena_rect.size.x, arena_rect.end.y - safe.end.y)), flame)
		draw_rect(Rect2(to_local(Vector2(arena_rect.position.x, safe.position.y)), Vector2(safe.position.x - arena_rect.position.x, safe.size.y)), flame)
		draw_rect(Rect2(to_local(Vector2(safe.end.x, safe.position.y)), Vector2(arena_rect.end.x - safe.end.x, safe.size.y)), flame)
		if phase_time < 3.0:
			draw_rect(Rect2(to_local(arena_rect.position + arena_rect.size * 0.2), arena_rect.size * 0.6), Color(1.0, 0.65, 0.1, 0.7), false, 3.0)
		if fmod(phase_time, 8.0) < 2.0:
			draw_rect(Rect2(-4, -52, 8, 4), Color("ffce68"))

	# Os avisos direcionais dispensam contornos em volta do corpo.
	var warn := Color(1.0, 0.74, 0.3, 0.7)
	var direction := Vector2.from_angle(warning_angle)
	match warning_kind:
		0:
			draw_line(direction * 54.0, direction * 105.0, Color.CYAN, 4.0)
		1:
			for offset in [-0.5, 0.5]:
				var edge := direction.rotated(offset)
				draw_line(edge * 49.0, edge * 700.0, warn, 3.0)
		ATTACK_CROSS:
			for arm in range(4):
				var ray := direction.rotated(arm * PI * 0.5)
				draw_line(ray * 49.0, ray * 500.0, warn, 3.0)
		2:
			var pulse := Color(1.0, 0.72, 0.25, 0.75)
			for ray_index in range(8):
				var ray := direction.rotated(ray_index * TAU / 8.0)
				draw_line(ray * 55.0, ray * 73.0, pulse, 2.0)
		3:
			var last_angle := float(SPIRAL_STEPS - 1) * SPIRAL_ANGLE_STEP
			var gap := direction.rotated((last_angle + PI) * 0.5)
			for side in [-1.0, 1.0]:
				draw_line(gap * 53.0 * side, gap * 105.0 * side, Color.CYAN, 4.0)

## Escudo giratório: lado ciano virado para fora, deitado sobre o círculo.
func _draw_shield_panel(angle: float) -> void:
	var size := SHIELD_PANEL_ART.get_size() * SHIELD_PANEL_SCALE
	draw_set_transform(Vector2.from_angle(angle) * SHIELD_PANEL_RADIUS, angle - PI * 0.5, Vector2.ONE)
	# Brilho ciano suave atrás do escudo, pulsando devagar.
	var glow_size := SHIELD_GLOW_ART.get_size() * SHIELD_PANEL_SCALE
	var glow_alpha := 0.7 + 0.3 * sin(elapsed * 5.0)
	draw_texture_rect(SHIELD_GLOW_ART, Rect2(-glow_size * 0.5, glow_size), false, Color(1, 1, 1, glow_alpha))
	draw_texture_rect(SHIELD_PANEL_ART, Rect2(-size * 0.5, size), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _show_panels() -> bool:
	return true

func _draw_body(_color: Color) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	draw_texture_rect_region(BOSS_ART, Rect2(-48, -48, 96, 96), Rect2(460, 450, 420, 410))

class BossHurtbox extends Area2D:
	var boss: Node2D
	func _ready() -> void:
		collision_layer = 1 << 3
		collision_mask = 0
		var collision := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 38.0
		collision.shape = circle
		add_child(collision)
	func take_damage(amount: float, source_position: Vector2 = Vector2.INF) -> void:
		if is_instance_valid(boss):
			boss.call("take_damage", amount, source_position)
