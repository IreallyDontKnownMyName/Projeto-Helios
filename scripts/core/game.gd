class_name SolarGame
extends Node
## Campanha de combate e transição para a simulação no presente.

const STAGE_SCENES: Array[PackedScene] = [
	preload("res://scenes/stages/Stage1.tscn"),
	preload("res://scenes/stages/Stage2.tscn"),
	preload("res://scenes/stages/Stage3.tscn"),
]
const STAGE_CLEAR_SCENE := preload("res://scenes/ui/StageClear.tscn")
const GAME_OVER_SCENE := preload("res://scenes/ui/GameOver.tscn")
const VICTORY_SCENE := preload("res://scenes/ui/Victory.tscn")
const ULTIMATE_SCRIPT := preload("res://scripts/bosses/ultimate.gd")
const EXTRACTION_PROMPT_SCENE := preload("res://scenes/city/ExtractionPrompt.tscn")
const INTRO := preload("res://scripts/ui/intro.gd")
const CITY_SCENE := preload("res://scenes/city/CitySimulation.tscn")
const SOLAR_BEAM_TEXTURE := preload("res://assets/art/projectiles/solar_beam.png")
const SOLAR_BEAM_WIDTH := 58.0

const MAIN_MENU_PATH := "res://scenes/ui/MainMenu.tscn"
const ULTIMATE_SELECT_PATH := "res://scenes/ui/UltimateSelect.tscn"
const GAME_PATH := "res://scenes/core/Game.tscn"

const PLAYER_START_POSITION := Vector2(640.0, 600.0)
const ULTIMATE_NAMES := {
	&"pulse": "Pulso Solar",
	&"beam": "Raio Solar",
	&"shield": "Escudo Solar",
}

@onready var stage_root: Node2D = $StageRoot
@onready var player: Player = $Player
@onready var hud: Control = $UI/HUD
@onready var pause_menu: Control = $UI/PauseMenu
@onready var overlay_root: Control = $UI/OverlayRoot
@onready var city_root: Control = $UI/CityRoot

var stage: Stage = null
var current_stage_index: int = 0
var state: String = "playing"
var city: Control = null
var _paused: bool = false
var _overlay: Control = null
var _ultimate: Node = null


func _ready() -> void:
	get_tree().paused = false
	GameState.reset_run()
	RunLoadout.reset()
	_connect_player()
	_connect_pause_menu()
	_setup_ultimate()
	SaveData.apply_to_player(player)
	GameState.score_changed.connect(_on_score_changed)
	_sync_hud()
	_load_stage(0)


func _exit_tree() -> void:
	get_tree().paused = false


func _setup_ultimate() -> void:
	_ultimate = ULTIMATE_SCRIPT.new()
	_ultimate.name = "Ultimate"
	add_child(_ultimate)
	var ultimate_id: StringName = GameState.ultimate_id
	if not ULTIMATE_NAMES.has(ultimate_id):
		ultimate_id = &"pulse"
		GameState.ultimate_id = ultimate_id
	_ultimate.call("choose", ultimate_id)
	_ultimate.connect("charge_changed", Callable(self, "_on_ultimate_charge_changed"))
	_ultimate.connect("shield_requested", Callable(self, "_on_ultimate_shield_requested"))
	_ultimate.connect("activated", Callable(self, "_on_ultimate_activated"))
	hud.call("set_ultimate", String(ULTIMATE_NAMES[ultimate_id]), 0.0,
			float(_ultimate.get("cooldown")))


func _connect_player() -> void:
	player.lives_changed.connect(_on_player_lives_changed)
	player.shield_changed.connect(_on_player_shield_changed)
	player.weapon_changed.connect(_on_player_weapon_changed)
	player.life_lost.connect(_on_player_life_lost)
	player.died.connect(_on_player_died)


