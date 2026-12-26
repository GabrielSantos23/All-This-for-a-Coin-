"""A rua no horizonte e os enfeites da banca. O que muda de cor no jogo usa "manga" e "manga2" (Models.dye)."""
from formas import *


def rodas(m, xs, zs, r=0.34):
    for x in xs:
        for z in zs:
            m.torno([(r * 0.6, -0.13), (r, -0.1), (r, 0.1), (r * 0.6, 0.13)], 12, (x, r, z), "borracha", (0, 0, PI / 2))
            m.torno([(r * 0.55, -0.145), (r * 0.55, 0.145)], 10, (x, r, z), "aco", (0, 0, PI / 2))


def carro():
    m = Modelo("carro")   # anda para +z
    m.caixa((1.72, 0.55, 3.7), (0, 0.62, 0), "manga", topo=(0.97, 0.98), quina=0.25)
    m.caixa((1.5, 0.62, 2.0), (0, 1.18, -0.2), "vidro", topo=(0.84, 0.68), quina=0.2)
    m.caixa((1.3, 0.1, 1.4), (0, 1.52, -0.2), "manga", quina=0.2)
    for z in (0.62, -0.2, -1.0):
        m.caixa((1.42, 0.6, 0.09), (0, 1.18, z * 0.86), "manga", topo=(0.86, 1))
    for z in (-1, 1):
        m.caixa((1.6, 0.16, 0.16), (0, 0.45, z * 1.84), "punho", quina=0.05)
    rodas(m, (-0.78, 0.78), (-1.15, 1.15))
    for x in (-0.55, 0.55):
        m.bola(0.14, (x, 0.72, 1.8), "luz", (1, 1, 0.5), 10, 5)
        m.caixa((0.26, 0.13, 0.06), (x, 0.72, -1.83), "vermelho")


def onibus():
    m = Modelo("onibus")
    m.caixa((2.3, 2.3, 8.4), (0, 1.6, 0), "manga", topo=(0.94, 0.98), quina=0.25)
    m.caixa((2.34, 0.28, 8.44), (0, 1.0, 0), "punho", quina=0.26)
    m.caixa((2.33, 0.8, 7.3), (0, 2.0, -0.2), "vidro", topo=(0.97, 1), quina=0.1)
    for i in range(7):
        m.caixa((2.36, 0.82, 0.12), (0, 2.0, -3.6 + i * 1.15), "manga", topo=(0.97, 1))
    m.caixa((1.8, 0.95, 0.1), (0, 1.95, 4.15), "vidro", topo=(0.95, 1))
    m.caixa((1.2, 0.26, 0.1), (0, 2.6, 4.13), "luz")
    rodas(m, (-1.02, 1.02), (-2.7, 2.7), 0.46)
    for x in (-0.8, 0.8):
        m.bola(0.16, (x, 0.75, 4.18), "luz", (1, 1, 0.5), 10, 5)


def poste():
    m = Modelo("poste")
    m.tubo([(0, 0, 0), (0, 5.6, 0)], [0.13, 0.09], "cimento", 8)
    m.tubo([(0, 5.3, 0), (0, 5.75, 0.5), (0, 5.8, 1.3)], 0.055, "aco_escuro", 6)
    m.caixa((0.3, 0.12, 0.6), (0, 5.78, 1.5), "luz", quina=0.05)
    m.caixa((1.7, 0.12, 0.12), (0, 5.0, 0), "madeira_escura")


def sobrado():
    m = Modelo("sobrado")   # 7 m de frente, virado para +z
    m.caixa((7, 5.6, 5), (0, 2.8, 0), "manga")
    m.caixa((7.1, 0.6, 5.1), (0, 0.3, 0), "manga2")
    m.chapa([(-3.95, 0), (3.95, 0), (0, 2.1)], 5.6, (0, 5.55, 0), "telha", lado="telha2")
    m.caixa((1.2, 2.2, 0.12), (-1.9, 1.1, 2.53), "porta")
    m.caixa((2.6, 0.16, 0.9), (-1.9, 2.5, 2.8), "telha2")
    for x, y in ((1.5, 1.5), (-1.9, 4.0), (1.5, 4.0)):
        m.caixa((1.7, 1.4, 0.1), (x, y, 2.52), "branco")
        m.caixa((1.4, 1.1, 0.1), (x, y, 2.56), "vidro")
        m.caixa((0.08, 1.1, 0.1), (x, y, 2.6), "branco")


def cone():
    m = Modelo("cone")
    m.caixa((0.42, 0.05, 0.42), (0, 0.025, 0), "borracha", quina=0.06)
    m.torno([(0.16, 0.05), (0.125, 0.2), (0.09, 0.36), (0.055, 0.5), (0.03, 0.6)], 12, mat=["laranja", "punho", "laranja", "punho"])


