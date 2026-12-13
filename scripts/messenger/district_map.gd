extends Control

const PixelStyle := preload("res://scripts/messenger/pixel_style.gd")
const PLAYER_PORTRAIT := preload("res://assets/art/player/messenger_map_portrait.jpg")
const PORTRAIT_CROP := Rect2(24, 11, 14, 12)
const POINTS := {
	"observatory": Vector2(25, 41), "plaza": Vector2(73, 41),
	"district": Vector2(121, 41), "station": Vector2(73, 75),
}
const LABELS := {"observatory": "OBS.", "plaza": "CENT.", "district": "BAIR.", "station": "REDE"}
const ACCENT := Color("85e0db")
var _area := "plaza"
var _player_position := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func set_area(area: String) -> void:
	_area = area
	queue_redraw()


func set_player_position(value: Vector2) -> void:
	if _player_position != value:
		_player_position = value
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.08, 0.13, 0.95))
	draw_rect(Rect2(Vector2.ZERO, size), Color("3c737c"), false)
	var font := PixelStyle.font()
	draw_string(font, Vector2(9, 15), "MAPA DA CIDADE", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelStyle.TEXT_SIZE, ACCENT)
	var center: Vector2 = POINTS.plaza
	for id in POINTS:
		if id != "plaza":
			draw_line(center, POINTS[id], Color("476577"), 2)
	for id in POINTS:
		var point: Vector2 = POINTS[id]
		var selected: bool = id == _area
		draw_rect(Rect2(point - Vector2(15, 8), Vector2(30, 16)), Color("255459") if selected else Color("132f42"))
		draw_rect(Rect2(point - Vector2(15, 8), Vector2(30, 16)), ACCENT if selected else Color("55748a"), false)
		draw_string(font, point + Vector2(-21, 19), LABELS[id], HORIZONTAL_ALIGNMENT_CENTER, 42, PixelStyle.TEXT_SIZE, Color("dae6ef"))
		if selected:
			var local_offset := (_player_position / Vector2(640, 360) - Vector2(0.5, 0.5)) * Vector2(14, 2)
			var portrait := Rect2((point + local_offset).round() - PORTRAIT_CROP.size * 0.5, PORTRAIT_CROP.size)
			draw_rect(portrait.grow(1), PixelStyle.INK)
			draw_texture_rect_region(PLAYER_PORTRAIT, portrait, PORTRAIT_CROP)
