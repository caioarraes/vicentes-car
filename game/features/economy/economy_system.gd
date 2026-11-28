class_name EconomySystem
extends Node
## Porta de entrada da feature economy (AR9.3). Único lugar que muda o saldo e a dívida.
## Fim de cada dia: aluguel do carro (e da casa a cada 7 dias); a cada 7 dias, a parcela do Vargas (M5).

signal notice(text: String)

const CONFIG := preload("res://features/economy/data/economy_config.tres")

var _earned_today: int = 0
var _rng := RandomNumberGenerator.new()
var _spent_today: int = 0


func _ready() -> void:
	_rng.randomize()
	EventBus.ride_finished.connect(_on_ride_finished)
	EventBus.money_spent.connect(func(cents: int, _reason: String) -> void: _spend(absi(cents)))
	EventBus.tip_received.connect(_on_tip)
	EventBus.day_ended.connect(_close_day)
	EventBus.state_replaced.connect(_reset_day_totals)


func _reset_day_totals() -> void:
	_earned_today = 0
	_spent_today = 0


## Próximo dia de parcela, a partir do dia atual.
func next_installment_day() -> int:
	var every := maxi(CONFIG.installment_every_days, 1)
	var day := GameState.data.get_day()
	return ceili(day / float(every)) * every


func installment_cents() -> int:
	return mini(CONFIG.installment_cents, GameState.data.debt_cents)


## Botão "pagar a mais": adianta parte da dívida.
func pay_extra() -> void:
	var s := GameState.data
	var r := EconomyRules.pay_extra(s.money_cents, s.debt_cents, CONFIG.extra_payment_cents)
	if r["paid"] == 0:
		notice.emit("Sem dinheiro (ou sem dívida) para adiantar.")
		return
	_set_money(r["money"])
	s.debt_cents = r["debt"]
	_spent_today += r["paid"]
	notice.emit("Adiantou $ %.2f ao Vargas." % (r["paid"] / 100.0))
	_check_paid_off()


## Corrida paga. Corridas do app (tarifa > 0) podem render gorjeta conforme o humor.
## Passageiros com conversa dão a gorjeta pela conversa (tip_received), então podem somar as duas.
func _on_ride_finished(fare_cents: int, _km: float) -> void:
	_gain(fare_cents)
	if fare_cents <= 0:
		return
	var tip := EconomyRules.app_ride_tip(float(GameState.data.player["mood"]), _rng.randf(), _rng.randf(), CONFIG)
	if tip > 0:
		_gain(tip)
		notice.emit("Gorjeta do passageiro: +$ %.2f" % (tip / 100.0))


func _on_tip(cents: int) -> void:
	var tip := EconomyRules.tip_after_mood(cents, float(GameState.data.player["mood"]), CONFIG)
	_gain(tip)
	if tip < cents:
		notice.emit("Gorjeta: +$ %.2f (seu mau humor custou $ %.2f)" % [tip / 100.0, (cents - tip) / 100.0])
	else:
		notice.emit("Gorjeta: +$ %.2f" % (tip / 100.0))


func _close_day(day: int) -> void:
	var s := GameState.data
	var lines: Array[String] = ["Fim do dia %d: ganhou $ %.2f, gastou $ %.2f." % [
			day, _earned_today / 100.0, _spent_today / 100.0]]

	var car := Catalog.car(str(s.car["id"]))
	var bills := EconomyRules.bills_for_day(day, car.daily_rent_cents, CONFIG)
	var r := EconomyRules.charge_bills(s.money_cents, s.debt_cents, bills, CONFIG)
	_set_money(r["money"])
	s.debt_cents = r["debt"]
	lines.append("Contas $ %.2f." % (bills / 100.0))
	if r["added_to_debt"] > 0:
		lines.append("Faltou dinheiro: +$ %.2f na dívida." % (r["added_to_debt"] / 100.0))

	if EconomyRules.is_installment_day(day, CONFIG):
		var i := EconomyRules.installment(s.money_cents, s.debt_cents, s.debt_strikes, CONFIG)
		_set_money(i["money"])
		s.debt_cents = i["debt"]
		s.debt_strikes = i["strikes"]
		if i["missed"]:
			lines.append("PARCELA NÃO PAGA. Aviso %d de %d do Vargas." % [s.debt_strikes, CONFIG.max_strikes])
		elif i["paid"] > 0:
			lines.append("Parcela de $ %.2f paga ao Vargas." % (i["paid"] / 100.0))
		if i["game_over"]:
			notice.emit(" ".join(lines))
			EventBus.game_over.emit("O Vargas tomou o carro e a casa: %d parcelas atrasadas." % s.debt_strikes)
			return

	_reset_day_totals()
	notice.emit(" ".join(lines))
	_check_paid_off()


func _gain(cents: int) -> void:
	if cents <= 0:
		return
	_earned_today += cents
	_set_money(GameState.data.money_cents + cents)


## Gasto pedido por outra feature. O protótipo não deixa ficar negativo: quem pede checa antes.
func _spend(cents: int) -> void:
	if cents <= 0:
		return
	_spent_today += cents
	_set_money(maxi(0, GameState.data.money_cents - cents))


func _set_money(new_cents: int) -> void:
	var s := GameState.data
	var old := s.money_cents
	if old == new_cents:
		return
	s.money_cents = new_cents
	EventBus.money_changed.emit(old, new_cents)


func _check_paid_off() -> void:
	if GameState.data.debt_cents <= 0:
		EventBus.debt_paid_off.emit()
