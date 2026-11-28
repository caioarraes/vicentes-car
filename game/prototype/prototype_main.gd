extends Control
## Cena de COMPOSIÇÃO do protótipo (Fases 1–3). Sem arte (A3).
## É o único lugar que conhece várias features: cria os systems, liga as views e
## encadeia ações que cruzam features (ex.: dirigir até a lanchonete e comer). (AR9)

const FONT_SIZE := 8
const AUTOSAVE_SLOT := 0
const MANUAL_SLOT := 1
const MAIN_MENU := "res://ui/menus/main_menu.tscn"

var _rides: RideSystem
var _car: CarSystem
var _player: PlayerSystem
var _economy: EconomySystem
var _city: CityView
var _offers: RideOffersView
var _hud: Label
var _hud2: Label
var _notice: Label
var _overlay: PanelContainer
var _overlay_text: Label
var _overlay_continue: Button
var _overlay_load: Button
var _actions: Array[Button] = []
var _paid_off_shown := false
var _ending_id := ""
var _pause: PauseMenu


func _ready() -> void:
	_rides = RideSystem.new()
	_car = CarSystem.new()
	_player = PlayerSystem.new()
	_economy = EconomySystem.new()
	for system: Node in [_economy, _player, StorySystem.new(), DialogueBridge.new(), _car, _rides, AudioSystem.new()]:
		add_child(system)

	_hud = _label(Vector2(4, 1), Vector2(472, 10))
	_hud2 = _label(Vector2(4, 11), Vector2(472, 10))

	_city = CityView.new()
	_city.position = Vector2(8, 26)
	add_child(_city)

	var actions := GridContainer.new()
	actions.columns = 5
	actions.position = Vector2(4, 214)
	actions.size = Vector2(472, 26)
	actions.add_theme_constant_override("h_separation", 2)
	actions.add_theme_constant_override("v_separation", 2)
	add_child(actions)
	var city := Catalog.city()
	_action(actions, "Esperar +10 min", _rides.wait_for_offers)
	_action(actions, "Abastecer (P)", _car.refuel_at_station)
	_action(actions, "Comer (L) $15", func() -> void: _go_and(city.diner, _player.eat))
	_action(actions, "Dormir (C) até 7h", func() -> void: _go_and(city.home, _player.sleep))
	_action(actions, "Oficina (O)", _car.repair_at_workshop)
	_action(actions, "Adiantar $100", _economy.pay_extra)
	_action(actions, "Folga (F) 4 h", func() -> void: _go_and(city.park, _player.take_break))
	_action(actions, "Salvar", func() -> void: _say("Salvo." if SaveManager.save_game(MANUAL_SLOT) else "Falha ao salvar."))
	_action(actions, "Carregar", func() -> void: _say("Carregado." if SaveManager.load_game(MANUAL_SLOT) else "Nenhum save manual."))
	_action(actions, "Novo jogo", _new_game)

	_notice = _label(Vector2(4, 250), Vector2(472, 20))

	var panel := ScrollContainer.new()
	panel.position = Vector2(258, 24)
	panel.size = Vector2(218, 186)
	panel.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(panel)
	_offers = RideOffersView.new()
	_offers.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(_offers)
	_offers.setup(_rides)

	var agenda := AgendaView.new()
	agenda.position = Vector2(4, 188)
	agenda.size = Vector2(250, 24)
	add_child(agenda)

	_build_overlay()

	# Ligações entre features — só aqui, na composição.
	_offers.offer_focused.connect(func(o: RideOffer) -> void:
		if not _rides.is_busy(): _city.set_markers(o.pickup, o.dropoff))
	_offers.offer_unfocused.connect(func() -> void:
		if not _rides.is_busy(): _city.clear_markers())
	_rides.state_changed.connect(_on_ride_state)
	for source: Node in [_rides, _car, _player, _economy]:
		source.notice.connect(_say)
	EventBus.private_ride_scheduled.connect(func(id: String) -> void:
		var ride := Catalog.private_ride(id)
		if ride: _say("[celular] " + ride.message))
	EventBus.game_over.connect(_on_game_over)
	EventBus.ending_reached.connect(_on_ending_reached)
	EventBus.dialogue_finished.connect(_on_dialogue_finished)
	EventBus.day_ended.connect(func(_d: int) -> void: SaveManager.save_game.call_deferred(AUTOSAVE_SLOT))

	EventBus.time_advanced.connect(_refresh_hud.unbind(2))
	EventBus.money_changed.connect(_refresh_hud.unbind(2))
	EventBus.car_changed.connect(_refresh_hud)
	EventBus.player_changed.connect(_refresh_hud)
	EventBus.rating_changed.connect(_refresh_hud.unbind(1))
	EventBus.state_replaced.connect(_refresh_hud)
	# Fecha o dia depois do relógio andar: atualiza de novo quando economy terminar (contas, avisos).
	EventBus.day_ended.connect(func(_d: int) -> void: _refresh_hud.call_deferred())
	EventBus.game_over.connect(func(_r: String) -> void: _refresh_hud())

	_pause = PauseMenu.new()
	_pause.position = Vector2(170, 60)
	_pause.save_requested.connect(func() -> void: _say("Salvo." if SaveManager.save_game(MANUAL_SLOT) else "Falha ao salvar."))
	_pause.main_menu_requested.connect(func() -> void: get_tree().change_scene_to_file(MAIN_MENU))
	add_child(_pause)

	if LaunchIntent.continue_autosave:
		LaunchIntent.continue_autosave = false
		_continue_autosave.call_deferred()
	else:
		_new_game.call_deferred()


