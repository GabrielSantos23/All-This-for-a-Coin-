"""Baús, gasolina e o que há nas camadas novas."""
from formas import *


def bau():
    m = Modelo("bau")   # 1 m de largura; abre para +z
    m.quina = 40
    m.varre([(-0.5, 0.25, 0), (0.5, 0.25, 0)], [(0.62, 0.5, 0.04)] * 2, "madeira", "madeira_escura", (0, 0, 1))
    for x in (-0.36, 0.36):
        m.varre([(x - 0.06, 0.25, 0), (x + 0.06, 0.25, 0)], [(0.67, 0.55, 0.05)] * 2, "ouro", "ouro", (0, 0, 1))
    m.caixa((0.86, 0.04, 0.5), (0, 0.485, 0), "ouro")
    rng = random.Random(2)
    for i in range(22):   # moedas que ninguém deixou cair em buraco nenhum
        m.torno([(0.065, 0), (0.065, 0.02)], 10, (rng.uniform(-0.36, 0.36), 0.5 + rng.random() * 0.05, rng.uniform(-0.18, 0.18)), "ouro", (rng.uniform(-0.7, 0.7), 0, rng.uniform(-0.7, 0.7)))
    for x, c in ((-0.2, "cristal"), (0.12, "geodo"), (0.28, "cogumelo_verde")):
        m.torno([(0.02, -0.05), (0.075, 0.02), (0.05, 0.06)], 7, (x, 0.57, 0.05), c, (0.4, 0, 0.3))
    m.parte("tampa", (0, 0.5, -0.31))
    arco = [(math.cos(a) * 0.31, math.sin(a) * 0.26) for a in [PI * k / 8 for k in range(9)]]
    m.chapa(arco, 1.0, (0, 0.5, 0), "madeira", (0, PI / 2, 0), "madeira")
    grande = [(x * 1.08, y * 1.1) for x, y in arco]
    for x in (-0.36, 0.36):
        m.chapa(grande, 0.12, (x, 0.5, 0), "ouro", (0, PI / 2, 0), "ouro")
    m.varre([(0, 0.42, 0.33), (0, 0.62, 0.33)], [(0.18, 0.05, 0.02)] * 2, "ouro", "ouro")
    m.torno([(0.03, 0), (0.03, 0.015)], 9, (0, 0.53, 0.35), "preto", (PI / 2, 0, 0))


def gasolina():
    m = Modelo("galao")
    m.quina = 40
    m.varre([(0, 0, 0), (0, 0.42, 0)], [(0.36, 0.2, 0.04)] * 2, "vermelho", "vermelho")
    for s in (-1, 1):   # o X prensado
        m.varre([(-0.11, 0.21 - s * 0.12, 0.1), (0.11, 0.21 + s * 0.12, 0.1)], [(0.03, 0.03, 0.008)] * 2, "laranja", "laranja", (0, 0, 1))
    m.tubo([(-0.12, 0.41, 0), (-0.12, 0.5, 0), (0.05, 0.5, 0), (0.05, 0.41, 0)], 0.022, "vermelho", 7)
    m.tubo([(0.13, 0.4, 0), (0.17, 0.52, 0)], [0.035, 0.028], "aco_escuro", 8)

    m = Modelo("bomba")   # posto de gasolina de um cliente só
    m.quina = 40
    m.caixa((1.1, 0.12, 0.9), (0, 0.06, 0), "cimento", quina=0.08)
    m.varre([(0, 0.12, 0), (0, 1.5, 0)], [(0.7, 0.5, 0.07)] * 2, "vermelho", "punho")
    m.varre([(0, 1.5, 0), (0, 1.62, 0)], [(0.78, 0.58, 0.08)] * 2, "punho", "punho")
    m.torno([(0.02, -0.06), (0.27, -0.055), (0.27, 0.055), (0.02, 0.06)], 22, (0, 1.95, 0), ["punho", "amarelo", "punho"], (PI / 2, 0, 0))
    m.torno([(0.0, 0), (0.12, 0.04), (0.0, 0.05)], 10, (0, 1.9, 0.07), "laranja", (PI / 2, 0, 0))
    m.torno([(0.075, 0), (0.0, 0.17)], 10, (0, 1.95, 0.075), "laranja", escala=(1, 1, 0.3))
    m.caixa((0.5, 0.34, 0.04), (0, 1.22, 0.26), "punho", quina=0.01)
    for i in range(3):
        m.caixa((0.11, 0.2, 0.02), (-0.15 + i * 0.15, 1.24, 0.285), "preto")
        m.caixa((0.06, 0.12, 0.01), (-0.15 + i * 0.15, 1.24, 0.298), "luz")
    m.caixa((0.42, 0.42, 0.03), (0, 0.65, 0.255), "amarelo", quina=0.01)
    m.tubo([(0.36, 0.7, 0.05), (0.62, 0.3, 0.1), (0.66, 0.75, 0.12), (0.5, 1.12, 0.1)], 0.03, "borracha", 8)
    m.tubo([(0.42, 1.08, 0.1), (0.47, 1.22, 0.1), (0.62, 1.27, 0.1)], [0.045, 0.045, 0.02], "aco_escuro", 8)


