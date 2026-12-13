class_name Stage
extends Node2D
## Estágio sequencial: ondas, escolhas de powerup, boss e recompensa.
##
## Os bosses e telas de escolha pertencem aos módulos Claude/GPT-Sol; o estágio
## apenas controla o fluxo e passa referências por sinais.

signal stage_started(stage_index: int, stage_name: String)
signal wave_changed(current: int, total: int)
signal boss_spawned(boss_name: String, max_health: float)
signal boss_health_changed(current: float, maximum: float)
signal boss_phase_changed(phase: int)
signal stage_cleared

const PLANET_TEXTURES: Array[Texture2D] = [
	preload("res://assets/art/stages/planet_1_sheet.png"),
	preload("res://assets/art/stages/planet_2_sheet.png"),
	preload("res://assets/art/stages/planet_3_sheet.png"),
	preload("res://assets/art/stages/planet_4_sheet.png"),
]
const PLANET_POSITIONS := [Vector2(165, 310), Vector2(1085, 240), Vector2(355, 520), Vector2(915, 495)]
const PLANET_SCALES := [1.05, 0.75, 0.55, 0.85]

const ENEMY_SCENES := {
	"drone": preload("res://scenes/enemies/Drone.tscn"),
	"turret": preload("res://scenes/enemies/Turret.tscn"),
	"collector": preload("res://scenes/enemies/CollectorGrunt.tscn"),
	"sentinel": preload("res://scenes/enemies/Sentinel.tscn"),
	"medusa": preload("res://scenes/enemies/Medusa.tscn"),
	"swarm": preload("res://scenes/enemies/Swarm.tscn"),
}
const StageTilesScript := preload("res://scripts/stages/stage_tiles.gd")
const StageObstaclesScript := preload("res://scripts/stages/stage_obstacles.gd")
const POWERUP_CHOICE_SCENE := preload("res://scenes/powerups/powerup_choice.tscn")
const WEAPON_REWARD_SCENE := preload("res://scenes/weapons/weapon_reward.tscn")
const LEGACY_CHOICE_SCENE := preload("res://scenes/ui/LegacyChoice.tscn")
const BOSS_SCENES := {
	1: preload("res://scenes/bosses/collector.tscn"),
	2: preload("res://scenes/bosses/tide_queen.tscn"),
	3: preload("res://scenes/bosses/periastro.tscn"),
}

const ENEMY_ARENA := Rect2(36.0, 86.0, 1208.0, 546.0)

const STAGE_DATA := {
	1: {
		"name": "Cinturão das Cinzas",
		"boss_name": "Coletor-Mãe",
		"boss_health": 1650.0,
		"boss_projectile_speed": 230.0,
		"boss_attack_recovery_scale": 0.88,
		"boss_sway_speed": 70.0,
		"backdrop": Color("070c15"),
		"accent": Color("ffb45c"),
		"powerup_choices": 2,
		"waves": [
			{"types": ["drone", "drone", "turret", "drone", "drone", "turret", "drone"], "interval": 0.28, "delay": 1.2},
			{"types": ["drone", "turret", "collector", "drone", "drone", "turret", "drone", "drone", "drone"], "interval": 0.26, "delay": 1.6},
			{"types": ["turret", "drone", "collector", "drone", "turret", "drone", "drone", "collector", "turret", "drone"], "interval": 0.24, "delay": 1.6},
		],
	},
	2: {
		"name": "Coroa de Vidro",
		"boss_name": "Rainha das Marés",
		"boss_health": 3100.0,
		"boss_projectile_speed": 300.0,
		"boss_attack_recovery_scale": 0.66,
		"boss_sway_speed": 120.0,
		"backdrop": Color("0b0718"),
		"accent": Color("9d7bff"),
		"powerup_choices": 2,
		"waves": [
			{"types": ["sentinel", "swarm", "swarm", "sentinel", "swarm", "swarm", "sentinel", "swarm"], "interval": 0.25, "delay": 1.2},
			{"types": ["medusa", "swarm", "sentinel", "swarm", "medusa", "swarm", "sentinel", "swarm", "medusa", "swarm"], "interval": 0.23, "delay": 1.6},
			{"types": ["sentinel", "medusa", "swarm", "swarm", "sentinel", "swarm", "swarm", "medusa", "sentinel", "swarm", "medusa", "swarm"], "interval": 0.22, "delay": 1.6},
		],
	},
	3: {
		"name": "Coração da Fornalha",
		"boss_name": "Guardião do Periastro",
		"boss_health": 5200.0,
		"boss_projectile_speed": 350.0,
		"boss_attack_recovery_scale": 0.50,
		"boss_sway_speed": 90.0,
		"backdrop": Color("170609"),
		"accent": Color("ff6a3d"),
		"powerup_choices": 0,
		"waves": [],
	},
}

