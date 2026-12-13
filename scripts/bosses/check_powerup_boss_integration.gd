extends SceneTree
## Integração isolada: piloto de laboratório, tela e armas da main com os bosses.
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
	var required := [
		"res://scripts/weapons/lab/lab_player.gd",
		"res://scenes/powerups/powerup_choice.tscn",
		"res://scenes/bosses/periastro.tscn"
	]
	for path in required:
		if not ResourceLoader.exists(path):
			print("SKIP: faltam arquivos de integração: ", path)
			quit(0)
			return
	var catalog = load("res://scripts/powerups/powerup_catalog.gd")
	var loadout = load("res://scripts/powerups/loadout.gd")
	var weapons = load("res://scripts/weapons/weapon_catalog.gd")
	loadout.reset()
	var arena := Node2D.new()
	root.add_child(arena)
	var player = load("res://scripts/weapons/lab/lab_player.gd").new()
	player.manual_control = false
	arena.add_child(player)
	player.global_position = Vector2(100, 100)
	var boss = load("res://scenes/bosses/periastro.tscn").instantiate()
	arena.add_child(boss)
	boss.global_position = Vector2(200, 100)
	await process_frame
	var choice = load("res://scenes/powerups/powerup_choice.tscn").instantiate()
	arena.add_child(choice)
	choice.open(player)
	check(paused and choice.is_open(), "tela de powerup pausa a partida")
	check(choice._ids.size() == 3 and choice._ids[0] != choice._ids[1] and choice._ids[0] != choice._ids[2] and choice._ids[1] != choice._ids[2], "tela oferece três escolhas distintas")
	check(not choice._ids.has(&"extra_life"), "vida extra não aparece com vida cheia")
	var chosen_id: StringName = choice._ids[0]
	choice._process(0.6)
	choice._select(0)
	check(not paused and loadout.powerups.size() == 1 and loadout.powerups[0] == chosen_id, "aplica e registra apenas a opção escolhida")
	player.reset_run()
	loadout.reset()
	await process_frame
	catalog.apply(player, &"damage")
	catalog.apply(player, &"damage")
	catalog.apply(player, &"fire_rate")
	catalog.apply(player, &"speed")
	catalog.apply(player, &"shield")
	catalog.apply(player, &"recharge")
	check(is_equal_approx(player.get_stat(&"damage_mult"), 1.5), "dois powerups de dano acumulam")
	check(is_equal_approx(player.get_stat(&"fire_rate_mult"), 1.2), "cadência aumenta")
	check(is_equal_approx(player.get_stat(&"move_speed_mult"), 1.15) and is_equal_approx(player.get_stat(&"dash_mult"), 1.15), "velocidade e dash aumentam")
	check(player.get_stat(&"shield_max") == 3.0 and is_equal_approx(player.get_stat(&"shield_recharge_mult"), 1.3), "melhorias de escudo chegam ao jogador")
	check(not catalog.is_available(&"extra_life", player), "vida extra exige vida perdida")
	player.lives = 2
	check(catalog.is_available(&"extra_life", player), "vida extra disponível após perda")
	catalog.apply(player, &"extra_life")
	check(player.lives == 3, "vida extra restaura uma vida")
	var weapon = player.get_weapon()
	check(is_equal_approx(weapon.get_damage(), 15.0), "arma básica lê bônus de dano")
	check(is_equal_approx(weapon.get_fire_interval(), 1.0 / 7.2), "arma básica lê bônus de cadência")
	weapon.setup(player, arena)
	weapon.set_aim(Vector2.RIGHT)
	weapon._fire()
	for child in arena.get_children():
		if child.get_script() == weapon.ProjectileScript:
			child._physics_process(0.2)
	check(is_equal_approx(boss.health, boss.max_health - 15.0), "disparo melhorado causa dano no chefe")
	var replacement = weapons.create(&"laser_lance")
	player.equip_weapon(replacement)
	check(is_equal_approx(replacement.get_damage(), 7.5) and is_equal_approx(replacement.get_fire_interval(), 1.0 / 12.0), "bônus de dano e cadência acompanham troca de arma")
	var before: float = boss.health
	replacement.set_aim(Vector2.RIGHT)
	replacement._fire()
	check(is_equal_approx(boss.health, before - 7.5), "arma trocada mantém dano melhorado contra chefe")
	arena.queue_free()
	loadout.reset()
	print("Failures: ", failures)
	quit(1 if failures else 0)

