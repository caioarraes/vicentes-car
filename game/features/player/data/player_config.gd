class_name PlayerConfig
extends Resource
## Ritmo dos atributos do Lucas (AR4). PLACEHOLDER do protótipo — balancear jogando.

@export_group("Acordado (por hora)")
@export var awake_energy_per_hour: float = 6.0
@export var awake_hunger_per_hour: float = 5.0
## Estresse: o humor cai um pouco a cada hora acordado.
@export var awake_mood_per_hour: float = 1.5
@export_group("Dormindo (por hora)")
@export var sleep_energy_per_hour: float = 12.0
@export var sleep_hunger_per_hour: float = 2.0
@export var sleep_mood_per_hour: float = 1.0
@export var sleep_health_per_hour: float = 1.0
@export_group("Efeitos")
## Com fome a partir daqui, a energia cai mais rápido.
@export var starving_threshold: float = 80.0
@export var starving_energy_multiplier: float = 2.0
## Com fome 100, a saúde cai.
@export var starving_health_per_hour: float = 4.0
## Com energia abaixo disto, o humor cai.
@export var tired_threshold: float = 25.0
@export var tired_mood_per_hour: float = 3.0
@export_group("Ações")
## Dormir vai até esta hora da manhã (ritmo de um dia de verdade).
@export_range(0, 23) var wake_hour: int = 7
## Mínimo de sono por vez (dormir às 6h ainda dorme isso).
@export var min_sleep_minutes: int = 60
@export var meal_cost_cents: int = 1500
@export var meal_minutes: int = 30
@export var meal_hunger: float = -50.0
@export var meal_mood: float = 5.0
@export_group("Folga")
## Folga na praça: quanto tempo e quanto humor sobe por hora de folga.
@export var leisure_minutes: int = 240
@export var leisure_mood_per_hour: float = 8.0
