# Vicente's Car — GDD (1 página)

> **Status:** APROVADO v1.0 · 2026-11-27 · aprovado pelo usuário. Fonte da verdade: não alterar sem decisão do usuário.
> Para mudar, crie uma nova versão (ex.: `GDD-v1.1.md`) a partir desta e registre o motivo em `memoria/`.
> Detalhes e o porquê de cada decisão: `memoria/` (índice em `MEMORY.md`).

---

## Pitch
**Lucas herda do avô uma dívida com um agiota e vira motorista de app para pagá-la. Cada passageiro revela um pouco do segredo do avô.**

Simulação de vida em pixel art com visão top-down: gerencie dinheiro, combustível e cansaço, escolha quais corridas valem a pena e converse com os passageiros de Nova Aurora até descobrir por que seu avô se endividou.

| | |
|---|---|
| **Gênero** | Simulação de vida / gestão + narrativa com escolhas |
| **Plataforma** | PC: Steam e itch.io (demo) |
| **Engine** | Godot 4 · GDScript |
| **Público** | Fãs de gestão de vida e de jogos narrativos curtos e emotivos |
| **Inspirações de gênero** | jogos de gestão de vida no estilo *Punch Club* |
| **Idiomas** | PT-BR e EN |

---

## História
O avô **Vicente**, motorista mais querido de **Nova Aurora**, morre e deixa para o neto **Lucas**, um jovem de 20 e poucos anos ranzinza de bom coração e sem rumo, uma dívida com o agiota **Sr. Vargas**. O Vargas foi colega de volante do Vicente e já tomou o carro do avô.

Lucas começa no app com um carro alugado. Aos poucos, em **corridas privadas** marcadas por quem conheceu o Vicente, os passageiros revelam o segredo: **o avô se endividou para pagar o tratamento que salvou o Lucas quando criança** e nunca contou nada a ele.

**Tom:** humor nas corridas do dia a dia, drama na história de fundo.

---

## Loop principal
```
Acordar → checar a agenda → cuidar de fome, energia e humor
→ corridas do app (renda do dia) + corrida privada marcada, se houver (história)
→ receber $ e avaliação → abastecer, pagar contas e a parcela da dívida → dormir → próximo dia
```

## Mecânicas centrais
1. **Ofertas de corrida:** o app mostra o valor, a distância até o passageiro e a distância da corrida. A ida até o passageiro **gasta combustível e não é paga**, então aceitar uma corrida é uma decisão.
2. **Corridas privadas da história:** são marcadas **com dias de antecedência** (data, hora e local) e ficam na agenda do celular. São **exclusivas da história** e **não podem ser perdidas**: o app não oferece corridas que atrapalhem o horário, e a corrida privada começa na hora marcada. O planejamento vale pelo **jeito** como o Lucas chega: com pouca energia, fome ou combustível, ele perde tempo, dinheiro e opções de fala. As corridas do app continuam todos os dias, como fonte de renda.
3. **Corridas simuladas:** a viagem é acelerada no mapa da cidade, com ruas retas em grade. Dirigir de verdade é um **minigame à parte**.
4. **Diálogos com escolhas:** respostas ranzinzas ou gentis afetam a gorjeta, o humor e os relacionamentos. Os passageiros do app trazem o humor do dia a dia; os das corridas privadas contam a história.
5. **Atributos que decaem:** energia, fome, humor e saúde, além da condição, do combustível e da limpeza do carro.
6. **Combustível como estratégia:** gasolina, álcool, flex ou elétrico. O elétrico é barato por km, mas a recarga é lenta e o carro custa caro.
7. **Progressão:** de carro alugado para carro próprio e, depois, uma **frota** com motoristas contratados.
8. **Dívida com prazo:** parcelas atrasadas acumulam. Passar do limite é **game over** (volta ao último save).

## Finais
Todos exigem **quitar a dívida**. Depois de qualquer final, o jogo continua em **modo livre**.

| Final | Condição | Resultado |
|---|---|---|
| **Bom** | descobriu o segredo + boa relação com o Vargas | reconciliação, e o **carro do Vicente volta** |
| **Agridoce** | descobriu o segredo, mas rompeu com o Vargas | conhece a verdade, mas perde o carro |
| **Frio** | não descobriu o segredo | dívida paga, e só |

---

## Arte e áudio
- **Arte:** pixel art top-down 3/4 · tiles de 16×16 · resolução base de 320×180 ou 480×270 *(a confirmar)* · paleta limitada · dia colorido e noite mais fria nos momentos de drama · retratos nos diálogos.
- **Áudio:** **rádio do carro** como sistema de música · música leve no dia a dia e temas emotivos na história · efeitos de motor, buzina, notificação do app e moedas.

## Diferencial
O concorrente mais próximo, *The Meter is Running* (2026), também tem táxi e dívida herdada, mas foca na gestão. **Vicente's Car aposta na história pessoal:** um segredo de família revelado por passageiros, escolhas de diálogo e três finais que medem quem o Lucas se tornou.

---

## Escopo do MVP (vertical slice, 30–60 min)
- 1 bairro de Nova Aurora · 1 carro alugado · 2 tipos de combustível
- Ofertas de corrida + corrida simulada + cálculo de lucro
- Atributos, relógio, casa, posto e contas
- 3–5 passageiros do app com diálogo
- Agenda no celular + **1 corrida privada** com o primeiro passageiro-chave do segredo
- Primeiro encontro com o Vargas e a primeira parcela da dívida
- Save/Load · menu · áudio básico

**Fora do MVP:** minigame de direção, frota, carro elétrico, finais completos, outros bairros.

---

## Em aberto (principais)
Aparência do Lucas e modelo do carro do Vicente · valor e prazo da dívida · número de passageiros-chave · se a relação com o Vargas fica visível para o jogador · se o Vargas sabe para que era o dinheiro · onde estão os pais do Lucas · penalidades por atraso · se a corrida privada pode ser remarcada · se chegar despreparado afeta o final.
