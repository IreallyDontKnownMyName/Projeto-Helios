extends Node
## Progresso permanente e configurações persistidas em user://.
##
## O arquivo pode estar ausente ou inválido; nesse caso o jogo continua com os
## valores padrão em vez de falhar.

signal permanent_changed
signal volumes_changed

const CATALOG := preload("res://scripts/powerups/powerup_catalog.gd")
const DEFAULT_PATH := "user://apagao_solar.cfg"
const PERMANENT_IDS: Array[String] = ["damage", "fire_rate", "speed", "shield", "recharge"]
const VOLUME_KEYS: Array[String] = ["master", "music", "sfx"]
const DEFAULT_VOLUMES := {
	"master": 0.8,
	"music": 0.45,
	"sfx": 0.75,
}
const MAX_PERMANENT_COUNT := 99

var save_path: String = DEFAULT_PATH
var permanent: Dictionary = {}
var volumes: Dictionary = {}
var best_score: int = 0
var best_kills: int = 0
var runs_played: int = 0
var runs_won: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_reset_defaults()
	load_data()


func _reset_defaults() -> void:
	permanent.clear()
	volumes = DEFAULT_VOLUMES.duplicate(true)
	best_score = 0
	best_kills = 0
	runs_played = 0
	runs_won = 0


func load_data() -> void:
	_reset_defaults()
	var config := ConfigFile.new()
	var error := config.load(save_path)
	if error != OK:
		if error != ERR_FILE_NOT_FOUND:
			push_warning("SaveData: falha ao ler %s (erro %d); usando padrões." % [save_path, error])
		return

	for id in PERMANENT_IDS:
		var raw = config.get_value("permanent", id, 0)
		if typeof(raw) == TYPE_INT or typeof(raw) == TYPE_FLOAT:
			var count := clampi(int(raw), 0, MAX_PERMANENT_COUNT)
			if count > 0:
				permanent[id] = count

	for key in VOLUME_KEYS:
		var raw = config.get_value("volumes", key, DEFAULT_VOLUMES[key])
		volumes[key] = clampf(float(raw), 0.0, 1.0) if (typeof(raw) == TYPE_INT or typeof(raw) == TYPE_FLOAT) else DEFAULT_VOLUMES[key]

	best_score = maxi(0, _safe_int(config.get_value("records", "best_score", 0)))
	best_kills = maxi(0, _safe_int(config.get_value("records", "best_kills", 0)))
	runs_played = maxi(0, _safe_int(config.get_value("records", "runs_played", 0)))
	runs_won = maxi(0, _safe_int(config.get_value("records", "runs_won", 0)))
	permanent_changed.emit()
	volumes_changed.emit()


func save_data() -> void:
	var config := ConfigFile.new()
	for id in PERMANENT_IDS:
		config.set_value("permanent", id, int(permanent.get(id, 0)))
	for key in VOLUME_KEYS:
		config.set_value("volumes", key, float(volumes.get(key, DEFAULT_VOLUMES[key])))
	config.set_value("records", "best_score", best_score)
	config.set_value("records", "best_kills", best_kills)
	config.set_value("records", "runs_played", runs_played)
	config.set_value("records", "runs_won", runs_won)
	var error := config.save(save_path)
	if error != OK:
		push_warning("SaveData: não foi possível gravar %s (erro %d)." % [save_path, error])


func add_permanent(id: StringName) -> bool:
	var key := String(id)
	if not PERMANENT_IDS.has(key):
		return false
	permanent[key] = mini(int(permanent.get(key, 0)) + 1, MAX_PERMANENT_COUNT)
	save_data()
	permanent_changed.emit()
	return true


func get_permanent_count(id: StringName) -> int:
	return int(permanent.get(String(id), 0))


func apply_to_player(player: Node) -> void:
	if player == null or not player.has_method("modify_stat"):
		return
	for id in PERMANENT_IDS:
		var count := int(permanent.get(id, 0))
		if count <= 0:
			continue
		var info: Dictionary = CATALOG.POWERUPS.get(StringName(id), {})
		var effects: Dictionary = info.get("effects", {})
		for stat in effects:
			player.call("modify_stat", stat, float(effects[stat]) * float(count))


func permanent_summary() -> PackedStringArray:
	var parts := PackedStringArray()
	for id in PERMANENT_IDS:
		var count := int(permanent.get(id, 0))
		if count <= 0:
			continue
		var info: Dictionary = CATALOG.POWERUPS.get(StringName(id), {})
		var display := String(info.get("name", id))
		parts.append(display if count == 1 else "%s ×%d" % [display, count])
	if parts.is_empty():
		return PackedStringArray(["Legado permanente: nenhum"])
	return PackedStringArray(["Legado permanente: " + ", ".join(parts)])


func reset_progress() -> void:
	permanent.clear()
	best_score = 0
	best_kills = 0
	runs_played = 0
	runs_won = 0
	save_data()
	permanent_changed.emit()


func record_run(victory: bool, score: int, kills: int) -> void:
	runs_played += 1
	if victory:
		runs_won += 1
	best_score = maxi(best_score, maxi(0, score))
	best_kills = maxi(best_kills, maxi(0, kills))
	save_data()


func get_volume(key: String) -> float:
	return clampf(float(volumes.get(key, DEFAULT_VOLUMES.get(key, 1.0))), 0.0, 1.0)


func set_volume(key: String, value: float) -> void:
	if not VOLUME_KEYS.has(key):
		return
	volumes[key] = clampf(value, 0.0, 1.0)
	save_data()
	volumes_changed.emit()


func use_test_path(path: String) -> void:
	save_path = path
	load_data()


func _safe_int(value: Variant) -> int:
	if typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT:
		return int(value)
	return 0
