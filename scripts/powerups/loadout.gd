class_name RunLoadout
extends RefCounted
## Registro da configuração de Elias durante uma run, para o debrief.
##
## O estado é estático para sobreviver às trocas de cena entre estágios.
## A base deve chamar `RunLoadout.reset()` ao iniciar ou reiniciar uma expedição.

static var powerups: Array[StringName] = []
static var weapon_events: PackedStringArray = PackedStringArray()


static func reset() -> void:
	powerups.clear()
	weapon_events = PackedStringArray()


static func record_powerup(id: StringName) -> void:
	powerups.append(id)


static func record_weapon_event(text: String) -> void:
	weapon_events.append(text)


static func count_powerup(id: StringName) -> int:
	return powerups.count(id)


## Linhas prontas para a tela de resultado.
static func describe(player: Node) -> PackedStringArray:
	var lines := PackedStringArray()
	var weapon: Node = null
	if player != null and player.has_method("get_weapon"):
		weapon = player.call("get_weapon")
	if weapon is WeaponBase:
		lines.append("Arma: %s (Nv. %d)" % [weapon.display_name, weapon.level])
	var parts := PackedStringArray()
	for id in PowerupCatalog.ORDER:
		var amount := count_powerup(id)
		if amount > 0:
			var name: String = PowerupCatalog.POWERUPS[id]["name"]
			parts.append(name if amount == 1 else "%s ×%d" % [name, amount])
	lines.append("Melhorias: " + (", ".join(parts) if not parts.is_empty() else "nenhuma"))
	for event in weapon_events:
		lines.append(event)
	return lines
