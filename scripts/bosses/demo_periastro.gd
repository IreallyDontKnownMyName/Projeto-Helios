extends Node2D
## Arena provisória para testar o chefe sem depender do jogador principal.
const BOSS_SCENE = preload("res://scenes/bosses/periastro.tscn")
const COLLECTOR_SCENE = preload("res://scenes/bosses/collector.tscn")
const QUEEN_SCENE = preload("res://scenes/bosses/tide_queen.tscn")
const MINION_SCENE = preload("res://scenes/bosses/demo_minion.tscn")
const ULTIMATE_SCRIPT = preload("res://scripts/bosses/ultimate.gd")
const ARENA = Rect2(0, 0, 1280, 720)
var boss
var pilot
var player_health: float = 100.0
var shot_timer: float = 0.0
var invulnerability: float = 0.0
var ended: bool = false
var status: String = ""
var shot_flash: float = 0.0
var shot_from := Vector2.ZERO
var shot_to := Vector2.ZERO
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

func _ready() -> void:
	_start()

func _start() -> void:
	ended = false
	status = ""
	player_health = 100.0
	shot_timer = 0.0
	invulnerability = 0.0
	pilot = DemoPilot.new()
	pilot.demo = self
	pilot.position = Vector2(640, 580)
	pilot.add_to_group("player")
	add_child(pilot)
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
	if ended:
		return
	invulnerability = maxf(0.0, invulnerability - delta)
	if shield_time > 0.0:
		shield_time = maxf(0.0, shield_time - delta)
		if shield_time == 0.0:
			player_shield = 0.0
	shot_flash = maxf(0.0, shot_flash - delta)
	effect_time = maxf(0.0, effect_time - delta)
	shot_timer -= delta
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and shot_timer <= 0.0:
		shot_timer = 0.12
		var direction: Vector2 = pilot.global_position.direction_to(get_global_mouse_position())
		shot_from = pilot.global_position
		shot_to = shot_from + direction * 1300.0
		shot_flash = 0.06
		# Acerto instantâneo provisório, bloqueado pelo primeiro alvo na linha.
		var nearest: Node2D = null
		var nearest_distance := INF
		var targets: Array[Node] = get_tree().get_nodes_in_group("enemies")
		for candidate in targets:
			if not candidate is Node2D or candidate.is_queued_for_deletion():
				continue
			var target: Vector2 = candidate.global_position - pilot.global_position
			var along := target.dot(direction)
			var radius := 40.0 if candidate == boss else 14.0
			if along > 0.0 and along < nearest_distance and absf(target.cross(direction)) < radius:
				nearest = candidate
				nearest_distance = along
		if nearest != null:
			nearest.call("take_damage", 12.0, pilot.global_position)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if choosing:
		match event.keycode:
			KEY_7:
				if boss_name != "Coletor-Mãe":
					_switch_boss(COLLECTOR_SCENE, "Coletor-Mãe")
			KEY_8:
				if boss_name != "Rainha das Marés":
					_switch_boss(QUEEN_SCENE, "Rainha das Marés")
			KEY_9:
				if boss_name != "Guardião":
					_switch_boss(BOSS_SCENE, "Guardião")
			KEY_4: starting_phase = 1
			KEY_5: starting_phase = 2
			KEY_6: starting_phase = 3 if boss_name == "Guardião" else 2
			KEY_1: _choose(&"pulse")
			KEY_2: _choose(&"beam")
			KEY_3: _choose(&"shield")
	elif ended and event.keycode == KEY_R:
		get_tree().reload_current_scene()
	elif not ended and event.keycode == KEY_Q:
		var targets: Array[Node] = get_tree().get_nodes_in_group("enemies")
		ultimate.activate(pilot.global_position, pilot.global_position.direction_to(get_global_mouse_position()), targets)
	elif not ended and event.keycode == KEY_SPACE:
		pilot.try_dash()

func hurt(amount: float) -> void:
	if ended or invulnerability > 0.0:
		return
	var absorbed := minf(player_shield, amount)
	player_shield -= absorbed
	if player_shield <= 0.0:
		shield_time = 0.0
	player_health = maxf(0.0, player_health - (amount - absorbed))
	invulnerability = 0.5
	if player_health <= 0.0:
		_end_encounter("DERROTA — pressione R para reiniciar")
	queue_redraw()

func _on_health_changed(current: float, maximum: float) -> void:
	boss_health = current
	boss_max = maximum

