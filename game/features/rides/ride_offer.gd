class_name RideOffer
extends RefCounted
## Uma oferta do app (M8): o que o jogador vê antes de aceitar.

var id: int = 0
## Quem pediu a corrida (PassengerData.id ou PrivateRideData.id). "generico" = passageiro sem conversa.
var passenger_id: String = "generico"
var passenger_name: String = "Passageiro(a)"
## Passageiro com nome/história (mostra ★).
var named: bool = false
## Corrida privada da história (M11).
var is_private: bool = false
var pickup: Vector2i
var dropoff: Vector2i
## Ida até o passageiro — gasta combustível e NÃO é paga (M8).
var km_to_pickup: float = 0.0
var km_ride: float = 0.0
var fare_cents: int = 0
## Custo estimado do combustível da ida + corrida.
var fuel_cost_cents: int = 0
var minutes_total: int = 0
## Minuto absoluto em que a corrida termina.
var end_time: int = 0
var feasible: bool = true
## Por que não dá para aceitar ("" se dá).
var blocked_reason: String = ""


func profit_cents() -> int:
	return fare_cents - fuel_cost_cents
