extends Node
## Escuta o botão de pausa mesmo com a árvore pausada e delega ao Game.


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	var game := get_parent()
	if game != null and game.has_method("toggle_pause"):
		game.call("toggle_pause")
		get_viewport().set_input_as_handled()
