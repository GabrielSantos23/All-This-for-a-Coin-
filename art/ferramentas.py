"""Mãos e ferramentas, no espaço da câmera: -z é a frente. Cada .glb já traz as mãos segurando o cabo."""
from formas import *


def mao(m, at, cotovelo, r, eixo="z", esquerda=False, inclina=0.0, relogio=False):
    """Mão fechada num cabo de raio `r`. O cabo corre em z (ou em x, com eixo="x")."""
    e = -1.0 if esquerda else 1.0
    if eixo == "z":
        base = Matrix(((e, 0, 0, 0), (0, 1, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1)))
    else:   # punho para trás, polegar para o centro
        base = Matrix(((0, 0, e, 0), (0, 1, 0, 0), (1, 0, 0, 0), (0, 0, 0, 1)))
    antes = m.quadro
    m.quadro = Matrix.Translation(at) @ base @ Matrix.Rotation(inclina, 4, "Z")
    R = r + 0.015
    pulso = Vector((0.098, 0.002, 0.012))
    # Mão de desenho: três dedos gordos e um polegar.
    for i in range(3):
        z = -0.034 + i * 0.0335
        g = (0.0178, 0.0186, 0.0168)[i]
        fim = (312, 318, 300)[i]
        pts, raios = [], []
        for k, a in enumerate([70, 108, 150, 190, 230, 272, fim]):
            t = math.radians(a)
            q = R + (0.007 if k == 1 else 0.002 if k in (0, 3) else 0.0)
            pts.append((math.cos(t) * q, math.sin(t) * q, z))
            raios.append(g * (0.95, 1.1, 1.0, 1.05, 1.0, 0.95, 0.66)[k])
        m.tubo(pts, raios, "pele", 9)
    # Costas da mão, fofas, do pulso até os nós dos dedos.
    v, f = [], []
    nos = Vector((0.004, R + 0.003, 0))
    d = (pulso - nos).normalized()
    n = Vector((-d.y, d.x, 0))
    cortes = ((-0.06, 0.036, 0.01), (0.08, 0.05, 0.019), (0.4, 0.052, 0.025), (0.75, 0.042, 0.026), (1.0, 0.031, 0.026), (1.1, 0.026, 0.02))
    for t, meia, alto in cortes:
        c = nos.lerp(pulso, t) + Vector((0, 0.009 * math.sin(max(t, 0) * PI), 0))
        for k in range(10):
            a = k * PI / 5
            z = math.copysign(abs(math.cos(a)) ** 0.75, math.cos(a))
            v.append(c + n * math.sin(a) * alto + Vector((0, 0, z * meia)))
    for k in range(len(cortes) - 1):
        for i in range(10):
            j = (i + 1) % 10
            f.append([k * 10 + i, k * 10 + j, k * 10 + 10 + j, k * 10 + 10 + i])
    m.malha(v, f + [list(range(10)), list(range(len(v) - 10, len(v)))], "pele")
    # Polegar deitado no cabo, apontando para a frente.
    m.tubo([(0.07, -0.004, -0.012), (0.051, 0.0, -0.048), (0.034, 0.008, -0.075), (R * 0.95, 0.014, -0.098), (R * 0.85, 0.015, -0.119), (R * 0.8, 0.014, -0.128)], [0.022, 0.0215, 0.0185, 0.019, 0.015, 0.006], "pele", 9)
    p = m.quadro @ pulso
    m.quadro = antes
    alvo = Vector(at) + Vector(cotovelo)
    d = alvo - p
    m.tubo([p - d * 0.03, p + d * 0.1, p + d * 0.3], [0.029, 0.031, 0.036], "pele", 10)
    if relogio:
        c = p + d * 0.1
        m.tubo([c - d.normalized() * 0.011, c + d.normalized() * 0.011], [0.036, 0.036], "vermelho", 10)
        m.tubo([c + Vector((0, 0.03, 0)), c + Vector((0, 0.046, 0.0))], [0.029, 0.026], "ouro", 12, cima=(0, 0, 1))
    if relogio:
        m.tubo([c + Vector((0, 0.0455, 0)), c + Vector((0, 0.048, 0))], 0.021, "punho", 12, cima=(0, 0, 1))
        m.tubo([c + Vector((0, 0.049, 0)), c + Vector((0.002, 0.049, -0.015))], 0.0025, "preto", 5)
    m.tubo([p + d * 0.21, p + d * 0.225, p + d * 0.31, p + d * 0.325], [0.047, 0.056, 0.058, 0.05], "punho", 10)
    m.tubo([p + d * 0.31, p + d * 0.45, p + d * 0.6, p + d * 1.05], [0.05, 0.057, 0.055, 0.068], "manga", 10)


