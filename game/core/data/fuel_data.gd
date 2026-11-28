class_name FuelData
extends Resource
## Um tipo de combustível (M7). Preços são PLACEHOLDER do protótipo.

@export var id: String = ""
@export var display_name: String = ""
@export var price_per_liter_cents: int = 600
## Tempo parado no posto para abastecer.
@export var refuel_minutes: int = 10


func cost_cents(liters: float) -> int:
	return roundi(maxf(liters, 0.0) * price_per_liter_cents)
