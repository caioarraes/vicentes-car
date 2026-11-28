# Áudio

**Tipo de memória:** semântica + procedural.
**Status:** nada decidido; baixa prioridade até a Fase 4 (vertical slice).

---

## Decidido
- (nada ainda)

## Recomendações (não confirmadas)
- **Rádio do carro** como sistema de música (trocar estação) — combina com o tema e dá variedade.
- SFX essenciais: motor (variando com velocidade), buzina, porta, cobrança/moeda, notificação do app, chuva.
- Ferramentas grátis: sfxr/jsfxr/Bfxr (SFX), BeepBox / LMMS (música), Audacity (edição).

## Regras (procedural)
- Buses separados no Godot: `Music`, `SFX`, `UI` — com volume nas opções.
- Som de terceiros só com licença compatível com venda (CC0 / CC-BY com crédito); anotar a fonte.

## Fase 4 (2026-11-28) — áudio básico feito
- Sons **sintetizados por código** (`tools/gen_audio.py`): moeda, celular, ding de embarque, derrota, final,
  e um loop de música leve (C–Am–F–G, 96 bpm, 20 s). Sem arquivos de terceiros → sem licença.
- Barramentos Master / Music / SFX (`game/default_bus_layout.tres`), com volume nas Opções.
- Feature `audio` toca tudo por sinais do EventBus.

## Em aberto
- Música chiptune ou lo-fi? O tom é misto ([[mundo-e-narrativa]] N1): faixas leves no dia a dia e
  temas mais emotivos nos momentos da história.
- Compor sozinho ou usar trilhas licenciadas?

Relacionados: [[mundo-e-narrativa]], [[direcao-de-arte]]
