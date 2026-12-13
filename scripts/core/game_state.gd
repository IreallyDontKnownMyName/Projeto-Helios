extends Node
## Estado global leve da partida e registro dos controles.
##
## Autoload: GameState. Não desenha nada e não referencia cenas de UI para
## continuar utilizável em testes headless.

signal run_started
signal stage_changed(stage_index: int, stage_name: String)
signal run_finished(victory: bool)
signal score_changed(score: int, kills: int)

const TOTAL_STAGES := 3

var current_stage: int = 0
var current_stage_name: String = ""
var score: int = 0
var kills: int = 0
var run_active: bool = false
var ultimate_id: StringName = &"pulse"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_register_input_actions()


func reset_run() -> void:
	current_stage = 0
	current_stage_name = ""
	score = 0
	kills = 0
	run_active = true
	run_started.emit()
	score_changed.emit(score, kills)


func start_stage(stage_index: int, stage_name: String) -> void:
	current_stage = stage_index
	current_stage_name = stage_name
	stage_changed.emit(current_stage, current_stage_name)


func add_kill(points: int = 10) -> void:
	if not run_active:
		return
	kills += 1
	score += maxi(0, points)
	score_changed.emit(score, kills)


func finish_run(victory: bool) -> void:
	run_active = false
	run_finished.emit(victory)


func _register_input_actions() -> void:
	_register_keys("move_left", [KEY_A, KEY_LEFT])
	_register_keys("move_right", [KEY_D, KEY_RIGHT])
	_register_keys("move_up", [KEY_W, KEY_UP])
	_register_keys("move_down", [KEY_S, KEY_DOWN])
	_register_mouse("fire", MOUSE_BUTTON_LEFT)
	_register_keys("dash", [KEY_SPACE])
	_register_keys("ultimate", [KEY_Q])
	_register_keys("pause", [KEY_ESCAPE])
	_register_keys("restart", [KEY_R])


func _ensure_action(action: StringName) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.2)


func _register_keys(action: StringName, keys: Array) -> void:
	_ensure_action(action)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)


func _register_mouse(action: StringName, button: MouseButton) -> void:
	_ensure_action(action)
	var event := InputEventMouseButton.new()
	event.button_index = button
	InputMap.action_add_event(action, event)
