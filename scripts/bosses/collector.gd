extends "res://scripts/bosses/periastro.gd"
## Coletor-Mãe: anéis giratórios e invocação configurável de drones.
signal summon_requested(scene: PackedScene, where: Vector2)
@export var drone_scene: PackedScene
@export var summon_interval: float = 8.0
@export var summon_warning_duration: float = 1.0
var summon_timer := 5.0
var summon_warning := 0.0
var summon_points: Array[Vector2] = []

func _ready() -> void:
	super._ready()
	add_to_group("enemies")

func take_damage(amount: float, source_position: Vector2 = Vector2.INF) -> void:
	if dead or amount <= 0.0:
		return
	if phase == 2 and _has_panels() and source_position != Vector2.INF:
		var source_angle := global_position.angle_to_point(source_position)
		if absf(wrapf(source_angle - elapsed, -PI, PI)) < SHIELD_PANEL_HALF_ANGLE or absf(wrapf(source_angle - elapsed - PI, -PI, PI)) < SHIELD_PANEL_HALF_ANGLE:
			return
	health = maxf(0.0, health - amount)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		dead = true
		_disable_hurtbox()
		_clear_all_projectiles()
		warning_kind = -1
		queue_redraw()
		defeated.emit()
	elif phase == 1 and health <= max_health * 0.5:
		phase = 2
		_on_enter_phase()
		phase_changed.emit(phase)

func _process(delta: float) -> void:
	super._process(delta)
	if dead or not is_instance_valid(player):
		return
	if summon_warning > 0.0:
		summon_warning = maxf(0.0, summon_warning - delta)
		if summon_warning == 0.0:
			if drone_scene != null and _can_summon():
				for point in summon_points:
					summon_requested.emit(drone_scene, point)
			summon_points.clear()
			summon_timer = maxf(summon_interval, 0.1)
	else:
		summon_timer -= delta
		if summon_timer <= 0.0 and drone_scene != null and _can_summon():
			_prepare_summon()

func _prepare_summon() -> void:
	summon_points.clear()
	var safe := arena_rect.grow(-24.0)
	if safe.size.x <= 0.0 or safe.size.y <= 0.0:
		safe = arena_rect
	var count := _summon_count()
	var spacing := minf(46.0, safe.size.x / float(maxi(count - 1, 1)))
	var half_span := float(count - 1) * spacing * 0.5
	var center_x := clampf(global_position.x, safe.position.x + half_span, safe.end.x - half_span)
	for i in range(count):
		var x_offset := (float(i) - float(count - 1) * 0.5) * spacing
		var point := Vector2(center_x + x_offset, global_position.y + 70)
		point.y = clampf(point.y, safe.position.y, safe.end.y)
		summon_points.append(point)
	summon_warning = maxf(summon_warning_duration, 0.1)
	queue_redraw()

func _on_enter_phase() -> void:
	super._on_enter_phase()
	summon_warning = 0.0
	summon_points.clear()
	summon_timer = maxf(summon_timer, 1.5)

func _is_telegraphing() -> bool:
	return super._is_telegraphing() or summon_warning > 0.0

func _has_panels() -> bool:
	return true


func _draw() -> void:
	super._draw()
	if dead or summon_warning <= 0.0:
		return
	for point in summon_points:
		var center := to_local(point)
		var color := Color(1.0, 0.78, 0.27, 0.9)
		for side in [-1.0, 1.0]:
			var start := center + Vector2(18.0 * side, -8.0)
			draw_line(start, start + Vector2(-7.0 * side, 8.0), color, 2)
			draw_line(start + Vector2(-7.0 * side, 8.0), start + Vector2(0.0, 16.0), color, 2)

func _can_summon() -> bool:
	return true

func _summon_count() -> int:
	return 1

func _draw_body(_color: Color) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	draw_texture_rect_region(BOSS_ART, Rect2(-48, -48, 96, 96), Rect2(1280, 50, 480, 350))

func _prepare_attack() -> void:
	if attack_index % 2 == 0:
		warning_angle = elapsed * 0.5
		warning_kind = 2
	else:
		warning_angle = global_position.angle_to_point(player.global_position)
		warning_kind = 1
	warning_time = 0.85
	attack_index += 1


func _fire_warned() -> void:
	if warning_kind != 2:
		super._fire_warned()
		return
	for i in range(14):
		_spawn(warning_angle + TAU * float(i) / 14.0, projectile_speed * 0.72)
