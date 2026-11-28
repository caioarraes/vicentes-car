# feature: city

View do mapa em grade (A2). O layout da cidade (dados) fica em `core/data/city_layout.tres`,
porque várias features calculam distâncias.

- **Porta de entrada:** `city_view.gd` (`CityView`: `set_markers()`, `clear_markers()`)
- **Escuta:** `car_drove` (anima o carro), `state_replaced`
- **Fase do roadmap:** Fase 1 (placeholder), arte na Fase 4

Regras: nunca chamar outra feature diretamente; só EventBus ou GameState (AR9).
