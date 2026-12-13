class_name PlaceholderBoss
extends CharacterBody2D
## Chefe placeholder geométrico para testar o fluxo dos três estágios.
##
## Não representa um encontro real: flutua, dispara padrões simples e avisa
## quando morre. Todos os visuais são desenhados por código, sem assets.

signal defeated
signal health_changed(current: float, maximum: float)

const ENEMY_BULLET_SCENE: PackedScene = preload("res://scenes/core/EnemyBullet.tscn")

const HOVER_Y := 150.0
const ARENA_MIN_X := 260.0
const ARENA_MAX_X := 1020.0
const MOVE_SPEED := 140.0
const FAN_INTERVAL := 1.2
const BURST_INTERVAL := 3.2
const TELEGRAPH_DURATION := 0.5
const FAN_BULLETS := 3
const RADIAL_BULLETS := 10
const BULLET_LIFETIME := 5.0
const BULLET_RADIUS := 7.0
const HIT_FLASH_DURATION := 0.12

var display_name: String = "Guardião Placeholder"
var max_health: float = 500.0
var stage_index: int = 1
var accent_color: Color = Color("ff7a59")
var player: Node2D
var health: float = 0.0

var _fan_timer: float = FAN_INTERVAL
var _burst_timer: float = BURST_INTERVAL
var _telegraph_active: bool = false
var _flash_timer: float = 0.0
var _move_direction: float = 1.0
var _time: float = 0.0
var _defeated: bool = false


func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 2
	collision_mask = 0
	health = max_health
	if player == null:
		player = _find_player()
	_fan_timer = FAN_INTERVAL + randf_range(-0.08, 0.08)
	_burst_timer = BURST_INTERVAL + randf_range(-0.2, 0.2)
	health_changed.emit(health, max_health)
	queue_redraw()


func setup_boss(p_player: Node2D, p_stage_index: int) -> void:
	player = p_player
	stage_index = p_stage_index
	if is_node_ready():
		_apply_setup()


func take_damage(amount: float) -> void:
	if _defeated or amount <= 0.0:
		return
	if not is_node_ready():
		health = max_health
	health = maxf(0.0, health - amount)
	_flash_timer = HIT_FLASH_DURATION
	health_changed.emit(health, max_health)
	queue_redraw()
	if health <= 0.0:
		_die()


func _apply_setup() -> void:
	if player == null:
		player = _find_player()
	health = max_health
	health_changed.emit(health, max_health)
	queue_redraw()


func _find_player() -> Node2D:
	if not is_inside_tree():
		return null
	return get_tree().get_first_node_in_group("player") as Node2D


func _get_player() -> Node2D:
	if is_instance_valid(player):
		return player
	player = null
	player = _find_player()
	return player


func _physics_process(delta: float) -> void:
	if _defeated:
		return
	_time += delta
	_flash_timer = maxf(0.0, _flash_timer - delta)
	_update_movement(delta)
	_update_attacks(delta)
	queue_redraw()


func _update_movement(delta: float) -> void:
	var next_x := global_position.x + _move_direction * MOVE_SPEED * delta
	if next_x >= ARENA_MAX_X:
		next_x = ARENA_MAX_X
		_move_direction = -1.0
	elif next_x <= ARENA_MIN_X:
		next_x = ARENA_MIN_X
		_move_direction = 1.0
	var target_y := HOVER_Y + sin(_time * 1.7) * 10.0
	var next_y := move_toward(global_position.y, target_y, MOVE_SPEED * delta)
	global_position = Vector2(next_x, next_y)


func _update_attacks(delta: float) -> void:
	_fan_timer -= delta
	if _fan_timer <= 0.0:
		_fire_fan()
		_fan_timer = FAN_INTERVAL + randf_range(-0.08, 0.16)

	_burst_timer -= delta
	if not _telegraph_active and _burst_timer <= TELEGRAPH_DURATION:
		_telegraph_active = true
		queue_redraw()
	if _telegraph_active and _burst_timer <= 0.0:
		_telegraph_active = false
		_fire_radial_burst()
		_burst_timer = BURST_INTERVAL + randf_range(-0.25, 0.35)


func _fire_fan() -> void:
	var target := _get_player()
	if target == null:
		return
	var aim := target.global_position - global_position
	if aim.length_squared() <= 0.001:
		aim = Vector2.DOWN
	aim = aim.normalized()
	for index in FAN_BULLETS:
		var spread_step := 28.0 / float(maxi(1, FAN_BULLETS - 1))
		var angle_offset := deg_to_rad(-14.0 + spread_step * float(index))
		var direction := aim.rotated(angle_offset)
		_spawn_bullet(direction, randf_range(8.0, 10.0), randf_range(190.0, 230.0))


func _fire_radial_burst() -> void:
	for index in RADIAL_BULLETS:
		var angle := TAU * float(index) / float(RADIAL_BULLETS)
		angle += randf_range(-0.035, 0.035)
		var direction := Vector2(cos(angle), sin(angle))
		_spawn_bullet(direction, randf_range(8.0, 10.0), randf_range(180.0, 240.0))


