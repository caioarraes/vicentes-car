extends GutTest
## Avaliação do app: nota de cada corrida e efeito nas ofertas.

var cfg: RideConfig


func before_each() -> void:
	cfg = RideConfig.new()
	cfg.grumpy_passenger_chance = 0.1
	cfg.rating_weight = 0.1
	cfg.low_rating = 4.0
	cfg.low_rating_offers = 2
	cfg.high_rating = 4.7
	cfg.high_rating_offers = 4
	cfg.offers_count = 3
	cfg.min_ride_km = 1.0
	cfg.high_rating_min_ride_km = 2.0


func test_perfect_ride_is_five_stars() -> void:
	assert_eq(RatingRules.ride_score(80.0, 0.1, 80.0, 0, 0.5, cfg), 5.0)


func test_bad_mood_worn_car_and_tired_driver_lower_the_score() -> void:
	assert_eq(RatingRules.ride_score(20.0, 0.9, 10.0, 0, 0.5, cfg), 2.5, "5 − 1,5 − 0,5 − 0,5")


func test_grumpy_passenger_and_dialogue_stars() -> void:
	assert_eq(RatingRules.ride_score(80.0, 0.1, 80.0, 0, 0.05, cfg), 4.0, "passageiro chato")
	assert_eq(RatingRules.ride_score(20.0, 0.1, 80.0, 1, 0.5, cfg), 4.5, "conversa boa compensa")
	assert_eq(RatingRules.ride_score(80.0, 0.1, 80.0, 3, 0.5, cfg), 5.0, "nunca passa de 5")
	assert_eq(RatingRules.ride_score(10.0, 1.0, 0.0, -5, 0.0, cfg), 1.0, "nunca abaixo de 1")


func test_rating_is_a_moving_average() -> void:
	assert_almost_eq(RatingRules.updated_rating(4.8, 2.8, cfg), 4.6, 0.0001)


func test_rating_changes_offers() -> void:
	assert_eq(RatingRules.offers_for_rating(3.9, cfg), 2)
	assert_eq(RatingRules.offers_for_rating(4.5, cfg), 3)
	assert_eq(RatingRules.offers_for_rating(4.7, cfg), 4)
	assert_eq(RatingRules.min_ride_km_for_rating(4.8, cfg), 2.0, "nota alta: corridas mais longas")
	assert_eq(RatingRules.min_ride_km_for_rating(4.5, cfg), 1.0)
