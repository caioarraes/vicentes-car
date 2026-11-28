# Decisões mecânicas

**Tipo de memória:** semântica. Toda mecânica decidida vira `M#` com data, quem, porquê e alternativas.
**Fonte do escopo:** `PLANO_DESENVOLVIMENTO.md` seção 4.

---

## Decidido
- M1 — **Loop diário** de gestão de vida (acordar → necessidades → corridas → gastar → dormir).
  (2026-11-27 · usuário · inspiração de gênero estilo *Punch Club*)
- M2 — **Corridas são um mini-jogo de direção top-down** (o jogador busca e entrega o passageiro no mapa).
  (2026-11-27 · plano aceito pelo usuário)

### M3 — Profissão: começa no app e evolui até ter frota
- Data: 2026-11-27 · Quem: usuário (opção recomendada pelo Claude)
- Decisão: o protagonista começa como motorista de app com **carro alugado** e pode evoluir para
  carro próprio e depois **frota** (carros e motoristas contratados).
- Porquê: dá uma progressão clara, do começo apertado até a gestão, e cria uma segunda camada de jogo no final.
- Alternativas descartadas:

  | Opção | Motivo |
  |---|---|
  | Só app | progressão curta, sem fase de gestão |
  | Só taxista | menos ligado ao celular in-game ([[ui-e-hud]]) |
  | Jogador escolhe o caminho | dobra o conteúdo para um dev solo |

- Por que alugado: o agiota tomou o carro do avô ([[mundo-e-narrativa]] N10). Recuperá-lo só acontece no final bom (N14).
- Em aberto dentro de M3: o táxi aparece em algum momento (ex.: comprar uma placa de táxi como ramo da frota)?

### M4 — Direção híbrida ⚠️ SUBSTITUÍDA por M9
- Data: 2026-11-27 · Quem: usuário (opção recomendada pelo Claude)
- Decisão: corridas **comuns** podem ser simuladas em viagem acelerada; corridas **especiais** e eventos
  são **dirigidas** no mapa top-down.
- Porquê: evita que dirigir vire repetição cansativa, mas mantém o mini-jogo de M2 nos momentos que importam.
- Alternativas descartadas: sempre dirigir (cansa), opcional por corrida (empurra o jogador a sempre pular).
- Em aberto dentro de M4: a corrida simulada usa as habilidades e atributos para calcular o resultado?
  Dá para assumir o volante no meio dela?

### M5 — Derrota: dívida com prazo
- Data: 2026-11-27 · Quem: usuário (opção recomendada pelo Claude)
- Decisão: contas atrasadas viram dívida. Passar do limite ou do prazo leva a **perder o carro / game over**.
- Porquê: cria pressão real nas escolhas do dia a dia, no espírito do gênero.
- Alternativas descartadas: sem derrota (pouca tensão), perder o carro e voltar à estaca zero (frustrante sem ser decisivo).
- Impacto: a dívida passa a ser mecânica de [[economia]].
- Game over **não** é um dos finais: tela de derrota e volta ao último save ([[mundo-e-narrativa]] N17).
- Em aberto dentro de M5: há aviso antes (cobrança, juros) e chance de renegociar? Save único ou vários slots?

### M6 — Objetivo: história com final + modo livre
- Data: 2026-11-27 · Quem: usuário (opção recomendada pelo Claude)
- Decisão: há um objetivo principal com **final**; depois dele o jogo continua em **modo livre (sandbox)**.
- Porquê: dá direção e um fim satisfatório sem cortar quem quer continuar crescendo a frota.
- Alternativas descartadas: sandbox infinito (sem direção), campanha fechada (encerra o jogo de quem gosta de gestão).
- Objetivo definido em [[mundo-e-narrativa]] N4: **quitar uma dívida**.

### M7 — Tipos de combustível / motor
- Data: 2026-11-27 · Quem: usuário
- Decisão: carros podem ser a **gasolina**, **álcool (etanol)** ou **elétricos**. Cada tipo gasta mais
  ou menos dinheiro por km, e trocar de carro é uma forma de economizar.
- Porquê: o gasto com combustível é uma das pressões centrais do dia a dia; ter opções transforma
  esse gasto em decisão de investimento.
