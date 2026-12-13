class_name WeaponBase
extends Node2D
## Base de todas as armas do jogador.
##
## O Player adiciona a arma como filha (ponto de montagem no centro da nave)
## e, a cada frame, chama `set_aim(direção)` e `set_firing(botão_pressionado)`.
## A arma controla a própria cadência e lê `damage_mult` e `fire_rate_mult`
## do jogador a cada disparo; por isso as melhorias passam sozinhas para uma
## arma nova. O jogador é encontrado por `setup()` ou, se ninguém chamar,
## pelo ancestral (ou primeiro nó) do grupo `player`.

signal fired
signal upgraded(new_level: int)

const ProjectileScript := preload("res://scripts/weapons/projectile.gd")
const FxScript := preload("res://scripts/weapons/weapon_fx.gd")

## Bônus de dano por nível de melhoria da arma (+25% por nível).
const DAMAGE_PER_LEVEL := 0.25
const MAX_LEVEL := 5
const ICON_PATH := "res://assets/placeholders/items/weapon_%s.svg"

var weapon_id: StringName = &""
var display_name := ""
## Papel curto mostrado na tela de recompensa.
var role := ""
var description := ""
## Texto do efeito ganho ao escolher "Melhorar arma".
var upgrade_text := ""
var color := Color.WHITE
var base_damage := 10.0
## Disparos ou pulsos de dano por segundo, antes dos modificadores.
var fire_rate := 6.0
var fire_rate_scale := 1.0
var level := 1

var player: Node = null
## Onde os projéteis são criados. Padrão: cena atual.
var projectile_root: Node = null
var aim_direction := Vector2.RIGHT
var firing := false

var shot_sfx := ""
var trigger_sfx := ""

var _cooldown := 0.0
var _trigger_audio: AudioStreamPlayer


func setup(owner_player: Node, root: Node = null) -> void:
	player = owner_player
	projectile_root = root


func set_aim(direction: Vector2) -> void:
	if direction.length_squared() > 0.0001:
		aim_direction = direction.normalized()


func set_firing(pressed: bool) -> void:
	if firing == pressed:
		return
	firing = pressed
	if trigger_sfx.is_empty():
		return
	if firing:
		if _trigger_audio == null:
			_trigger_audio = AudioManager.create_sfx_player(trigger_sfx, -13.0)
			add_child(_trigger_audio)
		_trigger_audio.play()
	elif _trigger_audio != null:
		_trigger_audio.stop()


func get_stat(key: StringName) -> float:
	var owner_player := _get_player()
	if owner_player != null and owner_player.has_method("get_stat"):
		return float(owner_player.call("get_stat", key))
	return 1.0


func get_damage() -> float:
	return base_damage * (1.0 + DAMAGE_PER_LEVEL * (level - 1)) * get_stat(&"damage_mult")


func get_fire_interval() -> float:
	return 1.0 / maxf(fire_rate * fire_rate_scale * get_stat(&"fire_rate_mult"), 0.01)


func can_upgrade() -> bool:
	return level < MAX_LEVEL


func upgrade() -> void:
	set_level(level + 1)
	upgraded.emit(level)


func set_level(new_level: int) -> void:
	level = clampi(new_level, 1, MAX_LEVEL)
	_on_level_changed()


func get_icon_path() -> String:
	return ICON_PATH % weapon_id


func _physics_process(delta: float) -> void:
	_cooldown -= delta
	if firing and _cooldown <= 0.0:
		_fire()
		if not shot_sfx.is_empty():
			AudioManager.play_sfx(shot_sfx, -15.0, 0.03)
		fired.emit()
		_cooldown = get_fire_interval()
	elif _cooldown < 0.0:
		_cooldown = 0.0
	_tick(delta)
	queue_redraw()


## Sobrescrever: um disparo.
func _fire() -> void:
	pass


## Sobrescrever: lógica contínua por frame de física.
func _tick(_delta: float) -> void:
	pass


## Sobrescrever: aplicar o efeito extra do nível atual.
func _on_level_changed() -> void:
	pass


func _get_player() -> Node:
	if player != null and is_instance_valid(player):
		return player
	var node := get_parent()
	while node != null:
		if node.is_in_group(&"player"):
			player = node
			return player
		node = node.get_parent()
	if is_inside_tree():
		player = get_tree().get_first_node_in_group(&"player")
	return player


func get_world() -> Node:
	if projectile_root != null and is_instance_valid(projectile_root):
		return projectile_root
	var scene := get_tree().current_scene
	return scene if scene != null else get_tree().root


func muzzle_position() -> Vector2:
	return global_position + aim_direction * 18.0


func spawn_projectile(direction: Vector2, speed: float, props: Dictionary, offset := Vector2.ZERO) -> Node2D:
	return spawn_projectile_at(muzzle_position() + offset, direction, speed, props)


func spawn_projectile_at(origin: Vector2, direction: Vector2, speed: float, props: Dictionary) -> Node2D:
	var projectile := ProjectileScript.new()
	projectile.velocity = direction.normalized() * speed
	projectile.color = color
	for key in props:
		projectile.set(key, props[key])
	get_world().add_child(projectile)
	projectile.global_position = origin
	return projectile


func spawn_fx(kind: int, origin: Vector2, fx_radius: float, duration: float, points := PackedVector2Array(), width := 3.0) -> void:
	var fx := FxScript.new()
	fx.kind = kind
	fx.color = color
	fx.radius = fx_radius
	fx.duration = duration
	fx.points_global = points
	fx.width = width
	get_world().add_child(fx)
	fx.global_position = origin


## Raio em zigue-zague entre pontos globais (Arco Voltaico, descargas).
static func jagged_path(points: PackedVector2Array, jitter: float, segments: int) -> PackedVector2Array:
	var result := PackedVector2Array()
	for i in points.size() - 1:
		var a := points[i]
		var b := points[i + 1]
		var normal := (b - a).orthogonal().normalized()
		for s in segments:
			var t := float(s) / segments
			var offset := 0.0 if s == 0 else randf_range(-jitter, jitter)
			result.append(a.lerp(b, t) + normal * offset)
	if points.size() > 0:
		result.append(points[points.size() - 1])
	return result
