class_name OptionsPanel
extends PanelContainer
## Painel de opções (volume e tela cheia). Usado no menu principal e na pausa.

signal closed

const FONT_SIZE := 8
const LABELS := {"Master": "Volume geral", "Music": "Música", "SFX": "Efeitos"}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	UiStyle.apply_panel(self)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	box.add_child(_label("OPÇÕES", 12))
	for bus: String in SettingsStore.BUSES:
		var row := HBoxContainer.new()
		row.add_child(_label(LABELS[bus], FONT_SIZE, 70))
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.05
		slider.value = SettingsStore.get_volume(bus)
		slider.custom_minimum_size = Vector2(120, 10)
		slider.value_changed.connect(func(v: float) -> void: SettingsStore.set_volume(bus, v))
		row.add_child(slider)
		box.add_child(row)
	var full := CheckBox.new()
	full.text = "Tela cheia"
	full.add_theme_font_size_override("font_size", FONT_SIZE)
	full.button_pressed = SettingsStore.get_fullscreen()
	full.toggled.connect(SettingsStore.set_fullscreen)
	box.add_child(full)
	var back := Button.new()
	back.text = "Voltar"
	back.add_theme_font_size_override("font_size", FONT_SIZE)
	back.pressed.connect(_close)
	box.add_child(back)


func _close() -> void:
	hide()
	closed.emit()


func _label(text: String, size: int, min_width: float = 0.0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.custom_minimum_size.x = min_width
	return l
