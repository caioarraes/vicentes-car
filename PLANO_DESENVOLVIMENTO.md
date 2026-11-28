# Plano de Desenvolvimento — *Vicente's Car* ("O Carro do Vicente")

> Jogo 2D em pixel art, visão top-down, para PC (Steam / itch.io).
> Simulação de vida de um taxista / motorista de aplicativo, com gestão de tempo, dinheiro e atributos.
> Inspiração de gênero: jogos de gestão de vida como *Punch Club* (rotina diária, atributos que sobem e caem, decisões com custo).

---

## 1. Visão do jogo

**Ideia central:** o jogador começa com pouco dinheiro e um carro velho (ou alugado) e precisa equilibrar
**trabalho, saúde, dinheiro e vida pessoal** para crescer — trocar de carro, conquistar clientes fixos,
virar dono de frota, etc.

**Pilares de design:**
1. **Rotina com escolhas difíceis** — cada hora conta: dirigir mais, dormir, comer, consertar o carro?
2. **Atributos que decaem** — fome, energia, humor, condição do carro, reputação.
3. **Corridas simuladas com diálogos** — cada corrida é uma decisão (vale a pena ir buscar?) e um
   encontro com um passageiro que conta parte da história. Dirigir no mapa é um minigame à parte.
4. **Progressão clara** — dinheiro → carro mais econômico (gasolina, álcool, elétrico) → frota → novos bairros/eventos.

**Loop principal:**
```
Acordar → Gerenciar necessidades (comer, banho, manutenção)
        → Ligar o app → Avaliar a oferta (distância até o passageiro, corrida, lucro)
        → Corrida simulada + diálogo → Ganhar $ e avaliações
        → Gastar (combustível, conta, upgrades) → Dormir → Próximo dia
```
> Decisões detalhadas de mecânica: `memoria/mecanicas.md` (M1–M10).

---

## 2. Escolha da engine

### Requisitos levantados
| Requisito | Detalhe |
|---|---|
| Perfil | Estudante de Ciência da Computação, confortável com qualquer linguagem |
| Plataforma | PC (Steam / itch.io) |
| Gênero | Simulação/gestão + direção top-down em pixel art |
| Prioridade | **Gratuita e leve** |

### Comparativo

| Engine | Custo / licença | Peso | 2D / pixel art | UI para gestão | Linguagem | Observações |
|---|---|---|---|---|---|---|
| **Godot 4** | Grátis, MIT, sem royalties | ~100 MB, abre em segundos | Excelente (2D nativo, pixel-perfect, TileMap) | **Muito forte** (sistema de Control nodes) | GDScript, C# | Comunidade grande, plugin GodotSteam pronto |
| Unity | Grátis até certo faturamento; histórico de mudanças de licença | Pesada (GBs) | Bom, mas 2D é "por cima" do 3D | Boa | C# | Mais vagas de emprego, mas contra a prioridade "leve" |
| GameMaker | Grátis só para uso não comercial; licença paga para vender | Leve | Excelente | Média | GML | Ótimo para 2D, mas licença comercial é paga |
| Defold | Grátis | Muito leve | Bom | Média (GUI mais limitada) | Lua | Comunidade menor |
| LÖVE / MonoGame / Raylib | Grátis, open source | Muito leve | Bom (você faz tudo) | **Fraca** — UI feita na mão | Lua / C# / C | Ótimo para aprender, mas jogo de gestão tem MUITA UI |

### ✅ Decisão: **Godot 4 (GDScript)**

**Por quê:**
- **100% gratuito e open source (MIT)** — sem royalties, sem surpresas de licença ao vender na Steam.
- **Leve** — roda bem em qualquer PC, o editor abre rápido.
- **2D de primeira classe** — câmera pixel-perfect, TileMapLayer para a cidade, animação de sprites fácil.
- **Sistema de UI forte** — jogos estilo *Punch Club* são 50% interface (barras de status, menus, relógio,
  calendário, lojas). O sistema de `Control` nodes, containers e temas do Godot resolve isso muito bem.
