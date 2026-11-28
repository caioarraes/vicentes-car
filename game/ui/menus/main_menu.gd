extends Control
## Menu principal: Novo jogo, Continuar (autosave), Opções, Sair.

const GAME_SCENE := "res://prototype/prototype_main.tscn"
const AUTOSAVE_SLOT := 0
const FONT_SIZE := 10

var _buttons: VBoxContainer
var _options: OptionsPanel


func _ready() -> void:
	SettingsStore.apply_saved()
	var bg := ColorRect.new()
	bg.color = Color("1b1d2b")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var title := Label.new()
	title.text = "VICENTE'S CAR"
	title.add_theme_font_size_override("font_size", 24)
	title.position = Vector2(0, 40)
	title.size = Vector2(480, 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	var subtitle := Label.new()
	subtitle.text = "O Carro do Vicente — demo"
	subtitle.add_theme_font_size_override("font_size", 8)
	subtitle.position = Vector2(0, 72)
	subtitle.size = Vector2(480, 12)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(subtitle)

	_buttons = VBoxContainer.new()
	_buttons.position = Vector2(180, 110)
	_buttons.size = Vector2(120, 100)
	_buttons.add_theme_constant_override("separation", 4)
	add_child(_buttons)
	_button("Novo jogo", _start.bind(false))
	var cont := _button("Continuar", _start.bind(true))
	cont.disabled = not SaveManager.has_save(AUTOSAVE_SLOT)
	_button("Opções", _show_options)
	_button("Sair", func() -> void: AppQuit.quit(get_tree()))

	_options = OptionsPanel.new()
	_options.position = Vector2(140, 90)
	_options.hide()
	_options.closed.connect(func() -> void: _buttons.show())
	add_child(_options)


## Fechar a janela também passa pelo AppQuit (contorno do crash do Dialogic).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		AppQuit.quit(get_tree())


func _start(continue_autosave: bool) -> void:
	LaunchIntent.continue_autosave = continue_autosave
	get_tree().change_scene_to_file(GAME_SCENE)


func _show_options() -> void:
	_buttons.hide()
	_options.show()


func _button(text: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", FONT_SIZE)
	b.pressed.connect(callback)
	_buttons.add_child(b)
	return b