func _on_phase_changed(new_phase: int) -> void:
	phase = new_phase

func _on_defeated() -> void:
	_end_encounter("VITÓRIA — pressione R para reiniciar")

func _end_encounter(message: String) -> void:
	if ended:
		return
	ended = true
	status = message
	boss.set_process(false)
	for group_name in ["demo_minions", "enemy_projectiles"]:
		for node in get_tree().get_nodes_in_group(group_name):
			if is_ancestor_of(node):
				node.queue_free()
	shot_flash = 0.0
	effect_time = 0.0
	queue_redraw()

func _choose(id: StringName) -> void:
	if ultimate.choose(id):
		if starting_phase > 1:
			var target_ratio := 0.70 if starting_phase == 3 else (0.45 if boss_name == "Guardião" else 0.60)
			boss.take_damage(boss.max_health * target_ratio)
		choosing = false
		boss.set_process(true)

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

func _draw() -> void:
	draw_rect(ARENA, Color(0.035, 0.02, 0.07))
	if effect_time > 0.0:
		match effect_kind:
			&"pulse": draw_arc(effect_origin, 300.0, 0.0, TAU, 64, Color.CYAN, 8.0)
			&"beam": draw_line(effect_origin, effect_origin + effect_direction * 1500.0, Color.GOLD, 40.0)
			&"shield": draw_arc(effect_origin, 35.0, 0.0, TAU, 32, Color.CYAN, 6.0)
	if shot_flash > 0.0:
		draw_line(shot_from, shot_to, Color.CYAN, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(20, 30), "WASD/setas: mover | mouse: mirar | clique: atirar | Espaço: esquiva | R: reiniciar", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(20, 58), "Vida: %d  Escudo: %d (%.1fs)  Chefe: %d/%d  Fase: %d  Ultimate: %s (%.1fs) — Q" % [player_health, player_shield, shield_time, boss_health, boss_max, phase, ultimate.selected, ultimate.remaining], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(20, 85), "Esquiva: pronta" if pilot.dash_cooldown <= 0.0 else "Esquiva: %.1fs" % pilot.dash_cooldown, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	if choosing:
		draw_string(ThemeDB.fallback_font, Vector2(100, 330), "Escolha sua ultimate: 1 Pulso | 2 Raio Solar | 3 Escudo", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)
		draw_string(ThemeDB.fallback_font, Vector2(100, 370), "Pulso: área e limpa tiros | Raio: dano em linha | Escudo: proteção", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
		draw_string(ThemeDB.fallback_font, Vector2(100, 410), "Chefe: %s — 7 Coletor | 8 Rainha | 9 Guardião" % boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
		draw_string(ThemeDB.fallback_font, Vector2(100, 445), "Fase inicial: %d — 4: fase 1 | 5: fase 2 | 6: fase 3 (Guardião)" % starting_phase, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
	if not status.is_empty():
		draw_string(ThemeDB.fallback_font, Vector2(350, 360), status, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)

class DemoPilot extends Area2D:
	const DASH_DURATION := 0.16
	const DASH_COOLDOWN := 1.4
	const DASH_SPEED := 700.0
	var demo
	var last_direction := Vector2.UP
	var dash_direction := Vector2.UP
	var dash_remaining := 0.0
	var dash_cooldown := 0.0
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
		if demo.ended or demo.choosing:
			return
		dash_cooldown = maxf(0.0, dash_cooldown - delta)
		var move := Vector2(
			float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
			float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
		).normalized()
		if move != Vector2.ZERO and dash_remaining <= 0.0:
			last_direction = move
		if dash_remaining > 0.0:
			var dash_step := minf(delta, dash_remaining)
			position += dash_direction * DASH_SPEED * dash_step
			dash_remaining = maxf(0.0, dash_remaining - delta)
			position += move * 260.0 * (delta - dash_step)
		else:
			position += move * 260.0 * delta
		position.x = clampf(position.x, 16.0, 1264.0)
		position.y = clampf(position.y, 75.0, 704.0)
		queue_redraw()
	func try_dash() -> bool:
		if demo.ended or demo.choosing or dash_cooldown > 0.0:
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
		demo.hurt(amount * 10.0)
	func _draw() -> void:
		var color := Color.CYAN if demo.invulnerability <= 0.0 else Color.WHITE
		draw_colored_polygon(PackedVector2Array([Vector2(0, -15), Vector2(12, 12), Vector2(0, 7), Vector2(-12, 12)]), color)


