extends SceneTree
var failures := 0
var defeated_count := 0
var shield_received := 0.0
var summon_count := 0
var summon_positions: Array[Vector2] = []
class TestPlayer extends Area2D:
	var hits := 0
	func take_damage(amount: int) -> void:
		hits += amount
func _initialize() -> void:
	call_deferred("run_checks")
func check(condition: bool, label: String) -> void:
	if condition:
		print("OK: ", label)
	else:
		failures += 1
		push_error("FAIL: " + label)
func run_checks() -> void:
	var arena := Node2D.new()
	root.add_child(arena)
	var player := Node2D.new()
	player.name = "Player"
	player.add_to_group("player")
	player.position = Vector2(640, 500)
	arena.add_child(player)
	var boss = load("res://scenes/bosses/periastro.tscn").instantiate()
	boss.position = Vector2(640, 150)
	arena.add_child(boss)
	boss.defeated.connect(func(): defeated_count += 1)
	await process_frame
	check(boss.player == player, "encontra jogador no grupo")
	var hurtbox := boss.get_node("BossHurtbox") as Area2D
	check(hurtbox.collision_layer == 8, "hurtbox do chefe na camada 4")
	boss._prepare_attack()
	check(boss.warning_kind == 0, "Guardião começa com anel aberto")
	boss._fire_warned()
	check(boss.bullets.size() > 0, "cria padrão de projéteis")
	check(boss.bullets[0].is_in_group("enemy_projectiles") and boss.bullets[0].collision_layer == 16 and boss.bullets[0].collision_mask == 2, "projétil usa grupo e camadas")
	boss.clear_projectiles_in_radius(boss.global_position, 100.0)
	check(boss.bullets.is_empty(), "remove projéteis na área")
	boss._prepare_attack()
	check(boss.warning_kind == 1, "Guardião alterna para o leque")
	boss._prepare_attack()
	check(boss.warning_kind == boss.ATTACK_CROSS, "Guardião anuncia a rajada cruzada")
	boss._fire_warned()
	check(boss.bullets.size() == 8, "rajada cruzada dispara oito projéteis")
	boss._clear_all_projectiles()
	boss.warning_time = 0.1
	boss.take_damage(210.0)
	check(boss.phase == 2, "entra na fase 2")
	check(boss.warning_kind == -1 and boss.attack_timer >= 0.6, "troca de fase cancela ataque antigo")
	boss._prepare_attack()
	check(boss.warning_kind == 2 and boss.warning_time > 0.0, "Ecos anuncia o anel de plasma")
	boss._fire_warned()
	check(boss.bullets.size() == 20, "Ecos usa o mesmo anel da Rainha")
	boss._clear_all_projectiles()
	boss.elapsed = 0.0
	var health_before: float = boss.health
	boss.take_damage(10.0, boss.global_position + Vector2.RIGHT * 100.0)
	check(boss.health == health_before, "painel bloqueia ataques na sua direção")
	boss.take_damage(10.0, boss.global_position + Vector2.DOWN * 100.0)
	check(boss.health == health_before - 10.0, "brecha deixa ataque passar")
	boss.take_damage(200.0)
	check(boss.phase == 3, "entra na fase 3")
	boss.phase_time = 50.0
	check(is_equal_approx(boss._safe_arena().size.x, boss.arena_rect.size.x * 0.6), "arena para em 60%")
	boss.warning_kind = 3
	boss.warning_time = 0.01
	boss._process(0.02)
	check(boss.spiral_remaining == 18 and boss.attack_timer >= 2.16, "espiral tem tempo para terminar antes do próximo aviso")
	for i in range(18):
		boss._update_final_phase(0.12)
	check(boss.bullets.size() == 36 and boss.spiral_remaining == 0, "espiral emite todos os projéteis dos dois braços")
	var angles: Array[float] = []
	for bullet in boss.bullets:
		angles.append(fposmod(bullet.velocity.angle(), TAU))
	angles.sort()
	var largest_gap := 0.0
	for i in range(angles.size()):
		var next_angle := angles[(i + 1) % angles.size()]
		var gap := fposmod(next_angle - angles[i], TAU)
		largest_gap = maxf(largest_gap, gap)
	check(largest_gap >= 1.0, "espiral mantém uma brecha angular ampla")
	boss._clear_all_projectiles()
	boss.spiral_remaining = 2
	boss.spiral_timer = 0.0
	boss.attack_timer = 0.0
	boss.warning_kind = -1
	boss._process(0.01)
	check(boss.spiral_remaining == 1 and boss.warning_kind == -1, "não interrompe espiral se o quadro atrasar")
	boss.spiral_remaining = 0
	boss._clear_all_projectiles()
	boss.phase_time = 3.0
	var ultimate = load("res://scripts/bosses/ultimate.gd").new()
	arena.add_child(ultimate)
	check(ultimate.choose(&"beam"), "escolhe raio")
	var targets: Array[Node] = [boss]
	check(ultimate.activate(player.global_position, Vector2.UP, targets), "ativa raio")
	check(boss.health == 30.0, "raio causa dano")
	check(not ultimate.activate(player.global_position, Vector2.UP, targets), "bloqueia recarga")
	check(not ultimate.choose(&"pulse"), "trava escolha depois de ativar")
	boss.take_damage(100.0)
	boss.take_damage(100.0)
	check(defeated_count == 1, "derrota emitida uma vez")
	check(not boss.is_in_group("enemies"), "chefe derrotado sai do grupo de alvos")
	var shield = load("res://scripts/bosses/ultimate.gd").new()
	arena.add_child(shield)
	shield.shield_requested.connect(func(amount): shield_received += amount)
	check(shield.choose(&"shield"), "escolhe escudo")
	check(shield.activate(player.global_position, Vector2.UP, targets), "ativa escudo")
	check(shield_received == 40.0, "solicita escudo")
	var pulse = load("res://scripts/bosses/ultimate.gd").new()
	arena.add_child(pulse)
	pulse.choose(&"pulse")
	var near_bullet = load("res://scripts/bosses/enemy_projectile.gd").new()
	near_bullet.bounds = Rect2(0, 0, 1280, 720)
	arena.add_child(near_bullet)
	near_bullet.global_position = player.global_position + Vector2(50, 0)
	var far_bullet = load("res://scripts/bosses/enemy_projectile.gd").new()
	far_bullet.bounds = Rect2(0, 0, 1280, 720)
	arena.add_child(far_bullet)
	far_bullet.global_position = player.global_position + Vector2(400, 0)
	check(pulse.activate(player.global_position, Vector2.UP, targets), "ativa pulso")
	check(near_bullet.is_queued_for_deletion() and not far_bullet.is_queued_for_deletion(), "pulso limpa só projéteis próximos, mesmo sem dono entre alvos")
	arena.queue_free()
	await process_frame
	var demo = load("res://scenes/bosses/demo_periastro.tscn").instantiate()
	root.add_child(demo)
	await process_frame
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_7
	demo._unhandled_input(key)
	check(demo.boss_name == "Coletor-Mãe", "tecla escolhe o chefe")
	key.keycode = KEY_1
	demo._unhandled_input(key)
	await process_frame
	check(not demo.choosing and demo.boss.is_processing(), "demo inicia após escolha")
	check(demo._ultimate_name() == "Pulso Solar", "HUD mostra nome da ultimate em português")
	check(demo.weapon.weapon_id == &"basic" and demo.weapon.is_physics_processing(), "demo inicia com arma básica")
	for expected_id in [&"laser_lance", &"ion_bomb", &"drone_swarm", &"voltaic_arc", &"fragment_cannon", &"containment_ring", &"basic"]:
		var previous_weapon = demo.weapon
		key.keycode = KEY_TAB
		demo._unhandled_input(key)
		check(demo.weapon.weapon_id == expected_id and not previous_weapon.is_physics_processing(), "Tab troca arma e desativa a anterior")
	var initial_position: Vector2 = demo.pilot.position
	key.keycode = KEY_SPACE
	demo._unhandled_input(key)
	check(demo.pilot.dash_remaining > 0.0 and demo.invulnerability > 0.0, "esquiva com Espaço concede invulnerabilidade")
	var before_dash_lives: int = demo.pilot.lives
	var before_dash_shield: int = demo.pilot.shield_charges
	demo.hurt(10.0)
	check(demo.pilot.lives == before_dash_lives and demo.pilot.shield_charges == before_dash_shield, "esquiva impede dano")
	demo.pilot._process(0.08)
	check(demo.pilot.position.distance_to(initial_position) > 40.0, "esquiva move o piloto")
	check(not demo.pilot.try_dash(), "esquiva aguarda recarga")
	demo.pilot._process(2.0)
	check(demo.pilot.dash_remaining == 0.0 and demo.pilot.try_dash(), "esquiva termina e recarrega")
	demo.pilot.dash_remaining = 0.0
	demo.invulnerability = 0.0
	demo._on_shield(40.0)
	check(demo.player_shield == 40.0 and demo.shield_time == 8.0, "demo ativa escudo temporário")
	demo._process(8.1)
	check(demo.player_shield == 0.0, "escudo temporário expira")
	demo.hurt(1.0)
	check(demo.pilot.shield_charges == 1 and demo.pilot.lives == 3, "escudo comum absorve um acerto")
	demo.pilot._process(3.1)
	check(demo.pilot.shield_charges == 2, "escudo comum recarrega após espera")
	demo.invulnerability = 0.0
	demo.pilot.shield_charges = 0
	demo.hurt(1.0)
	check(demo.pilot.lives == 2 and demo.invulnerability >= 2.0, "perda de vida concede invulnerabilidade")
	demo.invulnerability = 0.0
	demo._open_powerup()
	check(demo.powerup_open and paused and demo.powerup_screen._ids.size() == 3, "P abre escolha real de três powerups")
	demo.powerup_screen._process(0.6)
	demo.powerup_screen._select(0)
	check(not demo.powerup_open and not paused, "escolha de powerup fecha e retoma a arena")
	var old_damage: float = demo.weapon.get_damage()
	PowerupCatalog.apply(demo.pilot, &"damage")
	check(is_equal_approx(demo.weapon.get_damage(), old_damage + 2.5), "powerup aumenta dano da arma real na arena")
	var old_rate: float = demo.pilot.get_stat(&"fire_rate_mult")
	PowerupCatalog.apply(demo.pilot, &"fire_rate")
	check(is_equal_approx(demo.pilot.get_stat(&"fire_rate_mult"), old_rate + 0.2), "powerup aumenta cadência do piloto da arena")
	var old_speed: float = demo.pilot.get_stat(&"move_speed_mult")
	var old_dash: float = demo.pilot.get_stat(&"dash_mult")
	PowerupCatalog.apply(demo.pilot, &"speed")
	check(is_equal_approx(demo.pilot.get_stat(&"move_speed_mult"), old_speed + 0.15) and is_equal_approx(demo.pilot.get_stat(&"dash_mult"), old_dash + 0.15), "powerup aumenta movimento e distância de esquiva")
	var old_max: float = demo.pilot.get_stat(&"shield_max")
	var old_charges: int = demo.pilot.shield_charges
	PowerupCatalog.apply(demo.pilot, &"shield")
	check(demo.pilot.get_stat(&"shield_max") == old_max + 1.0 and demo.pilot.shield_charges == old_charges + 1, "powerup aumenta e repõe uma carga de escudo")
	var old_recharge: float = demo.pilot.get_stat(&"shield_recharge_mult")
	PowerupCatalog.apply(demo.pilot, &"recharge")
	check(is_equal_approx(demo.pilot.get_stat(&"shield_recharge_mult"), old_recharge + 0.3), "powerup acelera recarga do escudo")
	demo.pilot.lives = 2
	PowerupCatalog.apply(demo.pilot, &"extra_life")
	check(demo.pilot.lives == 3, "powerup restaura vida na arena")
	demo.boss.summon_timer = 0.0
	demo.boss._process(0.1)
	check(get_nodes_in_group("demo_minions").is_empty(), "demo avisa antes da invocação")
	demo.boss._process(1.1)
	var demo_minions := get_nodes_in_group("demo_minions")
	check(demo_minions.size() == 1, "demo instancia o drone solicitado")
	if not demo_minions.is_empty():
		demo_minions[0].take_damage(100.0)
		check(not demo_minions[0].is_in_group("enemies"), "drone sai dos alvos ao ser derrotado")
	key.keycode = KEY_Q
	demo._unhandled_input(key)
	check(demo.ultimate.remaining > 0.0, "toque em Q ativa ultimate")
	demo._on_summon(demo.MINION_SCENE, Vector2(400, 300))
	var survivor: Node = get_nodes_in_group("demo_minions").back()
	var demo_bullet = load("res://scripts/bosses/enemy_projectile.gd").new()
	demo_bullet.bounds = Rect2(0, 0, 1280, 720)
	demo.add_child(demo_bullet)
	demo._end_encounter("fim")
	check(survivor.is_queued_for_deletion() and demo_bullet.is_queued_for_deletion(), "fim remove inimigos e tiros da arena")
	check(demo.ended and not demo.boss.is_processing(), "fim interrompe chefe")
	check(not demo.weapon.is_physics_processing(), "fim interrompe arma do jogador")
	demo.queue_free()
	await process_frame
	var phase_cases := [
		{"boss_key": KEY_7, "phase_key": KEY_5, "expected": 2},
		{"boss_key": KEY_8, "phase_key": KEY_6, "expected": 2},
		{"boss_key": KEY_9, "phase_key": KEY_5, "expected": 2},
		{"boss_key": KEY_9, "phase_key": KEY_6, "expected": 3},
	]
	for test_case in phase_cases:
		var preview = load("res://scenes/bosses/demo_periastro.tscn").instantiate()
		root.add_child(preview)
		var choose_key := InputEventKey.new()
		choose_key.pressed = true
		choose_key.keycode = test_case.boss_key
		preview._unhandled_input(choose_key)
		choose_key.keycode = test_case.phase_key
		preview._unhandled_input(choose_key)
		choose_key.keycode = KEY_1
		preview._unhandled_input(choose_key)
		check(preview.phase == test_case.expected, "atalho inicia chefe na fase esperada")
		preview.queue_free()
		await process_frame
	var sequence = load("res://scenes/bosses/demo_periastro.tscn").instantiate()
	root.add_child(sequence)
	var sequence_key := InputEventKey.new()
	sequence_key.pressed = true
	sequence_key.keycode = KEY_T
	sequence._unhandled_input(sequence_key)
	check(sequence.sequence_mode and sequence.boss_name == "Coletor-Mãe", "sequência começa pelo Coletor")
	sequence_key.keycode = KEY_TAB
	sequence._unhandled_input(sequence_key)
	sequence_key.keycode = KEY_2
	sequence._unhandled_input(sequence_key)
	sequence.pilot.lives = 2
	sequence.pilot.shield_charges = 1
	sequence.player_shield = 20.0
	sequence.shield_time = 4.0
	sequence.ultimate.remaining = 9.0
	sequence.pilot.dash_remaining = 0.1
	sequence.boss.take_damage(10000.0)
	check(sequence.between_bosses and not sequence.ended and not sequence.weapon.is_physics_processing(), "primeiro chefe abre pausa de transição")
	sequence._start_next_boss()
	check(sequence.sequence_index == 0 and sequence.reward_open, "não avança antes da recompensa")
	await process_frame
	await process_frame
	check(sequence.reward_screen != null and paused, "tela real de recompensa pausa o jogo")
	sequence.reward_screen._process(0.6)
	sequence.reward_screen._select(0)
	check(not sequence.reward_open and not paused and sequence.weapon.level == 2, "melhoria real aplica e fecha recompensa")
	var upgraded_weapon: Node = sequence.weapon
	sequence._equip_weapon()
	check(sequence.weapon.level == 2 and not upgraded_weapon.is_physics_processing(), "troca de teste preserva nível obtido")
	var frozen_position: Vector2 = sequence.pilot.position
	sequence.pilot._process(1.0)
	check(sequence.pilot.position == frozen_position and not sequence.ultimate.is_processing(), "piloto e recarga aguardam na transição")
	sequence_key.keycode = KEY_ENTER
	sequence._unhandled_input(sequence_key)
	check(sequence.boss_name == "Rainha das Marés" and sequence.sequence_index == 1, "sequência avança para a Rainha")
	check(sequence.pilot.dash_remaining == 0.0, "transição não retoma esquiva antiga")
	check(sequence.pilot.lives == 2 and sequence.pilot.shield_charges == 1 and sequence.player_shield == 20.0 and sequence.shield_time == 4.0 and sequence.ultimate.remaining == 9.0 and sequence.weapon.weapon_id == &"laser_lance" and sequence.weapon.level == 2, "sequência preserva vidas, escudos, arma melhorada e recarga")
	sequence.boss.take_damage(10000.0)
	check(sequence.between_bosses and not sequence.ended, "segundo chefe abre transição")
	await process_frame
	await process_frame
	check(sequence.reward_screen != null and paused, "segunda recompensa abre")
	var old_id: StringName = sequence.weapon.weapon_id
	var offered_id: StringName = sequence.reward_screen._ids[1]
	sequence.reward_screen._process(0.6)
	sequence.reward_screen._select(1)
	check(not paused and not sequence.reward_open and sequence.weapon.weapon_id == offered_id and offered_id != old_id and sequence.weapon.level == 2, "troca real preserva nível da arma")
	sequence._unhandled_input(sequence_key)
	check(sequence.boss_name == "Guardião" and sequence.sequence_index == 2, "sequência avança para o Guardião")
	sequence.boss.take_damage(10000.0)
	check(sequence.ended and not sequence.between_bosses, "terceiro chefe encerra sequência com vitória")
	sequence.queue_free()
	await process_frame
	var defeat_preview = load("res://scenes/bosses/demo_periastro.tscn").instantiate()
	root.add_child(defeat_preview)
	sequence_key.keycode = KEY_T
	defeat_preview._unhandled_input(sequence_key)
	sequence_key.keycode = KEY_1
	defeat_preview._unhandled_input(sequence_key)
	defeat_preview.pilot.lives = 1
	defeat_preview.pilot.shield_charges = 0
	defeat_preview.hurt(1000.0)
	check(defeat_preview.sequence_mode and defeat_preview.ended and not defeat_preview.between_bosses and defeat_preview.status.contains("DERROTA"), "derrota encerra tentativa em vez de avançar")
	defeat_preview.queue_free()
	await process_frame
	player = Node2D.new()
	player.position = Vector2(640, 500)
	root.add_child(player)
	for path in ["res://scenes/bosses/collector.tscn", "res://scenes/bosses/tide_queen.tscn"]:
		var encounter = load(path).instantiate()
		root.add_child(encounter)
		await process_frame
		check(encounter.is_in_group("enemies"), path + ": grupo enemies")
		encounter.player = player
		encounter._prepare_attack()
		check(encounter.warning_kind == 2, path + ": abre com um anel")
		encounter._prepare_attack()
		var variation: int = encounter.ATTACK_CROSS if path.contains("tide_queen") else 1
		check(encounter.warning_kind == variation, path + ": alterna o padrão básico")
		encounter._fire_warned()
		check(encounter.bullets.size() > 0, path + ": o ataque alternativo dispara")
		encounter._clear_all_projectiles()
		encounter.attack_index = 0
		encounter.take_damage(encounter.max_health * 0.51)
		check(encounter.phase == 2, path + ": segunda fase")
		encounter.warning_kind = 2
		encounter._fire_warned()
		check(encounter.bullets.size() > 0, path + ": anel de projéteis")
		encounter.drone_scene = PackedScene.new()
		encounter.summon_requested.connect(func(_scene, where): summon_count += 1; summon_positions.append(where))
		encounter.player = player
		encounter.arena_rect = Rect2(0, 0, 400, 300)
		encounter.global_position = Vector2(395, 295)
		encounter.summon_timer = 0.0
		encounter._process(0.1)
		check(summon_count == 0 and encounter.summon_warning > 0.0, path + ": aguarda aviso antes de invocar")
		encounter._process(1.1)
		var expected_summons := 3 if path.contains("tide_queen") else 1
		check(summon_count == expected_summons, path + ": solicita quantidade correta de invocações")
		var positions_inside := true
		for where in summon_positions:
			positions_inside = positions_inside and encounter.arena_rect.has_point(where)
		check(positions_inside, path + ": invoca dentro dos limites")
		if expected_summons == 3:
			check(summon_positions[0].distance_to(summon_positions[1]) >= 45.0 and summon_positions[1].distance_to(summon_positions[2]) >= 45.0, "enxame mantém espaçamento perto da borda")
		summon_count = 0
		summon_positions.clear()
		if path.contains("tide_queen"):
			var arc_player := TestPlayer.new()
			root.add_child(arc_player)
			arc_player.global_position = Vector2(640, 400)
			encounter.player = arc_player
			encounter.warning_kind = 4
			encounter.arc_y = 500.0
			encounter._fire_warned()
			check(encounter.arc_active > 0.0, "arco elétrico é ativado")
			check(arc_player.hits == 0, "jogador fora do arco não recebe dano")
			arc_player.global_position.y = 500.0
			encounter._process(0.05)
			encounter._process(0.05)
			check(arc_player.hits == 1, "entrada durante arco ativo causa dano uma vez")
			arc_player.queue_free()
		encounter.queue_free()
	var physics_player := TestPlayer.new()
	physics_player.add_to_group("player")
	physics_player.collision_layer = 2
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 12.0
	shape.shape = circle
	physics_player.add_child(shape)
	root.add_child(physics_player)
	var projectile = load("res://scripts/bosses/enemy_projectile.gd").new()
	projectile.bounds = Rect2(-100, -100, 200, 200)
	root.add_child(projectile)
	for i in range(5):
		await physics_frame
	check(physics_player.hits == 1, "colisão física causa dano uma vez")
	print("Failures: ", failures)
	quit(1 if failures else 0)
