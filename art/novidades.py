"""Eventos do buraco, encomendas, desafios em grupo e a casa por dentro."""
from formas import *


def buraco():
    m = Modelo("pepita")   # veio de ouro na parede: sai em +z, fundo em z = 0
    m.pedra(0.5, (0, 0, -0.1), ["rocha", "pedra"], 4, (1.25, 1, 0.5), 2, 0.12)
    for i, (x, y, r, g) in enumerate(((0, 0.05, 0.3, 0), (-0.32, 0.18, 0.2, 0.5), (0.34, -0.12, 0.22, -0.5), (-0.14, -0.3, 0.18, 0.3), (0.2, 0.32, 0.17, -0.3))):
        m.pedra(r, (x, y, 0.16), "pepita", 10 + i, (1, 0.8, 1), 1, 0.14, (0.3, g, g))
    m = Modelo("pedregulho")   # 2 m; duas mãos pintadas mostram onde bater
    m.pedra(1.05, (0, 0.95, 0), ["pedra", "pedra", "rocha"], 7, (1, 0.95, 0.95), 2, 0.09)
    for lado in (-1, 1):
        g = lugar((0, 1.0, 0), (0, lado * 0.42, 0))
        velho, m.quadro = m.quadro, g
        m.chapa([(math.cos(k * 2 * PI / 14) * 0.17, math.sin(k * 2 * PI / 14) * 0.18) for k in range(14)], 0.14, (0, 0, 1.0), "amarelo")
        for k in range(4):
            m.chapa([(-0.035, 0), (0.035, 0), (0.035, 0.2), (0, 0.235), (-0.035, 0.2)], 0.14, ((k - 1.5) * 0.088, 0.13, 1.0), "amarelo", (0, 0, -(k - 1.5) * 0.14))
        m.chapa([(-0.035, 0), (0.035, 0), (0.035, 0.15), (0, 0.18), (-0.035, 0.15)], 0.14, (lado * -0.14, -0.03, 1.0), "amarelo", (0, 0, lado * 1.0))
        m.quadro = velho


def quintal():
    m = Modelo("mural")   # três papéis presos com tachinha; frente em +z
    for x in (-1.45, 1.45):
        m.caixa((0.14, 2.35, 0.14), (x, 1.17, 0), "madeira", quina=0.02)
        m.bola(0.09, (x, 2.38, 0), "ouro", lados=12, aneis=7)
    m.caixa((2.8, 1.35, 0.08), (0, 1.45, 0), "cortica")
    for y in (0.75, 2.15):
        m.caixa((2.9, 0.1, 0.14), (0, y, 0), "madeira_clara")
    m.chapa([(-1.75, 0), (1.75, 0), (0, 0.42)], 0.55, (0, 2.32, 0), "telha")
    for i, cor in enumerate(("papel", "papel2", "papel3")):
        m.caixa((0.76, 0.98, 0.02), ((i - 1) * 0.9, 1.44, 0.055), cor, (0, 0, (0.04, -0.03, 0.05)[i]))
        m.bola(0.035, ((i - 1) * 0.9, 1.87, 0.08), ("vermelho", "azul", "verde")[i], lados=10, aneis=6)
    m = Modelo("largada")   # relógio de corrida num tripé, com bandeira quadriculada
    for k in range(3):
        a = k * 2 * PI / 3
        m.tubo([(0, 1.15, 0), (math.sin(a) * 0.42, 0.02, math.cos(a) * 0.42)], [0.035, 0.045], "madeira", 8)
    m.torno([(0.38, -0.08), (0.42, -0.05), (0.42, 0.05), (0.38, 0.08)], 26, (0, 1.4, 0), "vermelho", (PI / 2, 0, 0))
    m.torno([(0.34, 0), (0.34, 0.03)], 26, (0, 1.4, 0.075), "olho", (PI / 2, 0, 0))
    for k in range(12):
        a = k * PI / 6
        m.caixa((0.02, 0.06, 0.02), (math.sin(a) * 0.29, 1.4 + math.cos(a) * 0.29, 0.11), "tinta", (0, 0, -a))
    m.torno([(0.05, 0), (0.05, 0.1), (0.075, 0.1), (0.075, 0.16)], 14, (0, 1.8, 0), "aco")
    m.parte("ponteiro", (0, 1.4, 0.12))
    m.chapa([(-0.025, -0.06), (0.025, -0.06), (0.008, 0.26), (-0.008, 0.26)], 0.02, (0, 1.4, 0.12), "vermelho")
    m.bola(0.035, (0, 1.4, 0.125), "tinta", lados=12, aneis=7)
    m.parte("largada")
    m.tubo([(0.5, 0, -0.1), (0.5, 2.3, -0.1)], 0.028, "madeira_clara", 8)
    for i in range(6):
        for j in range(4):
            m.caixa((0.13, 0.13, 0.025), (0.59 + i * 0.13, 2.2 - j * 0.13, -0.1 + 0.05 * math.sin(i * 1.1)), "tinta" if (i + j) % 2 else "olho")


