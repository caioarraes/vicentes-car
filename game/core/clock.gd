extends Node
## Autoload. Único jeito de o tempo andar (AR7).
## Não conhece features (AR9): só muda o GameState e emite sinais no EventBus.


## Avança o relógio por uma ação de [param minutes].
## Pode andar menos se uma corrida privada chegar antes (M11) — retorna quanto andou de fato.
func advance(minutes: int) -> int:
	if minutes < 0:
		push_error("Clock.advance: minutos negativos (%d) ignorados" % minutes)
		return 0

	var state: GameStateData = GameState.data
	var old_time := state.time_minutes
	var result := ClockRules.compute_advance(old_time, minutes, state.agenda)
	var new_time: int = result["new_time"]
	if new_time == old_time:
		return 0

	state.time_minutes = new_time
	EventBus.time_advanced.emit(old_time, new_time)
	for hour in ClockRules.hours_started(old_time, new_time):
		EventBus.hour_passed.emit(hour)
	for day in ClockRules.days_ended(old_time, new_time):
		EventBus.day_ended.emit(day)

	var due_id: String = result["due_ride_id"]
	if due_id != "":
		EventBus.private_ride_due.emit(due_id)

	return result["advanced"]
