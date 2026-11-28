class_name PassengerData
extends Resource
## Um passageiro do app (M10). Usado por rides (quem aparece na oferta) e dialogue (qual conversa).
## O diálogo é achado por convenção: features/dialogue/timelines/<id>.dtl (core não conhece features, AR9).

@export var id: String = ""
@export var display_name: String = ""
## Passageiro com nome e história: aparece uma vez (depois vira "já conheceu").
@export var unique: bool = true
