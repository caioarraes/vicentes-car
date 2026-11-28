# Economia e balanceamento

**Tipo de memória:** semântica (valores e regras) + procedural (como balancear).
**Status:** nenhum valor decidido. Números aqui são **pontos de partida** para playtest.

---

## Decidido
- Regras que vêm de [[mecanicas]]: tipo de combustível muda o custo por km (M7); a ida até o
  passageiro custa e não é paga (M8); dívida com prazo é a derrota (M5).

## Fórmula base da corrida (recomendação)
```
lucro = valor_da_corrida + gorjeta
      − custo_por_km × (km_até_passageiro + km_da_corrida)
custo_por_km = preço_do_combustível / rendimento_do_carro
```
O jogador vê `valor`, `km até o passageiro` e `km da corrida` antes de aceitar.

## Recomendações (não confirmadas)
**Entradas:** corridas (base + km + bônus), gorjetas, bônus de meta diária/semanal do app.

**Saídas:**
| Tipo | Exemplo | Frequência |
|---|---|---|
| Fixas | aluguel da casa, aluguel do carro, celular/internet | semanal |
| Variáveis | combustível (gasolina / álcool / recarga elétrica), comida, lavagem | diária |
| Imprevistos | oficina, multa, pneu furado | eventos |
| Investimentos | upgrade do carro, carro novo, curso | escolha do jogador |

**Curva alvo:** primeira semana apertada (fecha no zero ou quase); a partir da 2ª–3ª semana o
jogador consegue escolher entre guardar ou investir.

## Valores do protótipo da Fase 1 (PLACEHOLDER, 2026-11-27)
| Item | Valor | Onde |
|---|---|---|
| Tarifa | $ 5,00 + $ 2,00/km da corrida | `features/rides/data/ride_config.tres` |
| Gasolina / álcool | $ 6,00/L · $ 4,10/L | `core/data/fuels/*.tres` |
| Carro gasolina / álcool | 12 km/L · 8,5 km/L, tanque 40 L | `core/data/cars/*.tres` |
| Dinheiro inicial / dívida | $ 200 · $ 50.000 | `core/state/new_game_config.tres` |

Resultado observado: corridas de 12–19 min dão ~$ 6–12 de lucro (~$ 30–40/h). Ainda sem contas nem dívida
cobrando, então não há pressão — isso vem na Fase 3.

## Valores da Fase 3 (PLACEHOLDER, 2026-11-28)
| Item | Valor | Onde |
|---|---|---|
| Dívida inicial | $ 9.000 | `core/state/new_game_config.tres` |
| Parcela / frequência | $ 600 a cada 7 dias · multa 10% · 2 avisos = derrota | `features/economy/data/economy_config.tres` |
| Aluguel carro / casa | $ 50/dia · $ 150 a cada 7 dias | `core/data/cars/*.tres`, `economy_config.tres` |
| Comida | $ 15 (−50 fome, +5 humor, 30 min) | `features/player/data/player_config.tres` |
| Oficina | até $ 200 (proporcional ao desgaste); desgaste 0,07%/km | `core/data/cars/*.tres` |
| Guincho | $ 60 | `features/car/data/car_service_config.tres` |

### O que a semana jogada pelo bot mostrou (2026-11-28)
Um bot jogou 8 dias na cena real (dorme cansado, come com fome, abastece, conserta, pega a corrida de maior lucro):
- ~35–50 corridas por dia, **~$ 500–700 brutos por dia**; dia 1 terminou com $ 675, dia 2 com $ 1.162.
- *(Resolvido no aperto abaixo.)* **Parecia fácil demais:** a parcela é ~$ 86 por dia e o lucro líquido passa de $ 400/dia. O bot só perdeu uma
  parcela porque adiantava dívida sem guardar para o dia 7.
- **Humor fica sempre em 100** (dormir e comer sobem mais do que o cansaço derruba) → hoje quase não importa.
- O bot trabalha ~18–20 h por dia; o cansaço não pesa o suficiente.
- Ideias para o usuário decidir: parcela maior ou tarifa menor; cansaço/fome mais rápidos; humor caindo com
  passageiros chatos ou horas no volante.

### Aperto de dificuldade (2026-11-28 · pedido do usuário: "aperte agora")
Metas usadas: (1) quem trabalha direitinho paga a parcela com pouca sobra; (2) não dá para trabalhar 18–20 h/dia;
(3) o humor pesa no bolso.

