class_name Catalog
extends RefCounted
## Índice dos dados do jogo por id (AR4). Para adicionar um carro ou combustível:
## crie o .tres na pasta certa e registre o id aqui.

const DEFAULT_CAR := "rental_gasolina"
const DEFAULT_FUEL := "gasolina"

const CARS := {
	"rental_gasolina": preload("res://core/data/cars/rental_gasolina.tres"),
	"rental_alcool": preload("res://core/data/cars/rental_alcool.tres"),
}

const FUELS := {
	"gasolina": preload("res://core/data/fuels/gasolina.tres"),
	"alcool": preload("res://core/data/fuels/alcool.tres"),
}

const CITY := preload("res://core/data/city_layout.tres")

const DEFAULT_PASSENGER := "generico"

const PASSENGERS := {
	"generico": preload("res://core/data/passengers/generico.tres"),
	"celia": preload("res://core/data/passengers/celia.tres"),
	"diego": preload("res://core/data/passengers/diego.tres"),
	"valentina": preload("res://core/data/passengers/valentina.tres"),
}


const PRIVATE_RIDES := {
	"vargas_1": preload("res://core/data/private_rides/vargas_1.tres"),
	"celia_2": preload("res://core/data/private_rides/celia_2.tres"),
}


## Corrida privada pelo id, ou null (com erro) se não existir.
static func private_ride(id: String) -> PrivateRideData:
	if not PRIVATE_RIDES.has(id):
		push_error("Catalog: corrida privada desconhecida '%s'" % id)
		return null
	return PRIVATE_RIDES[id]


static func all_private_rides() -> Array[PrivateRideData]:
	var rides: Array[PrivateRideData] = []
	for r: PrivateRideData in PRIVATE_RIDES.values():
		rides.append(r)
	return rides


static func passenger(id: String) -> PassengerData:
	if not PASSENGERS.has(id):
		push_error("Catalog: passageiro desconhecido '%s', usando o genérico" % id)
		return PASSENGERS[DEFAULT_PASSENGER]
	return PASSENGERS[id]


## Ids dos passageiros com nome (unique), na ordem do catálogo.
static func unique_passenger_ids() -> Array[String]:
	var ids: Array[String] = []
	for id: String in PASSENGERS.keys():
		if (PASSENGERS[id] as PassengerData).unique:
			ids.append(id)
	return ids


## Id desconhecido → erro + carro padrão, sem travar (AR9 regra 6).
static func car(id: String) -> CarData:
	if not CARS.has(id):
		push_error("Catalog: carro desconhecido '%s', usando o padrão" % id)
		return CARS[DEFAULT_CAR]
	return CARS[id]


static func fuel(id: String) -> FuelData:
	if not FUELS.has(id):
		push_error("Catalog: combustível desconhecido '%s', usando o padrão" % id)
		return FUELS[DEFAULT_FUEL]
	return FUELS[id]


static func city() -> CityLayout:
	return CITY


static func car_ids() -> Array:
	return CARS.keys()
