extends GutTest
## Regras do tempo (AR7) e a parada na corrida privada (M11).

const H := 60
const DAY := 1440


func _agenda(entries: Array) -> Array[Dictionary]:
	var a: Array[Dictionary] = []
	for e: Dictionary in entries:
		a.append(e)
	return a


func test_advance_without_agenda_moves_full_amount() -> void:
	var r := ClockRules.compute_advance(7 * H, 30, _agenda([]))
	assert_eq(r["new_time"], 7 * H + 30)
	assert_eq(r["advanced"], 30)
	assert_eq(r["due_ride_id"], "")


func test_zero_or_negative_does_not_move() -> void:
	assert_eq(ClockRules.compute_advance(100, 0, _agenda([]))["new_time"], 100)
	assert_eq(ClockRules.compute_advance(100, -5, _agenda([]))["new_time"], 100)


func test_stops_at_private_ride_inside_interval() -> void:
	var agenda := _agenda([{"id": "vizinho", "time_minutes": 9 * H}])
	var r := ClockRules.compute_advance(7 * H, 8 * H, agenda)
	assert_eq(r["new_time"], 9 * H, "o relógio para no horário da corrida")
	assert_eq(r["advanced"], 2 * H)
	assert_eq(r["due_ride_id"], "vizinho")


func test_picks_earliest_ride_regardless_of_order() -> void:
	var agenda := _agenda([
		{"id": "tarde", "time_minutes": 15 * H},
		{"id": "manha", "time_minutes": 10 * H},
	])
	var r := ClockRules.compute_advance(7 * H, 12 * H, agenda)
	assert_eq(r["due_ride_id"], "manha")
	assert_eq(r["new_time"], 10 * H)


func test_ride_exactly_at_end_is_due() -> void:
	var agenda := _agenda([{"id": "x", "time_minutes": 8 * H}])
	assert_eq(ClockRules.compute_advance(7 * H, H, agenda)["due_ride_id"], "x")


func test_ride_in_the_past_or_now_is_ignored() -> void:
	var agenda := _agenda([{"id": "agora", "time_minutes": 7 * H}, {"id": "antes", "time_minutes": 5 * H}])
	var r := ClockRules.compute_advance(7 * H, 30, agenda)
	assert_eq(r["due_ride_id"], "")
	assert_eq(r["new_time"], 7 * H + 30)


func test_hours_started() -> void:
	assert_eq(ClockRules.hours_started(7 * H + 30, 9 * H), [8, 9] as Array[int])
	assert_eq(ClockRules.hours_started(7 * H, 7 * H + 59), [] as Array[int])


func test_hours_wrap_after_midnight() -> void:
	assert_eq(ClockRules.hours_started(23 * H + 30, DAY + H), [0, 1] as Array[int])


func test_days_ended() -> void:
	assert_eq(ClockRules.days_ended(23 * H, DAY + 7 * H), [1] as Array[int])
	assert_eq(ClockRules.days_ended(10 * H, 20 * H), [] as Array[int])
	assert_eq(ClockRules.days_ended(0, 2 * DAY), [1, 2] as Array[int])
