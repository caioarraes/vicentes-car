class_name AppQuit
extends RefCounted
## Saída do jogo. CONTORNO de um bug: depois que o Dialogic 2.0-alpha-20 toca uma conversa,
## o Godot 4.7.2 dá crash (segfault) na desmontagem final do programa. Reproduzido sem nenhum
## código nosso (só Dialogic.start + quit). Enquanto não houver correção, quem usou o Dialogic
## encerra o próprio processo direto — nada se perde: os saves já foram gravados no disco.
## Remover quando o Dialogic/Godot corrigir (testar: tocar uma conversa e fechar; exit code 0?).

## Ligado pela feature dialogue quando uma conversa começa.
static var hard_exit_needed: bool = false


static func quit(tree: SceneTree) -> void:
	if hard_exit_needed:
		OS.kill(OS.get_process_id())
	else:
		tree.quit()
