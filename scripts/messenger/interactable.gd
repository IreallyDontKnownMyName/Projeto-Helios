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
	elif kind == "quiz":
		color = Color("c2a2ff")
	elif kind == "route":
		color = Color("88dedc")
	if active:
		color = Color("62eea8")
	draw_circle(Vector2(0, 4), 12, Color(0.02, 0.06, 0.1, 0.65))
	draw_circle(Vector2.ZERO, 11, Color("142435"))
	draw_arc(Vector2.ZERO, 11, 0, TAU, 24, color, 1.5)
	if kind == "npc":
		draw_rect(Rect2(-4, -7, 8, 7), Color("f4d0a0"))
		draw_rect(Rect2(-6, 1, 12, 7), Color("455a83"))
	elif kind == "instrument":
		draw_line(Vector2(0, 0), Vector2(0, 6), color, 2)
		draw_arc(Vector2(0, -2), 5, -0.02, PI, 10, color, 2)
	elif kind == "route":
		draw_polyline(PackedVector2Array([Vector2(-6, 0), Vector2(5, 0), Vector2(0, -4)]), color, 2)
		draw_line(Vector2(5, 0), Vector2(0, 4), color, 2)
	elif kind == "quiz":
		draw_string(ThemeDB.fallback_font, Vector2(-3, 5), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, color)
	else:
		draw_rect(Rect2(-5, -5, 10, 10), color, false)
		draw_line(Vector2(-3, -1), Vector2(3, -1), color)
	if active:
		draw_circle(Vector2(8, -8), 3.5, color)
	if nearest:
		draw_arc(Vector2.ZERO, 15, 0, TAU, 24, Color("fff3b0"), 1.5)
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	draw_rect(Rect2(-width / 2 - 4, 15, width + 8, 13), Color(0.02, 0.07, 0.12, 0.91))
	draw_string(font, Vector2(-width / 2, 25), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("f5f4e7"))
