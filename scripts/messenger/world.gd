extends Node2D
## Cenários provisórios desenhados na grade da cidade.

const PALETTES := {
	"plaza": ["24474a", "3e6762", "73c8ae"],
	"observatory": ["162d47", "2a4663", "9dc5ff"],
	"district": ["422f43", "634c5a", "ffc784"],
	"station": ["303b35", "48564a", "e2d485"],
}
var area := "plaza"
var storm := false


func _draw() -> void:
	var palette: Array = PALETTES[area]
	var ground := Color(palette[0])
	var pavement := Color(palette[1])
	var accent := Color(palette[2])
	if storm:
		ground = ground.darkened(0.56)
		pavement = pavement.darkened(0.48)
	draw_rect(Rect2(0, 0, 640, 360), ground)
	for y in range(58, 360, 16):
		for x in range(0, 640, 16):
			if (x * 7 + y * 11) % 19 < 6:
				draw_rect(Rect2(x, y, 15, 15), Color(0, 0, 0, 0.075))
	_road(Rect2(0, 270, 640, 30), pavement, false)
	_road(Rect2(301, 83, 38, 277), pavement, true)
	match area:
		"plaza":
			_building(Rect2(34, 71, 137, 40), accent, 1)
			_building(Rect2(244, 70, 134, 38), accent, 1)
			_building(Rect2(465, 70, 124, 40), accent, 1)
			draw_rect(Rect2(190, 165, 260, 88), pavement)
			_fountain(Vector2(320, 176), accent)
			for pos in [Vector2(118, 168), Vector2(160, 229), Vector2(478, 166), Vector2(512, 225), Vector2(232, 312), Vector2(400, 312)]:
				_tree(pos, accent.darkened(0.42))
		"observatory":
			_building(Rect2(200, 71, 151, 36), accent, 2)
			_building(Rect2(34, 96, 125, 46), accent, 0)
			_building(Rect2(449, 105, 132, 42), accent, 2)
			for pos in [Vector2(110, 172), Vector2(260, 238), Vector2(420, 172)]:
				_dish(pos, accent)
			for i in 4:
				draw_arc(Vector2(236, 230), 65.0 + i * 20.0, PI * 0.08, PI * 0.97, 24, Color(accent, 0.15), 1)
		"district":
			_building(Rect2(102, 90, 154, 60), accent, 1)
			_building(Rect2(376, 91, 90, 54), accent, 0)
			_building(Rect2(477, 97, 74, 50), accent, 0)
			_building(Rect2(449, 187, 120, 48), accent, 2)
			_dish(Vector2(528, 198), accent)
			for pos in [Vector2(59, 153), Vector2(103, 214), Vector2(236, 229), Vector2(408, 230), Vector2(568, 255), Vector2(185, 326)]:
				_tree(pos, Color("609b7d"))
		"station":
			_building(Rect2(51, 120, 142, 58), Color("8af1c3"), 1, true)
			_building(Rect2(236, 141, 174, 58), accent, 2, true)
			_building(Rect2(435, 183, 132, 51), accent, 0, true)
			_fountain(Vector2(287, 324), Color("6dc2eb"))
			for i in 4:
				var x := 420.0 + i * 36
				draw_line(Vector2(x, 116), Vector2(x + 36, 116), Color("131f2a"), 2)
				draw_line(Vector2(x, 102), Vector2(x, 132), Color("8e9586"), 2)
				draw_rect(Rect2(x - 5, 100, 10, 4), accent)
	draw_rect(Rect2(0, 58, 640, 302), Color(0.01, 0.025, 0.07, 0.22 if storm else 0.0))


func _road(rect: Rect2, color: Color, vertical: bool) -> void:
	draw_rect(rect.grow(3), Color("182c39"))
	draw_rect(rect, color)
	var length := rect.size.y if vertical else rect.size.x
	for i in range(8, int(length) - 12, 24):
		var offset := Vector2(rect.size.x * 0.5, i) if vertical else Vector2(i, rect.size.y * 0.5)
		var stripe := Vector2(1, 12) if vertical else Vector2(12, 1)
		draw_rect(Rect2(rect.position + offset, stripe), Color(0.92, 0.79, 0.47, 0.46))


func _building(rect: Rect2, accent: Color, roof_kind: int, essential := false) -> void:
	draw_rect(Rect2(rect.position + Vector2(5, 8), rect.size), Color(0.03, 0.08, 0.13, 0.6))
	draw_rect(rect, Color("111d2a"))
	draw_rect(Rect2(rect.position + Vector2(2, 2), rect.size - Vector2(4, 12)), accent.darkened(0.59 if storm else 0.38))
	draw_rect(Rect2(rect.position + Vector2(6, 5), Vector2(rect.size.x - 12, 2)), Color(accent, 0.55))
	match roof_kind:
		0:
			draw_line(rect.position + Vector2(rect.size.x * 0.5, 8), rect.position + Vector2(rect.size.x * 0.5, rect.size.y - 13), accent.darkened(0.61), 3)
		1:
			draw_rect(Rect2(rect.get_center() - Vector2(14, 12), Vector2(28, 14)), Color(accent.darkened(0.63)))
		2:
			for x in range(9, int(rect.size.x) - 20, 23):
				draw_rect(Rect2(rect.position + Vector2(x, 10), Vector2(16, 10)), Color("263e55"))
	for x in range(8, int(rect.size.x) - 10, 16):
		var light := Color("ffe198") if not storm or essential else Color("24303c")
		draw_rect(Rect2(rect.position + Vector2(x, rect.size.y - 8), Vector2(8, 4)), light)


func _fountain(pos: Vector2, accent: Color) -> void:
	draw_circle(pos + Vector2(3, 4), 22, Color(0.02, 0.08, 0.12, 0.5))
	draw_circle(pos, 21, accent.darkened(0.48))
	draw_circle(pos, 17, Color("22526d"))
	draw_arc(pos, 13, -0.5, PI + 0.5, 20, Color(accent, 0.55), 2)
	draw_circle(pos, 4, accent)


func _tree(pos: Vector2, leaf: Color) -> void:
	draw_circle(pos + Vector2(4, 6), 13, Color(0.04, 0.08, 0.11, 0.42))
	draw_rect(Rect2(pos + Vector2(-2, 3), Vector2(4, 12)), Color("463d37"))
	draw_circle(pos, 11, leaf.darkened(0.25))
	draw_circle(pos + Vector2(-3, -3), 8, leaf)
	draw_circle(pos + Vector2(-5, -6), 3, leaf.lightened(0.12))


func _dish(pos: Vector2, accent: Color) -> void:
	draw_circle(pos + Vector2(3, 4), 16, Color("131d30"))
	draw_circle(pos, 14, accent.darkened(0.62))
	draw_arc(pos, 11, -0.4, PI * 1.2, 20, accent, 2)
	draw_line(pos, pos + Vector2(7, -9), accent, 2)
