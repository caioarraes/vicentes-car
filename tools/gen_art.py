"""Gera a 1ª versão da pixel art (A1/A2) em game/assets/sprites/.

Arte simples e coerente, feita por código com UMA paleta (abaixo), para ser trocada
depois por arte desenhada. Rodar de novo sobrescreve.  Uso:  python tools/gen_art.py
Também salva uma prévia ampliada em tools/preview_art.png.
"""
import os
import random

from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "sprites")

# Paleta do protótipo (16 cores). Dia colorido e leve (N1, A1).
P = {
    "night": (27, 29, 43), "asphalt": (58, 61, 79), "sidewalk": (107, 111, 128), "line": (232, 227, 200),
    "shadow": (42, 44, 58), "white": (242, 240, 230), "window": (159, 211, 232), "lit": (245, 215, 110),
    "red": (192, 80, 77), "orange": (217, 136, 74), "yellow": (224, 192, 104), "teal": (95, 143, 106),
    "blue": (90, 123, 181), "purple": (154, 111, 176), "leaf": (95, 162, 90), "leaf_dark": (47, 107, 58),
}
ROOFS = ["red", "orange", "yellow", "teal", "blue", "purple"]


def shade(c, k):
    return tuple(max(0, min(255, int(v * k))) for v in c)


def img(w, h):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def px(im, x, y, c):
    if 0 <= x < im.width and 0 <= y < im.height:
        im.putpixel((x, y), c + (255,) if len(c) == 3 else c)


def rect(im, x0, y0, x1, y1, c):
    for x in range(x0, x1 + 1):
        for y in range(y0, y1 + 1):
            px(im, x, y, c)


def building(seed: int) -> Image.Image:
    """Quarteirão 14×14 visto de cima: calçada + telhado com detalhes."""
    r = random.Random(seed)
    im = img(14, 14)
    rect(im, 0, 0, 13, 13, P["sidewalk"])
    roof = P[ROOFS[seed % len(ROOFS)]]
    rect(im, 1, 1, 12, 12, shade(roof, 0.65))       # contorno/sombra
    rect(im, 1, 1, 11, 11, roof)
    rect(im, 1, 1, 11, 1, shade(roof, 1.25))         # luz de cima
    rect(im, 1, 1, 1, 11, shade(roof, 1.15))
    kind = r.randint(0, 2)
    if kind == 0:  # ar-condicionado
        rect(im, 3, 3, 5, 4, P["sidewalk"]); px(im, 4, 3, P["white"])
        rect(im, 8, 7, 9, 8, P["sidewalk"])
    elif kind == 1:  # caixa d'água
        rect(im, 7, 3, 9, 5, P["white"]); px(im, 8, 4, P["window"])
    else:  # claraboias
        for x in (3, 6, 9):
            rect(im, x, 8, x + 1, 9, P["window"])
    if r.random() < 0.5:  # uma janela acesa no telhado
        px(im, r.randint(3, 9), r.randint(3, 9), P["lit"])
    return im


def park_block() -> Image.Image:
    im = img(14, 14)
    rect(im, 0, 0, 13, 13, P["sidewalk"])
    rect(im, 1, 1, 12, 12, P["leaf"])
    for (cx, cy) in [(4, 4), (9, 5), (5, 9)]:
        rect(im, cx - 1, cy - 1, cx + 1, cy + 1, P["leaf_dark"])
        px(im, cx - 1, cy - 1, P["leaf"])
    rect(im, 8, 9, 10, 9, P["yellow"])  # banco
    return im