| O que mudou | Antes | Agora |
|---|---|---|
| Tarifa | $ 5,00 + $ 2,00/km | **$ 4,00 + $ 1,50/km** |
| Parcela do Vargas | $ 600 / 7 dias | **$ 1.200 / 7 dias** (dívida de $ 9.000 ≈ 7–8 semanas) |
| Dormir | 8 h fixas, a qualquer hora | **até as 7h da manhã** (dormir tarde = dormir pouco) |
| Fome acordado | 5/h | **6/h** |
| Humor acordado | só caía cansado | **−1,5/h sempre** (+ −3/h cansado) |
| Gorjeta nas corridas comuns | não tinha | **chance = humor/100, $ 1–4** (metade com humor < 30) |

Rodadas do bot (15 dias cada):
1. Só tarifa menor + cansaço mais rápido: **piorou** — cansar mais rápido fez o Lucas dormir mais cedo e viver
   "dias" de 18–20 h, trabalhando mais. Lição: o limite tem que ser o relógio, não só a energia.
2. Ciclo de 24 h + parcela $ 1.200: ainda fácil (~$ 1.650/semana) porque o bot ainda dormia a qualquer hora.
3. **Dormir até as 7h** (valores atuais): 1 dia de verdade por dia, ~14 h de trabalho, ~40 corridas.
   Semana 1 folgada (começa descansado e de bom humor); **semana 2 apertada**: pagou a 2ª parcela e terminou com
   menos dinheiro do que começou ($ 615 → $ 550). Humor foi de 57 a 10 em duas semanas e as gorjetas sumiram.

**Lacuna resolvida pela folga ([[mecanicas]] M12):** antes não havia jeito de recuperar humor além de comer e dormir.
Rodada 4 (com folga quando humor < 35): 2 folgas em 15 dias, humor entre 40 e 69, 2ª semana ainda apertada. Ideias para decidir:
folga/lazer (custa meio dia), conversas boas com passageiros, humor sobe ao pagar a parcela.

## Planilha de balanceamento (Fase 4, 2026-11-28)
- `docs/balanceamento.xlsx`, gerada por `python tools/gen_balance_sheet.py` — **lê os números direto dos `.tres`**
  (azul) + suposições de como se joga (amarelo) e faz as contas em fórmulas. Abas: Modelo, Cenários (horas/dia), Bot.
- Recalcular sem Excel: `soffice --headless --calc --convert-to xlsx --outdir <pasta> docs/balanceamento.xlsx`
  (o `recalc.py` do skill não funciona no Windows).
- A planilha **bate com o bot**: prevê ~41 corridas/dia (bot: ~40) e +$ 82 de sobra por semana com 14 h/dia.
- O que ela mostra: **com 12 h/dia falta $ 202 por semana** → hoje é preciso ~14 h/dia. Se a meta for
  "12 h dá conta", baixar a parcela para ~$ 1.000 ou subir a tarifa por km. Decisão do usuário.

## Como balancear (procedural)
- Todos os valores ficam em `Resource` / arquivos de dados, **nunca fixos no código** — ver [[convencoes-codigo]].
- Manter uma **planilha de balanceamento** (simular 7 e 30 dias) antes de mexer nos dados do jogo.
- Registrar aqui cada mudança de valor importante e o motivo (ex.: "gasolina +10% — semana 1 fácil demais").

## Em aberto
- Moeda: como a cidade é genérica ([[mundo-e-narrativa]] N2), usar moeda fictícia ou só o símbolo `$`?
- Valor total, parcelas e prazo da dívida da história ([[mundo-e-narrativa]] N4) — é o eixo do balanceamento.
- Dívida **existe** (é a condição de derrota, ver [[mecanicas]] M5). Falta definir: juros, prazo,
  limite e se há empréstimo voluntário.
- Economia da frota (ver [[mecanicas]] M3): quanto cada motorista contratado rende e custa?
- Inflação ou eventos econômicos (preço da gasolina e do álcool variando)? Ver ideia do flex em [[mecanicas]] M7.
- Quanto um carro elétrico precisa custar para levar N semanas para "se pagar"?

Relacionados: [[mecanicas]], [[ui-e-hud]]