@export var stage_index: int = 1
@export var boss_scene: PackedScene = null

@onready var _enemy_root: Node2D = $Enemies
@onready var _boss_root: Node2D = $BossRoot

var stage_name: String = ""
var _data: Dictionary = {}
var _player: Node2D = null
var _boss: Node2D = null
var _boss_scene_override: PackedScene = null
var _boss_started: bool = false
var _cleared: bool = false
var _active: bool = false
var _state: String = "idle"
var _wave_index: int = -1
var _wave_timer: float = 0.0
var _spawn_queue: Array[String] = []
var _spawn_index: int = 0
var _spawn_timer: float = 0.0
var _spawn_interval: float = 0.5
var _spawn_serial: int = 0
var _powerup_choices_used: int = 0
var _rng := RandomNumberGenerator.new()

var _stars: Array[Dictionary] = []
var _debris: Array[Dictionary] = []


func _ready() -> void:
	_data = STAGE_DATA.get(stage_index, STAGE_DATA[1])
	stage_name = String(_data.get("name", "Estágio"))
	_rng.seed = 7919 + stage_index * 131
	_generate_backdrop()
	_add_tile_walls()
	_add_planets()
	queue_redraw()


## Paredes de tiles e obstáculos móveis em volta e dentro da arena.
func _add_tile_walls() -> void:
	var walls := StageTilesScript.new()
	walls.name = "TileWalls"
	walls.stage_index = stage_index
	add_child(walls)
	# Primeiro filho: fica acima do fundo e abaixo dos inimigos e do chefe.
	move_child(walls, 0)
	# Obstáculos móveis com colisão (scripts/stages/stage_obstacles.gd).
	var obstacles := StageObstaclesScript.new()
	obstacles.name = "Obstacles"
	obstacles.stage_index = stage_index
	obstacles.boss_root = get_node_or_null("BossRoot")
	add_child(obstacles)
	move_child(obstacles, 1)


func _add_planets() -> void:
	for index in PLANET_TEXTURES.size():
		var planet := Sprite2D.new()
		planet.name = "Planet%d" % (index + 1)
		planet.texture = PLANET_TEXTURES[index]
		planet.hframes = 10
		planet.vframes = 6
		planet.position = PLANET_POSITIONS[index]
		planet.scale = Vector2.ONE * PLANET_SCALES[index]
		planet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		planet.modulate.a = 0.68
		add_child(planet)
		move_child(planet, index + 1)
		var animation := create_tween().set_loops()
		animation.tween_property(planet, "frame", 59, 4.72).from(0)


func start_stage(player: Node2D) -> void:
	if _active or _cleared:
		return
	_player = player
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node2D
	_active = true
	_spawn_serial = 0
	var waves: Array = _data.get("waves", [])
	if waves.is_empty():
		_state = "boss_delay"
		_wave_timer = 0.8
	else:
		_state = "wave_delay"
		_wave_index = -1
		_wave_timer = float(waves[0].get("delay", 1.2))
	stage_started.emit(stage_index, stage_name)


func stop_stage() -> void:
	_active = false
	_state = "stopped"
	_clear_enemy_projectiles()
	process_mode = Node.PROCESS_MODE_DISABLED


func set_boss_scene(scene: PackedScene) -> void:
	_boss_scene_override = scene


