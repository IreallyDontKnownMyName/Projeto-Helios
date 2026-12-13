extends WeaponBase
## Anel de Contenção: círculo de laser sempre ligado ao redor da nave.
## Causa dano por contato a inimigos que tocam a área do anel; segurar o botão
## expande o anel. Não destrói projéteis.

const BAND := 14.0
const BASE_RADIUS := 92.0
const EXPAND_FACTOR := 1.55

var ring_radius := BASE_RADIUS
var _radius := BASE_RADIUS
var _spin := 0.0


func _init() -> void:
	trigger_sfx = "containment_ring"
	weapon_id = &"containment_ring"
	display_name = "Anel de Contenção"
	role = "Combate de perto"
	description = "Anel de laser sempre ligado ao redor da nave; segure o botão para expandi-lo. Não bloqueia projéteis."
	upgrade_text = "+25% de dano e anel 20% maior."
	color = Color(0.3, 1.0, 0.9)
	base_damage = 4.5
	fire_rate = 8.0


func _on_level_changed() -> void:
	ring_radius = BASE_RADIUS * (1.0 + 0.2 * (level - 1))


func get_current_radius() -> float:
	return _radius


func _physics_process(delta: float) -> void:
	var target := ring_radius * (EXPAND_FACTOR if firing else 1.0)
	_radius = move_toward(_radius, target, 420.0 * delta)
	_spin += delta * 3.0
	_cooldown -= delta
	if _cooldown <= 0.0:
		_cooldown = get_fire_interval()
		var center := global_position
		for enemy in WeaponCombat.get_enemies(get_tree()):
			var offset := enemy.global_position - center
			if offset.length() <= _radius + BAND * 0.5 + WeaponCombat.enemy_radius(enemy):
				WeaponCombat.hit(enemy, get_damage(), center + offset.normalized() * minf(offset.length(), _radius))
		fired.emit()
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, _radius, Color(color, 0.06))
	draw_arc(Vector2.ZERO, _radius, 0.0, TAU, 96, Color(color, 0.18), BAND * 1.6)
	draw_arc(Vector2.ZERO, _radius, 0.0, TAU, 96, color, 3.0)
	for i in 10:
		var start := _spin + TAU * i / 10.0
		draw_arc(Vector2.ZERO, _radius, start, start + 0.22, 6, Color(1, 1, 1, 0.9), 2.0)
