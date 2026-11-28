# Arquitetura do projeto (Godot 4)

**Tipo de memória:** semântica (decisões) + procedural (como encaixar código novo).
Decisões usam o prefixo `AR#`. Detalhes de estilo de código: [[convencoes-codigo]].
**Status:** decidida em 2026-11-27, antes de existir código. Quando o projeto Godot for criado,
conferir aqui contra o código real e corrigir o que divergir.

---

## Decidido (2026-11-27 · usuário escolheu todas as opções recomendadas pelo Claude)

| ID | Decisão | Porquê | Descartado |
|---|---|---|---|
| AR1 | Pastas **por feature** | tudo de um sistema (corrida, diálogo…) fica num lugar só | por tipo de arquivo (espalha cada sistema) |
| AR2 | **Lógica pura + view**: regras em classes GDScript sem Node; cenas só mostram e repassam input | regras testáveis sem abrir cena; troca de visual não quebra regra | tudo em Nodes (difícil de testar) |
| AR3 | Diálogo com **Dialogic 2** | editor visual, escolhas, variáveis, retratos; menos código a manter | Ink (mais integração), JSON próprio (construir editor e parser) |
| AR4 | Dados em **Resources `.tres`** tipados | edição no Inspector, autocomplete, validação | CSV (precisa importador), JSON (sem tipo) |
| AR5 | **Um `GameState` + poucos autoloads** (`GameState`, `EventBus`, `Clock`, `SaveManager`) | um lugar só para o que vai no save; menos acoplamento | um autoload por sistema (tudo acessa tudo) |
| AR6 | Save em **JSON versionado** em `user://` | legível para debug; campo de versão permite migrar saves antigos | `.res` binário (frágil entre versões; carregar `.res` de terceiros pode executar código) |
| AR7 | Tempo **avança por ações** (`Clock.advance(minutos)`) | combina com gestão e com a agenda das corridas privadas ([[mecanicas]] M11) | tempo real acelerado (difícil de balancear) |
| AR8 | Testes com **GUT** na lógica pura | o mais usado; roda pela linha de comando (CI depois) | gdUnit4 (mais complexo), sem testes |

### AR9 — Software o mais modular possível
- Data: 2026-11-27 · Quem: usuário
- Decisão: cada parte do jogo deve ser **isolada**, para que um erro fique contido num módulo e seja
  **fácil de achar, corrigir ou trocar** sem mexer no resto.
- Porquê: dev solo; um bug em diálogo não pode quebrar economia; trocar uma peça (ex.: Dialogic) não pode
  exigir reescrever o jogo.
- Já apoiam isso: AR1 (por feature), AR2 (lógica pura + view), AR5 (estado num lugar só), AR8 (testes).

**Regras da AR9** (propostas pelo Claude, **confirmadas pelo usuário em 2026-11-27**):
1. **Dependência numa direção só:** `features/*` → `core/`. O `core/` nunca conhece uma feature.
2. **Features não se chamam diretamente.** Uma feature fala com outra só por **sinais do `EventBus`**
   ou lendo o `GameState`. Ex.: `rides` emite `ride_finished(lucro)`; `economy` escuta e credita.
3. **Cada feature tem uma porta de entrada pública** (`<feature>_api.gd` ou o próprio `*_system.gd`);
   o resto da pasta é interno. Quem usa a feature só chama essa porta.
4. **Dependências externas atrás de um adaptador:** Dialogic só é usado dentro de `features/dialogue/`
   (a "ponte" de AR3). Trocar de ferramenta = reescrever só essa pasta.
5. **Cada feature pode ser desligada** sem quebrar as outras (ex.: rodar o jogo sem `driving/`).
   Teste de fumaça: o jogo abre e um dia passa com a feature removida do autoload/cena principal.
6. **Erros ficam contidos:** a porta de entrada valida o que recebe; em dado inválido usa `push_error()`
   e um valor seguro, em vez de travar o jogo.
7. **Arquivos pequenos e de uma responsabilidade** (referência: até ~200–300 linhas por script).
8. **Testes por feature** em `tests/<feature>/`; mudar uma feature só deve exigir rodar os testes dela
   e os de integração.

---

