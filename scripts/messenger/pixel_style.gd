extends RefCounted

const SOURCE_FONT := preload("res://assets/fonts/PressStart2P-Regular.ttf")
const TEXT_SIZE := 8
const INK := Color("102135")
const GOLD := Color("ffd477")
const TEAL := Color("83ded6")
const PIN := Color("ff364f")

static var _font: FontFile


static func font() -> FontFile:
	if _font == null:
		_font = SOURCE_FONT.duplicate() as FontFile
		_font.multichannel_signed_distance_field = false
		_font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		_font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		_font.oversampling = 1.0
	return _font


static func draw_pin(canvas: CanvasItem, origin: Vector2, color: Color) -> void:
	var pos := origin.round()
	# Cada faixa ocupa pixels inteiros do mapa e forma a silhueta da marca.
	canvas.draw_rect(Rect2(pos + Vector2(-4, -13), Vector2(9, 11)), INK)
	canvas.draw_rect(Rect2(pos + Vector2(-5, -11), Vector2(11, 7)), INK)
	canvas.draw_rect(Rect2(pos + Vector2(-2, -3), Vector2(5, 3)), INK)
	canvas.draw_rect(Rect2(pos + Vector2(-3, -12), Vector2(7, 8)), color)
	canvas.draw_rect(Rect2(pos + Vector2(-4, -10), Vector2(9, 4)), color)
	canvas.draw_rect(Rect2(pos + Vector2(-2, -4), Vector2(5, 2)), color)
	canvas.draw_rect(Rect2(pos + Vector2(0, -2), Vector2(1, 1)), color)
	canvas.draw_rect(Rect2(pos + Vector2(-1, -10), Vector2(3, 3)), INK)
	canvas.draw_rect(Rect2(pos + Vector2(-1, 1), Vector2(3, 1)), color)
	canvas.draw_rect(Rect2(pos + Vector2(-2, 2), Vector2(5, 2)), color)
	canvas.draw_rect(Rect2(pos + Vector2(-1, 4), Vector2(3, 1)), color)


static func style_button(button: Button) -> void:
	button.add_theme_font_override("font", font())
	button.add_theme_font_size_override("font_size", TEXT_SIZE)
	button.add_theme_color_override("font_color", Color("e6f0ee"))
	button.add_theme_color_override("font_focus_color", GOLD)
	button.add_theme_color_override("font_hover_color", GOLD)
	button.add_theme_stylebox_override("normal", _box(INK, Color("466272")))
	button.add_theme_stylebox_override("hover", _box(Color("244b53"), TEAL))
	button.add_theme_stylebox_override("pressed", _box(Color("294b53"), GOLD))
	var focus := _box(Color.TRANSPARENT, GOLD)
	focus.draw_center = false
	button.add_theme_stylebox_override("focus", focus)


static func _box(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	style.anti_aliasing = false
	return style
