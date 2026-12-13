class_name Player
extends CharacterBody2D
## Elias: movimento, dash, mira, vidas, escudo e montagem de arma.
##
## O jogador consome a arma do módulo Claude por meio de equip_weapon()
## e expõe os atributos lidos pelos powerups.

signal lives_changed(current: int, maximum: int)
signal life_lost(lives_left: int)
signal died
signal shield_changed(current: int, maximum: int)
signal weapon_changed(weapon_id: String, display_name: String)

const WeaponCatalogScript := preload("res://scripts/weapons/weapon_catalog.gd")

const STAT_DAMAGE := &"damage_mult"
const STAT_FIRE_RATE := &"fire_rate_mult"
const STAT_MOVE_SPEED := &"move_speed_mult"
const STAT_DASH := &"dash_mult"
const STAT_SHIELD_MAX := &"shield_max"
const STAT_SHIELD_RECHARGE := &"shield_recharge_mult"

@export var max_lives: int = 3
@export var base_shield_max: int = 2
@export var move_speed: float = 330.0
@export var acceleration: float = 2400.0
@export var friction: float = 3000.0
@export var dash_speed: float = 920.0
@export var dash_duration: float = 0.18
@export var dash_cooldown: float = 0.75
@export var invulnerability_time: float = 2.0
@export var shield_recharge_delay: float = 4.0
@export var shield_recharge_time: float = 2.4
## Duração das cargas extras do Escudo Solar (ultimate).
@export var ultimate_shield_duration: float = 8.0
@export_range(0.1, 2.0, 0.05) var weapon_fire_rate_scale := 0.8
@export var arena_rect: Rect2 = Rect2(36.0, 86.0, 1208.0, 546.0)

var lives: int = 3
var shield: int = 2

var _alive: bool = true
var _controls_enabled: bool = true
var _invulnerable: float = 0.0
var _dash_timer: float = 0.0
var _dash_cooldown_timer: float = 0.0
var _dash_direction: Vector2 = Vector2.UP
var _aim_direction: Vector2 = Vector2.UP
var _shield_recharge_timer: float = 0.0
var _shield_recharge_progress: float = 0.0
var _ultimate_shield_time: float = 0.0
## Quantas das cargas atuais são extras do Escudo Solar.
var _ultimate_shield_extra: int = 0
var _stats: Dictionary = {}
var _weapon: Node2D = null

@onready var _weapon_mount: Node2D = $WeaponMount
@onready var _collision: CollisionShape2D = $CollisionShape2D
@onready var _ship: Sprite2D = $Ship


func _ready() -> void:
	add_to_group("player")
	collision_layer = 1 << 1
	collision_mask = 0
	lives = max_lives
	_reset_stats()
	shield = _shield_max_charges()
	_emit_lives()
	_emit_shield()
	queue_redraw()
	_equip_starting_weapon()


func _reset_stats() -> void:
	_stats = {
		STAT_DAMAGE: 1.0,
		STAT_FIRE_RATE: 1.0,
		STAT_MOVE_SPEED: 1.0,
		STAT_DASH: 1.0,
		STAT_SHIELD_MAX: float(base_shield_max),
		STAT_SHIELD_RECHARGE: 1.0,
	}


func _equip_starting_weapon() -> void:
	var weapon := WeaponCatalogScript.create(WeaponCatalogScript.BASIC) as Node2D
	if weapon != null:
		equip_weapon(weapon)


func _physics_process(delta: float) -> void:
	if not _alive:
		return

	_invulnerable = maxf(0.0, _invulnerable - delta)
	_dash_cooldown_timer = maxf(0.0, _dash_cooldown_timer - delta)
	_update_shield_regen(delta)
	_update_ultimate_shield(delta)
	_update_invulnerability_visual()

	if _controls_enabled:
		_update_aim()

	var dashing := _update_dash(delta)
	if not dashing:
		_handle_movement(delta)
	_clamp_to_arena()
	_update_weapon()
	queue_redraw()


func _update_aim() -> void:
	var to_mouse := get_global_mouse_position() - global_position
	if to_mouse.length_squared() > 1.0:
		_aim_direction = to_mouse.normalized()
		_ship.rotation = _aim_direction.angle() - PI * 0.5


func _handle_movement(delta: float) -> void:
	if not _controls_enabled:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		move_and_slide()
		return
	var move_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var target_velocity := move_input * get_current_move_speed()
	if move_input.is_zero_approx():
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	else:
		velocity = velocity.move_toward(target_velocity, acceleration * delta)
	move_and_slide()


