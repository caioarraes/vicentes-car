# CLAUDE.md — Regras fixas do projeto

Jogo 2D pixel art top-down (simulação de vida de motorista), em Godot 4 + GDScript, para PC.

## Memória
1. Leia `MEMORY.md` no início de cada sessão. Abra só os tópicos de `memoria/` que a tarefa pedir.
2. Trate `memoria/` como **pista, não verdade**: em conflito ou dúvida, confira no projeto real
   (código, cenas, `PLANO_DESENVOLVIMENTO.md`, `referencias/GDD-v1.0.md`) e corrija a anotação.
   Se uma decisão nova contradiz o GDD aprovado, avise o usuário: o GDD só muda com uma nova versão.
3. Ao criar ou atualizar um tópico, escreva **primeiro** o arquivo em `memoria/` e **só depois** o índice `MEMORY.md`.
4. `MEMORY.md` é só índice: uma linha por tópico. Nunca coloque fatos nele.
5. Toda decisão leva data, quem decidiu, o porquê e as alternativas descartadas.
   Técnicas/globais vão em `memoria/decisoes.md`; de área (arte, mecânicas, economia, UI, mundo, áudio)
   vão no tópico da área. Em cada tópico, separe **Decidido**, **Recomendações** e **Em aberto**.
   Só mova algo para "Decidido" quando o usuário confirmar.
6. Ao fim de cada sessão, adicione uma entrada em `memoria/passagem-de-turno.md`.
7. Não anote "regras" por falhas passageiras (internet fora, comando que falhou uma vez).
8. Ligue tópicos relacionados com `[[nome-do-arquivo]]`.

## Projeto Godot
- O jogo fica em `game/` (abrir essa pasta no Godot). Arquitetura e estado real: `memoria/arquitetura.md`.
- Godot 4.7.2: `Godot_v4.7.2-stable_win64_console.exe` em
  `%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\`.
- Checar scripts: `--headless --import` dentro de `game/`. Protótipo: sem arte (placeholders).
- Rodar testes (dentro de `game/`): `--headless -s addons/gut/gut_cmdln.gd -gexit`. Rode depois de mudar lógica.
- Exportar Windows (dentro de `game/`): `--headless --export-release "Windows Desktop" ../build/windows/VicentesCar.exe`
  (templates 4.7.2 x86_64 instalados em `%APPDATA%\Godot\export_templates\4.7.2.stable`).
- Arte, sons e planilha são gerados por scripts em `tools/` — mude o script e rode de novo, não edite o resultado à mão.

## Fontes da verdade
- Nunca altere arquivos em `referencias/` (originais: GDD aprovado, guias, arte de referência).
