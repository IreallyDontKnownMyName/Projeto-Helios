class_name Stage
extends Node2D
## Estágio sequencial com ondas de inimigos comuns e um chefe placeholder.
##
## O fundo e a borda da arena são placeholders geométricos. A integração com
## chefes dos outros branches é feita por set_boss_scene()/export boss_scene.

signal stage_started(stage_index: int, stage_name: String)
signal wave_changed(current: int, total: int)
signal boss_spawned(boss_name: String, max_health: float)
signal boss_health_changed(current: float, maximum: float)
signal stage_cleared

const ENEMY_SCENES := {
	"drone": preload("res://scenes/enemies/Drone.tscn"),
	"turret": preload("res://scenes/enemies/Turret.tscn"),
	"dasher": preload("res://scenes/enemies/Dasher.tscn"),
	"spitter": preload("res://scenes/enemies/Spitter.tscn"),
	"elite": preload("res://scenes/enemies/Elite.tscn"),
}
const DEFAULT_BOSS_SCENE := preload("res://scenes/stages/PlaceholderBoss.tscn")

const STAGE_DATA := {
	1: {
		"name": "Cinturão das Cinzas",
		"boss_name": "Sentinela das Cinzas",
		"backdrop": Color("070c15"),
		"accent": Color("ffb45c"),
		"waves": [
			{"enemies": ["drone", "drone", "drone", "drone"], "interval": 0.55, "delay": 1.2},
			{"enemies": ["drone", "drone", "turret", "drone", "turret", "drone"], "interval": 0.45, "delay": 3.0},
			{"enemies": ["drone", "turret", "drone", "drone", "turret", "drone", "drone"], "interval": 0.40, "delay": 3.2},
		],
	},
	2: {
		"name": "Coroa de Vidro",
		"boss_name": "Guardião da Coroa",
		"backdrop": Color("0b0718"),
		"accent": Color("9d7bff"),
		"waves": [
			{"enemies": ["drone", "dasher", "drone", "dasher", "drone", "drone"], "interval": 0.45, "delay": 1.2},
			{"enemies": ["turret", "spitter", "turret", "spitter", "spitter", "spitter"], "interval": 0.50, "delay": 3.0},
			{"enemies": ["drone", "dasher", "spitter", "drone", "dasher", "spitter", "drone", "drone"], "interval": 0.38, "delay": 3.2},
			{"enemies": ["elite", "turret", "turret"], "interval": 0.70, "delay": 3.2},
		],
	},
	3: {
		"name": "Coração da Fornalha",
		"boss_name": "Eco do Periastro",
		"backdrop": Color("170609"),
		"accent": Color("ff6a3d"),
		"waves": [
			{"enemies": ["drone", "dasher", "drone", "dasher", "drone", "dasher", "drone", "drone"], "interval": 0.38, "delay": 1.2},
			{"enemies": ["spitter", "turret", "spitter", "spitter", "turret", "spitter"], "interval": 0.45, "delay": 3.0},
			{"enemies": ["elite", "drone", "drone", "elite", "drone", "drone"], "interval": 0.55, "delay": 3.2},
			{"enemies": ["elite", "dasher", "spitter", "elite", "dasher", "spitter"], "interval": 0.50, "delay": 3.2},
		],
	},
}

@export var stage_index: int = 1
@export var boss_scene: PackedScene = null

@onready var _enemy_root: Node2D = $Enemies
@onready var _boss_root: Node2D = $BossRoot

var stage_name: String = ""
var _data: Dictionary = {}
var _player: Node2D = null
var _boss_scene_override: PackedScene = null
var _boss: Node = null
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
var _rng := RandomNumberGenerator.new()

var _stars: Array[Dictionary] = []
var _debris: Array[Dictionary] = []


func _ready() -> void:
	_data = STAGE_DATA.get(stage_index, STAGE_DATA[1])
	stage_name = String(_data.get("name", "Estágio"))
	_rng.seed = 7919 + stage_index * 131
	_generate_backdrop()
	queue_redraw()


func start_stage(player: Node2D) -> void:
	if _active or _cleared:
		return
	_player = player
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node2D
	_active = true
	_state = "wave_delay"
	_wave_index = -1
	_wave_timer = float(_data["waves"][0].get("delay", 1.0)) if not _data["waves"].is_empty() else 0.0
	_spawn_serial = 0
	stage_started.emit(stage_index, stage_name)


func stop_stage() -> void:
	_active = false
	_state = "stopped"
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
				_spawn_boss()
		"boss", "done", "stopped":
			pass


func _begin_wave(index: int) -> void:
	var waves: Array = _data["waves"]
	if index >= waves.size():
		_state = "waiting_clear"
		return

	_wave_index = index
	var wave: Dictionary = waves[index]
	_spawn_queue.clear()
	for enemy_type in wave.get("enemies", []):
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

	var waves: Array = _data["waves"]
	if _wave_index + 1 < waves.size():
		_state = "wave_delay"
		_wave_timer = float(waves[_wave_index + 1].get("delay", 2.5))
	else:
		_state = "waiting_clear"


