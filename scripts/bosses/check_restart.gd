extends SceneTree
var failures := 0

func _initialize() -> void:
	call_deferred("run_checks")

func check(condition: bool, label: String) -> void:
	if condition:
		print("OK: ", label)
	else:
		failures += 1
		push_error("FAIL: " + label)

func run_checks() -> void:
	var result := change_scene_to_file("res://scenes/bosses/demo_periastro.tscn")
	check(result == OK, "abre arena como cena principal")
	await process_frame
	await process_frame
	var demo = current_scene
	check(demo != null and demo.choosing, "inicia na escolha")
	demo._choose(&"pulse")
	PowerupCatalog.apply(demo.pilot, &"damage")
	demo.pilot.lives = 1
	demo.pilot.shield_charges = 0
	demo.player_shield = 0.0
	demo.ultimate.remaining = 9.0
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = KEY_TAB
	demo._unhandled_input(event)
	demo.boss._spawn(0.0, 0.0)
	check(get_nodes_in_group("enemy_projectiles").size() > 0, "partida tem projétil ativo antes da derrota")
	demo.hurt(1.0)
	check(demo.ended and demo.status.contains("DERROTA"), "última vida encerra partida")
	event.keycode = KEY_R
	demo._unhandled_input(event)
	await process_frame
	await process_frame
	var restarted = current_scene
	check(is_instance_valid(restarted) and restarted != demo and restarted.choosing and not restarted.ended, "R recria a arena")
	check(restarted.pilot.lives == 3 and restarted.pilot.shield_charges == 2, "reinício restaura vidas e escudo")
	check(is_equal_approx(restarted.pilot.get_stat(&"damage_mult"), 1.0) and RunLoadout.powerups.is_empty(), "reinício remove powerups")
	check(restarted.weapon.weapon_id == &"basic" and restarted.weapon.level == 1 and restarted.ultimate.remaining == 0.0, "reinício restaura arma e ultimate")
	check(get_nodes_in_group("enemy_projectiles").is_empty() and not paused, "reinício remove projéteis e jogo não fica pausado")
	restarted._choose(&"pulse")
	restarted.ultimate.remaining = 9.0
	var escape_event := InputEventKey.new()
	escape_event.pressed = true
	escape_event.keycode = KEY_ESCAPE
	escape_event.physical_keycode = KEY_ESCAPE
	Input.parse_input_event(escape_event)
	await process_frame
	await process_frame
	check(paused and restarted.manually_paused, "Esc pausa o combate")
	var time_before: float = restarted.ultimate.remaining
	for i in range(3):
		await physics_frame
	check(restarted.ultimate.remaining == time_before, "pausa manual congela a recarga")
	Input.parse_input_event(escape_event)
	await process_frame
	await process_frame
	check(not paused and not restarted.manually_paused, "Esc retoma o combate")
	var p_event := InputEventKey.new()
	p_event.pressed = true
	p_event.keycode = KEY_P
	p_event.physical_keycode = KEY_P
	Input.parse_input_event(p_event)
	await process_frame
	check(restarted.powerup_open and paused and restarted.powerup_screen != null, "tecla P abre tela real durante a partida")
	if restarted.powerup_screen != null:
		Input.parse_input_event(escape_event)
		await process_frame
		await process_frame
		check(paused and not restarted.manually_paused, "Esc respeita a pausa da tela de melhoria")
		var remaining_before: float = restarted.ultimate.remaining
		var boss_elapsed_before: float = restarted.boss.elapsed
		for i in range(3):
			await physics_frame
		check(restarted.ultimate.remaining == remaining_before and restarted.boss.elapsed == boss_elapsed_before, "powerup pausa recarga e comportamento do chefe")
		restarted.powerup_screen._process(0.6)
		var select_event := InputEventKey.new()
		select_event.pressed = true
		select_event.keycode = KEY_1
		select_event.physical_keycode = KEY_1
		Input.parse_input_event(select_event)
		await process_frame
		await process_frame
		check(not restarted.powerup_open and not paused and RunLoadout.powerups.size() == 1, "tecla 1 escolhe melhoria e retoma o jogo")
	restarted.boss.take_damage(10000.0)
	check(restarted.ended and restarted.status.contains("VITÓRIA"), "derrotar chefe único encerra com vitória")
	var restart_event := InputEventKey.new()
	restart_event.pressed = true
	restart_event.keycode = KEY_R
	restart_event.physical_keycode = KEY_R
	Input.parse_input_event(restart_event)
	await process_frame
	await process_frame
	var after_victory = current_scene
	check(is_instance_valid(after_victory) and after_victory != restarted and after_victory.choosing and RunLoadout.powerups.is_empty(), "reinício por teclado após vitória limpa melhorias")
	var sequence_event := InputEventKey.new()
	sequence_event.pressed = true
	sequence_event.keycode = KEY_T
	after_victory._unhandled_input(sequence_event)
	sequence_event.keycode = KEY_1
	after_victory._unhandled_input(sequence_event)
	after_victory.boss.take_damage(10000.0)
	await process_frame
	await process_frame
	check(paused and after_victory.reward_open and after_victory.reward_screen != null, "recompensa real abre e pausa sequência")
	var advance_event := InputEventKey.new()
	advance_event.pressed = true
	advance_event.keycode = KEY_ENTER
	advance_event.physical_keycode = KEY_ENTER
	Input.parse_input_event(advance_event)
	await process_frame
	check(after_victory.sequence_index == 0 and after_victory.reward_open, "Enter não pula recompensa antes da escolha")
	after_victory.reward_screen._process(0.6)
	var reward_event := InputEventKey.new()
	reward_event.pressed = true
	reward_event.keycode = KEY_1
	reward_event.physical_keycode = KEY_1
	Input.parse_input_event(reward_event)
	await process_frame
	check(not paused and not after_victory.reward_open and after_victory.weapon.level == 2, "tecla 1 aplica recompensa e retoma sequência")
	Input.parse_input_event(advance_event)
	await process_frame
	check(after_victory.sequence_index == 1 and after_victory.boss_name == "Rainha das Marés" and after_victory.weapon.level == 2, "Enter inicia próximo chefe com melhoria")
	print("Failures: ", failures)
	quit(1 if failures else 0)
