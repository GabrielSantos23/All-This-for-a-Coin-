"""Casa, quintal, bancas e estante. A frente de tudo aponta para +z do Godot."""
from formas import *


def casa():
    m = Modelo("casa")   # frente em z = 2,5; 12 m de largura
    m.caixa((12, 4, 5), (0, 2, 0), "fachada", topo=(1.02, 1.02))
    m.caixa((12.14, 0.8, 5.14), (0, 0.4, 0), "lajotas")
    m.caixa((12.22, 0.1, 5.22), (0, 0.83, 0), "branco")
    # Reboco caído: o tijolo aparece.
    for x, y, e in ((-5.35, 3.35, 1.0), (0.3, 1.2, 0.75), (3.35, 3.3, 0.8)):
        m.chapa([(-0.5 * e, -0.4 * e), (0.3 * e, -0.5 * e), (0.62 * e, -0.1 * e), (0.35 * e, 0.2 * e), (0.4 * e, 0.5 * e), (-0.15 * e, 0.42 * e), (-0.3 * e, 0.1 * e), (-0.6 * e, 0.05 * e)], 0.06, (x, y, 2.55), "tijolos")
    for x in (-5.95, 5.95):
        m.caixa((0.3, 4, 0.3), (x, 2, 2.42), "branco")
    # Telhado de telha colonial, um pouco barrigudo e maior que a casa.
    for lado in (-1, 1):
        for i in range(17):
            x = -6.4 + i * 0.8
            pts = [(x, 6.55 - 0.12 * math.sin(i / 16 * PI), 0), (x, 5.5, lado * 1.45), (x, 4.75, lado * 2.6), (x, 4.25 + 0.05 * (i % 2), lado * 3.35)]
            m.tubo(pts, 0.49, "telha" if (i * 7 + lado) % 3 else "telha2", 6, (1, 0.55))
    m.tubo([(-6.8, 6.6, 0), (-3, 6.5, 0), (0, 6.45, 0), (3, 6.5, 0), (6.8, 6.6, 0)], 0.26, "telha2", 7)
    for x in (-5.98, 5.98):
        m.chapa([(-2.5, 0), (2.5, 0), (0, 2.45)], 0.12, (x, 4.0, 0), "fachada", (0, PI / 2, 0))
    m.tubo([(-6.7, 4.2, 3.4), (0, 4.14, 3.4), (6.7, 4.2, 3.4)], 0.09, "branco", 6)
    # Porta com vidrinho em meia lua, degrau e capacho.
    m.caixa((1.7, 2.65, 0.16), (2, 1.32, 2.52), "branco", topo=(0.94, 1))
    m.caixa((1.3, 2.35, 0.16), (2, 1.2, 2.6), "porta", topo=(0.95, 1))
    for y in (0.62, 1.32):
        m.caixa((0.86, 0.5, 0.06), (2, y, 2.69), "verde")
    m.torno([(0.3, 0), (0.3, 0.05)], 14, (2, 1.95, 2.67), "luz", (PI / 2, 0, 0), (1, 1, 0.75))
    m.bola(0.075, (1.52, 1.15, 2.74), "ouro")
    m.caixa((2.1, 0.18, 0.9), (2, 0.09, 2.95), "cimento", quina=0.08)
    m.caixa((1.15, 0.04, 0.55), (2, 0.2, 3.0), "vermelho", quina=0.05)
    # Janelas tortas com venezianas e floreira.
    for x, inc in ((-4.0, 0.03), (-0.9, -0.025), (4.6, 0.03)):
        m.quadro = lugar((x, 2.05, 2.52), (0, 0, inc))
        m.caixa((1.6, 1.5, 0.14), (0, 0, 0), "branco", topo=(1.05, 1))
        m.caixa((1.28, 1.2, 0.12), (0, 0, 0.04), "janela", topo=(1.05, 1))
        m.caixa((0.08, 1.2, 0.1), (0, 0, 0.08), "branco")
        m.caixa((1.3, 0.08, 0.1), (0, 0.08, 0.08), "branco")
        for s in (-1, 1):
            m.caixa((0.52, 1.46, 0.1), (s * 1.1, 0, 0.08), "porta", (0, s * -0.22, 0))
            for k in range(5):
                m.caixa((0.4, 0.09, 0.05), (s * 1.1, -0.5 + k * 0.25, 0.15), "verde", (0.4, s * -0.22, 0))
        m.caixa((1.5, 0.28, 0.32), (0, -0.92, 0.18), "barrado", topo=(1.1, 1.15))
        for k in range(5):
            m.pedra(0.17, (-0.56 + k * 0.28, -0.7, 0.2), ("folha", "folha3"), k + int(x * 3))
            m.bola(0.09, (-0.52 + k * 0.27, -0.54 + 0.05 * (k % 2), 0.28), ("flor", "flor2")[k % 2], lados=7, aneis=4)
        m.quadro = Matrix.Identity(4)
    # Chaminé torta, caixa d'água e antena: teto de verdade.
    m.caixa((0.8, 1.8, 0.8), (4.3, 6.5, -0.4), "tijolos", (0, 0, 0.06), (1.12, 1.12))
    m.caixa((1.1, 0.22, 1.1), (4.24, 7.45, -0.4), "tijolo2", (0, 0, 0.06))
    m.torno([(0.62, 0), (0.78, 0.85), (0.84, 0.9), (0.84, 1.0), (0.3, 1.2)], 12, (-3.6, 6.0, -0.5), "caixa_agua")
    m.tubo([(-0.4, 6.4, 0), (-0.35, 7.9, 0)], 0.045, "ferro_velho", 6)
    m.torno([(0.08, 0), (0.36, 0.09), (0.55, 0.24)], 12, (-0.33, 7.7, 0.1), "branco", (1.0, 0.5, 0))
    m.tubo([(-0.33, 7.7, 0.1), (-0.12, 7.95, 0.42)], 0.03, "vermelho", 5)
    # Luminária e medidor de luz.
    m.torno([(0.05, 0.2), (0.24, 0.0)], 8, (0.75, 2.7, 2.8), "ferro_velho")
    m.bola(0.13, (0.75, 2.68, 2.8), "luz")
    m.caixa((0.5, 0.65, 0.22), (3.4, 1.5, 2.62), "aco", quina=0.04)
    m.caixa((0.3, 0.22, 0.05), (3.4, 1.6, 2.75), "vidro")


