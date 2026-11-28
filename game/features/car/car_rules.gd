class_name CarRules
extends RefCounted
## Regras puras do carro: combustível, guincho, desgaste e oficina (M7, AR2).
## Testadas em tests/features/car/.


static func fuel_after_driving(fraction: float, km: float, car: CarData) -> float:
	if car.tank_liters <= 0.0:
		return 0.0
	return maxf(0.0, clampf(fraction, 0.0, 1.0) - car.liters_for_km(km) / car.tank_liters)


static func can_drive(fraction: float, km: float, car: CarData) -> bool:
	return car.liters_in_tank(fraction) + 0.0001 >= car.liters_for_km(km)


## Plano de ir ao posto e encher o tanque com o dinheiro disponível.
## Se o combustível não der para chegar, chama o guincho (taxa) em vez de dirigir.
## Retorna {"ok", "reason", "tow", "liters", "fuel_cost_cents", "tow_cost_cents", "cost_cents",
##          "arrive_fraction", "final_fraction"}
static func refuel_plan(fraction: float, km_to_station: float, money_cents: int,
		car: CarData, fuel: FuelData, service: CarServiceConfig) -> Dictionary:
	var plan := {"ok": false, "reason": "", "tow": false, "liters": 0.0, "fuel_cost_cents": 0,
			"tow_cost_cents": 0, "cost_cents": 0, "arrive_fraction": fraction, "final_fraction": fraction}
	var money := maxi(money_cents, 0)

	if can_drive(fraction, km_to_station, car):
		plan["arrive_fraction"] = fuel_after_driving(fraction, km_to_station, car)
	else:
		if money < service.tow_fee_cents:
			plan["reason"] = "Sem combustível e sem dinheiro para o guincho"
			return plan
		plan["tow"] = true
		plan["tow_cost_cents"] = service.tow_fee_cents
		money -= service.tow_fee_cents
	var arrive: float = plan["arrive_fraction"]
	plan["final_fraction"] = arrive

	var to_fill := car.tank_liters - car.liters_in_tank(arrive)
	var liters := 0.0
	if to_fill > 0.01 and fuel.price_per_liter_cents > 0:
		var affordable := float(money) / fuel.price_per_liter_cents
		liters = minf(to_fill, floorf(affordable * 10.0) / 10.0)  # bomba em décimos de litro
		liters = maxf(liters, 0.0)

	if liters <= 0.0 and not plan["tow"]:
		plan["reason"] = "Tanque já está cheio" if to_fill <= 0.01 else "Sem dinheiro para abastecer"
		return plan

	plan["ok"] = true
	plan["liters"] = liters
	plan["fuel_cost_cents"] = fuel.cost_cents(liters)
	plan["cost_cents"] = plan["fuel_cost_cents"] + plan["tow_cost_cents"]
	plan["final_fraction"] = clampf((car.liters_in_tank(arrive) + liters) / car.tank_liters, 0.0, 1.0)
	return plan


static func wear_after_driving(wear: float, km: float, car: CarData) -> float:
	return clampf(wear + maxf(km, 0.0) * car.wear_per_km, 0.0, 1.0)


static func is_broken(wear: float) -> bool:
	return wear >= 1.0


static func repair_cost(wear: float, car: CarData) -> int:
	return roundi(clampf(wear, 0.0, 1.0) * car.repair_cost_cents)
