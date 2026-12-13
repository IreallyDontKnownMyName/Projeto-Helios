extends Node2D
## Obstáculos que flutuam pela arena e quicam nas paredes.
##
## Cada obstáculo causa dano ao encostar no jogador e o empurra para fora,
## sem mudar a própria trajetória. Também bloqueia os inimigos comuns,
## absorve os tiros inimigos e os projéteis do jogador. Os chefes passam por
## baixo deles. Laser, arco e anel atingem inimigos direto, então não são
## bloqueados. A arte vem de assets/tiles/<estágio>_obstaculo.png.

const TILE := 64.0
## Mesma área jogável que o Player e os chefes usam.
const ARENA := Rect2(36.0, 86.0, 1208.0, 546.0)
const PREFIX := {1: "cinturao", 2: "coroa", 3: "fornalha"}
## Quantidade e velocidade (px/s) por estágio.
const SETTINGS := {
	1: {"count": 3, "speed": 45.0},
	2: {"count": 3, "speed": 60.0},
	3: {"count": 2, "speed": 70.0},
}
## Dano ao jogador por contato (uma carga de escudo ou uma vida).
const CONTACT_DAMAGE := 1
## Raio de colisão: um pouco menor que o desenho, para o contato parecer justo.
const RADIUS := 24.0
## Faixa onde nascem: longe das linhas de entrada dos inimigos e do jogador.
const SPAWN_AREA := Rect2(140.0, 270.0, 1000.0, 200.0)

var stage_index := 1
## Raiz dos chefes, que não são bloqueados.
var boss_root: Node = null

var _texture: Texture2D
var _items: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("obstacles")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var path := "res://assets/tiles/%s_obstaculo.png" % PREFIX.get(stage_index, PREFIX[1])
	if ResourceLoader.exists(path):
		_texture = load(path)
	_rng.seed = 4211 + stage_index * 97
	var settings: Dictionary = SETTINGS.get(stage_index, SETTINGS[1])
	var count := int(settings["count"])
	for i in count:
		# Espalhados em colunas para não nascerem um em cima do outro.
		var column_width := SPAWN_AREA.size.x / float(count)
		var pos := Vector2(
			SPAWN_AREA.position.x + column_width * (float(i) + _rng.randf_range(0.3, 0.7)),
			_rng.randf_range(SPAWN_AREA.position.y, SPAWN_AREA.end.y))
		var angle := _rng.randf_range(0.0, TAU)
		_items.append({
			"pos": pos,
			"vel": Vector2(cos(angle), sin(angle)) * float(settings["speed"]),
		})


## Posições e raio, para outros scripts (ex.: projéteis) testarem colisão.
func get_obstacle_positions() -> PackedVector2Array:
	var points := PackedVector2Array()
	for item in _items:
		points.append(to_global(item["pos"]))
	return points


func get_obstacle_radius() -> float:
	return RADIUS


## Devolve true se o ponto (com folga `margin`) está dentro de algum obstáculo.
func blocks_point(point: Vector2, margin := 0.0) -> bool:
	for item in _items:
		if to_global(item["pos"]).distance_to(point) <= RADIUS + margin:
			return true
	return false


func _physics_process(delta: float) -> void:
	for item in _items:
		_move(item, delta)
	_separate_obstacles()
	for item in _items:
		var center: Vector2 = to_global(item["pos"])
		_push_player(center)
		_push_enemies(center)
		_absorb_enemy_shots(center)
	queue_redraw()


func _move(item: Dictionary, delta: float) -> void:
	var pos: Vector2 = item["pos"] + item["vel"] * delta
	var vel: Vector2 = item["vel"]
	if pos.x < ARENA.position.x + RADIUS or pos.x > ARENA.end.x - RADIUS:
		vel.x = -vel.x
		pos.x = clampf(pos.x, ARENA.position.x + RADIUS, ARENA.end.x - RADIUS)
	if pos.y < ARENA.position.y + RADIUS or pos.y > ARENA.end.y - RADIUS:
		vel.y = -vel.y
		pos.y = clampf(pos.y, ARENA.position.y + RADIUS, ARENA.end.y - RADIUS)
	item["pos"] = pos
	item["vel"] = vel


## Obstáculos quicam entre si em vez de se sobrepor.
func _separate_obstacles() -> void:
	for a in _items.size():
		for b in range(a + 1, _items.size()):
			var first: Dictionary = _items[a]
			var second: Dictionary = _items[b]
			var offset: Vector2 = second["pos"] - first["pos"]
			var distance := offset.length()
			if distance >= RADIUS * 2.0 or distance < 0.001:
				continue
			var normal := offset / distance
			var overlap := RADIUS * 2.0 - distance
			first["pos"] -= normal * overlap * 0.5
			second["pos"] += normal * overlap * 0.5
			first["vel"] = (first["vel"] as Vector2).bounce(normal)
			second["vel"] = (second["vel"] as Vector2).bounce(normal)


## Encostar no obstáculo causa dano e empurra o jogador para fora.
## O movimento do obstáculo não muda com o contato.
func _push_player(center: Vector2) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or not player.visible:
		return
	var reach := RADIUS + _radius_of(player, 16.0)
	var offset := player.global_position - center
	if offset.length() >= reach:
		return
	if player.has_method("take_damage"):
		# O Player ignora dano repetido durante a invulnerabilidade após um acerto.
		player.call("take_damage", CONTACT_DAMAGE)
	var normal := offset.normalized() if offset.length() > 0.001 else Vector2.DOWN
	var target := center + normal * reach
	player.global_position = Vector2(
		clampf(target.x, ARENA.position.x, ARENA.end.x),
		clampf(target.y, ARENA.position.y, ARENA.end.y))


func _push_enemies(center: Vector2) -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not (enemy is Node2D) or enemy.get("is_dead") == true:
			continue
		if boss_root != null and boss_root.is_ancestor_of(enemy):
			continue
		var reach := RADIUS + _radius_of(enemy, 18.0)
		var offset: Vector2 = enemy.global_position - center
		if offset.length() >= reach:
			continue
		var normal := offset.normalized() if offset.length() > 0.001 else Vector2.UP
		enemy.global_position = center + normal * reach


func _absorb_enemy_shots(center: Vector2) -> void:
	for shot in get_tree().get_nodes_in_group("enemy_projectiles"):
		if not (shot is Node2D) or shot.is_queued_for_deletion():
			continue
		if shot.global_position.distance_to(center) > RADIUS + 4.0:
			continue
		if shot.has_method("remove_projectile"):
			shot.call("remove_projectile")
		else:
			shot.queue_free()


func _radius_of(node: Node, fallback: float) -> float:
	if node.has_method("get_hit_radius"):
		return float(node.call("get_hit_radius"))
	var value = node.get("hit_radius")
	return float(value) if value != null else fallback


func _draw() -> void:
	# Sem girar: a arte tem sombra projetada numa direção fixa.
	for item in _items:
		var pos: Vector2 = item["pos"]
		if _texture != null:
			draw_texture(_texture, pos - Vector2(TILE, TILE) * 0.5)
		else:
			draw_circle(pos, RADIUS, Color(0.45, 0.4, 0.38))
