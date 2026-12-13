extends Node
## Verificação das armas e escolhas da branch claude dentro do jogo real.
##
## Usa Game.tscn, o Player e os seis inimigos comuns da branch deepseek.
## Executar (headless, tempo acelerado):
##   godot --headless --path . --fixed-fps 60 res://scenes/weapons/lab/check_real_game.tscn

const GAME_SCENE := preload("res://scenes/core/Game.tscn")
const POWERUP_SCENE := preload("res://scenes/powerups/powerup_choice.tscn")
const REWARD_SCENE := preload("res://scenes/weapons/weapon_reward.tscn")
const ChoiceScreen := preload("res://scripts/powerups/ui/choice_screen.gd")
const TEST_SAVE_PATH := "user://helios_claude_real_check.cfg"
const ENEMY_SCENES := {
	"drone": preload("res://scenes/enemies/Drone.tscn"),
	"turret": preload("res://scenes/enemies/Turret.tscn"),
	"collector": preload("res://scenes/enemies/CollectorGrunt.tscn"),
	"sentinel": preload("res://scenes/enemies/Sentinel.tscn"),
	"medusa": preload("res://scenes/enemies/Medusa.tscn"),
	"swarm": preload("res://scenes/enemies/Swarm.tscn"),
}
## Distância de teste por arma: cada uma no seu alcance útil.
const TEST_DISTANCE := {&"containment_ring": 60.0, &"fragment_cannon": 150.0}
const DEFAULT_DISTANCE := 220.0
const FIRE_TIME := 1.5
const BIG_HEALTH := 100000.0

var game: Node = null
var player: Player = null
var _checks := 0
var _failures: Array[String] = []


func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))
	SaveData.use_test_path(TEST_SAVE_PATH)
	game = GAME_SCENE.instantiate()
	add_child(game)
	await _frames(3)
	player = game.get("player")
	_stop_current_stage()
	await _frames(2)

	_check(player is Player, "Game.tscn tem o Player real")
	_check(player.get_weapon() is WeaponBase, "jogador começa com uma arma do módulo claude")
	_check(String(player.get_weapon().weapon_id) == String(WeaponCatalog.BASIC), "arma inicial é o Canhão de Serviço")

	await _test_weapons_vs_enemies()
	await _test_powerups_on_real_player()
	await _test_weapon_reward_on_real_player()
	await _test_pause_during_choice()
	await _test_stage_transition_keeps_loadout()
	await _test_moving_obstacles()
	await _test_ultimate_visuals_and_shield()
	_report()


# --- Armas contra os inimigos reais ---------------------------------------------

func _test_weapons_vs_enemies() -> void:
	print("\nDano em %.1f s contra cada inimigo real (dano por segundo):" % FIRE_TIME)
	var ids: Array[StringName] = [WeaponCatalog.BASIC]
	ids.append_array(WeaponCatalog.SPECIAL_IDS)
	for id in ids:
		player.equip_weapon(WeaponCatalog.create(id))
		await _frames(2)
		_check(player.get_weapon() != null and player.get_weapon().weapon_id == id, "%s equipada no Player real" % id)
		var row := PackedStringArray()
		for enemy_type in ENEMY_SCENES:
			var dealt := await _damage_against(enemy_type, float(TEST_DISTANCE.get(id, DEFAULT_DISTANCE)))
			_check(dealt > 0.0, "%s causa dano em %s" % [id, enemy_type])
			row.append("%s %.0f" % [enemy_type, dealt / FIRE_TIME])
		print("  %-18s %s" % [id, " | ".join(row)])
	player.equip_weapon(WeaponCatalog.create(WeaponCatalog.BASIC))
	await _frames(2)


func _damage_against(enemy_type: String, distance: float) -> float:
	var enemy: Node2D = ENEMY_SCENES[enemy_type].instantiate()
	add_child(enemy)
	# Parado e sem atirar: o teste mede só o dano das armas.
	enemy.process_mode = Node.PROCESS_MODE_DISABLED
	enemy.set("max_health", BIG_HEALTH)
	enemy.set("health", BIG_HEALTH)
	enemy.global_position = player.global_position + player.get_aim_direction() * distance
	Input.action_press("fire")
	await _seconds(FIRE_TIME)
	Input.action_release("fire")
	var dealt := BIG_HEALTH - float(enemy.get("health"))
	enemy.queue_free()
	await _clear_player_projectiles()
	return dealt


