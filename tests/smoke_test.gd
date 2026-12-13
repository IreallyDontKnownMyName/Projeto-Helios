extends Node
## Teste automatizado headless da fundação.
##
## Executar:
##   Godot --headless --path . res://tests/SmokeTest.tscn
## O código de saída é 0 quando tudo passa e 1 quando há falhas.

const PLAYER_SCENE := preload("res://scenes/player/Player.tscn")
const PLAYER_BULLET_SCENE := preload("res://scenes/core/PlayerBullet.tscn")
const ENEMY_BULLET_SCENE := preload("res://scenes/core/EnemyBullet.tscn")
const DRONE_SCENE := preload("res://scenes/enemies/Drone.tscn")
const TURRET_SCENE := preload("res://scenes/enemies/Turret.tscn")
const DASHER_SCENE := preload("res://scenes/enemies/Dasher.tscn")
const SPITTER_SCENE := preload("res://scenes/enemies/Spitter.tscn")
const ELITE_SCENE := preload("res://scenes/enemies/Elite.tscn")
const BOSS_SCENE := preload("res://scenes/stages/PlaceholderBoss.tscn")
const STAGE1_SCENE := preload("res://scenes/stages/Stage1.tscn")
const GAME_SCENE := preload("res://scenes/core/Game.tscn")
const MENU_SCENE := preload("res://scenes/ui/MainMenu.tscn")

var _failures: Array[String] = []
var _checks: int = 0


func _ready() -> void:
	await get_tree().process_frame
	_load_all_resources()
	await _test_menu()
	await _test_player()
	await _test_enemy_types()
	await _test_projectiles()
	await _test_boss()
	await _test_stage()
	await _test_game_over()
	await _test_game_flow()
	_report()


func _load_all_resources() -> void:
	var files := PackedStringArray()
	_collect_files("res://scenes", files)
	_collect_files("res://scripts", files)
	for path in files:
		if not (path.ends_with(".gd") or path.ends_with(".tscn")):
			continue
		var resource := ResourceLoader.load(path)
		_check(resource != null, "carregar recurso %s" % path)


func _collect_files(path: String, out_files: PackedStringArray) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return
	for file in dir.get_files():
		if file.ends_with(".gd") or file.ends_with(".tscn"):
			out_files.append(path.path_join(file))
	for subdir in dir.get_directories():
		_collect_files(path.path_join(subdir), out_files)


func _test_menu() -> void:
	var menu := MENU_SCENE.instantiate()
	add_child(menu)
	await get_tree().process_frame
	_check(menu is Control, "menu principal instancia como Control")
	var menu_buttons := menu.find_children("*", "BaseButton", true, false)
	_check(menu_buttons.size() >= 2, "menu principal possui botões")
	menu.queue_free()
	await get_tree().process_frame


func _test_player() -> void:
	var player := PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.global_position = Vector2(640.0, 600.0)
	await get_tree().process_frame

	_check(player.get_health() == 100, "jogador começa com 100 de vida")
	_check(is_equal_approx(player.get_shield(), 60.0), "jogador começa com 60 de escudo")
	_check(player.is_in_group("player"), "jogador entra no grupo player")

	var base_speed: float = player.get_current_move_speed()
	_check(player.apply_upgrade("move_speed", 1), "aplicar upgrade move_speed")
	_check(player.get_current_move_speed() > base_speed, "upgrade move_speed altera velocidade")
	_check(player.apply_upgrade("extra_projectiles", 2), "aplicar upgrade extra_projectiles")
	_check(player.get_projectile_count() == 3, "upgrade extra_projectiles soma projéteis")
	_check(player.apply_upgrade("shield", 1), "aplicar upgrade shield")
	_check(is_equal_approx(player.get_max_shield(), 85.0), "upgrade shield aumenta escudo máximo")
	_check(not player.apply_upgrade("unknown_upgrade", 1), "upgrade desconhecido é rejeitado")
	_check(player.equip_weapon("test_weapon", {"display_name": "Arma de Teste", "damage": 20.0}),
			"equipar arma por identificador")
	_check(player.get_weapon_display_name() == "Arma de Teste", "nome da arma equipada é exposto")
	_check(is_equal_approx(player.get_current_damage(), 20.0), "dano da arma equipada é aplicado")
	_check(player.equip_weapon("basic"), "voltar para a arma básica")
	_check(is_equal_approx(player.get_current_damage(), 10.0), "arma básica restaura o dano padrão")
	var base_damage: float = player.get_current_damage()
	_check(player.apply_upgrade("damage", 1), "aplicar upgrade damage")
	_check(player.get_current_damage() > base_damage, "upgrade damage aumenta o dano")
	var base_interval: float = player.get_current_shot_interval()
	_check(player.apply_upgrade("fire_rate", 1), "aplicar upgrade fire_rate")
	_check(player.get_current_shot_interval() < base_interval, "upgrade fire_rate reduz o intervalo")
	_check(player.apply_upgrade("range", 1), "aplicar upgrade range")

	var start_position: Vector2 = player.global_position
	Input.action_press("move_right")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("move_right")
	_check(player.global_position.x > start_position.x, "input move_right desloca o jogador")

	Input.action_press("shoot")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("shoot")
	var bullets := get_tree().get_nodes_in_group("player_bullets")
	_check(bullets.size() >= 3, "input shoot dispara o leque de projéteis")
	for bullet in bullets:
		bullet.queue_free()
	await get_tree().process_frame

	var deaths := [0]
	player.died.connect(func() -> void: deaths[0] += 1)

	player.set("_invulnerable", 0.0)
	player.take_damage(70.0)
	_check(player.get_health() == 100, "escudo absorve o dano antes da vida")
	_check(is_equal_approx(player.get_shield(), 15.0), "escudo é reduzido pelo dano")

	player.set("_invulnerable", 0.0)
	player.take_damage(999.0)
	_check(not player.is_alive(), "jogador morre quando a vida chega a zero")
	_check(deaths[0] == 1, "sinal died é emitido uma única vez")

	player.queue_free()
	await get_tree().process_frame


