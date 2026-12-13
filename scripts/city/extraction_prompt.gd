extends Control
## Ação final da campanha: tentar extrair a semente em Alfa Centauri.
##
## A tentativa falha e Elias retorna ao presente. A cena não troca de mapa por
## conta própria: emite city_requested para que o Game integre a cidade. Também
## permite testar a transição para a cidade diretamente no editor.

signal extraction_requested
signal city_requested
signal menu_requested

const CITY_SCENE := preload("res://scenes/city/CitySimulation.tscn")
const MAIN_MENU_PATH := "res://scenes/ui/MainMenu.tscn"
const COLOR_TEXT := Color(0.85, 0.91, 0.94, 1.0)
const COLOR_ACCENT := Color(0.97, 0.76, 0.36, 1.0)
const COLOR_TEAL := Color(0.42, 0.86, 0.87, 1.0)

@onready var _overline: Label = $Center/Card/Margin/Content/Overline
@onready var _title: Label = $Center/Card/Margin/Content/Title
@onready var _body: Label = $Center/Card/Margin/Content/Body
@onready var _note: Label = $Center/Card/Margin/Content/NotePanel/NoteMargin/Note
@onready var _hint: Label = $Center/Card/Margin/Content/Hint
@onready var _primary_button: Button = $Center/Card/Margin/Content/PrimaryButton
@onready var _secondary_button: Button = $Center/Card/Margin/Content/SecondaryButton

var _state: String = "prompt"


func _ready() -> void:
	_primary_button.pressed.connect(_on_primary_pressed)
	_secondary_button.pressed.connect(_on_secondary_pressed)
	_style_button(_primary_button, true)
	_style_button(_secondary_button, false)
	open()


func open() -> void:
	_state = "prompt"
	visible = true
	_overline.text = "CORAÇÃO DA FORNALHA · ÚLTIMO LEGADO"
	_title.text = "A SEMENTE DE ALFA CENTAURI"
	_title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.65, 1.0))
	_body.text = "O Guardião do Periastro caiu. O núcleo de ignição pulsa no berço da estrela de Alfa Centauri, e a Malha Hélio abre uma janela de extração por poucos segundos.\n\nElias pode tentar. A operação é perigosa: a estrela é maior que qualquer sistema humano, e a semente não foi feita para ser arrancada."
	_note.text = "Ficção científica: a Malha Hélio, a semente de ignição e a viagem no tempo são invenções da história. O risco real que inspira o capítulo é a tempestade geomagnética e a necessidade de redes elétricas resilientes."
	_hint.text = "Esta escolha encerra a campanha de combate e abre a reconstrução na Terra."
	_primary_button.text = "Tentar extrair a semente em Alfa Centauri"
	_secondary_button.text = "Voltar ao menu"
	_primary_button.grab_focus()


func get_state() -> String:
	return _state


func _on_primary_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	if _state == "prompt":
		_show_failure()
		extraction_requested.emit()
	elif get_signal_connection_list("city_requested").is_empty():
		get_tree().change_scene_to_packed(CITY_SCENE)
	else:
		city_requested.emit()


func _show_failure() -> void:
	_state = "failure"
	_overline.text = "ALFA CENTAURI · A TENTATIVA"
	_title.text = "A EXTRAÇÃO FALHA"
	_title.add_theme_color_override("font_color", Color(1.0, 0.54, 0.4, 1.0))
	_body.text = "O campo da nave entra em ressonância com o núcleo. A extração falha e a semente permanece em Alfa Centauri.\n\nPor um instante, a Malha Hélio dobra o sinal e devolve Elias à Terra, nos dias de hoje. Uma tempestade geomagnética ameaça a rede da cidade. A missão agora é preparar os serviços essenciais."
	_note.text = "A viagem no tempo é ficção. A pergunta que fica é real: como manter hospital, água e comunicações funcionando quando a rede elétrica falha?"
	_hint.text = "O mapa de construção e gestão começa no presente, com um orçamento de emergência."
	_primary_button.text = "Acordar na Terra"
	_secondary_button.text = "Voltar ao menu"
	_primary_button.grab_focus()
	AudioManager.stop_music()
	AudioManager.play_sfx("life_lost", -5.0)


func _on_secondary_pressed() -> void:
	AudioManager.play_sfx("ui_click", -8.0)
	if get_signal_connection_list("menu_requested").is_empty():
		get_tree().change_scene_to_file(MAIN_MENU_PATH)
	else:
		menu_requested.emit()


func _style_button(button: Button, primary: bool) -> void:
	if button == null:
		return
	var normal_bg := Color(0.18, 0.13, 0.045, 0.96) if primary else Color(0.03, 0.075, 0.095, 0.96)
	var normal_border := COLOR_ACCENT if primary else Color(0.3, 0.58, 0.62, 0.8)
	var normal_text := Color(1.0, 0.9, 0.68, 1.0) if primary else COLOR_TEXT
	button.add_theme_font_size_override("font_size", 18 if primary else 15)
	button.add_theme_color_override("font_color", normal_text)
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.97, 0.86, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(0.95, 0.82, 0.6, 1.0))
	button.add_theme_color_override("font_focus_color", normal_text)
	button.add_theme_stylebox_override("normal", _make_button_style(normal_bg, normal_border, 1))
	button.add_theme_stylebox_override("hover", _make_button_style(
			Color(0.15, 0.12, 0.05, 1.0) if primary else Color(0.06, 0.13, 0.16, 1.0),
			COLOR_ACCENT if primary else COLOR_TEAL, 2))
	button.add_theme_stylebox_override("pressed", _make_button_style(
			Color(0.24, 0.18, 0.06, 1.0), COLOR_ACCENT, 2))
	button.add_theme_stylebox_override("focus", _make_button_style(
			Color(0.0, 0.0, 0.0, 0.0), COLOR_TEAL, 2))


func _make_button_style(fill: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(4)
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	return style
