class_name CarServiceConfig
extends Resource
## Serviços do carro (AR4). PLACEHOLDER do protótipo.

## Guincho até o posto quando o combustível não dá para chegar.
@export var tow_fee_cents: int = 6000
@export var tow_minutes: int = 40
## Tempo parado na oficina.
@export var repair_minutes: int = 120
