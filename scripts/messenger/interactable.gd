extends Node2D
## Um marcador reutilizado para pessoas, instrumentos e locais de alerta.
var item_id := ""
var label := ""
var kind := ""
var active := false
var nearest := false


func setup(id: String, display_name: String, item_kind: String, location: Vector2) -> void:
	item_id = id
	label = display_name
	kind = item_kind
	position = location
	queue_redraw()


func _draw() -> void:
	var color := Color("73d7f0")
	if kind == "npc":
		color = Color("ffd276")
	elif kind == "alert":
		color = Color("91d69d")
	if active:
		color = Color("62eea8")
	draw_rect(Rect2(-10, -9, 20, 18), Color("101a27"))
	draw_rect(Rect2(-9, -8, 18, 16), color)
	if kind == "npc":
		draw_rect(Rect2(-4, -7, 8, 7), Color("f4d0a0"))
		draw_rect(Rect2(-6, 1, 12, 7), Color("455a83"))
	elif kind == "instrument":
		draw_rect(Rect2(-2, -5, 4, 10), Color("183a50"))
		draw_rect(Rect2(-6, -8, 12, 3), Color("183a50"))
	else:
		draw_rect(Rect2(-5, -5, 10, 10), Color("24433b"))
		draw_rect(Rect2(-3, -3, 6, 2), color)
	if nearest:
		draw_rect(Rect2(-13, -12, 26, 24), Color("fff3b0"), false, 1)
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	draw_string(font, Vector2(-width / 2, 24), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("f5f4e7"))
