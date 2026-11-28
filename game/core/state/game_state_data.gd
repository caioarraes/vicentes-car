class_name GameStateData
extends RefCounted
## Tudo que vai no save (AR5). Lógica pura, sem Node, testável (AR2).
## Dinheiro em centavos (int) para evitar erro de arredondamento com float.

const MINUTES_PER_DAY: int = 1440

## Minutos absolutos desde o dia 1, 00:00.
var time_minutes: int = 0
var money_cents: int = 0
var debt_cents: int = 0
## Parcelas da dívida não pagas no prazo (M5). Chegar ao limite = derrota.
var debt_strikes: int = 0
## Nota do Lucas no app (1–5 estrelas). Média móvel das corridas do app.
var rating: float = 4.8
## Atributos do Lucas, 0–100 (float: o decaimento acontece em frações por minuto).
var player: Dictionary = {"energy": 100.0, "hunger": 0.0, "mood": 70.0, "health": 100.0}
## Carro atual. fuel = fração do tanque (0–1). x, y = cruzamento no mapa (A2).
var car: Dictionary = {"id": "", "fuel": 1.0, "wear": 0.0, "cleanliness": 1.0, "x": 0, "y": 0}
## Corridas privadas agendadas (M11): {"id": String, "time_minutes": int}.
var agenda: Array[Dictionary] = []
## Flags da história (N16). Fonte da verdade — o Dialogic lê/escreve por ponte (AR3).
var story_flags: Dictionary = {}
## Afinidade com personagens (ex.: "vargas").
var affinity: Dictionary = {}


static func new_game(config: NewGameConfig) -> GameStateData:
	var s := GameStateData.new()
	s.time_minutes = config.start_minute_of_day
	s.money_cents = config.start_money_cents
	s.debt_cents = config.start_debt_cents
	s.rating = config.start_rating
	s.player = {
		"energy": float(config.start_energy),
		"hunger": float(config.start_hunger),
		"mood": float(config.start_mood),
		"health": float(config.start_health),
	}
	s.car = {
		"id": config.start_car_id, "fuel": 1.0, "wear": 0.0, "cleanliness": 1.0,
		"x": config.start_position.x, "y": config.start_position.y,
	}
	return s


## Flag gravada quando o Lucas já levou esse passageiro (convenção compartilhada: rides lê, story grava).
static func met_flag(passenger_id: String) -> String:
	return "met_" + passenger_id


## Flag gravada quando uma corrida privada da história já aconteceu (rides grava, story lê).
static func private_done_flag(ride_id: String) -> String:
	return "done_" + ride_id


func has_met(passenger_id: String) -> bool:
	return bool(story_flags.get(met_flag(passenger_id), false))


func get_car_position() -> Vector2i:
	return Vector2i(int(car["x"]), int(car["y"]))


func set_car_position(p: Vector2i) -> void:
	car["x"] = p.x
	car["y"] = p.y


@warning_ignore("integer_division")
func get_day() -> int:
	return time_minutes / MINUTES_PER_DAY + 1


func get_minute_of_day() -> int:
	return time_minutes % MINUTES_PER_DAY


## Texto "Dia 3, 07:05" para debug/HUD.
@warning_ignore("integer_division")
func get_time_label() -> String:
	var m := get_minute_of_day()
	return "Dia %d, %02d:%02d" % [get_day(), m / 60, m % 60]


func to_dict() -> Dictionary:
	return {
		"time_minutes": time_minutes,
		"money_cents": money_cents,
		"debt_cents": debt_cents,
		"debt_strikes": debt_strikes,
		"rating": rating,
		"player": player.duplicate(true),
		"car": car.duplicate(true),
		"agenda": agenda.duplicate(true),
		"story_flags": story_flags.duplicate(true),
		"affinity": affinity.duplicate(true),
	}


## Reconstrói a partir de um dicionário (ex.: JSON). Campos ausentes ou inválidos
## usam o padrão em vez de travar (AR9 regra 6). JSON devolve números como float → int().
static func from_dict(d: Dictionary) -> GameStateData:
	var s := GameStateData.new()
	s.time_minutes = maxi(0, int(d.get("time_minutes", 0)))
	s.money_cents = int(d.get("money_cents", 0))
	s.debt_cents = maxi(0, int(d.get("debt_cents", 0)))
	s.debt_strikes = maxi(0, int(d.get("debt_strikes", 0)))
	s.rating = clampf(float(d.get("rating", s.rating)), 1.0, 5.0)

	var p: Variant = d.get("player", {})
	if p is Dictionary:
		for key: String in s.player.keys():
			s.player[key] = clampf(float(p.get(key, s.player[key])), 0.0, 100.0)

	var c: Variant = d.get("car", {})
	if c is Dictionary:
		s.car["id"] = str(c.get("id", s.car["id"]))
		for key: String in ["fuel", "wear", "cleanliness"]:
			s.car[key] = float(c.get(key, s.car[key]))
		for key: String in ["x", "y"]:
			s.car[key] = int(c.get(key, s.car[key]))

	var a: Variant = d.get("agenda", [])
	if a is Array:
		for entry: Variant in a:
			if entry is Dictionary and entry.has("id") and entry.has("time_minutes"):
				s.agenda.append({"id": str(entry["id"]), "time_minutes": int(entry["time_minutes"])})
			else:
				push_error("GameStateData.from_dict: entrada de agenda inválida ignorada: %s" % [entry])

	var f: Variant = d.get("story_flags", {})
	if f is Dictionary:
		s.story_flags = f.duplicate(true)

	var af: Variant = d.get("affinity", {})
	if af is Dictionary:
		for key: Variant in af.keys():
			s.affinity[str(key)] = int(af[key])

	return s