## Mapa de dependências (AR9)
```
            ┌──────────── core/ ─────────────┐
            │ GameState · EventBus · Clock · │
            │ SaveManager                    │
            └──────────────▲─────────────────┘
                           │ (só features → core)
 ┌───────┬────────┬────────┼────────┬────────┬────────┬───────┐
 rides  economy  player   car    dialogue  story   phone   city/driving
   └──── conversam entre si só por sinais do EventBus ────┘
                    dialogue ──► Dialogic (adaptador, AR9.4)
```

---

## Estrutura de pastas (AR1)
```
res://
├── core/                    # autoloads e infraestrutura
│   ├── game_state.gd        # AR5: tudo que vai no save
│   ├── event_bus.gd         # sinais globais
│   ├── clock.gd             # AR7: avança por ações
│   └── save_manager.gd      # AR6: JSON versionado
├── features/
│   ├── rides/               # ofertas do app, corridas privadas, simulação
│   │   ├── ride_system.gd   # lógica pura (AR2)
│   │   ├── ride_offer_view.tscn / .gd
│   │   └── data/            # .tres (AR4)
│   ├── dialogue/            # integração com Dialogic + timelines
│   ├── economy/             # lucro, contas, dívida
│   ├── player/              # atributos do Lucas
│   ├── car/                 # carros, combustível, desgaste
│   ├── phone/               # celular in-game: app, agenda, mensagens
│   ├── story/               # flags, afinidade, lógica dos finais
│   ├── city/                # mapa em grade, locais
│   └── driving/             # minigame de direção (pós-MVP)
├── ui/                      # Theme global, componentes comuns
├── assets/                  # arte, áudio, fontes (originais)
└── tests/                   # GUT, espelhando features/
```

## Camadas e fluxo (AR2 + AR5)
```
Input do jogador
  → View (cena .tscn)               só mostra e repassa
  → System (lógica pura, RefCounted) aplica a regra
  → GameState                        muda o estado
  → EventBus emite sinal             (ex.: money_changed, ride_finished)
  → Views escutam e se atualizam
```
- Systems **não** conhecem cenas. Views **não** mudam o `GameState` diretamente.
- Systems de features diferentes **não** se chamam: conversam pelo `EventBus` (AR9).
- Systems recebem o estado e os dados por parâmetro → fáceis de testar com GUT.

## Peças-chave
- **`GameState`** (AR5): Lucas (atributos), carro atual, dinheiro, dívida, agenda, flags e afinidades da
  história, dia/hora. Tem `to_dict()` / `from_dict()`.
- **`Clock`** (AR7): `advance(minutos)` → emite `time_advanced`, `hour_passed`, `day_ended`.
  Antes de avançar, checa a agenda no `GameState`: se a ação passaria do horário de uma corrida privada,
  para no horário e emite `private_ride_due` — quem começa a corrida é a feature `rides`, que escuta o sinal
  (o `Clock` não conhece features, AR9). Regra de [[mecanicas]] M11.
- **`RideSystem`**: gera ofertas do app **filtrando** as que terminariam depois da próxima corrida privada (M11);
  calcula o lucro (fórmula em [[economia]]).
- **`StorySystem`**: guarda flags e afinidade (o Vargas e outros) e decide o final (lógica de [[mundo-e-narrativa]] N16).
- **Dialogic (AR3)**: o `GameState` é a **fonte da verdade** das flags. As timelines leem e escrevem flags
  por uma ponte em `features/dialogue/` (não guardar estado da história só nas variáveis do Dialogic).
- **Save (AR6)**: `{"save_version": 1, "state": {...}}`. Ao mudar o formato, aumentar a versão e escrever
  a migração em `save_manager.gd`.

## Dados (AR4) — Resources previstos
`CarData` (tipo de combustível, rendimento, preço) · `FuelData` (preço, tempo de abastecer) ·
`PassengerData` (perfil, falas do app) · `PrivateRideData` (dia, hora, local, timeline do Dialogic, flags que libera) ·
`EconomyConfig` (aluguel, parcelas, valores base).

## O que testar primeiro (AR8)
Cálculo de lucro · decaimento de atributos · filtro de ofertas pela agenda · lógica dos finais ·
ida e volta do save (`to_dict` → `from_dict`).

