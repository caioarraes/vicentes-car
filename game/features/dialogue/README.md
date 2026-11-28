# feature: dialogue

Conversas com passageiros (M10) usando o Dialogic 2.0-alpha-20. **Único lugar que conhece o Dialogic** (AR3, AR9.4).

- **Porta de entrada:** `dialogue_bridge.gd` (`DialogueBridge`)
- **Regras puras:** `dialogue_commands.gd` (lê `[signal arg="..."]`: `tip:500`, `mood:+3`, `flag:x`, `affinity:quem:+1`)
- **Conteúdo:** `timelines/<passenger_id>.dtl` — sem arquivo = passageiro sem conversa
- **Emite (EventBus):** `dialogue_started`, `dialogue_finished`, `tip_received`, `player_stat_delta`, `story_flag_set`, `affinity_delta`
- **Escuta:** `passenger_boarded`
- **Testes:** `tests/features/dialogue/` (inclui checagem de que toda timeline só usa comandos válidos)

Escrever conversas: falante com espaço no nome vai entre aspas (`"Dona Célia": texto`); escolhas com `- texto`
e o conteúdo da escolha recuado com TAB. Lucas sempre tem uma opção ranzinza e uma gentil, nunca cruel (N7).
- **Cenas sem corrida:** escuta `cutscene_requested(id)` e toca `timelines/<id>.dtl` (ex.: finais). Comando novo: `rating:±1`.

Regras: nunca chamar outra feature diretamente; só EventBus ou GameState (AR9).
