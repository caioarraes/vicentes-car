# Prompt — nova direção de arte de *Vicente's Car* (inspirada no estilo de jogos de gestão de vida em pixel art, como *Punch Club*)

> **Como usar:** cole a **Parte A** numa sessão do Claude Code aberta nesta pasta (ela refaz a arte do jogo).
> A **Parte B** é uma versão curta para gerador de imagens ou para briefing de um artista (concept art).
> Escrito em 2026-11-28. Interiores ficam **fora** desta etapa.

---

## Parte A — prompt para implementar no jogo

Você vai refazer a direção de arte do jogo *Vicente's Car* (pasta `game/`, Godot 4.7.2), trocando a 1ª versão de pixel art gerada por código (decisão A4) por um estilo **inspirado na estética de jogos de gestão de vida em pixel art dos anos 2010 com nostalgia de 80/90 — a referência do usuário é *Punch Club***. Antes de começar, leia `CLAUDE.md`, `MEMORY.md`, `memoria/direcao-de-arte.md`, `memoria/mundo-e-narrativa.md`, `memoria/ui-e-hud.md` e `memoria/arquitetura.md`.

### 1. A essência que NÃO muda
- **Câmera de cima (top-down)** com a grade de ruas retas (decisões **A1** e **A2**, e o GDD aprovado em `referencias/GDD-v1.0.md`). *Punch Club* é visto de lado; aqui aproveitamos o **estilo**, não a câmera. Se você achar que a câmera precisa mudar, **pare e pergunte ao usuário**: isso exige uma nova versão do GDD.
- A cidade é **Nova Aurora**, genérica (sem país definido, N2). Tom **misto**: humor no dia a dia, drama no fundo (N1). O protagonista é o **Lucas**, jovem ranzinza de bom coração (N7). O avô **Vicente**, o agiota **Sr. Vargas**, **Dona Célia**, **Diego**, **Valentina**.
- Todas as mecânicas, números e a arquitetura (AR1–AR9: features isoladas, conversa só pelo EventBus, dados em `.tres`). A arte é só **apresentação**: nenhuma regra de jogo muda.
- A arte continua sendo **gerada por script** em `tools/gen_art.py` (regra do `CLAUDE.md`: mude o script e rode de novo). Quando houver artista, ele substitui os PNGs com os mesmos nomes e tamanhos.
- **Originalidade:** a referência é de *estilo*. Não copie personagens, logotipo, interface, sprites, cenários ou paleta exata de *Punch Club* nem de outro jogo. Tudo deve ser desenho próprio de *Vicente's Car*.

### 2. Características do estilo a alcançar
1. **Pixel art densa e "suja"**: muito detalhe pequeno por tile, sombreado feito à mão com 3–4 tons por material, pouco dithering, contornos escuros seletivos (não em tudo) para separar silhuetas.
2. **Cidade gasta e viva**: asfalto rachado e remendado, bueiros, poças, manchas de óleo, faixas de pedestre apagadas, lixeiras e sacos de lixo, pichações, cartazes rasgados, toldos, aparelhos de ar-condicionado, caixas d'água, escadas de incêndio, fios entre postes, placas de loja.
3. **Paleta nostálgica**: base dessaturada e quente (tijolo, ocre, oliva, cinza-azulado), com **acentos saturados** em letreiros de neon, faixas e luzes. Uma paleta única de **32 cores**, documentada no script.
4. **Dia e noite com cara diferente**: o dia é quente e levemente desbotado; a noite é azul-roxa, com janelas e neon acesos (é quando acontecem as corridas marcadas e o drama). Faça isso com **duas versões da paleta** ou um modulate por hora, decidido junto com o usuário.
5. **Volume e leitura de fachada**: prédios em **top-down 3/4** (vê-se o telhado e um pouco da frente), com altura variada entre quarteirões para quebrar a grade.
6. **Personagens com cara forte nos diálogos**: **retratos grandes** (busto, ~64×64 ou 96×96) com traços exagerados e expressivos. Pelo menos as expressões neutra, irritada e surpresa para o Lucas; uma neutra para cada passageiro com nome e para o Vargas.
7. **Interface "grossa" e retrô**: molduras de painel em pixel com cantos chanfrados, barras de energia/fome/humor/saúde com ícone, números grandes de dinheiro, uma fonte pixel bitmap legível em 480×270 (fonte com licença livre, por exemplo OFL ou CC0, ou desenhada no script; anote a licença).
8. **Celular como objeto**: o app de corridas, a agenda e as mensagens aparecem numa moldura de celular em pixel (aparelho meio velho, tela rachada no canto). Ele combina com o Lucas sem dinheiro.