func _continue_autosave() -> void:
	if SaveManager.load_game(AUTOSAVE_SLOT):
		_say("Continuando do começo do último dia.")
	else:
		_new_game()


func _new_game() -> void:
	_overlay.hide()
	_paid_off_shown = false
	_ending_id = ""
	GameState.start_new_game()
	_refresh_hud()


## Leva o carro até [param place] e, se chegou, faz [param then]. Ex.: lanchonete → comer.
func _go_and(place: Vector2i, then: Callable) -> void:
	if _rides.is_busy():
		return
	if _car.drive_to(place):
		then.call()


func _on_ride_state(state: RideSystem.State, offer: RideOffer) -> void:
	var busy := state != RideSystem.State.OFERTA
	for b in _actions:
		b.disabled = busy
	if busy and offer:
		_city.set_markers(offer.pickup, offer.dropoff)
	else:
		_city.clear_markers()


func _refresh_hud() -> void:
	var s := GameState.data
	var car := Catalog.car(str(s.car["id"]))
	var fuel := Catalog.fuel(car.fuel_id)
	var p := s.player
	_hud.text = "%s | $ %.2f | %s: %.1f L (%.0f km), desgaste %d%% | %s $ %.2f/L" % [
		s.get_time_label(), s.money_cents / 100.0, car.display_name,
		car.liters_in_tank(float(s.car["fuel"])), car.range_km(float(s.car["fuel"])),
		roundi(float(s.car["wear"]) * 100.0), fuel.display_name, fuel.price_per_liter_cents / 100.0]
	_hud2.text = "Nota %.1f★ | Energia %d · Fome %d · Humor %d · Saúde %d | Dívida $ %.2f · parcela $ %.2f no fim do dia %d · avisos %d/%d" % [
		s.rating, roundi(p["energy"]), roundi(p["hunger"]), roundi(p["mood"]), roundi(p["health"]),
		s.debt_cents / 100.0, _economy.installment_cents() / 100.0, _economy.next_installment_day(),
		s.debt_strikes, EconomySystem.CONFIG.max_strikes]


func _on_game_over(reason: String) -> void:
	_overlay_text.text = "FIM DE JOGO\n%s\n\n(Não é um final: volte ao começo do último dia.)" % reason
	_overlay_continue.hide()
	_overlay_load.show()
	_overlay.show()


## A história escolheu o final; a tela de fim aparece quando a cena acabar.
func _on_ending_reached(ending_id: String) -> void:
	_ending_id = ending_id
	_refresh_hud()


func _on_dialogue_finished(timeline_id: String) -> void:
	if _ending_id == "" or timeline_id != "final_" + _ending_id or _paid_off_shown:
		return
	_paid_off_shown = true
	var names := {"bom": "FINAL BOM", "agridoce": "FINAL AGRIDOCE", "frio": "FINAL FRIO"}
	_overlay_text.text = "%s\nA dívida do Vicente está paga.\nObrigado por jogar a demo! Você pode continuar em modo livre." % names.get(_ending_id, "FIM")
	_overlay_continue.show()
	_overlay_load.hide()
	_overlay.show()


## Fechar a janela passa pelo AppQuit (contorno do crash do Dialogic ao sair).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		AppQuit.quit(get_tree())


## Atalhos de teste (só em builds de debug, nunca no jogo exportado).
func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not event is InputEventKey or not event.pressed:
		return
	if event.keycode == KEY_F9:  # quitar a dívida para ver o final
		GameState.data.debt_cents = 0
		EventBus.debt_paid_off.emit()
		_say("[debug] Dívida quitada (F9).")


func _build_overlay() -> void:
	_overlay = PanelContainer.new()
	UiStyle.apply_panel(_overlay)
	_overlay.position = Vector2(90, 70)
	_overlay.size = Vector2(300, 120)
	_overlay.hide()
	add_child(_overlay)
	var box := VBoxContainer.new()
	_overlay.add_child(box)
	_overlay_text = Label.new()
	_overlay_text.add_theme_font_size_override("font_size", FONT_SIZE)
	_overlay_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_overlay_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_text.custom_minimum_size = Vector2(290, 60)
	box.add_child(_overlay_text)
	_overlay_load = _overlay_button(box, "Carregar o começo do último dia", func() -> void:
		_overlay.hide()
		_say("Voltou ao começo do dia." if SaveManager.load_game(AUTOSAVE_SLOT) else "Não há autosave."))
	_overlay_button(box, "Novo jogo", _new_game)
	_overlay_continue = _overlay_button(box, "Continuar (modo livre)", _overlay.hide)


func _overlay_button(parent: Node, text: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", FONT_SIZE)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b


func _say(text: String) -> void:
	_notice.text = text
	print("[proto] ", text)


func _label(pos: Vector2, size_px: Vector2) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = size_px
	l.add_theme_font_size_override("font_size", FONT_SIZE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(l)
	return l


func _action(parent: Node, text: String, callback: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", FONT_SIZE)
	b.custom_minimum_size = Vector2(92, 12)
	b.pressed.connect(callback)
	parent.add_child(b)
	_actions.append(b)