- Proposta de diferenças (recomendação, valores a balancear em [[economia]]):

  | Tipo | Custo por km | Autonomia | Reabastecer | Preço do carro |
  |---|---|---|---|---|
  | Gasolina | alto | alta | rápido, posto em todo lugar | baixo/médio |
  | Álcool | médio (rende menos por litro, mas é mais barato) | média | rápido | baixo/médio |
  | **Flex** | escolhe na bomba | — | rápido | médio |
  | Elétrico | muito baixo | baixa | **demora horas** (custa tempo do relógio) e poucos pontos de recarga | alto |

- Ideia extra (recomendação): preço da gasolina e do álcool varia; no carro flex, compensa álcool quando
  ele custa até ~70% da gasolina — decisão "real" que o jogador aprende.
- Em aberto: o carro alugado inicial é a gasolina? Existe GNV ou híbrido?

### M8 — O deslocamento até o passageiro também custa
- Data: 2026-11-27 · Quem: usuário
- Decisão: o jogador gasta combustível (dinheiro) **para chegar até o passageiro** e **para levá-lo** ao destino.
  Só a segunda parte é paga pela corrida.
- Porquê: obriga a avaliar se uma corrida vale a pena (passageiro longe = lucro menor), como na vida real.
- Consequência: a tela do app precisa mostrar distância até o passageiro, distância da corrida e valor,
  para o jogador decidir aceitar ou recusar (ver [[ui-e-hud]]).
- Em aberto: recusar muitas corridas derruba a nota no app?

### M9 — Corridas simuladas são o núcleo; dirigir é um minigame à parte (substitui M4)
- Data: 2026-11-27 · Quem: usuário
- Decisão: as corridas do dia a dia são **simuladas** (aceitar, viagem acelerada, resultado, diálogo).
  **Dirigir** no mapa top-down vira um **minigame separado**, não a forma principal de fazer corridas.
- Porquê: em 2D as corridas simuladas funcionam melhor e deixam espaço para os diálogos (M10);
  o minigame de direção fica mais simples e focado.
- Substitui: M4 (híbrida, em que corridas especiais eram dirigidas).
- Em aberto: quando o minigame aparece? (corrida urgente, bônus opcional, desafio do dia, evento)
  Ele dá recompensa em dinheiro, habilidade ou reputação?

### M10 — Diálogos com passageiros contam a história
- Data: 2026-11-27 · Quem: usuário
- Decisão: o jogo tem **diálogos** durante as corridas, usados para contar a história e cativar o jogador.
- Porquê: a corrida simulada (M9) é o momento natural de conversa; passageiros viram personagens.
- Recomendações: passageiros recorrentes com arco próprio; escolhas de resposta que afetam gorjeta,
  humor e relacionamento; a história principal (M6) avança por esses encontros.
- Detalhes de conteúdo e tom ficam em [[mundo-e-narrativa]].
- Diálogos **têm escolhas** que afetam relacionamentos e levam a 3 finais ([[mundo-e-narrativa]] N8, N15–N16).
- O sistema precisa de **flags** (segredo descoberto, passageiros-chave vistos) e **contadores de afinidade**
  (no mínimo com o Vargas), salvos no save.
- Ferramenta de diálogo: **Dialogic 2** ([[arquitetura]] AR3).
- (Histórico) opções que estavam em aberto: ferramenta de diálogo (ex.: plugin Dialogic para Godot,
  ou formato próprio em JSON)?

### M11 — Corridas da história são corridas privadas agendadas (não podem ser perdidas)
- Data: 2026-11-27 · Quem: usuário
- Decisão: as corridas do modo história são **corridas privadas**, **marcadas com dias de antecedência**
  (data, hora, local). As **corridas do app continuam todos os dias**, como fonte de renda.
- Porquê: o jogador **se planeja** em volta delas — guardar energia, combustível e tempo para aquele horário,
  não aceitar uma corrida do app que atrase o compromisso. Separa com clareza "rotina para pagar contas"
  (app) de "momentos de história" (privadas).
- Consequências:
  - Os passageiros-chave do segredo e os encontros com o Vargas chegam por corrida privada
    ([[mundo-e-narrativa]] N16).
  - É preciso uma **agenda/calendário** no celular in-game ([[ui-e-hud]]).
  - As corridas do app ficam para humor do dia a dia, gorjetas e passageiros comuns (M10).
- Recomendações (não confirmadas):
  - Corridas privadas pagam melhor que as do app.
  - O agendamento chega por mensagem/ligação no celular ("o seu Vicente me levava toda terça…").
  - Avisos na véspera e uma hora antes.