func _connect_pause_menu() -> void:
	if pause_menu.has_signal("resume_requested"):
		pause_menu.connect("resume_requested", Callable(self, "_resume_game"))
	if pause_menu.has_signal("restart_requested"):
		pause_menu.connect("restart_requested", Callable(self, "_restart_game"))
	if pause_menu.has_signal("menu_requested"):
		pause_menu.connect("menu_requested", Callable(self, "_go_to_menu"))


func _sync_hud() -> void:
	hud.call("set_lives", player.get_lives(), player.get_max_lives())
	hud.call("set_shield", player.get_shield(), player.get_shield_max())
	hud.call("set_weapon", player.get_weapon_display_name())
	hud.call("set_score", GameState.score)
	hud.call("hide_boss")


func _load_stage(index: int) -> void:
	if index >= STAGE_SCENES.size():
		_show_victory()
		return

	_clear_overlay()
	state = "playing"
	_unpause()

	if is_instance_valid(stage):
		stage.queue_free()
		stage = null

	var instance_node := STAGE_SCENES[index].instantiate()
	var instance := instance_node as Stage
	if instance == null:
		push_error("A cena do estágio %d não é um Stage." % (index + 1))
		instance_node.queue_free()
		_show_game_over()
		return

	stage = instance
	current_stage_index = index
	stage_root.add_child(stage)
	stage.stage_started.connect(_on_stage_started)
	stage.wave_changed.connect(_on_wave_changed)
	stage.boss_spawned.connect(_on_boss_spawned)
	stage.boss_health_changed.connect(_on_boss_health_changed)
	stage.boss_phase_changed.connect(_on_boss_phase_changed)
	stage.stage_cleared.connect(_on_stage_cleared)

	player.global_position = PLAYER_START_POSITION
	player.visible = true
	player.set_controls_enabled(true)
	_sync_hud()
	stage.start_stage(player)


func _on_stage_started(stage_index: int, stage_name: String) -> void:
	GameState.start_stage(stage_index, stage_name)
	hud.call("set_stage", stage_index, stage_name)
	hud.call("show_banner", "Estágio %d — %s" % [stage_index, stage_name], 2.4)
	AudioManager.play_music("stage_%d" % stage_index)


func _on_wave_changed(current: int, total: int) -> void:
	hud.call("show_banner", "Onda %d de %d" % [current, total], 1.2)


func _on_boss_spawned(boss_name: String, max_health: float) -> void:
	hud.call("show_boss", boss_name, max_health)
	hud.call("show_banner", "Chefe: %s" % boss_name, 2.2)
	AudioManager.play_music("boss")
	AudioManager.play_sfx("boss_warning", -4.0, 0.0)


func _on_boss_health_changed(current: float, maximum: float) -> void:
	hud.call("update_boss", current, maximum)


func _on_boss_phase_changed(phase: int) -> void:
	hud.call("show_banner", "Fase %d" % phase, 1.4)
	AudioManager.play_sfx("boss_phase", -5.0, 0.0)


func _on_stage_cleared() -> void:
	if state != "playing":
		return
	state = "stage_clear"
	player.set_controls_enabled(false)
	if is_instance_valid(stage):
		stage.stop_stage()
	hud.call("hide_boss")
	AudioManager.stop_music()
	AudioManager.play_sfx("victory", -5.0, 0.0)

	if current_stage_index >= STAGE_SCENES.size() - 1:
		_show_extraction_prompt()
	else:
		_show_stage_clear()


func _show_stage_clear() -> void:
	var overlay := STAGE_CLEAR_SCENE.instantiate() as Control
	if overlay == null:
		_advance_stage()
		return
	_overlay = overlay
	if overlay.has_signal("continue_requested"):
		overlay.connect("continue_requested", Callable(self, "_advance_stage"))
	overlay_root.add_child(overlay)
	if overlay.has_method("setup"):
		overlay.call("setup", current_stage_index + 1, stage.stage_name if stage else "")


func _advance_stage() -> void:
	if state != "stage_clear":
		return
	_load_stage(current_stage_index + 1)


# --- Desfecho da Parte 2: extração e cidade ------------------------------------