func _spawn_enemy(enemy_type: String) -> void:
	var scene: PackedScene = ENEMY_SCENES.get(enemy_type, null)
	if scene == null:
		push_warning("Tipo de inimigo desconhecido: %s" % enemy_type)
		return

	var enemy := scene.instantiate() as Node2D
	if enemy == null:
		return
	_enemy_root.add_child(enemy)

	var columns := 8
	var column := _spawn_serial % columns
	var row := int(_spawn_serial / columns) % 3
	var x := 130.0 + (1020.0 / float(columns - 1)) * float(column)
	x += _rng.randf_range(-28.0, 28.0)
	var y := 115.0 + 48.0 * float(row) + _rng.randf_range(-12.0, 12.0)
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
		scene = DEFAULT_BOSS_SCENE

	var instance := scene.instantiate()
	if instance == null:
		push_error("Não foi possível instanciar a cena de chefe do estágio %d." % stage_index)
		_complete_stage()
		return

	_set_optional_property(instance, "player", _player)
	_set_optional_property(instance, "stage_index", stage_index)
	_set_optional_property(instance, "display_name", String(_data.get("boss_name", "Chefe")))
	_set_optional_property(instance, "accent_color", _data.get("accent", Color("ff7a59")))
	if instance.has_method("setup_boss"):
		instance.call("setup_boss", _player, stage_index)
	if instance.has_signal("health_changed"):
		instance.connect("health_changed", Callable(self, "_on_boss_health_changed"))
	if instance.has_signal("defeated"):
		instance.connect("defeated", Callable(self, "_on_boss_defeated"))

	_boss_root.add_child(instance)
	_boss = instance

	var maximum := 500.0
	var raw_maximum = instance.get("max_health")
	if raw_maximum != null:
		maximum = float(raw_maximum)
	boss_spawned.emit(String(_data.get("boss_name", "Chefe")), maximum)


func _on_boss_health_changed(current: float, maximum: float) -> void:
	boss_health_changed.emit(current, maximum)


func _set_optional_property(target: Object, property_name: String, value: Variant) -> void:
	for info in target.get_property_list():
		if String(info.get("name", "")) == property_name:
			target.set(property_name, value)
			return


func _on_boss_defeated() -> void:
	_complete_stage()


func _complete_stage() -> void:
	if _cleared:
		return
	_cleared = true
	_active = false
	_state = "done"
	stage_cleared.emit()


# --- Suporte a testes automatizados --------------------------------------------

func debug_spawn_boss_now() -> void:
	if not _active or _cleared or _boss_started:
		return
	_spawn_boss()


func get_boss() -> Node:
	return _boss


func get_wave_index() -> int:
	return _wave_index


# --- Fundo placeholder ----------------------------------------------------------

func _generate_backdrop() -> void:
	_stars.clear()
	_debris.clear()
	for index in 90:
		_stars.append({
			"pos": Vector2(_rng.randf_range(0.0, 1280.0), _rng.randf_range(0.0, 720.0)),
			"radius": _rng.randf_range(0.6, 1.8),
			"alpha": _rng.randf_range(0.18, 0.7),
		})
	for index in 24:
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
		var star_color := Color(0.7, 0.82, 1.0, float(star["alpha"]))
		draw_circle(star["pos"], star["radius"], star_color)

	match stage_index:
		1:
			_draw_belt(accent)
		2:
			_draw_crown(accent)
		3:
			_draw_core(accent)
		_:
			_draw_belt(accent)

	draw_rect(Rect2(22.0, 72.0, 1236.0, 582.0), Color(accent.r, accent.g, accent.b, 0.30), false, 2.0)
	draw_line(Vector2(22.0, 80.0), Vector2(1258.0, 80.0), Color(accent.r, accent.g, accent.b, 0.08), 1.0)


func _draw_belt(accent: Color) -> void:
	for debris in _debris:
		var size: Vector2 = debris["size"]
		var angle: float = debris["angle"]
		draw_set_transform(debris["pos"], angle, Vector2.ONE)
		var color := Color(0.32, 0.3, 0.3, 0.35)
		draw_rect(Rect2(-size * 0.5, size), color)
		draw_line(Vector2(-size.x * 0.5, 0.0), Vector2(size.x * 0.5, 0.0),
				Color(0.75, 0.62, 0.42, 0.22), 1.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	for index in 5:
		var center := Vector2(180.0 + index * 235.0, 120.0 + fmod(index * 97.0, 120.0))
		draw_arc(center, 42.0 + index * 6.0, 0.2, 2.7, 24,
				Color(accent.r, accent.g, accent.b, 0.05), 8.0)


func _draw_crown(accent: Color) -> void:
	for index in 7:
		var center := Vector2(140.0 + index * 170.0, 520.0 - fmod(index * 61.0, 180.0))
		var radius := 70.0 + fmod(index * 31.0, 60.0)
		draw_circle(center, radius, Color(0.35, 0.18, 0.7, 0.045))
		draw_arc(center, radius, 0.0, TAU, 36, Color(accent.r, accent.g, accent.b, 0.08), 2.0)

	for index in 4:
		var y := 150.0 + index * 130.0
		draw_arc(Vector2(640.0, 720.0), y, PI * 1.12, PI * 1.88, 40,
				Color(0.55, 0.78, 1.0, 0.08), 3.0)

	for debris in _debris:
		var pos: Vector2 = debris["pos"]
		draw_circle(pos, 2.0, Color(accent.r, accent.g, accent.b, 0.28))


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
