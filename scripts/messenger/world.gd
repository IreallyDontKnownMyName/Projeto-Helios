extends Node2D
## Formas chapadas substituíveis, em escala 640 x 360.
var storm := false


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("385650") if not storm else Color("15212e"))
	draw_rect(Rect2(0, 135, 640, 44), Color("4e5d60") if not storm else Color("29343d"))
	draw_rect(Rect2(295, 58, 46, 302), Color("4e5d60") if not storm else Color("29343d"))
	for x in range(20, 640, 44):
		draw_rect(Rect2(x, 156, 22, 2), Color("b0a66c"))
	for x in [36, 226, 462]:
		draw_rect(Rect2(x, 65, 130, 28), Color("253c43"))
		draw_rect(Rect2(x + 4, 69, 122, 20), Color("668288") if not storm else Color("384954"))
	draw_rect(Rect2(34, 210, 95, 5), Color("a2c9a4"))
	draw_rect(Rect2(422, 185, 110, 5), Color("a2c9a4"))
	if storm:
		for p in [Vector2(475, 90), Vector2(512, 90), Vector2(549, 90)]:
			draw_rect(Rect2(p, Vector2(10, 8)), Color("ffd974"))
