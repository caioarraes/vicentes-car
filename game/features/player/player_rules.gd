class_name PlayerRules
extends RefCounted
## Regras puras dos atributos do Lucas (AR2). Testadas em tests/features/player/.

const MIN_VALUE := 0.0
const MAX_VALUE := 100.0


## Novo valor do atributo, sempre entre 0 e 100.
static func apply_delta(current: float, delta: float) -> float:
	return clampf(current + delta, MIN_VALUE, MAX_VALUE)


## Atributos depois de [param minutes] acordado ou dormindo. Não altera [param stats].
static func decay(stats: Dictionary, minutes: int, sleeping: bool, cfg: PlayerConfig) -> Dictionary:
	var s := stats.duplicate()
	if minutes <= 0:
		return s
	var h := minutes / 60.0
	var hunger := float(s["hunger"])

	var energy_rate := cfg.sleep_energy_per_hour if sleeping else -cfg.awake_energy_per_hour
	if not sleeping and hunger >= cfg.starving_threshold:
		energy_rate *= cfg.starving_energy_multiplier
	s["energy"] = apply_delta(float(s["energy"]), energy_rate * h)

	var hunger_rate := cfg.sleep_hunger_per_hour if sleeping else cfg.awake_hunger_per_hour
	s["hunger"] = apply_delta(hunger, hunger_rate * h)

	if sleeping:
		s["mood"] = apply_delta(float(s["mood"]), cfg.sleep_mood_per_hour * h)
	else:
		var mood_rate := -cfg.awake_mood_per_hour
		if float(s["energy"]) < cfg.tired_threshold:
			mood_rate -= cfg.tired_mood_per_hour
		s["mood"] = apply_delta(float(s["mood"]), mood_rate * h)

	if hunger >= MAX_VALUE:
		s["health"] = apply_delta(float(s["health"]), -cfg.starving_health_per_hour * h)
	elif sleeping:
		s["health"] = apply_delta(float(s["health"]), cfg.sleep_health_per_hour * h)
	return s


## Minutos de sono a partir de [param now] até a próxima [param wake_hour]:00.
## Dormir tarde = dormir pouco. Sempre pelo menos [param min_minutes].
static func sleep_minutes(now: int, wake_hour: int, min_minutes: int) -> int:
	var minute_of_day := now % 1440
	var wake := clampi(wake_hour, 0, 23) * 60
	var until := wake - minute_of_day
	if until < min_minutes:
		until += 1440
	return until


## Humor ganho com [param minutes] de folga (proporcional: folga interrompida rende menos).
static func leisure_mood(minutes: int, cfg: PlayerConfig) -> float:
	return maxf(minutes, 0) / 60.0 * cfg.leisure_mood_per_hour


## Atributos depois de uma refeição.
static func eat(stats: Dictionary, cfg: PlayerConfig) -> Dictionary:
	var s := stats.duplicate()
	s["hunger"] = apply_delta(float(s["hunger"]), cfg.meal_hunger)
	s["mood"] = apply_delta(float(s["mood"]), cfg.meal_mood)
	return s
