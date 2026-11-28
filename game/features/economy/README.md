# feature: economy

Único lugar que muda o saldo e a dívida. Fim do dia: aluguel do carro (e da casa a cada 7 dias);
a cada 7 dias, a parcela do Vargas. Parcela sem dinheiro = aviso + multa; avisos no limite = derrota (M5, N17).
Conta sem dinheiro vira dívida com juros (dinheiro nunca fica negativo).

- **Porta de entrada:** `economy_system.gd` (`EconomySystem`: `pay_extra()`, `next_installment_day()`, `installment_cents()`)
- **Regras puras:** `economy_rules.gd`
- **Dados:** `data/economy_config.tres` (PLACEHOLDER)
- **Emite (EventBus):** `money_changed`, `game_over`, `debt_paid_off`
- **Escuta:** `ride_finished`, `money_spent`, `tip_received` (gorjeta cai pela metade com humor baixo), `day_ended`
- **Testes:** `tests/features/economy/`

Regras: nunca chamar outra feature diretamente; só EventBus ou GameState (AR9).
