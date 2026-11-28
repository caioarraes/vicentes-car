class_name DialogueCommands
extends RefCounted
## Traduz os comandos que as timelines mandam com [signal arg="..."] (AR2: puro, testável).
## Formatos:
##   tip:500                → gorjeta em centavos
##   mood:+3 / energy:-5    → atributo do Lucas
##   flag:pista_vicente_1   → flag da história
##   affinity:celia:+1      → afinidade com um personagem
##   rating:+1              → estrelas a mais/menos na nota desta corrida
## Comando inválido → {} e push_error (a conversa continua, AR9.6).

const STATS: Array[String] = ["energy", "hunger", "mood", "health"]


static func parse(arg: String) -> Dictionary:
	var parts := arg.strip_edges().split(":")
	if parts.is_empty():
		return _invalid(arg)
	var kind := parts[0].to_lower()

	if kind == "tip" and parts.size() == 2 and _is_int(parts[1]) and _to_int(parts[1]) >= 0:
		return {"type": "tip", "cents": _to_int(parts[1])}
	if kind in STATS and parts.size() == 2 and _is_int(parts[1]):
		return {"type": "stat", "stat": kind, "delta": _to_int(parts[1])}
	if kind == "flag" and parts.size() == 2 and not parts[1].is_empty():
		return {"type": "flag", "flag": parts[1]}
	if kind == "rating" and parts.size() == 2 and _is_int(parts[1]):
		return {"type": "rating", "stars": _to_int(parts[1])}
	if kind == "affinity" and parts.size() == 3 and not parts[1].is_empty() and _is_int(parts[2]):
		return {"type": "affinity", "who": parts[1], "delta": _to_int(parts[2])}
	return _invalid(arg)


static func _is_int(s: String) -> bool:
	return s.trim_prefix("+").is_valid_int()


static func _to_int(s: String) -> int:
	return s.trim_prefix("+").to_int()


static func _invalid(arg: String) -> Dictionary:
	push_error("DialogueCommands: comando inválido '%s'" % arg)
	return {}
