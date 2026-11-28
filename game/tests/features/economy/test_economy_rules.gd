extends GutTest
## Contas, parcela do Vargas, multa, avisos e derrota (M5).

var cfg: EconomyConfig


func before_each() -> void:
	cfg = EconomyConfig.new()
	cfg.installment_cents = 60000
	cfg.installment_every_days = 7
	cfg.late_fee_fraction = 0.1
	cfg.max_strikes = 2
	cfg.house_rent_cents = 15000
	cfg.house_rent_every_days = 7
	cfg.unpaid_bill_interest = 0.2
	cfg.low_mood_threshold = 30.0
	cfg.low_mood_tip_multiplier = 0.5


func test_bills_for_day() -> void:
	assert_eq(EconomyRules.bills_for_day(3, 5000, cfg), 5000, "dia comum: só o carro")
	assert_eq(EconomyRules.bills_for_day(7, 5000, cfg), 20000, "dia 7: carro + casa")


func test_installment_days() -> void:
	assert_true(EconomyRules.is_installment_day(7, cfg))
	assert_true(EconomyRules.is_installment_day(14, cfg))
	assert_false(EconomyRules.is_installment_day(6, cfg))


func test_charge_bills_with_enough_money() -> void:
	var r := EconomyRules.charge_bills(10000, 900000, 5000, cfg)
	assert_eq(r, {"money": 5000, "debt": 900000, "paid": 5000, "added_to_debt": 0})


func test_unpaid_bills_become_debt_with_interest() -> void:
	var r := EconomyRules.charge_bills(2000, 900000, 5000, cfg)
	assert_eq(r["money"], 0, "dinheiro nunca fica negativo")
	assert_eq(r["paid"], 2000)
	assert_eq(r["added_to_debt"], 3600, "faltaram $30 + 20% de juros")
	assert_eq(r["debt"], 903600)


func test_installment_paid() -> void:
	var r := EconomyRules.installment(70000, 900000, 0, cfg)
	assert_eq(r["money"], 10000)
	assert_eq(r["debt"], 840000)
	assert_false(r["missed"])
	assert_false(r["game_over"])


func test_installment_missed_gives_strike_and_fee() -> void:
	var r := EconomyRules.installment(59999, 900000, 0, cfg)
	assert_true(r["missed"])
	assert_eq(r["money"], 59999, "parcela incompleta não é cobrada")
	assert_eq(r["strikes"], 1)
	assert_eq(r["debt"], 906000)
	assert_false(r["game_over"])


func test_second_missed_installment_is_game_over() -> void:
	var r := EconomyRules.installment(0, 900000, 1, cfg)
	assert_eq(r["strikes"], 2)
	assert_true(r["game_over"])


func test_last_installment_is_only_what_is_left() -> void:
	var r := EconomyRules.installment(100000, 25000, 0, cfg)
	assert_eq(r["paid"], 25000)
	assert_eq(r["debt"], 0)


func test_pay_extra() -> void:
	assert_eq(EconomyRules.pay_extra(15000, 900000, 10000), {"money": 5000, "debt": 890000, "paid": 10000})
	assert_eq(EconomyRules.pay_extra(3000, 900000, 10000)["paid"], 3000, "paga o que tiver")
	assert_eq(EconomyRules.pay_extra(15000, 4000, 10000)["paid"], 4000, "não paga mais que a dívida")


func test_app_ride_tip_depends_on_mood() -> void:
	cfg.app_tip_min_cents = 100
	cfg.app_tip_max_cents = 400
	assert_eq(EconomyRules.app_ride_tip(80.0, 0.5, 0.0, cfg), 100, "sorteio 0,5 < humor 0,8: dá gorjeta mínima")
	assert_eq(EconomyRules.app_ride_tip(80.0, 0.5, 1.0, cfg), 400, "gorjeta máxima")
	assert_eq(EconomyRules.app_ride_tip(40.0, 0.5, 1.0, cfg), 0, "sorteio 0,5 ≥ humor 0,4: sem gorjeta")
	assert_eq(EconomyRules.app_ride_tip(20.0, 0.1, 1.0, cfg), 200, "humor baixo: metade")


func test_low_mood_halves_tips() -> void:
	assert_eq(EconomyRules.tip_after_mood(500, 50.0, cfg), 500)
	assert_eq(EconomyRules.tip_after_mood(500, 20.0, cfg), 250)
