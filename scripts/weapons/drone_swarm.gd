extends WeaponBase
## Enxame de Drones: drones reprogramados orbitam a nave e miram sozinhos.
## Atiram mesmo sem o botão pressionado, para o jogador focar na esquiva.

const ORBIT_RADIUS := 48.0
const TARGET_RANGE := 540.0
const MAX_DRONES := 4

var drone_count := 2
var _angle := 0.0
var _drone_cooldowns: Array[float] = []


func _init() -> void:
	weapon_id = &"drone_swarm"
	display_name = "Enxame de Drones"
	role = "Permite focar na esquiva"
	description = "Drones reprogramados orbitam a nave e atiram sozinhos no inimigo mais próximo."
	upgrade_text = "+25% de dano e mais um drone."
	color = Color(0.45, 1.0, 0.55)
	base_damage = 7.0
	fire_rate = 2.6
	_on_level_changed()


func _on_level_changed() -> void:
	drone_count = mini(2 + (level - 1), MAX_DRONES)
	while _drone_cooldowns.size() < drone_count:
		_drone_cooldowns.append(randf() * 0.3)


func drone_position(index: int) -> Vector2:
	return global_position + Vector2.from_angle(_angle + TAU * index / drone_count) * ORBIT_RADIUS


func _tick(delta: float) -> void:
	_angle += delta * 2.2
	for i in drone_count:
		_drone_cooldowns[i] -= delta
		if _drone_cooldowns[i] > 0.0:
			continue
		var origin := drone_position(i)
		var target := WeaponCombat.nearest_enemy(get_tree(), origin, TARGET_RANGE)
		if target == null:
			_drone_cooldowns[i] = 0.1
			continue
		spawn_projectile_at(origin, target.global_position - origin, 760.0, {
			"damage": get_damage(),
			"radius": 3.5,
			"max_distance": 620.0,
			"style": ProjectileScript.Style.PELLET,
		})
		AudioManager.play_sfx("drone_shot", -21.0, 0.05)
		_drone_cooldowns[i] = get_fire_interval() * randf_range(0.9, 1.1)


func _draw() -> void:
	for i in drone_count:
		var p := to_local(drone_position(i))
		var forward := Vector2.from_angle(_angle * 1.7 + i)
		var side := forward.orthogonal()
		var body := PackedVector2Array([p + forward * 8.0, p + side * 6.0, p - forward * 6.0, p - side * 6.0])
		draw_colored_polygon(body, Color(0.1, 0.25, 0.12))
		draw_polyline(body + PackedVector2Array([body[0]]), color, 2.0)
		draw_circle(p, 2.5, Color(1, 1, 1))
