extends Node2D
## Tempo para derrotar cada chefe real com cada arma, em três momentos da run.
## Rode sem tela (cerca de 1 a 3 minutos):
##   godot --headless --path . res://scenes/weapons/lab/check_bosses.tscn
## O jogador fica parado, invulnerável, mirando no chefe e atirando sem parar;
## é um teste de dano, não de esquiva. Sai com código 1 se alguma luta não
## terminar no tempo limite ou se `defeated` não for emitido exatamente uma vez.

const PlayerScript := preload("res://scripts/weapons/lab/lab_player.gd")
const BOSSES := {
	"Coletor-Mãe": "res://scenes/bosses/collector.tscn",
	"Rainha das Marés": "res://scenes/bosses/tide_queen.tscn",
	"Guardião do Periastro": "res://scenes/bosses/periastro.tscn",
}
## Momento da run em que cada chefe é enfrentado (nível da arma, powerups).
## Boss 1: 2 powerups. Boss 2: 4 powerups e 1 melhoria. Boss 3: 4 powerups e 2 melhorias.
const LOADOUTS := {
	"Coletor-Mãe": {"level": 1, "powerups": [&"damage", &"fire_rate"]},
	"Rainha das Marés": {"level": 2, "powerups": [&"damage", &"fire_rate", &"damage", &"speed"]},
	"Guardião do Periastro": {"level": 3, "powerups": [&"damage", &"fire_rate", &"damage", &"speed"]},
}
## Estágio de cada chefe, para usar a vida, a velocidade e o movimento do jogo.
const STAGE_OF := {"Coletor-Mãe": 1, "Rainha das Marés": 2, "Guardião do Periastro": 3}
const TIME_LIMIT := 300.0
## Distância do jogador ao chefe. Armas de curto alcance lutam de perto, como
## o jogador faria; as outras ficam a uma distância segura.
const DEFAULT_DISTANCE := 360.0
const CLOSE_RANGE := {&"containment_ring": 150.0, &"fragment_cannon": 180.0}
const ARENA := Rect2(0, 0, 1280, 720)

var _failures := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().process_frame
	var weapons: Array[StringName] = [WeaponCatalog.BASIC]
	weapons.append_array(WeaponCatalog.SPECIAL_IDS)
	# Filtro opcional: godot ... check_bosses.tscn -- weapons=laser_lance,ion_bomb
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("weapons="):
			weapons.clear()
			for id in arg.trim_prefix("weapons=").split(","):
				weapons.append(StringName(id))
	print("Segundos para derrotar cada chefe com os valores dos estágios (jogador acompanha o chefe na horizontal, mira perfeita, atirando sem parar)")
	var header := "%-21s" % "Arma"
	for boss_name in BOSSES:
		header += " %22s" % boss_name
	print(header)
	for id in weapons:
		var line := "%-21s" % WeaponCatalog.get_info(id)["name"]
		for boss_name in BOSSES:
			var seconds := await _fight(BOSSES[boss_name], id, LOADOUTS[boss_name], STAGE_OF[boss_name])
			line += " %22s" % ("%.1f" % seconds if seconds >= 0.0 else "não venceu")
		print(line)
	print("\nCarga usada: Coletor-Mãe Nv.1 + Dano + Cadência; Rainha Nv.2 + Dano×2, Cadência, Velocidade; Guardião Nv.3 + os mesmos 4 powerups.")
	print("%d falhas" % _failures)
	get_tree().quit(1 if _failures > 0 else 0)


func _fight(scene_path: String, weapon_id: StringName, loadout: Dictionary, stage_index: int) -> float:
	RunLoadout.reset()
	var player := PlayerScript.new()
	player.manual_control = false
	player.invulnerable = true
	player.position = Vector2(640, 240 + CLOSE_RANGE.get(weapon_id, DEFAULT_DISTANCE))
	add_child(player)
	for powerup in loadout["powerups"]:
		PowerupCatalog.apply(player, powerup)
	var weapon := WeaponCatalog.create(weapon_id)
	weapon.set_level(loadout["level"])
	player.equip_weapon(weapon)

	var boss: Node2D = load(scene_path).instantiate()
	boss.set("arena_rect", ARENA)
	# Mesmos valores que Stage aplica ao chefe no jogo.
	var data: Dictionary = Stage.STAGE_DATA[stage_index]
	boss.set("max_health", float(data.get("boss_health", 600.0)))
	boss.set("projectile_speed", float(data.get("boss_projectile_speed", 180.0)))
	boss.set("attack_recovery_scale", float(data.get("boss_attack_recovery_scale", 1.0)))
	boss.set("sway_speed", float(data.get("boss_sway_speed", 0.0)))
	add_child(boss)
	boss.global_position = Vector2(640, 240)
	var defeated_count := [0]
	boss.defeated.connect(func() -> void: defeated_count[0] += 1)

	var elapsed := 0.0
	var step := 1.0 / Engine.physics_ticks_per_second
	while defeated_count[0] == 0 and elapsed < TIME_LIMIT:
		# Acompanha o chefe na horizontal, como um jogador faria.
		player.position.x = move_toward(player.position.x, boss.global_position.x, 330.0 * step)
		weapon.set_aim(boss.global_position - player.global_position)
		weapon.set_firing(true)
		await get_tree().physics_frame
		elapsed += step
	weapon.set_firing(false)
	for _i in 30:
		await get_tree().physics_frame
	var won: bool = defeated_count[0] == 1
	if defeated_count[0] > 1:
		_failures += 1
		printerr("FALHOU: %s emitiu defeated %d vezes" % [scene_path, defeated_count[0]])
	if not won:
		_failures += 1
		printerr("FALHOU: %s com %s não terminou em %d s" % [scene_path, weapon_id, TIME_LIMIT])
	for node in get_children():
		node.queue_free()
	for node in get_tree().get_nodes_in_group(&"enemy_projectiles"):
		node.queue_free()
	await get_tree().physics_frame
	return elapsed if won else -1.0
