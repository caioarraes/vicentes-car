extends GutTest
## Save em JSON versionado (AR6).


func test_encode_decode_roundtrip() -> void:
	var s := GameStateData.new()
	s.time_minutes = 2000
	s.money_cents = 4550
	s.agenda.append({"id": "r1", "time_minutes": 2100})
	var back := SaveCodec.decode(SaveCodec.encode(s))
	assert_not_null(back)
	assert_eq(back.to_dict(), s.to_dict())


func test_encoded_text_has_version() -> void:
	var parsed: Dictionary = JSON.parse_string(SaveCodec.encode(GameStateData.new()))
	assert_eq(int(parsed["save_version"]), SaveCodec.CURRENT_VERSION)


func test_invalid_json_returns_null() -> void:
	assert_null(SaveCodec.decode("isso não é json"))
	assert_push_error_count(1)


func test_unknown_version_returns_null() -> void:
	assert_null(SaveCodec.decode('{"save_version": 999, "state": {}}'))
	assert_push_error_count(1)


func test_missing_state_returns_null() -> void:
	assert_null(SaveCodec.decode('{"save_version": 1}'))
	assert_push_error_count(1)
