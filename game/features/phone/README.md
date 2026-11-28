# feature: phone

Celular in-game (views). Hoje: a agenda das corridas privadas (M11). Depois: app de corridas, mensagens, banco.

- **Porta de entrada:** `agenda_view.gd` (`AgendaView`)
- **Escuta:** `private_ride_scheduled`, `private_ride_due`, `state_replaced`

Regras: nunca chamar outra feature diretamente; só EventBus ou GameState (AR9).
