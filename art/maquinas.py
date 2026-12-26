"""Elevador, esteira e broca. As peças repetidas são módulos de 1 m que o jogo enfileira em x (ou z, na esteira)."""
from formas import *


def elevador():
    m = Modelo("cabine")   # 1,7 x 1,7 m, piso em y = 0
    m.caixa((1.7, 0.14, 1.7), (0, -0.07, 0), "ferro_velho", quina=0.1)
    for i in range(6):
        m.caixa((0.2, 0.03, 1.5), (-0.65 + i * 0.26, 0.012, 0), "madeira" if i % 2 else "madeira_clara")
    for x in (-1, 1):
        for z in (-1, 1):
            m.tubo([(x * 0.76, 0, z * 0.76), (x * 0.79, 1.05, z * 0.79), (x * 0.74, 2.1, z * 0.74)], 0.055, "laranja", 7)
        for y in (0.5, 0.95):
            m.tubo([(x * 0.78, y, -0.76), (x * 0.8, y, 0), (x * 0.78, y, 0.76)], 0.032, "amarelo", 6)
        for k in range(3):   # faixa de perigo no rodapé
            m.caixa((0.05, 0.16, 0.24), (x * 0.83, 0.02, -0.5 + k * 0.5), "amarelo")
            m.caixa((0.052, 0.16, 0.14), (x * 0.83, 0.02, -0.28 + k * 0.5), "borracha")
    m.torno([(1.2, 2.06), (1.2, 2.15), (0.75, 2.36), (0.2, 2.46)], 4, mat="laranja", fase=PI / 4)
    m.torno([(0.13, 2.44), (0.15, 2.52), (0.08, 2.62)], 8, mat="ferro_velho")
    m.torno([(0.1, 1.9), (0.13, 1.82), (0.09, 1.72), (0.02, 1.7)], 8, mat="luz")
    m.torno([(0.05, 2.06), (0.16, 1.9)], 8, mat="ferro_velho")
    m.caixa((0.16, 0.24, 0.08), (-0.66, 1.25, 0.74), "aco", quina=0.02)
    m.bola(0.04, (-0.66, 1.3, 0.79), "luz_verde", lados=8)
    m.bola(0.04, (-0.66, 1.19, 0.79), "vermelho", lados=8)

    m = Modelo("passarela")   # 1 m em x, 1,5 m de largura
    m.caixa((1.0, 0.1, 1.5), (0, 0.05, 0), "ferro_velho")
    for i in range(3):
        m.caixa((0.29, 0.05, 1.42), (-0.333 + i * 0.333, 0.105, 0), "madeira_clara" if i % 2 else "madeira")
    for z in (-0.75, 0.75):
        m.caixa((1.0, 0.2, 0.12), (0, 0.02, z), "laranja")
        m.tubo([(-0.5, -0.05, z), (0, -0.28, z * 0.92), (0.5, -0.05, z)], 0.035, "laranja", 6)

    m = Modelo("viga")   # treliça de 1 m em x, centrada
    for y in (-0.12, 0.12):
        for z in (-0.11, 0.11):
            m.caixa((1.0, 0.06, 0.06), (0, y, z), "laranja")
    for z in (-0.11, 0.11):
        m.tubo([(-0.5, -0.12, z), (0, 0.12, z), (0.5, -0.12, z)], 0.022, "amarelo", 5)

    m = Modelo("torre")   # apoiada no gramado, com o guincho
    for z in (-1, 1):
        m.caixa((0.55, 0.14, 0.42), (0, 0.07, z * 0.92), "cimento", quina=0.06)
        m.tubo([(0, 0.05, z * 0.95), (0, 3.05, z * 0.62)], 0.09, "laranja", 7)
        for k in range(2):
            m.bola(0.035, (-0.17 + k * 0.34, 0.15, z * 0.92), "aco_escuro", lados=6, aneis=3)
    for y in (0.95, 1.9):
        w = 0.95 - 0.33 * y / 3
        m.tubo([(0, y, -w), (0, y + 0.8, w * 0.9)], 0.04, "amarelo", 6)
    m.caixa((0.2, 0.2, 1.6), (0, 3.1, 0), "laranja", quina=0.03)
    # Motor e tambor.
    m.caixa((0.6, 0.45, 0.5), (0.05, 3.42, 0.0), "vermelho", quina=0.08)
    m.torno([(0.1, 0), (0.12, 0.05), (0.09, 0.32)], 8, (0.18, 3.62, 0.1), "aco_escuro")
    m.torno([(0.24, -0.2), (0.24, -0.16), (0.15, -0.15), (0.15, 0.15), (0.24, 0.16), (0.24, 0.2)], 12, (-0.42, 3.4, 0), ["aco", "aco", "borracha", "aco", "aco"], (PI / 2, 0, 0))

    m = Modelo("roldana")
    m.torno([(0.26, -0.09), (0.26, -0.05), (0.18, -0.03), (0.18, 0.03), (0.26, 0.05), (0.26, 0.09)], 14, mat=["amarelo", "amarelo", "borracha", "amarelo", "amarelo"], rot=(PI / 2, 0, 0))
    m.cano(0.05, 0.05, 0.36, (0, 0, 0), "aco_escuro", (PI / 2, 0, 0), 8)
    for z in (-0.15, 0.15):
        m.caixa((0.12, 0.4, 0.05), (0, 0.13, z), "ferro_velho", quina=0.015)

    m = Modelo("carga")
    for i, (x, y, z, r) in enumerate([(0, 0.25, 0, 0.42), (0.35, 0.16, 0.2, 0.28), (-0.33, 0.17, 0.15, 0.3), (0.1, 0.15, -0.36, 0.3), (0.05, 0.55, 0.05, 0.25)]):
        m.pedra(r, (x, y, z), "tronco", i, (1, 0.8, 1), 1, 0.13)


