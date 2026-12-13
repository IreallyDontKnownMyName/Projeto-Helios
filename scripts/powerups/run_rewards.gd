class_name RunRewards
extends Node
## Gatilhos de escolha prontos para a campanha (powerups e recompensa de arma).
##
## Regras da demo (docs/DIRECAO_DE_JOGO.md): 2 escolhas de powerup durante cada
## um dos estágios 1 e 2, nenhuma no estágio 3; recompensa de arma depois dos
## bosses 1 e 2. As telas entram numa fila: nunca abrem duas ao mesmo tempo.
##
## Uso pelo estágio/campanha:
##   var rewards := RunRewards.new()
##   add_child(rewards)
##   rewards.setup(player)
##   rewards.reset_run()                        # ao iniciar ou reiniciar a expedição
##   rewards.report_progress(stage, ondas_vencidas / float(total_de_ondas))
##   rewards.boss_defeated(stage)               # no sinal defeated do boss
##   await rewards.wait_until_free()            # antes de começar o boss ou trocar de estágio

signal choice_opened(kind: StringName)
signal choice_finished(kind: StringName, choice: StringName)
## Emitido quando a fila esvazia depois de pelo menos uma escolha.
signal all_choices_finished

const POWERUP := &"powerup"
const WEAPON := &"weapon"
const PowerupChoiceScene := preload("res://scenes/powerups/powerup_choice.tscn")
const WeaponRewardScene := preload("res://scenes/weapons/weapon_reward.tscn")

## Em que fração do progresso das ondas cada escolha de powerup aparece, por estágio.
const DEFAULT_POWERUP_SCHEDULE := {
	1: [0.4, 0.8],
	2: [0.4, 0.8],
	3: [],
}
const DEFAULT_WEAPON_REWARD_STAGES: Array[int] = [1, 2]

var powerup_schedule: Dictionary = DEFAULT_POWERUP_SCHEDULE.duplicate(true)
var weapon_reward_stages: Array[int] = DEFAULT_WEAPON_REWARD_STAGES.duplicate()
var player: Node = null
## Onde as telas são adicionadas. Padrão: este nó.
var screen_parent: Node = null

var _queue: Array[StringName] = []
var _open_screen: Node = null
var _powerups_given := {}
var _rewarded_bosses := {}


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func setup(run_player: Node, parent: Node = null) -> void:
	player = run_player
	screen_parent = parent


## Zera a run: registro do debrief, contadores e qualquer tela pendente.
func reset_run() -> void:
	RunLoadout.reset()
	_powerups_given.clear()
	_rewarded_bosses.clear()
	_queue.clear()
	if _open_screen != null and is_instance_valid(_open_screen):
		_open_screen.queue_free()
		get_tree().paused = false
	_open_screen = null


## Informe o progresso das ondas do estágio (0.0 a 1.0). Cada limite atingido
## abre uma escolha de powerup, uma única vez por run.
func report_progress(stage: int, progress: float) -> void:
	var thresholds: Array = powerup_schedule.get(stage, [])
	var given: int = _powerups_given.get(stage, 0)
	while given < thresholds.size() and progress >= float(thresholds[given]):
		given += 1
		_powerups_given[stage] = given
		offer_powerup()


## Escolhas de powerup que ainda faltam no estágio (para forçar no fim, se quiser).
func remaining_powerups(stage: int) -> int:
	var thresholds: Array = powerup_schedule.get(stage, [])
	return thresholds.size() - int(_powerups_given.get(stage, 0))


## Chame no `defeated` do boss do estágio. Abre a recompensa de arma uma única vez.
func boss_defeated(stage: int) -> void:
	if stage in weapon_reward_stages and not _rewarded_bosses.has(stage):
		_rewarded_bosses[stage] = true
		offer_weapon_reward()


func offer_powerup() -> void:
	_enqueue(POWERUP)


func offer_weapon_reward() -> void:
	_enqueue(WEAPON)


func is_busy() -> bool:
	return _open_screen != null or not _queue.is_empty()


## Espera todas as escolhas pendentes terminarem (retorna na hora se não houver).
func wait_until_free() -> void:
	if is_busy():
		await all_choices_finished


func _enqueue(kind: StringName) -> void:
	if player == null or not is_instance_valid(player):
		push_error("RunRewards: chame setup(player) antes de oferecer escolhas.")
		return
	_queue.append(kind)
	if _open_screen == null:
		_open_next()


func _open_next() -> void:
	if _queue.is_empty():
		all_choices_finished.emit()
		return
	var kind: StringName = _queue.pop_front()
	var scene := (PowerupChoiceScene if kind == POWERUP else WeaponRewardScene).instantiate()
	_open_screen = scene
	(screen_parent if screen_parent != null and is_instance_valid(screen_parent) else self).add_child(scene)
	scene.closed.connect(_on_screen_closed.bind(kind), CONNECT_ONE_SHOT)
	scene.open(player)
	choice_opened.emit(kind)


func _on_screen_closed(choice: StringName, kind: StringName) -> void:
	_open_screen = null
	choice_finished.emit(kind, choice)
	_open_next()
