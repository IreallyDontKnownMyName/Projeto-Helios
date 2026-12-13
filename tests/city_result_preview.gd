extends Node

const CITY_SCENE := preload("res://scenes/city/CitySimulation.tscn")

func _ready() -> void:
	var city = CITY_SCENE.instantiate()
	add_child(city)
	await get_tree().process_frame
	for id in ["solar_trailer", "grid_hardening", "community_team"]:
		city.call("apply_measure", id)
	city.call("run_blackout_test")
	await get_tree().create_timer(3.0).timeout
	city.call("advance_to_resilience")
	for id in ["efficiency", "reuse", "community_storage"]:
		city.call("apply_measure", id)
	city.call("run_blackout_test")
