extends SceneTree
var failures := 0
func _initialize() -> void:
	call_deferred("run_checks")
func check(condition: bool, message: String) -> void:
	if condition:
		print("OK: ", message)
	else:
		failures += 1
		push_error("FAIL: " + message)
func run_checks() -> void:
	if not ResourceLoader.exists("res://scripts/weapons/combat.gd") or not ResourceLoader.exists("res://scripts/weapons/weapon_catalog.gd"):
		print("SKIP: integre os scripts de armas da main antes de executar esta verificação")
		quit(0)
		return
	var combat = load("res://scripts/weapons/combat.gd")
	var catalog = load("res://scripts/weapons/weapon_catalog.gd")
	var arena := Node2D.new()
	root.add_child(arena)
	var boss = load("res://scenes/bosses/periastro.tscn").instantiate()
	arena.add_child(boss)
	boss.global_position = Vector2(100, 100)
	await process_frame
	check(combat.get_enemies(self).has(boss), "armas encontram chefe no grupo enemies")
	check(combat.enemy_radius(boss) == 38.0, "raio de acerto coincide com o corpo")
	combat.hit(boss, 10.0)
	check(boss.health == 590.0, "WeaponCombat aplica dano sem origem")
	boss.take_damage(200.0)
	boss.elapsed = 0.0
	var before: float = boss.health
	combat.hit(boss, 10.0, boss.global_position + Vector2.RIGHT * 100.0)
	check(boss.health == before, "arma respeita painel")
	combat.hit(boss, 10.0, boss.global_position + Vector2.DOWN * 100.0)
	check(boss.health == before - 10.0, "arma acerta através da brecha")
	var projectile = load("res://scripts/weapons/projectile.gd").new()
	projectile.damage = 20.0
	projectile.velocity = Vector2(0, -100)
	projectile.position = Vector2(100, 155)
	arena.add_child(projectile)
	boss.elapsed = 0.0
	projectile._physics_process(0.2)
	check(boss.health == before - 30.0, "projétil real causa dano ao chefe")
	arena.queue_free()
	await process_frame
	var ids: Array[StringName] = [&"basic", &"laser_lance", &"ion_bomb", &"drone_swarm", &"voltaic_arc", &"fragment_cannon", &"containment_ring"]
	for boss_path in ["res://scenes/bosses/collector.tscn", "res://scenes/bosses/tide_queen.tscn", "res://scenes/bosses/periastro.tscn"]:
		for id in ids:
			var stage := Node2D.new()
			root.add_child(stage)
			var target = load(boss_path).instantiate()
			stage.add_child(target)
			target.position = Vector2(300, 200)
			var player := Node2D.new()
			player.add_to_group("player")
			stage.add_child(player)
			player.position = Vector2(200, 200)
			var weapon = catalog.create(id)
			player.add_child(weapon)
			weapon.setup(player, stage)
			weapon.set_aim(Vector2.RIGHT)
			weapon.set_firing(true)
			for frame in 180:
				weapon._physics_process(1.0 / 60.0)
				for child in stage.get_children():
					if child.get_script() == weapon.ProjectileScript and not child.is_queued_for_deletion():
						child._physics_process(1.0 / 60.0)
			check(target.health < target.max_health, str(id) + " causa dano em " + boss_path.get_file())
			stage.queue_free()
			await process_frame
	print("Failures: ", failures)
	quit(1 if failures else 0)

