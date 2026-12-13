extends Node2D
## Alvo de treino: fica no grupo `enemies`, mostra a vida e renasce após morrer.

signal damaged(amount: float)

@export var max_health := 400.0
@export var hit_radius := 22.0
## Amplitude do vaivém; zero deixa o alvo parado.
@export var motion := Vector2.ZERO
@export var motion_speed := 1.0

var health := 400.0
var is_dead := false
var total_damage := 0.0

var _origin := Vector2.ZERO
var _time := 0.0
var _flash := 0.0
var _respawn := 0.0


func _ready() -> void:
	add_to_group(&"enemies")
	health = max_health
	_origin = position


func take_damage(amount: float, _source_position: Vector2 = Vector2.INF) -> void:
	if is_dead:
		return
	health -= amount
	total_damage += amount
	_flash = 0.06
	damaged.emit(amount)
	if health <= 0.0:
		is_dead = true
		_respawn = 1.2


func _process(delta: float) -> void:
	_time += delta
	_flash = maxf(_flash - delta, 0.0)
	if is_dead:
		_respawn -= delta
		if _respawn <= 0.0:
			is_dead = false
			health = max_health
	position = _origin + motion * sin(_time * motion_speed)
	queue_redraw()


func _draw() -> void:
	if is_dead:
		draw_arc(Vector2.ZERO, hit_radius, 0.0, TAU, 24, Color(1, 1, 1, 0.15), 1.0)
		return
	var body := Color(1, 1, 1) if _flash > 0.0 else Color(0.8, 0.25, 0.3)
	draw_circle(Vector2.ZERO, hit_radius, body)
	draw_arc(Vector2.ZERO, hit_radius, 0.0, TAU, 24, Color(0.3, 0.05, 0.08), 2.0)
	var ratio := clampf(health / max_health, 0.0, 1.0)
	var bar := Rect2(-hit_radius, -hit_radius - 10.0, hit_radius * 2.0, 4.0)
	draw_rect(bar, Color(0, 0, 0, 0.6))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), Color(0.4, 1.0, 0.5))
