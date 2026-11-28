extends Node
## Autoload. Único canal entre features (AR9 regra 2).
## Features emitem e escutam sinais aqui; nunca se chamam diretamente.
## Ao criar um sinal novo, documente quem emite e quem escuta.

# --- Tempo (emitidos pelo Clock) ---
## O relógio andou de [param old_time] para [param new_time] (minutos absolutos).
signal time_advanced(old_time: int, new_time: int)
## Virou a hora. [param hour] = 0–23.
signal hour_passed(hour: int)
## Terminou o dia [param day] (passou da meia-noite).
signal day_ended(day: int)
## Chegou o horário de uma corrida privada da agenda (M11). Quem escuta: feature rides.
signal private_ride_due(ride_id: String)

# --- Carro (emite: car / rides; escuta: car, city view, HUD) ---
## O carro andou [param km] até o cruzamento [param to]. A feature car desconta o combustível.
signal car_drove(km: float, to: Vector2i)
## Combustível, posição ou modelo do carro mudaram. Views se atualizam.
signal car_changed

# --- Corridas (emite: rides; escuta: economy) ---
## Corrida do app entregue. [param km] = ida até o passageiro + corrida.
signal ride_finished(fare_cents: int, km: float)

## A nota do Lucas no app mudou (emite: rides).
signal rating_changed(rating: float)
## O passageiro entrou no carro (emite: rides; escuta: dialogue, story).
signal passenger_boarded(passenger_id: String)

# --- Diálogo (emite: dialogue) ---
## Uma conversa começou. Quem escuta (rides) espera dialogue_finished antes de entregar.
signal dialogue_started(passenger_id: String)
signal dialogue_finished(passenger_id: String)
## Efeitos pedidos pelas escolhas do diálogo. Cada um é aplicado pela feature dona.
signal tip_received(cents: int)                   ## escuta: economy
signal player_stat_delta(stat: String, delta: int) ## escuta: player
signal story_flag_set(flag: String)                ## escuta: story
signal affinity_delta(who: String, delta: int)     ## escuta: story
signal ride_rating_delta(stars: int)              ## escuta: rides (nota desta corrida)

# --- Lucas / história (emite: player, story) ---
## Atributos do Lucas mudaram.
signal player_changed

# --- Dinheiro (emite: quem gasta; escuta: economy) ---
## Pedido de gasto. Quem aplica no saldo é a feature economy.
signal money_spent(cents: int, reason: String)
## O saldo mudou (emite: economy).
signal money_changed(old_cents: int, new_cents: int)

# --- Agenda e dívida (Fase 3) ---
## Uma corrida privada foi marcada na agenda (emite: story; escuta: views do celular).
signal private_ride_scheduled(ride_id: String)
## Perdeu o jogo (M5, N17). Não é um final: volta ao último save. (emite: economy)
signal game_over(reason: String)
## A dívida chegou a zero (N4). (emite: economy; escuta: story)
signal debt_paid_off
## A história escolheu o final (N15/N16): "bom", "agridoce" ou "frio". (emite: story)
signal ending_reached(ending_id: String)
## Pedido para tocar uma cena de diálogo sem corrida (ex.: final). (emite: story; escuta: dialogue)
signal cutscene_requested(timeline_id: String)

# --- Estado e save ---
## Jogo novo começou (depois de state_replaced). Diferente de carregar um save.
signal new_game_started
## O GameState inteiro foi trocado (novo jogo ou load). Views devem se redesenhar.
signal state_replaced
## Save terminou. [param ok] = sucesso.
signal game_saved(slot: int, ok: bool)
## Load terminou. [param ok] = sucesso.
signal game_loaded(slot: int, ok: bool)
