class_name PauseMenu
extends PanelContainer
## Menu de pausa (Esc): Continuar, Salvar, Opções, Menu principal.
## Continua funcionando com o jogo pausado (PROCESS_MODE_ALWAYS).

signal save_requested
signal main_menu_requested

const FONT_SIZE := 8

var _buttons: VBoxContainer
var _options: OptionsPanel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	UiStyle.apply_panel(self)
	hide()
	var root := VBoxContainer.new()
	add_child(root)
	var title := Label.new()
	title.text = "PAUSA"
	title.add_theme_font_size_override("font_size", 12)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(title)
	_buttons = VBoxContainer.new()
	root.add_child(_buttons)
	_button("Continuar", close)
	_button("Salvar", func() -> void: save_requested.emit())
	_button("Opções", _show_options)
	_button("Menu principal", _to_main_menu)
	_options = OptionsPanel.new()
	_options.hide()
	_options.closed.connect(func() -> void: _buttons.show())
	root.add_child(_options)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()


func open() -> void:
	_options.hide()
	_buttons.show()
	show()
	get_tree().paused = true


func close() -> void:
	hide()
	get_tree().paused = false


func _show_options() -> void:
	_buttons.hide()
	_options.show()


func _to_main_menu() -> void:
	close()
	main_menu_requested.emit()


func _button(text: String, callback: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", FONT_SIZE)
	b.pressed.connect(callback)
	_buttons.add_child(b)