# --- Powerups no Player real -----------------------------------------------------

func _test_powerups_on_real_player() -> void:
	var weapon: WeaponBase = player.get_weapon()

	var damage_before := weapon.get_damage()
	_check(PowerupCatalog.apply(player, &"damage"), "powerup de dano aplica no Player real")
	_check(weapon.get_damage() > damage_before, "dano da arma sobe com o powerup")

	var interval_before := weapon.get_fire_interval()
	PowerupCatalog.apply(player, &"fire_rate")
	_check(weapon.get_fire_interval() < interval_before, "cadência da arma sobe com o powerup")

	var speed_before: float = player.get_current_move_speed()
	var dash_before: float = player.get_stat(&"dash_mult")
	PowerupCatalog.apply(player, &"speed")
	_check(player.get_current_move_speed() > speed_before, "velocidade do Player real sobe")
	_check(player.get_stat(&"dash_mult") > dash_before, "dash do Player real sobe")

	var shield_max_before: int = player.get_shield_max()
	var shield_before: int = player.get_shield()
	PowerupCatalog.apply(player, &"shield")
	_check(player.get_shield_max() == shield_max_before + 1, "escudo máximo do Player real sobe 1")
	_check(player.get_shield() == shield_before + 1, "carga nova de escudo entra cheia")

	var recharge_before: float = player.get_stat(&"shield_recharge_mult")
	PowerupCatalog.apply(player, &"recharge")
	_check(player.get_stat(&"shield_recharge_mult") > recharge_before, "recarga do escudo sobe")

	_check(not PowerupCatalog.is_available(&"extra_life", player), "vida extra não é oferecida com vidas cheias")
	player.lives = player.get_max_lives() - 1
	var lives_signal := [-1]
	var on_lives := func(current: int, _maximum: int) -> void: lives_signal[0] = current
	player.lives_changed.connect(on_lives)
	_check(PowerupCatalog.is_available(&"extra_life", player), "vida extra é oferecida após perder vida")
	PowerupCatalog.apply(player, &"extra_life")
	_check(player.get_lives() == player.get_max_lives(), "vida extra restaura uma vida")
	_check(lives_signal[0] == player.get_max_lives(), "HUD é avisado da vida restaurada (lives_changed)")
	player.lives_changed.disconnect(on_lives)

	var footer := ChoiceScreen.loadout_footer(player)
	_check(footer.contains("Arma:"), "rodapé da tela de escolha mostra a arma do Player real")


# --- Recompensa de arma no Player real ------------------------------------------

func _test_weapon_reward_on_real_player() -> void:
	var old: WeaponBase = player.get_weapon()
	old.set_level(3)
	var damage_mult: float = player.get_stat(&"damage_mult")

	var screen = REWARD_SCENE.instantiate()
	add_child(screen)
	screen.open(player)
	_check(get_tree().paused, "recompensa pausa o jogo real")
	await _seconds(0.6)
	var ids: Array = screen.get("_ids")
	_check(ids.size() == 3, "recompensa mostra 3 opções")
	var swap_index := -1
	for i in ids.size():
		if ids[i] != screen.UPGRADE:
			swap_index = i
			break
	var new_id: StringName = ids[swap_index]
	screen._select(swap_index)
	await _frames(2)
	var weapon: WeaponBase = player.get_weapon()
	_check(not get_tree().paused, "jogo real volta a rodar após a recompensa")
	_check(weapon.weapon_id == new_id, "arma trocada fica equipada no Player real")
	_check(weapon.level == 3, "troca de arma mantém o nível 3")
	_check(not is_instance_valid(old) or old.is_queued_for_deletion(), "arma antiga é removida")
	_check(is_equal_approx(player.get_stat(&"damage_mult"), damage_mult), "powerups continuam após trocar de arma")
	_check(weapon.get_parent() == player.get_node("WeaponMount"), "arma nova fica no WeaponMount")

	screen = REWARD_SCENE.instantiate()
	add_child(screen)
	screen.open(player)
	await _seconds(0.6)
	_check(screen.get("_ids")[0] == screen.UPGRADE, "primeira opção é melhorar a arma atual")
	screen._select(0)
	await _frames(2)
	_check(player.get_weapon().level == 4, "melhorar a arma sobe para o nível 4")


# --- Pausa com tela de escolha aberta -------------------------------------------

