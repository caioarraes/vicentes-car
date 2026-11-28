class_name UiStyle
extends RefCounted
## Estilos visuais comuns da interface (protótipo). Cores da paleta de tools/gen_art.py.

const BG := Color8(27, 29, 43)        # night
const BORDER := Color8(107, 111, 128) # sidewalk


## Fundo opaco com borda para painéis por cima do mapa (pausa, opções, fim).
static func panel() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = BG
	s.border_color = BORDER
	s.set_border_width_all(1)
	s.set_content_margin_all(8)
	return s


static func apply_panel(node: PanelContainer) -> void:
	node.add_theme_stylebox_override("panel", panel())
