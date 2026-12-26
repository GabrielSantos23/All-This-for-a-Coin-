"""A porta gigante do fundo e o abismo de magma atrás dela. A origem é a soleira; -z entra no abismo."""
from formas import *

VAO, ALTO = 3.0, 6.6   # meia largura e altura da passagem


def porta():
    m = Modelo("porta")
    m.quina = 40
    # Batente: pilares, verga e degraus de ladrilho, com cantos chanfrados e faixas de ouro.
    for s in (-1, 1):
        x = s * (VAO + 0.62)
        m.varre([(x, -0.6, 0), (x, ALTO + 0.1, 0)], [(1.24, 2.2, 0.16)] * 2, "ladrilho", "calcario", (1, 0, 0))
        for y in (0.45, 2.2, 3.95, 5.7):
            m.varre([(x, y - 0.13, 0), (x, y + 0.13, 0)], [(1.36, 2.32, 0.18)] * 2, "ouro", "ouro", (1, 0, 0))
        for y in (1.32, 3.07, 4.82):   # caras de pedra nos painéis
            m.caixa((0.62, 0.8, 0.12), (x, y, 1.13), "calcario2", quina=0.04)
            for e in (-1, 1):
                m.caixa((0.14, 0.14, 0.06), (x + e * 0.15, y + 0.14, 1.2), "preto", quina=0.02)
            m.caixa((0.3, 0.08, 0.06), (x, y - 0.2, 1.2), "preto", quina=0.02)
    m.varre([(-VAO - 1.5, ALTO + 0.55, 0), (VAO + 1.5, ALTO + 0.55, 0)], [(2.5, 1.0, 0.18)] * 2, "ladrilho", "calcario", (0, 0, 1))
    m.varre([(-VAO - 1.6, ALTO + 1.12, 0), (VAO + 1.6, ALTO + 1.12, 0)], [(2.7, 0.26, 0.08)] * 2, "ouro", "ouro", (0, 0, 1))
    # Moeda esculpida na verga: quem fez a porta já esperava.
    m.torno([(0.62, 0), (0.62, 0.14), (0.52, 0.18)], 22, (0, ALTO + 0.56, 1.2), "ouro", (PI / 2, 0, 0))
    m.torno([(0.46, 0.17), (0.46, 0.2)], 22, (0, ALTO + 0.56, 1.2), "calcario", (PI / 2, 0, 0))
    m.caixa((0.14, 0.52, 0.06), (0, ALTO + 0.56, 1.42), "ouro", quina=0.02)
    m.caixa((2 * VAO + 0.1, 0.5, 2.2), (0, -0.24, 0), "calcario", quina=0.05)
    # Folhas: tábuas de madeira grossa, cintas de ferro, rebites e uma argola.
    for s, nome in ((-1, "folha_e"), (1, "folha_d")):
        m.parte(nome, (s * VAO, 0, -0.1))
        for i in range(4):
            w = VAO / 4
            m.varre([(s * w * (i + 0.5), 0.03, -0.1), (s * w * (i + 0.5), ALTO - 0.03, -0.1)], [(w - 0.02, 0.42, 0.06)] * 2, ("madeira_escura", "madeira")[i % 2], "tronco", (1, 0, 0))
        for y in (0.7, 3.3, 5.9):
            m.varre([(s * 0.06, y, -0.1), (s * (VAO - 0.03), y, -0.1)], [(0.56, 0.42, 0.06)] * 2, "ferro_velho", "aco_escuro", (0, 0, 1))
            for i in range(5):
                m.bola(0.09, (s * (0.35 + i * 0.58), y, 0.18), "ouro", (1, 1, 0.6), 10, 6)
        m.bola(0.2, (s * 0.62, 2.5, 0.14), "ouro", (1, 1, 0.6), 14, 8)
        m.tubo([(s * 0.62 + math.sin(a) * 0.42, 2.12 - math.cos(a) * 0.42, 0.27) for a in [k * PI / 9 for k in range(19)]], 0.065, "ouro", 10)
    m.parte("folha_d")   # portinha do gato, na folha gigante
    m.caixa((0.62, 0.66, 0.08), (1.5, 0.36, 0.14), "calcario2", quina=0.03)
    m.caixa((0.48, 0.54, 0.1), (1.5, 0.32, 0.16), "porta", quina=0.03)
    # Chinelos do dono da casa e um capacho.
    m.parte("porta")
    for s in (-1, 1):
        sola = [(math.cos(a) * 0.36 * (1.0 + 0.12 * math.sin(a)), math.sin(a) * 0.85) for a in [k * PI / 10 for k in range(20)]]
        cx = 4.6 + s * 0.42
        m.chapa(sola, 0.16, (cx, 0.09, 2.3), "azul", (PI / 2, 0, s * 0.08), "branco")
        for e in (-1, 1):
            m.tubo([(cx + e * 0.33, 0.14, 2.45), (cx + e * 0.2, 0.42, 2.15), (cx, 0.16, 1.82)], 0.055, "amarelo", 8)
    m.caixa((3.4, 0.07, 1.3), (0, 0.035, 2.0), "palha", quina=0.06)
    m.caixa((3.0, 0.02, 0.9), (0, 0.075, 2.0), "lona_vermelha", quina=0.05)


