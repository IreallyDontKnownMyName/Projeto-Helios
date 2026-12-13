class_name PowerupCatalog
extends RefCounted
## Dados, sorteio e aplicação dos powerups. Todos os valores ficam aqui.
##
## Os efeitos são somados aos atributos do jogador via `modify_stat(chave, valor)`,
## então se acumulam: Dano duas vezes = damage_mult 1.0 + 0.25 + 0.25 = 1.5.
## `shield_recharge_mult` 1.3 significa recarga 30% mais rápida.

const OPTIONS_PER_CHOICE := 3
const ICON_PATH := "res://assets/placeholders/items/powerup_%s.svg"

const ORDER: Array[StringName] = [
	&"damage",
	&"fire_rate",
	&"speed",
	&"shield",
	&"recharge",
	&"extra_life",
]

const POWERUPS := {
	&"damage": {
		"name": "Dano",
		"description": "+25% de dano em todas as armas.",
		"color": Color(1.0, 0.4, 0.35),
		"effects": {&"damage_mult": 0.25},
	},
	&"fire_rate": {
		"name": "Cadência",
		"description": "+20% de velocidade de ataque.",
		"color": Color(1.0, 0.8, 0.3),
		"effects": {&"fire_rate_mult": 0.20},
	},
	&"speed": {
		"name": "Velocidade",
		"description": "+15% de movimento e dash mais longo.",
		"color": Color(0.45, 0.95, 0.6),
		"effects": {&"move_speed_mult": 0.15, &"dash_mult": 0.15},
	},
	&"shield": {
		"name": "Escudo Reforçado",
		"description": "+1 carga de escudo.",
		"color": Color(0.4, 0.7, 1.0),
		"effects": {&"shield_max": 1.0},
	},
	&"recharge": {
		"name": "Recarga Rápida",
		"description": "O escudo recarrega 30% mais rápido.",
		"color": Color(0.55, 0.9, 1.0),
		"effects": {&"shield_recharge_mult": 0.30},
	},
	&"extra_life": {
		"name": "Vida Extra",
		"description": "Recupera 1 vida perdida (máximo de 3).",
		"color": Color(1.0, 0.45, 0.7),
		"effects": {},
		"restores_life": true,
	},
}


static func get_info(id: StringName) -> Dictionary:
	if not POWERUPS.has(id):
		return {}
	var info: Dictionary = POWERUPS[id].duplicate()
	info["id"] = id
	info["icon"] = ICON_PATH % id
	return info


## Vida Extra só entra no sorteio se o jogador já perdeu ao menos uma vida.
static func is_available(id: StringName, player: Node) -> bool:
	if not POWERUPS.has(id):
		return false
	if POWERUPS[id].get("restores_life", false):
		if player == null:
			return false
		var lives = player.get("lives")
		var max_lives = player.get("max_lives")
		return lives != null and max_lives != null and int(lives) < int(max_lives)
	return true


## Sorteia opções distintas entre os powerups disponíveis.
static func roll_options(player: Node, rng: RandomNumberGenerator = null, count := OPTIONS_PER_CHOICE) -> Array[StringName]:
	var pool: Array[StringName] = []
	for id in ORDER:
		if is_available(id, player):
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


static func apply(player: Node, id: StringName) -> bool:
	if player == null or not POWERUPS.has(id):
		return false
	var info: Dictionary = POWERUPS[id]
	var effects: Dictionary = info["effects"]
	for stat in effects:
		if player.has_method("modify_stat"):
			player.call("modify_stat", stat, effects[stat])
		else:
			push_warning("PowerupCatalog: o jogador não tem modify_stat(); efeito '%s' ignorado." % stat)
	if info.get("restores_life", false) and player.has_method("restore_life"):
		player.call("restore_life")
	RunLoadout.record_powerup(id)
	return true
