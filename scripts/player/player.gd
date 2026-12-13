class_name Player
extends CharacterBody2D
## Jogador da fundação: movimento, mira, disparo, vida e escudo.
##
## O visual é um placeholder geométrico desenhado em _draw. As interfaces de
## upgrade, arma e dano estão documentadas em docs/INTEGRACAO_DEEPSEEK.md.

signal health_changed(current: int, maximum: int)
signal shield_changed(current: float, maximum: float)
signal died
signal weapon_changed(weapon_id: String, display_name: String)
signal upgrade_applied(upgrade_id: String, level: int)

const BASIC_WEAPON_ID := "basic"
const VALID_UPGRADES: Array[String] = [
	"move_speed",
	"damage",
	"extra_projectiles",
	"shield",
	"fire_rate",
	"range",
]

const BASE_BULLET_DAMAGE := 10.0
const BASE_BULLET_SPEED := 760.0
const BASE_BULLET_LIFETIME := 1.5
const BASE_SHOT_INTERVAL := 0.16
const BASE_SPREAD_DEGREES := 7.0
const SHIELD_PER_UPGRADE := 25.0

@export var max_health: int = 100
@export var max_shield: float = 60.0
@export var move_speed: float = 320.0
@export var acceleration: float = 2400.0
@export var friction: float = 3000.0
@export var invulnerability_time: float = 0.7
@export var shield_regen_delay: float = 4.0
@export var shield_regen_rate: float = 9.0
@export var arena_rect: Rect2 = Rect2(36.0, 86.0, 1208.0, 546.0)
@export var muzzle_distance: float = 24.0
@export var bullet_scene: PackedScene = preload("res://scenes/core/PlayerBullet.tscn")

var health: int = 0
var shield: float = 0.0

var _alive: bool = true
var _controls_enabled: bool = true
var _invulnerable: float = 0.0
var _shot_timer: float = 0.0
var _shield_regen_timer: float = 0.0
var _last_emitted_shield: float = -1.0
var _aim_direction: Vector2 = Vector2.UP
var _upgrades: Dictionary = {}

var _weapon_id: String = BASIC_WEAPON_ID
var _weapon_display_name: String = "Disparo Básico"
var _weapon_definition: Dictionary = {}
var _weapon_module: Node = null


func _ready() -> void:
	add_to_group("player")
	health = max_health
	shield = max_shield
	_last_emitted_shield = shield
	health_changed.emit(health, max_health)
	shield_changed.emit(shield, max_shield)
	weapon_changed.emit(_weapon_id, _weapon_display_name)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not _alive:
		return

	_invulnerable = maxf(0.0, _invulnerable - delta)
	_shot_timer = maxf(0.0, _shot_timer - delta)
	_update_shield_regen(delta)
	_update_invulnerability_visual()

	if _controls_enabled:
		_handle_movement(delta)
		_update_aim()
		if Input.is_action_pressed("shoot") and _shot_timer <= 0.0:
			_shoot()
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		move_and_slide()
		_clamp_to_arena()

	queue_redraw()


func _handle_movement(delta: float) -> void:
	var move_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var target_velocity := move_input * get_current_move_speed()
	if move_input.is_zero_approx():
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	else:
		velocity = velocity.move_toward(target_velocity, acceleration * delta)
	move_and_slide()
	_clamp_to_arena()


func _clamp_to_arena() -> void:
	global_position.x = clampf(global_position.x, arena_rect.position.x, arena_rect.end.x)
	global_position.y = clampf(global_position.y, arena_rect.position.y, arena_rect.end.y)


func _update_aim() -> void:
	var to_mouse := get_global_mouse_position() - global_position
	if to_mouse.length_squared() > 1.0:
		_aim_direction = to_mouse.normalized()


func _update_shield_regen(delta: float) -> void:
	if _shield_regen_timer > 0.0:
		_shield_regen_timer = maxf(0.0, _shield_regen_timer - delta)
		return
	if shield >= max_shield:
		return
	shield = minf(max_shield, shield + shield_regen_rate * delta)
	if absf(shield - _last_emitted_shield) >= 0.5:
		_last_emitted_shield = shield
		shield_changed.emit(shield, max_shield)
		queue_redraw()