func _spawn_bullet(direction: Vector2, damage: float, speed: float) -> void:
	if _defeated or not is_inside_tree():
		return
	var bullet := ENEMY_BULLET_SCENE.instantiate() as EnemyBullet
	if bullet == null:
		return
	var holder := get_parent()
	if holder == null:
		bullet.queue_free()
		return
	holder.add_child(bullet)
	var shot_direction := direction.normalized()
	bullet.setup(damage, shot_direction, speed, BULLET_LIFETIME,
			accent_color.lightened(0.15), BULLET_RADIUS)
	bullet.global_position = global_position + shot_direction * 72.0


func _die() -> void:
	if _defeated:
		return
	_defeated = true
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null and game_state.has_method("add_kill"):
		game_state.call("add_kill", 500)
	defeated.emit()
	queue_free()


func _draw() -> void:
	var flash_ratio := clampf(_flash_timer / HIT_FLASH_DURATION, 0.0, 1.0)
	var body_fill := Color(0.07, 0.05, 0.1, 0.97)
	if flash_ratio > 0.0:
		body_fill = body_fill.lerp(Color(1.0, 0.94, 0.88, 1.0), flash_ratio * 0.55)
	var border_color := accent_color.lerp(Color.WHITE, flash_ratio * 0.7)

	var outer_points := _make_hexagon(66.0, PI / 6.0)
	draw_colored_polygon(outer_points, body_fill)
	draw_polyline(_close_polygon(outer_points), border_color, 3.0, true)

	if _telegraph_active:
		var pulse := 0.5 + 0.5 * sin(_time * 26.0)
		var overlay := Color(accent_color.r, accent_color.g, accent_color.b, 0.14 + 0.2 * pulse)
		draw_colored_polygon(outer_points, overlay)
		var progress := 1.0 - clampf(_burst_timer / TELEGRAPH_DURATION, 0.0, 1.0)
		var ring_radius := lerpf(72.0, 104.0, progress)
		var ring_color := Color(accent_color.r, accent_color.g, accent_color.b, 0.85)
		draw_arc(Vector2.ZERO, ring_radius, 0.0, TAU, 64, ring_color, 3.0, true)

	for index in 6:
		var spoke_angle := PI / 6.0 + TAU * float(index) / 6.0
		var spoke := Vector2(cos(spoke_angle), sin(spoke_angle))
		draw_line(spoke * 36.0, spoke * 62.0,
				Color(accent_color.r, accent_color.g, accent_color.b, 0.35), 1.0)

	draw_arc(Vector2.ZERO, 52.0, 0.0, TAU, 48,
			Color(accent_color.r, accent_color.g, accent_color.b, 0.55), 2.0, true)
	draw_arc(Vector2.ZERO, 36.0, 0.0, TAU, 40,
			Color(1.0, 0.9, 0.8, 0.18), 1.5, true)

	var core_pulse := 1.0 + sin(_time * 3.2) * 0.08
	draw_circle(Vector2.ZERO, 26.0 * core_pulse,
			Color(accent_color.r, accent_color.g, accent_color.b, 0.18))
	draw_circle(Vector2.ZERO, 20.0 * core_pulse, accent_color)
	draw_circle(Vector2.ZERO, 8.0, Color(1.0, 0.95, 0.9, 0.95))

	_draw_status()


func _draw_status() -> void:
	var font := ThemeDB.fallback_font
	var text_width := 280.0
	draw_string(font, Vector2(-text_width * 0.5, -126.0), "CHEFE",
			HORIZONTAL_ALIGNMENT_CENTER, text_width, 16, accent_color.lightened(0.35))
	draw_string(font, Vector2(-text_width * 0.5, -104.0), display_name,
			HORIZONTAL_ALIGNMENT_CENTER, text_width, 18, Color(0.96, 0.92, 0.86))

	var bar_width := 136.0
	var bar_rect := Rect2(Vector2(-bar_width * 0.5, -94.0), Vector2(bar_width, 8.0))
	draw_rect(bar_rect, Color(0.02, 0.03, 0.06, 0.92))
	var health_ratio := 0.0
	if max_health > 0.0:
		health_ratio = clampf(health / max_health, 0.0, 1.0)
	if health_ratio > 0.0:
		var fill_width := maxf(2.0, (bar_width - 2.0) * health_ratio)
		var fill_rect := Rect2(bar_rect.position + Vector2(1.0, 1.0),
				Vector2(fill_width, bar_rect.size.y - 2.0))
		draw_rect(fill_rect, accent_color)
	draw_rect(bar_rect, Color(0.96, 0.92, 0.86, 0.7), false, 1.0, true)


func _make_hexagon(radius: float, angle_offset: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in 6:
		var angle := angle_offset + TAU * float(index) / 6.0
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points


func _close_polygon(points: PackedVector2Array) -> PackedVector2Array:
	var closed := points.duplicate()
	if not closed.is_empty():
		closed.append(closed[0])
	return closed
