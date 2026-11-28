class_name RideOffersView
extends VBoxContainer
## View das ofertas do app (M8). Placeholder sem arte (A3).
## Recebe o RideSystem da cena de composição via setup().

## Para a cena de composição destacar no mapa (sem esta view conhecer o mapa).
signal offer_focused(offer: RideOffer)
signal offer_unfocused

const FONT_SIZE := 8

var _system: RideSystem
var _status: Label


func setup(system: RideSystem) -> void:
	_system = system
	_system.offers_changed.connect(_rebuild)
	_system.state_changed.connect(_on_state_changed)
	_rebuild(_system.offers)


func _ready() -> void:
	add_theme_constant_override("separation", 2)
	_status = Label.new()
	_status.add_theme_font_size_override("font_size", FONT_SIZE)
	add_child(_status)


func _on_state_changed(state: RideSystem.State, offer: RideOffer) -> void:
	match state:
		RideSystem.State.INDO_BUSCAR when offer.is_private:
			_status.text = "Corrida marcada: indo buscar %s..." % offer.passenger_name
		RideSystem.State.INDO_BUSCAR:
			_status.text = "Indo buscar %s (#%d)..." % [offer.passenger_name, offer.id]
		RideSystem.State.COM_PASSAGEIRO:
			_status.text = "Levando %s..." % offer.passenger_name
		RideSystem.State.ENTREGUE:
			_status.text = "Entregue!"
		_:
			_status.text = "App: ofertas"
	for child in get_children():
		if child is Button:
			child.disabled = state != RideSystem.State.OFERTA or not child.get_meta("feasible", true)


func _rebuild(offers: Array[RideOffer]) -> void:
	for child in get_children():
		if child is Button:
			child.queue_free()
	if _system.block_reason != "":
		_status.text = _system.block_reason
	elif offers.is_empty():
		_status.text = "App: nenhuma oferta antes da próxima corrida marcada"
	else:
		_status.text = "App: ofertas"
	for o in offers:
		add_child(_make_offer_button(o))


func _make_offer_button(o: RideOffer) -> Button:
	var b := Button.new()
	b.add_theme_font_size_override("font_size", FONT_SIZE)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var who := ("★ " + o.passenger_name) if o.named else o.passenger_name
	var text := "#%d %s · ida %.1f · corrida %.1f km · %d min\n$ %.2f − comb. $ %.2f = lucro $ %.2f" % [
			o.id, who, o.km_to_pickup, o.km_ride, o.minutes_total,
			o.fare_cents / 100.0, o.fuel_cost_cents / 100.0, o.profit_cents() / 100.0]
	if not o.feasible:
		text += "\n✕ " + o.blocked_reason
	b.text = text
	b.set_meta("feasible", o.feasible)
	b.disabled = not o.feasible or _system.is_busy()
	b.pressed.connect(func() -> void: _system.accept(o.id))
	b.mouse_entered.connect(func() -> void: offer_focused.emit(o))
	b.mouse_exited.connect(func() -> void: offer_unfocused.emit())
	return b