func _show_extraction_prompt() -> void:
	state = "extraction"
	hud.visible = false
	_record_shooter_win()

	var prompt := EXTRACTION_PROMPT_SCENE.instantiate() as Control
	if prompt == null:
		_show_victory()
		return
	_overlay = prompt
	if prompt.has_signal("extraction_requested"):
		prompt.connect("extraction_requested", Callable(self, "_on_extraction_requested"))
	if prompt.has_signal("city_requested"):
		prompt.connect("city_requested", Callable(self, "_show_return_intro"))
	if prompt.has_signal("menu_requested"):
		prompt.connect("menu_requested", Callable(self, "_go_to_menu"))
	overlay_root.add_child(prompt)


func _on_extraction_requested() -> void:
	if state != "extraction":
		return
	state = "extraction_failed"
	AudioManager.play_sfx("boss_warning", -6.0, 0.0)


func _show_return_intro() -> void:
	if state != "extraction_failed":
		return
	state = "return_intro"
	_clear_overlay()
	var intro := INTRO.new()
	intro.cards = INTRO.RETURN
	intro.finish_label = "ENTRAR NA CIDADE"
	intro.finished.connect(_enter_city, CONNECT_ONE_SHOT)
	_overlay = intro
	overlay_root.add_child(intro)


func _enter_city() -> void:
	if state != "return_intro":
		return
	var screen := CITY_SCENE.instantiate() as Control
	if screen == null:
		_show_victory()
		return

	state = "city"
	player.hide()
	player.process_mode = Node.PROCESS_MODE_DISABLED
	_ultimate.process_mode = Node.PROCESS_MODE_DISABLED
	_clear_overlay()

	var lines := RunLoadout.describe(player)
	lines.append("Campanha: %d pontos · %d eliminações" % [GameState.score, GameState.kills])
	lines.append_array(SaveData.permanent_summary())
	if screen.has_method("setup_context"):
		screen.call("setup_context", lines)
	if screen.has_signal("menu_requested"):
		screen.connect("menu_requested", Callable(self, "_go_to_menu"))
	city = screen
	city_root.add_child(screen)


func get_city() -> Control:
	return city


func _show_game_over() -> void:
	state = "game_over"
	GameState.finish_run(false)
	SaveData.record_run(false, GameState.score, GameState.kills)
	AudioManager.stop_music()
	AudioManager.play_music("defeat")
	var overlay := GAME_OVER_SCENE.instantiate() as Control
	if overlay == null:
		return
	_overlay = overlay
	if overlay.has_signal("retry_requested"):
		overlay.connect("retry_requested", Callable(self, "_restart_game"))
	if overlay.has_signal("menu_requested"):
		overlay.connect("menu_requested", Callable(self, "_go_to_menu"))
	overlay_root.add_child(overlay)
	if overlay.has_method("setup"):
		overlay.call("setup", GameState.score, GameState.kills)


func _record_shooter_win() -> void:
	if GameState.run_active:
		GameState.finish_run(true)
		SaveData.record_run(true, GameState.score, GameState.kills)


func _show_victory() -> void:
	state = "victory"
	_record_shooter_win()
	AudioManager.stop_music()
	AudioManager.play_music("victory")
	var overlay := VICTORY_SCENE.instantiate() as Control
	if overlay == null:
		return
	_overlay = overlay
	if overlay.has_signal("retry_requested"):
		overlay.connect("retry_requested", Callable(self, "_restart_game"))
	if overlay.has_signal("menu_requested"):
		overlay.connect("menu_requested", Callable(self, "_go_to_menu"))
	overlay_root.add_child(overlay)
	if overlay.has_method("setup"):
		var lines := RunLoadout.describe(player)
		lines.append_array(SaveData.permanent_summary())
		overlay.call("setup", GameState.score, GameState.kills, lines)


func _on_player_lives_changed(current: int, maximum: int) -> void:
	hud.call("set_lives", current, maximum)


func _on_player_shield_changed(current: int, maximum: int) -> void:
	hud.call("set_shield", current, maximum)


