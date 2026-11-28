class_name PlayerSystem
extends Node
## Porta de entrada da feature player: atributos do Lucas (energia, fome, humor, saúde),
## que mudam com o tempo, ao dormir e ao comer. Onde o Lucas está (casa, lanchonete) é
## responsabilidade da cena de composição, que leva o carro até lá antes.

signal notice(text: String)

const CONFIG := preload("res://features/player/data/player_config.tres")

var _sleeping: bool = false


func _ready() -> void:
	EventBus.player_stat_delta.connect(_on_stat_delta)
	EventBus.time_advanced.connect(_on_time_advanced)


## Dorme até a hora de acordar (CONFIG.wake_hour). Se uma corrida marcada chegar antes,
## acorda na hora dela (M11).
func sleep() -> void:
	var planned := PlayerRules.sleep_minutes(GameState.data.time_minutes, CONFIG.wake_hour, CONFIG.min_sleep_minutes)
	_sleeping = true
	var slept := Clock.advance(planned)
	_sleeping = false
	if slept < planned:
		notice.emit("O celular tocou: acordou depois de %.1f h para a corrida marcada." % (slept / 60.0))
	else:
		notice.emit("Dormiu %.1f h." % (slept / 60.0))


## Folga (praça): o tempo passa, o humor sobe. Uma corrida marcada interrompe (M11).
func take_break() -> void:
	var planned := CONFIG.leisure_minutes
	var spent := Clock.advance(planned)
	var gain := PlayerRules.leisure_mood(spent, CONFIG)
	var p := GameState.data.player
	p["mood"] = PlayerRules.apply_delta(float(p["mood"]), gain)
	EventBus.player_changed.emit()
	if spent < planned:
		notice.emit("Folga interrompida pela corrida marcada: humor +%d." % roundi(gain))
	else:
		notice.emit("Folga na praça: humor +%d." % roundi(gain))


## Come na lanchonete.
func eat() -> void:
	var s := GameState.data
	if s.money_cents < CONFIG.meal_cost_cents:
		notice.emit("Sem dinheiro para comer ($ %.2f)." % (CONFIG.meal_cost_cents / 100.0))
		return
	EventBus.money_spent.emit(CONFIG.meal_cost_cents, "comida")
	s.player = PlayerRules.eat(s.player, CONFIG)
	EventBus.player_changed.emit()
	Clock.advance(CONFIG.meal_minutes)
	notice.emit("Comeu um PF por $ %.2f." % (CONFIG.meal_cost_cents / 100.0))


func _on_time_advanced(old_time: int, new_time: int) -> void:
	var s := GameState.data
	s.player = PlayerRules.decay(s.player, new_time - old_time, _sleeping, CONFIG)
	EventBus.player_changed.emit()


func _on_stat_delta(stat: String, delta: int) -> void:
	var player := GameState.data.player
	if not player.has(stat):
		push_error("PlayerSystem: atributo desconhecido '%s'" % stat)
		return
	player[stat] = PlayerRules.apply_delta(float(player[stat]), delta)
	EventBus.player_changed.emit()
