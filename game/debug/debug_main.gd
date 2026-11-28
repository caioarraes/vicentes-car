extends Control
## Tela de DEBUG do protótipo (sem arte — A3). Só para exercitar o core:
## tempo por ações, agenda de corrida privada (M11) e save/load.
## Não é uma feature: pode ser apagada quando houver uma cena principal de verdade.

var _info: Label
var _log: Label


func _ready() -> void:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 2)
	add_child(box)

	_info = _make_label(box)
	_add_button(box, "+30 min (ação curta)", func() -> void: Clock.advance(30))
	_add_button(box, "+8 h (dormir)", func() -> void: Clock.advance(8 * 60))
	_add_button(box, "Agendar corrida privada daqui a 2 h", _schedule_test_ride)
	_add_button(box, "Salvar", func() -> void: SaveManager.save_game())
	_add_button(box, "Carregar", func() -> void: SaveManager.load_game())
	_add_button(box, "Novo jogo", func() -> void: GameState.start_new_game())
	_log = _make_label(box)

	EventBus.time_advanced.connect(func(_o: int, _n: int) -> void: _refresh())
	EventBus.state_replaced.connect(_refresh)
	EventBus.day_ended.connect(func(day: int) -> void: _write("Fim do dia %d" % day))
	EventBus.private_ride_due.connect(_on_private_ride_due)
	EventBus.game_saved.connect(func(_s: int, ok: bool) -> void: _write("Salvo: %s" % ok))
	EventBus.game_loaded.connect(func(_s: int, ok: bool) -> void: _write("Carregado: %s" % ok))
	_refresh()


func _schedule_test_ride() -> void:
	var t := GameState.data.time_minutes + 120
	GameState.data.agenda.append({"id": "teste_%d" % t, "time_minutes": t})
	_write("Corrida privada agendada")
	_refresh()


## Simula o que a feature rides fará: tirar a corrida da agenda e começá-la.
func _on_private_ride_due(ride_id: String) -> void:
	var agenda := GameState.data.agenda
	for i in range(agenda.size() - 1, -1, -1):
		if agenda[i]["id"] == ride_id:
			agenda.remove_at(i)
	_write("CORRIDA PRIVADA COMEÇOU: %s (relógio parou no horário)" % ride_id)
	_refresh()


func _refresh() -> void:
	var s := GameState.data
	_info.text = "%s | $ %.2f | dívida $ %.2f | energia %d | agenda: %d" % [
		s.get_time_label(), s.money_cents / 100.0, s.debt_cents / 100.0,
		s.player["energy"], s.agenda.size(),
	]


func _write(text: String) -> void:
	_log.text = text
	print("[debug] ", text)


func _make_label(parent: Node) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", 8)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	parent.add_child(label)
	return label


func _add_button(parent: Node, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", 8)
	button.pressed.connect(action)
	parent.add_child(button)