- **Complemento (2026-11-27 · usuário):** corridas privadas são **exclusivas do modo história** e
  **não podem ser perdidas**. Não existem corridas privadas fora da história.
  - Porquê: a história nunca fica travada nem some por um erro de planejamento; o jogador vê todas as cenas.
  - Então o planejamento vale pelo **como** o jogador chega, não pelo **se** chega.
- **Como isso é garantido (2026-11-27 · usuário confirmou a recomendação do Claude):**
  - O app **não oferece** corridas que terminariam depois do horário marcado.
  - Na hora marcada, a corrida privada **começa automaticamente**, de onde o Lucas estiver.
- Recomendações ainda não confirmadas:
  - Chegar mal preparado tem custo, mas não cancela a cena: pouca energia ou fome mudam as falas
    disponíveis e o humor; combustível baixo obriga a parar no posto (custa tempo e $) antes da corrida.
  - No modo livre (depois do final, M6) não há mais corridas privadas.
- Em aberto:
  - O jogador pode remarcar (escolher outro dia) ou o horário é sempre fixo?
  - Chegar despreparado afeta a relação com o passageiro / fatores do final (N16), ou só o dinheiro e o humor?

## Como o protótipo da Fase 1 implementou (2026-11-27 · escolhas do Claude, a validar jogando)
- Cidade 12×8 quarteirões, 0,5 km por quarteirão, 2 min por km; distância = andar pelas ruas (Manhattan).
- O app mostra 3 ofertas com ida, corrida, tempo, tarifa, combustível estimado e **lucro**.
- **Reserva para o posto:** uma oferta fica **bloqueada** (aparece, mas não dá para aceitar) se o combustível
  não der para ida + corrida + **chegar ao posto depois**. Assim o jogador nunca fica sem combustível no meio da
  cidade, e precisa planejar o abastecimento. *(Recomendação — confirmar se é a sensação desejada.)*
- Ofertas que terminariam depois de uma corrida privada **não aparecem** (M11, decidido).
- "Esperar +10 min" gera novas ofertas; "Abastecer" dirige até o posto e enche com o dinheiro disponível.
- Dois carros para comparar: alugado a gasolina (12 km/L, $ 6,00/L) e a álcool (8,5 km/L, $ 4,10/L) —
  o álcool fica ~3% mais barato por km (próximo da regra dos 70%).

## Como o protótipo da Fase 2 implementou (2026-11-27 · escolhas do Claude, a validar jogando)
- 3 passageiros com nome nas corridas do **app**: **Dona Célia** (vizinha que conheceu o Vicente — primeira pista,
  flag `pista_vicente_1`), **Diego** (atrasado para entrevista), **Valentina** (influencer filmando).
- A oferta mostra o passageiro (`★ Dona Célia`); cada oferta tem 40% de chance de trazer alguém com nome
  que o Lucas ainda não conheceu. Cada um aparece **uma vez**; depois só passageiros genéricos (sem conversa).
- Cada conversa tem **uma escolha** (ranzinza x gentil, N7) que muda **gorjeta** e **humor**; a Célia também
  muda a afinidade com ela.
- A corrida só termina quando a conversa termina.
- Corridas **privadas** da história (M11) ainda não têm conversa — entram quando houver a agenda (Fase 3).

## Como o protótipo da Fase 3 implementou (2026-11-28 · escolhas do Claude, a validar jogando)
- **Atributos** decaem com o tempo: acordado −6 energia/h e +5 fome/h; dormindo +12 energia/h.
  Fome ≥ 80 dobra a perda de energia; fome 100 tira saúde; energia < 25 derruba o humor.
- **Energia < 15 bloqueia o app** ("vá dormir"). **Carro com 100% de desgaste quebra** e bloqueia o app até a oficina.
- **Lugares no mapa:** casa (C, dormir 8 h), lanchonete (L, comer $15), posto (P), oficina (O). O carro dirige até
  o lugar (gasta tempo e combustível) antes da ação. Sem combustível para chegar ao posto: **guincho** ($60).
- **Contas no fim do dia:** aluguel do carro $50/dia, aluguel da casa $150 a cada 7 dias. Faltou dinheiro → vira
  dívida com o Vargas com 20% de juros (dinheiro nunca fica negativo).
- **Parcela do Vargas:** $600 no fim dos dias 7, 14, 21... Sem dinheiro para ela inteira: não paga, multa de 10% e
  **aviso**. **2 avisos = fim de jogo** (tela de derrota, volta ao autosave do começo do dia — N17).
  Botão "Adiantar $100" para pagar antes.
