# UI e HUD

**Tipo de memória:** semântica + procedural.
**Por que importa:** em jogo de gestão de vida, a interface é metade do jogo — foi um dos motivos da escolha do Godot ([[decisoes]] D1).

---

## Decidido
- (nada ainda)

## Telas exigidas pelas mecânicas decididas
- **Oferta de corrida no app** ([[mecanicas]] M8): valor, km até o passageiro, km da corrida,
  custo estimado de combustível, lucro estimado → aceitar / recusar.
- **Corrida simulada + caixa de diálogo** ([[mecanicas]] M9, M10): o carro andando no mapa acelerado
  e o diálogo com o passageiro por cima.
- **Agenda / calendário no celular** ([[mecanicas]] M11): corridas privadas marcadas (dia, hora, local,
  passageiro), avisos na véspera e uma hora antes; visível também na tela de gestão do dia.
- **Mensagem/ligação de agendamento** ([[mecanicas]] M11): como a corrida privada chega ao jogador.
- **Posto / recarga** ([[mecanicas]] M7): escolher combustível (flex) ou tempo de recarga (elétrico).

## Recomendações (não confirmadas)
- **HUD do minigame de direção:** relógio/dia, dinheiro, combustível, seta/minimapa de GPS, status da corrida.
- **Tela de gestão (fora do carro):** barras de atributos, calendário/contas a pagar, ações disponíveis com custo em horas.
- **"Celular" in-game** como menu central: app de corridas, banco, mapa, mensagens. Dá identidade e
  justifica a UI dentro do mundo.
- Feedback numérico flutuante (+R$ 23, −10 energia) para o jogador sentir cada escolha.
- Teclado + mouse e suporte a controle (Steam Deck).

## Regras de implementação (procedural)
- Usar `Control` nodes + containers; nada posicionado em pixel fixo.
- Um `Theme` global do Godot para fontes, cores e estilos (cores da paleta de [[direcao-de-arte]]).
- UI só **lê** estado e emite sinais; lógica fica nos sistemas — ver [[convencoes-codigo]].

## Em aberto
- O celular é o menu principal ou só um atalho?
- Nível de informação: mostrar números exatos (gestão hardcore) ou só barras (mais casual)?

Relacionados: [[mecanicas]], [[economia]], [[direcao-de-arte]]
