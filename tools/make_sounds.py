"""Gera os sons do jogo por código e trata com FFmpeg. Uso: python tools/make_sounds.py [nomes]"""
import subprocess, sys, tempfile, wave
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
def click(): return tone([2400], 0.05, 90)
def crumble(): return grains(0.6, 60, 600, 7)
def step(): return noise(0.14, 8) * np.exp(-((t(0.14) - 0.035) / 0.03) ** 2) + thump(0.14, 110, 60, 40) * 0.5
def land(): return thump(0.4, 130, 45, 12) + noise(0.4, 9) * np.exp(-t(0.4) * 25) * 0.4
def pop(): return np.sin(2 * np.pi * np.cumsum(380 + 700 * (t(0.12) / 0.12)) / SR) * np.exp(-t(0.12) * 25)
def coin(): return np.concatenate([tone([1980, 3960, 5400], 0.07, 12), tone([2640, 5280, 7100], 0.8, 7)])
def rope(): return noise(0.16, 10) * np.exp(-((t(0.16) - 0.06) / 0.04) ** 2) * (0.5 + 0.5 * np.sin(t(0.16) * 700))


def sell():
    """Duas moedas na mão: grave e curto, porque toca o jogo inteiro."""
    out = np.zeros(int(SR * 0.45))
    for i, f in enumerate((587, 880)): put(out, np.sin(2 * np.pi * f * t(0.3)) * np.exp(-t(0.3) * 16) * np.minimum(t(0.3) * 200, 1), 0.09 * i, 0.6)
    return out + grains(0.45, 8, 500, 13) * 0.12


def drill():
    """Ronco grave e irregular, longe de ser um tom só: a volta de 11 s não se percebe."""
    sec = 12.0
    x = t(sec)
    turn = 2 * np.pi * np.cumsum(38 + 3 * np.sin(2 * np.pi * x / 5.3) + 2 * np.sin(2 * np.pi * x / 2.1)) / SR
    return loop(band(sec, 45, 160, 51) * (0.75 + 0.25 * np.sin(turn)) + np.sin(turn) * 0.18 + band(sec, 200, 500, 52) * sway(sec, 3.4, 1) * 0.1, 1.0)


def blast():
    out = (band(1.8, 30, 140, 53) * 1.2 + band(1.8, 200, 1500, 54) * np.exp(-t(1.8) * 5) * 0.8) * np.exp(-t(1.8) * 2.6)
    put(out, thump(0.9, 150, 30, 5), 0, 1.0)
    return out


def splash(): return band(0.6, 400, 2600, 55) * np.exp(-t(0.6) * 9) + sum(np.concatenate([np.zeros(int(SR * d)), drip(f), np.zeros(int(SR * 0.6) - int(SR * d) - int(SR * 0.25))]) for d, f in ((0.12, 900), (0.22, 700), (0.3, 1100))) * 0.3
def deal(): return arp((79, 84), 0.09, 0.5, 8, 0.4)
def full(): return arp((62, 57), 0.13, 0.35, 9, 0.5)
def bonk():
    x = t(0.4)
    return thump(0.4, 260, 90, 11) + np.sin(2 * np.pi * np.cumsum(420 - 380 * x) / SR) * np.exp(-x * 14) * 0.5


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


def loop(x, fade=1.5):
    """Emenda o fim no começo, para repetir sem estalo."""
    n = int(SR * fade)
    k = np.sqrt(np.linspace(0, 1, n))
    out = x[:-n].copy()
    out[:n] = out[:n] * k + x[-n:] * k[::-1]
    return out


def band(sec, lo, hi, seed):
    """Ruído só entre duas frequências."""
    f = np.fft.rfft(noise(sec, seed))
    hz = np.fft.rfftfreq(int(SR * sec), 1 / SR)
    x = np.fft.irfft(f * np.exp(-((np.log(np.maximum(hz, 1)) - np.log((lo * hi) ** 0.5)) / np.log(hi / lo) * 2) ** 2), int(SR * sec))
    return x / np.abs(x).max()


def sway(sec, period, seed): return 0.6 + 0.4 * np.sin(2 * np.pi * t(sec) / period + seed)


def put(out, x, at, gain=1.0):
    """Soma um som no lugar; o que passa do fim volta ao começo."""
    s = int(SR * at)
    np.add.at(out, np.arange(s, s + x.size) % out.size, x * gain)


def drip(f): return np.sin(2 * np.pi * np.cumsum(f * (1 + 0.5 * np.exp(-t(0.25) * 60))) / SR) * np.exp(-t(0.25) * 26)