func _process(delta: float) -> void:
	if not _active:
		return

	match _state:
		"wave_delay":
			_wave_timer -= delta
			if _wave_timer <= 0.0:
				_begin_wave(_wave_index + 1)
		"spawning":
			_update_spawning(delta)
		"waiting_clear":
			if _enemy_root.get_child_count() == 0:
				_advance_after_clear()
		"boss_delay":
			_wave_timer -= delta
			if _wave_timer <= 0.0:
				_spawn_boss()
		"powerup", "reward", "boss", "done", "stopped":
			pass


func _begin_wave(index: int) -> void:
	var waves: Array = _data.get("waves", [])
	if index >= waves.size():
		_spawn_boss()
		return
	_wave_index = index
	var wave: Dictionary = waves[index]
	_spawn_queue.clear()
	for enemy_type in wave.get("types", []):
		_spawn_queue.append(String(enemy_type))
	_spawn_index = 0
	_spawn_timer = 0.0
	_spawn_interval = float(wave.get("interval", 0.45))
	_state = "spawning"
	wave_changed.emit(index + 1, waves.size())


func _update_spawning(delta: float) -> void:
	if _spawn_index < _spawn_queue.size():
		_spawn_timer -= delta
		if _spawn_timer <= 0.0:
			_spawn_enemy(_spawn_queue[_spawn_index])
			_spawn_index += 1
			_spawn_timer = _spawn_interval
		return
	_state = "waiting_clear"


func _advance_after_clear() -> void:
	var waves: Array = _data.get("waves", [])
	var has_next_wave := _wave_index + 1 < waves.size()
	if stage_index < 3 and _powerup_choices_used < int(_data.get("powerup_choices", 0)) and has_next_wave:
		_open_powerup_choice()
		return
	if has_next_wave:
		_state = "wave_delay"
		_wave_timer = 1.2
	else:
		_spawn_boss()


func _open_powerup_choice() -> void:
	_state = "powerup"
	if is_instance_valid(_player):
		_player.visible = false
	var screen = POWERUP_CHOICE_SCENE.instantiate()
	add_child(screen)
	screen.closed.connect(_on_powerup_closed)
	screen.call("open", _player)


func _on_powerup_closed(_choice: StringName) -> void:
	AudioManager.play_sfx("pickup", -6.0)
	_powerup_choices_used += 1
	if is_instance_valid(_player):
		_player.visible = true
	_state = "wave_delay"
	_wave_timer = 1.0


func _spawn_enemy(enemy_type: String) -> void:
	var scene: PackedScene = ENEMY_SCENES.get(enemy_type, null)
	if scene == null:
		push_warning("Tipo de inimigo desconhecido: %s" % enemy_type)
		return
	var enemy := scene.instantiate() as Node2D
	if enemy == null:
		return
	if enemy is EnemyBase:
		enemy.arena_rect = ENEMY_ARENA
	_enemy_root.add_child(enemy)

	var columns := 8
	var column := _spawn_serial % columns
	var row := int(_spawn_serial / columns) % 3
	var x := 130.0 + (1020.0 / float(columns - 1)) * float(column)
	x += _rng.randf_range(-28.0, 28.0)
	var y := 115.0 + 48.0 * float(row) + _rng.randf_range(-10.0, 10.0)
	enemy.global_position = Vector2(x, y)
	_spawn_serial += 1