def colher():
    m = Modelo("colher")
    # Cabo com a curva de colher de sopa e um enfeite na ponta.
    m.tubo([(-0.01, 0.004, 0.05), (-0.01, 0.006, 0.0), (-0.01, 0.012, -0.09), (-0.01, 0.018, -0.16), (-0.01, 0.01, -0.205)], [0.018, 0.014, 0.011, 0.01, 0.014], "aco", 8, (1, 0.5))
    m.bola(0.021, (-0.01, 0.004, 0.056), "ouro", (1.1, 0.5, 1.3), 7, 4)

    def concha(u, v):
        a, t = u * 2 * PI, 1 - v * 0.98
        x = math.cos(a) * 0.05 * t * (1.0 - 0.18 * math.sin(a))
        return (-0.01 + x, 0.012 - 0.024 * (1 - t * t), -0.262 + math.sin(a) * 0.066 * t)
    m.grade(concha, 14, 4, 0.006, "aco")
    mao(m, (-0.01, 0.006, 0.0), (0.13, -0.2, 0.34), 0.011)


def pa():
    m = Modelo("pa")
    x = -0.02
    m.tubo([(x, 0, 0.215), (x, 0, 0.0), (x, 0.003, -0.25), (x, 0, -0.42)], [0.0185, 0.0185, 0.0205, 0.0225], "madeira", 8)
    # Punho em D, com pega de madeira.
    for s in (-1, 1):
        m.tubo([(x, 0, 0.2), (x + s * 0.032, 0, 0.225), (x + s * 0.05, 0, 0.262), (x + s * 0.05, 0, 0.297)], 0.0085, "vermelho", 6)
    m.cano(0.0135, 0.0135, 0.115, (x, 0, 0.297), "madeira_escura", (0, 0, PI / 2), 7)
    m.torno([(0.028, 0), (0.032, 0.02), (0.03, 0.13), (0.025, 0.15)], 8, (x, 0, -0.36), ["aco_escuro"], (-PI / 2, 0, 0))
    for z in (-0.4, -0.46):
        m.bola(0.0065, (x, 0.024, z), "fio", (1, 0.6, 1), 6, 3)

    def lamina(u, v):
        s = u * 2 - 1
        meia = (0.1, 0.132, 0.134, 0.129, 0.118, 0.092, 0.04)[round(v * 6)]
        z = -0.475 - v * 0.27
        if round(v * 6) == 0:
            z -= abs(s) * 0.012
        return (x + s * meia, -0.006 + 0.014 * s * s * (1 - v) - 0.012 * math.sin(v * PI) + v * 0.095, z)
    m.grade(lamina, 6, 6, 0.012, "aco")
    # Fio gasto e brilhante na ponta, nervura no meio.
    beira = [(0, 4 / 6), (0, 5 / 6), (0, 1), (1 / 6, 1), (1 / 2, 1), (5 / 6, 1), (1, 1), (1, 5 / 6), (1, 4 / 6)]
    m.tubo([Vector(lamina(*q)) + Vector((0, 0.006, 0)) for q in beira], 0.0095, "fio", 6)
    m.tubo([(x, 0.004, -0.46), (x, 0.016, -0.54), (x, 0.034, -0.63)], [0.018, 0.012, 0.003], "aco_escuro", 6, (1, 0.7))
    for s in (-1, 1):
        m.caixa((0.052, 0.009, 0.018), (x + s * 0.05, 0.012, -0.482), "aco_escuro", (0, s * -0.12, s * 0.2))
    mao(m, (x, 0, 0.13), (0.17, -0.22, 0.32), 0.0165, inclina=0.12)
    mao(m, (x, 0.001, -0.2), (-0.31, -0.3, 0.42), 0.0175, esquerda=True, inclina=0.12, relogio=True)


