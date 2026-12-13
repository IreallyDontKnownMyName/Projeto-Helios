extends Node
## Componente independente: a cena dona informa alvos e reage ao escudo.
signal activated(id: StringName, origin: Vector2, direction: Vector2)
signal shield_requested(amount: float)
signal charge_changed(remaining: float, maximum: float)

@export var cooldown: float = 18.0
@export var pulse_damage: float = 100.0
@export var beam_damage: float = 150.0
@export var shield_amount: float = 40.0
var selected: StringName = &""
var remaining: float = 0.0
var locked: bool = false

func choose(id: StringName) -> bool:
	if locked or id not in [&"pulse", &"beam", &"shield"]:
		return false
	selected = id
	return true

func _process(delta: float) -> void:
	if remaining > 0.0:
		remaining = maxf(0.0, remaining - delta)
		charge_changed.emit(remaining, cooldown)

func activate(origin: Vector2, direction: Vector2, targets: Array[Node]) -> bool:
	if selected == &"" or remaining > 0.0 or cooldown <= 0.0:
		return false
	var aim := direction.normalized()
	if aim == Vector2.ZERO:
		aim = Vector2.UP
	locked = true
	remaining = cooldown
	match selected:
		&"pulse":
			for target in targets:
				if not is_instance_valid(target) or not target is Node2D:
					continue
				if target.global_position.distance_to(origin) <= 300.0:
					if target.has_method("take_damage"):
						target.call("take_damage", pulse_damage)
			# Inclui tiros independentes de inimigos comuns e gerenciadores externos.
			if is_inside_tree():
				for projectile in get_tree().get_nodes_in_group("enemy_projectiles"):
					if projectile is Node2D and projectile.global_position.distance_to(origin) <= 300.0:
						projectile.queue_free()
		&"beam":
			for target in targets:
				if not is_instance_valid(target) or not target is Node2D:
					continue
				var offset: Vector2 = target.global_position - origin
				if offset.dot(aim) >= 0.0 and absf(offset.cross(aim)) <= 65.0:
					if target.has_method("take_damage"):
						target.call("take_damage", beam_damage)
		&"shield":
			shield_requested.emit(shield_amount)
	activated.emit(selected, origin, aim)
	charge_changed.emit(remaining, cooldown)
	return true

