extends Control
## Epílogo rolante após a vitória. Nenhum arquivo de fonte é distribuído.
signal finished

const STORY := """APAGÃO SOLAR

EPÍLOGO

A humanidade construiu uma supercivilização.
Cidades no espaço. Máquinas incríveis.
E uma conta de luz que fazia a Via Láctea chorar.

Então a gente olhou para o Sol e pensou:
“E se a gente chupasse só mais um pouquinho?”

Chupamos. E chupamos. E chupamos.
O Sol apagou. Parabéns, equipe.

Com o Sistema Solar no escuro, Elias Varga
ligou os motores e correu até a estrela mais próxima.
O plano era simples: entrar, pegar um núcleo e voltar.
O universo, infelizmente, não leu o plano.

Vieram drones, raios e uma quantidade absurda
de projéteis. Elias desviou de todos.
Bom... de quase todos. Ainda bem que tinha escudo.

Depois de atravessar a coroa em chamas e derrotar
o Guardião do Periastro, Elias arrancou o núcleo.
A nave disparou de volta enquanto a estrela atrás dele
se apagava — levando seu sistema junto.

De volta para casa, a semente foi colocada no Sol.
Primeiro, um brilho. Depois, um clarão.
As cidades reacenderam. As pessoas comemoraram.
Alguém finalmente desligou a luz do banheiro.

Mas a festa ficou em silêncio quando entenderam
o preço: para salvar nosso sistema, destruímos outro.
As vidas que existiam lá não tinham culpa da nossa crise.

Não podemos chamar isso de vitória completa.
Nem fingir que sempre haverá outra estrela
esperando para pagar a nossa conta.

Naquele dia, a humanidade fez uma promessa:
construir um futuro que não precise apagar outro.
Consumir com limites. Reparar o que for possível.
Dividir a energia. Cuidar de quem vem depois.

Porque sobreviver não é só manter nossas luzes acesas.
É aprender a viver sem apagar as luzes de mais ninguém.

FIM
"""

const SPEED := 55.0
var _text: Label
var _done := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var background := ColorRect.new()
	background.color = Color(0.015, 0.02, 0.06, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var clip := Control.new()
	clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clip)
	_text = Label.new()
	_text.text = STORY
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_color_override("font_color", Color(1.0, 0.85, 0.31))
	_text.add_theme_font_size_override("font_size", 29)
	_text.add_theme_constant_override("line_spacing", 8)
	var comic := SystemFont.new()
	comic.font_names = PackedStringArray(["Comic Sans MS", "Comic Sans", "Arial", "sans-serif"])
	_text.add_theme_font_override("font", comic)
	clip.add_child(_text)
	var hint := Label.new()
	hint.text = "ENTER / ESPAÇO / ESC: PULAR"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -40
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", Color(0.75, 0.78, 0.85, 0.85))
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint)
	_text.position.y = size.y
	_update_width()
	resized.connect(_update_width)

func _update_width() -> void:
	if not is_instance_valid(_text):
		return
	_text.position.x = size.x * 0.12
	_text.size.x = size.x * 0.76

func _process(delta: float) -> void:
	_text.position.y -= SPEED * delta
	if _text.position.y + _text.size.y < 0.0:
		_finish()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]:
			get_viewport().set_input_as_handled()
			_finish()

func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()

