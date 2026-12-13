extends Node2D
## Projétil do jogador. Acerta, por distância, os nós do grupo `enemies`.

enum Style { BOLT, PELLET, ORB }

const FxScript := preload("res://scripts/weapons/weapon_fx.gd")
const BASIC_SHOT_TEXTURE := preload("res://assets/art/projectiles/basic_shot_sheet.png")
const BASIC_SHOT_FRAME_SIZE := Vector2(7.0, 17.0)

var velocity := Vector2.ZERO
var damage := 10.0
var radius := 4.0
var max_distance := 800.0
## Quantos inimigos extras o projétil atravessa.
var pierce := 0
var color := Color(0.55, 0.9, 1.0)
var style: Style = Style.BOLT
## Maior que zero: explode em área ao tocar um inimigo ou no fim do alcance.
var explode_radius := 0.0
## Distância a partir da qual o dano cai até `falloff_min` (negativo desliga).
var falloff_start := -1.0
var falloff_min := 0.35
## Usa a spritesheet do tiro básico fornecida pelo autor (apenas Style.BOLT).
var use_basic_art := false

var _travelled := 0.0
var _age := 0.0
var _already_hit: Array[Node] = []


func _ready() -> void:
	add_to_group("player_projectiles")
	z_index = 4
	rotation = velocity.angle()
	if use_basic_art:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _physics_process(delta: float) -> void:
	_age += delta
	var from := global_position
	var step := velocity * delta
	global_position = from + step
	_travelled += step.length()
	if _blocked_by_obstacle():
		return
	# Projéteis explosivos têm espoleta de proximidade: explodem ao passar perto.
	var detect_radius := radius if explode_radius <= 0.0 else maxf(radius, explode_radius * 0.5)
	for enemy in WeaponCombat.enemies_on_segment(get_tree(), from, global_position, detect_radius):
		if enemy in _already_hit:
			continue
		_already_hit.append(enemy)
		if explode_radius > 0.0:
			_explode()
			return
		WeaponCombat.hit(enemy, current_damage(), global_position)
		_spawn_fx(FxScript.Kind.SPARK, radius * 3.0, 0.15)
		if pierce <= 0:
			queue_free()
			return
		pierce -= 1
	if _travelled >= max_distance:
		if explode_radius > 0.0:
			_explode()
		else:
			queue_free()
		return
	if style == Style.ORB:
		queue_redraw()


## Obstáculos do estágio (grupo "obstacles") param o projétil.
func _blocked_by_obstacle() -> bool:
	for obstacle in get_tree().get_nodes_in_group("obstacles"):
		if obstacle.has_method("blocks_point") and obstacle.call("blocks_point", global_position, radius):
			if explode_radius > 0.0:
				_explode()
			else:
				_spawn_fx(FxScript.Kind.SPARK, radius * 3.0, 0.15)
				queue_free()
			return true
	return false


func current_damage() -> float:
	if falloff_start < 0.0 or _travelled <= falloff_start:
		return damage
	var t := clampf((_travelled - falloff_start) / maxf(max_distance - falloff_start, 1.0), 0.0, 1.0)
	return damage * lerpf(1.0, falloff_min, t)


func _explode() -> void:
	AudioManager.play_sfx("explosion_small", -12.0, 0.02)
	for enemy in WeaponCombat.enemies_in_circle(get_tree(), global_position, explode_radius):
		WeaponCombat.hit(enemy, damage, global_position)
	_spawn_fx(FxScript.Kind.BURST, explode_radius, 0.35)
	queue_free()


func _spawn_fx(kind: int, fx_radius: float, fx_duration: float) -> void:
	var parent := get_parent()
	if parent == null:
		return
	var fx := FxScript.new()
	fx.kind = kind
	fx.color = color
	fx.radius = fx_radius
	fx.duration = fx_duration
	parent.add_child(fx)
	fx.global_position = global_position


func _draw() -> void:
	match style:
		Style.BOLT:
			if use_basic_art:
				var frame := int(_age * 10.0) % 6
				var region := Rect2(BASIC_SHOT_FRAME_SIZE.x * float(frame), 0.0,
						BASIC_SHOT_FRAME_SIZE.x, BASIC_SHOT_FRAME_SIZE.y)
				draw_set_transform(Vector2.ZERO, PI * 0.5, Vector2(2.0, 2.0))
				draw_texture_rect_region(BASIC_SHOT_TEXTURE,
						Rect2(-BASIC_SHOT_FRAME_SIZE * 0.5, BASIC_SHOT_FRAME_SIZE), region)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				return
			draw_line(Vector2(-16, 0), Vector2.ZERO, Color(color, 0.45), radius * 1.8)
			draw_line(Vector2(-10, 0), Vector2(2, 0), color, radius)
			draw_circle(Vector2.ZERO, radius * 0.55, Color(1, 1, 1))
		Style.PELLET:
			draw_line(Vector2(-7, 0), Vector2.ZERO, Color(color, 0.5), radius * 1.4)
			draw_circle(Vector2.ZERO, radius, color)
			draw_circle(Vector2.ZERO, radius * 0.45, Color(1, 1, 1))
		Style.ORB:
			var r := radius * (1.0 + 0.18 * sin(_age * 22.0))
			draw_circle(Vector2.ZERO, r * 2.0, Color(color, 0.22))
			draw_circle(Vector2.ZERO, r, color)
			draw_arc(Vector2.ZERO, r * 1.45, _age * 8.0, _age * 8.0 + PI * 1.3, 16, Color(1, 1, 1, 0.8), 2.0)