def birds():
    sec, r = 21.5, np.random.default_rng(3)
    out = loop(band(sec, 250, 1200, 21) * sway(sec, 7, 1)) * 0.13
    for _ in range(13):   # cada passarinho repete seu motivo
        at, f, n = r.uniform(0, 20), r.uniform(2300, 4300), r.integers(2, 6)
        for i in range(n):
            x = t(0.09)
            put(out, np.sin(2 * np.pi * np.cumsum(f * (1 + 0.16 * np.sin(x * r.uniform(30, 60)))) / SR) * np.sin(np.pi * x / 0.09) ** 2, at + i * 0.13, r.uniform(0.06, 0.2))
    return out


def shaft():
    sec, r = 17.5, np.random.default_rng(4)
    out = loop(band(sec, 60, 240, 22) * sway(sec, 8, 0) + band(sec, 400, 900, 23) * sway(sec, 5.3, 2) * 0.15)
    for _ in range(6): put(out, grains(0.5, 12, 400, int(r.integers(99))), r.uniform(0, 16), 0.12)
    return out


def cave():
    sec, r = 21.5, np.random.default_rng(5)
    x = t(sec)
    out = loop(band(sec, 90, 320, 24) * sway(sec, 9, 1) * 0.5 + sum(np.sin(2 * np.pi * f * x + i) * sway(sec, 6 + i * 1.7, i) for i, f in enumerate([220, 329.6, 440, 659.3])) * 0.05)
    for _ in range(16):
        at, f = r.uniform(0, 20), r.uniform(700, 1900)
        for e in range(3): put(out, drip(f), at + e * 0.21, 0.28 * 0.4 ** e)
    return out


def city():
    sec = 21.5
    x = t(sec)
    choir = sum(np.sin(2 * np.pi * f * (1 + 0.003 * np.sin(2 * np.pi * 4.5 * x + i)) * 1.0 * x + i) / (1 + i * 0.3) * sway(sec, 7 + i * 1.3, i * 2) for i, f in enumerate([110, 164.8, 220, 261.6, 329.6]))
    out = loop(choir * 0.16 + band(sec, 70, 200, 26) * 0.45)
    for at in (3, 12.5): put(out, tone([523, 1318, 2100], 3.0, 1.6), at, 0.1)
    return out


def lava():
    sec, r = 13.5, np.random.default_rng(6)
    out = loop(band(sec, 35, 130, 27) * sway(sec, 4, 0) + band(sec, 200, 700, 28) * 0.15)
    for _ in range(30): put(out, thump(0.3, r.uniform(160, 320), 60, 14), r.uniform(0, 12), r.uniform(0.1, 0.3))
    return out


def door():
    """Pedra pesada raspando, com gemido de dobradiça."""
    sec = 5.5
    x = t(sec)
    env = np.minimum(x * 3, 1) * np.minimum((sec - x) * 1.4, 1)
    scrape = band(sec, 50, 260, 31) * (0.7 + 0.3 * np.sign(np.sin(2 * np.pi * 9 * x + 2 * np.sin(x * 3)))) + grains(sec, 420, 900, 32) * 0.35
    f = 95 + 34 * np.sin(x * 1.7) + 12 * np.sin(x * 5)
    hinge = sum(np.sin(2 * np.pi * np.cumsum(f * k) / SR) / k for k in range(1, 9)) * (0.5 + 0.5 * np.sin(x * 21) ** 2)
    out = (scrape + hinge * 0.16) * env
    put(out, thump(1.2, 90, 32, 4), 0.02, 1.0)
    return out


def quake(): return (band(3.0, 28, 95, 33) + band(3.0, 120, 400, 34) * 0.2) * np.minimum(t(3.0) * 4, 1) * np.exp(-t(3.0) * 1.0)
def crystal(): return tone([2350, 3520, 4700, 6270], 0.5, 11) + grains(0.5, 10, 250, 35) * 0.3
def ore(): return tone([1180, 1770, 2890], 0.35, 16) + noise(0.35, 36) * np.exp(-t(0.35) * 70) * 0.5
def tile(): return tone([930, 1910, 3300], 0.16, 45) + grains(0.35, 18, 380, 37)[:int(SR * 0.16)] * 0.9
def step_stone(): return noise(0.12, 38) * np.exp(-((t(0.12) - 0.02) / 0.013) ** 2) + tone([420, 910], 0.12, 60) * 0.4


def pluck(f, sec, seed=1, bright=0.5):
    """Corda beliscada (Karplus-Strong), um período por vez."""
    n = int(SR / f)
    y = np.random.default_rng(seed).uniform(-1, 1, n)
    for _ in range(int(3 * (1 - bright))): y = (y + np.roll(y, 1)) / 2
    out = [y]
    for _ in range(int(sec * f)):
        y = (y + np.roll(y, 1)) / 2 * 0.996
        out.append(y)
    x = np.concatenate(out)[:int(SR * sec)]
    return x * np.minimum(np.arange(x.size)[::-1] / 2000, 1)


NOTE = lambda n: 440 * 2 ** ((n - 69) / 12)   # número MIDI -> Hz


