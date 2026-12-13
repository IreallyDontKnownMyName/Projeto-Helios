extends Node
## Estado único das missões. Cada objeto só conta uma vez.
signal changed
signal storm_ready

var started := {"detect": false, "communicate": false, "prevent": false}
var done := {"detect": false, "communicate": false, "prevent": false}
var instruments := {}
var alerts := {}
var energy := {}

const ESSENTIAL := ["hospital", "water", "comms"]


func start_mission(id: String) -> void:
	if started.has(id) and not started[id]:
		started[id] = true
		changed.emit()


func activate_instrument(id: String) -> bool:
	if not started.detect or done.detect or instruments.has(id):
		return false
	instruments[id] = true
	if instruments.size() == 3:
		_complete("detect")
	else:
		changed.emit()
	return true


func distribute_alert(id: String) -> bool:
	if not started.communicate or done.communicate or alerts.has(id):
		return false
	alerts[id] = true
	if alerts.size() == 3:
		_complete("communicate")
	else:
		changed.emit()
	return true


func toggle_energy(id: String) -> bool:
	if done.prevent:
		return false
	if energy.has(id):
		energy.erase(id)
	elif energy.size() < 3:
		energy[id] = true
	else:
		return false
	changed.emit()
	return true


func validate_energy() -> bool:
	if not started.prevent or done.prevent or energy.size() != 3:
		return false
	for id in ESSENTIAL:
		if not energy.has(id):
			return false
	_complete("prevent")
	return true


func preparation() -> int:
	var completed := 0
	for id in done:
		if done[id]:
			completed += 1
	return roundi(completed * 100.0 / 3.0)


func _complete(id: String) -> void:
	if done[id]:
		return
	done[id] = true
	changed.emit()
	if preparation() == 100:
		storm_ready.emit()
