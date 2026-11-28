class_name SettingsStore
extends RefCounted
## Opções do jogador (volume, tela cheia), salvas em user://settings.cfg.
## Não é save de jogo: vale para todos os saves.

const PATH := "user://settings.cfg"
const BUSES: Array[String] = ["Master", "Music", "SFX"]
const DEFAULT_VOLUME := 0.8


## Volume linear (0–1) de um barramento de áudio.
static func get_volume(bus: String) -> float:
	var cfg := _load()
	return clampf(float(cfg.get_value("audio", bus, DEFAULT_VOLUME)), 0.0, 1.0)


static func set_volume(bus: String, linear: float) -> void:
	var cfg := _load()
	cfg.set_value("audio", bus, clampf(linear, 0.0, 1.0))
	cfg.save(PATH)
	_apply_volume(bus, linear)


static func get_fullscreen() -> bool:
	return bool(_load().get_value("video", "fullscreen", false))


static func set_fullscreen(on: bool) -> void:
	var cfg := _load()
	cfg.set_value("video", "fullscreen", on)
	cfg.save(PATH)
	_apply_fullscreen(on)


## Aplica tudo que estiver salvo (chamar ao abrir o jogo).
static func apply_saved() -> void:
	for bus in BUSES:
		_apply_volume(bus, get_volume(bus))
	_apply_fullscreen(get_fullscreen())


static func _apply_volume(bus: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus)
	if idx < 0:
		return
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(linear, 0.0001)))
	AudioServer.set_bus_mute(idx, linear <= 0.001)


static func _apply_fullscreen(on: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)


static func _load() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(PATH)  # sem arquivo = valores padrão
	return cfg
