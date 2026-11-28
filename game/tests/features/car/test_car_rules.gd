extends GutTest
## Combustível, guincho, desgaste e oficina (M7).

var car: CarData
var fuel: FuelData
var service: CarServiceConfig


func before_each() -> void:
	car = CarData.new()
	car.tank_liters = 40.0
	car.km_per_liter = 10.0
	car.wear_per_km = 0.01
	car.repair_cost_cents = 20000
	fuel = FuelData.new()
	fuel.price_per_liter_cents = 500
	service = CarServiceConfig.new()
	service.tow_fee_cents = 6000


func test_fuel_after_driving() -> void:
	assert_almost_eq(CarRules.fuel_after_driving(1.0, 100.0, car), 0.75, 0.0001)


func test_fuel_never_negative() -> void:
	assert_eq(CarRules.fuel_after_driving(0.1, 1000.0, car), 0.0)


func test_refuel_fills_tank_when_money_is_enough() -> void:
	# 0,5 do tanque = 20 L; 10 km até o posto = 1 L → chega com 19 L, completa 21 L
	var plan := CarRules.refuel_plan(0.5, 10.0, 100000, car, fuel, service)
	assert_true(plan["ok"])
	assert_false(plan["tow"])
	assert_almost_eq(plan["liters"], 21.0, 0.0001)
	assert_eq(plan["cost_cents"], 10500)
	assert_almost_eq(plan["final_fraction"], 1.0, 0.0001)


func test_refuel_limited_by_money() -> void:
	var plan := CarRules.refuel_plan(0.5, 0.0, 1234, car, fuel, service)  # $12,34 a $5/L → 2,4 L
	assert_true(plan["ok"])
	assert_almost_eq(plan["liters"], 2.4, 0.0001)
	assert_eq(plan["cost_cents"], 1200)


func test_refuel_fails_without_money() -> void:
	var plan := CarRules.refuel_plan(0.5, 0.0, 0, car, fuel, service)
	assert_false(plan["ok"])
	assert_eq(plan["reason"], "Sem dinheiro para abastecer")


func test_tow_when_fuel_cannot_reach_station() -> void:
	var plan := CarRules.refuel_plan(0.0, 50.0, 10000, car, fuel, service)
	assert_true(plan["ok"])
	assert_true(plan["tow"])
	assert_eq(plan["tow_cost_cents"], 6000)
	assert_almost_eq(plan["liters"], 8.0, 0.0001, "sobram $40 para 8 L")
	assert_eq(plan["cost_cents"], 10000)


func test_tow_without_money_fails() -> void:
	var plan := CarRules.refuel_plan(0.0, 50.0, 5999, car, fuel, service)
	assert_false(plan["ok"])
	assert_eq(plan["reason"], "Sem combustível e sem dinheiro para o guincho")


func test_refuel_with_full_tank() -> void:
	var plan := CarRules.refuel_plan(1.0, 0.0, 100000, car, fuel, service)
	assert_false(plan["ok"])
	assert_eq(plan["reason"], "Tanque já está cheio")


func test_can_drive() -> void:
	assert_true(CarRules.can_drive(0.025, 10.0, car), "1 L dá exatamente 10 km")
	assert_false(CarRules.can_drive(0.02, 10.0, car))


func test_wear_and_breakdown() -> void:
	assert_almost_eq(CarRules.wear_after_driving(0.0, 30.0, car), 0.3, 0.0001)
	assert_eq(CarRules.wear_after_driving(0.95, 30.0, car), 1.0, "não passa de 100%")
	assert_true(CarRules.is_broken(1.0))
	assert_false(CarRules.is_broken(0.99))


func test_repair_cost_is_proportional() -> void:
	assert_eq(CarRules.repair_cost(0.25, car), 5000)
	assert_eq(CarRules.repair_cost(1.0, car), 20000)
