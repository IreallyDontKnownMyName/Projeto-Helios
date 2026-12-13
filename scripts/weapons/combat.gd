class_name WeaponCombat
extends RefCounted
## Utilitários de acerto compartilhados pelas armas do jogador.
##
## Os acertos são calculados por distância contra os nós do grupo `enemies`,
## sem depender das camadas de física dos outros módulos. Um alvo válido é um
## Node2D com `take_damage(amount)`. O raio de acerto vem de `get_hit_radius()`
## ou da propriedade `hit_radius`; sem nenhum dos dois, usa DEFAULT_RADIUS.

const ENEMY_GROUP := &"enemies"
const DEFAULT_RADIUS := 20.0


static func enemy_radius(enemy: Node) -> float:
	if enemy.has_method("get_hit_radius"):
		return float(enemy.call("get_hit_radius"))
	var value = enemy.get("hit_radius")
	if value != null:
		return float(value)
	return DEFAULT_RADIUS


static func is_valid_target(enemy: Node) -> bool:
	if not is_instance_valid(enemy) or not (enemy is Node2D):
		return false
	if enemy.is_queued_for_deletion() or not enemy.has_method("take_damage"):
		return false
	return enemy.get("is_dead") != true


static func get_enemies(tree: SceneTree) -> Array[Node2D]:
	var result: Array[Node2D] = []
	if tree == null:
		return result
	for node in tree.get_nodes_in_group(ENEMY_GROUP):
		if is_valid_target(node):
			result.append(node as Node2D)
	return result


static func enemies_in_circle(tree: SceneTree, center: Vector2, radius: float) -> Array[Node2D]:
	var result: Array[Node2D] = []
	for enemy in get_enemies(tree):
		if enemy.global_position.distance_to(center) <= radius + enemy_radius(enemy):
			result.append(enemy)
	return result


## Inimigos tocados por um segmento com meia largura `half_width`, do mais
## próximo de `from` ao mais distante.
static func enemies_on_segment(tree: SceneTree, from: Vector2, to: Vector2, half_width: float) -> Array[Node2D]:
	var result: Array[Node2D] = []
	for enemy in get_enemies(tree):
		var pos := enemy.global_position
		var closest := Geometry2D.get_closest_point_to_segment(pos, from, to)
		if closest.distance_to(pos) <= half_width + enemy_radius(enemy):
			result.append(enemy)
	result.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		return a.global_position.distance_squared_to(from) < b.global_position.distance_squared_to(from))
	return result


static func nearest_enemy(tree: SceneTree, from: Vector2, max_range: float, exclude: Array = []) -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	for enemy in get_enemies(tree):
		if enemy in exclude:
			continue
		var distance := enemy.global_position.distance_to(from) - enemy_radius(enemy)
		if distance <= max_range and distance < best_distance:
			best = enemy
			best_distance = distance
	return best


## Aplica dano. Repassa a posição de origem só se o alvo aceitar o segundo
## parâmetro (os painéis do Guardião do Periastro usam a origem para bloquear).
static func hit(enemy: Node, amount: float, source_position: Vector2 = Vector2.INF) -> void:
	if not is_valid_target(enemy) or amount <= 0.0:
		return
	if source_position != Vector2.INF and enemy.get_method_argument_count("take_damage") >= 2:
		enemy.call("take_damage", amount, source_position)
	else:
		enemy.call("take_damage", amount)
