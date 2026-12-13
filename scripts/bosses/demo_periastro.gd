extends Node2D
## Arena provisória para testar o chefe sem depender do jogador principal.
const BOSS_SCENE = preload("res://scenes/bosses/periastro.tscn")
const COLLECTOR_SCENE = preload("res://scenes/bosses/collector.tscn")
const QUEEN_SCENE = preload("res://scenes/bosses/tide_queen.tscn")
const MINION_SCENE = preload("res://scenes/bosses/demo_minion.tscn")
const ULTIMATE_SCRIPT = preload("res://scripts/bosses/ultimate.gd")
const WEAPON_CATALOG = preload("res://scripts/weapons/weapon_catalog.gd")
const REWARD_SCENE = preload("res://scenes/weapons/weapon_reward.tscn")
const POWERUP_SCENE = preload("res://scenes/powerups/powerup_choice.tscn")
const WEAPON_IDS: Array[StringName] = [&"basic", &"laser_lance", &"ion_bomb", &"drone_swarm", &"voltaic_arc", &"fragment_cannon", &"containment_ring"]
const ARENA = Rect2(0, 0, 1280, 720)
var boss
var pilot
var weapon
var weapon_index := 0
var invulnerability: float = 0.0
var ended: bool = false
var status: String = ""
var boss_health: float = 600.0
var boss_max: float = 600.0
var phase: int = 1
var ultimate
var choosing := true
var player_shield: float = 0.0
var shield_time: float = 0.0
var effect_time: float = 0.0
var effect_origin := Vector2.ZERO
var effect_direction := Vector2.UP
var effect_kind: StringName = &""
var boss_name := "Guardião"
var starting_phase := 1
var sequence_mode := false
var sequence_index := 0
var between_bosses := false
var reward_open := false
var reward_screen
var powerup_open := false
var powerup_screen
var manually_paused := false

func _ready() -> void:
	_start()
	var pause_input := PauseInput.new()
	pause_input.arena = self
	add_child(pause_input)

func _exit_tree() -> void:
	if manually_paused:
		get_tree().paused = false

func _toggle_pause() -> bool:
	if choosing or ended or between_bosses or powerup_open or reward_open:
		return false
	if get_tree().paused and not manually_paused:
		return false
	manually_paused = not manually_paused
	weapon.set_firing(false)
	get_tree().paused = manually_paused
	queue_redraw()
	return true

func _start() -> void:
	RunLoadout.reset()
	ended = false
	status = ""
	invulnerability = 0.0
	pilot = DemoPilot.new()
	pilot.demo = self
	pilot.position = Vector2(640, 580)
	pilot.add_to_group("player")
	add_child(pilot)
	_equip_weapon()
	boss = BOSS_SCENE.instantiate()
	boss.position = Vector2(640, 150)
	boss.arena_rect = ARENA
	boss.player_path = NodePath("../DemoPilot")
	add_child(boss)
	boss.set_process(false)
	ultimate = ULTIMATE_SCRIPT.new()
	add_child(ultimate)
	ultimate.activated.connect(_on_ultimate)
	ultimate.shield_requested.connect(_on_shield)
	boss.health_changed.connect(_on_health_changed)
	boss.phase_changed.connect(_on_phase_changed)
	boss.defeated.connect(_on_defeated)
	boss_health = boss.health
	boss_max = boss.max_health
	phase = boss.phase

