extends "res://scripts/bosses/collector.gd"
## Rainha das Marés: anéis de plasma e arcos anunciados.
@export var swarm_scene: PackedScene
@export_range(1, 6) var swarm_size: int = 3
var arc_warning := -1.0
var arc_y := 0.0
var arc_active := 0.0
var arc_hit := false

func _ready() -> void:
	drone_scene = swarm_scene
	super._ready()

func _has_panels() -> bool:
	return false

func _show_panels() -> bool:
	return false

func _can_summon() -> bool:
	return phase == 2

func _summon_count() -> int:
	return clampi(swarm_size, 1, 6)

func _draw_body(color: Color) -> void:
	var points := PackedVector2Array([Vector2(0, -38), Vector2(32, -12), Vector2(27, 20), Vector2(0, 37), Vector2(-27, 20), Vector2(-32, -12)])
	draw_colored_polygon(points, color)
	draw_arc(Vector2.ZERO, 23.0, PI, TAU, 20, Color(0.5, 0.95, 1.0), 4.0)
	draw_line(Vector2(-18, 18), Vector2(-25, 38), Color(0.5, 0.95, 1.0), 3.0)
	draw_line(Vector2(18, 18), Vector2(25, 38), Color(0.5, 0.95, 1.0), 3.0)

func _on_enter_phase() -> void:
	super._on_enter_phase()
	arc_warning = -1.0
	arc_active = 0.0
	arc_hit = false

func _prepare_attack() -> void:
	if phase == 2 and attack_index % 2 == 1 and is_instance_valid(player):
		arc_y = clampf(player.global_position.y, arena_rect.position.y + 40.0, arena_rect.end.y - 40.0)
		arc_warning = 1.2
		warning_kind = 4
		warning_time = 1.2
	elif phase == 1 and attack_index % 2 == 1:
		warning_kind = ATTACK_CROSS
		warning_angle = global_position.angle_to_point(player.global_position)
		warning_time = 0.85
	else:
		warning_kind = 2
		warning_angle = elapsed * 0.3
		warning_time = 0.85
	attack_index += 1

func _fire_warned() -> void:
	if warning_kind == 4:
		arc_active = 0.2
		arc_hit = false
		arc_warning = -1.0
		_try_arc_hit()
		return
	if warning_kind == ATTACK_CROSS:
		super._fire_warned()
		return
	_fire_plasma_ring(warning_angle, projectile_speed * 0.62)

func _process(delta: float) -> void:
	super._process(delta)
	if not dead and arc_active > 0.0:
		_try_arc_hit()
	arc_active = maxf(0.0, arc_active - delta)
	if not dead:
		queue_redraw()

func _try_arc_hit() -> void:
	if arc_hit or not is_instance_valid(player):
		return
	if absf(player.global_position.y - arc_y) < 22.0 and player.has_method("take_damage"):
		arc_hit = true
		player.call("take_damage", projectile_damage)

func _draw() -> void:
	super._draw()
	if dead:
		return
	if warning_kind == 4:
		draw_line(to_local(Vector2(arena_rect.position.x, arc_y)), to_local(Vector2(arena_rect.end.x, arc_y)), Color(1.0, 0.8, 0.2, 0.7), 5.0)
	if arc_active > 0.0:
		draw_line(to_local(Vector2(arena_rect.position.x, arc_y)), to_local(Vector2(arena_rect.end.x, arc_y)), Color.CYAN, 25.0)
