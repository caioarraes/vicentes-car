class_name StorySystem
extends Node
## Porta de entrada da feature story: flags, afinidade (N16) e a agenda das corridas
## privadas (M11). Fonte da verdade no GameState (AR3). Lógica dos finais: Fase 4.

const START_FLAG := "inicio"


func _ready() -> void:
	EventBus.story_flag_set.connect(set_flag)
	EventBus.affinity_delta.connect(_on_affinity_delta)
	EventBus.passenger_boarded.connect(_on_passenger_boarded)
	EventBus.new_game_started.connect(func() -> void: set_flag(START_FLAG))
	EventBus.debt_paid_off.connect(_on_debt_paid_off)


## Grava a flag e marca na agenda as corridas privadas que ela dispara.
func set_flag(flag: String) -> void:
	var s := GameState.data
	s.story_flags[flag] = true
	for ride in StoryRules.rides_triggered_by(flag, Catalog.all_private_rides(), s.story_flags):
		var t := StoryRules.schedule_time(s.time_minutes, ride.days_after, ride.hour)
		s.agenda.append({"id": ride.id, "time_minutes": t})
		s.story_flags[StoryRules.scheduled_flag(ride.id)] = true
		EventBus.private_ride_scheduled.emit(ride.id)


## Dívida quitada: escolhe o final (uma vez só) e pede a cena.
func _on_debt_paid_off() -> void:
	var s := GameState.data
	if s.story_flags.get("final_visto", false):
		return
	var ending := StoryRules.ending(s.story_flags, s.affinity)
	set_flag("final_visto")
	set_flag("final_" + ending)
	EventBus.ending_reached.emit(ending)
	EventBus.cutscene_requested.emit("final_" + ending)


## Só passageiros com nome contam como "já conheceu".
func _on_passenger_boarded(passenger_id: String) -> void:
	if passenger_id != Catalog.DEFAULT_PASSENGER:
		set_flag(GameStateData.met_flag(passenger_id))


func _on_affinity_delta(who: String, delta: int) -> void:
	var affinity := GameState.data.affinity
	affinity[who] = int(affinity.get(who, 0)) + delta
