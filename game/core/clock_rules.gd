class_name ClockRules
extends RefCounted
## Regras puras do tempo (AR2, AR7). Testadas em tests/core/test_clock_rules.gd.

const MINUTES_PER_HOUR: int = 60
const MINUTES_PER_DAY: int = 1440


## Calcula quanto o relógio anda numa ação de [param minutes] a partir de [param now].
## Se uma corrida privada da [param agenda] cai dentro do intervalo, o relógio para
## no horário dela (M11: corridas privadas não podem ser perdidas).
## Retorna {"new_time": int, "advanced": int, "due_ride_id": String ("" se nenhuma)}.
static func compute_advance(now: int, minutes: int, agenda: Array[Dictionary]) -> Dictionary:
	if minutes <= 0:
		return {"new_time": now, "advanced": 0, "due_ride_id": ""}

	var stop_at := now + minutes
	var due_id := ""
	for ride: Dictionary in agenda:
		var t := int(ride.get("time_minutes", -1))
		if t > now and t <= stop_at and (due_id == "" or t < stop_at):
			stop_at = t
			due_id = str(ride.get("id", ""))

	return {"new_time": stop_at, "advanced": stop_at - now, "due_ride_id": due_id}


## Horas do dia (0–23) que começaram no intervalo (old_time, new_time].
@warning_ignore("integer_division")
static func hours_started(old_time: int, new_time: int) -> Array[int]:
	var result: Array[int] = []
	var next_hour_start := (old_time / MINUTES_PER_HOUR + 1) * MINUTES_PER_HOUR
	var t := next_hour_start
	while t <= new_time:
		result.append((t / MINUTES_PER_HOUR) % 24)
		t += MINUTES_PER_HOUR
	return result


## Dias (1, 2, ...) que terminaram no intervalo (old_time, new_time].
@warning_ignore("integer_division")
static func days_ended(old_time: int, new_time: int) -> Array[int]:
	var result: Array[int] = []
	var next_midnight := (old_time / MINUTES_PER_DAY + 1) * MINUTES_PER_DAY
	var t := next_midnight
	while t <= new_time:
		result.append(t / MINUTES_PER_DAY)  # o dia que acabou
		t += MINUTES_PER_DAY
	return result
