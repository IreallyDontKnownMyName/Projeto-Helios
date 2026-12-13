extends CanvasLayer
## Base das telas de escolha: pausa o jogo, mostra os cartões e devolve a escolha.
##
## Escolha com clique, com as teclas 1/2/3 ou com setas + Enter. A entrada fica
## bloqueada por um instante ao abrir, para o clique de tiro segurado não
## escolher um cartão sem querer.

signal closed(choice: StringName)

const CardScript := preload("res://scripts/powerups/ui/choice_card.gd")
const INPUT_DELAY := 0.5

## Remove a tela da árvore depois da escolha.
@export var auto_free := true

var _ids: Array[StringName] = []
var _cards: Array[Button] = []
var _is_open := false
var _delay := 0.0
var _was_paused := false
var _root: Control
var _title: Label
var _subtitle: Label
var _row: HBoxContainer
var _hint: Label
var _footer: Label


func _init() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func is_open() -> bool:
	return _is_open


## entries: Array de Dictionary com id, title, subtitle, body, icon, color.
## footer: texto opcional abaixo dos cartões (ex.: configuração atual de Elias).
func _show_choices(title: String, subtitle: String, entries: Array[Dictionary], footer := "") -> void:
	_build()
	_footer.text = footer
	_footer.visible = footer != ""
	for card in _cards:
		card.queue_free()
	_cards.clear()
	_ids.clear()
	_title.text = title
	_subtitle.text = subtitle
	for i in entries.size():
		var entry := entries[i]
		var card: Button = CardScript.new()
		card.setup(entry.get("title", ""), entry.get("subtitle", ""), entry.get("body", ""),
			entry.get("icon", ""), entry.get("color", Color.WHITE), str(i + 1))
		card.disabled = true
		card.pressed.connect(_select.bind(i))
		_row.add_child(card)
		_cards.append(card)
		_ids.append(entry["id"])
	_is_open = true
	_delay = INPUT_DELAY
	_root.modulate.a = 0.0
	visible = true
	_was_paused = get_tree().paused
	get_tree().paused = true


func _process(delta: float) -> void:
	if not _is_open or _delay <= 0.0:
		return
	_delay -= delta
	_root.modulate.a = clampf(1.0 - _delay / INPUT_DELAY, 0.0, 1.0)
	if _delay <= 0.0:
		for card in _cards:
			card.disabled = false
		if not _cards.is_empty():
			_cards[0].grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not _is_open or _delay > 0.0:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var index := -1
		match event.physical_keycode:
			KEY_1, KEY_KP_1:
				index = 0
			KEY_2, KEY_KP_2:
				index = 1
			KEY_3, KEY_KP_3:
				index = 2
		if index >= 0 and index < _ids.size():
			get_viewport().set_input_as_handled()
			_select(index)


func _select(index: int) -> void:
	if not _is_open or _delay > 0.0 or index < 0 or index >= _ids.size():
		return
	_is_open = false
	var choice := _ids[index]
	_on_selected(choice)
	visible = false
	get_tree().paused = _was_paused
	closed.emit(choice)
	if auto_free:
		queue_free()


## Sobrescrever: aplica a escolha.
func _on_selected(_choice: StringName) -> void:
	pass


func _build() -> void:
	if _root != null:
		return
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.03, 0.78)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	center.add_child(column)

	_title = _make_label(22, Color(1.0, 0.85, 0.45))
	column.add_child(_title)
	_subtitle = _make_label(11, Color(0.8, 0.82, 0.9))
	column.add_child(_subtitle)

	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", 16)
	column.add_child(_row)

	_hint = _make_label(10, Color(1, 1, 1, 0.55))
	_hint.text = "Clique ou pressione 1, 2 ou 3"
	column.add_child(_hint)

	_footer = _make_label(9, Color(0.7, 0.85, 1.0, 0.8))
	column.add_child(_footer)


## Resumo de uma linha da configuração atual, para o rodapé.
static func loadout_footer(player: Node) -> String:
	return "  ·  ".join(RunLoadout.describe(player))


func _make_label(size: int, color: Color) -> Label:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label
