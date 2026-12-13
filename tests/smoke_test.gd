extends Node
## Teste automatizado headless da integração.
##
## Executar:
##   Godot --headless --path . --scene res://tests/SmokeTest.tscn

const MENU_SCENE := preload("res://scenes/ui/MainMenu.tscn")
const ULTIMATE_SELECT_SCENE := preload("res://scenes/ui/UltimateSelect.tscn")
const PLAYER_SCENE := preload("res://scenes/player/Player.tscn")
const ENEMY_BULLET_SCENE := preload("res://scenes/core/EnemyBullet.tscn")
const GAME_SCENE := preload("res://scenes/core/Game.tscn")
const POWERUP_SCENE := preload("res://scenes/powerups/powerup_choice.tscn")
const REWARD_SCENE := preload("res://scenes/weapons/weapon_reward.tscn")
const STAGE1_SCENE := preload("res://scenes/stages/Stage1.tscn")
const ULTIMATE_SCRIPT := preload("res://scripts/bosses/ultimate.gd")
const TEST_SAVE_PATH := "user://helios_smoke_save.cfg"
const ENEMY_SCENES := {
	"drone": preload("res://scenes/enemies/Drone.tscn"),
	"turret": preload("res://scenes/enemies/Turret.tscn"),
	"collector": preload("res://scenes/enemies/CollectorGrunt.tscn"),
	"sentinel": preload("res://scenes/enemies/Sentinel.tscn"),
	"medusa": preload("res://scenes/enemies/Medusa.tscn"),
	"swarm": preload("res://scenes/enemies/Swarm.tscn"),
}

var _failures: Array[String] = []
var _checks: int = 0


class DummyEnemy:
	extends Node2D
	var damage_received: float = 0.0

	func take_damage(amount: float, _source_position: Vector2 = Vector2.INF) -> void:
		damage_received += amount


func _ready() -> void:
	_remove_test_save()
	SaveData.use_test_path(TEST_SAVE_PATH)
	await get_tree().process_frame
	_load_all_resources()
	await _test_ui()
	await _test_save_and_audio()
	await _test_player()
	await _test_enemy_scenes()
	await _test_enemy_bullet()
	await _test_powerups_and_reward()
	await _test_stage_wave_flow()
	await _test_ultimate_component()
	await _test_solar_beam_visual()
	await _test_game_over()
	await _test_game_flow()
	_report()


func _load_all_resources() -> void:
	var files := PackedStringArray()
	_collect_files("res://scenes", files)
	_collect_files("res://scripts", files)
	for path in files:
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


func _test_ui() -> void:
	var menu := MENU_SCENE.instantiate()
	add_child(menu)
	await get_tree().process_frame
	_check(menu is Control, "menu principal instancia como Control")
	_check(menu.find_children("*", "BaseButton", true, false).size() >= 2, "menu principal possui botões")
	menu.call("_on_settings_pressed")
	_check(menu.find_children("*", "HSlider", true, false).size() >= 3, "configurações possuem volumes de áudio")
	menu.call("_on_close_settings_pressed")
	menu.queue_free()
	await get_tree().process_frame

	var select := ULTIMATE_SELECT_SCENE.instantiate()
	add_child(select)
	await get_tree().process_frame
	_check(select is Control, "tela de ultimate instancia como Control")
	_check(select.find_children("*", "BaseButton", true, false).size() >= 4,
			"tela de ultimate possui três opções e voltar")
	select.queue_free()
	await get_tree().process_frame


