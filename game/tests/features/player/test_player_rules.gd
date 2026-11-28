extends GutTest
## Atributos do Lucas: limites, decaimento acordado/dormindo, fome, refeição.

var cfg: PlayerConfig


func before_each() -> void:
	cfg = PlayerConfig.new()  # valores padrão do script


func _stats(energy: float, hunger: float, mood: float = 60.0, health: float = 100.0) -> Dictionary:
	return {"energy": energy, "hunger": hunger, "mood": mood, "health": health}


func test_apply_delta_clamps_between_0_and_100() -> void:
	assert_eq(PlayerRules.apply_delta(60.0, 5.0), 65.0)
	assert_eq(PlayerRules.apply_delta(98.0, 5.0), 100.0)
	assert_eq(PlayerRules.apply_delta(2.0, -5.0), 0.0)


func test_awake_hour_costs_energy_and_adds_hunger() -> void:
	var s := PlayerRules.decay(_stats(80.0, 20.0), 60, false, cfg)
	assert_almost_eq(s["energy"], 80.0 - cfg.awake_energy_per_hour, 0.001)
	assert_almost_eq(s["hunger"], 20.0 + cfg.awake_hunger_per_hour, 0.001)


func test_small_steps_add_up_like_one_big_step() -> void:
	var s := _stats(80.0, 20.0)
	for i in 20:
		s = PlayerRules.decay(s, 3, false, cfg)  # 20 × 3 min = 1 h
	assert_almost_eq(s["energy"], 80.0 - cfg.awake_energy_per_hour, 0.001, "sem perder frações")


func test_sleep_recovers_energy() -> void:
	var s := PlayerRules.decay(_stats(10.0, 20.0), 8 * 60, true, cfg)
	assert_almost_eq(s["energy"], minf(100.0, 10.0 + 8 * cfg.sleep_energy_per_hour), 0.001)
	assert_almost_eq(s["hunger"], 20.0 + 8 * cfg.sleep_hunger_per_hour, 0.001)


func test_hunger_makes_energy_drop_faster() -> void:
	var fed := PlayerRules.decay(_stats(80.0, 10.0), 60, false, cfg)
	var starving := PlayerRules.decay(_stats(80.0, 90.0), 60, false, cfg)
	assert_lt(starving["energy"], fed["energy"])


func test_full_hunger_hurts_health() -> void:
	var s := PlayerRules.decay(_stats(80.0, 100.0), 60, false, cfg)
	assert_almost_eq(s["health"], 100.0 - cfg.starving_health_per_hour, 0.001)


func test_being_tired_lowers_mood() -> void:
	var s := PlayerRules.decay(_stats(10.0, 10.0, 60.0), 60, false, cfg)
	assert_lt(s["mood"], 60.0)


func test_decay_does_not_change_the_input() -> void:
	var original := _stats(80.0, 20.0)
	PlayerRules.decay(original, 60, false, cfg)
	assert_eq(original["energy"], 80.0)


func test_awake_hours_lower_mood_a_little() -> void:
	var s := PlayerRules.decay(_stats(80.0, 10.0, 60.0), 60, false, cfg)
	assert_almost_eq(s["mood"], 60.0 - cfg.awake_mood_per_hour, 0.001)


func test_sleep_lasts_until_wake_hour() -> void:
	var day := 1440
	assert_eq(PlayerRules.sleep_minutes(day + 22 * 60, 7, 60), 9 * 60, "22h → 7h = 9 h")
	assert_eq(PlayerRules.sleep_minutes(day + 2 * 60, 7, 60), 5 * 60, "dormir tarde = dormir pouco")
	assert_eq(PlayerRules.sleep_minutes(day + 6 * 60 + 30, 7, 60), 30 + 1440, "a 30 min das 7h (menos que o mínimo): vai até as 7h do dia seguinte")
	assert_eq(PlayerRules.sleep_minutes(day + 15 * 60, 7, 60), 16 * 60, "cochilo à tarde vai até de manhã")


func test_leisure_mood_is_proportional_to_time() -> void:
	cfg.leisure_mood_per_hour = 8.0
	assert_almost_eq(PlayerRules.leisure_mood(240, cfg), 32.0, 0.001)
	assert_almost_eq(PlayerRules.leisure_mood(90, cfg), 12.0, 0.001, "folga interrompida rende menos")
	assert_eq(PlayerRules.leisure_mood(-10, cfg), 0.0)


func test_eat() -> void:
	var s := PlayerRules.eat(_stats(80.0, 70.0, 50.0), cfg)
	assert_almost_eq(s["hunger"], 70.0 + cfg.meal_hunger, 0.001)
	assert_almost_eq(s["mood"], 50.0 + cfg.meal_mood, 0.001)