- **Steam** — integração via [GodotSteam](https://godotsteam.com/) (conquistas, cloud save).
- **Para estudante de CC** — arquitetura de nós/cenas e sinais (padrão observer) é limpa e ensina bons
  padrões; o código-fonte da engine é aberto para estudar.

**Linguagem:** começar com **GDScript** (integração mais fluida com o editor, iteração rápida).
C# fica como opção se o projeto exigir performance ou se você preferir tipagem forte
(GDScript também aceita type hints — use sempre).

**Riscos e mitigação:**
- Exportar para consoles no Godot exige terceiros → irrelevante agora (foco em PC).
- Menos assets prontos que Unity → pixel art será feita sob medida de qualquer jeito.

---

## 3. Stack de ferramentas

| Área | Ferramenta | Custo |
|---|---|---|
| Engine | Godot 4.x (versão estável mais recente) | Grátis |
| Pixel art | Aseprite (pago, barato) ou **LibreSprite / Pixelorama** (grátis) | Grátis/baixo |
| Tilemaps | TileMapLayer nativo do Godot (opcional: LDtk / Tiled) | Grátis |
| Áudio / SFX | Audacity, sfxr/jsfxr, Bfxr | Grátis |
| Música | LMMS, BeepBox | Grátis |
| Versionamento | Git + GitHub (com Git LFS para assets grandes) | Grátis |
| Tarefas | GitHub Projects / Trello | Grátis |

**Padrões visuais sugeridos (decidir no protótipo):**
- Resolução base: **320×180** ou **480×270** (escala inteira para 1080p: 6× ou 4×).
- Tiles de **16×16 px**.
- Paleta limitada (ex.: 32 cores — ver Lospec.com).

---

## 4. Sistemas do jogo (escopo)

### 4.1 Núcleo (obrigatório para o MVP)
- **Tempo:** relógio do jogo (dia/hora), ações consomem tempo.
- **Atributos do personagem:** energia, fome, humor, saúde.
- **Carro:** combustível (gasolina / álcool / elétrico), condição/desgaste, limpeza.
- **Economia:** dinheiro, despesas fixas (aluguel, aluguel do carro, internet), ganhos por corrida,
  custo de ida até o passageiro, dívida com prazo.
- **Corridas simuladas:** oferta no app → aceitar/recusar → viagem acelerada no mapa → diálogo → $ + avaliação.
- **Diálogos** com passageiros (história principal + passageiros recorrentes).
- **Cidade em grade de ruas retas** (mapa visto durante a corrida simulada).
- **Locais:** casa, posto de combustível, oficina, restaurante/lanchonete.
- **Save/Load** (JSON em `user://`).

### 4.2 Expansão (pós-MVP)
- **Minigame de direção top-down** (à parte das corridas; quando aparece ainda está em aberto).
- **Frota:** carros próprios e motoristas contratados.
- **Reputação / avaliação** (nota média que libera corridas melhores).
- **Tipos de passageiro** com diálogos e eventos (apressado, bêbado, turista, celebridade).
- **Habilidades** que sobem com uso (direção, navegação, carisma, mecânica).
- **Upgrades e troca de carro.**
- **Eventos aleatórios:** chuva, trânsito, blitz, pneu furado, horário de pico.
- **Bairros desbloqueáveis.**
- **História / objetivos** (pagar uma dívida, montar frota, etc.).
- **Clientes fixos** e relacionamentos.

### 4.3 Fora de escopo (por enquanto)
- Multiplayer, mundo aberto gigante, física realista de carro, dublagem.

---

## 5. Arquitetura técnica (Godot)

> Decidida em 2026-11-27. Detalhes, fluxo e o porquê de cada escolha: `memoria/arquitetura.md` (AR1–AR8).

```
res://
├── core/        # autoloads: GameState, EventBus, Clock, SaveManager
├── features/    # rides, dialogue, economy, player, car, phone, story, city, driving
│                # cada uma com lógica pura + cenas de view + data/ (.tres)
├── ui/          # Theme global, componentes comuns
├── assets/      # arte, áudio, fontes
└── tests/       # GUT
```

**Princípios:**
- **Pastas por feature** (AR1) e **lógica pura separada das cenas** (AR2), para que as regras sejam testáveis.
- **Diálogos com Dialogic 2** (AR3); flags da história ficam no `GameState`.
- **Dados em Resources `.tres`** (AR4) → balancear sem mexer em código.
- **Um `GameState`** guarda tudo que vai no save (AR5); **save em JSON versionado** (AR6).
- **Tempo avança por ações** (AR7) e respeita a agenda das corridas privadas.
- **Testes com GUT** (AR8) · type hints em todo GDScript · sinais pelo `EventBus`.
- **Máxima modularidade** (AR9): features isoladas, que só conversam por sinais; erro fica contido no módulo.

---

## 6. Roadmap

### Fase 0 — Preparação (1 semana)
- [x] Instalar Godot 4 (4.7.2), criar repositório Git (`.gitignore` do Godot) — 2026-11-27.
- [x] Decidir a arquitetura → `memoria/arquitetura.md` (2026-11-27).
- [x] Criar o esqueleto de pastas + autoloads do core (funcionais, não vazios) + tela de debug — 2026-11-27.
- [x] Instalar GUT 9.7.1 e rodar os testes de `tests/core/` (20/20 passando) — 2026-11-27. Dialogic 2 fica para a Fase 2.
- [ ] Fazer 1–2 tutoriais 2D oficiais do Godot ("Your first 2D game").
- [ ] ~~Definir resolução base, tamanho de tile e paleta~~ → adiado: protótipo sem arte (A3); 480×270 provisório.
- [x] Criar o documento de design (GDD) curto — 1 página → `referencias/GDD-v1.0.md` (aprovado 2026-11-27).

### Fase 1 — Protótipo da corrida simulada (2 semanas)
- [x] Mapa de teste em grade de ruas retas, com placeholders (desenhado em código, sem TileMap — A3).
- [x] Ofertas de corrida no app: distância até o passageiro, distância da corrida, valor, lucro.
- [x] Máquina de estados da corrida + cálculo de lucro (combustível da ida + da corrida).
- [x] Viagem acelerada: ícone do carro andando pelo mapa, relógio avançando.
- [x] Combustível que acaba; 2 tipos de carro para comparar custo; posto.
- [ ] **Jogar e responder a meta** (só o usuário pode): decidir quais corridas aceitar já é interessante?
- **Meta:** decidir quais corridas aceitar já é interessante?
> Construído em 2026-11-27 (`game/prototype/phase1_main.tscn`, 42 testes). Detalhes: `memoria/arquitetura.md`.

### Fase 2 — Protótipo de diálogo (2 semanas)
- [x] Sistema de diálogo com Dialogic 2 (2.0-alpha-20) + ponte de flags com o `GameState`.
- [x] 3 passageiros com conversas curtas durante a corrida (Dona Célia, Diego, Valentina).
- [x] Respostas afetando gorjeta / humor (e afinidade / pista da história na Célia).
- [ ] **Jogar e responder a meta** (só o usuário pode).
> Construído em 2026-11-27 (52 testes). Detalhes: `memoria/arquitetura.md` e `memoria/mecanicas.md`.
- **Meta:** o jogador quer saber quem será o próximo passageiro?

### Fase 3 — Camada de simulação / gestão (3 semanas)
- [x] GameClock (dia/hora) e HUD.
- [x] Atributos (energia, fome, humor, saúde) com decaimento.
- [x] Casa (dormir), lanchonete (comer), posto (com guincho), oficina (desgaste).
- [x] Despesas diárias / semanais e condição de derrota (dívida: parcela, multa, 2 avisos).
- [x] Agenda no celular + corridas privadas marcadas com dias de antecedência (Vargas e Célia).
- [x] Save/Load + autosave a cada meia-noite; derrota volta ao autosave.
- [ ] **Balancear** (o bot mostrou que está fácil demais e que o humor não importa) — decisão do usuário.
- [ ] **Jogar uma semana e responder a meta** (só o usuário pode).
- **Meta:** jogar uma "semana" completa com decisões de verdade.
> Construído em 2026-11-28 (80 testes; bot jogou 8 dias sem erros). Detalhes: `memoria/mecanicas.md` e `memoria/economia.md`.

### Fase 4 — MVP / Vertical slice (3–4 semanas)
- [~] Pixel art de 1 bairro e carro — **1ª versão gerada por código** (A4); falta personagem e retratos; arte definitiva = artista.
- [x] 3–5 tipos de passageiro com diálogos curtos (3 do app + 2 corridas privadas).
- [x] Sistema de avaliação (M13).
- [x] Menus (principal, pausa, opções), áudio básico (sintetizado).
- [x] Balanceamento inicial da economia (`docs/balanceamento.xlsx`, gerada dos `.tres`).
- [x] Finais curtos (bom / agridoce / frio) — adiantado da Fase 5 a pedido do usuário.
- [x] Build Windows → `build/VicentesCar-windows-demo.zip` (39,7 MB) + texto da página em `docs/itch_page.md`.
- [ ] **Publicar no itch.io** (com a conta do usuário) e coletar feedback.
- **Meta:** 30–60 min de gameplay polido → publicar no **itch.io** para feedback.
> Construído em 2026-11-28 (91 testes). Atenção: numa demo de 30–60 min o jogador **não chega aos finais**
> (a dívida leva ~7 semanas no jogo). **Decidido (2026-11-28, usuário): deixar como está** — a demo não tem
> fim próprio; o jogador joga o quanto quiser.

### Fase 5 — Conteúdo e expansão (2–4 meses)
- [ ] Minigame de direção top-down (carro controlável, colisões, câmera pixel-perfect).
- [ ] Frota.
- [ ] Habilidades, upgrades, novos carros (álcool, flex, elétrico).
- [ ] Eventos aleatórios, clima, trânsito NPC.
- [ ] Novos bairros e objetivos de história.
- [ ] Playtests regulares e iteração.

### Fase 6 — Lançamento na Steam
- [ ] Criar página na Steam (taxa do Steam Direct ~US$100, recuperável).
- [ ] Integrar GodotSteam (conquistas, cloud save).
- [ ] Trailer, capturas, demo (participar de um Steam Next Fest).
- [ ] Localização (PT-BR + EN no mínimo).
- [ ] Lançamento + patches.

> As durações supõem dedicação de meio período, conciliando com a faculdade. Ajuste conforme o ritmo real.

---

## 7. Riscos

| Risco | Mitigação |
|---|---|
| Concorrente com premissa parecida (*The Meter is Running*, 2026: táxi + dívida herdada) | Estudar o jogo; reforçar o diferencial (história do Lucas/Vicente, diálogos, 3 finais) no GDD e na página da Steam |
| Escopo crescer demais | Seguir o MVP; ideias novas vão para uma lista "depois" |
| Economia desbalanceada (fácil/difícil demais) | Planilha de balanceamento + dados em Resources + playtests |
| Corridas simuladas repetitivas | Validar na Fase 1–2; variar passageiros, diálogos e eventos |
| Escrever muitos diálogos (solo) | Poucos passageiros com arcos fortes > muitos genéricos; diálogos em arquivos de dados |
| Arte consumir tempo demais | Placeholders até a Fase 4; paleta e tile pequenos |
| Perder motivação | Marcos curtos, publicar builds no itch.io, devlog |

---

## 8. Próximos passos imediatos
1. Instalar o Godot 4 e criar o repositório.
2. ~~Escrever o GDD de 1 página~~ ✅ feito.
3. Começar a Fase 1: protótipo da corrida simulada num mapa em grade.

---

## 9. Decisões
Decisões tomadas e em aberto ficam em `memoria/` (índice em `MEMORY.md`), separadas por área.
