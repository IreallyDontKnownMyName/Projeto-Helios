extends Node2D
## Paredes de tiles em volta da arena, com a arte de assets/tiles.
##
## Desenha só fora da arena, então o fundo do estágio continua visível no
## meio. É apenas visual: a arena e a colisão continuam definidas pelo
## arena_rect do Player e dos chefes.

const TILE := 64.0
const SCREEN := Rect2(0.0, 0.0, 1280.0, 720.0)
## Mesma moldura que stage.gd desenha.
const ARENA := Rect2(22.0, 72.0, 1236.0, 582.0)
const PREFIX := {1: "cinturao", 2: "coroa", 3: "fornalha"}
## Obstáculos decorativos sobre a parede de baixo (posição x do centro).
const OBSTACLE_X: Array[float] = [150.0, 470.0, 820.0, 1130.0]

var stage_index := 1

var _wall_1: Texture2D
var _wall_2: Texture2D
var _border := {}
var _obstacle: Texture2D
var _bands: Array[Rect2] = []


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var prefix: String = PREFIX.get(stage_index, PREFIX[1])
	_wall_1 = _load(prefix, "parede_1")
	_wall_2 = _load(prefix, "parede_2")
	for side in ["cima", "baixo", "esq", "dir"]:
		_border[side] = _load(prefix, "borda_" + side)
	_obstacle = _load(prefix, "obstaculo")
	_bands = [
		Rect2(SCREEN.position, Vector2(SCREEN.size.x, ARENA.position.y)),
		Rect2(0.0, ARENA.end.y, SCREEN.size.x, SCREEN.end.y - ARENA.end.y),
		Rect2(0.0, ARENA.position.y, ARENA.position.x, ARENA.size.y),
		Rect2(ARENA.end.x, ARENA.position.y, SCREEN.end.x - ARENA.end.x, ARENA.size.y),
	]
	queue_redraw()


func _load(prefix: String, part: String) -> Texture2D:
	var path := "res://assets/tiles/%s_%s.png" % [prefix, part]
	if not ResourceLoader.exists(path):
		push_warning("Tile ausente: %s" % path)
		return null
	return load(path) as Texture2D


func _draw() -> void:
	# Miolo da parede em toda a tela, recortado para fora da arena.
	var columns := int(ceil(SCREEN.size.x / TILE))
	var rows := int(ceil(SCREEN.size.y / TILE))
	for row in rows:
		for column in columns:
			var wall := _wall_2 if (column * 7 + row * 13) % 3 == 0 else _wall_1
			_draw_clipped(wall, Rect2(column * TILE, row * TILE, TILE, TILE))

	# Bordas encostadas na arena, viradas para dentro.
	var x := ARENA.position.x
	while x < ARENA.end.x:
		_draw_clipped(_border["cima"], Rect2(x, ARENA.position.y - TILE, TILE, TILE), ARENA.end.x)
		_draw_clipped(_border["baixo"], Rect2(x, ARENA.end.y, TILE, TILE), ARENA.end.x)
		x += TILE
	var y := ARENA.position.y
	while y < ARENA.end.y:
		_draw_clipped(_border["esq"], Rect2(ARENA.position.x - TILE, y, TILE, TILE))
		_draw_clipped(_border["dir"], Rect2(ARENA.end.x, y, TILE, TILE))
		y += TILE

	if _obstacle != null:
		for center_x in OBSTACLE_X:
			draw_texture(_obstacle, Vector2(center_x - TILE * 0.5, ARENA.end.y + 1.0))


## Desenha a parte do tile que cai fora da arena (e antes de max_x, se dado).
func _draw_clipped(texture: Texture2D, rect: Rect2, max_x := INF) -> void:
	if texture == null:
		return
	if rect.end.x > max_x:
		rect.size.x = max_x - rect.position.x
	for band in _bands:
		var part := rect.intersection(band)
		if part.has_area():
			var source := Rect2(part.position - rect.position, part.size)
			draw_texture_rect_region(texture, part, source)