def picareta():
    m = Modelo("picareta")
    x = -0.02
    m.tubo([(x, 0, 0.25), (x, 0, 0.2), (x, 0, -0.05), (x, 0.002, -0.35), (x, 0, -0.56)], [0.027, 0.021, 0.0195, 0.021, 0.026], "madeira_escura", 8, (0.9, 1.15))
    for z in (0.19, 0.172, 0.154):   # fita no cabo
        m.cano(0.0232, 0.0232, 0.011, (x, 0, z), "lona_vermelha", (PI / 2, 0, 0), 8)
    m.caixa((0.084, 0.11, 0.1), (x, 0, -0.5), "ferro_velho", quina=0.014)
    m.caixa((0.034, 0.05, 0.02), (x, 0, -0.556), "madeira_clara")
    # Bico curvo para baixo, enxó larga para cima.
    curva = lambda s: [(x, s * 0.03, -0.505), (x, s * 0.1, -0.502), (x, s * 0.17, -0.483), (x, s * 0.235, -0.449), (x, s * 0.29, -0.402)]
    m.tubo(curva(-1), [0.046, 0.043, 0.036, 0.025, 0.005], "aco_escuro", 4, (0.85, 1.0), (0, 0, -1))
    m.tubo(curva(-1)[3:], [0.0262, 0.006], "fio", 4, (0.85, 1.0), (0, 0, -1))
    m.tubo(curva(1)[:4], [0.046, 0.042, 0.036, 0.028], "aco_escuro", 4, (0.95, 0.95), (0, 0, -1))
    m.tubo(curva(1)[3:], [0.029, 0.018], "aco_escuro", 4, (2.0, 0.9), (0, 0, -1))
    m.tubo([curva(1)[4], (x, 0.312, -0.38)], [0.0188, 0.01], "fio", 4, (3.1, 0.5), (0, 0, -1))
    mao(m, (x, 0, 0.1), (0.17, -0.22, 0.34), 0.0205, inclina=0.12)
    mao(m, (x, 0.001, -0.2), (-0.31, -0.3, 0.42), 0.0205, esquerda=True, inclina=0.12, relogio=True)


def britadeira():
    m = Modelo("britadeira")
    t = PI / 2 - 0.25
    q = Matrix.Rotation(t, 4, "X")   # y local aponta para trás e para cima; o ponteiro desce por -y
    m.quadro = q
    m.torno([(0.05, 0.19), (0.072, 0.17), (0.078, 0.1), (0.07, 0.06), (0.084, 0.04), (0.088, -0.09), (0.07, -0.13)], 10, mat=["ferro_velho", "ferro_velho", "ferro_velho", "amarelo", "amarelo", "amarelo"])
    for i in range(5):   # aletas do motor
        m.cano(0.09, 0.09, 0.007, (0, 0.062 + i * 0.021, 0), "aco_escuro", lados=10)
    m.torno([(0.066, -0.13), (0.06, -0.2), (0.046, -0.225), (0.05, -0.25), (0.05, -0.285), (0.03, -0.3)], 9, mat=["ferro_velho", "aco_escuro", "borracha", "borracha", "borracha"])
    # Ponteiro sextavado com a ponta gasta.
    m.torno([(0.024, -0.29), (0.024, -0.47), (0.028, -0.5), (0.02, -0.58)], 6, mat="aco_escuro")
    m.torno([(0.0205, -0.575), (0.004, -0.64)], 6, mat="fio")
    # Faixas de perigo na barriga amarela.
    for i in range(10):
        a = (i + 0.5) * 2 * PI / 10
        if i % 2:
            m.caixa((0.026, 0.09, 0.006), (math.cos(a) * 0.0835, -0.03, math.sin(a) * 0.0835), "borracha", (0, PI / 2 - a, 0.5))
    # Travessa, amortecedor e punhos.
    m.torno([(0.04, 0.19), (0.036, 0.205), (0.04, 0.22), (0.034, 0.235)], 8, mat="borracha")
    m.quadro = Matrix.Identity(4)
    topo = q @ Vector((0, 0.235, 0))
    m.caixa((0.15, 0.045, 0.055), topo, "amarelo", quina=0.012)
    m.cano(0.0165, 0.0165, 0.47, topo, "ferro_velho", (0, 0, PI / 2), 7)
    for s in (-1, 1):
        m.cano(0.0205, 0.0205, 0.13, topo + Vector((s * 0.175, 0, 0)), "borracha", (0, 0, PI / 2), 8)
        m.cano(0.025, 0.025, 0.01, topo + Vector((s * 0.24, 0, 0)), "vermelho", (0, 0, PI / 2), 8)
    m.caixa((0.012, 0.012, 0.085), topo + Vector((0.13, 0.03, -0.012)), "vermelho", (0.2, 0, 0))   # gatilho
    # Escapamento e mangueira de ar.
    m.quadro = q
    m.tubo([(0.07, 0.03, 0.02), (0.115, 0.03, 0.02), (0.12, 0.09, 0.02), (0.12, 0.15, 0.02)], [0.016, 0.016, 0.018, 0.021], "aco_escuro", 7)
    m.quadro = Matrix.Identity(4)
    m.tubo([topo + Vector(p) for p in ((-0.03, 0.01, 0.02), (-0.04, 0.0, 0.1), (-0.09, -0.08, 0.2), (-0.12, -0.25, 0.3), (-0.12, -0.45, 0.42))], 0.0145, "borracha", 7)
    for s in (-1, 1):
        mao(m, topo + Vector((s * 0.175, 0, 0)), (s * 0.19, -0.21, 0.36), 0.0205, "x", s < 0, relogio=s < 0)


colher()
pa()
picareta()
britadeira()
