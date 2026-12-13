extends "res://scripts/powerups/ui/choice_screen.gd"
## Escolha de legado permanente ao fim de cada estágio.
##
## A melhoria escolhida vale para a run atual e é salva para as próximas.

const PERMANENT_IDS: Array[StringName] = [
	&"damage",
	&"fire_rate",
	&"speed",
	&"shield",
	&"recharge",
]

var _player: Node = null
var _rng := RandomNumberGenerator.new()


func open(player: Node) -> void:
	_player = player
	_rng.randomize()
	var pool := PERMANENT_IDS.duplicate()
	for index in range(pool.size() - 1, 0, -1):
		var swap_index := _rng.randi_range(0, index)
		var swap: StringName = pool[index]
		pool[index] = pool[swap_index]
		pool[swap_index] = swap
	var entries: Array[Dictionary] = []
	for id in pool.slice(0, 3):
		var info := PowerupCatalog.get_info(id)
		var count := SaveData.get_permanent_count(id)
		entries.append({
			"id": id,
			"title": info["name"],
			"subtitle": "Legado permanente: %d" % count,
			"body": info["description"],
			"icon": info["icon"],
			"color": info["color"],
		})
	_show_choices("Legado Solar", "A escolha também fica salva para as próximas expedições.", entries)


func _on_selected(choice: StringName) -> void:
	PowerupCatalog.apply(_player, choice)
	RunLoadout.record_powerup(choice)
	SaveData.add_permanent(choice)
