class_name WeaponCatalog
extends RefCounted
## Fábrica e sorteio das armas do jogador.

const BASIC := &"basic"
const SPECIAL_IDS: Array[StringName] = [
	&"laser_lance",
	&"ion_bomb",
	&"drone_swarm",
	&"voltaic_arc",
	&"fragment_cannon",
	&"containment_ring",
]
const SCRIPTS := {
	&"basic": preload("res://scripts/weapons/basic_weapon.gd"),
	&"laser_lance": preload("res://scripts/weapons/laser_lance.gd"),
	&"ion_bomb": preload("res://scripts/weapons/ion_bomb.gd"),
	&"drone_swarm": preload("res://scripts/weapons/drone_swarm.gd"),
	&"voltaic_arc": preload("res://scripts/weapons/voltaic_arc.gd"),
	&"fragment_cannon": preload("res://scripts/weapons/fragment_cannon.gd"),
	&"containment_ring": preload("res://scripts/weapons/containment_ring.gd"),
}


static func create(id: StringName) -> WeaponBase:
	if not SCRIPTS.has(id):
		push_error("WeaponCatalog: arma desconhecida '%s'" % id)
		return null
	var weapon: WeaponBase = SCRIPTS[id].new()
	return weapon


## Dados de exibição de uma arma, sem deixá-la na cena.
static func get_info(id: StringName) -> Dictionary:
	var weapon := create(id)
	if weapon == null:
		return {}
	var info := {
		"id": id,
		"name": weapon.display_name,
		"role": weapon.role,
		"description": weapon.description,
		"upgrade": weapon.upgrade_text,
		"color": weapon.color,
		"icon": weapon.get_icon_path(),
	}
	weapon.free()
	return info


## Sorteia `count` armas especiais diferentes, sem a arma equipada.
static func roll_offer(current_id: StringName, rng: RandomNumberGenerator = null, count := 2) -> Array[StringName]:
	var pool: Array[StringName] = []
	for id in SPECIAL_IDS:
		if id != current_id:
			pool.append(id)
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi_range(0, i) if rng != null else randi_range(0, i)
		var swap := pool[i]
		pool[i] = pool[j]
		pool[j] = swap
	var result: Array[StringName] = []
	for i in mini(count, pool.size()):
		result.append(pool[i])
	return result