def car(direction: str) -> Image.Image:
    """Carro alugado 8×8, frente para [direction] (right/left/down/up)."""
    body, dark = P["window"], P["blue"]
    im = img(8, 8)
    # desenhado para a direita, depois gira
    rect(im, 0, 2, 7, 5, body)
    rect(im, 0, 5, 7, 5, dark)                       # sombra lateral
    rect(im, 5, 2, 6, 5, P["shadow"])                # para-brisa
    rect(im, 1, 2, 1, 5, shade(dark, 0.9))           # vidro traseiro
    for (x, y) in [(1, 1), (5, 1), (1, 6), (5, 6)]:  # rodas
        rect(im, x, y, x + 1, y, P["night"])
    px(im, 7, 2, P["lit"]); px(im, 7, 5, P["lit"])   # faróis
    rot = {"right": 0, "up": 90, "left": 180, "down": 270}[direction]
    return im.rotate(rot)


def icon(kind: str) -> Image.Image:
    """Ícone 10×10 dos lugares, sobre um fundo escuro arredondado."""
    im = img(10, 10)
    rect(im, 1, 0, 8, 9, P["night"]); rect(im, 0, 1, 9, 8, P["night"])
    if kind == "home":
        for i in range(4):
            rect(im, 4 - i, 1 + i, 5 + i, 1 + i, P["red"])
        rect(im, 2, 5, 7, 8, P["white"]); rect(im, 4, 6, 5, 8, P["orange"])
    elif kind == "gas":
        rect(im, 2, 2, 5, 8, P["red"]); rect(im, 3, 3, 4, 4, P["white"])
        rect(im, 6, 3, 6, 6, P["sidewalk"]); px(im, 7, 3, P["sidewalk"]); px(im, 7, 7, P["sidewalk"])
    elif kind == "diner":
        rect(im, 2, 3, 7, 4, P["orange"]); rect(im, 2, 5, 7, 5, P["leaf"])
        rect(im, 2, 6, 7, 7, P["orange"]); px(im, 3, 3, P["yellow"]); px(im, 6, 3, P["yellow"])
    elif kind == "workshop":
        rect(im, 2, 6, 3, 7, P["sidewalk"]); px(im, 4, 5, P["sidewalk"]); px(im, 5, 4, P["sidewalk"])
        rect(im, 5, 2, 7, 3, P["sidewalk"]); px(im, 6, 2, P["night"])
    elif kind == "park":
        rect(im, 3, 1, 6, 5, P["leaf"]); rect(im, 2, 2, 7, 4, P["leaf"]); px(im, 3, 2, P["leaf_dark"])
        rect(im, 4, 6, 5, 8, P["orange"])
    return im


def pin(color: str) -> Image.Image:
    """Marcador 7×9: embarque (verde) e destino (vermelho)."""
    im = img(7, 9)
    c = P[color]
    rect(im, 1, 0, 5, 4, c); rect(im, 0, 1, 6, 3, c)
    rect(im, 2, 5, 4, 5, c); px(im, 3, 6, c); px(im, 3, 7, c)
    rect(im, 2, 1, 4, 3, P["white"])
    return im


def main():
    os.makedirs(OUT, exist_ok=True)
    sprites = {}
    for i in range(6):
        sprites[f"building_{i}"] = building(i * 7 + 3)
    sprites["park_block"] = park_block()
    for d in ["right", "left", "up", "down"]:
        sprites[f"car_{d}"] = car(d)
    for k in ["home", "gas", "diner", "workshop", "park"]:
        sprites[f"icon_{k}"] = icon(k)
    sprites["pin_pickup"] = pin("leaf")
    sprites["pin_dropoff"] = pin("red")
    for name, im in sprites.items():
        im.save(os.path.join(OUT, name + ".png"))
    # prévia ampliada 6× para conferir
    scale, pad = 6, 2
    w = sum(im.width + pad for im in sprites.values())
    h = max(im.height for im in sprites.values())
    sheet = Image.new("RGBA", (w, h), P["night"] + (255,))
    x = 0
    for im in sprites.values():
        sheet.paste(im, (x, 0), im)
        x += im.width + pad
    sheet.resize((w * scale, h * scale), Image.NEAREST).save(os.path.join(os.path.dirname(__file__), "preview_art.png"))
    print("ok:", ", ".join(sprites))


if __name__ == "__main__":
    main()
