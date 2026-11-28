extends GutTest
## Ofertas do app: preço, custo da ida (M8), combustível e filtro da agenda (M11).

var car: CarData
var fuel: FuelData
var city: CityLayout
var cfg: RideConfig


func before_each() -> void:
	car = CarData.new()
	car.tank_liters = 40.0
	car.km_per_liter = 10.0
	fuel = FuelData.new()
	fuel.price_per_liter_cents = 500
	city = CityLayout.new()
	city.width_blocks = 10
	city.height_blocks = 10
	city.km_per_block = 1.0
	city.minutes_per_km = 2.0
	city.gas_station = Vector2i(0, 0)
	cfg = RideConfig.new()
	cfg.base_fare_cents = 500
	cfg.per_km_cents = 200
	cfg.pickup_wait_minutes = 3
	cfg.offers_count = 3
	cfg.min_ride_km = 1.0
	cfg.max_pickup_km = 4.0


func _empty_agenda() -> Array[Dictionary]:
	var a: Array[Dictionary] = []
	return a


func test_work_block_reason() -> void:
	cfg.min_energy_to_work = 15.0
	assert_eq(RideRules.work_block_reason(50.0, 0.3, cfg), "")
	assert_eq(RideRules.work_block_reason(10.0, 0.3, cfg), RideRules.REASON_TIRED)
	assert_eq(RideRules.work_block_reason(50.0, 1.0, cfg), RideRules.REASON_BROKEN)


func test_fare() -> void:
	assert_eq(RideRules.fare_cents(3.0, cfg), 1100)


func test_build_offer_counts_unpaid_trip_to_pickup() -> void:
	# carro em (0,0), passageiro em (2,0) = 2 km de ida; corrida até (2,3) = 3 km
	var o := RideRules.build_offer(1, 600, Vector2i(0, 0), Vector2i(2, 0), Vector2i(2, 3),
			1.0, car, fuel, city, cfg)
	assert_eq(o.km_to_pickup, 2.0)
	assert_eq(o.km_ride, 3.0)
	assert_eq(o.fare_cents, 1100, "só a corrida é paga")
	assert_eq(o.fuel_cost_cents, 250, "5 km / 10 km/L × $5/L: a ida também gasta")
	assert_eq(o.profit_cents(), 850)
	assert_eq(o.minutes_total, 4 + 3 + 6)
	assert_eq(o.end_time, 600 + 13)
	assert_true(o.feasible)


func test_offer_blocked_when_fuel_cannot_cover_ride_plus_way_to_station() -> void:
	# precisa 0,5 L (5 km) + volta ao posto de (2,3) = 5 km → 0,5 L. Total 1,0 L.
	var fraction_0_9_liters := 0.9 / 40.0
	var o := RideRules.build_offer(1, 0, Vector2i(0, 0), Vector2i(2, 0), Vector2i(2, 3),
			fraction_0_9_liters, car, fuel, city, cfg)
	assert_false(o.feasible)
	assert_eq(o.blocked_reason, RideRules.REASON_FUEL)


func test_next_private_ride_time() -> void:
	var agenda: Array[Dictionary] = [{"id": "a", "time_minutes": 900}, {"id": "b", "time_minutes": 700}, {"id": "c", "time_minutes": 100}]
	assert_eq(RideRules.next_private_ride_time(500, agenda), 700)
	assert_eq(RideRules.next_private_ride_time(1000, agenda), -1)


func test_generate_offers_respects_count_and_limits() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var car_pos := Vector2i(5, 5)
	var offers := RideRules.generate_offers(rng, 10, 0, _empty_agenda(), car_pos, 1.0, car, fuel, city, cfg)
	assert_eq(offers.size(), 3)
	for i in offers.size():
		var o := offers[i]
		assert_eq(o.id, 10 + i)
		assert_lte(o.km_to_pickup, cfg.max_pickup_km)
		assert_gte(o.km_ride, cfg.min_ride_km)


func test_generate_offers_never_conflicts_with_private_ride() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var agenda: Array[Dictionary] = [{"id": "historia", "time_minutes": 25}]
	for run in 20:
		var offers := RideRules.generate_offers(rng, 1, 0, agenda, Vector2i(5, 5), 1.0, car, fuel, city, cfg)
		for o in offers:
			assert_lte(o.end_time, 25, "M11: nenhuma oferta termina depois da corrida privada")


func test_pick_passenger() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var pool: Array[String] = ["celia"]
	var empty: Array[String] = []
	assert_eq(RideRules.pick_passenger(rng, pool, 1.0), "celia")
	assert_eq(RideRules.pick_passenger(rng, pool, 0.0), "generico")
	assert_eq(RideRules.pick_passenger(rng, empty, 1.0), "generico")


func test_named_passenger_appears_at_most_once_per_list() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	cfg.named_passenger_chance = 1.0
	var pool: Array[String] = ["celia", "diego"]
	for run in 20:
		var offers := RideRules.generate_offers(rng, 1, 0, _empty_agenda(), Vector2i(5, 5), 1.0,
				car, fuel, city, cfg, pool)
		var ids := offers.map(func(o: RideOffer) -> String: return o.passenger_id)
		assert_eq(ids.count("celia"), 1)
		assert_eq(ids.count("diego"), 1)
		assert_eq(ids.count("generico"), 1, "com o pool vazio, o resto é genérico")


func test_generate_offers_can_return_empty_when_no_time_before_private_ride() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var agenda: Array[Dictionary] = [{"id": "historia", "time_minutes": 5}]
	var offers := RideRules.generate_offers(rng, 1, 0, agenda, Vector2i(5, 5), 1.0, car, fuel, city, cfg)
	assert_eq(offers.size(), 0)
