extends "res://scripts/bosses/periastro.gd"
## Coletor-Mãe: anéis giratórios e invocação configurável de drones.
signal summon_requested(scene: PackedScene, where: Vector2)
@export var drone_scene: PackedScene
@export var summon_interval: float = 8.0
var summon_timer := 5.0

func _ready() -> void:
	super._ready()
	add_to_group("enemies")

func take_damage(amount: float, source_position: Vector2 = Vector2.INF) -> void:
	if dead or amount <= 0.0:
		return
	if phase == 2 and _has_panels() and source_position != Vector2.INF:
		var source_angle := global_position.angle_to_point(source_position)
		if absf(wrapf(source_angle - elapsed, -PI, PI)) < 0.30 or absf(wrapf(source_angle - elapsed - PI, -PI, PI)) < 0.30:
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
	summon_timer -= delta
	if summon_timer <= 0.0:
		summon_timer = summon_interval
		if drone_scene != null and _can_summon():
			for i in range(_summon_count()):
				var x_offset := (float(i) - float(_summon_count() - 1) * 0.5) * 46.0
				summon_requested.emit(drone_scene, global_position + Vector2(x_offset, 70))

func _has_panels() -> bool:
	return true

func _can_summon() -> bool:
	return true

func _summon_count() -> int:
	return 1

func _draw_body(color: Color) -> void:
	draw_rect(Rect2(-33, -33, 66, 66), color)
	draw_rect(Rect2(-27, -27, 54, 54), Color(0.18, 0.2, 0.26), false, 4.0)
	draw_line(Vector2(-33, 0), Vector2(33, 0), Color.WHITE, 2.0)

func _prepare_attack() -> void:
	warning_angle = elapsed * 0.5
	warning_kind = 2
	warning_time = 1.0

func _fire_warned() -> void:
	for i in range(14):
		_spawn(warning_angle + TAU * float(i) / 14.0, projectile_speed * 0.72)

