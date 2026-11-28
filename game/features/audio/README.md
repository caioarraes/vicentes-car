# feature: audio

Música em loop e efeitos sonoros, tocados por sinais do EventBus. Sons gerados por `tools/gen_audio.py`
(sintetizados, sem arquivos de terceiros). Barramentos: Master, Music, SFX (`default_bus_layout.tres`).

- **Porta de entrada:** `audio_system.gd` (`AudioSystem.play(nome)`)
- **Escuta:** `money_changed` (moeda), `private_ride_scheduled`/`private_ride_due` (celular),
  `passenger_boarded` (ding), `game_over`, `ending_reached`

Regras: nunca chamar outra feature diretamente; só EventBus ou GameState (AR9).