## Estado real do código (2026-11-27, Fase 0)
- Projeto Godot em **`game/`** (raiz do repo = documentação). Godot **4.7.2** (instalado via winget).
- Existe: `core/` completo (EventBus, GameState + GameStateData, Clock + ClockRules, SaveManager + SaveCodec,
  NewGameConfig `.tres`), pastas `features/*` com README (responsabilidade, porta de entrada, sinais),
  `debug/debug_main.tscn` (tela de teste), `tests/core/` (3 arquivos GUT).
- Validado com Godot headless: importa sem erros; smoke test passou (Clock para na corrida privada, fim de dia,
  entrada inválida rejeitada sem travar, save/load idêntico).
- **GUT 9.7.1** instalado em `game/addons/gut` (versão feita para Godot 4.7; plugin ativado).
  **20/20 testes passam** (2026-11-27). Dialogic 2 ainda não instalado (Fase 2).
- Atenção GUT 9.7: usar `assert_push_error_count(n)` / `assert_engine_error_count(n)` para contar erros;
  `assert_push_error(texto)` agora recebe o texto da mensagem.

### Fase 1 (2026-11-27) — o que foi construído
- `core/data/`: `CarData`, `FuelData`, `CityLayout` + `.tres` e `Catalog` (índice por id).
- `features/rides` (RideSystem, RideRules, RideOffer, RideConfig, view de ofertas),
  `features/car` (CarSystem, CarRules), `features/economy` (EconomySystem), `features/city` (CityView).
- Cena principal: `prototype/phase1_main.tscn`. A tela de debug antiga continua em `debug/`.
- **42/42 testes passam.** Uma corrida completa foi jogada na cena real (script temporário): dinheiro, combustível,
  posição e relógio batem exatamente com a oferta; aceitar outra corrida durante uma corrida é recusado.

### Fase 2 (2026-11-27) — o que foi construído
- **Dialogic 2.0-alpha-20** instalado em `game/addons/dialogic` (versão que corrige o Godot 4.7; ainda alpha).
  Autoload `Dialogic` registrado. O Godot troca o caminho dele por `uid://...` no `project.godot` — normal;
  num clone novo, abra o editor (ou rode `--headless --import`) uma vez antes de jogar, para criar o cache de UIDs.
- `features/dialogue` (DialogueBridge + DialogueCommands + `timelines/*.dtl`), `features/player`, `features/story`.
- Passageiros em `core/data/passengers/*.tres`; conversa por convenção em `features/dialogue/timelines/<id>.dtl`.
- Fluxo: rides emite `passenger_boarded` → dialogue (se houver timeline) emite `dialogue_started` e roda o Dialogic
  → `[signal]` das escolhas viram `tip_received` / `player_stat_delta` / `story_flag_set` / `affinity_delta`
  → rides espera `dialogue_finished` para entregar. Sem a feature dialogue, a corrida segue normal (AR9.5).
- O layout padrão do Dialogic é para ~1080p; o bridge encolhe as partes para 480×270 (`PROTOTYPE_LAYOUT`).
- **52/52 testes.** Corridas com Valentina, Diego e Célia jogadas na cena real (script clicando nas escolhas):
  tarifa + gorjeta, humor e "já conheceu" corretos; passageiro conhecido não volta nas ofertas.
- Para automatizar escolhas do Dialogic: emitir `choice_selected` no botão (não `pressed`).

### Fase 3 (2026-11-28) — o que foi construído
- Regras puras novas: `PlayerRules.decay/eat`, `EconomyRules` (contas, parcela, avisos, adiantar, gorjeta por humor),
  `CarRules` (guincho, desgaste, oficina), `RideRules.work_block_reason`, `StoryRules` (agenda).
- Dados novos: `core/data/private_rides/*.tres` (corridas privadas), configs em `features/*/data/`.
- Atributos do Lucas viraram **float** no `GameState` (o decaimento por minuto não pode se perder no arredondamento);
  `debt_strikes` no estado; convenções `met_<id>` e `done_<id>` em `GameStateData`.
- Sinais novos: `private_ride_scheduled`, `game_over`, `debt_paid_off`, `new_game_started`.
- Cena principal: **`prototype/prototype_main.tscn`** (substituiu `phase1_main`). Autosave no slot 0 a cada meia-noite;
  "Salvar/Carregar" usam o slot 1; a derrota oferece voltar ao autosave.
