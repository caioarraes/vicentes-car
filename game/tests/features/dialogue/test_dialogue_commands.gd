extends GutTest
## Comandos que as timelines mandam por [signal arg="..."].


func test_tip() -> void:
	assert_eq(DialogueCommands.parse("tip:500"), {"type": "tip", "cents": 500})


func test_stat_with_plus_and_minus() -> void:
	assert_eq(DialogueCommands.parse("mood:+3"), {"type": "stat", "stat": "mood", "delta": 3})
	assert_eq(DialogueCommands.parse("energy:-5"), {"type": "stat", "stat": "energy", "delta": -5})


func test_flag() -> void:
	assert_eq(DialogueCommands.parse("flag:pista_vicente_1"), {"type": "flag", "flag": "pista_vicente_1"})


func test_affinity() -> void:
	assert_eq(DialogueCommands.parse("affinity:vargas:-2"), {"type": "affinity", "who": "vargas", "delta": -2})


func test_invalid_commands_return_empty_without_crashing() -> void:
	for bad: String in ["", "tip:-5", "tip:abc", "humor:+1", "flag:", "affinity:celia", "qualquer coisa"]:
		assert_eq(DialogueCommands.parse(bad), {}, bad)
	assert_push_error_count(7)


## Integridade do conteúdo: todo passageiro com nome tem conversa, e toda conversa só usa comandos válidos.
func test_every_named_passenger_has_a_valid_timeline() -> void:
	var signal_regex := RegEx.create_from_string('\\[signal arg="([^"]*)"\\]')
	for id in Catalog.unique_passenger_ids():
		var path := DialogueBridge.timeline_path(id)
		assert_true(FileAccess.file_exists(path), "falta a conversa de %s" % id)
		var text := FileAccess.get_file_as_string(path)
		var found := signal_regex.search_all(text)
		assert_gt(found.size(), 0, "%s não tem nenhum efeito" % id)
		for m in found:
			assert_ne(DialogueCommands.parse(m.get_string(1)), {}, "%s: comando inválido %s" % [id, m.get_string(1)])


func test_generic_passenger_has_no_timeline() -> void:
	assert_false(FileAccess.file_exists(DialogueBridge.timeline_path("generico")))
