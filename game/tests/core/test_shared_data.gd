extends GutTest
## Dados compartilhados do core: cidade em grade (A2), carro, combustível e catálogo.


func test_city_distance_is_manhattan() -> void:
	var city := CityLayout.new()
	city.km_per_block = 0.5
	assert_eq(city.distance_km(Vector2i(1, 1), Vector2i(4, 3)), 2.5)


func test_city_drive_minutes_rounds_up() -> void:
	var city := CityLayout.new()
	city.minutes_per_km = 2.0
	assert_eq(city.drive_minutes(1.2), 3)
	assert_eq(city.drive_minutes(0.0), 0)


func test_city_random_point_is_inside() -> void:
	var city := CityLayout.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 100:
		assert_true(city.is_inside(city.random_point(rng)))


func test_city_path_corners_is_an_l() -> void:
	var city := CityLayout.new()
	assert_eq(city.path_corners(Vector2i(0, 0), Vector2i(3, 2)),
			[Vector2i(0, 0), Vector2i(3, 0), Vector2i(3, 2)] as Array[Vector2i])
	assert_eq(city.path_corners(Vector2i(0, 0), Vector2i(3, 0)),
			[Vector2i(0, 0), Vector2i(3, 0)] as Array[Vector2i])


func test_car_liters_and_range() -> void:
	var car := CarData.new()
	car.tank_liters = 40.0
	car.km_per_liter = 12.0
	assert_almost_eq(car.liters_for_km(24.0), 2.0, 0.0001)
	assert_almost_eq(car.range_km(0.5), 240.0, 0.0001)


func test_fuel_cost() -> void:
	var fuel := FuelData.new()
	fuel.price_per_liter_cents = 410
	assert_eq(fuel.cost_cents(2.5), 1025)


func test_catalog_unknown_car_falls_back() -> void:
	assert_eq(Catalog.car("nao_existe").id, Catalog.DEFAULT_CAR)
	assert_push_error_count(1)


func test_catalog_cars_point_to_existing_fuels() -> void:
	for id: String in Catalog.car_ids():
		var car := Catalog.car(id)
		assert_eq(car.id, id, "o id no .tres bate com a chave do catálogo")
		assert_true(Catalog.FUELS.has(car.fuel_id), "%s usa combustível registrado" % id)