- **80/80 testes.** Um bot jogou 8 dias na cena real sem nenhum erro; derrota forçada mostra a tela certa.
- Scripts de teste ad hoc que chamam `quit()` com o Dialogic carregado dão *segfault* ao fechar (depois de tudo rodar);
  não acontece jogando normalmente.

### Fase 4 (2026-11-28) — o que foi construído
- **Avaliação** (`features/rides/rating_rules.gd`), **finais** (`StoryRules.ending`, cenas `final_*.dtl`,
  sinais `ending_reached` / `cutscene_requested`), **áudio** (`features/audio`), **art** (`assets/sprites`, desenhada
  pelo `CityView`), **menus** em `ui/menus/` (principal, pausa com Esc, opções) + `ui/settings_store.gd`
  (`user://settings.cfg`) + `ui/ui_style.gd`.
- Cena inicial agora é **`ui/menus/main_menu.tscn`**; ela abre `prototype/prototype_main.tscn` (novo jogo ou autosave
  via `LaunchIntent`). Os timers da corrida respeitam a pausa (`create_timer(t, false)`).
- Ferramentas em `tools/` (fora do jogo): `gen_art.py`, `gen_audio.py`, `gen_balance_sheet.py`.
- Export: `game/export_presets.cfg` (Windows, versionado), saída em `build/windows/` (ignorado pelo Git).
- **91/91 testes.** Smoke na cena real: menu → jogo, pausa/despausa, nota inicial 4,8 = 4 ofertas, F9 → final bom.

### Como aplicamos a AR9 na prática (decisões de implementação do Claude — revisar se quiser)
- **Dados usados por várias features ficam em `core/data/`** (carros, combustíveis, layout da cidade).
  Features leem esses dados; só a dona muda o estado correspondente no `GameState`.
- **Cena de composição** (`prototype/`, depois a cena principal de verdade) é o **único lugar que conhece
  várias features**: cria os systems e liga as views (ex.: passar o mouse na oferta → marcador no mapa).
- Sinais locais de uma feature (ex.: `RideSystem.offers_changed`) só são usados pelas views dessa feature
  ou pela composição. Entre features: só o `EventBus`.
- Scripts com `--script` (testes ad hoc fora do GUT) não podem citar classes que usam autoloads:
  são compilados antes dos autoloads existirem.

## Bug conhecido: crash ao fechar depois de uma conversa (2026-11-28)
- Sintoma: depois que o Dialogic toca uma conversa, fechar o jogo dá *segfault* (exit 139) na desmontagem final.
  O usuário viu ao fechar o .exe. **Reproduzido só com Dialogic** (`Dialogic.start` + `quit`), sem código nosso.
- Tentado sem sucesso: `Dialogic.clear()`, liberar o layout, limpar os caches `static var` do Dialogic.
  Pista: o Dialogic carrega partes do layout com `load_threaded_*`.
- **Contorno:** `core/app_quit.gd` — a feature dialogue liga `AppQuit.hard_exit_needed` ao começar uma conversa;
  o menu e a cena do jogo, ao fechar a janela ou em "Sair", chamam `AppQuit.quit()`, que encerra o próprio processo
  (`OS.kill`) sem passar pela desmontagem. Nada se perde (saves já estão no disco). Testado: conversa + fechar = exit 0.
- **Remover o contorno** quando atualizar Dialogic/Godot: tocar uma conversa, fechar, ver se o exit code é 0.
- Vale reportar no GitHub do Dialogic (com a reprodução mínima) — decisão do usuário.

## Em aberto
- Dialogic ainda é **alpha**: atualizar com cuidado (o alpha-20 já quebrou saves de versões anteriores).
- Personagens do Dialogic (`.dch`, com cor e retrato) quando houver arte; hoje os falantes são criados na hora.
- Localização (PT-BR/EN): usar o sistema de tradução do Godot (CSV/PO) desde o começo?
- Integração contínua (rodar GUT no GitHub Actions) — quando o repositório existir.

Relacionados: [[convencoes-codigo]], [[decisoes]], [[mecanicas]], [[economia]], [[mundo-e-narrativa]]
