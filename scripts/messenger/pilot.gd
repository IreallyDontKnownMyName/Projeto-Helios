extends Node2D
## Elias em pixels de escala inteira, com frente, costas e perfil.

const STEP_TIME := 0.105
const STRIDE := [0, 2, 0, -2]
const INK := Color("211d2b")
const HAIR := Color("402a20")
const HAIR_LIGHT := Color("775236")
const SKIN := Color("efb580")
const SKIN_LIGHT := Color("ffd2a0")
const SKIN_SHADE := Color("ad6c57")
const RED := Color("cf293e")
const RED_LIGHT := Color("f24e54")
const RED_SHADE := Color("8c263d")
const JEANS := Color("356cb4")
const JEANS_LIGHT := Color("5599d9")
const JEANS_SHADE := Color("264271")
const SHOE := Color("171c29")
const SOLE := Color("d7c4ab")

var facing := Vector2.DOWN
var _walking := false
var _walk_time := 0.0
var _step_index := 0


func _ready() -> void:
	z_index = 1


func update_motion(displacement: Vector2, delta: float) -> void:
	if displacement.is_zero_approx():
		stop()
		return
	var steps_before := _step_index
	var facing_before := facing
	var was_walking := _walking
	var horizontal := absf(displacement.x)
	var vertical := absf(displacement.y)
	if horizontal > vertical or (is_equal_approx(horizontal, vertical) and facing.x != 0.0):
		facing = Vector2.RIGHT if displacement.x > 0.0 else Vector2.LEFT
	else:
		facing = Vector2.DOWN if displacement.y > 0.0 else Vector2.UP
	_walking = true
	_walk_time += delta
	_step_index = int(_walk_time / STEP_TIME) % STRIDE.size()
	if not was_walking or steps_before != _step_index or facing_before != facing:
		queue_redraw()


func stop() -> void:
	if not _walking:
		return
	_walking = false
	_walk_time = 0.0
	_step_index = 0
	queue_redraw()


func _draw() -> void:
	_pixel_rect(-7, 12, 14, 3, Color(0.02, 0.06, 0.12, 0.40))
	_pixel_rect(-5, 15, 10, 1, Color(0.02, 0.06, 0.12, 0.28))
	var step: int = STRIDE[_step_index]
	var lift := 1 if step != 0 else 0
	if facing.x != 0.0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing.x, 1.0))
		_draw_profile(step, lift)
	else:
		_draw_front_or_back(step, lift, facing == Vector2.UP)
	draw_set_transform(Vector2.ZERO)


func _draw_front_or_back(step: int, lift: int, back: bool) -> void:
	_leg(-5, 5, step, not back)
	_leg(1, 5, -step, not back)
	_pixel_rect(-9, -6 - lift, 5, 9, INK)
	_pixel_rect(4, -6 - lift, 5, 9, INK)
	_arm(-8, -5 - lift, -step)
	_arm(5, -5 - lift, step)
	_pixel_rect(-6, -8 - lift, 12, 15, INK)
	_pixel_rect(-5, -7 - lift, 10, 13, RED)
	_pixel_rect(-5, 0 - lift, 2, 6, RED_SHADE)
	_pixel_rect(4, -4 - lift, 1, 10, RED_SHADE)
	_pixel_rect(-4, -6 - lift, 8, 2, RED_LIGHT)
	_pixel_rect(-3, 5 - lift, 7, 1, RED_SHADE)
	_draw_head(lift, back)


func _draw_head(lift: int, back: bool) -> void:
	var y := -20 - lift
	_pixel_rect(-4, y, 8, 1, INK)
	_pixel_rect(-6, y + 1, 12, 10, INK)
	_pixel_rect(-4, y + 11, 8, 2, INK)
	_pixel_rect(-2, y + 13, 4, 2, SKIN_SHADE)
	_pixel_rect(-5, y + 4, 10, 7, SKIN_SHADE)
	_pixel_rect(-4, y + 4, 8, 8, SKIN)
	_pixel_rect(-5, y + 2, 10, 3, HAIR)
	_pixel_rect(-4, y + 1, 8, 2, HAIR)
	_pixel_rect(-4, y + 2, 5, 1, HAIR_LIGHT)
	_pixel_rect(-5, y + 4, 2, 3, HAIR)
	_pixel_rect(4, y + 4, 1, 3, HAIR)
	if back:
		_pixel_rect(-4, y + 4, 8, 7, HAIR)
		_pixel_rect(-3, y + 5, 2, 4, HAIR_LIGHT)
	else:
		_pixel_rect(-3, y + 5, 6, 2, SKIN_LIGHT)
		_pixel_rect(-3, y + 8, 2, 1, INK)
		_pixel_rect(2, y + 8, 2, 1, INK)
		_pixel_rect(-1, y + 11, 2, 1, SKIN_SHADE)


func _draw_profile(step: int, lift: int) -> void:
	_leg(-4 - step, 5, 0, false)
	_leg(-1 + step, 5, 0, true)
	_pixel_rect(-5, -8 - lift, 10, 15, INK)
	_pixel_rect(-4, -7 - lift, 8, 13, RED)
	_pixel_rect(-4, -1 - lift, 2, 7, RED_SHADE)
	_pixel_rect(-3, -6 - lift, 5, 2, RED_LIGHT)
	_pixel_rect(-2 + step, -5 - lift, 5, 8, INK)
	_arm(-1 + step, -4 - lift, 0)
	var y := -20 - lift
	_pixel_rect(-5, y + 2, 10, 10, INK)
	_pixel_rect(-3, y, 6, 2, INK)
	_pixel_rect(-4, y + 2, 8, 5, HAIR)
	_pixel_rect(-3, y + 1, 6, 2, HAIR)
	_pixel_rect(-3, y + 2, 4, 1, HAIR_LIGHT)
	_pixel_rect(-4, y + 7, 2, 3, HAIR)
	_pixel_rect(-2, y + 5, 6, 7, SKIN)
	_pixel_rect(4, y + 7, 2, 3, SKIN_LIGHT)
	_pixel_rect(2, y + 7, 1, 1, INK)
	_pixel_rect(-2, y + 12, 4, 2, SKIN_SHADE)


func _leg(x: int, y: int, step: int, lit: bool) -> void:
	var bottom := 10 + step
	_pixel_rect(x - 1, y, 6, bottom - y + 4, INK)
	_pixel_rect(x, y, 4, bottom - y + 1, JEANS if lit else JEANS_SHADE)
	if lit:
		_pixel_rect(x, y, 1, bottom - y + 1, JEANS_LIGHT)
	_pixel_rect(x - 1, bottom + 1, 6, 2, SHOE)
	_pixel_rect(x - 1, bottom + 3, 6, 1, SOLE)


func _arm(x: int, y: int, step: int) -> void:
	_pixel_rect(x, y, 3, 4, RED_LIGHT)
	_pixel_rect(x, y + 4, 3, 4 + step, SKIN)
	_pixel_rect(x + 2, y + 4, 1, 4 + step, SKIN_SHADE)


func _pixel_rect(x: int, y: int, width: int, height: int, color: Color) -> void:
	draw_rect(Rect2(x, y, width, height), color)
