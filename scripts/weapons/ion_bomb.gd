extends WeaponBase
## Bomba de Íons: carga lenta que explode em área ao tocar um inimigo ou no fim do alcance.

const BASE_BLAST := 95.0

var blast_radius := BASE_BLAST


func _init() -> void:
	shot_sfx = "ion_launch"
	weapon_id = &"ion_bomb"
	display_name = "Bomba de Íons"
	role = "Grupos e alvos próximos"
	description = "Carga lenta que explode em área ao tocar um inimigo ou no fim do alcance."
	upgrade_text = "+25% de dano e explosão 25% maior."
	color = Color(0.72, 0.45, 1.0)
	base_damage = 34.0
	fire_rate = 1.4


func _on_level_changed() -> void:
	blast_radius = BASE_BLAST * (1.0 + 0.25 * (level - 1))


func _fire() -> void:
	spawn_projectile(aim_direction, 430.0, {
		"damage": get_damage(),
		"radius": 9.0,
		"max_distance": 520.0,
		"style": ProjectileScript.Style.ORB,
		"explode_radius": blast_radius,
	})
