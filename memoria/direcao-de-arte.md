# Direção de arte

**Tipo de memória:** semântica (o que vale) + procedural (como produzir arte).
**Status geral:** nada decidido ainda; tudo abaixo é recomendação até virar `A#` em "Decidido".

---

## Decidido
- A1 — Estilo **pixel art**, câmera **top-down**. (2026-11-27 · usuário · é a ideia original do jogo)
- A2 — **Ruas retas, em grade** (quarteirões ortogonais, sem curvas orgânicas).
  (2026-11-27 · usuário · combina com o 2D, simplifica tiles e o minigame de direção ([[mecanicas]] M9);
  facilita calcular distâncias das corridas simuladas)
- A3 — **Protótipo sem investimento em arte.** Até o vertical slice (Fase 4) só placeholders:
  retângulos, cores sólidas, fonte padrão, telas de debug.
  (2026-11-27 · usuário · "é apenas um protótipo"; valida a diversão antes de gastar tempo com arte)
  - O projeto já está em 480×270 com escala inteira, mas isso é **provisório**: a resolução final continua em aberto.
- A4 — **Fase 4: 1ª versão da pixel art gerada por código** (`tools/gen_art.py`), para ser trocada depois.
  (2026-11-28 · usuário escolheu "eu gero uma 1ª versão" · Claude não desenha no nível de um artista)
  - Paleta de 16 cores definida no script (dia colorido e leve). Quarteirões 14×14 (6 variações + praça),
    ruas de 6 px com faixa tracejada, carro 8×8 em 4 direções, ícones 10×10 dos lugares, marcadores 7×9.
  - Para trocar: desenhar PNGs com os mesmos nomes e tamanhos em `game/assets/sprites/` (prévia em `tools/preview_art.png`).
  - Ainda não tem: retratos dos personagens nos diálogos, personagem do Lucas visível, fonte pixel.

## Recomendações (não confirmadas)
| Item | Recomendação | Porquê |
|---|---|---|
| Resolução base | 320×180 ou 480×270 | escala inteira para 1080p (6× ou 4×), pixel-perfect |
| Tile | 16×16 px | padrão do gênero, rápido de produzir solo |
| Perspectiva | top-down "3/4" (frente dos prédios visível) | dá leitura de fachada (posto, oficina, casa) sem isometria |
| Paleta | limitada, ~32 cores (ex.: Lospec) | coesão visual e menos decisões por sprite |
| Personagem | ~16×24 px | cabe bem em tiles de 16 |
| Carro | ~16×32 px, 8 direções (ou rotação + 4 sprites) | 8 direções lê melhor em pixel art |
| UI | fonte pixel bitmap, ícones 16×16 | combina com o resto |
| Ferramenta | Pixelorama / LibreSprite (grátis) ou Aseprite | ver [[decisoes]] |

## Regras de produção (procedural)
- Usar **placeholders** até a Fase 4 do roadmap; arte definitiva só no vertical slice.
- Toda arte nova usa a paleta oficial (quando for decidida) — nunca cor solta.
- Sprites exportados sem filtro (Godot: `texture_filter = Nearest`).
- Originais de arte aprovados vão para `referencias/` e não são alterados.

## Em aberto
- **Pedido do usuário (2026-11-28):** estilo de arte parecido com *Punch Club*, mantendo a essência, sem interiores
  por enquanto. Claude escreveu o prompt em `docs/prompt-estilo-de-arte.md` (Parte A para implementar, Parte B para
  gerador de imagens/artista). Ainda **não implementado** e ainda não é decisão (vira A5 quando o usuário aprovar).
  - Conflito a resolver: *Punch Club* é visto de lado, mas A1 (câmera de cima) está no GDD aprovado. O prompt mantém
    a câmera de cima e leva só os traços do estilo; mudar a câmera exige nova versão do GDD.
  - Também em aberto: célula de 32 px com câmera que segue o carro **ou** manter 20 px e pôr o detalhe em fachadas,
    retratos e interface.
- Paleta: clima quente (cidade ensolarada) ou frio/noturno (neon, chuva)? O tom é misto ([[mundo-e-narrativa]] N1):
  uma opção é dia colorido e leve, noite mais fria para os momentos de drama.
- Retrato do protagonista e dos passageiros nos diálogos (N3, [[mecanicas]] M10): tamanho e estilo dos retratos.
- Ciclo dia/noite com troca de paleta ou só escurecimento por shader?
- Referências visuais (moodboard) — juntar 5–10 imagens em `referencias/`.

Relacionados: [[mundo-e-narrativa]], [[ui-e-hud]], [[decisoes]]
