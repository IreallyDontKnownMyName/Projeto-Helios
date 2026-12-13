class_name EnemyBase
extends CharacterBody2D
## Base dos inimigos comuns da fundação.
##
## Cuida de vida, dano por contato, flash de dano, morte e disparo de
## projéteis. Subclasses implementam apenas _behaviour() e _draw(), sem
## sobrescrever _physics_process(). Todos os visuais são placeholders
## geométricos desenhados em código.

signal died(enemy: Node)

const DEATH_EFFECT := preload("res://scripts/weapons/weapon_fx.gd")
const ENEMY_BULLET_SCENE := preload("res://scenes/core/EnemyBullet.tscn")
const BULLET_LIFETIME := 5.0
const HIT_FLASH_TIME := 0.12
const HIT_FLASH_COLOR := Color(1.85, 1.85, 1.85, 1.0)
const PLAYER_HIT_PADDING := 16.0
const LABEL_FONT_SIZE := 10

@export var max_health: float = 30.0
@export var contact_damage: float = 10.0
@export var contact_cooldown: float = 0.7
@export var score_value: int = 10
@export var move_speed: float = 100.0
@export var contact_radius: float = 18.0
@export var hit_radius: float = 18.0
## Limites definidos pelo estágio para os inimigos da campanha.
var arena_rect := Rect2()

var health: float = 0.0
var is_dead: bool = false

var _player: Node2D = null
var _dead: bool = false
var _flash_time: float = 0.0
var _contact_time: float = 0.0


func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 1 << 3
	collision_mask = 0
	health = max_health
	_player = get_tree().get_first_node_in_group("player") as Node2D
	queue_redraw()


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_update_flash(delta)
	_update_contact(delta)
	_behaviour(delta)
	if arena_rect.has_area():
		var margin := maxf(contact_radius, hit_radius)
		var bounds := arena_rect.grow(-margin)
		if bounds.has_area():
			global_position = global_position.clamp(bounds.position, bounds.end)


## Virtual: cada subclasse implementa seu próprio movimento e ataques.
func _behaviour(_delta: float) -> void:
	pass


func take_damage(amount: float, _source_position: Vector2 = Vector2.INF) -> void:
	if _dead or amount <= 0.0:
		return
	health = maxf(health - amount, 0.0)
	_flash_time = HIT_FLASH_TIME
	modulate = HIT_FLASH_COLOR
	queue_redraw()
	if health <= 0.0:
		_die()


## Devolve o jogador atual; reconsulta o grupo se ele ainda não existia.
func get_player() -> Node2D:
	if is_instance_valid(_player):
		return _player
	_player = _find_player()
	return _player


func get_hit_radius() -> float:
	return hit_radius


## Dispara um EnemyBullet no pai do inimigo. Só funciona dentro da árvore.
func fire_bullet(direction: Vector2, speed: float, damage: float, color: Color,
		radius: float = 6.0) -> void:
	if not is_inside_tree():
		return
	var shot_direction := direction.normalized()
	if shot_direction.is_zero_approx():
		shot_direction = Vector2.DOWN
	var bullet_parent := get_parent()
	if bullet_parent == null:
		return
	var bullet := ENEMY_BULLET_SCENE.instantiate() as EnemyBullet
	if bullet == null:
		return
	bullet_parent.add_child(bullet)
	bullet.global_position = global_position + shot_direction * (contact_radius + 6.0)
	bullet.setup(damage, shot_direction, speed, BULLET_LIFETIME, color, radius)


## Rótulo pequeno e sempre horizontal, usado pelos placeholders.
func _draw_centered_label(text: String, baseline_y: float, color: Color,
		font_size: int = LABEL_FONT_SIZE) -> void:
	var font := ThemeDB.fallback_font
	if font == null:
		return
	var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0,
			font_size).x
	var origin := Vector2(-text_width * 0.5, baseline_y)
	draw_string(font, origin + Vector2(1.0, 1.0), text, HORIZONTAL_ALIGNMENT_LEFT,
			-1.0, font_size, Color(0.0, 0.0, 0.0, 0.7))
	draw_string(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, color)


func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var result := points.duplicate()
	if not result.is_empty():
		result.append(result[0])
	return result


func _find_player() -> Node2D:
	if not is_inside_tree():
		return null
	return get_tree().get_first_node_in_group("player") as Node2D


func _update_flash(delta: float) -> void:
	if _flash_time <= 0.0:
		return
	_flash_time = maxf(_flash_time - delta, 0.0)
	if _flash_time <= 0.0:
		modulate = Color.WHITE
	else:
		modulate = Color.WHITE.lerp(HIT_FLASH_COLOR, _flash_time / HIT_FLASH_TIME)


func _update_contact(delta: float) -> void:
	if _contact_time > 0.0:
		_contact_time = maxf(_contact_time - delta, 0.0)
	if _contact_time > 0.0:
		return
	var player := get_player()
	if player == null or not is_instance_valid(player):
		return
	if not player.has_method("take_damage"):
		return
	var hit_distance := contact_radius + PLAYER_HIT_PADDING
	if global_position.distance_squared_to(player.global_position) > hit_distance * hit_distance:
		return
	player.call("take_damage", 1)
	_contact_time = maxf(contact_cooldown, 0.05)


func _die() -> void:
	if _dead:
		return
	_dead = true
	is_dead = true
	if get_parent() != null:
		var effect := DEATH_EFFECT.new()
		effect.kind = DEATH_EFFECT.Kind.SPARK
		effect.radius = maxf(hit_radius * 2.5, 36.0)
		effect.duration = 0.28
		get_parent().add_child(effect)
		effect.global_position = global_position
	AudioManager.play_sfx("explosion_small", -17.0, 0.10)
	_on_death()
	died.emit(self)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null and game_state.has_method("add_kill"):
		game_state.call("add_kill", score_value)
	queue_free()


## Virtual: efeito de morte (fragmentos, explosões, etc.).
func _on_death() -> void:
	pass
