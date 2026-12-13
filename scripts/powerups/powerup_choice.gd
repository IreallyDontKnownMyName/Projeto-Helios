extends "res://scripts/powerups/ui/choice_screen.gd"
## Tela de escolha de powerup: 3 opções distintas; aplica somente a escolhida.
##
## Uso pelo estágio:
##   var screen = preload("res://scenes/powerups/powerup_choice.tscn").instantiate()
##   add_child(screen)
##   screen.closed.connect(_on_powerup_chosen)
##   screen.open(player)

var rng := RandomNumberGenerator.new()
var _player: Node = null


func open(player: Node) -> void:
	_player = player
	rng.randomize()
	var entries: Array[Dictionary] = []
	for id in PowerupCatalog.roll_options(player, rng):
		var info := PowerupCatalog.get_info(id)
		var stacks := RunLoadout.count_powerup(id)
		var subtitle := "Você já tem: %d" % stacks if stacks > 0 else ""
		if id == &"extra_life" and player != null:
			subtitle = "Vidas agora: %d de %d" % [int(player.get("lives")), int(player.get("max_lives"))]
		entries.append({
			"id": id,
			"title": info["name"],
			"subtitle": subtitle,
			"body": info["description"],
			"icon": info["icon"],
			"color": info["color"],
		})
	_show_choices("Escolha uma melhoria", "As melhorias se acumulam até o fim da expedição.", entries, loadout_footer(player))


func _on_selected(choice: StringName) -> void:
	PowerupCatalog.apply(_player, choice)