func _test_pause_during_choice() -> void:
	var screen = POWERUP_SCENE.instantiate()
	add_child(screen)
	screen.open(player)
	_check(get_tree().paused, "escolha de powerup pausa o jogo real")
	game.toggle_pause()
	_check(not bool(game.get("_paused")), "Esc não abre a pausa por cima da escolha")
	await _seconds(0.6)
	screen._select(0)
	await _frames(2)
	_check(not get_tree().paused, "fechar a escolha retoma o jogo")
	game.toggle_pause()
	_check(get_tree().paused and bool(game.get("_paused")), "pausa normal funciona depois da escolha")
	game.toggle_pause()
	_check(not get_tree().paused, "sair da pausa retoma o jogo")


# --- Passagem de estágio mantém arma e melhorias --------------------------------

func _test_stage_transition_keeps_loadout() -> void:
	var weapon: WeaponBase = player.get_weapon()
	var level := weapon.level
	var damage_mult: float = player.get_stat(&"damage_mult")
	var shield_max: int = player.get_shield_max()
	game.call("_load_stage", 1)
	await _frames(3)
	var stage: Node = game.call("get_stage")
	_check(stage != null and int(stage.get("stage_index")) == 2, "jogo real carrega o estágio 2")
	_check(player.get_weapon() == weapon, "mesma arma continua no estágio 2")
	_check(player.get_weapon().level == level, "nível da arma continua no estágio 2")
	_check(is_equal_approx(player.get_stat(&"damage_mult"), damage_mult), "powerup de dano continua no estágio 2")
	_check(player.get_shield_max() == shield_max, "escudo extra continua no estágio 2")
	_stop_current_stage()


# --- Obstáculos móveis do estágio ------------------------------------------------

func _test_moving_obstacles() -> void:
	var expected := {1: 3, 2: 3, 3: 2}
	for index in 3:
		game.call("_load_stage", index)
		await _frames(2)
		_stop_current_stage()
		var stage: Node = game.call("get_stage")
		var obstacles: Node2D = stage.get_node_or_null("Obstacles")
		_check(obstacles != null, "estágio %d tem obstáculos" % (index + 1))
		if obstacles == null:
			continue
		# O estágio parado desliga o processamento; os obstáculos seguem ligados no teste.
		obstacles.process_mode = Node.PROCESS_MODE_ALWAYS
		var start: PackedVector2Array = obstacles.call("get_obstacle_positions")
		_check(start.size() == expected[index + 1], "estágio %d tem %d obstáculos" % [index + 1, expected[index + 1]])
		var inside := true
		for i in 600:
			await get_tree().physics_frame
			for point in obstacles.get_obstacle_positions():
				if not Rect2(36.0, 86.0, 1208.0, 546.0).grow(1.0).has_point(point):
					inside = false
		var now: PackedVector2Array = obstacles.call("get_obstacle_positions")
		var moved := now[0].distance_to(start[0]) > 1.0
		_check(moved, "obstáculos do estágio %d se movem" % (index + 1))
		_check(inside, "obstáculos do estágio %d ficam dentro da arena por 10 s" % (index + 1))

	var stage: Node = game.call("get_stage")
	var obstacles: Node2D = stage.get_node("Obstacles")
	var center: Vector2 = obstacles.get_obstacle_positions()[0]
	var radius: float = obstacles.get_obstacle_radius()

	# Jogador que encosta leva dano e é empurrado; o obstáculo segue igual.
	player.set("_invulnerable", 0.0)
	var health_before: int = player.get_shield() + player.get_lives()
	var velocity_before: Vector2 = obstacles.get("_items")[0]["vel"]
	player.global_position = center + Vector2(3.0, 0.0)
	await _frames(2)
	center = obstacles.get_obstacle_positions()[0]
	_check(player.global_position.distance_to(center) >= radius + 10.0, "obstáculo empurra o jogador para fora")
	_check(player.get_shield() + player.get_lives() == health_before - 1, "obstáculo causa 1 de dano ao encostar")
	_check(obstacles.get("_items")[0]["vel"] == velocity_before, "contato com o jogador não muda a trajetória do obstáculo")
	# Encostado de novo logo em seguida: a invulnerabilidade evita dano repetido.
	player.global_position = center + Vector2(3.0, 0.0)
	await _frames(2)
	_check(player.get_shield() + player.get_lives() == health_before - 1, "sem dano repetido durante a invulnerabilidade")

	# Inimigo comum também é empurrado.
	var enemy: Node2D = ENEMY_SCENES["drone"].instantiate()
	stage.get_node("Enemies").add_child(enemy)
	enemy.process_mode = Node.PROCESS_MODE_DISABLED
	center = obstacles.get_obstacle_positions()[1]
	enemy.global_position = center
	await _frames(2)
	center = obstacles.get_obstacle_positions()[1]
	_check(enemy.global_position.distance_to(center) >= radius, "obstáculo empurra inimigos comuns")
	enemy.queue_free()

	# Tiro inimigo que encosta some.
	var bullet: Node2D = load("res://scenes/core/EnemyBullet.tscn").instantiate()
	add_child(bullet)
	bullet.process_mode = Node.PROCESS_MODE_DISABLED
	bullet.global_position = obstacles.get_obstacle_positions()[0]
	await _frames(2)
	_check(not is_instance_valid(bullet) or bullet.is_queued_for_deletion(), "obstáculo bloqueia tiro inimigo")

	# Projétil do jogador que encosta para.
	var weapon: WeaponBase = player.get_weapon()
	center = obstacles.get_obstacle_positions()[0]
	var shot := weapon.spawn_projectile_at(center + Vector2(0.0, 80.0), Vector2.UP, 600.0, {"damage": 10.0, "radius": 4.0, "max_distance": 800.0})
	var shot_ref: WeakRef = weakref(shot)
	await _seconds(0.5)
	_check(shot_ref.get_ref() == null, "obstáculo bloqueia projétil do jogador")


