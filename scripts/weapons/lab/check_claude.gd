extends Node2D
## Checagem automática da branch claude. Rode sem tela:
##   godot --headless --path . res://scenes/weapons/lab/check_claude.tscn
## Sai com código 0 se tudo passar e 1 se algo falhar.

const PlayerScript := preload("res://scripts/weapons/lab/lab_player.gd")
const DummyScript := preload("res://scripts/weapons/lab/lab_dummy.gd")
const PowerupChoiceScene := preload("res://scenes/powerups/powerup_choice.tscn")
const WeaponRewardScene := preload("res://scenes/weapons/weapon_reward.tscn")
const TEST_SECONDS := 4.0

var _failures := 0
var _checks := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().process_frame
	_check_powerup_rolls()
	_check_powerup_stacking()
	_check_weapon_offers()
	await _check_weapons()
	await _check_screens()
	await _check_run_rewards()
	print("\n%d verificações, %d falhas" % [_checks, _failures])
	get_tree().quit(1 if _failures > 0 else 0)


func _expect(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FALHOU: " + message)


func _new_player() -> Node2D:
	var player := PlayerScript.new()
	player.manual_control = false
	player.position = Vector2(200, 360)
	add_child(player)
	return player


func _check_powerup_rolls() -> void:
	var player := _new_player()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var saw_life := false
	for i in 300:
		var options := PowerupCatalog.roll_options(player, rng)
		_expect(options.size() == 3, "3 opções de powerup")
		var unique := {}
		for id in options:
			unique[id] = true
		_expect(unique.size() == 3, "opções distintas")
		_expect(not options.has(&"extra_life"), "Vida Extra fora do sorteio com vidas cheias")
	player.lives = 2
	for i in 300:
		if PowerupCatalog.roll_options(player, rng).has(&"extra_life"):
			saw_life = true
	_expect(saw_life, "Vida Extra aparece depois de perder uma vida")
	player.free()


func _check_powerup_stacking() -> void:
	RunLoadout.reset()
	var player := _new_player()
	PowerupCatalog.apply(player, &"damage")
	PowerupCatalog.apply(player, &"damage")
	_expect(is_equal_approx(player.get_stat(&"damage_mult"), 1.5), "Dano duas vezes = +50%")
	PowerupCatalog.apply(player, &"speed")
	_expect(is_equal_approx(player.get_stat(&"move_speed_mult"), 1.15) and is_equal_approx(player.get_stat(&"dash_mult"), 1.15), "Velocidade afeta movimento e dash")
	var shield_before: float = player.get_stat(&"shield_max")
	PowerupCatalog.apply(player, &"shield")
	_expect(is_equal_approx(player.get_stat(&"shield_max"), shield_before + 1.0), "Escudo Reforçado +1 carga")
	PowerupCatalog.apply(player, &"recharge")
	_expect(is_equal_approx(player.get_stat(&"shield_recharge_mult"), 1.3), "Recarga Rápida +30%")
	PowerupCatalog.apply(player, &"fire_rate")
	_expect(is_equal_approx(player.get_stat(&"fire_rate_mult"), 1.2), "Cadência +20%")
	player.lives = 1
	PowerupCatalog.apply(player, &"extra_life")
	_expect(player.lives == 2, "Vida Extra recupera uma vida")
	_expect(RunLoadout.count_powerup(&"damage") == 2, "Loadout registra powerups")
	print("Debrief de exemplo: ", " | ".join(RunLoadout.describe(player)))
	player.free()


func _check_weapon_offers() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for current in [&"basic"] + WeaponCatalog.SPECIAL_IDS:
		for i in 100:
			var offer := WeaponCatalog.roll_offer(current, rng, 2)
			_expect(offer.size() == 2, "2 armas oferecidas")
			_expect(offer[0] != offer[1], "armas oferecidas diferentes")
			_expect(not offer.has(current), "arma equipada fora do sorteio (%s)" % current)


func _check_weapons() -> void:
	var player := _new_player()
	await get_tree().physics_frame
	print("\nDano causado em %d s (1 s mirando em cada grupo)" % TEST_SECONDS)
	print("Arma                  Nv   Fila   Grupo  Espalh.  Perto   DPS")
	for id in [&"basic"] + WeaponCatalog.SPECIAL_IDS:
		for level in [1, 2]:
			var weapon := WeaponCatalog.create(id)
			weapon.set_level(level)
			player.equip_weapon(weapon)
			var groups := _spawn_targets()
			for t in TEST_SECONDS * 60.0:
				# Mira alterna entre os três grupos para medir alcance e área.
				var phase := mini(int(t / 60.0), 3)
				var target: Vector2 = [Vector2(700, 360), Vector2(420, 520), Vector2(560, 160), Vector2(200, 450)][phase]
				weapon.set_aim(target - player.global_position)
				weapon.set_firing(true)
				await get_tree().physics_frame
			weapon.set_firing(false)
			var totals: Array[float] = []
			var all := 0.0
			for group in groups:
				var sum := 0.0
				for dummy in group:
					sum += dummy.total_damage
					dummy.queue_free()
				totals.append(sum)
				all += sum
			print("%-21s %d  %5.0f   %5.0f   %5.0f   %5.0f  %5.0f" % [weapon.display_name, level, totals[0], totals[1], totals[2], totals[3], all / TEST_SECONDS])
			_expect(all > 0.0, "%s causa dano" % id)
			await get_tree().physics_frame
	player.queue_free()
	await get_tree().physics_frame
	for node in get_children():
		if not (node is CanvasLayer):
			node.queue_free()
	await get_tree().physics_frame


func _spawn_targets() -> Array:
	var line: Array = []
	for i in 4:
		line.append(_dummy(Vector2(520 + i * 70, 360)))
	var cluster: Array = []
	for offset in [Vector2.ZERO, Vector2(30, 20), Vector2(-28, 22), Vector2(14, -30)]:
		cluster.append(_dummy(Vector2(420, 520) + offset))
	var spread: Array = []
	for pos in [Vector2(520, 170), Vector2(640, 110), Vector2(700, 230)]:
		spread.append(_dummy(pos))
	var close: Array = []
	for pos in [Vector2(200, 450), Vector2(150, 290), Vector2(270, 270)]:
		close.append(_dummy(pos))
	return [line, cluster, spread, close]


func _dummy(pos: Vector2) -> Node2D:
	var dummy := DummyScript.new()
	dummy.position = pos
	dummy.max_health = 100000.0
	add_child(dummy)
	return dummy


func _check_screens() -> void:
	RunLoadout.reset()
	var player := _new_player()
	await get_tree().process_frame

	var screen := PowerupChoiceScene.instantiate()
	add_child(screen)
	var stats_before: Dictionary = player.stats.duplicate()
	screen.open(player)
	_expect(get_tree().paused, "escolha de powerup pausa o jogo")
	screen._select(0)
	_expect(screen.is_open(), "entrada bloqueada logo ao abrir")
	await get_tree().create_timer(0.7).timeout
	var chosen: Array[StringName] = []
	screen.closed.connect(func(id: StringName) -> void: chosen.append(id))
	screen._select(1)
	_expect(chosen.size() == 1, "escolha de powerup emite closed uma vez")
	_expect(not get_tree().paused, "escolha de powerup despausa")
	_expect(RunLoadout.powerups.size() == 1, "aplica somente a opção escolhida")
	var changed := 0
	for key in stats_before:
		if not is_equal_approx(stats_before[key], player.stats[key]):
			changed += 1
	_expect(changed >= 1, "powerup escolhido altera atributos")

	var reward := WeaponRewardScene.instantiate()
	add_child(reward)
	reward.open(player)
	await get_tree().create_timer(0.7).timeout
	_expect(reward._ids.size() == 3 and reward._ids[0] == &"upgrade", "recompensa: melhorar + 2 armas")
	var new_id: StringName = reward._ids[1]
	reward._select(1)
	var weapon: WeaponBase = player.get_weapon()
	_expect(weapon.weapon_id == new_id, "troca de arma equipa a escolhida")
	_expect(is_equal_approx(weapon.get_stat(&"damage_mult"), player.get_stat(&"damage_mult")), "arma nova lê as melhorias do jogador")

	var reward2 := WeaponRewardScene.instantiate()
	add_child(reward2)
	reward2.open(player)
	_expect(not reward2._ids.has(new_id), "arma equipada não é oferecida de novo")
	await get_tree().create_timer(0.7).timeout
	reward2._select(0)
	_expect(player.get_weapon().level == 2, "melhorar arma sobe o nível")
	print("Debrief após recompensas: ", " | ".join(RunLoadout.describe(player)))
	player.queue_free()


func _close_open_screen(rewards: RunRewards, index: int) -> StringName:
	await get_tree().create_timer(0.6).timeout
	var screen = rewards._open_screen
	if screen == null:
		return &""
	var chosen: StringName = screen._ids[index]
	screen._select(index)
	await get_tree().process_frame
	return chosen


func _check_run_rewards() -> void:
	var player := _new_player()
	var rewards := RunRewards.new()
	add_child(rewards)
	rewards.setup(player)
	rewards.reset_run()
	var finished: Array[StringName] = []
	rewards.choice_finished.connect(func(kind: StringName, _choice: StringName) -> void: finished.append(kind))

	rewards.report_progress(1, 0.2)
	_expect(not rewards.is_busy(), "sem escolha antes do primeiro limite")
	rewards.report_progress(1, 1.0)
	_expect(rewards.is_busy() and get_tree().paused, "progresso abre escolha e pausa")
	_expect(rewards._queue.size() == 1, "segunda escolha do estágio fica na fila")
	rewards.boss_defeated(1)
	_expect(rewards._queue.size() == 2, "recompensa de arma entra na fila depois")
	await _close_open_screen(rewards, 0)
	_expect(rewards._open_screen != null and get_tree().paused, "próxima tela abre em seguida, ainda pausado")
	await _close_open_screen(rewards, 2)
	await _close_open_screen(rewards, 1)
	_expect(finished == [RunRewards.POWERUP, RunRewards.POWERUP, RunRewards.WEAPON], "ordem: 2 powerups e depois a arma")
	_expect(not rewards.is_busy() and not get_tree().paused, "fila vazia despausa")
	_expect(RunLoadout.powerups.size() == 2, "estágio 1 aplicou 2 powerups")
	rewards.report_progress(1, 1.0)
	rewards.boss_defeated(1)
	_expect(not rewards.is_busy(), "estágio 1 não repete escolhas")
	_expect(rewards.remaining_powerups(1) == 0 and rewards.remaining_powerups(2) == 2, "contagem de escolhas restantes")
	rewards.report_progress(3, 1.0)
	rewards.boss_defeated(3)
	_expect(not rewards.is_busy(), "estágio 3 não oferece escolhas")

	rewards.report_progress(2, 0.5)
	_expect(rewards.is_busy(), "estágio 2 abre escolha")
	rewards.reset_run()
	_expect(not rewards.is_busy() and not get_tree().paused, "reiniciar fecha telas e despausa")
	_expect(RunLoadout.powerups.is_empty(), "reiniciar limpa o registro")
	await get_tree().process_frame
	rewards.report_progress(2, 0.5)
	_expect(rewards.is_busy(), "após reiniciar, escolhas voltam a aparecer")
	var waited := [false]
	var waiter := func() -> void:
		await rewards.wait_until_free()
		waited[0] = true
	waiter.call()
	await _close_open_screen(rewards, 0)
	_expect(waited[0], "wait_until_free retorna quando a fila esvazia")
	rewards.queue_free()
	player.queue_free()
