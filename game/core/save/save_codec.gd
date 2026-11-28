class_name SaveCodec
extends RefCounted
## Converte GameStateData <-> texto JSON versionado (AR6). Lógica pura, testável.
## Formato: {"save_version": int, "state": {...}}

const CURRENT_VERSION: int = 1


static func encode(state: GameStateData) -> String:
	return JSON.stringify({"save_version": CURRENT_VERSION, "state": state.to_dict()}, "\t")


## Retorna o estado, ou null se o texto for inválido (o chamador decide o que fazer).
static func decode(text: String) -> GameStateData:
	var json := JSON.new()
	if json.parse(text) != OK:
		push_error("SaveCodec.decode: JSON inválido (linha %d: %s)" % [json.get_error_line(), json.get_error_message()])
		return null
	var parsed: Variant = json.data
	if not parsed is Dictionary:
		push_error("SaveCodec.decode: o save não é um objeto JSON")
		return null

	var version := int(parsed.get("save_version", 0))
	if version < 1 or version > CURRENT_VERSION:
		push_error("SaveCodec.decode: versão de save não suportada: %d" % version)
		return null

	var state: Variant = parsed.get("state", null)
	if not state is Dictionary:
		push_error("SaveCodec.decode: campo 'state' ausente")
		return null

	return GameStateData.from_dict(migrate(state, version))


## Migra um estado salvo numa versão antiga até CURRENT_VERSION.
## Ao mudar o formato: aumente CURRENT_VERSION e adicione um passo aqui.
static func migrate(state: Dictionary, from_version: int) -> Dictionary:
	var s := state.duplicate(true)
	# Exemplo para o futuro:
	# if from_version < 2:
	#     s["novo_campo"] = valor_padrao
	return s