### 3. Escopo desta etapa
**Fazer:**
- Mapa da cidade: quarteirões (no mínimo 8 variações de prédio + praça), ruas, calçadas, cruzamentos e detalhes de rua espalhados (sem atrapalhar a leitura das rotas).
- **Fachadas dos lugares** no mapa, no lugar dos ícones atuais: casa do Lucas (C), posto (P), lanchonete (L), oficina (O), praça (F). Cada uma tem que ser reconhecível sem a letra.
- O carro alugado em 4 direções (de preferência 8) e, separado, o **carro do Vicente** (mais velho, com personalidade) para o final bom.
- Marcadores de embarque e destino; um pequeno indicador de passageiro esperando na calçada.
- HUD (barras com ícones, dinheiro, nota ★, relógio/dia), moldura do celular com as ofertas e a agenda, botões de ação, caixa de diálogo do Dialogic com retratos (`.dch`, um personagem por pessoa), menu principal, pausa e opções.
- Retratos: Lucas, Sr. Vargas, Dona Célia, Diego, Valentina e um retrato genérico de passageiro.

**Não fazer agora:** interiores (casa, lanchonete, oficina por dentro), animação de pedestres pela cidade, minigame de direção, música nova.

### 4. Especificações técnicas
- Resolução base continua **480×270** com escala inteira e `texture_filter = Nearest` (provisória; se o estilo pedir outra, proponha ao usuário antes).
- O mapa hoje cabe em 240×160 px (12×8 quarteirões, célula de 20 px). Para ter detalhe, **proponha ao usuário** uma destas opções antes de implementar:
  (a) célula de **32 px** (prédio 24×24 + rua de 8 px), com o mapa maior que o painel e **câmera que segue o carro / arrasta**;
  (b) manter os 20 px e investir o detalhe nas fachadas, nos retratos e na interface.
- Use os **mesmos nomes de arquivo** quando o papel do sprite for o mesmo (`building_N.png`, `car_<dir>.png`, `pin_*.png`). Nomes novos ficam em `game/assets/sprites/` com prefixo claro (`facade_home.png`, `portrait_lucas_neutral.png`, `ui_panel.png`…).
- Mudanças de código ficam **só nas views** (`features/city/city_view.gd`, `features/rides/ride_offers_view.gd`, `features/phone/agenda_view.gd`, `prototype/prototype_main.gd`, `ui/`). O Dialogic é configurado só dentro de `features/dialogue/` (AR9.4).
- Gere uma prévia ampliada (`tools/preview_art.png`) e uma **folha de paleta** (`tools/palette.png`).

### 5. Processo e entrega
1. Primeiro mostre ao usuário **um moodboard em texto** (descrição de 5–8 elementos visuais), a **paleta proposta** (imagem) e **um quarteirão + uma fachada + um retrato** de teste. Espere o ok antes de produzir tudo.
2. Depois produza o resto, rodando `python tools/gen_art.py`.
3. Tire capturas do jogo rodando (dia, noite, uma conversa com retrato, o celular com ofertas) e confira a legibilidade em 480×270: texto, rotas no mapa e marcadores precisam continuar claros.
4. Rode os testes (`--headless -s addons/gut/gut_cmdln.gd -gexit` dentro de `game/`): **todos devem passar**, porque a arte não pode mudar nenhuma regra.
5. Registre em `memoria/direcao-de-arte.md` uma decisão nova (**A5**) com data, quem decidiu, o porquê e o que foi descartado, a paleta e as fontes usadas (com licença). Registre também uma entrada em `memoria/passagem-de-turno.md`.

### 6. Critérios de aceite
- Quem olha a tela entende na hora: onde está o carro, onde está o passageiro, para onde ir, quais são os lugares.
- O clima "cidade gasta, nostálgica, com humor e um pouco de melancolia" aparece no mapa, na interface e nos retratos.
- Nada copiado de outro jogo; paleta e fonte documentadas.
- Testes passando; o jogo exportado (`build/`) abre e mostra a nova arte.

---

## Parte B — versão curta para gerador de imagens / briefing de artista

> Original pixel art for an indie life-sim game about a grumpy young rideshare driver paying off his late grandfather's debt in a fictional city. **Top-down 3/4 view** of a city grid with straight streets. Dense, hand-shaded pixel art (3–4 tones per material, minimal dithering, selective dark outlines). Worn, lived-in urban mood with 80s/90s nostalgia: cracked and patched asphalt, puddles, oil stains, trash bags, graffiti, torn posters, awnings, rooftop AC units and water tanks, fire escapes, power lines, small neon shop signs. Muted warm base palette (brick, ochre, olive, blue-grey) with saturated neon accents; 32-color limited palette. Show: one city block corner by day and the same at night (blue-purple, lit windows and neon), a rundown gas station, a small diner, a mechanic's garage, a tiny park, and a compact rental car seen from above. UI elements: chunky pixel panel frames with chamfered corners, stat bars with icons, a cracked old smartphone frame. Character dialogue portraits (bust, expressive, slightly exaggerated features): a tired grumpy man in his twenties, a stern older loan shark in a worn suit, a kind elderly neighbor woman. **Original designs only — do not reproduce characters, UI or assets from any existing game.** 480×270 base resolution, crisp pixels, no anti-aliasing.

*(Em português, para o artista:)* pixel art original, visão de cima em 3/4, cidade em grade, detalhada e "gasta", nostalgia de 80/90, paleta de 32 cores dessaturada com neon, versão dia e noite, posto, lanchonete, oficina, praça, carro alugado visto de cima, interface com molduras grossas e celular velho, retratos expressivos do Lucas, do Vargas e da Dona Célia. Nada copiado de jogos existentes.