def abismo():
    m = Modelo("abismo")
    m.quina = 30
    rng = random.Random(4)
    N, H = 26, 13
    cx, cz, R = 0.0, -14.0, 13.4
    v, f, mats = [], [], []
    for j in range(H + 1):
        y = -15 + j * 2.35
        abre = 1.0 if y < 8 else max(1.0 - ((y - 8) / 9.0) ** 2, 0.05)
        for i in range(N):
            a = 2 * PI * (i + 0.5) / N
            r = R * abre * rng.uniform(0.86, 1.0)
            z = min(cz + math.cos(a) * r, -1.05)
            v.append((cx + math.sin(a) * r, y + rng.uniform(-0.4, 0.4), z))
    for j in range(H):
        for i in range(N):
            k = (i + 1) % N
            q = [j * N + i, j * N + k, (j + 1) * N + k, (j + 1) * N + i]
            meio = sum((Vector(v[n]) for n in q), Vector()) / 4
            if abs(meio.x) < 4.6 and meio.z > -3.0 and -1.5 < meio.y < 8.6:   # aqui fica a porta
                continue
            f.append(q)
            mats.append("basalto" if (i * 7 + j * 5) % 3 else "basalto2")
    m.malha(v, f, mats)
    # Beirada onde a moeda hesita, com lascas penduradas.
    m.caixa((10.4, 1.6, 4.4), (0, -0.8, -3.1), "basalto2", topo=(1, 1), quina=0.5)
    for i in range(9):
        m.pedra(rng.uniform(0.4, 0.8), (-4.6 + i * 1.15, -0.75 - rng.random() * 0.5, -5.2), ["basalto", "basalto2"], i, (1, 1.2, 0.7))
    # Colunas de basalto saindo do magma.
    for x, z, y, r in ((-7, -12, -4, 1.6), (6.5, -15, -2.5, 1.9), (-3, -20, 0, 1.5), (3, -11, -7, 1.2), (9, -9, -6, 1.3), (-9.5, -18, 1.5, 1.4), (1, -24, -3, 2.0)):
        m.torno([(r * 1.25, -14), (r, -8), (r * 0.92, y - 0.4), (r * 0.7, y)], 6, (x, 0, z), ["basalto", "basalto", "basalto2"], fase=x)
    # Estalactites e quedas de lava.
    for i in range(12):
        a, r = rng.random() * 2 * PI, rng.uniform(2, 8)
        h = rng.uniform(2, 5)
        m.torno([(0.1, -h), (0.45, -h * 0.5), (1.0, 0)], 6, (math.sin(a) * r, 12.5, cz + math.cos(a) * r), "basalto")
    for a, w in ((2.5, 1.0), (3.5, 1.5), (4.3, 0.8)):
        x, z = math.sin(a) * 11.2, cz + math.cos(a) * 11.2
        m.tubo([(x * 1.04, 6.5, z + 0.3), (x, 5.2, z), (x * 0.98, 0, z), (x * 0.97, -6, z), (x * 0.94, -12, z)], [w * 0.5, w * 0.8, w * 0.7, w * 0.8, w * 1.3], "magma", 8, (1, 0.4), (math.sin(a), 0, math.cos(a)))


porta()
abismo()
