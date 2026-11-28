extends GutTest
## Agenda da história (M11): quando marcar, o que cada flag dispara, e o conteúdo existente.

const DAY := 1440


func test_schedule_time() -> void:
	# dia 1, 07:00 → "1 dia depois, 19h" = dia 2, 19:00
	assert_eq(StoryRules.schedule_time(7 * 60, 1, 19), DAY + 19 * 60)


func test_schedule_time_never_in_the_past() -> void:
	# dia 1, 20:00 → "hoje, 10h" já passou → amanhã, 10h
	assert_eq(StoryRules.schedule_time(20 * 60, 0, 10), DAY + 10 * 60)


func test_rides_triggered_once() -> void:
	var a := PrivateRideData.new()
	a.id = "a"
	a.trigger_flag = "inicio"
	var b := PrivateRideData.new()
	b.id = "b"
	b.trigger_flag = "outra"
	var rides: Array[PrivateRideData] = [a, b]
	assert_eq(StoryRules.rides_triggered_by("inicio", rides, {}), [a] as Array[PrivateRideData])
	var already := {StoryRules.scheduled_flag("a"): true}
	assert_eq(StoryRules.rides_triggered_by("inicio", rides, already).size(), 0, "não marca duas vezes")


func test_ending_logic_n16() -> void:
	var both := {"pista_vicente_1": true, "pista_vicente_2": true}
	assert_eq(StoryRules.ending({}, {"vargas": 5}), "frio", "sem o segredo: frio, mesmo amigo do Vargas")
	assert_eq(StoryRules.ending({"pista_vicente_1": true}, {"vargas": 1}), "frio", "só metade das pistas")
	assert_eq(StoryRules.ending(both, {"vargas": 1}), "bom")
	assert_eq(StoryRules.ending(both, {"vargas": 0}), "agridoce")
	assert_eq(StoryRules.ending(both, {}), "agridoce")


func test_every_ending_has_a_scene() -> void:
	for id: String in ["bom", "agridoce", "frio"]:
		assert_true(FileAccess.file_exists(DialogueBridge.timeline_path("final_" + id)), "falta final_%s" % id)


func test_game_starts_with_the_vargas_ride() -> void:
	var first := StoryRules.rides_triggered_by("inicio", Catalog.all_private_rides(), {})
	assert_eq(first.size(), 1)
	assert_eq(first[0].id, "vargas_1")


func test_every_private_ride_has_a_conversation_and_a_valid_trigger() -> void:
	var city := Catalog.city()
	for ride in Catalog.all_private_rides():
		assert_true(FileAccess.file_exists(DialogueBridge.timeline_path(ride.id)), "falta conversa: %s" % ride.id)
		assert_true(city.is_inside(ride.pickup) and city.is_inside(ride.dropoff), "%s fora do mapa" % ride.id)
		assert_ne(ride.message, "", "%s sem mensagem no celular" % ride.id)
