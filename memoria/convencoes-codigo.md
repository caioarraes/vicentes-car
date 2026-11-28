# Convenções de código (Godot)

**Tipo de memória:** procedural (como agir). Abrir só quando a tarefa envolver código.
**Arquitetura (pastas, camadas, autoloads, save):** ver [[arquitetura]], que é onde as decisões ficam.
**Status:** o projeto Godot ainda não existe. Confirmar estas regras quando ele for criado.

- Type hints em todo GDScript.
- Nomes: arquivos e pastas em `snake_case`; `class_name` em `PascalCase`; sinais no passado (`ride_finished`).
- Lógica de regra em classes sem Node (`RefCounted`) dentro da feature; cenas só mostram e repassam input ([[arquitetura]] AR2).
- Nenhum número de balanceamento no código: ficam em Resources `.tres` ([[arquitetura]] AR4, [[economia]]).
- **Modularidade ([[arquitetura]] AR9):** features nunca se chamam diretamente — só sinais do `EventBus`
  ou leitura do `GameState`; `core/` nunca importa nada de `features/`; plugins externos só dentro
  do adaptador da própria feature; scripts pequenos, de uma responsabilidade.
- Antes de criar código que cruza duas features, pare e defina o sinal no `EventBus`.
- Só o `GameState` guarda o que vai no save; flags da história ficam nele, não só no Dialogic ([[arquitetura]] AR3, AR5).
- Tempo só anda via `Clock.advance(minutos)` ([[arquitetura]] AR7).
- Fluxo da corrida: máquina de estados `OFERTA → INDO_BUSCAR → COM_PASSAGEIRO → ENTREGUE` ([[mecanicas]] M8–M11).
- Diálogos em timelines do Dialogic, não no código.
- Toda regra nova em lógica pura ganha teste GUT em `tests/` ([[arquitetura]] AR8).

Relacionados: [[arquitetura]], [[decisoes]], [[visao-do-jogo]]