def esteira():
    m = Modelo("esteira")   # 1 m em z, topo da borracha em y = 0
    m.caixa((0.62, 0.08, 1.0), (0, -0.04, 0), "borracha")
    for x in (-0.36, 0.36):
        m.caixa((0.09, 0.2, 1.0), (x, -0.02, 0), "amarelo", quina=0.0)
        m.caixa((0.1, 0.06, 1.0), (x, 0.09, 0), "laranja")
        for z in (-0.25, 0.25):
            m.bola(0.045, (x * 1.12, -0.02, z), "ferro_velho", lados=8, aneis=4)

    m = Modelo("pe_esteira")   # do chão até 0,75 m
    for x in (-1, 1):
        m.tubo([(x * 0.4, 0.03, 0), (x * 0.3, 0.68, 0)], 0.045, "laranja", 7)
        m.caixa((0.2, 0.06, 0.26), (x * 0.4, 0.03, 0), "ferro_velho", quina=0.04)
    m.tubo([(-0.36, 0.3, 0), (0.36, 0.3, 0)], 0.03, "amarelo", 6)
    m.cano(0.1, 0.1, 0.6, (0, 0.6, 0), "aco", (0, 0, PI / 2), 10)

    m = Modelo("torrao")
    m.pedra(0.2, (0, 0.13, 0), "tronco", 5, (1, 0.8, 1), 1, 0.16)


def broca():
    m = Modelo("broca")   # invocada: olhos de farol e chaminé
    m.caixa((1.25, 0.75, 1.15), (0, 1.55, 0), "amarelo", topo=(0.9, 0.9), quina=0.16)
    m.caixa((1.32, 0.13, 1.22), (0, 1.2, 0), "borracha", quina=0.17)
    m.torno([(0.5, 1.92), (0.75, 2.3), (0.8, 2.34), (0.72, 2.34), (0.45, 1.98)], 10, mat=["ferro_velho", "laranja", "ferro_velho", "ferro_velho"])
    for s in (-1, 1):
        m.torno([(0.17, 0), (0.17, 0.12), (0.135, 0.14)], 12, (s * 0.27, 1.64, 0.52), ["ferro_velho", "luz"], (PI / 2, 0, 0))
        m.caixa((0.34, 0.07, 0.14), (s * 0.27, 1.85, 0.62), "borracha", (0, 0, s * 0.35))
    for k in range(5):   # grade do motor: uma boca cheia de dentes
        m.caixa((0.09, 0.15, 0.05), (-0.24 + k * 0.12, 1.36, 0.585), "branco" if k % 2 else "ferro_velho")
    m.tubo([(0.45, 1.8, -0.35), (0.62, 2.1, -0.42), (0.62, 2.75, -0.42)], [0.08, 0.08, 0.1], "aco_escuro", 8)
    m.caixa((0.22, 0.03, 0.22), (0.64, 2.8, -0.48), "aco_escuro", (0.5, 0, 0))
    for i in range(4):
        a = i * PI / 2 + PI / 4
        c, s = math.cos(a), math.sin(a)
        m.tubo([(c * 0.62, 1.45, s * 0.62), (c * 1.02, 1.1, s * 1.02), (c * 1.02, 0.12, s * 1.02)], [0.085, 0.085, 0.07], "laranja", 7)
        m.torno([(0.2, 0), (0.17, 0.08), (0.08, 0.16)], 9, (c * 1.02, 0, s * 1.02), "ferro_velho")
        m.tubo([(c * 0.98, 0.75, s * 0.98), (c * 0.6, 1.2, s * 0.6)], 0.045, "aco", 6)
    m.torno([(0.24, 0.95), (0.3, 1.02), (0.3, 1.18)], 10, mat="ferro_velho")
    # Parafuso gigante, que gira.
    m.parte("helice", (0, 0, 0))
    m.torno([(0.02, -0.12), (0.12, 0.12), (0.17, 1.05)], 10, mat="aco_escuro")
    v, f = [], []
    n = 44
    for i in range(n + 1):
        t = i / n
        a = t * 4 * 2 * PI
        r = 0.16 + 0.44 * t ** 0.75
        y = -0.02 + t * 0.98
        for q, dy in ((0.06, 0), (r, -0.02), (r, 0.045), (0.06, 0.06)):
            v.append((math.cos(a) * q, y + dy, math.sin(a) * q))
    for i in range(n):
        for k in range(4):
            j = (k + 1) % 4
            f.append([i * 4 + k, i * 4 + j, i * 4 + 4 + j, i * 4 + 4 + k])
    m.malha(v, f + [[0, 1, 2, 3], [n * 4 + k for k in range(4)]], ["aco", "fio", "aco", "aco"])


elevador()
esteira()
broca()