func _update_invulnerability_visual() -> void:
	if _invulnerable > 0.0:
		modulate.a = 0.45 + 0.55 * absf(sin(_invulnerable * 28.0))
	else:
		modulate.a = 1.0


func _shoot() -> void:
	_shot_timer = get_current_shot_interval()

	if is_instance_valid(_weapon_module) and _weapon_module.has_method("fire"):
		_weapon_module.call("fire", _aim_direction)
		return

	var count := get_projectile_count()
	var spread := float(_weapon_definition.get("spread_degrees", BASE_SPREAD_DEGREES + 3.0 * float(count - 1)))
	spread = clampf(spread, 0.0, 70.0)
	var start_angle := -spread * 0.5
	var step := 0.0 if count <= 1 else spread / float(count - 1)

	for index in count:
		var offset := 0.0 if count <= 1 else start_angle + step * float(index)
		_spawn_bullet(_aim_direction.rotated(deg_to_rad(offset)))


func _spawn_bullet(direction: Vector2) -> void:
	var scene: PackedScene = _weapon_definition.get("bullet_scene", bullet_scene)
	if scene == null:
		scene = bullet_scene
	var bullet := scene.instantiate() as Node2D
	if bullet == null:
		return

	var color: Color = _weapon_definition.get("color", Color("8ef6ff"))
	var damage := float(_weapon_definition.get("damage", get_current_damage()))
	var speed := float(_weapon_definition.get("projectile_speed", BASE_BULLET_SPEED))
	var range_level := get_upgrade_level("range")
	var lifetime := float(_weapon_definition.get("lifetime",
			BASE_BULLET_LIFETIME * (1.0 + 0.15 * float(range_level))))
	var piercing := int(_weapon_definition.get("piercing", 0))
	var bullet_scale := float(_weapon_definition.get("scale", 1.0))

	if bullet.has_method("setup"):
		bullet.call("setup", damage, direction, speed, lifetime, piercing, color, bullet_scale)

	var bullet_parent := get_parent()
	if bullet_parent == null:
		bullet.queue_free()
		return
	bullet_parent.add_child(bullet)
	bullet.global_position = global_position + direction * muzzle_distance


# --- API de dano, vida e escudo -------------------------------------------------

func take_damage(amount: float, _source_position: Vector2 = Vector2.ZERO) -> void:
	if not _alive or amount <= 0.0 or _invulnerable > 0.0:
		return
	_invulnerable = invulnerability_time
	_shield_regen_timer = shield_regen_delay

	var remaining := amount
	if shield > 0.0:
		var absorbed := minf(shield, remaining)
		shield -= absorbed
		remaining -= absorbed
		_last_emitted_shield = shield
		shield_changed.emit(shield, max_shield)

	if remaining > 0.0:
		health = maxi(0, health - int(ceil(remaining)))
		health_changed.emit(health, max_health)

	if health <= 0:
		_die()


func heal(amount: int) -> void:
	if not _alive or amount <= 0:
		return
	health = mini(max_health, health + amount)
	health_changed.emit(health, max_health)


func restore_shield(amount: float) -> void:
	if not _alive or amount <= 0.0:
		return
	shield = minf(max_shield, shield + amount)
	_last_emitted_shield = shield
	shield_changed.emit(shield, max_shield)
	queue_redraw()


func is_alive() -> bool:
	return _alive


func get_health() -> int:
	return health


func get_max_health() -> int:
	return max_health


func get_shield() -> float:
	return shield


func get_max_shield() -> float:
	return max_shield


func _die() -> void:
	if not _alive:
		return
	_alive = false
	_controls_enabled = false
	health = 0
	velocity = Vector2.ZERO
	visible = false
	var shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape:
		shape.set_deferred("disabled", true)
	died.emit()


func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled and _alive
	if not _controls_enabled:
		velocity = velocity.move_toward(Vector2.ZERO, friction * 0.1)


# --- API de upgrades ------------------------------------------------------------

