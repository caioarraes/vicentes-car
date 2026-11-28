extends Node
## Autoload. Guarda o GameStateData atual (AR5).
## Features leem/alteram `GameState.data` através dos próprios systems.

const NEW_GAME_CONFIG := preload("res://core/state/new_game_config.tres")

var data: GameStateData = GameStateData.new_game(NEW_GAME_CONFIG)


func start_new_game() -> void:
	replace(GameStateData.new_game(NEW_GAME_CONFIG))
	EventBus.new_game_started.emit()


## Troca o estado inteiro (novo jogo ou load) e avisa as views.
func replace(new_data: GameStateData) -> void:
	if new_data == null:
		push_error("GameState.replace: estado nulo ignorado")
		return
	data = new_data
	EventBus.state_replaced.emit()