def enfeites():
    m = Modelo("flamingo")
    m.tubo([(0.0, 0, 0), (0.0, 0.62, 0)], 0.018, "aco_escuro", 6)
    m.tubo([(0.1, 0, 0), (0.06, 0.62, 0)], 0.018, "aco_escuro", 6)
    m.bola(0.2, (0.03, 0.76, -0.03), "flamingo", (0.75, 0.75, 1.35), 12, 7)
    m.tubo([(0.03, 0.84, 0.17), (0.03, 1.05, 0.3), (0.03, 1.24, 0.22), (0.03, 1.36, 0.3), (0.03, 1.33, 0.42)], [0.065, 0.045, 0.045, 0.06, 0.05], "flamingo", 9)
    m.tubo([(0.03, 1.33, 0.44), (0.03, 1.27, 0.54), (0.03, 1.18, 0.55)], [0.04, 0.035, 0.008], "preto", 7)
    for s in (-1, 1):
        m.bola(0.017, (0.03 + s * 0.055, 1.37, 0.33), "preto", lados=6, aneis=4)

    m = Modelo("piscina")   # infantil, de plástico, 3,6 m
    m.torno([(1.78, 0.0), (1.84, 0.2), (1.8, 0.42), (1.68, 0.46), (1.62, 0.38), (1.62, 0.34)], 28, mat=["azul", "azul", "punho", "punho", "azul"])
    m.torno([(1.63, 0.3), (1.63, 0.33)], 28, mat="agua")
    for i in range(12):
        a = i * PI / 6
        m.bola(0.13, (math.sin(a) * 1.8, 0.22, math.cos(a) * 1.8), ("flor2", "flor")[i % 2], (1, 1, 1), 8, 5)
    m.bola(0.2, (0.6, 0.4, 0.4), "amarelo", (1, 0.75, 1.2), 11, 6)   # patinho
    m.bola(0.12, (0.6, 0.6, 0.55), "amarelo", lados=10, aneis=6)
    m.torno([(0.05, 0), (0.02, 0.09)], 8, (0.6, 0.59, 0.65), "laranja", (PI / 2, 0, 0))
    m.torno([(0.4, -0.09), (0.5, 0), (0.4, 0.09), (0.3, 0)], 18, (-0.6, 0.38, -0.3), ["vermelho", "punho", "vermelho", "punho"])

    m = Modelo("caramelo")   # o cachorro, deitado olhando para +z
    m.bola(0.25, (0, 0.24, -0.1), "caramelo", (0.95, 0.85, 1.6), 12, 7)
    for s in (-1, 1):
        m.tubo([(s * 0.15, 0.14, 0.22), (s * 0.16, 0.06, 0.42), (s * 0.16, 0.05, 0.56)], [0.075, 0.06, 0.055], "caramelo", 8)
        m.bola(0.14, (s * 0.2, 0.13, -0.3), "caramelo", (0.7, 0.8, 1.3), 9, 6)
    m.parte("cabeca", (0, 0.4, 0.22))
    m.bola(0.19, (0, 0.5, 0.3), "caramelo", (1, 0.95, 1), 12, 7)
    m.bola(0.11, (0, 0.44, 0.47), "punho", (0.95, 0.75, 1.1), 10, 6)
    m.bola(0.045, (0, 0.49, 0.585), "preto", (1.2, 0.85, 0.7), 8, 5)
    m.bola(0.05, (0.02, 0.37, 0.53), "flor", (0.8, 0.5, 1.2), 8, 4)
    for s in (-1, 1):
        m.bola(0.032, (s * 0.085, 0.55, 0.455), "preto", lados=8, aneis=5)
        m.tubo([(s * 0.13, 0.63, 0.27), (s * 0.22, 0.6, 0.27), (s * 0.25, 0.47, 0.29)], [0.055, 0.065, 0.03], "tronco", 7, (1, 0.5))
    m.parte("rabo", (0, 0.34, -0.45))
    m.tubo([(0, 0.32, -0.44), (0, 0.45, -0.6), (0, 0.6, -0.6)], [0.05, 0.042, 0.02], "caramelo", 7)

    m = Modelo("luzes")   # varal de 18 m em x
    fio = lambda x: 3.5 - 0.75 * (1 - ((x % 6 - 3) / 3) ** 2)
    for x in (-9, -3, 3, 9):
        m.tubo([(x, 0, 0), (x, 3.55, 0)], 0.06, "madeira_escura", 7)
    for k in range(3):
        m.tubo([(-9 + k * 6 + i * 0.6, fio(i * 0.6 + 1e-6) if 0 < i < 10 else 3.5, 0) for i in range(11)], 0.015, "borracha", 4)
    for k in range(3):
        for i in range(1, 10):
            m.bola(0.09, (-9 + k * 6 + i * 0.6, fio(i * 0.6) - 0.1, 0), ("luz", "luz_verde", "lampada", "lampada2")[(i + k) % 4], (1, 1.2, 1), 8, 5)


carro()
onibus()
poste()
sobrado()
cone()
enfeites()