func _process(delta: float) -> void:
	if choosing:
		queue_redraw()
		return
	if ended or between_bosses:
		return
	invulnerability = maxf(0.0, invulnerability - delta)
	if shield_time > 0.0:
		shield_time = maxf(0.0, shield_time - delta)
		if shield_time == 0.0:
			player_shield = 0.0
	effect_time = maxf(0.0, effect_time - delta)
	weapon.set_aim(pilot.global_position.direction_to(get_global_mouse_position()))
	weapon.set_firing(Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_TAB and not ended and not between_bosses:
		weapon_index = (weapon_index + 1) % WEAPON_IDS.size()
		_equip_weapon()
		return
	if choosing:
		match event.keycode:
			KEY_T:
				sequence_mode = not sequence_mode
				if sequence_mode:
					sequence_index = 0
					starting_phase = 1
					_switch_boss(COLLECTOR_SCENE, "Coletor-Mãe")
			KEY_7:
				if not sequence_mode and boss_name != "Coletor-Mãe":
					_switch_boss(COLLECTOR_SCENE, "Coletor-Mãe")
			KEY_8:
				if not sequence_mode and boss_name != "Rainha das Marés":
					_switch_boss(QUEEN_SCENE, "Rainha das Marés")
			KEY_9:
				if not sequence_mode and boss_name != "Guardião":
					_switch_boss(BOSS_SCENE, "Guardião")
			KEY_4:
				if not sequence_mode: starting_phase = 1
			KEY_5:
				if not sequence_mode: starting_phase = 2
			KEY_6:
				if not sequence_mode: starting_phase = 3 if boss_name == "Guardião" else 2
			KEY_1: _choose(&"pulse")
			KEY_2: _choose(&"beam")
			KEY_3: _choose(&"shield")
	elif ended and event.keycode == KEY_R:
		get_tree().reload_current_scene()
	elif between_bosses and event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		_start_next_boss()
	elif between_bosses:
		return
	elif not ended and event.keycode == KEY_Q:
		var targets: Array[Node] = get_tree().get_nodes_in_group("enemies")
		ultimate.activate(pilot.global_position, pilot.global_position.direction_to(get_global_mouse_position()), targets)
	elif not ended and event.keycode == KEY_SPACE:
		pilot.try_dash()
	elif not ended and event.keycode == KEY_P:
		_open_powerup()

func hurt(amount: float) -> void:
	if ended or between_bosses or invulnerability > 0.0:
		return
	if amount <= 0.0:
		return
	pilot.shield_wait = 3.0
	if player_shield > 0.0:
		player_shield = maxf(0.0, player_shield - amount * 10.0)
		if player_shield <= 0.0:
			shield_time = 0.0
		invulnerability = 0.5
	elif pilot.shield_charges > 0:
		pilot.shield_charges -= 1
		invulnerability = 0.5
	else:
		pilot.lives = maxi(0, pilot.lives - 1)
		invulnerability = 2.0
	if pilot.lives <= 0:
		_end_encounter("DERROTA — pressione R para reiniciar")
	queue_redraw()

func _on_health_changed(current: float, maximum: float) -> void:
	boss_health = current
	boss_max = maximum

func _on_phase_changed(new_phase: int) -> void:
	phase = new_phase

func _on_defeated() -> void:
	if sequence_mode and sequence_index < 2:
		between_bosses = true
		reward_open = true
		status = "CHEFE DERROTADO — escolha uma recompensa"
		_cleanup_encounter()
		ultimate.set_process(false)
		call_deferred("_open_reward")
		queue_redraw()
	else:
		_end_encounter("VITÓRIA — pressione R para reiniciar")

func _end_encounter(message: String) -> void:
	if ended:
		return
	ended = true
	status = message
	_cleanup_encounter()
	ultimate.set_process(false)
	queue_redraw()

func _cleanup_encounter() -> void:
	boss.set_process(false)
	weapon.set_physics_process(false)
	weapon.set_firing(false)
	for group_name in ["demo_minions", "enemy_projectiles"]:
		for node in get_tree().get_nodes_in_group(group_name):
			if is_ancestor_of(node):
				node.queue_free()
	for node in get_children():
		if node.get_script() == weapon.ProjectileScript or node.get_script() == weapon.FxScript:
			node.queue_free()
	effect_time = 0.0
	queue_redraw()

func _start_next_boss() -> void:
	if not sequence_mode or not between_bosses or reward_open:
		return
	sequence_index += 1
	if sequence_index == 1:
		_switch_boss(QUEEN_SCENE, "Rainha das Marés")
	else:
		_switch_boss(BOSS_SCENE, "Guardião")
	between_bosses = false
	status = ""
	invulnerability = 0.0
	pilot.dash_remaining = 0.0
	boss.set_process(true)
	weapon.set_physics_process(true)
	ultimate.set_process(true)
	queue_redraw()

func _choose(id: StringName) -> void:
	if ultimate.choose(id):
		if starting_phase > 1:
			var target_ratio := 0.70 if starting_phase == 3 else (0.45 if boss_name == "Guardião" else 0.60)
			boss.take_damage(boss.max_health * target_ratio)
		choosing = false
		boss.set_process(true)
		weapon.set_physics_process(true)

func _equip_weapon() -> void:
	var old_level: int = weapon.level if is_instance_valid(weapon) else 1
	var new_weapon = WEAPON_CATALOG.create(WEAPON_IDS[weapon_index])
	new_weapon.set_level(old_level)
	_set_weapon(new_weapon)

func _set_weapon(new_weapon: Node2D) -> void:
	if is_instance_valid(weapon):
		weapon.set_physics_process(false)
		weapon.queue_free()
	weapon = new_weapon
	var index := WEAPON_IDS.find(weapon.weapon_id)
	if index >= 0:
		weapon_index = index
	pilot.add_child(weapon)
	weapon.setup(pilot, self)
	weapon.set_physics_process(not choosing and not ended and not between_bosses)

func _open_reward() -> void:
	if not reward_open or ended:
		return
	reward_screen = REWARD_SCENE.instantiate()
	add_child(reward_screen)
	reward_screen.closed.connect(_on_reward_closed)
	reward_screen.open(pilot)

func _open_powerup() -> void:
	if powerup_open or ended or choosing or between_bosses:
		return
	powerup_open = true
	powerup_screen = POWERUP_SCENE.instantiate()
	add_child(powerup_screen)
	powerup_screen.closed.connect(_on_powerup_closed)
	powerup_screen.open(pilot)

func _on_powerup_closed(_choice: StringName) -> void:
	powerup_open = false
	powerup_screen = null
	queue_redraw()

func _on_reward_closed(_choice: StringName) -> void:
	reward_open = false
	reward_screen = null
	status = "RECOMPENSA ESCOLHIDA — pressione Enter para continuar"
	queue_redraw()

func _switch_boss(scene: PackedScene, label: String) -> void:
	boss.queue_free()
	boss = scene.instantiate()
	boss.position = Vector2(640, 150)
	boss.arena_rect = ARENA
	boss.player_path = NodePath("../DemoPilot")
	if label == "Coletor-Mãe":
		boss.drone_scene = MINION_SCENE
	elif label == "Rainha das Marés":
		boss.swarm_scene = MINION_SCENE
	add_child(boss)
	if boss.has_signal("summon_requested"):
		boss.summon_requested.connect(_on_summon)
	boss.set_process(false)
	boss.health_changed.connect(_on_health_changed)
	boss.phase_changed.connect(_on_phase_changed)
	boss.defeated.connect(_on_defeated)
	boss_health = boss.health
	boss_max = boss.max_health
	phase = boss.phase
	boss_name = label
	starting_phase = mini(starting_phase, 3 if label == "Guardião" else 2)

func _on_summon(scene: PackedScene, where: Vector2) -> void:
	if ended or scene == null:
		return
	var minion := scene.instantiate() as Node2D
	add_child(minion)
	minion.global_position = where

func _on_shield(amount: float) -> void:
	player_shield = minf(80.0, player_shield + amount)
	shield_time = 8.0

func _on_ultimate(id: StringName, origin: Vector2, direction: Vector2) -> void:
	effect_kind = id
	effect_origin = origin
	effect_direction = direction
	effect_time = 0.35

func _ultimate_name() -> String:
	match ultimate.selected:
		&"pulse": return "Pulso Solar"
		&"beam": return "Raio Solar"
		&"shield": return "Escudo Solar"
	return "não escolhida"

func _draw() -> void:
	draw_rect(ARENA, Color(0.035, 0.02, 0.07))
	if effect_time > 0.0:
		match effect_kind:
			&"pulse": draw_arc(effect_origin, 300.0, 0.0, TAU, 64, Color.CYAN, 8.0)
			&"beam": draw_line(effect_origin, effect_origin + effect_direction * 1500.0, Color.GOLD, 40.0)
			&"shield": draw_arc(effect_origin, 35.0, 0.0, TAU, 32, Color.CYAN, 6.0)
	draw_string(ThemeDB.fallback_font, Vector2(20, 30), "WASD ou setas: mover | Mouse: mirar e atirar | Espaço: esquiva | Esc: pausa | Tab: arma | P: melhoria", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(20, 58), "Vidas: %d/%d  Escudo: %d/%d  Extra: %d (%.1fs)  Chefe: %d/%d  Fase: %d" % [pilot.lives, pilot.max_lives, pilot.shield_charges, int(pilot.get_stat(&"shield_max")), player_shield, shield_time, boss_health, boss_max, phase], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(20, 85), "Esquiva: pronta" if pilot.dash_cooldown <= 0.0 else "Esquiva: %.1fs" % pilot.dash_cooldown, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(20, 112), "Arma: %s — Tab troca | Ultimate: %s (%.1fs) — Q" % [weapon.display_name, _ultimate_name(), ultimate.remaining], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	if choosing:
		draw_string(ThemeDB.fallback_font, Vector2(100, 330), "Escolha sua ultimate: 1 Pulso | 2 Raio Solar | 3 Escudo", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)
		draw_string(ThemeDB.fallback_font, Vector2(100, 370), "Pulso: área e limpa tiros | Raio: dano em linha | Escudo: proteção", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
		draw_string(ThemeDB.fallback_font, Vector2(100, 410), "Chefe: %s — 7 Coletor | 8 Rainha | 9 Guardião" % boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
		draw_string(ThemeDB.fallback_font, Vector2(100, 445), "Fase inicial: %d — 4: fase 1 | 5: fase 2 | 6: fase 3 (Guardião)" % starting_phase, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
		draw_string(ThemeDB.fallback_font, Vector2(100, 480), "T: sequência de chefes %s (com recompensa de arma)" % ("ATIVADA" if sequence_mode else "desativada"), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
	elif sequence_mode and not ended:
		draw_string(ThemeDB.fallback_font, Vector2(20, 140), "Sequência de chefes: %d/3 — %s" % [sequence_index + 1, boss_name], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	if not status.is_empty():
		draw_string(ThemeDB.fallback_font, Vector2(350, 360), status, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)
	if manually_paused:
		draw_rect(Rect2(410, 306, 460, 106), Color(0.04, 0.03, 0.08, 0.98))
		draw_string(ThemeDB.fallback_font, Vector2(410, 368), "Pausa · Esc para continuar", HORIZONTAL_ALIGNMENT_CENTER, 460, 26, Color.WHITE)

class PauseInput extends Node:
	var arena

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _input(event: InputEvent) -> void:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			if arena._toggle_pause():
				get_viewport().set_input_as_handled()

class DemoPilot extends Area2D:
	const DASH_DURATION := 0.16
	const DASH_COOLDOWN := 1.4
	const DASH_SPEED := 700.0
	var demo
	var last_direction := Vector2.UP
	var dash_direction := Vector2.UP
	var dash_remaining := 0.0
	var dash_cooldown := 0.0
	var lives := 3
	var max_lives := 3
	var shield_charges := 2
	var shield_wait := 0.0
	var stats := {
		&"damage_mult": 1.0, &"fire_rate_mult": 1.0, &"move_speed_mult": 1.0,
		&"dash_mult": 1.0, &"shield_max": 2.0, &"shield_recharge_mult": 1.0
	}
	func get_weapon() -> Node2D:
		return demo.weapon
	func equip_weapon(new_weapon: Node2D) -> void:
		demo._set_weapon(new_weapon)
	func get_stat(key: StringName) -> float:
		return float(stats.get(key, 1.0))
	func modify_stat(key: StringName, amount: float) -> void:
		stats[key] = get_stat(key) + amount
		if key == &"shield_max":
			shield_charges = mini(shield_charges + int(amount), int(stats[key]))
	func restore_life() -> bool:
		if lives >= max_lives:
			return false
		lives += 1
		return true
	func _ready() -> void:
		name = "DemoPilot"
		collision_layer = 1 << 1
		collision_mask = 0
		var collision := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 10.0
		collision.shape = circle
		add_child(collision)
	func _process(delta: float) -> void:
		if demo.ended or demo.choosing or demo.between_bosses:
			return
		dash_cooldown = maxf(0.0, dash_cooldown - delta)
		if shield_charges < int(get_stat(&"shield_max")):
			shield_wait -= delta
			if shield_wait <= 0.0:
				shield_charges += 1
				shield_wait = 2.5 / maxf(get_stat(&"shield_recharge_mult"), 0.01)
		var move := Vector2(
			float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
			float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
		).normalized()
		if move != Vector2.ZERO and dash_remaining <= 0.0:
			last_direction = move
		if dash_remaining > 0.0:
			var dash_step := minf(delta, dash_remaining)
			position += dash_direction * DASH_SPEED * get_stat(&"dash_mult") * dash_step
			dash_remaining = maxf(0.0, dash_remaining - delta)
			position += move * 260.0 * get_stat(&"move_speed_mult") * (delta - dash_step)
		else:
			position += move * 260.0 * get_stat(&"move_speed_mult") * delta
		position.x = clampf(position.x, 16.0, 1264.0)
		position.y = clampf(position.y, 75.0, 704.0)
		queue_redraw()
	func try_dash() -> bool:
		if demo.ended or demo.choosing or demo.between_bosses or dash_cooldown > 0.0:
			return false
		var move := Vector2(
			float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
			float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
		).normalized()
		dash_direction = move if move != Vector2.ZERO else last_direction
		dash_remaining = DASH_DURATION
		dash_cooldown = DASH_COOLDOWN
		demo.invulnerability = maxf(demo.invulnerability, DASH_DURATION)
		return true
	func take_damage(amount: float) -> void:
		demo.hurt(amount)
	func _draw() -> void:
		var color := Color.CYAN if demo.invulnerability <= 0.0 else Color.WHITE
		draw_colored_polygon(PackedVector2Array([Vector2(0, -15), Vector2(12, 12), Vector2(0, 7), Vector2(-12, 12)]), color)
