# feature: car

Andar pela cidade, combustível (M7), guincho, desgaste e oficina, troca de modelo alugado.

- **Porta de entrada:** `car_system.gd` (`CarSystem`: `drive_to(p)`, `refuel_at_station()`, `repair_at_workshop()`, `switch_car(id)`)
- **Regras puras:** `car_rules.gd`
- **Dados:** `core/data/cars/*.tres`, `core/data/fuels/*.tres` (compartilhados) e `data/car_service_config.tres` (guincho, oficina)
- **Emite (EventBus):** `car_drove`, `car_changed`, `money_spent`
- **Escuta:** `car_drove` (gasta combustível, desgasta, move)
- **Testes:** `tests/features/car/`

Regras: nunca chamar outra feature diretamente; só EventBus ou GameState (AR9).
