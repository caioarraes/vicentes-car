class_name RideSystem
extends Node
## Porta de entrada da feature rides (AR9.3). Máquina de estados da corrida (M8–M11).
## Corridas do app (renda) e corridas privadas da história (agenda, não podem ser perdidas).
## Não chama outras features: usa Clock, GameState, Catalog e sinais do EventBus.

enum State { OFERTA, INDO_BUSCAR, COM_PASSAGEIRO, ENTREGUE }

## Sinais locais, para as views da própria feature e a cena de composição.
signal offers_changed(offers: Array[RideOffer])
signal state_changed(state: State, offer: RideOffer)
signal notice(text: String)

const CONFIG := preload("res://features/rides/data/ride_config.tres")

var state: State = State.OFERTA
var offers: Array[RideOffer] = []
## Por que não há ofertas agora ("" = pode trabalhar). Lido pela view.
var block_reason: String = ""
var _rng := RandomNumberGenerator.new()
var _next_id: int = 1
## Ligado por dialogue_started: a corrida só termina quando a conversa terminar.
var _dialogue_running: bool = false
## Corridas privadas que chegaram enquanto outra corrida acontecia.
var _pending_private: Array[String] = []
## Estrelas a mais/menos que a conversa desta corrida deu (dialogue → ride_rating_delta).
var _dialogue_stars: int = 0


func _ready() -> void:
	_rng.randomize()
	EventBus.dialogue_started.connect(func(_id: String) -> void: _dialogue_running = true)
	EventBus.dialogue_finished.connect(func(_id: String) -> void: _dialogue_running = false)
	EventBus.ride_rating_delta.connect(func(stars: int) -> void: _dialogue_stars += stars)
	EventBus.state_replaced.connect(refresh_offers)
	EventBus.car_changed.connect(_refresh_if_idle)
	EventBus.player_changed.connect(_refresh_if_idle)
	EventBus.time_advanced.connect(func(_o: int, _n: int) -> void: _refresh_if_idle())
	EventBus.private_ride_due.connect(func(id: String) -> void: _start_private.call_deferred(id))
	refresh_offers.call_deferred()


func is_busy() -> bool:
	return state != State.OFERTA


func refresh_offers() -> void:
	if is_busy():
		return
	var s := GameState.data
	block_reason = RideRules.work_block_reason(float(s.player["energy"]), float(s.car["wear"]), CONFIG)
	if block_reason != "":
		offers = []
		offers_changed.emit(offers)
		return
	var car := Catalog.car(str(s.car["id"]))
	offers = RideRules.generate_offers(_rng, _next_id, s.time_minutes, s.agenda,
			s.get_car_position(), float(s.car["fuel"]), car, Catalog.fuel(car.fuel_id),
			Catalog.city(), CONFIG, _unmet_passengers(),
			RatingRules.offers_for_rating(s.rating, CONFIG), RatingRules.min_ride_km_for_rating(s.rating, CONFIG))
	_next_id += offers.size()
	offers_changed.emit(offers)


## Esperar parado por novas ofertas (custa tempo). As ofertas renovam sozinhas quando o tempo anda.
func wait_for_offers() -> void:
	if is_busy():
		return
	Clock.advance(CONFIG.wait_for_offers_minutes)


func accept(offer_id: int) -> bool:
	if is_busy():
		push_error("RideSystem.accept: já existe uma corrida em andamento")
		return false
	for o in offers:
		if o.id == offer_id:
			if not o.feasible:
				notice.emit(o.blocked_reason)
				return false
			_run_ride(o)
			return true
	push_error("RideSystem.accept: oferta %d não existe" % offer_id)
	return false


## Corrida privada (M11): começa sozinha na hora marcada, de onde o Lucas estiver.
## Chegar despreparado custa (humor), mas a corrida acontece.
func _start_private(ride_id: String) -> void:
	_remove_from_agenda(ride_id)
	var data := Catalog.private_ride(ride_id)
	if data == null:
		return
	if is_busy():
		_pending_private.append(ride_id)
		return
	var s := GameState.data
	var car := Catalog.car(str(s.car["id"]))
	var o := RideRules.build_offer(0, s.time_minutes, s.get_car_position(), data.pickup, data.dropoff,
			float(s.car["fuel"]), car, Catalog.fuel(car.fuel_id), Catalog.city(), CONFIG)
	o.fare_cents = data.fare_cents
	o.passenger_id = data.id
	o.passenger_name = data.display_name
	o.named = true
	o.is_private = true
	o.feasible = true
	notice.emit("Hora da corrida marcada: %s" % data.display_name)
	if float(s.player["energy"]) < CONFIG.min_energy_to_work:
		EventBus.player_stat_delta.emit("mood", -5)
		notice.emit("Você chegou exausto para buscar %s." % data.display_name)
	await _run_ride(o)
	EventBus.story_flag_set.emit(GameStateData.private_done_flag(ride_id))


func _run_ride(o: RideOffer) -> void:
	var city := Catalog.city()
	_set_state(State.INDO_BUSCAR, o)
	Clock.advance(city.drive_minutes(o.km_to_pickup))
	EventBus.car_drove.emit(o.km_to_pickup, o.pickup)
	await get_tree().create_timer(CONFIG.seconds_per_leg, false).timeout  # false = respeita a pausa

	Clock.advance(CONFIG.pickup_wait_minutes)
	_set_state(State.COM_PASSAGEIRO, o)
	_dialogue_running = false
	_dialogue_stars = 0
	EventBus.passenger_boarded.emit(o.passenger_id)  # dialogue pode ligar _dialogue_running aqui
	Clock.advance(city.drive_minutes(o.km_ride))
	EventBus.car_drove.emit(o.km_ride, o.dropoff)
	await get_tree().create_timer(CONFIG.seconds_per_leg, false).timeout
	while _dialogue_running:  # sem a feature dialogue, nunca liga e a corrida segue (AR9.5)
		await EventBus.dialogue_finished

	_set_state(State.ENTREGUE, o)
	EventBus.ride_finished.emit(o.fare_cents, o.km_to_pickup + o.km_ride)
	var text := "%s entregue: +$ %.2f" % [o.passenger_name, o.fare_cents / 100.0]
	if not o.is_private:  # corrida privada não passa pelo app: não tem nota
		var stars := _rate_ride()
		text += " · nota %d★" % roundi(stars)
	notice.emit(text)
	_set_state(State.OFERTA, null)
	if not _pending_private.is_empty():
		_start_private.call_deferred(_pending_private.pop_front())
	refresh_offers()


## Nota da corrida que acabou de terminar; atualiza a média do Lucas.
func _rate_ride() -> float:
	var s := GameState.data
	var score := RatingRules.ride_score(float(s.player["mood"]), float(s.car["wear"]),
			float(s.player["energy"]), _dialogue_stars, _rng.randf(), CONFIG)
	s.rating = RatingRules.updated_rating(s.rating, score, CONFIG)
	EventBus.rating_changed.emit(s.rating)
	return score


func _refresh_if_idle() -> void:
	if not is_busy():
		refresh_offers()


func _remove_from_agenda(ride_id: String) -> void:
	var agenda := GameState.data.agenda
	for i in range(agenda.size() - 1, -1, -1):
		if agenda[i]["id"] == ride_id:
			agenda.remove_at(i)


func _unmet_passengers() -> Array[String]:
	var ids: Array[String] = []
	for id in Catalog.unique_passenger_ids():
		if not GameState.data.has_met(id):
			ids.append(id)
	return ids


func _set_state(new_state: State, offer: RideOffer) -> void:
	state = new_state
	state_changed.emit(state, offer)
