# Passagem de turno

**Tipo de memória:** episódica (o que aconteceu). Uma entrada por sessão, a mais recente no topo.

Modelo:
```
### AAAA-MM-DD — tema da sessão
- Feito:
- Falhou / ficou pela metade:
- Decisões tomadas:
- Lacunas novas:
- Próximos passos:
```

---

### 2026-11-27 — Escolha de engine, plano e montagem da memória
- Feito:
  - Levantamento do perfil e da ideia do jogo (simulação de motorista, estilo gestão de vida).
  - Comparativo de engines → Godot 4 + GDScript.
  - `PLANO_DESENVOLVIMENTO.md` criado (visão, engine, stack, sistemas, arquitetura, roadmap em 6 fases, riscos).
  - Sistema de memória criado com base nos slides "Oficina Inova Aí — Memória de IA":
    `CLAUDE.md`, `MEMORY.md`, `memoria/`.
  - Tópicos de design por área: [[direcao-de-arte]], [[mecanicas]], [[economia]], [[ui-e-hud]],
    [[mundo-e-narrativa]], [[audio]]. Pendências saíram de `decisoes.md` e foram para a área de cada uma.
- Falhou / ficou pela metade: nada. (O PDF dos slides só pôde ser lido como texto, sem imagens.)
- Decisões tomadas: D1, D2, D3 em [[decisoes]]; A1, A2 (ruas retas em grade) em [[direcao-de-arte]];
  M1 a M10 em [[mecanicas]]: app → frota, derrota por dívida com prazo, história com final + modo livre,
  tipos de combustível (gasolina/álcool/elétrico), ida até o passageiro também custa,
  **corridas simuladas como núcleo e direção como minigame à parte (M9 substitui M4)**, diálogos contam a história.
  N1–N4 em [[mundo-e-narrativa]]: tom misto (humor + drama), cidade genérica, protagonista fixo,
  objetivo = quitar uma dívida (ligada à derrota M5).
  N5–N8: dívida herdada de um parente (mistério de família), protagonista jovem adulto (20–30),
  ranzinza de bom coração, 2–3 finais (diálogos com escolhas).
  N9–N10: protagonista **Lucas** (homem, sem rumo antes da herança); dívida do **avô** (que o criou e era motorista)
  com um **agiota**, que tomou o carro do avô → por isso começa alugado; recuperar o carro é meta da história.
  N11–N14: o avô **Vicente** (motorista querido) se endividou para pagar o tratamento de uma doença do Lucas
  na infância e nunca contou; agiota **Sr. Vargas**, vilão com lado humano; o carro do Vicente só volta no final bom.
  N15–N18: três finais (bom / agridoce / frio), decididos por dívida quitada + segredo descoberto + relação com o Vargas;
  game over não é final; Vargas e Vicente foram colegas motoristas.
  N19–N20: jogo **Vicente's Car** ("O Carro do Vicente"), cidade **Nova Aurora**.
  "Passenger Seat" foi descartado por já existir na Steam.
- `GDD.md` v0.1 (rascunho, 1 página) escrito a partir de toda a memória. Aguarda revisão do usuário;
  quando aprovado, mover para `referencias/`.
- Pedido do usuário na revisão: **M11** — corridas da história viram corridas privadas agendadas com dias de
  antecedência; o app continua todo dia. GDD → v0.2; agenda adicionada em [[ui-e-hud]] e na Fase 3 do plano.
  Complemento do usuário: corridas privadas são **só da história** e **não podem ser perdidas** (GDD → v0.3).
  **Confirmado:** o app bloqueia corridas que conflitam com o horário + a corrida privada começa automaticamente.
  Ainda recomendação: despreparo custa tempo, $ e falas; sem corridas privadas no modo livre.
- **GDD aprovado** pelo usuário → `referencias/GDD-v1.0.md`. Mudanças futuras = nova versão.
- **Arquitetura decidida** (AR1–AR8 em [[arquitetura]]): pastas por feature, lógica pura + view, Dialogic 2,
  Resources `.tres`, um `GameState` + EventBus/Clock/SaveManager, save JSON versionado, tempo por ações, GUT.
  [[convencoes-codigo]] e a seção 5 do plano alinhadas; autoloads antigos (PlayerStats, CarState) descartados.