def gelo():
    m = Modelo("picole")
    m.varre([(0, 0.02, 0), (0, 0.3, 0)], [(0.2, 0.1, 0.04), (0.18, 0.09, 0.04)], "cristal", "cristal2")
    m.varre([(0, -0.14, 0), (0, 0.03, 0)], [(0.05, 0.025, 0.006)] * 2, "madeira_clara", "madeira_clara")
    m.bola(0.05, (0.075, 0.27, 0.0), "punho", lados=8, aneis=5)

    m = Modelo("mamute")   # 2,3 m, congelado no meio de um espirro
    pelo, pelo2 = "tronco", "madeira_escura"
    m.bola(0.95, (0, 1.35, -0.2), pelo, (0.8, 0.85, 1.15), 16, 10)
    m.bola(0.5, (0, 2.0, -0.05), pelo2, (0.9, 0.7, 0.9), 14, 8)
    for x in (-0.45, 0.45):
        for z in (-0.85, 0.45):
            m.tubo([(x, 1.0, z), (x, 0.5, z), (x, 0.02, z)], [0.3, 0.24, 0.27], pelo2, 11)
            for k in (-1, 0, 1):
                m.bola(0.07, (x + k * 0.12, 0.07, z + 0.23), "osso", (1, 1, 0.6), 8, 5)
    for i in range(14):   # franja de pelo
        a = i * 2 * PI / 14
        m.torno([(0.02, -0.38), (0.16, 0)], 6, (math.cos(a) * 0.66, 0.95, -0.2 + math.sin(a) * 0.95), (pelo, pelo2)[i % 2])
    m.bola(0.58, (0, 1.75, 0.95), pelo, (0.95, 1.05, 0.95), 15, 9)
    m.bola(0.33, (0, 2.3, 0.85), pelo2, (1, 0.9, 1), 12, 7)
    m.tubo([(0, 1.65, 1.4), (0, 1.25, 1.7), (0, 0.85, 1.75), (0, 0.6, 2.0), (0, 0.75, 2.2)], [0.23, 0.19, 0.15, 0.12, 0.1], pelo, 12)
    for s in (-1, 1):
        m.tubo([(s * 0.28, 1.45, 1.35), (s * 0.5, 0.95, 1.7), (s * 0.52, 0.8, 2.15), (s * 0.3, 1.15, 2.4)], [0.1, 0.09, 0.07, 0.015], "osso", 10)
        m.bola(0.33, (s * 0.62, 1.8, 0.85), pelo2, (0.9, 1.15, 0.25), 11, 6, (0, s * 0.5, 0))
        m.bola(0.13, (s * 0.23, 1.92, 1.42), "olho", (0.9, 1.15, 0.6), 12, 7)
        m.bola(0.05, (s * 0.2, 1.88, 1.5), "preto", lados=9, aneis=5)
    # Cachecol: alguém passou aqui antes.
    m.tubo([(math.cos(a) * 0.6, 1.4 + math.sin(a) * 0.62, 0.62) for a in [k * 2 * PI / 18 for k in range(19)]], 0.13, "vermelho", 9)
    m.varre([(0.45, 1.15, 0.72), (0.52, 0.55, 0.78)], [(0.24, 0.08, 0.02)] * 2, "vermelho", "punho")

    m = Modelo("pingente")   # estalactite de gelo, pendurada em y = 0
    for x, z, h, r in ((0, 0, 1.5, 0.22), (0.3, 0.1, 0.9, 0.15), (-0.22, 0.2, 0.7, 0.13), (0.05, -0.28, 1.05, 0.16)):
        m.torno([(0.005, -h), (r * 0.55, -h * 0.5), (r, 0.15)], 7, (x, 0, z), ["cristal", "cristal2"])