# --- Ultimates: efeitos e Escudo Solar temporário -------------------------------

func _test_ultimate_visuals_and_shield() -> void:
	_stop_current_stage()
	for enemy in get_tree().get_nodes_in_group("obstacles"):
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
	player.global_position = Vector2(640.0, 600.0)

	game.call("_show_solar_pulse", player.global_position)
	game.call("_show_solar_beam", player.global_position, Vector2.UP)
	await _frames(2)
	_check(game.get_node_or_null("SolarPulse") != null, "Pulso Solar mostra o efeito na tela")
	_check(game.get_node_or_null("SolarBeam") != null, "Raio Solar mostra o feixe na tela")
	await _seconds(0.8)
	_check(game.get_node_or_null("SolarPulse") == null, "efeito do Pulso some sozinho")
	_check(game.get_node_or_null("SolarBeam") == null, "efeito do Raio some sozinho")

	var maximum: int = player.get_shield_max()
	player.shield = maximum
	player.set("_invulnerable", 0.0)
	player.grant_ultimate_shield(40.0)
	_check(player.get_shield() == maximum + 2, "Escudo Solar dá 2 cargas extras")
	await _seconds(4.0)
	_check(player.get_shield() == maximum + 2, "cargas extras ainda valem aos 4 s")
	await _seconds(4.3)
	_check(player.get_shield() == maximum, "cargas extras somem depois de 8 s")

	player.grant_ultimate_shield(40.0)
	player.set("_invulnerable", 0.0)
	player.take_damage(1)
	_check(player.get_shield() == maximum + 1, "dano gasta primeiro uma carga extra")
	await _seconds(8.3)
	_check(player.get_shield() == maximum, "ao expirar some só a carga extra que sobrou")

	player.grant_ultimate_shield(40.0)
	player.grant_ultimate_shield(40.0)
	_check(player.get_shield() == maximum + 2, "Escudo Solar não acumula entre ativações")
	await _seconds(8.3)
	_check(player.get_shield() == maximum, "segunda ativação também expira")


# --- Apoio --------------------------------------------------------------------------

func _stop_current_stage() -> void:
	var stage: Node = game.call("get_stage")
	if stage != null:
		stage.call("stop_stage")
		for enemy in get_tree().get_nodes_in_group("enemies"):
			enemy.queue_free()


func _clear_player_projectiles() -> void:
	for node in get_tree().get_nodes_in_group("player_projectiles"):
		node.queue_free()
	await _frames(2)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _seconds(duration: float) -> void:
	await _frames(int(ceil(duration * Engine.physics_ticks_per_second)))


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(label)
		print("FALHA: ", label)


func _report() -> void:
	print("\n%d verificações no jogo real, %d falhas." % [_checks, _failures.size()])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))
	get_tree().quit(1 if not _failures.is_empty() else 0)
