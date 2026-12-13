extends "res://scripts/powerups/ui/choice_screen.gd"
## Recompensa depois dos bosses 1 e 2: melhorar a arma atual ou trocar por uma
## de duas armas especiais sorteadas (sem a arma equipada, sempre diferentes).
##
## `closed(choice)` devolve &"upgrade" ou o id da arma nova.
##
## Uso pelo estágio:
##   var screen = preload("res://scenes/weapons/weapon_reward.tscn").instantiate()
##   add_child(screen)
##   screen.closed.connect(_on_reward_chosen)
##   screen.open(player)

const UPGRADE := &"upgrade"
const UPGRADE_ICON := "res://assets/placeholders/items/weapon_upgrade.svg"

## A arma nova herda o nível da arma trocada, para a troca nunca ser uma perda.
@export var carry_level_on_swap := true

var rng := RandomNumberGenerator.new()
var _player: Node = null
var _current: WeaponBase = null


func open(player: Node) -> void:
	_player = player
	rng.randomize()
	_current = null
	if player != null and player.has_method("get_weapon"):
		var weapon = player.call("get_weapon")
		if weapon is WeaponBase:
			_current = weapon
	var current_id: StringName = _current.weapon_id if _current != null else &""
	var can_upgrade := _current != null and _current.can_upgrade()
	var entries: Array[Dictionary] = []
	if can_upgrade:
		entries.append({
			"id": UPGRADE,
			"title": "Melhorar arma",
			"subtitle": "%s: Nv. %d → %d" % [_current.display_name, _current.level, _current.level + 1],
			"body": _current.upgrade_text,
			"icon": UPGRADE_ICON,
			"color": _current.color,
		})
	for id in WeaponCatalog.roll_offer(current_id, rng, 3 - entries.size()):
		var info := WeaponCatalog.get_info(id)
		entries.append({
			"id": id,
			"title": info["name"],
			"subtitle": info["role"],
			"body": info["description"],
			"icon": info["icon"],
			"color": info["color"],
		})
	_show_choices("Recompensa", "Melhore sua arma ou troque por uma nova. Suas melhorias continuam valendo.", entries, loadout_footer(player))


func _on_selected(choice: StringName) -> void:
	if choice == UPGRADE:
		_current.upgrade()
		RunLoadout.record_weapon_event("Melhorou %s para o Nv. %d" % [_current.display_name, _current.level])
		return
	var weapon := WeaponCatalog.create(choice)
	if weapon == null:
		return
	if carry_level_on_swap and _current != null:
		weapon.set_level(_current.level)
	if _player != null and _player.has_method("equip_weapon"):
		_player.call("equip_weapon", weapon)
	else:
		push_warning("WeaponReward: o jogador não tem equip_weapon(); arma não equipada.")
		weapon.free()
		return
	RunLoadout.record_weapon_event("Equipou %s" % weapon.display_name)
