class_name RideConfig
extends Resource
## Números das corridas do app (AR4). Todos PLACEHOLDER do protótipo — balancear (memoria/economia.md).

@export var base_fare_cents: int = 500
@export var per_km_cents: int = 200
## Quantas ofertas o app mostra de cada vez.
@export var offers_count: int = 3
@export var min_ride_km: float = 1.0
## Passageiro no máximo a esta distância do carro.
@export var max_pickup_km: float = 4.0
## Tempo esperando o passageiro entrar.
@export var pickup_wait_minutes: int = 3
## Botão "esperar novas ofertas".
@export var wait_for_offers_minutes: int = 10
## Abaixo desta energia o Lucas não aceita corridas do app (precisa dormir).
@export var min_energy_to_work: float = 15.0
## Avaliação (nota 1–5): peso de cada corrida na média, e como a nota muda as ofertas.
@export var rating_weight: float = 0.1
@export var low_rating: float = 4.0
@export var low_rating_offers: int = 2
@export var high_rating: float = 4.7
@export var high_rating_offers: int = 4
## Com nota alta, corridas mais longas (mínimo maior).
@export var high_rating_min_ride_km: float = 2.0
## Chance de um passageiro chato dar nota pior sem motivo.
@export var grumpy_passenger_chance: float = 0.1
## Chance de cada oferta trazer um passageiro com nome que o Lucas ainda não conheceu (M10).
@export_range(0.0, 1.0) var named_passenger_chance: float = 0.4
## Só apresentação: quanto tempo real cada trecho da viagem acelerada leva na tela.
@export var seconds_per_leg: float = 1.0