def cerca():
    m = Modelo("cerca")   # módulo de 2 m
    for y in (0.5, 1.25):
        m.caixa((2.0, 0.14, 0.09), (0, y, -0.06), "madeira")
    for i in range(4):
        x, h, inc = -0.75 + i * 0.5, 1.6 + (0.1, -0.04, 0.05, -0.08)[i], (0.02, -0.03, 0.035, -0.012)[i]
        m.chapa([(-0.215, 0), (0.215, 0), (0.225, h - 0.12), (0.1, h + 0.08), (-0.1, h + 0.08), (-0.225, h - 0.12)], 0.09, (x, 0, 0.02), "cerca" if i % 2 else "cerca2", (0, 0, inc))
        for y in (0.5, 1.25):
            m.bola(0.028, (x, y, 0.07), "ferro_velho", lados=6, aneis=3)


def muro():
    m = Modelo("muro")   # módulo de 2,83 m, reboco caindo e cacos de vidro em cima
    larg = 34 / 12
    m.caixa((larg, 2.0, 0.34), (0, 1.0, 0), "reboco")
    m.caixa((larg, 0.4, 0.42), (0, 0.2, 0), "cimento")
    m.caixa((larg, 0.16, 0.5), (0, 2.05, 0), "branco")
    rng = random.Random(4)
    for cx, cy, linhas in ((-0.75, 0.95, 4), (0.6, 1.35, 3)):
        for k in range(linhas):
            n = 3 - abs(k - linhas // 2) % 3
            for i in range(max(n, 1)):
                m.caixa((0.32, 0.12, 0.06), (cx + (i - (n - 1) / 2) * 0.36, cy + k * 0.155, 0.18), rng.choice(("tijolo", "tijolo2")), (0, 0, rng.uniform(-0.03, 0.03)))
    for i in range(7):
        x = -larg / 2 + 0.2 + i * larg / 7
        h = rng.uniform(0.1, 0.2)
        m.chapa([(-0.07, 0), (0.07, 0), (0.05, h * 0.6), (rng.uniform(-0.04, 0.04), h), (-0.05, h * 0.5)], 0.03, (x, 2.12, rng.uniform(-0.1, 0.1)), rng.choice(("caco", "caco2", "vidro")), (0, rng.uniform(-0.8, 0.8), 0))


def folhagem(m, bolas, quantas, tam, semente):
    """Folhas soltas por cima das bolas da copa, caindo para fora: o contorno deixa de ser um círculo."""
    rng = random.Random(semente)
    for _ in range(quantas):
        x, y, z, r = rng.choice(bolas)
        giro, alto = rng.uniform(0, 2 * PI), math.asin(rng.uniform(-0.55, 1))
        n = (math.sin(giro) * math.cos(alto), math.sin(alto), math.cos(giro) * math.cos(alto))
        p = (x + n[0] * r * 0.95, y + n[1] * r * 0.82, z + n[2] * r * 0.95)
        if any(math.dist(p, (a, b, c)) < s * 0.84 for a, b, c, s in bolas if (a, b, c, s) != (x, y, z, r)):
            continue
        t = tam * rng.uniform(0.75, 1.3)
        m.chapa([(0, 0), (t * 0.24, t * 0.4), (0, t), (-t * 0.24, t * 0.4)], 0.015, p, rng.choice(("folha", "folha3", "folha2")), (PI / 2 - alto + rng.uniform(0.35, 1.0), giro, rng.uniform(-0.5, 0.5)))


def arvore():
    m = Modelo("arvore")   # mangueira
    m.tubo([(0, 0, 0), (0.05, 0.35, 0), (0.0, 1.2, 0.05), (0.18, 2.1, 0), (0.1, 3.0, 0)], [0.5, 0.32, 0.26, 0.24, 0.16], "tronco", 9)
    for a in range(5):
        t = a * 2 * PI / 5
        m.tubo([(math.cos(t) * 0.15, 0.32, math.sin(t) * 0.15), (math.cos(t) * 0.45, 0.08, math.sin(t) * 0.45), (math.cos(t) * 0.75, -0.05, math.sin(t) * 0.75)], [0.18, 0.13, 0.05], "tronco", 6)
    m.tubo([(0.05, 1.6, 0), (-0.6, 2.3, 0.2), (-1.0, 2.8, 0.3)], [0.17, 0.13, 0.08], "tronco", 7)
    copa = [(0.1, 3.9, 0, 1.45), (1.2, 3.2, 0.3, 1.05), (-1.15, 3.2, 0.35, 1.1), (0.1, 3.1, 1.05, 1.0), (0.1, 3.3, -1.1, 1.05), (0.5, 4.75, -0.2, 0.85)]
    folhagem(m, copa, 330, 0.42, 5)
    for i, (x, y, z, r) in enumerate(copa):
        m.pedra(r, (x, y, z), ("folha", "folha2")[i % 2], i + 3, (1, 0.85, 1), 2, 0.05)
    for i, (x, y, z) in enumerate([(1.5, 2.3, 0.9), (-1.2, 2.15, 1.1), (0.4, 2.1, 1.7), (-0.7, 2.25, -1.4), (1.1, 2.3, -1.2)]):
        m.tubo([(x, y + 0.35, z), (x, y + 0.1, z)], 0.02, "tronco", 5)
        m.bola(0.17, (x, y, z), "manga_fruta" if i % 2 else "flor2", (0.85, 1.2, 0.85), 8, 5)


def bananeira():
    m = Modelo("bananeira")
    m.tubo([(0, 0, 0), (0.06, 0.9, 0), (0.0, 1.9, 0.02), (0.02, 2.5, 0)], [0.24, 0.19, 0.16, 0.12], "folha3", 9)
    for i in range(8):
        a, alto = i * 2 * PI / 8 + 0.2 * (i % 3), (0.9, 0.35, 0.65)[i % 3]

        def folha(u, v, alto=alto, i=i):
            s = u * 2 - 1
            meia = 0.36 * math.sin(min(v * 1.12 + 0.06, 1) * PI) ** 0.6
            dist = v * 1.9
            return (s * meia, 2.4 + alto * math.sin(v * PI * 0.75) - v * v * 0.95 + abs(s) * 0.12, dist)
        m.grade(folha, 4, 7, 0.03, "palma" if i % 2 else "palma2", lugar(rot=(0, a, 0)))
    m.tubo([(0.1, 2.3, 0.1), (0.35, 2.15, 0.3), (0.42, 1.7, 0.36), (0.42, 1.45, 0.36)], [0.05, 0.05, 0.04, 0.03], "folha2", 6)
    for k in range(3):
        for i in range(6):
            a = i * PI / 3 + k * 0.4
            c, s = math.cos(a), math.sin(a)
            y = 2.0 - k * 0.2
            m.tubo([(0.4 + c * 0.06, y, 0.35 + s * 0.06), (0.4 + c * 0.17, y + 0.02, 0.35 + s * 0.17), (0.4 + c * 0.2, y + 0.14, 0.35 + s * 0.2)], [0.03, 0.042, 0.015], "flor2", 6)
    m.bola(0.12, (0.42, 1.36, 0.36), "flor", (0.8, 1.4, 0.8))


def plantas():
    m = Modelo("arbusto")
    moita = [(0, 0.42, 0, 0.55), (0.5, 0.3, 0.1, 0.4), (-0.48, 0.3, 0.12, 0.42), (0.1, 0.28, 0.42, 0.36)]
    folhagem(m, moita, 130, 0.2, 9)
    for i, (x, y, z, r) in enumerate(moita):
        m.pedra(r, (x, y, z), ("folha", "folha2", "folha3")[i % 3], i, (1, 0.9, 1), 2, 0.06)
    for i in range(9):
        a = i * 2.4
        m.bola(0.075, (math.cos(a) * 0.62, 0.45 + 0.2 * math.sin(i * 1.7), math.sin(a) * 0.4 + 0.12), ("flor", "branco")[i % 2], lados=7, aneis=4)
    m = Modelo("tufo")
    for i in range(6):
        a = i * PI / 3
        c, s = math.cos(a), math.sin(a)
        h = 0.22 + 0.08 * (i % 3)
        m.tubo([(c * 0.03, 0, s * 0.03), (c * 0.08, h * 0.6, s * 0.08), (c * 0.17, h, s * 0.17)], [0.028, 0.022, 0.003], "folha3" if i % 2 else "folha", 4, (1.4, 0.4))
    m = Modelo("flor")
    m.tubo([(0, 0, 0), (0.02, 0.2, 0), (0, 0.36, 0.02)], 0.014, "folha2", 5)
    for i in range(5):
        a = i * 2 * PI / 5
        m.bola(0.055, (math.cos(a) * 0.065, 0.37 + math.sin(a) * 0.065, 0.03), "branco", (1, 1, 0.45), 7, 4)
    m.bola(0.045, (0, 0.37, 0.05), "flor2", (1, 1, 0.6), 8, 4)


def varal():
    m = Modelo("varal")   # 4 m, com as roupas que ninguém recolhe
    for x in (-2, 2):
        m.tubo([(x, 0, 0), (x * 1.02, 2.1, 0)], [0.07, 0.055], "madeira_escura", 7)
        m.caixa((0.08, 0.08, 0.7), (x * 1.02, 2.02, 0), "madeira_escura")
    curva = lambda x: 1.98 - 0.16 * math.cos(x / 2.05 * PI / 2)
    m.tubo([(x / 5, curva(x / 5), 0) for x in range(-10, 11, 2)], 0.012, "branco", 5)
    y = curva(-1.2)
    m.chapa([(-0.28, 0), (0.28, 0), (0.5, -0.2), (0.38, -0.36), (0.26, -0.26), (0.29, -0.8), (-0.29, -0.8), (-0.26, -0.26), (-0.38, -0.36), (-0.5, -0.2)], 0.05, (-1.25, y, 0), "vermelho", (0.05, 0, 0.05))
    # Cueca samba-canção de bolinha.
    m.chapa([(-0.3, 0), (0.3, 0), (0.38, -0.5), (0.06, -0.52), (0, -0.26), (-0.06, -0.52), (-0.38, -0.5)], 0.05, (0.0, curva(0), 0), "branco", (0.06, 0, 0))
    for dx, dy in ((-0.2, -0.12), (0.02, -0.14), (0.22, -0.13), (-0.24, -0.36), (0.24, -0.35), (0.12, -0.28), (-0.11, -0.27)):
        m.bola(0.035, (dx, curva(0) + dy, 0.02), "flor", (1, 1, 0.4), 7, 3)
    for k, x in enumerate((0.95, 1.35)):
        m.tubo([(x, curva(x), 0), (x, curva(x) - 0.42, 0), (x + 0.07, curva(x) - 0.52, 0), (x + 0.2, curva(x) - 0.53, 0)], [0.085, 0.075, 0.085, 0.06], "lona_azul", 8, (1, 0.6), (0, 0, 1))
        m.tubo([(x, curva(x) - 0.06, 0), (x, curva(x) - 0.13, 0)], 0.092, "flor2", 8, (1, 0.62), (0, 0, 1))
    for x in (-1.5, -1.0, -0.24, 0.24, 0.95, 1.35):
        m.caixa((0.04, 0.12, 0.05), (x, curva(x) + 0.01, 0), "madeira_clara")


def tralha_do_quintal():
    m = Modelo("churrasqueira")
    for i in range(3):
        a = i * 2 * PI / 3 + 0.4
        m.tubo([(math.cos(a) * 0.2, 0.62, math.sin(a) * 0.2), (math.cos(a) * 0.36, 0, math.sin(a) * 0.36)], 0.03, "ferro_velho", 6)
    m.torno([(0.12, 0.5), (0.34, 0.58), (0.44, 0.78), (0.46, 0.82)], 12, mat="vermelho")
    m.torno([(0.42, 0.8), (0.42, 0.815)], 12, mat="ferro_velho")
    for i in range(3):
        m.tubo([(-0.24 + i * 0.22, 0.86, -0.15), (-0.2 + i * 0.22, 0.88, 0.02), (-0.24 + i * 0.22, 0.86, 0.18)], 0.05, "barrado", 7)
    m.torno([(0.46, 0), (0.42, 0.16), (0.2, 0.3), (0.05, 0.32)], 12, (0, 0.95, -0.4), "vermelho", (-0.95, 0, 0))
    m.tubo([(-0.08, 1.28, -0.64), (0, 1.36, -0.68), (0.08, 1.28, -0.64)], 0.022, "madeira_escura", 6)

    m = Modelo("cadeira")   # a cadeira de plástico branca, claro
    m.caixa((0.52, 0.06, 0.5), (0, 0.44, 0), "branco", quina=0.08)
    for x in (-1, 1):
        for z in (-1, 1):
            m.tubo([(x * 0.21, 0.42, z * 0.2), (x * 0.28, 0, z * 0.27)], [0.045, 0.035], "branco", 6)
        m.tubo([(x * 0.25, 0.44, 0.2), (x * 0.3, 0.68, 0.18), (x * 0.3, 0.7, -0.2)], 0.035, "branco", 6, (1.3, 0.8))
    m.tubo([(-0.24, 0.44, -0.22), (-0.27, 0.9, -0.32), (0, 1.02, -0.35), (0.27, 0.9, -0.32), (0.24, 0.44, -0.22)], 0.04, "branco", 7)
    for i in range(4):
        m.tubo([(-0.15 + i * 0.1, 0.45, -0.22), (-0.16 + i * 0.105, 0.95, -0.33)], 0.025, "branco", 5, (1.4, 0.6))

    m = Modelo("gnomo")   # ele viu tudo
    m.torno([(0.13, 0), (0.17, 0.1), (0.15, 0.28), (0.09, 0.36)], 10, mat="azul")
    m.torno([(0.172, 0.13), (0.168, 0.17)], 10, mat="borracha")
    m.caixa((0.06, 0.05, 0.02), (0, 0.15, 0.17), "ouro")
    for x in (-0.08, 0.08):
        m.bola(0.07, (x, 0.03, 0.08), "madeira_escura", (0.8, 0.7, 1.4), 8, 4)
        m.tubo([(x * 1.9, 0.3, 0), (x * 2.5, 0.18, 0.06), (x * 1.4, 0.17, 0.14)], [0.05, 0.045, 0.035], "azul", 7)
    m.bola(0.13, (0, 0.44, 0), "pele", (1, 0.9, 0.95), 10, 6)
    m.torno([(0.02, -0.2), (0.1, -0.08), (0.125, 0.03)], 9, (0, 0.44, 0.045), "barba", (0.1, 0, 0), (1, 1, 0.75))
    m.bola(0.038, (0, 0.45, 0.13), "rosa", lados=8)
    for x in (-0.05, 0.05):
        m.bola(0.024, (x, 0.49, 0.11), "olho", lados=8)
        m.bola(0.012, (x, 0.49, 0.131), "preto", lados=6, aneis=4)
    m.tubo([(0, 0.5, 0), (0, 0.6, -0.01), (0.02, 0.76, -0.03), (0.07, 0.88, -0.05)], [0.14, 0.11, 0.055, 0.012], "gnomo", 10)

    m = Modelo("casinha")   # do cachorro, que se mudou por causa do barulho
    m.caixa((1.0, 0.8, 1.1), (0, 0.42, 0), "madeira", topo=(0.98, 1))
    m.chapa([(-0.5, 0), (0.5, 0), (0, 0.5)], 1.1, (0, 0.8, 0), "madeira")
    for s in (-1, 1):
        m.caixa((0.82, 0.09, 1.35), (s * 0.32, 1.07, 0), "lona_vermelha", (0, 0, s * -0.785))
    m.torno([(0.27, 0), (0.27, 0.03)], 14, (0, 0.42, 0.545), "preto", (PI / 2, 0, 0), (1, 1, 1.3))
    m.caixa((0.54, 0.4, 0.03), (0, 0.22, 0.56), "preto")
    m.caixa((0.6, 0.15, 0.04), (0, 0.93, 0.57), "branco", (0, 0, 0.06))
    m.torno([(0.17, 0), (0.13, 0.1), (0.1, 0.03)], 10, (0.75, 0, 0.6), ["vermelho", "vermelho"])


def bancas():
    m = Modelo("venda")
    m.caixa((2.3, 0.86, 0.7), (0, 0.43, -0.7), "madeira", topo=(1.02, 1))
    for i in range(6):
        m.caixa((0.35, 0.78, 0.05), (-0.94 + i * 0.376, 0.42, -0.34), "madeira_clara" if i % 2 else "madeira", (0, 0, (-0.02, 0.015, -0.01)[i % 3]))
    m.caixa((2.55, 0.12, 0.95), (0, 0.92, -0.68), "madeira_escura", quina=0.06)
    for x in (-1.12, 1.12):
        m.tubo([(x, 0, -1.0), (x * 1.02, 2.5, -1.0)], 0.06, "madeira_escura", 7)
        m.tubo([(x * 1.03, 2.06, -0.1), (x, 1.7, -1.0)], 0.035, "madeira_escura", 6)
    # Toldo barrigudo com babado.
    for i in range(8):
        x = -1.225 + i * 0.35
        cor = "lona_vermelha" if i % 2 else "branco"

        def faixa(u, v, x=x):
            return (x - 0.175 + u * 0.35, 2.62 - 0.55 * v - 0.12 * math.sin(v * PI), -1.1 + v * 1.25)
        m.grade(faixa, 1, 4, 0.04, cor)
        m.torno([(0.172, 0), (0.172, 0.04)], 12, (x, 1.98, 0.13), cor, (PI / 2, 0, 0), (1, 1, 1.0))
        m.caixa((0.35, 0.17, 0.05), (x, 2.055, 0.155), cor)
    # Balança de feira.
    m.caixa((0.42, 0.14, 0.32), (-0.7, 1.05, -0.65), "vermelho", topo=(0.8, 0.8))
    m.torno([(0.2, 0), (0.2, 0.09)], 16, (-0.7, 1.32, -0.68), "vermelho", (PI / 2, 0, 0))
    m.torno([(0.165, 0), (0.165, 0.1)], 16, (-0.7, 1.32, -0.68), "branco", (PI / 2, 0, 0))
    m.tubo([(-0.7, 1.32, -0.57), (-0.63, 1.42, -0.57)], 0.012, "preto", 5)
    m.torno([(0.1, 0), (0.24, 0.07), (0.25, 0.09)], 12, (-0.7, 1.52, -0.68), "aco")
    # Caixote de terra "gourmet" e cofrinho.
    m.caixa((0.6, 0.26, 0.45), (0.15, 1.1, -0.68), "madeira_clara", topo=(1.08, 1.08))
    for i in range(6):
        m.pedra(0.13, (-0.02 + 0.17 * (i % 3), 1.24, -0.77 + 0.17 * (i // 3)), "tronco", i, (1, 0.8, 1), 1, 0.12)
    m.bola(0.17, (0.82, 1.14, -0.65), "rosa", (1.2, 0.95, 0.95), 10, 6)
    m.cano(0.065, 0.06, 0.07, (0.82, 1.14, -0.47), "flor", (PI / 2, 0, 0), 9)
    for x in (0.74, 0.9):
        m.tubo([(x, 1.27, -0.6), (x * 1.0, 1.34, -0.58)], [0.045, 0.008], "rosa", 5)
        m.bola(0.018, (x + 0.0, 1.21, -0.505), "preto", lados=6, aneis=4)

    m = Modelo("bancada")
    m.caixa((2.4, 0.14, 0.95), (0, 0.92, -0.68), "madeira_clara", quina=0.05)
    for x in (-1.05, 1.05):
        for z in (-1.0, -0.36):
            m.caixa((0.15, 0.86, 0.15), (x, 0.43, z), "madeira")
    m.caixa((2.1, 0.09, 0.7), (0, 0.25, -0.68), "madeira")
    m.caixa((0.9, 0.3, 0.12), (0, 0.72, -0.27), "lona_azul")
    m.bola(0.045, (0, 0.72, -0.19), "ouro")
    # Painel com ferramentas penduradas.
    m.caixa((2.4, 1.15, 0.08), (0, 1.62, -1.12), "lona_azul")
    m.caixa((2.55, 0.1, 0.14), (0, 2.22, -1.12), "madeira_escura")
    m.tubo([(-0.85, 1.95, -1.03), (-0.85, 1.45, -1.03)], 0.028, "vermelho", 6)
    m.tubo([(-1.03, 1.97, -1.03), (-0.85, 2.0, -1.03), (-0.69, 1.97, -1.03)], [0.035, 0.055, 0.045], "aco_escuro", 6)
    m.torno([(0.1, 0), (0.1, 0.03)], 12, (-0.3, 1.93, -1.06), "aco", (PI / 2, 0, 0))
    m.tubo([(-0.3, 1.9, -1.02), (-0.3, 1.45, -1.02)], 0.03, "aco", 6)
    m.torno([(0.055, 0), (0.055, 0.05)], 8, (-0.3, 1.95, -1.055), "lona_azul", (PI / 2, 0, 0))
    m.chapa([(0, 0.13), (0.6, 0.05), (0.6, -0.02), (0, -0.13)], 0.02, (0.12, 1.75, -1.05), "aco", (0, 0, -0.1))
    m.tubo([(0.12, 1.86, -1.03), (0.0, 1.8, -1.03), (0.02, 1.64, -1.03), (0.13, 1.64, -1.03)], 0.03, "madeira_escura", 6)
    m.torno([(0.17, 0), (0.17, 0.05)], 14, (0.98, 1.72, -1.06), "amarelo", (PI / 2, 0, 0))
    m.torno([(0.075, 0), (0.075, 0.06)], 10, (0.98, 1.72, -1.06), "borracha", (PI / 2, 0, 0))
    m.caixa((1.75, 0.42, 0.08), (0, 2.5, -1.12), "madeira", (0, 0, 0.02))
    # Torno de bancada, latas e um copo de café.
    m.caixa((0.28, 0.13, 0.26), (0.85, 1.05, -0.6), "aco_escuro", topo=(0.8, 0.8))
    m.caixa((0.3, 0.15, 0.1), (0.85, 1.18, -0.68), "aco_escuro")
    m.caixa((0.3, 0.15, 0.1), (0.85, 1.18, -0.5), "aco_escuro")
    m.tubo([(0.85, 1.16, -0.45), (0.85, 1.16, -0.28)], 0.025, "aco", 6)
    m.tubo([(0.73, 1.16, -0.28), (0.97, 1.16, -0.28)], 0.017, "vermelho", 6)
    for x, c in ((-0.95, "verde"), (-0.72, "laranja")):
        m.torno([(0.09, 0), (0.09, 0.2), (0.097, 0.2), (0.097, 0.23)], 10, (x, 0.99, -0.85), [c, "aco", "aco"])
    m.torno([(0.05, 0), (0.06, 0.13)], 9, (-0.2, 0.99, -0.5), "branco")

    m = Modelo("estante")   # seis vagas, três por prateleira
    for x in (-1.45, 1.45):
        m.caixa((0.12, 2.35, 0.55), (x, 1.17, 0), "madeira", topo=(1, 1))
    m.caixa((2.9, 2.3, 0.06), (0, 1.17, -0.24), "madeira_escura")
    for y in (0.42, 1.36):
        m.caixa((2.85, 0.1, 0.58), (0, y, 0.0), "madeira_clara")
        for k in range(3):   # etiquetas
            m.caixa((0.62, 0.075, 0.03), (-0.95 + k * 0.95, y, 0.3), "ouro")
    for x in (-0.475, 0.475):
        for y in (0.9, 1.82):
            m.caixa((0.06, 0.85, 0.5), (x, y, 0), "madeira")
    m.caixa((3.2, 0.12, 0.72), (0, 2.38, 0), "madeira_escura", quina=0.07)
    m.chapa([(-1.2, 0), (1.2, 0), (1.05, 0.3), (0.5, 0.4), (0, 0.55), (-0.5, 0.4), (-1.05, 0.3)], 0.1, (0, 2.42, 0.1), "madeira")
    for x in (-1.3, 1.3):
        m.caixa((0.3, 0.36, 0.5), (x, 0.18, 0), "madeira_escura", topo=(0.8, 1))


def ceu_e_terra():
    m = Modelo("nuvem")
    for i, (x, y, z, r) in enumerate([(0, 0.6, 0, 1.5), (1.6, 0.25, 0.2, 1.1), (-1.7, 0.2, 0, 1.15), (2.8, -0.1, 0, 0.7), (-2.9, -0.1, 0.1, 0.75), (0.7, 1.2, -0.1, 1.0)]):
        m.bola(r, (x, y, z), "nuvem", (1.15, 0.8, 1), 14, 9)
    m = Modelo("monte")   # raio 1 na base, cresce com o que já foi vendido
    m.torno([(1.0, -0.05), (0.93, 0.12), (0.72, 0.36), (0.42, 0.62), (0.16, 0.76), (0.01, 0.78)], 14, mat="tronco")
    for i in range(11):
        a, d = i * 2.4, 0.3 + 0.055 * i
        m.pedra(0.13 + 0.03 * (i % 3), (math.cos(a) * d, 0.74 * (1 - d) + 0.02, math.sin(a) * d), "barrado" if i % 4 == 0 else "tronco", i, (1, 0.8, 1), 1, 0.12)
    m.tubo([(0.05, 0.6, 0), (0.08, 1.15, 0.02)], 0.02, "madeira_clara", 6)
    m.chapa([(0, 0), (0.36, 0.09), (0, 0.2)], 0.02, (0.08, 0.95, 0.02), "vermelho")


ceu_e_terra()
casa()
cerca()
muro()
arvore()
bananeira()
plantas()
varal()
tralha_do_quintal()
bancas()
