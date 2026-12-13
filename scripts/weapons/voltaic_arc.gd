extends WeaponBase
## Arco Voltaico: raio que salta de um inimigo para o próximo.

const FIRST_RANGE := 430.0
const CHAIN_RANGE := 240.0
## Meio ângulo do cone de mira para escolher o primeiro alvo (radianos).
const AIM_CONE := 0.6
const CHAIN_DAMAGE_FALLOFF := 0.85
const BASE_TARGETS := 3
const MAX_TARGETS := 6

var max_targets := BASE_TARGETS


func _init() -> void:
	shot_sfx = "voltaic_arc"
	weapon_id = &"voltaic_arc"
	display_name = "Arco Voltaico"
	role = "Inimigos espalhados"
	description = "Raio que acerta o inimigo na mira e salta para os próximos, até 3 alvos."
	upgrade_text = "+25% de dano e o raio salta para mais um alvo."
	color = Color(1.0, 0.95, 0.35)
	base_damage = 16.0
	fire_rate = 2.2


func _on_level_changed() -> void:
	max_targets = mini(BASE_TARGETS + (level - 1), MAX_TARGETS)


func _fire() -> void:
	var origin := muzzle_position()
	var points := PackedVector2Array([origin])
	var current := _pick_first_target(origin)
	if current == null:
		points.append(origin + aim_direction * 110.0)
		spawn_fx(FxScript.Kind.BOLT, origin, 0.0, 0.1, jagged_path(points, 10.0, 5), 2.0)
		return
	var chained: Array[Node] = []
	var amount := get_damage()
	while current != null and chained.size() < max_targets:
		chained.append(current)
		var previous := points[points.size() - 1]
		points.append(current.global_position)
		WeaponCombat.hit(current, amount, previous)
		amount *= CHAIN_DAMAGE_FALLOFF
		current = WeaponCombat.nearest_enemy(get_tree(), current.global_position, CHAIN_RANGE, chained)
	spawn_fx(FxScript.Kind.BOLT, origin, 0.0, 0.16, jagged_path(points, 14.0, 6), 4.0)
	for i in range(1, points.size()):
		spawn_fx(FxScript.Kind.SPARK, points[i], 20.0, 0.18)


func _pick_first_target(origin: Vector2) -> Node2D:
	var best: Node2D = null
	var best_score := INF
	for enemy in WeaponCombat.get_enemies(get_tree()):
		var offset := enemy.global_position - origin
		var distance := offset.length() - WeaponCombat.enemy_radius(enemy)
		if distance > FIRST_RANGE:
			continue
		var angle := absf(aim_direction.angle_to(offset))
		if angle > AIM_CONE:
			continue
		var score := distance + angle * 300.0
		if score < best_score:
			best = enemy
			best_score = score
	return best