- **AR9 — máxima modularidade** (pedido do usuário). Propus 8 regras concretas + mapa de dependências;
  as 8 regras foram **confirmadas** pelo usuário.
- **Fase 0 (código):** `git init` (branch main, nada commitado ainda), `.gitignore`/`.gitattributes`;
  projeto Godot 4.7.2 em `game/` com `core/` funcional, READMEs das features, tela de debug e testes GUT.
  Validado headless + smoke test. Usuário pediu **protótipo sem arte** → A3.
- GUT 9.7.1 baixado (com autorização do usuário) → `game/addons/gut`. **20/20 testes passam.**
  Os 4 que falharam na primeira rodada eram API antiga do GUT nos testes; e o `SaveCodec` passou a usar
  `JSON.new().parse()` (mensagem de erro com linha, sem erro interno do motor).
- Ficou pendente: primeiro commit; git user.name não está configurado nesta máquina.
- **Fase 1 construída:** ofertas do app com lucro (M8), corrida simulada com o carro andando no mapa em grade,
  combustível gasolina/álcool, posto, filtro da agenda (M11). Cena principal = `prototype/phase1_main.tscn`.
  42/42 testes; uma corrida completa conferida na cena real. Escolhas de implementação registradas em
  [[mecanicas]] (reserva para o posto = recomendação), [[economia]] (valores placeholder) e [[arquitetura]]
  (dados compartilhados em `core/data/`, cena de composição).
- Pendente na Fase 1: **o usuário jogar** e dizer se escolher corridas já é interessante; primeiro commit.
- Usuário pediu para ir à **Fase 2 antes** de dar o retorno da Fase 1.
- **Fase 2 construída:** Dialogic 2.0-alpha-20 baixado (com autorização; ~6 MB) e isolado em `features/dialogue`;
  3 passageiros com conversa e escolha (Célia traz a 1ª pista do Vicente), gorjeta/humor/afinidade/flags pelo EventBus,
  features novas player e story. 52/52 testes; corridas com os 3 jogadas na cena real.
  Ajuste necessário: o layout do Dialogic foi encolhido para 480×270 no bridge.

### 2026-11-28 — Primeiro commit e GitHub
- Repositório **público**: https://github.com/caioarraes/vicentes-car (branch `main`). Escolhas do usuário:
  público (ciente de que `memoria/`, GDD e finais ficam visíveis), nome `vicentes-car`, autor com e-mail noreply
  do GitHub (configurado só neste repo). Primeiro commit `d4b4ebb` com as Fases 0–4.
- Fora do Git: `game/.godot/` e `build/` (o .exe/.zip da demo).

### 2026-11-28 — Fase 4 (vertical slice)
- Decisões do usuário: arte = 1ª versão gerada por código (A4); avaliação muda as ofertas (M13); baixar templates e
  gerar o .exe (publicar no itch é com ele); finais em versão curta.
- Feito: avaliação; 3 finais curtos + F9 de debug; menu principal / pausa (Esc) / opções salvas; áudio sintetizado
  + barramentos; pixel art (quarteirões, ruas, carro em 4 direções, ícones, marcadores); `docs/balanceamento.xlsx`;
  `docs/itch_page.md`; export preset de Windows. 91/91 testes; smoke na cena real (menu, pausa, nota, final bom).
- Corrigido pelo que as capturas mostraram: painéis translúcidos ilegíveis (agora opacos, `UiStyle`), botão
  "carregar" sobrando na tela de final, barra de cima desatualizada no final.
- **Build:** templates do Godot 4.7.2 baixados (1,28 GB, com autorização; só os de Windows x86_64 instalados, o
  pacote apagado). `build/VicentesCar-windows-demo.zip` (39,7 MB). Verificado: o .exe abre no menu sem erros; o pacote
  contém as 8 conversas, 6 sons, 18 sprites, sem testes/GUT. **Não verificado:** uma conversa tocando dentro do .exe
  (não deu para automatizar no build exportado) — usuário deve conferir jogando.