def selva():
    m = Modelo("fruta")   # a fruta que pisca
    m.bola(0.15, (0, 0.15, 0), "flor", (1, 0.95, 1), 12, 8)
    m.torno([(0.15, 0), (0.05, 0.05), (0.01, 0.1)], 5, (0, 0.26, 0), "folha3")
    for i in range(9):
        a = i * 2.4
        m.bola(0.022, (math.cos(a) * 0.137, 0.08 + 0.018 * i, math.sin(a) * 0.137), "luz", lados=6, aneis=4)

    m = Modelo("trampolim")   # cogumelo gigante: chapéu de borracha, topo em 1,6 m
    m.torno([(0.42, 0), (0.3, 0.25), (0.25, 0.7), (0.32, 1.15)], 14, mat="talo")
    m.torno([(0.3, 1.02), (1.15, 1.0), (1.32, 1.12), (1.2, 1.36), (0.8, 1.55), (0.02, 1.62)], 20, mat=["lamela", "cogumelo_roxo", "cogumelo_roxo", "cogumelo_roxo", "cogumelo_roxo"])
    for i in range(9):
        a, r = i * 2.4, 0.25 + 0.09 * i
        y = 1.62 - (r / 1.2) ** 2 * 0.27
        m.torno([(0.13, 0), (0.12, 0.03), (0.02, 0.04)], 10, (math.cos(a) * r, y - 0.02, math.sin(a) * r), "lamela", (math.sin(a) * r * 0.3, 0, -math.cos(a) * r * 0.3))
    for i in range(7):   # samambaias no pé
        a = i * 0.9
        m.tubo([(math.cos(a) * 0.3, 0, math.sin(a) * 0.3), (math.cos(a) * 0.6, 0.45, math.sin(a) * 0.6), (math.cos(a) * 0.95, 0.3, math.sin(a) * 0.95)], [0.03, 0.09, 0.01], ("folha", "folha3")[i % 2], 6, (1, 0.3))


def mina():
    m = Modelo("escora")   # pórtico de madeira: vão de 2,2 m, 2,3 m de altura
    for s in (-1, 1):
        m.tubo([(0, 0, s * 1.05), (0, 2.2, s * 0.95)], [0.13, 0.12], "tronco", 8)
        m.tubo([(0, 1.6, s * 0.98), (0, 2.15, s * 0.5)], 0.06, "madeira_escura", 6)
    m.tubo([(0, 2.27, -1.3), (0, 2.27, 1.3)], 0.13, "madeira_escura", 8)
    m.tubo([(0.0, 2.15, 0), (0, 1.85, 0)], 0.012, "preto", 5)
    m.torno([(0.06, 0.2), (0.075, 0.17), (0.07, 0.03), (0.08, 0)], 9, (0, 1.65, 0), ["ferro_velho", "luz", "ferro_velho"])

    m = Modelo("trilho")   # 1 m em x
    for x in (-0.33, 0.0, 0.33):
        m.caixa((0.14, 0.06, 1.05), (x, 0.03, 0), "madeira_escura", quina=0.02)
    for s in (-1, 1):
        m.caixa((1.0, 0.07, 0.06), (0, 0.095, s * 0.35), "ferro_velho")

    m = Modelo("vagonete")
    m.quina = 40
    m.caixa((1.15, 0.6, 0.8), (0, 0.62, 0), "ferro", topo=(1.15, 1.18))
    m.caixa((1.36, 0.08, 0.98), (0, 0.94, 0), "ferro2")
    for x in (-0.36, 0.36):
        for s in (-1, 1):
            m.torno([(0.17, -0.04), (0.17, 0.04)], 12, (x, 0.3, s * 0.36), "ferro_velho", (PI / 2, 0, 0))
    rng = random.Random(5)
    for i in range(14):
        m.pedra(rng.uniform(0.12, 0.2), (rng.uniform(-0.45, 0.45), 0.98 + rng.random() * 0.12, rng.uniform(-0.28, 0.28)), ("ouro", "carvao2", "cobre")[i % 3], i)



def saco():
    m = Modelo("saco")   # de estopa, amarrado; 1 m de largura e 1,1 de altura
    m.torno([(0.02, 0), (0.36, 0), (0.48, 0.12), (0.5, 0.32), (0.43, 0.56), (0.27, 0.74), (0.12, 0.83)], 16, mat="estopa", escala=(1, 1, 0.94))
    m.torno([(0.12, 0.83), (0.2, 0.95), (0.27, 1.05), (0.2, 1.03), (0.06, 0.9)], 9, mat=["estopa", "estopa", "estopa2", "estopa2"])
    m.tubo([(math.cos(i * PI / 6) * 0.135, 0.83 + 0.012 * (i % 2), math.sin(i * PI / 6) * 0.135) for i in range(13)], 0.035, "palha", 6)
    m.tubo([(0.1, 0.83, 0.12), (0.17, 0.74, 0.25), (0.15, 0.6, 0.37)], [0.025, 0.025, 0.02], "palha", 6)
    m.caixa((0.24, 0.2, 0.03), (-0.13, 0.36, 0.445), "fita", (-0.12, -0.28, 0.1))
    for a, y, r in ((0.6, 0.2, 0.17), (2.3, 0.28, 0.19), (3.9, 0.18, 0.18), (5.2, 0.34, 0.16)):   # o que há dentro empurra o pano
        m.bola(r, (math.cos(a) * 0.37, y, math.sin(a) * 0.35), "estopa", lados=10, aneis=6)


bau()
saco()
gasolina()
gelo()
selva()
mina()
