"""Gera os sons do protótipo (WAV 22 kHz mono 16-bit) em game/assets/audio/.

Tudo sintetizado aqui: sem arquivos de terceiros, sem licença a respeitar.
Rodar de novo sobrescreve os arquivos.  Uso:  python tools/gen_audio.py
"""
import os
import wave

import numpy as np

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "audio")


def note(name: str) -> float:
    """'A4' → 440 Hz."""
    names = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}
    semis = names[name[0]] + (1 if "#" in name else 0)
    octave = int(name[-1])
    return 440.0 * 2 ** ((semis + 12 * (octave - 4)) / 12)


def t(seconds: float) -> np.ndarray:
    return np.arange(int(SR * seconds)) / SR


def square(freq: float, dur: float, duty: float = 0.5) -> np.ndarray:
    return np.where((t(dur) * freq) % 1.0 < duty, 1.0, -1.0)


def triangle(freq: float, dur: float) -> np.ndarray:
    return 2.0 * np.abs(2.0 * ((t(dur) * freq) % 1.0) - 1.0) - 1.0


def env(x: np.ndarray, attack: float = 0.005, release: float = 0.08) -> np.ndarray:
    n = len(x)
    e = np.ones(n)
    a = max(1, int(SR * attack))
    r = max(1, min(n, int(SR * release)))
    e[:a] = np.linspace(0, 1, a)
    e[n - r:] *= np.linspace(1, 0, r)
    return x * e


def save(name: str, x: np.ndarray, volume: float = 0.5) -> None:
    x = np.clip(x * volume, -1, 1)
    os.makedirs(OUT, exist_ok=True)
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    print("ok", name, f"{len(x) / SR:.2f}s")


def sfx() -> None:
    save("coin.wav", np.concatenate([env(square(note("B5"), 0.06, 0.25)), env(square(note("E6"), 0.16, 0.25), release=0.12)]), 0.3)
    ring = np.concatenate([env(square(note("A5"), 0.09) * 0.6 + square(note("C#6"), 0.09) * 0.4)] * 2 + [np.zeros(int(SR * 0.1))])
    save("phone.wav", np.concatenate([ring, ring]), 0.25)
    ding = triangle(note("E6"), 0.5) * np.exp(-t(0.5) * 7)
    save("ride_done.wav", env(ding, release=0.05), 0.5)
    lose = np.concatenate([env(square(note(n), 0.28, 0.5), release=0.1) for n in ["E4", "D#4", "D4", "C#4"]])
    save("game_over.wav", lose, 0.25)
    chord = sum(triangle(note(n), 1.6) for n in ["C5", "E5", "G5", "C6"]) / 4
    save("ending.wav", env(chord * np.exp(-t(1.6) * 1.5), attack=0.05, release=0.4), 0.6)


def music() -> None:
    """Loop leve de 8 compassos (C – Am – F – G), 96 bpm."""
    bpm = 96
    beat = 60 / bpm
    eighth = beat / 2
    chords = [["C4", "E4", "G4"], ["A3", "C4", "E4"], ["F3", "A3", "C4"], ["G3", "B3", "D4"]] * 2
    bass = ["C3", "A2", "F2", "G2"] * 2
    melody = ["E5", "G5", "C6", "G5", "E5", "D5", "C5", "D5",
              "E5", "C5", "A4", "C5", "E5", "D5", "C5", "A4",
              "F5", "A5", "C6", "A5", "F5", "E5", "D5", "C5",
              "D5", "G5", "B5", "G5", "D5", "C5", "B4", "D5"] * 2
    bars = []
    for i, (ch, b) in enumerate(zip(chords, bass)):
        bar = np.zeros(int(SR * beat * 4))
        # baixo: semínimas
        for k in range(4):
            s = env(square(note(b), beat * 0.9, 0.5), release=0.05) * 0.35
            start = int(SR * beat * k)
            bar[start:start + len(s)] += s
        # arpejo em colcheias
        for k in range(8):
            f = note(ch[k % 3])
            s = env(triangle(f * 2, eighth * 0.9), release=0.04) * 0.25
            start = int(SR * eighth * k)
            bar[start:start + len(s)] += s
        # melodia (pulso 25%), suave
        for k in range(8):
            n = melody[(i * 8 + k) % len(melody)]
            s = env(square(note(n), eighth * 0.8, 0.25), release=0.05) * 0.18
            start = int(SR * eighth * k)
            bar[start:start + len(s)] += s
        # chimbal: ruído curto nos contratempos
        rng = np.random.default_rng(i)
        for k in range(1, 8, 2):
            s = env(rng.uniform(-1, 1, int(SR * 0.03)), release=0.02) * 0.06
            start = int(SR * eighth * k)
            bar[start:start + len(s)] += s
        bars.append(bar)
    save("music_city.wav", np.concatenate(bars), 0.45)


if __name__ == "__main__":
    sfx()
    music()
