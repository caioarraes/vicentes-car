extends GutTest
## GameStateData (AR5): novo jogo, relógio e reconstrução tolerante a dados ruins (AR9.6).


func _config() -> NewGameConfig:
	var c := NewGameConfig.new()
	c.start_minute_of_day = 420
	c.start_money_cents = 1234
	c.start_debt_cents = 999
	c.start_car_id = "carro_teste"
	return c


func test_new_game_uses_config() -> void:
	var s := GameStateData.new_game(_config())
	assert_eq(s.money_cents, 1234)
	assert_eq(s.debt_cents, 999)
	assert_eq(s.car["id"], "carro_teste")
	assert_eq(s.get_day(), 1)
	assert_eq(s.get_time_label(), "Dia 1, 07:00")


func test_day_and_minute() -> void:
	var s := GameStateData.new()
	s.time_minutes = 1440 * 2 + 65
	assert_eq(s.get_day(), 3)
	assert_eq(s.get_minute_of_day(), 65)
	assert_eq(s.get_time_label(), "Dia 3, 01:05")


func test_roundtrip_to_dict_from_dict() -> void:
	var s := GameStateData.new_game(_config())
	s.agenda.append({"id": "vizinho", "time_minutes": 600})
	s.story_flags["segredo_parte_1"] = true
	s.affinity["vargas"] = -3
	var back := GameStateData.from_dict(s.to_dict())
	assert_eq(back.to_dict(), s.to_dict())


func test_from_dict_with_missing_fields_uses_defaults() -> void:
	var s := GameStateData.from_dict({})
	assert_eq(s.time_minutes, 0)
	assert_eq(s.player["energy"], 100.0)
	assert_eq(s.agenda.size(), 0)


func test_from_dict_ignores_bad_agenda_entries() -> void:
	var s := GameStateData.from_dict({"agenda": [{"id": "ok", "time_minutes": 10.0}, "lixo", {"id": "sem_hora"}]})
	assert_eq(s.agenda.size(), 1)
	assert_eq(s.agenda[0]["time_minutes"], 10)
	assert_push_error_count(2, "duas entradas inválidas geram erro, sem travar")


func test_from_dict_clamps_negative_values() -> void:
	var s := GameStateData.from_dict({"time_minutes": -50, "debt_cents": -1})
	assert_eq(s.time_minutes, 0)
	assert_eq(s.debt_cents, 0)
