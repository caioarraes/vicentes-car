class_name DialogueBridge
extends Node
## Porta de entrada da feature dialogue e ÚNICO script do jogo que conhece o Dialogic (AR3, AR9.4).
## Trocar de ferramenta de diálogo = reescrever só esta pasta.
## A conversa de um passageiro fica em timelines/<passenger_id>.dtl (sem arquivo = sem conversa).

const TIMELINE_DIR := "res://features/dialogue/timelines/"

## O layout padrão do Dialogic é feito para ~1080p. O protótipo roda em 480×270 (A3),
## então encolhemos as partes do layout aqui. Só apresentação; troca quando houver arte (Fase 4).
const PROTOTYPE_LAYOUT := {
	"global_font_size": 8,
	"box_size": Vector2(440, 46),
	"box_margin_bottom": 20,
	"next_indicator_size": Vector2(6, 6),
	"next_indicator_position_offset": Vector2(-6, -6),
	"boxes_v_separation": 2,
	"typing_sounds_enabled": false,
	# Falantes criados na hora (sem arquivo de personagem) não têm cor: usar a cor global no nome.
	"name_label_use_character_color": false,
}

var _current: String = ""


func _ready() -> void:
	EventBus.passenger_boarded.connect(_on_passenger_boarded)
	EventBus.cutscene_requested.connect(_on_passenger_boarded)  # mesma mecânica: timelines/<id>.dtl
	Dialogic.signal_event.connect(_on_dialogic_signal)
	Dialogic.timeline_ended.connect(_on_timeline_ended)


static func timeline_path(passenger_id: String) -> String:
	return TIMELINE_DIR + passenger_id + ".dtl"


func is_talking() -> bool:
	return _current != ""


func _on_passenger_boarded(passenger_id: String) -> void:
	var path := timeline_path(passenger_id)
	if not FileAccess.file_exists(path):
		return
	if is_talking():
		push_error("DialogueBridge: já existe uma conversa (%s)" % _current)
		return
	_current = passenger_id
	EventBus.dialogue_started.emit(passenger_id)
	AppQuit.hard_exit_needed = true  # contorno do crash ao fechar (ver core/app_quit.gd)
	var layout := Dialogic.start(path)
	_fit_layout.call_deferred(layout)


## Aplica PROTOTYPE_LAYOUT na base e em cada camada que tiver a propriedade.
func _fit_layout(layout: Node) -> void:
	if not is_instance_valid(layout) or not layout.has_method("apply_export_overrides"):
		return
	var targets: Array = [layout]
	targets.append_array(layout.get_children())
	for node: Node in targets:
		for prop: String in PROTOTYPE_LAYOUT:
			if prop in node:
				node.set(prop, PROTOTYPE_LAYOUT[prop])
	layout.apply_export_overrides()


func _on_dialogic_signal(argument: Variant) -> void:
	if not is_talking():
		return
	var cmd := DialogueCommands.parse(str(argument))
	match cmd.get("type", ""):
		"tip":
			EventBus.tip_received.emit(cmd["cents"])
		"stat":
			EventBus.player_stat_delta.emit(cmd["stat"], cmd["delta"])
		"flag":
			EventBus.story_flag_set.emit(cmd["flag"])
		"affinity":
			EventBus.affinity_delta.emit(cmd["who"], cmd["delta"])
		"rating":
			EventBus.ride_rating_delta.emit(cmd["stars"])


func _on_timeline_ended() -> void:
	if not is_talking():
		return
	var id := _current
	_current = ""
	EventBus.dialogue_finished.emit(id)