func _update_dash(delta: float) -> bool:
	if _dash_timer > 0.0:
		_dash_timer = maxf(0.0, _dash_timer - delta)
		velocity = _dash_direction * dash_speed * get_stat(STAT_DASH)
		move_and_slide()
		return true

	if not _controls_enabled or _dash_cooldown_timer > 0.0:
		return false
	if not Input.is_action_just_pressed("dash"):
		return false

	var move_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := move_input if not move_input.is_zero_approx() else _aim_direction
	if direction.is_zero_approx():
		direction = Vector2.UP
	_dash_direction = direction.normalized()
	AudioManager.play_sfx("dash", -8.0)
	_dash_timer = dash_duration
	_dash_cooldown_timer = dash_cooldown
	_invulnerable = maxf(_invulnerable, dash_duration + 0.08)
	velocity = _dash_direction * dash_speed * get_stat(STAT_DASH)
	move_and_slide()
	return true


func _clamp_to_arena() -> void:
	global_position.x = clampf(global_position.x, arena_rect.position.x, arena_rect.end.x)
	global_position.y = clampf(global_position.y, arena_rect.position.y, arena_rect.end.y)


func _update_weapon() -> void:
	if not is_instance_valid(_weapon):
		return
	_weapon.call("set_aim", _aim_direction)
	var firing := _alive and _controls_enabled and Input.is_action_pressed("fire")
	_weapon.call("set_firing", firing)


func _update_shield_regen(delta: float) -> void:
	if _shield_recharge_timer > 0.0:
		_shield_recharge_timer = maxf(0.0, _shield_recharge_timer - delta)
		return
	var maximum := _shield_max_charges()
	if shield >= maximum:
		_shield_recharge_progress = 0.0
		return
	_shield_recharge_progress += delta * maxf(0.1, get_stat(STAT_SHIELD_RECHARGE))
	var interval := shield_recharge_time / maxf(0.1, get_stat(STAT_SHIELD_RECHARGE))
	if _shield_recharge_progress >= interval:
		_shield_recharge_progress -= interval
		shield += 1
		_emit_shield()
		if shield == 1:
			AudioManager.play_sfx("shield_on", -12.0, 0.0)
		queue_redraw()


## As cargas extras do Escudo Solar que sobrarem somem quando o tempo acaba.
func _update_ultimate_shield(delta: float) -> void:
	if _ultimate_shield_extra <= 0:
		_ultimate_shield_time = 0.0
		return
	_ultimate_shield_time = maxf(0.0, _ultimate_shield_time - delta)
	if _ultimate_shield_time <= 0.0:
		shield = maxi(0, shield - _ultimate_shield_extra)
		_ultimate_shield_extra = 0
		_emit_shield()


func get_ultimate_shield_time() -> float:
	return _ultimate_shield_time


func _update_invulnerability_visual() -> void:
	if _invulnerable > 0.0:
		modulate.a = 0.45 + 0.55 * absf(sin(_invulnerable * 26.0))
	else:
		modulate.a = 1.0


# --- Contrato público ----------------------------------------------------------

func take_damage(amount: int = 1) -> void:
	if not _alive or _invulnerable > 0.0 or amount <= 0:
		return
	_invulnerable = invulnerability_time
	_shield_recharge_timer = shield_recharge_delay
	_shield_recharge_progress = 0.0

	var remaining := amount
	if shield > 0:
		var absorbed := mini(shield, remaining)
		shield -= absorbed
		# O dano gasta primeiro as cargas extras do Escudo Solar.
		_ultimate_shield_extra = maxi(0, _ultimate_shield_extra - absorbed)
		remaining -= absorbed
		_emit_shield()
		AudioManager.play_sfx("shield_break" if shield == 0 else "shield_off", -12.0, 0.0)
		if remaining <= 0:
			return
	_lose_life()


func _lose_life() -> void:
	lives = maxi(0, lives - 1)
	if lives == 0:
		AudioManager.play_sfx("explosion_large", -9.0, 0.0)
	else:
		AudioManager.play_sfx("life_lost", -4.0, 0.0)
	_emit_lives()
	life_lost.emit(lives)
	if lives <= 0:
		_die()
		return
	shield = _shield_max_charges()
	_ultimate_shield_extra = 0
	_ultimate_shield_time = 0.0
	_emit_shield()
	_invulnerable = invulnerability_time
	_shield_recharge_timer = shield_recharge_delay
	queue_redraw()


func _die() -> void:
	if not _alive:
		return
	if get_parent() != null:
		var effect := preload("res://scripts/weapons/weapon_fx.gd").new()
		effect.kind = effect.Kind.BURST
		effect.radius = 42.0
		effect.duration = 0.6
		get_parent().add_child(effect)
		effect.global_position = global_position
	_alive = false
	_controls_enabled = false
	velocity = Vector2.ZERO
	visible = false
	if is_instance_valid(_weapon):
		_weapon.call("set_firing", false)
		_weapon.visible = false
		_weapon.process_mode = Node.PROCESS_MODE_DISABLED
	if _collision:
		_collision.set_deferred("disabled", true)
	died.emit()


func restore_life() -> bool:
	if not _alive or lives >= max_lives:
		return false
	lives += 1
	_emit_lives()
	return true


func get_stat(key: StringName) -> float:
	return float(_stats.get(key, 0.0))


