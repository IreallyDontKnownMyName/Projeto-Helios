extends Node2D
## Jogador falso do laboratório. Implementa a mesma interface pública que o
## Player da base deve oferecer (ver docs/BRANCHES_E_TAREFAS.md), para testar
## powerups e armas sem depender da branch deepseek.

signal life_lost(lives_left: int)
signal died
signal shield_changed(current: int, maximum: int)
signal lives_changed(current: int, maximum: int)

const BASE_SPEED := 280.0
const BASE_SHIELD := 2
const DEFAULT_STATS := {
	&"damage_mult": 1.0,
	&"fire_rate_mult": 1.0,
	&"move_speed_mult": 1.0,
	&"dash_mult": 1.0,
	&"shield_max": float(BASE_SHIELD),
	&"shield_recharge_mult": 1.0,
}

var stats: Dictionary = DEFAULT_STATS.duplicate()
var lives := 3
var max_lives := 3
var shield := BASE_SHIELD
var arena := Rect2(20, 20, 1240, 680)
## Se falso, a arma não recebe mira nem gatilho do mouse (usado nos testes).
var manual_control := true
## Ignora dano (usado nos testes de tempo de luta contra os chefes).
var invulnerable := false

var _weapon: Node2D = null
var _mount: Node2D


func _ready() -> void:
	add_to_group(&"player")
	_mount = Node2D.new()
	_mount.name = "WeaponMount"
	add_child(_mount)
	if _weapon == null:
		equip_weapon(WeaponCatalog.create(WeaponCatalog.BASIC))


func reset_run() -> void:
	stats = DEFAULT_STATS.duplicate()
	lives = max_lives
	shield = BASE_SHIELD
	equip_weapon(WeaponCatalog.create(WeaponCatalog.BASIC))
	lives_changed.emit(lives, max_lives)
	shield_changed.emit(shield, int(get_stat(&"shield_max")))


func get_stat(key: StringName) -> float:
	return float(stats.get(key, 1.0))


func modify_stat(key: StringName, amount: float) -> void:
	stats[key] = get_stat(key) + amount
	if key == &"shield_max":
		shield = mini(shield + int(amount), int(stats[key]))
		shield_changed.emit(shield, int(stats[key]))


func restore_life() -> bool:
	if lives >= max_lives:
		return false
	lives += 1
	lives_changed.emit(lives, max_lives)
	return true


func take_damage(_amount: int = 1) -> void:
	if invulnerable:
		return
	if shield > 0:
		shield -= 1
		shield_changed.emit(shield, int(get_stat(&"shield_max")))
		return
	lives = maxi(lives - 1, 0)
	life_lost.emit(lives)
	lives_changed.emit(lives, max_lives)
	if lives == 0:
		died.emit()


func equip_weapon(weapon: Node2D) -> void:
	if _weapon != null and is_instance_valid(_weapon):
		_weapon.queue_free()
	_weapon = weapon
	if weapon == null:
		return
	if _mount == null:
		return
	_mount.add_child(weapon)
	if weapon.has_method("setup"):
		weapon.setup(self, get_parent())


func get_weapon() -> Node2D:
	return _weapon


func _physics_process(delta: float) -> void:
	if not manual_control:
		return
	var direction := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	position += direction.normalized() * BASE_SPEED * get_stat(&"move_speed_mult") * delta
	position = position.clamp(arena.position, arena.end)
	if _weapon != null and is_instance_valid(_weapon):
		_weapon.set_aim(get_global_mouse_position() - global_position)
		_weapon.set_firing(Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
	queue_redraw()


func _draw() -> void:
	var aim := Vector2.RIGHT
	if _weapon != null and is_instance_valid(_weapon) and "aim_direction" in _weapon:
		aim = _weapon.aim_direction
	var side := aim.orthogonal()
	var hull := PackedVector2Array([aim * 18.0, -aim * 12.0 + side * 12.0, -aim * 6.0, -aim * 12.0 - side * 12.0])
	draw_colored_polygon(hull, Color(0.85, 0.9, 1.0))
	if shield > 0:
		draw_arc(Vector2.ZERO, 24.0, 0.0, TAU, 32, Color(0.4, 0.7, 1.0, 0.7), 2.0 + shield)