def radio():
    """O radinho do vizinho: violão macio e baixo, bem devagar. Sem chocalho nem agudos, para cansar menos."""
    beat = 60 / 68
    out = np.zeros(int(SR * beat * 64))
    chords = [(48, 64, 67, 71), (45, 64, 67, 72), (50, 65, 69, 72), (43, 65, 71, 74)] * 2 + [(53, 64, 69, 72), (52, 62, 67, 71), (50, 65, 69, 72), (43, 65, 71, 76)] * 2
    tune = [(0, 76, 1), (1.5, 74, .5), (2, 71, 1), (3.5, 72, .5), (4, 72, 1.5), (6, 69, 1), (7, 67, 1), (8, 69, 1), (9.5, 72, .5), (10, 74, 1), (11.5, 77, .5), (12, 74, 2.5)]
    tune2 = [(0, 81, 1), (1.5, 79, .5), (2, 76, 1.5), (4, 79, 1), (5.5, 76, .5), (6, 74, 1.5), (8, 72, .5), (8.5, 74, .5), (9, 77, 1), (10.5, 76, .5), (11, 74, 1), (12, 71, 1), (13, 74, .5), (13.5, 72, 2)]
    for bar, (low, *high) in enumerate(chords):
        b = bar * 4
        for at, n in ((0, low), (1.5, low + 7), (2, low + (12 if low < 48 else 7)), (3.5, low)):
            put(out, pluck(NOTE(n), 0.9, bar, 0.1), (b + at) * beat, 0.8)
        for at in (1, 2.5):
            for i, n in enumerate(high): put(out, pluck(NOTE(n - 12), 1.1, bar * 7 + i, 0.1), (b + at) * beat + i * 0.03, 0.22)
    for start, line in ((0, tune), (16, tune), (32, tune2), (48, tune2)):
        for at, n, d in line: put(out, pluck(NOTE(n - 12), 0.5 + d * beat, n, 0.2), (start + at) * beat, 0.3)
    return out


def ending():
    out = np.zeros(int(SR * 4.5))
    for i, n in enumerate((55, 60, 64, 67, 72, 76, 79)):
        put(out[:], tone([NOTE(n), NOTE(n) * 2, NOTE(n) * 3], 2.6, 1.8), 0.13 * i, 0.5)
    put(out, thump(1.5, 80, 36, 3), 0.0, 1.2)
    return out


def jet():
    sec = 3.5
    x = t(sec)
    return loop(band(sec, 120, 900, 41) * (0.85 + 0.15 * np.sin(2 * np.pi * 31 * x)) + band(sec, 40, 110, 42) * 0.8, 0.5)


def ice():
    sec, r = 21.5, np.random.default_rng(7)
    out = loop(band(sec, 500, 1500, 43) * sway(sec, 7, 2) ** 2 * 0.35 + band(sec, 90, 300, 44) * sway(sec, 9, 0) * 0.5)
    for _ in range(9): put(out, tone([r.uniform(1600, 2600), r.uniform(2900, 4200)], 1.2, 5), r.uniform(0, 20), 0.07)
    return out


def jungle():
    sec, r = 21.5, np.random.default_rng(8)
    x = t(sec)
    out = loop(band(sec, 2500, 5000, 45) * (0.5 + 0.5 * np.sin(2 * np.pi * 11 * x)) ** 2 * 0.12 + band(sec, 100, 400, 46) * sway(sec, 8, 1) * 0.35)
    for _ in range(12):   # sapos que ninguém nunca viu
        f, at = r.uniform(180, 420), r.uniform(0, 20)
        for i in range(r.integers(1, 4)):
            y = t(0.16)
            put(out, np.sin(2 * np.pi * np.cumsum(f * (1 + y * 2.5)) / SR) * np.sign(np.sin(2 * np.pi * 45 * y)) * np.sin(np.pi * y / 0.16), at + i * 0.24, 0.16)
    return out


def arp(notes, gap, sec, decay, gain=0.5):
    out = np.zeros(int(SR * (gap * len(notes) + sec)))
    for i, n in enumerate(notes): put(out, tone([NOTE(n), NOTE(n) * 2, NOTE(n) * 3.01], sec, decay), gap * i, gain)
    return out


def lucky(): return arp((84, 88, 91, 96), 0.045, 0.5, 9)
def trophy(): return arp((67, 72, 76, 79, 84), 0.085, 1.4, 3) + 0
def record(): return arp((60, 64, 67, 72, 67, 72), 0.1, 1.0, 4)
def warm(): return arp((72, 79), 0.06, 0.35, 10)


def chest():
    creak = door()[int(SR * 0.6):int(SR * 1.2)] * np.hanning(int(SR * 0.6)) * 0.6
    out = np.zeros(int(SR * 2.6))
    put(out, creak, 0)
    put(out, arp((72, 76, 79, 84, 88, 91), 0.07, 1.4, 3), 0.45, 0.9)
    return out


