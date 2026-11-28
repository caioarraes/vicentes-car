class_name AgendaView
extends Label
## Agenda do celular (M11): corridas privadas marcadas. Placeholder sem arte (A3).

const FONT_SIZE := 8


func _ready() -> void:
	add_theme_font_size_override("font_size", FONT_SIZE)
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	EventBus.private_ride_scheduled.connect(func(_id: String) -> void: refresh())
	EventBus.private_ride_due.connect(func(_id: String) -> void: refresh.call_deferred())
	EventBus.state_replaced.connect(refresh)
	refresh()


@warning_ignore("integer_division")
func refresh() -> void:
	var entries := GameState.data.agenda.duplicate()
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["time_minutes"] < b["time_minutes"])
	var lines: Array[String] = []
	for e: Dictionary in entries:
		var ride := Catalog.private_ride(str(e["id"]))
		var t := int(e["time_minutes"])
		var m := t % 1440
		lines.append("dia %d %02d:%02d %s" % [t / 1440 + 1, m / 60, m % 60,
				ride.display_name if ride else str(e["id"])])
	text = "Agenda: " + (" · ".join(lines) if not lines.is_empty() else "nada marcado")
