class_name RideRules
extends RefCounted
## Regras puras das corridas do app (AR2). Testadas em tests/features/rides/.

const REASON_FUEL := "Combustível não dá para a corrida e voltar ao posto"
const REASON_TIRED := "Cansado demais para trabalhar. Vá dormir."
const REASON_BROKEN := "Carro quebrado. Leve à oficina."


## Por que o Lucas não pode pegar corridas do app agora ("" = pode).
static func work_block_reason(energy: float, wear: float, cfg: RideConfig) -> String:
	if wear >= 1.0:
		return REASON_BROKEN
	if energy < cfg.min_energy_to_work:
		return REASON_TIRED
	return ""


static func fare_cents(km_ride: float, cfg: RideConfig) -> int:
	return cfg.base_fare_cents + roundi(km_ride * cfg.per_km_cents)


## Primeira corrida privada depois de [param now], ou -1 se não houver.
static func next_private_ride_time(now: int, agenda: Array[Dictionary]) -> int:
	var best := -1
	for ride: Dictionary in agenda:
		var t := int(ride.get("time_minutes", -1))
		if t > now and (best == -1 or t < best):
			best = t
	return best


## Monta uma oferta com todas as contas que o jogador vê (M8).
## Inviável se o combustível não der para a ida + corrida + chegar ao posto depois.
static func build_offer(
		id: int, now: int, car_pos: Vector2i, pickup: Vector2i, dropoff: Vector2i,
		fuel_fraction: float, car: CarData, fuel: FuelData, city: CityLayout, cfg: RideConfig) -> RideOffer:
	var o := RideOffer.new()
	o.id = id
	o.pickup = pickup
	o.dropoff = dropoff
	o.km_to_pickup = city.distance_km(car_pos, pickup)
	o.km_ride = city.distance_km(pickup, dropoff)
	o.fare_cents = fare_cents(o.km_ride, cfg)
	var liters := car.liters_for_km(o.km_to_pickup + o.km_ride)
	o.fuel_cost_cents = fuel.cost_cents(liters)
	o.minutes_total = city.drive_minutes(o.km_to_pickup) + cfg.pickup_wait_minutes + city.drive_minutes(o.km_ride)
	o.end_time = now + o.minutes_total

	var reserve := car.liters_for_km(city.distance_km(dropoff, city.gas_station))
	if car.liters_in_tank(fuel_fraction) < liters + reserve:
		o.feasible = false
		o.blocked_reason = REASON_FUEL
	return o


## Gera até cfg.offers_count ofertas. Corridas que terminariam depois da próxima
## corrida privada NÃO aparecem (M11). Ofertas sem combustível aparecem bloqueadas (planejamento).
## [param named_pool]: passageiros com nome que ainda podem aparecer (cada um no máximo uma vez por lista).
static func generate_offers(
		rng: RandomNumberGenerator, first_id: int, now: int, agenda: Array[Dictionary],
		car_pos: Vector2i, fuel_fraction: float, car: CarData, fuel: FuelData,
		city: CityLayout, cfg: RideConfig, named_pool: Array[String] = [],
		count: int = -1, min_ride_km: float = -1.0) -> Array[RideOffer]:
	## [param count] e [param min_ride_km] < 0 = valores do cfg (a nota do app muda os dois).
	var offers: Array[RideOffer] = []
	var pool := named_pool.duplicate()
	var want := count if count >= 0 else cfg.offers_count
	var min_km := min_ride_km if min_ride_km >= 0.0 else cfg.min_ride_km
	var next_private := next_private_ride_time(now, agenda)
	var attempts := 0
	while offers.size() < want and attempts < maxi(want, 1) * 50:
		attempts += 1
		var pickup := city.random_point(rng)
		if city.distance_km(car_pos, pickup) > cfg.max_pickup_km:
			continue
		var dropoff := city.random_point(rng)
		if city.distance_km(pickup, dropoff) < min_km:
			continue
		var offer := build_offer(first_id + offers.size(), now, car_pos, pickup, dropoff,
				fuel_fraction, car, fuel, city, cfg)
		if next_private != -1 and offer.end_time > next_private:
			continue
		offer.passenger_id = pick_passenger(rng, pool, cfg.named_passenger_chance)
		var passenger := Catalog.passenger(offer.passenger_id)
		offer.passenger_name = passenger.display_name
		offer.named = passenger.unique
		pool.erase(offer.passenger_id)
		offers.append(offer)
	return offers


## Sorteia um passageiro com nome do [param pool] (com a chance dada) ou devolve "generico".
static func pick_passenger(rng: RandomNumberGenerator, pool: Array[String], chance: float) -> String:
	if pool.is_empty() or rng.randf() >= chance:
		return "generico"
	return pool[rng.randi_range(0, pool.size() - 1)]