func _on_player_weapon_changed(_weapon_id: String, display_name: String) -> void:
	hud.call("set_weapon", display_name)


func _on_player_life_lost(lives_left: int) -> void:
	hud.call("show_banner", "Vida perdida — restam %d" % lives_left, 1.8)


func _on_player_died() -> void:
	if state != "playing":
		return
	state = "game_over"
	player.set_controls_enabled(false)
	if is_instance_valid(stage):
		stage.stop_stage()
	hud.call("hide_boss")
	_show_game_over()


func _on_score_changed(score: int, _kills: int) -> void:
	hud.call("set_score", score)


# --- Ultimate -------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ultimate"):
		return
	if state != "playing" or _paused or get_tree().paused:
		return
	_activate_ultimate()
	get_viewport().set_input_as_handled()


func _activate_ultimate() -> void:
	if not is_instance_valid(_ultimate) or not player.is_alive():
		return
	var targets: Array[Node] = []
	for enemy in get_tree().get_nodes_in_group("enemies"):
		targets.append(enemy)
	_ultimate.call("activate", player.global_position, player.get_aim_direction(), targets)


func _on_ultimate_charge_changed(remaining: float, maximum: float) -> void:
	hud.call("update_ultimate", remaining, maximum)


func _on_ultimate_shield_requested(amount: float) -> void:
	player.grant_ultimate_shield(amount)


func _on_ultimate_activated(id: StringName, origin: Vector2, direction: Vector2) -> void:
	var name := String(ULTIMATE_NAMES.get(id, "Ultimate"))
	hud.call("show_banner", name + "!", 1.4)
	match id:
		&"beam":
			AudioManager.play_sfx("solar_beam", -8.0, 0.0)
			_show_solar_beam(origin, direction)
		&"shield":
			AudioManager.play_sfx("shield_on", -9.0, 0.0)
		_:
			AudioManager.play_sfx("ultimate", -3.0, 0.0)


func _show_solar_beam(origin: Vector2, direction: Vector2) -> void:
	var length := get_viewport().get_visible_rect().size.length()
	var beam := Sprite2D.new()
	beam.name = "SolarBeam"
	beam.texture = SOLAR_BEAM_TEXTURE
	beam.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	beam.z_index = 8
	beam.scale = Vector2(SOLAR_BEAM_WIDTH, length) / SOLAR_BEAM_TEXTURE.get_size()
	beam.rotation = direction.angle() - PI * 0.5
	add_child(beam)
	beam.global_position = origin + direction * length * 0.5
	var fade := beam.create_tween()
	fade.tween_property(beam, "modulate:a", 0.0, 0.28)
	fade.tween_callback(beam.queue_free)


# --- Pausa e navegação ----------------------------------------------------------

func toggle_pause() -> void:
	if state != "playing":
		return
	if _paused:
		_resume_game()
	elif get_tree().paused:
		return
	else:
		_pause_game()


func _pause_game() -> void:
	if _paused or get_tree().paused:
		return
	_paused = true
	if pause_menu.has_method("open"):
		pause_menu.call("open")
	get_tree().paused = true
	AudioManager.play_sfx("pause", -6.0, 0.0)


func _resume_game() -> void:
	if not _paused:
		return
	get_tree().paused = false
	_paused = false
	if pause_menu.has_method("close"):
		pause_menu.call("close")
	AudioManager.play_sfx("ui_click", -8.0)


func _unpause() -> void:
	get_tree().paused = false
	_paused = false
	if pause_menu.has_method("close"):
		pause_menu.call("close")


func _restart_game() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(ULTIMATE_SELECT_PATH)


func _go_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_PATH)


func _clear_overlay() -> void:
	if is_instance_valid(_overlay):
		_overlay.hide()
		_overlay.queue_free()
	_overlay = null


# --- Apoio a testes -------------------------------------------------------------

func get_stage() -> Stage:
	return stage


func get_overlay() -> Control:
	return _overlay


func get_ultimate() -> Node:
	return _ultimate
