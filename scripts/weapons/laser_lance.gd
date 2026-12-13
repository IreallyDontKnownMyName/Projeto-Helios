extends WeaponBase
## Lança-Laser: feixe estreito e penetrante enquanto o botão estiver pressionado.

const RANGE := 760.0
const BASE_WIDTH := 6.0

var beam_width := BASE_WIDTH
var _time := 0.0


func _init() -> void:
	trigger_sfx = "laser_lance"
	weapon_id = &"laser_lance"
	display_name = "Lança-Laser"
	role = "Inimigos alinhados"
	description = "Feixe contínuo, estreito e penetrante: atinge tudo na linha da mira."
	upgrade_text = "+25% de dano e feixe mais largo."
	color = Color(1.0, 0.3, 0.5)
	base_damage = 5.0
	fire_rate = 10.0


func _on_level_changed() -> void:
	beam_width = BASE_WIDTH + 5.0 * (level - 1)


func _fire() -> void:
	var start := muzzle_position()
	var end := start + aim_direction * RANGE
	for enemy in WeaponCombat.enemies_on_segment(get_tree(), start, end, beam_width * 0.5):
		var contact := enemy.global_position - aim_direction * (WeaponCombat.enemy_radius(enemy) + 2.0)
		WeaponCombat.hit(enemy, get_damage(), contact)


func _tick(delta: float) -> void:
	_time += delta


func _draw() -> void:
	if not firing:
		return
	var start := to_local(muzzle_position())
	var end := to_local(muzzle_position() + aim_direction * RANGE)
	var width := beam_width * (1.0 + 0.15 * sin(_time * 45.0))
	draw_line(start, end, Color(color, 0.22), width * 3.0)
	draw_line(start, end, color, width)
	draw_line(start, end, Color(1, 1, 1, 0.9), maxf(width * 0.35, 1.5))
	draw_circle(start, width * 1.1, Color(1, 1, 1, 0.85))
