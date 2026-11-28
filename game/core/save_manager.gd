extends Node
## Autoload. Lê e grava saves em user:// (AR6). A conversão fica no SaveCodec (lógica pura).

const PATH_TEMPLATE := "user://save_%d.json"


func has_save(slot: int = 0) -> bool:
	return FileAccess.file_exists(PATH_TEMPLATE % slot)


func save_game(slot: int = 0) -> bool:
	var file := FileAccess.open(PATH_TEMPLATE % slot, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: não foi possível gravar (%s)" % error_string(FileAccess.get_open_error()))
		EventBus.game_saved.emit(slot, false)
		return false
	file.store_string(SaveCodec.encode(GameState.data))
	file.close()
	EventBus.game_saved.emit(slot, true)
	return true


func load_game(slot: int = 0) -> bool:
	if not has_save(slot):
		EventBus.game_loaded.emit(slot, false)
		return false
	var state := SaveCodec.decode(FileAccess.get_file_as_string(PATH_TEMPLATE % slot))
	if state == null:
		EventBus.game_loaded.emit(slot, false)
		return false
	GameState.replace(state)
	EventBus.game_loaded.emit(slot, true)
	return true
