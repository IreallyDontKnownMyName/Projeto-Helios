extends WeaponBase
## Arma inicial de toda run. Melhorar faz os disparos atravessarem mais inimigos.


func _init() -> void:
	shot_sfx = "shoot"
	weapon_id = &"basic"
	display_name = "Canhão de Serviço"
	role = "Arma padrão da nave"
	description = "Disparos rápidos e precisos em linha reta."
	upgrade_text = "+25% de dano e os disparos atravessam mais um inimigo."
	color = Color(0.55, 0.9, 1.0)
	base_damage = 10.0
	fire_rate = 6.0


func _fire() -> void:
	spawn_projectile(aim_direction, 920.0, {
		"damage": get_damage(),
		"radius": 4.0,
		"max_distance": 820.0,
		"pierce": level - 1,
		"use_basic_art": true,
	})