func apply_upgrade(upgrade_id: String, levels: int = 1) -> bool:
	if levels <= 0 or not VALID_UPGRADES.has(upgrade_id) or not _alive:
		return false

	_upgrades[upgrade_id] = int(_upgrades.get(upgrade_id, 0)) + levels

	if upgrade_id == "shield":
		max_shield += SHIELD_PER_UPGRADE * float(levels)
		shield = minf(max_shield, shield + SHIELD_PER_UPGRADE * float(levels))
		_last_emitted_shield = shield
		shield_changed.emit(shield, max_shield)

	upgrade_applied.emit(upgrade_id, int(_upgrades[upgrade_id]))
	queue_redraw()
	return true


func get_upgrade_level(upgrade_id: String) -> int:
	return int(_upgrades.get(upgrade_id, 0))


func get_current_move_speed() -> float:
	var level := get_upgrade_level("move_speed")
	return move_speed * (1.0 + 0.12 * float(level))


func get_current_damage() -> float:
	var base_damage := float(_weapon_definition.get("damage", BASE_BULLET_DAMAGE))
	var level := get_upgrade_level("damage")
	return base_damage * (1.0 + 0.20 * float(level))


func get_current_shot_interval() -> float:
	var base_interval := float(_weapon_definition.get("interval", BASE_SHOT_INTERVAL))
	var level := get_upgrade_level("fire_rate")
	return maxf(0.05, base_interval * pow(0.88, float(level)))


func get_projectile_count() -> int:
	var base_count := int(_weapon_definition.get("projectile_count", 1))
	return maxi(1, base_count + get_upgrade_level("extra_projectiles"))


# --- API de armas ---------------------------------------------------------------

func equip_weapon(weapon_id: String, definition: Dictionary = {}) -> bool:
	if weapon_id.is_empty() or not _alive:
		return false

	if is_instance_valid(_weapon_module):
		_weapon_module.queue_free()
		_weapon_module = null

	_weapon_id = weapon_id
	_weapon_definition = {}

	if weapon_id == BASIC_WEAPON_ID:
		_weapon_display_name = "Disparo Básico"
	else:
		_weapon_definition = definition.duplicate(true)
		_weapon_display_name = String(_weapon_definition.get("display_name", weapon_id))
		var scene: PackedScene = _weapon_definition.get("weapon_scene", null)
		if scene != null:
			var module := scene.instantiate()
			if module is Node:
				add_child(module)
				_weapon_module = module
				if module.has_method("setup_weapon"):
					module.call("setup_weapon", self)

	weapon_changed.emit(_weapon_id, _weapon_display_name)
	return true


func get_weapon_id() -> String:
	return _weapon_id


func get_weapon_display_name() -> String:
	return _weapon_display_name


func get_aim_direction() -> Vector2:
	return _aim_direction


# --- Placeholder geométrico -----------------------------------------------------

func _draw() -> void:
	if not _alive:
		return

	var hull_color := Color("58c8ff")
	var body_color := Color("0b1a2a")

	draw_circle(Vector2.ZERO, 18.0, Color(0.2, 0.6, 1.0, 0.08))
	draw_circle(Vector2.ZERO, 15.0, body_color)
	draw_arc(Vector2.ZERO, 16.0, 0.0, TAU, 40, hull_color, 2.0)

	draw_set_transform(Vector2.ZERO, _aim_direction.angle() + PI * 0.5, Vector2.ONE)
	var ship := PackedVector2Array([
		Vector2(0.0, -19.0),
		Vector2(12.0, 12.0),
		Vector2(0.0, 7.0),
		Vector2(-12.0, 12.0),
	])
	draw_colored_polygon(ship, hull_color)
	draw_line(Vector2(0.0, -8.0), Vector2(0.0, -25.0), Color("d9fbff"), 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if shield > 0.5:
		var shield_ratio := shield / maxf(1.0, max_shield)
		var ring_color := Color(0.35, 0.85, 1.0, 0.18 + 0.32 * shield_ratio)
		draw_arc(Vector2.ZERO, 24.0, 0.0, TAU, 48, ring_color, 2.0)

	if _invulnerable > 0.0:
		draw_arc(Vector2.ZERO, 29.0, -0.4, 2.2, 20, Color(1.0, 1.0, 1.0, 0.7), 1.5)
