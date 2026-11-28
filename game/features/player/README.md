# feature: player

Atributos do Lucas: energia, fome, humor, saúde (0–100, float). Mudam com o tempo, dormindo e comendo.

- **Porta de entrada:** `player_system.gd` (`PlayerSystem`: `sleep()` até as 7h, `eat()`, `take_break()` na praça) — a composição leva o carro até casa/lanchonete antes
- **Regras puras:** `player_rules.gd` (`decay`, `eat`, `apply_delta`)
- **Dados:** `data/player_config.tres` (ritmos, refeição, horas de sono — PLACEHOLDER)
- **Emite (EventBus):** `player_changed`, `money_spent` (comida)
- **Escuta:** `time_advanced`, `player_stat_delta`
- **Testes:** `tests/features/player/`

Regras: nunca chamar outra feature diretamente; só EventBus ou GameState (AR9).