func _spawn_boss() -> void:
	if _boss_started or _cleared:
		return
	_boss_started = true
	_state = "boss"

	var scene := _boss_scene_override
	if scene == null:
		scene = boss_scene
	if scene == null:
		scene = BOSS_SCENES.get(stage_index, null)
	if scene == null:
		push_error("Cena de chefe ausente no estágio %d." % stage_index)
		_complete_stage()
		return

	var instance := scene.instantiate() as Node2D
	if instance == null:
		push_error("A cena de chefe do estágio %d não é Node2D." % stage_index)
		_complete_stage()
		return

	instance.position = Vector2(640.0, 180.0)
	_set_optional_property(instance, "arena_rect", ENEMY_ARENA)
	_set_optional_property(instance, "max_health", float(_data.get("boss_health", 600.0)))
	_set_optional_property(instance, "projectile_speed", float(_data.get("boss_projectile_speed", 180.0)))
	_set_optional_property(instance, "attack_recovery_scale", float(_data.get("boss_attack_recovery_scale", 1.0)))
	_set_optional_property(instance, "sway_speed", float(_data.get("boss_sway_speed", 0.0)))
	if stage_index == 1:
		_set_optional_property(instance, "drone_scene", ENEMY_SCENES["drone"])
		_set_optional_property(instance, "attack_warning_duration", 1.1)
		_set_optional_property(instance, "summon_start_phase", 2)
		_set_optional_property(instance, "summon_interval", 11.0)
	elif stage_index == 2:
		_set_optional_property(instance, "swarm_scene", ENEMY_SCENES["swarm"])

	if instance.has_signal("health_changed"):
		instance.connect("health_changed", Callable(self, "_on_boss_health_changed"))
	if instance.has_signal("phase_changed"):
		instance.connect("phase_changed", Callable(self, "_on_boss_phase_changed"))
	if instance.has_signal("defeated"):
		instance.connect("defeated", Callable(self, "_on_boss_defeated"))
	if instance.has_signal("summon_requested"):
		instance.connect("summon_requested", Callable(self, "_on_boss_summon"))

	_boss_root.add_child(instance)
	_boss = instance

	var maximum := float(_data.get("boss_health", 600.0))
	var raw_maximum = instance.get("max_health")
	if raw_maximum != null:
		maximum = float(raw_maximum)
	boss_spawned.emit(String(_data.get("boss_name", "Chefe")), maximum)


func _on_boss_summon(scene: PackedScene, where: Vector2) -> void:
	if not _active or _cleared or scene == null:
		return
	var enemy := scene.instantiate() as Node2D
	if enemy == null:
		return
	if enemy is EnemyBase:
		enemy.arena_rect = ENEMY_ARENA
	_enemy_root.add_child(enemy)
	enemy.global_position = where


func _on_boss_health_changed(current: float, maximum: float) -> void:
	boss_health_changed.emit(current, maximum)


func _on_boss_phase_changed(phase: int) -> void:
	boss_phase_changed.emit(phase)


func _on_boss_defeated() -> void:
	if _cleared or _state == "reward" or _state == "legacy":
		return
	AudioManager.play_sfx("boss_death", -9.0, 0.0)
	if is_instance_valid(_boss):
		var effect := preload("res://scripts/weapons/weapon_fx.gd").new()
		effect.kind = effect.Kind.BURST
		effect.radius = 76.0
		effect.duration = 0.6
		_boss.get_parent().add_child(effect)
		effect.global_position = _boss.global_position
	if stage_index < 3:
		_state = "reward"
		if is_instance_valid(_player):
			_player.visible = false
		var screen = WEAPON_REWARD_SCENE.instantiate()
		add_child(screen)
		screen.closed.connect(_on_reward_closed)
		screen.call("open", _player)
	else:
		_open_legacy_choice()


func _on_reward_closed(_choice: StringName) -> void:
	AudioManager.play_sfx("pickup", -6.0)
	if is_instance_valid(_boss):
		_boss.queue_free()
	_boss = null
	_open_legacy_choice()


func _open_legacy_choice() -> void:
	_state = "legacy"
	if is_instance_valid(_player):
		_player.visible = false
	var screen = LEGACY_CHOICE_SCENE.instantiate()
	add_child(screen)
	screen.closed.connect(_on_legacy_closed)
	screen.call("open", _player)


func _on_legacy_closed(_choice: StringName) -> void:
	AudioManager.play_sfx("pickup", -4.0)
	if is_instance_valid(_player):
		_player.visible = true
	if is_instance_valid(_boss):
		_boss.queue_free()
	_boss = null
	_complete_stage()


func _complete_stage() -> void:
	if _cleared:
		return
	_cleared = true
	_active = false
	_state = "done"
	_clear_enemy_projectiles()
	stage_cleared.emit()


func _clear_enemy_projectiles() -> void:
	if not is_inside_tree():
		return
	for projectile in get_tree().get_nodes_in_group("enemy_projectiles"):
		if is_instance_valid(projectile):
			projectile.queue_free()