- **Humor < 30 corta as gorjetas pela metade.**
- **Corridas privadas (M11) funcionando:** marcadas pela história, aparecem na agenda, começam sozinhas na hora —
  inclusive acordando o Lucas no meio do sono. Chegar com energia baixa custa humor.
- **Dormir vai até as 7h** (não mais 8 h fixas): força um dia de verdade por dia; dormir tarde = acordar
  cansado. *(Recomendação do aperto de 2026-11-28 — confirmar.)*
- **Humor cai um pouco a cada hora acordado** e **decide as gorjetas** das corridas comuns.
- **"Trocar carro" não enche mais o tanque** (mantém os litros) — era combustível infinito no protótipo.

### M12 — Folga / lazer recupera o humor
- Data: 2026-11-28 · Quem: usuário (escolheu entre folga, conversas boas e humor subir ao pagar a parcela)
- Decisão: existe uma **folga** que recupera o humor, custando tempo de trabalho.
- Porquê: o humor só descia; sem jeito de recuperar, ele ia a 10 e as gorjetas sumiam sem o jogador poder reagir.
- Como o protótipo fez (detalhes = recomendação do Claude): lugar **praça (F)** no mapa; **4 h**, humor
  **+8 por hora** de folga (+32; interrompida por corrida marcada rende proporcional); energia e fome correm normalmente.
  Substituiu o botão "Trocar carro" (ferramenta de teste da Fase 1; o código continua em `CarSystem.switch_car`).
- Resultado com o bot (15 dias, folga quando humor < 35): 2 folgas, humor ficou entre 40 e 69 (antes caía a 10),
  e a 2ª semana continuou apertada — a folga se paga em gorjetas, mas não sobra muito.
- Em aberto: folga em casa (TV) além da praça? Folga com custo em dinheiro (cinema, bar)?

### M13 — Avaliação do app muda as ofertas
- Data: 2026-11-28 · Quem: usuário (escolheu "nota muda as ofertas" entre isso, suspensão e só informativa)
- Decisão: nota de 1 a 5 estrelas; **nota alta = mais ofertas e corridas mais longas; nota baixa = menos ofertas**.
- Como o protótipo fez (detalhes = recomendação do Claude): cada corrida do app dá uma nota (5 − 1,5 se humor < 30
  ou − 0,5 se < 50; − 0,5 carro > 70% gasto; − 0,5 motorista com energia < 25; − 1 passageiro chato 10% das vezes;
  ± estrelas das conversas com `rating:±1`). A nota do Lucas é uma média móvel (peso 10% por corrida), começa em 4,8.
  Nota ≥ 4,7 → 4 ofertas e corridas de pelo menos 2 km; < 4,0 → 2 ofertas; no meio → 3.
  Corridas privadas não têm nota (não passam pelo app).

## Recomendações (não confirmadas)
**Atributos do personagem** (0–100, decaem com o tempo):
| Atributo | Cai com | Sobe com | Efeito se baixo |
|---|---|---|---|
| Energia | horas acordado, dirigir | dormir, café | direção mais lenta / risco de acidente |
| Fome | tempo | comer | perde energia mais rápido |
| Humor | corridas ruins, contas | lazer, gorjeta | piora avaliação dos passageiros |
| Saúde | fome/energia zeradas | dormir bem, médico | dias perdidos |

**Carro:** combustível (tipo em M7), desgaste (aumenta custo de oficina e chance de pane), limpeza (afeta avaliação).

**Corrida — máquina de estados:** `OFERTA → INDO_BUSCAR → COM_PASSAGEIRO (diálogo) → ENTREGUE`.
Pagamento = base + distância da corrida + gorjeta (depende de humor, limpeza, respostas no diálogo).
Custo = combustível da ida até o passageiro + da corrida (M8).

**Tempo:** cada ação consome horas do relógio; a corrida simulada avança o relógio pela distância.

**Progressão:** habilidades que sobem com uso (direção, navegação, carisma, mecânica) → corridas melhores.

## Em aberto
- Penalidades por atrasar (e por bater, no minigame de direção): só avaliação, ou também multa e dano no carro?
- Como funciona a fase de frota: contratar motoristas, repartir ganhos, manutenção de vários carros?
- Os detalhes pendentes dentro de M3 a M6 (acima).

Relacionados: [[economia]], [[ui-e-hud]], [[visao-do-jogo]], [[convencoes-codigo]]
