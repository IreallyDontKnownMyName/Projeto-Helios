extends Node2D
## Somente locais importantes recebem ícone. Os demais aparecem no aviso de interação.
const PixelStyle := preload("res://scripts/messenger/pixel_style.gd")
var item_id := ""
var label := ""
var important := false
var active := false
var nearest := false


func setup(id: String, display_name: String, show_on_map: bool, location: Vector2) -> void:
	item_id = id
	label = display_name
	important = show_on_map
	position = location
	queue_redraw()


func _draw() -> void:
	if important:
		var color := PixelStyle.PIN.lightened(0.25) if nearest else PixelStyle.PIN
		PixelStyle.draw_pin(self, Vector2.ZERO, color)
