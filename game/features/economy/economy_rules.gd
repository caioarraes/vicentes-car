class_name EconomyRules
extends RefCounted
## Regras puras de contas e dívida (M5, AR2). Testadas em tests/features/economy/.
## Dinheiro nunca fica negativo: o que não dá para pagar vira dívida com o Vargas.


## Quanto vence no fim do dia [param day] (sem a parcela da dívida).
static func bills_for_day(day: int, car_daily_rent: int, cfg: EconomyConfig) -> int:
	var total := car_daily_rent
	if cfg.house_rent_every_days > 0 and day % cfg.house_rent_every_days == 0:
		total += cfg.house_rent_cents
	return total


static func is_installment_day(day: int, cfg: EconomyConfig) -> bool:
	return cfg.installment_every_days > 0 and day % cfg.installment_every_days == 0


## Paga [param amount] com o dinheiro que tiver; o resto vira dívida com juros.
## Retorna {"money", "debt", "paid", "added_to_debt"}.
static func charge_bills(money: int, debt: int, amount: int, cfg: EconomyConfig) -> Dictionary:
	var paid := mini(maxi(money, 0), maxi(amount, 0))
	var unpaid := maxi(amount, 0) - paid
	var added := unpaid + roundi(unpaid * cfg.unpaid_bill_interest)
	return {"money": money - paid, "debt": debt + added, "paid": paid, "added_to_debt": added}


## Cobra a parcela. Sem dinheiro para ela inteira: não paga, leva multa e um "aviso" (strike).
## Retorna {"money", "debt", "strikes", "paid", "missed", "game_over"}.
static func installment(money: int, debt: int, strikes: int, cfg: EconomyConfig) -> Dictionary:
	var r := {"money": money, "debt": debt, "strikes": strikes, "paid": 0, "missed": false, "game_over": false}
	var due := mini(cfg.installment_cents, debt)
	if due <= 0:
		return r
	if money >= due:
		r["money"] = money - due
		r["debt"] = debt - due
		r["paid"] = due
		return r
	r["missed"] = true
	r["strikes"] = strikes + 1
	r["debt"] = debt + roundi(cfg.installment_cents * cfg.late_fee_fraction)
	r["game_over"] = r["strikes"] >= cfg.max_strikes
	return r


## Adianta até [param amount] da dívida. Retorna {"money", "debt", "paid"}.
static func pay_extra(money: int, debt: int, amount: int) -> Dictionary:
	var paid := mini(mini(maxi(money, 0), maxi(amount, 0)), maxi(debt, 0))
	return {"money": money - paid, "debt": debt - paid, "paid": paid}


## Gorjeta de uma corrida comum do app. [param chance_roll] e [param amount_roll] em 0–1
## (vêm de um RandomNumberGenerator; injetados para testar). Humor alto = gorjeta mais frequente.
static func app_ride_tip(mood: float, chance_roll: float, amount_roll: float, cfg: EconomyConfig) -> int:
	if chance_roll >= clampf(mood / 100.0, 0.0, 1.0):
		return 0
	var cents := roundi(lerpf(cfg.app_tip_min_cents, cfg.app_tip_max_cents, clampf(amount_roll, 0.0, 1.0)))
	return tip_after_mood(cents, mood, cfg)


## Gorjeta efetiva conforme o humor do Lucas.
static func tip_after_mood(cents: int, mood: float, cfg: EconomyConfig) -> int:
	if mood < cfg.low_mood_threshold:
		return roundi(cents * cfg.low_mood_tip_multiplier)
	return cents