func _set_optional_property(target: Object, property_name: String, value: Variant) -> void:
	for info in target.get_property_list():
		if String(info.get("name", "")) == property_name:
			target.set(property_name, value)
			return


# --- Suporte a testes ---------------------------------------------------------

func debug_spawn_boss_now() -> void:
	if not _active or _cleared or _boss_started:
		return
	_state = "boss"
	_spawn_boss()


func debug_open_powerup_choice() -> void:
	if not _active or _cleared:
		return
	_open_powerup_choice()


func get_boss() -> Node2D:
	return _boss


func get_wave_index() -> int:
	return _wave_index


# --- Fundo placeholder --------------------------------------------------------

func _generate_backdrop() -> void:
	_stars.clear()
	_debris.clear()
	for _index in 90:
		_stars.append({
			"pos": Vector2(_rng.randf_range(0.0, 1280.0), _rng.randf_range(0.0, 720.0)),
			"radius": _rng.randf_range(0.6, 1.8),
			"alpha": _rng.randf_range(0.18, 0.7),
		})
	for _index in 24:
		_debris.append({
			"pos": Vector2(_rng.randf_range(30.0, 1250.0), _rng.randf_range(20.0, 700.0)),
			"size": Vector2(_rng.randf_range(16.0, 82.0), _rng.randf_range(5.0, 22.0)),
			"angle": _rng.randf_range(-1.2, 1.2),
		})


func _draw() -> void:
	var backdrop: Color = _data.get("backdrop", Color("070c15"))
	var accent: Color = _data.get("accent", Color("ffb45c"))

	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), backdrop)
	for star in _stars:
		draw_circle(star["pos"], star["radius"], Color(0.7, 0.82, 1.0, float(star["alpha"])))

	match stage_index:
		1:
			pass
		2:
			_draw_crown(accent)
		3:
			_draw_core(accent)
		_:
			pass

	draw_rect(Rect2(22.0, 72.0, 1236.0, 582.0), Color(accent.r, accent.g, accent.b, 0.30), false, 2.0)
	draw_line(Vector2(22.0, 80.0), Vector2(1258.0, 80.0), Color(accent.r, accent.g, accent.b, 0.08), 1.0)

func _draw_crown(accent: Color) -> void:
	for index in 7:
		var center := Vector2(140.0 + index * 170.0, 520.0 - fmod(index * 61.0, 180.0))
		var radius := 70.0 + fmod(index * 31.0, 60.0)
		draw_circle(center, radius, Color(0.35, 0.18, 0.7, 0.045))
		draw_arc(center, radius, 0.0, TAU, 36, Color(accent.r, accent.g, accent.b, 0.08), 2.0)
	for index in 4:
		var radius := 150.0 + index * 130.0
		draw_arc(Vector2(640.0, 720.0), radius, PI * 1.12, PI * 1.88, 40,
				Color(0.55, 0.78, 1.0, 0.08), 3.0)
	for debris in _debris:
		draw_circle(debris["pos"], 2.0, Color(accent.r, accent.g, accent.b, 0.28))


func _draw_core(accent: Color) -> void:
	var center := Vector2(640.0, 600.0)
	for index in range(6, 0, -1):
		draw_circle(center, 55.0 * float(index), Color(1.0, 0.25, 0.08, 0.018))
	for index in 9:
		var angle := TAU * float(index) / 9.0
		var end := center + Vector2(cos(angle), sin(angle)) * (260.0 + fmod(index * 37.0, 160.0))
		var control := center + Vector2(cos(angle * 1.7), sin(angle * 1.7)) * 180.0
		draw_polyline(PackedVector2Array([center, control, end]),
				Color(accent.r, accent.g, accent.b, 0.07), 2.0)
	draw_circle(center, 95.0, Color(1.0, 0.42, 0.12, 0.10))
	draw_arc(center, 112.0, 0.0, TAU, 48, Color(accent.r, accent.g, accent.b, 0.30), 3.0)
	draw_arc(center, 136.0, 0.0, TAU, 48, Color(accent.r, accent.g, accent.b, 0.12), 1.5)