def casa():
    m = Modelo("sofa")   # 2,3 m, frente em +z
    m.caixa((2.3, 0.32, 0.9), (0, 0.28, 0), "estofado", quina=0.06)
    m.caixa((2.2, 0.62, 0.26), (0, 0.74, -0.33), "estofado", (-0.12, 0, 0), quina=0.06)
    for s in (-1, 1):
        m.torno([(0.02, -0.46), (0.14, -0.44), (0.16, -0.4), (0.16, 0.4), (0.14, 0.44), (0.02, 0.46)], 16, (s * 1.12, 0.62, 0.0), "estofado2", (PI / 2, 0, 0))
        m.caixa((0.24, 0.42, 0.86), (s * 1.12, 0.36, 0), "estofado2")
        m.caixa((0.98, 0.17, 0.72), (s * 0.5, 0.5, 0.08), "estofado2", quina=0.05)
        m.caixa((0.42, 0.38, 0.13), (s * 0.78, 0.76, 0.0), "flor2" if s > 0 else "flamingo", (-0.3, 0, s * 0.25), quina=0.05)
        for z in (-0.35, 0.35):
            m.cano(0.035, 0.05, 0.12, (s * 1.0, 0.06, z), "madeira_escura")
    m = Modelo("cama")   # cabeceira em -z, 1,7 x 2,3 m
    m.caixa((1.7, 0.28, 2.2), (0, 0.26, 0), "madeira", quina=0.05)
    m.caixa((1.6, 0.24, 2.1), (0, 0.5, 0), "branco", quina=0.08)
    m.caixa((1.68, 0.2, 1.4), (0, 0.56, 0.38), "colcha", quina=0.08)
    m.caixa((1.7, 0.21, 0.3), (0, 0.565, -0.2), "colcha2", quina=0.06)
    for x in (-0.4, 0.4):
        m.bola(0.34, (x, 0.68, -0.76), "papel", (1, 0.38, 0.62), 16, 9)
    m.chapa([(math.cos(PI * k / 16) * 0.92, 0.55 + math.sin(PI * k / 16) * 0.72) for k in range(17)] + [(-0.92, 0), (0.92, 0)], 0.12, (0, 0.06, -1.14), "madeira_clara")
    m = Modelo("geladeira")   # antiga, com ímãs
    m.caixa((0.85, 1.75, 0.75), (0, 0.95, 0), "caco", quina=0.09)
    m.caixa((0.8, 0.52, 0.06), (0, 1.52, 0.39), "reboco", quina=0.02)
    m.caixa((0.8, 1.1, 0.06), (0, 0.67, 0.39), "reboco", quina=0.02)
    for y, h in ((1.45, 0.24), (0.95, 0.3)):
        m.tubo([(-0.3, y - h / 2, 0.42), (-0.3, y - h / 2 + 0.03, 0.48), (-0.3, y + h / 2 - 0.03, 0.48), (-0.3, y + h / 2, 0.42)], 0.02, "prata", 8)
    for x, y, c in ((0.1, 1.55, "vermelho"), (0.22, 1.62, "azul"), (0.02, 0.98, "amarelo"), (0.2, 0.86, "flamingo"), (0.24, 1.02, "verde")):
        m.torno([(0.04, 0), (0.04, 0.02)], 12, (x, y, 0.42), c, (PI / 2, 0, 0))
    m.caixa((0.24, 0.3, 0.008), (0.12, 0.62, 0.424), "papel", (0, 0, 0.06))
    m = Modelo("abajur")   # de pé
    m.torno([(0.02, 0), (0.2, 0.01), (0.2, 0.03), (0.03, 0.06), (0.025, 1.4), (0.01, 1.45)], 18, mat="ouro")
    m.torno([(0.3, 1.32), (0.17, 1.72), (0.165, 1.72)], 22, mat="lampiao")
    m.torno([(0.305, 1.32), (0.31, 1.34), (0.3, 1.36)], 22, mat="flor2")
    m = Modelo("aquario")   # num móvel; o peixe nada
    m.caixa((1.3, 0.75, 0.5), (0, 0.375, 0), "madeira_escura", quina=0.03)
    for x in (-0.32, 0.32):
        m.caixa((0.58, 0.6, 0.03), (x, 0.38, 0.255), "madeira")
        m.bola(0.03, (x * 0.3, 0.42, 0.285), "ouro", lados=10, aneis=6)
    m.caixa((1.2, 0.08, 0.42), (0, 0.79, 0), "papel2")
    m.caixa((1.2, 0.05, 0.42), (0, 1.38, 0), "aco_escuro")
    for x in (-0.58, 0.58):
        for z in (-0.19, 0.19):
            m.caixa((0.03, 0.58, 0.03), (x, 1.1, z), "aco_escuro")
    m.caixa((1.14, 0.54, 0.03), (0, 1.1, -0.19), "agua")
    for i in range(5):
        x = -0.42 + i * 0.2
        m.tubo([(x, 0.83, -0.1), (x + 0.03, 0.95, -0.08), (x - 0.02, 1.08 + 0.04 * (i % 2), -0.1)], [0.022, 0.018, 0.004], "folha3" if i % 2 else "folha", 7)
    m.pedra(0.1, (0.4, 0.86, 0.02), "rocha", 3)
    m.parte("peixe", (0, 1.12, 0.03))
    m.bola(0.085, (0, 1.12, 0.03), "laranja", (1.4, 1, 0.55), 14, 9)
    m.chapa([(-0.1, 0), (-0.21, 0.08), (-0.18, 0), (-0.21, -0.08)], 0.02, (0, 1.12, 0.03), "vermelho")
    for s in (-1, 1):
        m.bola(0.02, (0.075, 1.14, 0.03 + s * 0.035), "tinta", lados=9, aneis=6)
    m = Modelo("trofeu")   # 0,42 m
    m.caixa((0.2, 0.07, 0.2), (0, 0.035, 0), "madeira_escura", quina=0.02)
    m.torno([(0.06, 0.07), (0.022, 0.12), (0.022, 0.18), (0.06, 0.22), (0.11, 0.3), (0.115, 0.39), (0.105, 0.39), (0.09, 0.3), (0.01, 0.25)], 20, mat="ouro")
    for s in (-1, 1):
        m.tubo([(s * 0.1, 0.36, 0), (s * 0.17, 0.35, 0), (s * 0.165, 0.27, 0), (s * 0.08, 0.24, 0)], 0.013, "ouro", 7)
    m = Modelo("mesinha")   # de centro, com caneca e controle
    m.caixa((1.1, 0.06, 0.6), (0, 0.4, 0), "madeira_clara", quina=0.08)
    for x in (-0.44, 0.44):
        for z in (-0.2, 0.2):
            m.cano(0.025, 0.04, 0.38, (x, 0.19, z), "madeira")
    m.torno([(0.05, 0.43), (0.055, 0.53), (0.045, 0.53), (0.04, 0.45)], 16, (0.28, 0, 0.05), "vermelho")
    m.caixa((0.07, 0.025, 0.2), (-0.2, 0.445, 0.08), "preto", (0, 0.5, 0))
    m = Modelo("cozinha")   # fogão e pia, 2 m
    m.caixa((1.2, 0.88, 0.6), (0.4, 0.44, 0), "madeira_clara", quina=0.02)
    m.caixa((1.28, 0.06, 0.66), (0.4, 0.91, 0), "branco")
    m.caixa((0.52, 0.04, 0.4), (0.45, 0.93, 0.02), "aco_escuro")
    m.tubo([(0.45, 0.94, -0.22), (0.45, 1.2, -0.22), (0.45, 1.25, -0.12), (0.45, 1.17, -0.06)], 0.02, "prata", 9)
    m.caixa((0.75, 0.9, 0.62), (-0.62, 0.45, 0), "olho", quina=0.03)
    m.caixa((0.56, 0.4, 0.03), (-0.62, 0.42, 0.315), "preto")
    for x in (-0.8, -0.45):
        m.torno([(0.1, 0), (0.1, 0.02)], 16, (x, 0.905, 0.05), "ferro_velho")
        m.bola(0.03, (x, 0.78, 0.32), "vermelho", lados=10, aneis=6)
    m.torno([(0.13, 0.92), (0.15, 0.95), (0.15, 1.1), (0.13, 1.1), (0.12, 0.97)], 18, (-0.8, 0, 0.05), "vermelho")


buraco()
quintal()
casa()
