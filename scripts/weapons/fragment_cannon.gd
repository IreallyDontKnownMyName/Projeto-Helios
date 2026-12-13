extends WeaponBase
## Canhão de Fragmentos: leque de estilhaços, forte de perto e fraco de longe.

const SPREAD := 0.66
const BASE_PELLETS := 7

var pellets := BASE_PELLETS


func _init() -> void:
	shot_sfx = "fragment_cannon"
	weapon_id = &"fragment_cannon"
	display_name = "Canhão de Fragmentos"
	role = "Estilo agressivo"
	description = "Dispara um leque de fragmentos: devastador de perto, fraco de longe."
	upgrade_text = "+25% de dano e mais dois fragmentos por disparo."
	color = Color(1.0, 0.6, 0.2)
	base_damage = 12.0
	fire_rate = 1.6


func _on_level_changed() -> void:
	pellets = BASE_PELLETS + 2 * (level - 1)


func _fire() -> void:
	var base_angle := aim_direction.angle()
	for i in pellets:
		var t := float(i) / (pellets - 1) - 0.5
		var angle := base_angle + t * SPREAD + randf_range(-0.03, 0.03)
		spawn_projectile(Vector2.from_angle(angle), randf_range(760.0, 900.0), {
			"damage": get_damage(),
			"radius": 4.0,
			"max_distance": 330.0,
			"falloff_start": 110.0,
			"style": ProjectileScript.Style.PELLET,
		})
	spawn_fx(FxScript.Kind.BURST, muzzle_position(), 24.0, 0.08)
