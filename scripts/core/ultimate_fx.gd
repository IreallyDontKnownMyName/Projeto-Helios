extends Node2D
## Efeitos visuais das ultimates Pulso Solar e Raio Solar, desenhados por código.
##
## Só visual: o dano continua em scripts/bosses/ultimate.gd. Os tamanhos
## acompanham as áreas de dano de lá (círculo de 300 px e faixa de 130 px).

enum Kind { PULSE, BEAM }

const BEAM_TEXTURE := preload("res://assets/art/projectiles/solar_beam.png")
const PULSE_RADIUS := 300.0
const BEAM_WIDTH := 130.0
const BEAM_LENGTH := 1600.0
const GOLD := Color(1.0, 0.78, 0.32)
const HOT := Color(1.0, 0.95, 0.8)

var kind: Kind = Kind.PULSE
## Direção do feixe (só Raio Solar).
var direction := Vector2.UP

var _time := 0.0
var _duration := 0.6
var _sparks: Array[Dictionary] = []


func _ready() -> void:
	z_index = 8
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if kind == Kind.PULSE:
		_duration = 0.6
	else:
		_duration = 0.65
		rotation = direction.angle()
		for i in 26:
			_sparks.append({
				"x": randf_range(30.0, 1100.0),
				"y": randf_range(-BEAM_WIDTH * 0.45, BEAM_WIDTH * 0.45),
				"speed": randf_range(500.0, 1100.0),
				"size": randf_range(2.0, 5.0),
			})


func _process(delta: float) -> void:
	_time += delta
	if _time >= _duration:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := clampf(_time / _duration, 0.0, 1.0)
	if kind == Kind.PULSE:
		_draw_pulse(t)
	else:
		_draw_beam(t)


## Onda de choque que cresce até o alcance do dano e some.
func _draw_pulse(t: float) -> void:
	var fade := 1.0 - t
	var grow := 1.0 - pow(1.0 - t, 3.0)
	var radius := lerpf(18.0, PULSE_RADIUS, grow)

	# Área atingida: preenchimento quente que apaga rápido.
	draw_circle(Vector2.ZERO, radius, Color(GOLD, 0.22 * fade * fade))
	# Clarão no centro.
	draw_circle(Vector2.ZERO, lerpf(46.0, 10.0, t), Color(HOT, 0.85 * fade))
	# Frente da onda, grossa no começo e fina no fim.
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 96, Color(GOLD, fade), lerpf(14.0, 2.0, t))
	draw_arc(Vector2.ZERO, radius - 6.0, 0.0, TAU, 96, Color(HOT, 0.8 * fade), lerpf(4.0, 1.0, t))
	# Segunda onda, atrasada.
	var t2 := clampf((t - 0.18) / 0.82, 0.0, 1.0)
	if t2 > 0.0:
		var radius2 := lerpf(18.0, PULSE_RADIUS * 0.82, 1.0 - pow(1.0 - t2, 3.0))
		draw_arc(Vector2.ZERO, radius2, 0.0, TAU, 80, Color(GOLD, 0.55 * (1.0 - t2)), 3.0)
	# Raios saindo do centro.
	for i in 16:
		var angle := TAU * float(i) / 16.0 + 0.2
		var dir := Vector2(cos(angle), sin(angle))
		var inner := radius * 0.35
		var outer := radius * (0.62 if i % 2 == 0 else 0.5)
		draw_line(dir * inner, dir * outer, Color(HOT, 0.5 * fade), 2.0)
	# Contorno fixo do alcance, para o jogador aprender o tamanho.
	draw_arc(Vector2.ZERO, PULSE_RADIUS, 0.0, TAU, 96, Color(GOLD, 0.3 * fade), 1.5)


## Feixe que abre rápido, pulsa e fecha. Usa a arte solar_beam.png no meio.
func _draw_beam(t: float) -> void:
	var open := clampf(t / 0.1, 0.0, 1.0)
	var close := 1.0 - clampf((t - 0.55) / 0.45, 0.0, 1.0)
	var flicker := 1.0 + 0.07 * sin(_time * 70.0)
	var width := BEAM_WIDTH * open * close * flicker
	var alpha := close

	# Brilho externo, um pouco maior que a área de dano.
	_band(width * 1.35, Color(1.0, 0.45, 0.15, 0.16 * alpha))
	# Área de dano real: a arte do feixe esticada na largura do acerto.
	# A arte é vertical (8×64): gira para seguir o eixo x do feixe.
	if width > 0.5:
		draw_set_transform(Vector2.ZERO, -PI * 0.5, Vector2.ONE)
		draw_texture_rect(BEAM_TEXTURE, Rect2(-width * 0.5, 0.0, width, BEAM_LENGTH), false,
				Color(1, 1, 1, 0.75 * alpha))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Núcleo dourado e linha branca no centro.
	_band(width * 0.42, Color(GOLD, 0.9 * alpha))
	_band(width * 0.14, Color(HOT, alpha))
	# Bordas nítidas marcando onde o feixe acerta.
	draw_line(Vector2(0.0, -width * 0.5), Vector2(BEAM_LENGTH, -width * 0.5), Color(GOLD, 0.7 * alpha), 2.0)
	draw_line(Vector2(0.0, width * 0.5), Vector2(BEAM_LENGTH, width * 0.5), Color(GOLD, 0.7 * alpha), 2.0)

	# Faíscas correndo ao longo do feixe.
	for spark in _sparks:
		var x: float = fmod(float(spark["x"]) + float(spark["speed"]) * _time, BEAM_LENGTH)
		var y: float = float(spark["y"]) * open * close
		draw_rect(Rect2(x, y - 1.0, float(spark["size"]) * 3.0, float(spark["size"]) * 0.6),
				Color(HOT, 0.9 * alpha))

	# Clarão na saída da nave.
	draw_circle(Vector2.ZERO, 34.0 * flicker * close, Color(GOLD, 0.55 * alpha))
	draw_circle(Vector2.ZERO, 16.0 * flicker * close, Color(HOT, 0.95 * alpha))


func _band(band_width: float, color: Color) -> void:
	if band_width <= 0.5:
		return
	draw_rect(Rect2(0.0, -band_width * 0.5, BEAM_LENGTH, band_width), color)