func modify_stat(key: StringName, amount: float) -> void:
	var old_shield_max := _shield_max_charges()
	_stats[key] = float(_stats.get(key, 0.0)) + amount
	if key == STAT_SHIELD_MAX:
		var new_shield_max := _shield_max_charges()
		if new_shield_max > old_shield_max:
			shield += new_shield_max - old_shield_max
		_emit_shield()
		queue_redraw()


func grant_ultimate_shield(amount: float) -> void:
	if not _alive or amount <= 0.0:
		return
	var charges := maxi(1, ceili(amount / 20.0))
	# Não acumula com um Escudo Solar anterior: troca as extras que sobraram e renova o tempo.
	shield = shield - _ultimate_shield_extra + charges
	_ultimate_shield_extra = charges
	_ultimate_shield_time = ultimate_shield_duration
	_emit_shield()
	queue_redraw()


func equip_weapon(weapon: Node2D) -> void:
	if weapon == null or not is_instance_valid(weapon):
		return
	if is_instance_valid(_weapon):
		_weapon.queue_free()
	_weapon = weapon
	if weapon is WeaponBase:
		weapon.fire_rate_scale = weapon_fire_rate_scale
	_weapon_mount.add_child(weapon)
	weapon.position = Vector2.ZERO
	weapon.rotation = 0.0
	if weapon.has_method("setup"):
		weapon.call("setup", self, get_tree().current_scene)
	if weapon.has_signal("upgraded"):
		weapon.connect("upgraded", Callable(self, "_on_weapon_upgraded"))
	_on_weapon_upgraded(int(weapon.get("level")) if weapon.get("level") != null else 1)


func _on_weapon_upgraded(_new_level: int) -> void:
	if not is_instance_valid(_weapon):
		return
	var weapon_id := String(_weapon.get("weapon_id"))
	var display_name := String(_weapon.get("display_name"))
	weapon_changed.emit(weapon_id, display_name)


func get_weapon() -> Node2D:
	return _weapon


func get_weapon_display_name() -> String:
	if is_instance_valid(_weapon):
		return String(_weapon.get("display_name"))
	return "—"


func get_lives() -> int:
	return lives


func get_max_lives() -> int:
	return max_lives


func get_shield() -> int:
	return shield


func get_shield_max() -> int:
	return _shield_max_charges()


func is_alive() -> bool:
	return _alive


func is_dashing() -> bool:
	return _dash_timer > 0.0


func get_aim_direction() -> Vector2:
	return _aim_direction


func get_current_move_speed() -> float:
	return move_speed * maxf(0.1, get_stat(STAT_MOVE_SPEED))


func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled and _alive
	if not _controls_enabled:
		velocity = velocity.move_toward(Vector2.ZERO, friction * 0.1)
		_update_weapon()
	if is_instance_valid(_weapon):
		_weapon.process_mode = Node.PROCESS_MODE_INHERIT if _controls_enabled else Node.PROCESS_MODE_DISABLED


func _emit_lives() -> void:
	lives_changed.emit(lives, max_lives)


func _emit_shield() -> void:
	shield_changed.emit(shield, maxi(_shield_max_charges(), shield))


func _shield_max_charges() -> int:
	return maxi(1, roundi(float(_stats.get(STAT_SHIELD_MAX, base_shield_max))))


# --- Efeitos do jogador -------------------------------------------------------

func _draw() -> void:
	if not _alive:
		return

	if shield > 0:
		var ring_alpha := 0.18 + 0.08 * float(mini(shield, 4))
		draw_arc(Vector2.ZERO, 24.0, 0.0, TAU, 48, Color(0.35, 0.85, 1.0, ring_alpha), 2.0)

	if _ultimate_shield_extra > 0:
		# Anel dourado do Escudo Solar; pisca nos últimos 2 segundos.
		var blink := _ultimate_shield_time > 2.0 or fmod(_ultimate_shield_time, 0.3) > 0.12
		if blink:
			var pulse := 0.5 + 0.5 * sin(_ultimate_shield_time * 6.0)
			draw_arc(Vector2.ZERO, 33.0, 0.0, TAU, 48, Color(1.0, 0.78, 0.32, 0.55 + 0.3 * pulse), 3.0)
			for i in _ultimate_shield_extra:
				var angle := _ultimate_shield_time * 1.5 + TAU * float(i) / float(_ultimate_shield_extra)
				draw_circle(Vector2(cos(angle), sin(angle)) * 33.0, 4.0, Color(1.0, 0.95, 0.8, 0.95))

	if _invulnerable > 0.0:
		draw_arc(Vector2.ZERO, 29.0, -0.4, 2.2, 20, Color(1.0, 1.0, 1.0, 0.7), 1.5)

	if is_dashing():
		draw_line(-_dash_direction * 12.0, -_dash_direction * 42.0,
				Color(0.55, 0.9, 1.0, 0.35), 8.0)
