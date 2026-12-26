"""Gera os sons do jogo por código e trata com FFmpeg. Uso: python tools/make_sounds.py"""
import subprocess, tempfile, wave
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import numpy as np

SR = 44100
OUT = Path(__file__).resolve().parent.parent / "assets" / "audio"


def t(sec): return np.arange(int(SR * sec)) / SR
def noise(sec, seed=1): return np.random.default_rng(seed).uniform(-1, 1, int(SR * sec))
def tone(freqs, sec, decay): return sum(np.sin(2 * np.pi * f * t(sec)) / (i + 1) for i, f in enumerate(freqs)) * np.exp(-t(sec) * decay) * np.minimum(t(sec) * 500, 1)


def thump(sec, f0, f1, decay):
    x = t(sec)
    return np.sin(2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-x * 30)) / SR) * np.exp(-x * decay)


def grains(sec, count, size, seed):
    r = np.random.default_rng(seed)
    x = np.zeros(int(SR * sec))
    for _ in range(count):
        s = int(r.beta(1.2, 3) * (x.size - size))
        x[s:s + size] += r.uniform(-1, 1, size) * np.exp(-np.arange(size) / (size / 5)) * r.uniform(0.2, 1)
    return x


def spoon(): return noise(0.2, 2) * np.exp(-((t(0.2) - 0.03) / 0.03) ** 2) + tone([2900, 4100], 0.2, 45) * 0.25 + grains(0.2, 14, 300, 3) * 0.5
def shovel(): return thump(0.45, 150, 62, 14) * 1.2 + noise(0.45, 4) * np.exp(-t(0.45) * 22) * 0.7 + grains(0.45, 40, 500, 5) * 0.6
def stone(): return tone([1450, 2330, 3700], 0.3, 28) * 0.7 + noise(0.3, 6) * np.exp(-t(0.3) * 60)
def pick(): return tone([820, 1370, 2650], 0.5, 18) * 0.6 + thump(0.5, 170, 60, 12) + grains(0.5, 45, 500, 11) * 0.8
def hammer(): return thump(0.16, 120, 55, 28) * 1.3 + tone([610, 1330], 0.16, 40) * 0.5 + noise(0.16, 12) * np.exp(-t(0.16) * 45) * 0.6
def motor(): return sum(np.sin(2 * np.pi * f * t(1.0) + f) / (i + 1) for i, f in enumerate([55, 110, 82, 165, 220])) * (0.8 + 0.2 * np.sin(2 * np.pi * 12 * t(1.0)))
def click(): return tone([2400], 0.05, 90)
def crumble(): return grains(0.6, 60, 600, 7)
def step(): return noise(0.14, 8) * np.exp(-((t(0.14) - 0.035) / 0.03) ** 2) + thump(0.14, 110, 60, 40) * 0.5
def land(): return thump(0.4, 130, 45, 12) + noise(0.4, 9) * np.exp(-t(0.4) * 25) * 0.4
def pop(): return np.sin(2 * np.pi * np.cumsum(380 + 700 * (t(0.12) / 0.12)) / SR) * np.exp(-t(0.12) * 25)
def coin(): return np.concatenate([tone([1980, 3960, 5400], 0.07, 12), tone([2640, 5280, 7100], 0.8, 7)])
def rope(): return noise(0.16, 10) * np.exp(-((t(0.16) - 0.06) / 0.04) ** 2) * (0.5 + 0.5 * np.sin(t(0.16) * 700))


def sell():
    out = np.zeros(int(SR * 0.9))
    for i in range(5):
        n = tone([1700 + 170 * i, 3500 + 300 * i], 0.4, 16) * 0.7
        s = int(SR * 0.055 * i)
        out[s:s + n.size] += n
    bell = tone([2093, 4186], 0.55, 7)
    out[int(SR * 0.3):int(SR * 0.3) + bell.size] += bell
    return out


def buy():
    out = np.zeros(int(SR * 1.2))
    for i, f in enumerate([392, 523.25, 659.25, 783.99]):
        n = tone([f, f * 2, f * 3], 0.8, 6)
        s = int(SR * 0.09 * i)
        out[s:s + n.size] += n
    return out


def talk():
    """Fala sem palavras: sílabas com vogais trocadas, como em desenho animado."""
    out = np.zeros(int(SR * 1.0))
    for i, (f, a, b) in enumerate([(165, 700, 1200), (190, 450, 1900), (150, 500, 900), (178, 700, 1300), (140, 350, 2100), (160, 550, 1000)]):
        x = t(0.13)
        voice = sum(np.sin(2 * np.pi * f * k * (1 + 0.04 * np.sin(x * 25)) * x) / k * (np.exp(-((f * k - a) / 260) ** 2) + 0.6 * np.exp(-((f * k - b) / 320) ** 2) + 0.08) for k in range(1, 22))
        s = int(SR * 0.145 * i)
        out[s:s + x.size] += voice * np.sin(np.pi * x / 0.13) ** 0.7
    return out


SOUNDS = {
    "fala": (talk, "highpass=120,lowpass=4200"),
    "colher": (spoon, "highpass=300"), "pa": (shovel, "lowpass=5000"), "pedra": (stone, "highpass=400"),
    "picareta": (pick, "lowpass=7000"), "britadeira": (hammer, "lowpass=5000"), "motor": (motor, "lowpass=900"), "clique": (click, "highpass=500"),
    "terra": (crumble, "highpass=400,lowpass=4500"), "passo": (step, "lowpass=2500"), "queda": (land, "lowpass=2500"),
    "item": (pop, "lowpass=6000"), "moeda": (coin, "aecho=0.7:0.6:60|140:0.35|0.2"), "corda": (rope, "highpass=300,lowpass=3000"),
    "venda": (sell, "aecho=0.8:0.5:40:0.2"), "compra": (buy, "aecho=0.8:0.6:70|130:0.25|0.15"),
}


def render(item):
    name, (make, filt) = item
    x = make()
    x = x / np.abs(x).max() * 0.8
    with tempfile.TemporaryDirectory() as d:
        raw = Path(d) / "a.wav"
        with wave.open(str(raw), "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
            w.writeframes((x * 32767).astype("<i2").tobytes())
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(raw), "-af", filt, "-c:a", "libvorbis", str(OUT / f"{name}.ogg")], check=True)


with ThreadPoolExecutor(6) as pool:
    list(pool.map(render, SOUNDS.items()))
print(len(SOUNDS), "sons")
