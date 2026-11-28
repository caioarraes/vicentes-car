class_name PrivateRideData
extends Resource
## Corrida privada da história (M11): marcada com dias de antecedência, não pode ser perdida.
## A conversa é achada por convenção: features/dialogue/timelines/<id>.dtl.

@export var id: String = ""
## Quem aparece na agenda e na tela da corrida.
@export var display_name: String = ""
## Flag da história que marca esta corrida ("inicio" = começo do jogo).
@export var trigger_flag: String = "inicio"
## Quantos dias depois do gatilho ela acontece, e a que horas.
@export var days_after: int = 1
@export_range(0, 23) var hour: int = 10
@export var pickup: Vector2i
@export var dropoff: Vector2i
## Quanto a corrida paga (o Vargas não paga nada, claro).
@export var fare_cents: int = 0
## Mensagem que chega no celular quando a corrida é marcada.
@export_multiline var message: String = ""
