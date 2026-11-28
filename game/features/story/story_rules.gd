class_name StoryRules
extends RefCounted
## Regras puras da agenda da história (M11, AR2). Testadas em tests/features/story/.

const MINUTES_PER_DAY := 1440

## Pistas que, juntas, revelam o segredo do Vicente (N11). Hoje: as duas corridas da Célia.
const SECRET_CLUES: Array[String] = ["pista_vicente_1", "pista_vicente_2"]
## Afinidade mínima com o Vargas para o final bom (N16).
const VARGAS_GOOD_AFFINITY := 1


static func secret_discovered(flags: Dictionary) -> bool:
	for clue in SECRET_CLUES:
		if not flags.get(clue, false):
			return false
	return true


## Qual final (N16): sem o segredo → "frio"; com o segredo e o Vargas do lado → "bom"; senão → "agridoce".
static func ending(flags: Dictionary, affinity: Dictionary) -> String:
	if not secret_discovered(flags):
		return "frio"
	if int(affinity.get("vargas", 0)) >= VARGAS_GOOD_AFFINITY:
		return "bom"
	return "agridoce"


static func scheduled_flag(ride_id: String) -> String:
	return "scheduled_" + ride_id


## Minuto absoluto de "daqui a [param days_after] dias, às [param hour]h".
## Se cair no passado (ex.: 0 dias e a hora já passou), vai para o dia seguinte.
@warning_ignore("integer_division")
static func schedule_time(now: int, days_after: int, hour: int) -> int:
	var day_start := (now / MINUTES_PER_DAY + maxi(days_after, 0)) * MINUTES_PER_DAY
	var t := day_start + clampi(hour, 0, 23) * 60
	if t <= now:
		t += MINUTES_PER_DAY
	return t


## Corridas privadas que a flag [param flag] dispara e que ainda não foram marcadas.
static func rides_triggered_by(flag: String, rides: Array[PrivateRideData], flags: Dictionary) -> Array[PrivateRideData]:
	var out: Array[PrivateRideData] = []
	for r in rides:
		if r.trigger_flag == flag and not flags.has(scheduled_flag(r.id)):
			out.append(r)
	return out