- **Bug achado pelo usuário** (fechou o .exe sem querer → crash): depois de uma conversa, fechar o jogo dava segfault.
  Causa no Dialogic alpha + Godot 4.7 (reproduzido sem código nosso). Contorno `core/app_quit.gd` (ver [[arquitetura]]).
  Testado 3× (conversa + fechar janela = exit 0); 91/91 testes; .exe e .zip regerados.
- Decidido depois: a demo **não terá fim próprio** ("deixar como está") — joga-se o quanto quiser; os finais só
  aparecem quitando a dívida (ou com F9 no editor).
- Lacunas: com 12 h/dia falta dinheiro (planilha) — decidir; personagem e retratos sem arte; Dialogic ainda alpha; o pacote leva junto os arquivos de editor do
  Dialogic (inofensivo, deixa o .exe maior). Publicar no itch.io é com o usuário. Nada commitado ainda.

### 2026-11-28 — Fase 3 (gestão)
- Feito: atributos com decaimento; casa/lanchonete/posto/oficina no mapa; guincho; desgaste; contas diárias,
  parcela do Vargas a cada 7 dias, multa, avisos e derrota; agenda + corridas privadas (`vargas_1`, `celia_2`, com
  conversas novas e a 2ª pista); autosave à meia-noite; tela de derrota. Cena principal agora `prototype_main.tscn`.
  "Trocar carro" não enche mais o tanque. 80/80 testes.
- Verificado: bot jogou 8 dias na cena real sem erros (corridas privadas na hora, inclusive acordando o Lucas;
  2ª conversa da Célia disparada pela 1ª pista; parcela atrasada dá aviso). Derrota forçada mostra a tela certa.
- Corrigido pelo que o bot achou: desgaste rápido demais (0,2%→0,07%/km), flag `met_generico`, animação sem passos,
  botões sobrepostos, barra de cima desatualizada depois do fim do dia.
- Decisões tomadas: nenhuma do usuário; todas as escolhas da Fase 3 estão como recomendação em [[mecanicas]].
- Lacunas novas: **balanceamento** — está fácil demais e o humor fica sempre em 100 (ver [[economia]]).
- Próximos passos: usuário joga uma semana; decidir o balanceamento; primeiro commit (ainda nada commitado);
  depois Fase 4 (vertical slice: arte, finais).
- **Aperto de dificuldade** (usuário pediu "aperte agora"): tarifa menor, parcela $ 1.200/7 dias, dormir até as 7h,
  humor caindo com o trabalho e decidindo as gorjetas. 3 rodadas de 15 dias com o bot (detalhes em [[economia]]):
  agora a 2ª semana fica apertada. 83/83 testes. Lacuna de humor resolvida com a **folga** (M12, escolha do usuário): praça no mapa, 4 h, humor +32; bot com 2 folgas
  em 15 dias manteve o humor entre 40 e 69 e a 2ª semana seguiu apertada. 84/84 testes.
  Lacunas: remarcar ou não; despreparo afeta o final ou não.
- Pesquisa: achado o concorrente **The Meter is Running** (2026, táxi + dívida herdada), anotado em
  [[visao-do-jogo]] e nos riscos do plano.
- `PLANO_DESENVOLVIMENTO.md` ajustado: Fases 1–2 agora são corrida simulada e diálogo; minigame de direção foi para a Fase 5.
- Lacunas novas: aparência do Lucas; se o Vargas sabe do motivo da dívida;
  pais do Lucas; valor da dívida; passageiros-chave do segredo; penalidades; como funciona a frota;
  juros e prazo da dívida; quando aparece o minigame de direção; diálogos com escolhas ou não; ferramenta de diálogo.
- Próximos passos:
  1. Fechar as decisões em aberto de design. Mecânicas e mundo já têm o principal fechado;
     Nomes também definidos. Fases 1, 2 e 3 construídas (ver entrada de 2026-11-28). Jogar/estudar *The Meter is Running*.
  2. Instalar Godot 4 e criar o repositório Git.
  3. Escrever GDD de 1 página.
  4. Fase 1 do roadmap: protótipo do carro top-down.
