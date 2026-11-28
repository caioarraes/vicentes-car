# feature: story

Flags e afinidades (N16) e a agenda das corridas privadas (M11). Fonte da verdade no GameState (AR3). Finais: Fase 4.

- **Porta de entrada:** `story_system.gd` (`StorySystem.set_flag()`)
- **Regras puras:** `story_rules.gd` (quando marcar; o que cada flag dispara)
- **Dados:** `core/data/private_rides/*.tres` (gatilho, dias depois, hora, embarque, destino, tarifa, mensagem)
- **Emite (EventBus):** `private_ride_scheduled`
- **Escuta:** `new_game_started` (flag `inicio`), `story_flag_set`, `affinity_delta`, `passenger_boarded`
- **Testes:** `tests/features/story/`
- **Finais (N15/N16):** `StoryRules.ending()`; ao ouvir `debt_paid_off`, emite `ending_reached` e `cutscene_requested("final_<id>")`.

Regras: nunca chamar outra feature diretamente; só EventBus ou GameState (AR9).
