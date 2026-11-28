class_name RatingRules
extends RefCounted
## Avaliação do app (AR2): nota de cada corrida e efeito da nota nas ofertas.
## Testadas em tests/features/rides/test_rating_rules.gd.


## Nota que o passageiro dá (1–5). [param grumpy_roll] em 0–1 (sorteio injetado para testar).
static func ride_score(mood: float, wear: float, energy: float, dialogue_stars: int,
		grumpy_roll: float, cfg: RideConfig) -> float:
	var score := 5.0
	if mood < 30.0:
		score -= 1.5
	elif mood < 50.0:
		score -= 0.5
	if wear > 0.7:
		score -= 0.5  # carro barulhento
	if energy < 25.0:
		score -= 0.5  # motorista bocejando
	if grumpy_roll < cfg.grumpy_passenger_chance:
		score -= 1.0
	score += dialogue_stars
	return clampf(score, 1.0, 5.0)


## Média móvel: cada corrida puxa a nota um pouco.
static func updated_rating(current: float, score: float, cfg: RideConfig) -> float:
	return clampf(lerpf(current, score, clampf(cfg.rating_weight, 0.0, 1.0)), 1.0, 5.0)


## Quantas ofertas o app mostra com esta nota.
static func offers_for_rating(rating: float, cfg: RideConfig) -> int:
	if rating < cfg.low_rating:
		return cfg.low_rating_offers
	if rating >= cfg.high_rating:
		return cfg.high_rating_offers
	return cfg.offers_count


## Distância mínima das corridas com esta nota (nota alta = corridas mais longas).
static func min_ride_km_for_rating(rating: float, cfg: RideConfig) -> float:
	return cfg.high_rating_min_ride_km if rating >= cfg.high_rating else cfg.min_ride_km
