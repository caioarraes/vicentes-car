class_name NewGameConfig
extends Resource
## Valores iniciais de um jogo novo (AR4: nenhum número de balanceamento no código).
## Todos os valores são PLACEHOLDER do protótipo — balancear depois (memoria/economia.md).

@export_range(0, 1439) var start_minute_of_day: int = 420  ## 07:00
@export var start_money_cents: int = 20000
@export var start_debt_cents: int = 900000  ## $ 9.000 com o Vargas (N4)
@export_range(1.0, 5.0) var start_rating: float = 4.8
@export var start_car_id: String = "rental_gasolina"
## Onde o carro começa no mapa (perto da casa do Lucas).
@export var start_position: Vector2i = Vector2i(1, 6)
@export_range(0, 100) var start_energy: int = 100
@export_range(0, 100) var start_hunger: int = 20
@export_range(0, 100) var start_mood: int = 60
@export_range(0, 100) var start_health: int = 100