func _test_enemy_types() -> void:
	var scenes: Array[PackedScene] = [DRONE_SCENE, TURRET_SCENE, DASHER_SCENE, SPITTER_SCENE, ELITE_SCENE]
	for scene in scenes:
		var enemy := scene.instantiate() as CharacterBody2D
		add_child(enemy)
		await get_tree().process_frame
		_check(enemy.is_in_group("enemies"), "%s entra no grupo enemies" % enemy.name)
		_check(enemy.collision_layer == 2, "%s usa a camada de física 2" % enemy.name)
		enemy.queue_free()
		await get_tree().process_frame


func _test_projectiles() -> void:
	var player := PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.global_position = Vector2(500.0, 500.0)
	await get_tree().process_frame

	var shield_before: float = player.get_shield()
	var enemy_bullet := ENEMY_BULLET_SCENE.instantiate() as EnemyBullet
	enemy_bullet.setup(5.0, Vector2.LEFT, 240.0, 2.0, Color("ff7a59"), 6.0)
	add_child(enemy_bullet)
	enemy_bullet.global_position = player.global_position + Vector2(24.0, 0.0)
	var enemy_hit := false
	for _frame in 24:
		if player.get_shield() < shield_before:
			enemy_hit = true
			break
		await get_tree().physics_frame
	_check(enemy_hit, "projétil inimigo atinge o jogador e consome escudo")

	var drone := DRONE_SCENE.instantiate() as EnemyBase
	drone.set("move_speed", 0.0)
	add_child(drone)
	drone.global_position = Vector2(300.0, 300.0)
	await get_tree().process_frame
	var drone_deaths := [0]
	drone.died.connect(func(_enemy: Node) -> void: drone_deaths[0] += 1)

	var player_bullet := PLAYER_BULLET_SCENE.instantiate() as PlayerBullet
	player_bullet.setup(9999.0, Vector2.RIGHT, 320.0, 2.0, 0, Color("8ef6ff"), 1.0)
	add_child(player_bullet)
	player_bullet.global_position = drone.global_position + Vector2(-32.0, 0.0)
	for _frame in 24:
		if drone_deaths[0] >= 1:
			break
		await get_tree().physics_frame
	await get_tree().process_frame
	_check(drone_deaths[0] == 1, "projétil do jogador destrói inimigo comum")

	player.queue_free()
	await get_tree().process_frame


func _test_boss() -> void:
	var boss := BOSS_SCENE.instantiate() as PlaceholderBoss
	add_child(boss)
	await get_tree().process_frame
	var defeated := [0]
	boss.defeated.connect(func() -> void: defeated[0] += 1)

	boss.take_damage(10000000.0)
	if is_instance_valid(boss) and boss.has_method("take_damage"):
		boss.take_damage(1.0)
	await get_tree().process_frame
	_check(defeated[0] == 1, "chefe placeholder emite defeated uma única vez")
	if is_instance_valid(boss):
		boss.queue_free()
	await get_tree().process_frame


