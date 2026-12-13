extends Node2D
## Laboratório da branch claude: testa powerups, armas e recompensas sem a base.
##
## WASD move, mouse mira, clique esquerdo atira.
## 1-7 equipa uma arma, U melhora a arma, P abre a escolha de powerup,
## B abre a recompensa de boss, K perde uma vida, R reinicia a run.

const PlayerScript := preload("res://scripts/weapons/lab/lab_player.gd")
const DummyScript := preload("res://scripts/weapons/lab/lab_dummy.gd")
const PowerupChoiceScene := preload("res://scenes/powerups/powerup_choice.tscn")
const WeaponRewardScene := preload("res://scenes/weapons/weapon_reward.tscn")
const WEAPON_KEYS: Array[StringName] = [
	&"basic", &"laser_lance", &"ion_bomb", &"drone_swarm",
	&"voltaic_arc", &"fragment_cannon", &"containment_ring",
]

var player: Node2D
var dummies: Array[Node2D] = []
var _info: Label
var _stats: Label
var _damage_window: Array[Vector2] = []  # (tempo, dano)
var _clock := 0.0


func _ready() -> void:
	RunLoadout.reset()
	player = PlayerScript.new()
	player.position = Vector2(220, 360)
	add_child(player)
	_spawn_dummies()
	_build_hud()


func _spawn_dummies() -> void:
	# Fila alinhada (Lança-Laser), grupo próximo (Bomba de Íons),
	# alvos espalhados e móveis (Arco Voltaico, Enxame de Drones).
	for i in 4:
		_add_dummy(Vector2(640 + i * 90, 360), Vector2.ZERO)
	for offset in [Vector2(0, 0), Vector2(40, 28), Vector2(-36, 30), Vector2(20, -38), Vector2(-30, -30)]:
		_add_dummy(Vector2(900, 590) + offset, Vector2.ZERO, 16.0)
	_add_dummy(Vector2(1050, 150), Vector2(0, 60), 22.0, 1.3)
	_add_dummy(Vector2(1160, 420), Vector2(0, 90), 22.0, 0.9)
	_add_dummy(Vector2(820, 130), Vector2(120, 0), 22.0, 0.7)
	_add_dummy(Vector2(420, 220), Vector2(70, 50), 26.0, 1.1)


func _add_dummy(pos: Vector2, motion: Vector2, radius := 22.0, speed := 1.0) -> void:
	var dummy := DummyScript.new()
	dummy.position = pos
	dummy.motion = motion
	dummy.motion_speed = speed
	dummy.hit_radius = radius
	dummy.damaged.connect(_on_damage)
	add_child(dummy)
	dummies.append(dummy)


func _on_damage(amount: float) -> void:
	_damage_window.append(Vector2(_clock, amount))


func _process(delta: float) -> void:
	_clock += delta
	while not _damage_window.is_empty() and _damage_window[0].x < _clock - 3.0:
		_damage_window.pop_front()
	var total := 0.0
	for entry in _damage_window:
		total += entry.y
	var lines := PackedStringArray()
	lines.append("Dano por segundo (últimos 3 s): %.0f" % (total / 3.0))
	lines.append("Vidas: %d/%d   Escudo: %d/%d" % [player.lives, player.max_lives, player.shield, int(player.get_stat(&"shield_max"))])
	for key in player.stats:
		lines.append("%s: %.2f" % [key, player.stats[key]])
	lines.append("")
	lines.append_array(RunLoadout.describe(player))
	_stats.text = "\n".join(lines)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var key: int = event.physical_keycode
	if key >= KEY_1 and key <= KEY_7:
		var weapon := WeaponCatalog.create(WEAPON_KEYS[key - KEY_1])
		var current = player.get_weapon()
		if current is WeaponBase:
			weapon.set_level(current.level)
		player.equip_weapon(weapon)
	match key:
		KEY_U:
			var weapon = player.get_weapon()
			if weapon is WeaponBase:
				weapon.upgrade()
		KEY_P:
			var screen := PowerupChoiceScene.instantiate()
			add_child(screen)
			screen.open(player)
		KEY_B:
			var screen := WeaponRewardScene.instantiate()
			add_child(screen)
			screen.open(player)
		KEY_K:
			player.lives = maxi(player.lives - 1, 1)
		KEY_R:
			RunLoadout.reset()
			player.reset_run()


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_info = Label.new()
	_info.position = Vector2(16, 10)
	_info.add_theme_font_size_override("font_size", 15)
	_info.text = "LAB CLAUDE — WASD move · mouse mira · clique atira\n1 Básica · 2 Laser · 3 Íons · 4 Drones · 5 Arco · 6 Fragmentos · 7 Anel\nU melhorar arma · P powerup · B recompensa de boss · K perder vida · R reiniciar run"
	layer.add_child(_info)
	_stats = Label.new()
	_stats.position = Vector2(16, 450)
	_stats.add_theme_font_size_override("font_size", 13)
	_stats.add_theme_color_override("font_color", Color(0.8, 0.85, 0.95))
	layer.add_child(_stats)
