class_name CarData
extends Resource
## Definição de um modelo de carro (AR4). Vários features leem → mora no core (AR9).

@export var id: String = ""
@export var display_name: String = ""
## Id do FuelData que este carro usa (M7).
@export var fuel_id: String = "gasolina"
@export var tank_liters: float = 40.0
@export var km_per_liter: float = 10.0
## Aluguel cobrado no fim de cada dia (carro alugado, M3). 0 = carro próprio.
@export var daily_rent_cents: int = 5000
## Desgaste por km (0–1). Em 1.0 o carro quebra e precisa de oficina.
@export var wear_per_km: float = 0.0007
## Preço de consertar o carro do desgaste total (1.0) até zero; proporcional.
@export var repair_cost_cents: int = 20000


func liters_for_km(km: float) -> float:
	if km_per_liter <= 0.0:
		push_error("CarData %s: km_per_liter inválido" % id)
		return 0.0
	return maxf(km, 0.0) / km_per_liter


func liters_in_tank(fraction: float) -> float:
	return clampf(fraction, 0.0, 1.0) * tank_liters


func range_km(fraction: float) -> float:
	return liters_in_tank(fraction) * km_per_liter