func _test_stage() -> void:
	var stage := STAGE1_SCENE.instantiate() as Stage
	add_child(stage)
	var cleared := [0]
	stage.stage_cleared.connect(func() -> void: cleared[0] += 1)
	stage.start_stage(null)
	stage.call("_begin_wave", 0)
	stage.call("_update_spawning", 0.0)
	_check(stage.get_node("Enemies").get_child_count() == 1,
			"estágio instancia inimigo comum na onda")
	stage.debug_spawn_boss_now()
	await get_tree().process_frame
	var boss: Node = stage.get_boss()
	_check(boss != null, "estágio instancia chefe placeholder")
	if boss != null:
		boss.call("take_damage", 10000000.0)
	await get_tree().process_frame
	_check(cleared[0] == 1, "estágio conclui ao derrotar o chefe")

	stage.queue_free()
	await get_tree().process_frame


func _test_game_over() -> void:
	var game := GAME_SCENE.instantiate() as SolarGame
	add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame

	game.player.take_damage(99999.0)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(game.state == "game_over", "morte do jogador leva a game_over")
	_check(game.get_overlay() != null, "tela de derrota aparece")

	get_tree().paused = false
	game.queue_free()
	await get_tree().process_frame


func _test_game_flow() -> void:
	var game := GAME_SCENE.instantiate() as SolarGame
	add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame

	_check(game.state == "playing", "partida inicia em playing")
	_check(game.current_stage_index == 0, "partida inicia no estágio 1")
	_check(game.get_stage() != null, "estágio 1 é carregado")

	game.toggle_pause()
	_check(get_tree().paused, "pausa pausa a árvore")
	var pause_menu := game.get_node("UI/PauseMenu") as Control
	_check(pause_menu != null and pause_menu.visible, "menu de pausa fica visível")
	var pause_continue_button: BaseButton = null
	if pause_menu != null:
		pause_continue_button = pause_menu.find_child("ContinueButton", true, false) as BaseButton
	_check(pause_continue_button != null, "menu de pausa possui botão continuar")
	if pause_continue_button != null:
		pause_continue_button.emit_signal("pressed")
	else:
		game.toggle_pause()
	_check(not get_tree().paused, "despausa retoma a árvore")
	_check(pause_menu == null or not pause_menu.visible, "menu de pausa fecha ao continuar")

	for stage_number in 3:
		var current_stage: Stage = game.get_stage()
		_check(current_stage != null, "estágio %d está carregado" % (stage_number + 1))
		if current_stage == null:
			break
		current_stage.debug_spawn_boss_now()
		await get_tree().process_frame
		var boss: Node = current_stage.get_boss()
		_check(boss != null, "estágio %d tem chefe" % (stage_number + 1))
		if boss != null:
			boss.call("take_damage", 10000000.0)
		await get_tree().process_frame
		await get_tree().process_frame

		if stage_number < 2:
			_check(game.state == "stage_clear", "estágio %d leva a stage_clear" % (stage_number + 1))
			var overlay: Control = game.get_overlay()
			_check(overlay != null, "tela de estágio concluído aparece")
			var buttons: Array[Node] = []
			if overlay != null:
				buttons = overlay.find_children("*", "BaseButton", true, false)
			_check(buttons.size() >= 1, "tela de estágio concluído possui botão continuar")
			if buttons.size() >= 1:
				var continue_button := buttons[0] as BaseButton
				if continue_button != null:
					continue_button.emit_signal("pressed")
				else:
					game.call("_advance_stage")
			else:
				game.call("_advance_stage")
			await get_tree().process_frame
			await get_tree().process_frame
			_check(game.current_stage_index == stage_number + 1,
					"avança para o estágio %d" % (stage_number + 2))
		else:
			_check(game.state == "victory", "derrotar o terceiro chefe leva a victory")
			_check(game.get_overlay() != null, "tela de vitória aparece")

	get_tree().paused = false
	game.queue_free()
	await get_tree().process_frame


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if condition:
		print("OK: ", message)
	else:
		_failures.append(message)
		push_error("FALHA: " + message)


func _report() -> void:
	print("---------------------------------------------")
	print("Smoke test: %d verificações, %d falhas." % [_checks, _failures.size()])
	if _failures.is_empty():
		print("RESULTADO: PASSOU")
		get_tree().quit(0)
	else:
		for failure in _failures:
			print("FALHOU: ", failure)
		print("RESULTADO: FALHOU")
		get_tree().quit(1)
