# Decisões

**Tipo de memória:** semântica. Anote o **porquê**, não só o quê.
Formato: ID, data, quem, decisão, motivo, alternativas descartadas, o que substitui.

---

## Decididas

### D1 — Engine: Godot 4
- Data: 2026-11-27 · Quem: usuário (com recomendação do Claude)
- Decisão: usar Godot 4.x (estável mais recente).
- Porquê: prioridade do usuário é **gratuita e leve**; licença MIT sem royalties; 2D nativo
  pixel-perfect; sistema de UI forte (jogo de gestão é ~50% interface); GodotSteam para Steam.
- Alternativas descartadas:

  | Engine | Motivo |
  |---|---|
  | Unity | pesada; histórico de mudanças de licença |
  | GameMaker | licença comercial paga |
  | Defold | GUI limitada, comunidade menor |
  | LÖVE / MonoGame / Raylib | toda a UI teria que ser feita na mão |

### D2 — Linguagem: GDScript (com type hints)
- Data: 2026-11-27 · Quem: Claude recomendou, usuário aceitou junto com D1
- Porquê: integração mais fluida com o editor, iteração rápida.
- Alternativa mantida como porta aberta: C#, se faltar performance ou o usuário preferir.

### D3 — Plataforma: PC (Steam / itch.io)
- Data: 2026-11-27 · Quem: usuário
- Porquê: escolha direta do usuário. Consoles/mobile fora de escopo.
- Plano: demo no itch.io no MVP, lançamento na Steam depois.

---

## Recomendações técnicas (ainda não confirmadas)
- (Testes: decidido GUT, ver [[arquitetura]] AR8.)
- Ferramentas de arte gratuitas: Pixelorama / LibreSprite (Aseprite se quiser pagar).

---

## Onde ficam as outras decisões
Este arquivo guarda decisões **técnicas e globais** (engine, linguagem, plataforma, ferramentas).
Decisões de cada área ficam no tópico da área, no mesmo formato:
- Arquitetura de código (`AR#`): [[arquitetura]]
- Arte (`A#`): [[direcao-de-arte]]
- Mecânicas (`M#`): [[mecanicas]]
- Economia (`E#`): [[economia]]
- Interface (`U#`): [[ui-e-hud]]
- Mundo, tom e nome (`N#`): [[mundo-e-narrativa]]
- Áudio (`S#`): [[audio]]

Relacionados: [[visao-do-jogo]], [[perfil-do-dev]]