func _test_save_and_audio() -> void:
	_remove_test_save()
	SaveData.use_test_path(TEST_SAVE_PATH)
	_check(SaveData.get_permanent_count(&"damage") == 0, "save começa sem legado")
	_check(SaveData.add_permanent(&"damage"), "legado permanente aceita dano")
	_check(SaveData.get_permanent_count(&"damage") == 1, "legado permanente conta a escolha")
	SaveData.use_test_path(TEST_SAVE_PATH)
	_check(SaveData.get_permanent_count(&"damage") == 1, "legado permanente sobrevive ao recarregar")

	var file := FileAccess.open(TEST_SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string("arquivo inválido")
		file.close()
	SaveData.load_data()
	_check(SaveData.get_permanent_count(&"damage") == 0, "save inválido não derruba o jogo")

	SaveData.reset_progress()
	SaveData.add_permanent(&"damage")
	var player := PLAYER_SCENE.instantiate() as Player
	add_child(player)
	await get_tree().process_frame
	SaveData.apply_to_player(player)
	_check(is_equal_approx(player.get_stat(&"damage_mult"), 1.25), "legado é aplicado ao jogador")
	player.queue_free()
	await get_tree().process_frame

	_check(AudioServer.get_bus_index("Music") >= 0, "barramento de música existe")
	_check(AudioServer.get_bus_index("SFX") >= 0, "barramento de efeitos existe")
	_check(AudioManager.has_sfx("shoot"), "áudio placeholder de tiro existe")
	AudioManager.set_bus_volume("music", 0.2)
	_check(is_equal_approx(AudioManager.get_bus_volume("music"), 0.2), "volume de música é ajustável")
	AudioManager.set_bus_volume("music", 0.45)
	AudioManager.play_sfx("shoot", -30.0)
	AudioManager.play_music("menu")
	_check(AudioManager.get_current_music() == "menu", "música do menu inicia")
	SaveData.reset_progress()


func _test_player() -> void:
	var player := PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.global_position = Vector2(640.0, 600.0)
	await get_tree().process_frame

	_check(player.get_lives() == 3, "jogador começa com 3 vidas")
	_check(player.get_shield() == 2, "jogador começa com 2 cargas de escudo")
	_check(player.get_weapon() != null, "jogador monta a arma básica")
	_check(player.get_weapon_display_name() != "", "arma básica tem nome")
	var starting_weapon := player.get_weapon() as WeaponBase
	_check(is_equal_approx(starting_weapon.get_fire_interval(), 1.0 / 4.8),
			"Canhão de Serviço começa com 4,8 disparos por segundo")
	player.modify_stat(&"fire_rate_mult", 0.2)
	_check(is_equal_approx(starting_weapon.get_fire_interval(), 1.0 / (4.8 * 1.2)),
			"powerup de Cadência multiplica a cadência da nave")
	_check(is_equal_approx(player.get_stat(&"damage_mult"), 1.0), "damage_mult começa em 1.0")
	player.modify_stat(&"damage_mult", 0.25)
	_check(is_equal_approx(player.get_stat(&"damage_mult"), 1.25), "modify_stat acumula dano")
	player.modify_stat(&"shield_max", 1.0)
	_check(player.get_shield_max() == 3 and player.get_shield() == 3,
			"upgrade de escudo concede uma carga")
	_check(not player.restore_life(), "vida extra é recusada com vidas cheias")

	var lost_lives := [0]
	var deaths := [0]
	player.life_lost.connect(func(_left: int) -> void: lost_lives[0] += 1)
	player.died.connect(func() -> void: deaths[0] += 1)

	var start_position := player.global_position
	Input.action_press("move_right")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("move_right")
	_check(player.global_position.x > start_position.x, "WASD/move_right desloca o jogador")

	Input.action_press("dash")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("dash")
	_check(player.is_dashing(), "Espaço ativa o dash")

	Input.action_press("fire")
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("fire")
	var projectiles := get_tree().get_nodes_in_group("player_projectiles")
	_check(projectiles.size() > 0, "segurar fire dispara a arma básica")
	for projectile in projectiles:
		projectile.queue_free()
	await get_tree().process_frame

	player.set("_invulnerable", 0.0)
	player.take_damage(1)
	_check(player.get_shield() == 2 and player.get_lives() == 3,
			"escudo absorve um acerto sem perder vida")
	for _index in 3:
		player.set("_invulnerable", 0.0)
		player.take_damage(1)
	_check(player.get_lives() == 2 and lost_lives[0] == 1,
			"sem escudo o jogador perde uma vida")
	_check(player.restore_life(), "Vida Extra recupera uma vida perdida")

	player.grant_ultimate_shield(40.0)
	_check(player.get_shield() > player.get_shield_max(), "ultimate de escudo adiciona cargas")

	for _index in 3:
		player.set("_invulnerable", 0.0)
		player.take_damage(999)
	_check(not player.is_alive() and deaths[0] == 1, "perder as 3 vidas emite died uma vez")

	for projectile in get_tree().get_nodes_in_group("player_projectiles"):
		projectile.queue_free()
	player.queue_free()
	await get_tree().process_frame


func _test_enemy_scenes() -> void:
	for enemy_type in ENEMY_SCENES:
		var enemy := (ENEMY_SCENES[enemy_type] as PackedScene).instantiate() as EnemyBase
		add_child(enemy)
		await get_tree().process_frame
		_check(enemy.is_in_group("enemies"), "%s está no grupo enemies" % enemy_type)
		_check(enemy.collision_layer == 8, "%s usa a camada 4" % enemy_type)
		_check(enemy.get_hit_radius() > 0.0, "%s expõe hit_radius" % enemy_type)
		enemy.queue_free()
		await get_tree().process_frame


func _test_enemy_bullet() -> void:
	var player := PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.global_position = Vector2(500.0, 500.0)
	await get_tree().process_frame

	var shield_before := player.get_shield()
	var bullet := ENEMY_BULLET_SCENE.instantiate() as EnemyBullet
	bullet.setup(1.0, Vector2.LEFT, 240.0, 2.0, Color("ff7a59"), 6.0)
	add_child(bullet)
	bullet.global_position = player.global_position + Vector2(24.0, 0.0)
	var hit := false
	for _frame in 24:
		if player.get_shield() < shield_before:
			hit = true
			break
		await get_tree().physics_frame
	_check(hit, "projétil inimigo acerta a hurtbox do jogador")
	player.queue_free()
	await get_tree().process_frame


func _test_powerups_and_reward() -> void:
	var player := PLAYER_SCENE.instantiate() as Player
	add_child(player)
	await get_tree().process_frame

	RunLoadout.reset()
	player.set("lives", 2)
	_check(PowerupCatalog.is_available(&"extra_life", player),
			"Vida Extra entra no sorteio com vida perdida")
	player.set("lives", 3)

	var options := PowerupCatalog.roll_options(player)
	_check(options.size() == 3, "sorteio de powerup oferece 3 opções")
	_check(options[0] != options[1] and options[1] != options[2] and options[0] != options[2],
			"opções de powerup são diferentes")
	var damage_before := player.get_stat(&"damage_mult")
	_check(PowerupCatalog.apply(player, &"damage"), "aplicar powerup de dano")
	_check(is_equal_approx(player.get_stat(&"damage_mult"), damage_before + 0.25),
			"powerup de dano acumula no atributo")
	_check(RunLoadout.count_powerup(&"damage") == 1, "RunLoadout registra powerup")

	var choice_screen := POWERUP_SCENE.instantiate()
	add_child(choice_screen)
	choice_screen.call("open", player)
	_check(get_tree().paused, "tela de powerup pausa o jogo")
	choice_screen.set("_delay", 0.0)
	choice_screen.call("_select", 0)
	_check(not get_tree().paused, "tela de powerup fecha e despausa")
	await get_tree().process_frame

	var reward_screen := REWARD_SCENE.instantiate()
	add_child(reward_screen)
	reward_screen.call("open", player)
	_check(get_tree().paused, "tela de recompensa pausa o jogo")
	reward_screen.set("_delay", 0.0)
	reward_screen.call("_select", 0)
	_check(not get_tree().paused, "tela de recompensa fecha e despausa")
	await get_tree().process_frame
	var weapon = player.get_weapon()
	_check(weapon != null and int(weapon.get("level")) >= 2, "recompensa melhora a arma atual")

	var laser := WeaponCatalog.create(&"laser_lance")
	player.equip_weapon(laser)
	_check(player.get_weapon() == laser, "equipar arma por nó substitui a atual")
	_check(String(laser.get("weapon_id")) == "laser_lance", "arma equipada expõe weapon_id")
	_check(is_equal_approx(laser.fire_rate_scale, 0.8), "trocar de arma conserva a cadência reduzida da nave")

	player.queue_free()
	await get_tree().process_frame
	RunLoadout.reset()


func _test_stage_wave_flow() -> void:
	var player := PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.global_position = Vector2(640.0, 600.0)
	await get_tree().process_frame

	var stage := STAGE1_SCENE.instantiate() as Stage
	add_child(stage)
	await get_tree().process_frame
	stage.start_stage(player)
	stage.call("_begin_wave", 0)
	for _index in 9:
		stage.call("_update_spawning", 0.28)
	var enemies := stage.get_node("Enemies")
	_check(enemies.get_child_count() == 7, "a primeira onda reúne sete inimigos com pouca espera entre entradas")
	for child in enemies.get_children():
		child.free()
	stage.call("_process", 0.0)
	var modal := _find_modal_screen(stage)
	_check(modal != null, "fim da onda abre a escolha de powerup")
	_check(not player.visible, "jogador fica oculto durante a escolha")
	if modal != null:
		modal.set("_delay", 0.0)
		modal.call("_select", 0)
	_check(not get_tree().paused, "escolha de powerup do estágio despausa")
	_check(player.visible, "jogador volta após a escolha")
	_check(int(stage.get("_powerup_choices_used")) == 1, "estágio registra a escolha feita")

	stage.stop_stage()
	stage.queue_free()
	player.queue_free()
	await get_tree().process_frame


func _test_ultimate_component() -> void:
	var ultimate := ULTIMATE_SCRIPT.new()
	add_child(ultimate)
	_check(ultimate.call("choose", &"pulse"), "componente aceita ultimate pulse")
	var dummy := DummyEnemy.new()
	dummy.add_to_group("enemies")
	add_child(dummy)
	dummy.global_position = Vector2(200.0, 200.0)
	var targets: Array[Node] = []
	targets.append(dummy)
	_check(ultimate.call("activate", Vector2(200.0, 200.0), Vector2.RIGHT, targets),
			"ultimate pulse ativa")
	_check(is_equal_approx(dummy.damage_received, 100.0), "pulse causa dano em área")
	_check(float(ultimate.get("remaining")) > 0.0, "ultimate entra em recarga")
	_check(not ultimate.call("activate", Vector2(200.0, 200.0), Vector2.RIGHT, targets),
			"ultimate não ativa durante a recarga")
	ultimate.queue_free()
	dummy.queue_free()
	await get_tree().process_frame

	var shield_ultimate := ULTIMATE_SCRIPT.new()
	add_child(shield_ultimate)
	shield_ultimate.call("choose", &"shield")
	var requested := [0.0]
	shield_ultimate.connect("shield_requested", func(amount: float) -> void: requested[0] = amount)
	var empty_targets: Array[Node] = []
	shield_ultimate.call("activate", Vector2.ZERO, Vector2.RIGHT, empty_targets)
	_check(is_equal_approx(requested[0], 40.0), "ultimate de escudo pede proteção ao jogador")
	shield_ultimate.queue_free()
	await get_tree().process_frame


func _test_solar_beam_visual() -> void:
	GameState.ultimate_id = &"beam"
	var game := GAME_SCENE.instantiate() as SolarGame
	add_child(game)
	await get_tree().process_frame
	game.player.set("_aim_direction", Vector2.RIGHT)
	var target := DummyEnemy.new()
	target.add_to_group("enemies")
	add_child(target)
	target.global_position = game.player.global_position + Vector2(180.0, 0.0)
	game.call("_activate_ultimate")
	_check(is_equal_approx(target.damage_received, 150.0), "Raio Solar atinge o alvo na mira")
	var beam := game.get_node_or_null("SolarBeam") as Node2D
	_check(beam != null and beam.get("BEAM_TEXTURE") == SolarGame.SOLAR_BEAM_TEXTURE,
			"Raio Solar exibe a textura fornecida")
	await get_tree().create_timer(0.8).timeout
	_check(not is_instance_valid(beam), "efeito do Raio Solar é removido depois da animação")
	target.queue_free()
	game.queue_free()
	GameState.ultimate_id = &"pulse"
	await get_tree().process_frame


func _test_game_over() -> void:
	var game := GAME_SCENE.instantiate() as SolarGame
	add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame

	for _index in 3:
		game.player.set("_invulnerable", 0.0)
		game.player.take_damage(999)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(game.state == "game_over", "perder as vidas leva a game_over")
	_check(game.get_overlay() != null, "tela de derrota aparece")
	var focused := get_viewport().gui_get_focus_owner()
	_check(focused != null and focused.name == &"RetryButton", "derrota dá foco ao botão de tentar novamente")

	get_tree().paused = false
	game.queue_free()
	await get_tree().process_frame


func _test_game_flow() -> void:
	GameState.ultimate_id = &"pulse"
	var game := GAME_SCENE.instantiate() as SolarGame
	add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame

	_check(game.state == "playing", "partida inicia em playing")
	_check(game.current_stage_index == 0, "partida inicia no estágio 1")
	_check(game.get_stage() != null, "estágio 1 é carregado")
	_check(game.player.get_lives() == 3, "partida começa com 3 vidas")

	game.toggle_pause()
	_check(get_tree().paused, "pausa pausa a árvore")
	var pause_menu := game.get_node("UI/PauseMenu") as Control
	_check(pause_menu != null and pause_menu.visible, "menu de pausa fica visível")
	var pause_continue: BaseButton = null
	if pause_menu != null:
		pause_continue = pause_menu.find_child("ContinueButton", true, false) as BaseButton
	_check(pause_continue != null, "menu de pausa possui botão continuar")
	if pause_continue != null:
		pause_continue.emit_signal("pressed")
	else:
		game.toggle_pause()
	_check(not get_tree().paused, "despausa retoma a árvore")

	var ultimate_target := DummyEnemy.new()
	ultimate_target.add_to_group("enemies")
	add_child(ultimate_target)
	ultimate_target.global_position = game.player.global_position + Vector2(40.0, 0.0)
	game.call("_activate_ultimate")
	_check(ultimate_target.damage_received > 0.0, "Q/ultimate do Game atinge inimigos")
	ultimate_target.queue_free()

	var previous_pressure := Vector3.ZERO
	for stage_number in 3:
		var current_stage: Stage = game.get_stage()
		_check(current_stage != null, "estágio %d está carregado" % (stage_number + 1))
		if current_stage == null:
			break
		current_stage.debug_spawn_boss_now()
		await get_tree().process_frame
		var boss := current_stage.get_boss()
		_check(boss != null and boss.is_in_group("enemies"), "estágio %d instancia chefe" % (stage_number + 1))
		if boss != null:
			var pressure := Vector3(float(boss.get("max_health")), float(boss.get("projectile_speed")),
					1.0 / float(boss.get("attack_recovery_scale")))
			if stage_number == 0:
				boss.call("_prepare_attack")
				_check(float(boss.get("warning_time")) >= 1.0 and not bool(boss.call("_can_summon")),
						"primeiro chefe dá mais tempo para reagir e começa sem drones")
				boss.call("take_damage", pressure.x * 0.51)
				_check(bool(boss.call("_can_summon")), "Coletor libera drones ao passar à segunda fase")
			else:
				_check(pressure.x > previous_pressure.x and pressure.y > previous_pressure.y and pressure.z > previous_pressure.z,
						"chefe %d aumenta vida, velocidade dos tiros e cadência" % (stage_number + 1))
			previous_pressure = pressure
			boss.call("take_damage", 1000000000.0)

		if stage_number < 2:
			var reward := _find_modal_screen(current_stage)
			_check(reward != null, "recompensa de arma aparece após o chefe")
			if reward != null:
				reward.set("_delay", 0.0)
				reward.call("_select", 0)
			var legacy := _find_modal_screen(current_stage)
			_check(legacy != null, "legado permanente aparece após a recompensa")
			if legacy != null:
				legacy.set("_delay", 0.0)
				legacy.call("_select", 0)
			await get_tree().process_frame
			await get_tree().process_frame
			_check(game.state == "stage_clear", "estágio %d leva a stage_clear" % (stage_number + 1))
			var overlay: Control = game.get_overlay()
			_check(overlay != null, "tela de estágio concluído aparece")
			var continue_button: BaseButton = null
			if overlay != null:
				continue_button = overlay.find_child("ContinueButton", true, false) as BaseButton
			_check(continue_button != null, "tela de estágio concluído possui continuar")
			if continue_button != null:
				_check(get_viewport().gui_get_focus_owner() == continue_button,
						"conclusão do estágio dá foco ao botão continuar")
				var confirm := InputEventAction.new()
				confirm.action = &"ui_accept"
				confirm.pressed = true
				get_viewport().push_input(confirm)
				confirm = confirm.duplicate() as InputEventAction
				confirm.pressed = false
				get_viewport().push_input(confirm)
			else:
				game.call("_advance_stage")
			await get_tree().process_frame
			await get_tree().process_frame
			_check(game.current_stage_index == stage_number + 1,
					"avança para o estágio %d" % (stage_number + 2))
		else:
			var final_legacy := _find_modal_screen(current_stage)
			_check(final_legacy != null, "legado permanente aparece após o chefe final")
			if final_legacy != null:
				final_legacy.set("_delay", 0.0)
				final_legacy.call("_select", 0)
			await get_tree().process_frame
			await get_tree().process_frame
			_check(game.state == "extraction", "último legado leva à tentativa de extração")
			var extraction := game.get_overlay()
			_check(extraction != null, "ação de extrair a semente em Alfa Centauri aparece")
			if extraction != null:
				var focused := get_viewport().gui_get_focus_owner()
				_check(focused != null and focused.name == &"PrimaryButton",
						"tentativa de extração recebe foco para uso com Enter")
				extraction.call("_on_primary_pressed")
				await get_tree().process_frame
				_check(game.state == "extraction_failed", "tentativa de extração falha")
				extraction.call("_on_primary_pressed")
				_check(game.state == "return_intro", "extração abre a introdução do presente")
				if game.state == "return_intro":
					game.get_overlay().call("_finish")
				await get_tree().process_frame
				await get_tree().process_frame
				_check(game.state == "city", "falha na extração leva à cidade no presente")
				_check(game.get_city() != null, "capítulo do mensageiro é integrado")
				_check(not game.get_node("UI/HUD").visible, "HUD de combate fica oculto na cidade")

	get_tree().paused = false
	game.queue_free()
	await get_tree().process_frame

	var permanent_total := 0
	for id in SaveData.PERMANENT_IDS:
		permanent_total += SaveData.get_permanent_count(StringName(id))
	_check(permanent_total > 0, "legado escolhido no estágio foi salvo")

	var restarted := GAME_SCENE.instantiate() as SolarGame
	add_child(restarted)
	await get_tree().process_frame
	await get_tree().process_frame
	var bonus := (
		restarted.player.get_stat(&"damage_mult") > 1.0
		or restarted.player.get_stat(&"fire_rate_mult") > 1.0
		or restarted.player.get_stat(&"move_speed_mult") > 1.0
		or restarted.player.get_stat(&"shield_max") > 2.0
		or restarted.player.get_stat(&"shield_recharge_mult") > 1.0
	)
	_check(bonus, "nova tentativa aplica o legado permanente")
	_check(RunLoadout.powerups.is_empty(), "nova tentativa zera os powerups da run")
	_check(restarted.player.get_lives() == 3, "nova tentativa restaura as 3 vidas")
	restarted.queue_free()
	await get_tree().process_frame


func _find_modal_screen(stage: Stage) -> CanvasLayer:
	for child in stage.get_children():
		if child is CanvasLayer and not child.is_queued_for_deletion():
			return child as CanvasLayer
	return null


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if condition:
		print("OK: ", message)
	else:
		_failures.append(message)
		push_error("FALHA: " + message)


func _remove_test_save() -> void:
	var absolute := ProjectSettings.globalize_path(TEST_SAVE_PATH)
	if FileAccess.file_exists(absolute):
		DirAccess.remove_absolute(absolute)


func _report() -> void:
	_remove_test_save()
	AudioManager.shutdown()
	await get_tree().process_frame
	await get_tree().process_frame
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
