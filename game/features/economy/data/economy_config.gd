class_name EconomyConfig
extends Resource
## Contas e dívida (M5, AR4). PLACEHOLDER do protótipo — balancear jogando.

## Parcela da dívida com o Vargas, cobrada a cada N dias (fim do dia).
@export var installment_cents: int = 60000
@export var installment_every_days: int = 7
## Multa por parcela atrasada (fração da parcela), somada à dívida.
@export var late_fee_fraction: float = 0.1
## Parcelas atrasadas até o Vargas tomar tudo (derrota).
@export var max_strikes: int = 2
## Aluguel da casa, cobrado a cada N dias.
@export var house_rent_cents: int = 15000
@export var house_rent_every_days: int = 7
## Conta que não deu para pagar vira dívida com o Vargas, com estes juros.
@export var unpaid_bill_interest: float = 0.2
## Gorjeta das corridas comuns do app: chance = humor/100; valor sorteado entre min e max.
@export var app_tip_min_cents: int = 100
@export var app_tip_max_cents: int = 400
## Humor baixo diminui as gorjetas (as das conversas também).
@export var low_mood_threshold: float = 30.0
@export var low_mood_tip_multiplier: float = 0.5
## Botão "pagar a mais" (adiantar dívida).
@export var extra_payment_cents: int = 10000