def boing():
    x = t(0.45)
    return np.sin(2 * np.pi * np.cumsum(170 + 260 * x + 60 * np.sin(2 * np.pi * 17 * x)) / SR) * np.exp(-x * 7)


def pour():
    x = t(0.9)
    return band(0.9, 250, 900, 47) * np.minimum(x * 8, 1) * np.minimum((0.9 - x) * 5, 1) + sum(np.sin(2 * np.pi * (220 + 260 * x) * k * x) for k in (1, 2)) * 0.12 * np.sin(np.pi * x / 0.9)


# Os contínuos saem com a mesma sonoridade; o jogo só mexe no volume.
LOOPS = {"radio": (radio, "highpass=90,lowpass=2200"), "broca": (drill, "lowpass=700"), "ar_quintal": (birds, "highpass=150"), "ar_pedra": (shaft, "lowpass=2500"), "ar_caverna": (cave, "lowpass=6000"), "ar_cidade": (city, "lowpass=5000"), "jato": (jet, "lowpass=4000"), "ar_gelo": (ice, "highpass=80,lowpass=7000"), "ar_selva": (jungle, "highpass=80"), "ar_magma": (lava, "lowpass=3000")}
SOUNDS = {
    "sorte": (lucky, "aecho=0.8:0.5:60:0.25"), "conquista": (trophy, "aecho=0.8:0.6:90|170:0.3|0.15"), "recorde": (record, "aecho=0.8:0.5:80:0.25"), "embalo": (warm, "anull"),
    "bau": (chest, "aecho=0.8:0.5:90:0.25"), "boing": (boing, "lowpass=4000"), "abastece": (pour, "lowpass=4000"),
    "porta": (door, "lowpass=5000"), "tremor": (quake, "lowpass=900"), "final": (ending, "aecho=0.8:0.6:120|260:0.3|0.2"),
    "cristal": (crystal, "highpass=900,aecho=0.8:0.5:50|110:0.3|0.15"), "metal": (ore, "highpass=500"), "ladrilho": (tile, "highpass=350"), "passo_pedra": (step_stone, "highpass=250,lowpass=5000"),
    "fala": (talk, "highpass=120,lowpass=4200"),
    "colher": (spoon, "highpass=300"), "pa": (shovel, "lowpass=5000"), "pedra": (stone, "highpass=400"),
    "picareta": (pick, "lowpass=7000"), "britadeira": (hammer, "lowpass=5000"), "clique": (click, "highpass=500"),
    "terra": (crumble, "highpass=400,lowpass=4500"), "passo": (step, "lowpass=2500"), "queda": (land, "lowpass=2500"),
    "item": (pop, "lowpass=6000"), "moeda": (coin, "aecho=0.7:0.6:60|140:0.35|0.2"), "corda": (rope, "highpass=300,lowpass=3000"),
    "venda": (sell, "lowpass=3000"), "explosao": (blast, "lowpass=2600"), "molhado": (splash, "lowpass=5000"), "oferta": (deal, "lowpass=5000"), "cheia": (full, "lowpass=2500"), "pancada": (bonk, "lowpass=3500"), "compra": (buy, "aecho=0.8:0.6:70|130:0.25|0.15"),
}


def gain_for(raw):
    """Volume que leva um contínuo a -22 LUFS. Só ganho: um filtro mudaria a emenda."""
    log = subprocess.run(["ffmpeg", "-hide_banner", "-i", str(raw), "-af", "ebur128", "-f", "null", "-"], capture_output=True, text=True).stderr
    return -22.0 - float(log.rsplit("I:", 1)[1].split("LUFS")[0])


def render(item):
    name, (make, filt) = item
    x = make()
    x = x / np.abs(x).max() * 0.8
    if name in LOOPS:   # o filtro roda em três voltas e guarda a do meio: a emenda continua limpa
        size = x.size
        x = np.tile(x, 3)
    with tempfile.TemporaryDirectory() as d:
        raw = Path(d) / "a.wav"
        with wave.open(str(raw), "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
            w.writeframes((x * 32767).astype("<i2").tobytes())
        if name in LOOPS:
            filt += f",atrim=start_sample={size}:end_sample={size * 2},asetpts=N/SR/TB,volume={gain_for(raw):.1f}dB,alimiter=limit=0.8:level=0"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(raw), "-af", filt, "-c:a", "libvorbis", str(OUT / f"{name}.ogg")], check=True)


only = set(sys.argv[1:])   # nomes soltos refazem só esses
todo = [i for i in (SOUNDS | LOOPS).items() if not only or i[0] in only]
with ThreadPoolExecutor(6) as pool:
    list(pool.map(render, todo))
print(len(todo), "sons")
