# feature: rides

Ofertas do app (M8), corrida simulada (M9), corridas privadas da história que começam sozinhas na hora (M11),
bloqueio de trabalho (cansado demais / carro quebrado).

- **Porta de entrada:** `ride_system.gd` (`RideSystem`: `refresh_offers()`, `wait_for_offers()`, `accept(id)`, `is_busy()`)
- **Regras puras:** `ride_rules.gd` (tarifa, custo da ida, viabilidade por combustível, geração de ofertas)
- **Dados:** `data/ride_config.tres` (valores PLACEHOLDER)
- **View:** `ride_offers_view.gd`
- **Emite (EventBus):** `car_drove`, `passenger_boarded`, `ride_finished`, `player_stat_delta` (chegou exausto), `story_flag_set` (`done_<id>`)
- **Escuta:** `private_ride_due`, `car_changed`, `state_replaced`, `dialogue_started`, `dialogue_finished` (espera a conversa acabar)
- **Testes:** `tests/features/rides/`
- **Avaliação (M13):** `rating_rules.gd` — nota de cada corrida do app; a nota do Lucas muda quantas ofertas e o tamanho das corridas. Emite `rating_changed`, escuta `ride_rating_delta`.

Regras: nunca chamar outra feature diretamente; só EventBus ou GameState (AR9).
