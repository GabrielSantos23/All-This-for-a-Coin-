"""O jogador visto pelos outros. Olha para +z. Mãos e antebraços vêm das ferramentas (scripts/avatar.gd): aqui só vai até o cotovelo.
A camisa usa "manga" e "manga2", que o jogo troca pela cor de cada pessoa."""
from formas import *
from gente import olhos


def boneco():
    m = Modelo("boneco")
    # Macacão largo em cima, camisa, alças com botões.
    m.torno([(0.19, 0.6), (0.27, 0.68), (0.3, 0.84), (0.285, 1.0)], 16, mat="lona_azul", escala=(1, 1, 0.8))
    m.torno([(0.283, 0.98), (0.285, 1.12), (0.26, 1.25), (0.17, 1.34), (0.1, 1.37)], 16, mat=["manga", "manga", "manga", "manga2"], escala=(1, 1, 0.8))
    m.varre([(0, 0.95, 0.225), (0, 1.17, 0.215)], [(0.3, 0.05, 0.015)] * 2, "lona_azul", "lona_azul")
    m.varre([(0, 1.0, 0.255), (0, 1.09, 0.255)], [(0.15, 0.02, 0.006)] * 2, "azul", "azul")
    for s in (-1, 1):
        m.tubo([(s * 0.13, 1.14, 0.235), (s * 0.15, 1.27, 0.17), (s * 0.15, 1.345, 0.0), (s * 0.12, 1.22, -0.19), (s * 0.08, 1.0, -0.23)], 0.03, "lona_azul", 6, (1, 0.5))
        m.bola(0.026, (s * 0.125, 1.145, 0.255), "ouro", (1, 1, 0.6), 9, 5)
    m.torno([(0.09, 1.33), (0.095, 1.42)], 12, mat="pele")
    # Pernas: giram no quadril.
    for s, lado in ((-1, "e"), (1, "d")):
        m.parte("perna_" + lado, (s * 0.13, 0.66, 0))
        m.tubo([(s * 0.13, 0.68, 0), (s * 0.135, 0.4, 0.01), (s * 0.135, 0.17, 0)], [0.125, 0.11, 0.115], "lona_azul", 11)
        m.torno([(0.122, 0.14), (0.126, 0.16), (0.12, 0.21)], 12, (s * 0.135, 0, 0), "azul")
        # Botina redonda de sola grossa.
        m.varre([(s * 0.14, 0.02, -0.13), (s * 0.14, 0.02, 0.2)], [(0.2, 0.05, 0.015), (0.22, 0.05, 0.015)], "tinta", "tinta")
        m.bola(0.12, (s * 0.14, 0.1, 0.09), "vermelho", (0.92, 0.72, 1.25), 12, 7)
        m.torno([(0.1, 0.04), (0.1, 0.17)], 11, (s * 0.137, 0, -0.03), "vermelho")
        m.torno([(0.112, 0.15), (0.112, 0.18)], 11, (s * 0.137, 0, -0.03), "punho")
    # Braço até o cotovelo, apontado para -y; o jogo gira a partir do ombro.
    for s, lado in ((-1, "e"), (1, "d")):
        o = (s * 0.27, 1.24, 0)
        m.parte("ombro_" + lado, o)
        m.tubo([o, (o[0], 1.1, 0), (o[0], 0.9, 0)], [0.1, 0.098, 0.09], "manga", 11)
        m.bola(0.1, o, "manga", lados=11, aneis=7)
        m.bola(0.088, (o[0], 0.9, 0), "manga", lados=11, aneis=6)
    # Cabeção.
    m.parte("cabeca", (0, 1.4, 0))
    m.torno([(0.1, 1.37), (0.2, 1.41), (0.255, 1.52), (0.262, 1.64), (0.235, 1.77), (0.14, 1.87), (0.02, 1.89)], 16, mat="pele", escala=(1, 1, 0.94))
    m.bola(0.062, (0, 1.575, 0.262), "pele_clara", (1.1, 0.95, 1), 11, 7)
    for s in (-1, 1):
        m.bola(0.06, (s * 0.262, 1.59, 0), "pele", (0.5, 1, 0.85), 9, 5)
        m.bola(0.05, (s * 0.15, 1.535, 0.2), "rosa", (1, 0.7, 0.4), 9, 5)
        m.tubo([(s * 0.05, 1.755, 0.232), (s * 0.1, 1.775, 0.222), (s * 0.155, 1.75, 0.195)], [0.012, 0.019, 0.009], "bigode", 6)
    olhos(m, "cabeca", 1.67, 0.2, 0.09, 0.075)
    m.tubo([(-0.075, 1.5, 0.215), (-0.035, 1.478, 0.232), (0.035, 1.478, 0.232), (0.075, 1.5, 0.215)], [0.008, 0.014, 0.014, 0.008], "tinta", 6)
    m.tubo([(-0.2, 1.75, -0.12), (0, 1.62, -0.235), (0.2, 1.75, -0.12)], [0.05, 0.075, 0.05], "bigode", 8)
    # Quatro chapéus; o jogo mostra um.
    m.parte("chapeu_0", (0, 1.4, 0), "cabeca")   # capacete de obra com lanterna
    m.torno([(0.3, 1.74), (0.31, 1.76), (0.275, 1.775), (0.262, 1.86), (0.2, 1.96), (0.09, 2.01), (0.01, 2.015)], 18, mat="amarelo", escala=(1, 1, 1.04))
    m.tubo([(0, 1.78, 0.285), (0, 1.93, 0.215), (0, 2.025, 0.03), (0, 1.95, -0.2), (0, 1.8, -0.275)], 0.032, "laranja", 7, (1.3, 0.7))
    m.torno([(0.055, 0), (0.06, 0.05), (0.045, 0.055)], 12, (0, 1.86, 0.25), ["aco_escuro", "luz"], (PI / 2 - 0.2, 0, 0))
    m.parte("chapeu_1", (0, 1.4, 0), "cabeca")   # boné para trás
    m.torno([(0.268, 1.72), (0.272, 1.8), (0.235, 1.91), (0.13, 1.975), (0.01, 1.985)], 16, mat="vermelho", escala=(1, 1, 0.97))
    m.grade(lambda u, v: (math.cos(PI + PI * u) * 0.2 * (1 - 0.15 * v), 1.745 - 0.05 * v, -0.2 - math.sin(PI * u) * 0.12 * v - 0.12 * v), 10, 3, 0.02, "vermelho")
    m.bola(0.025, (0, 1.99, 0), "punho", lados=9, aneis=5)
    m.parte("chapeu_2", (0, 1.4, 0), "cabeca")   # chapéu de palha
    m.torno([(0.02, 2.02), (0.17, 2.0), (0.21, 1.93), (0.25, 1.8), (0.46, 1.76), (0.48, 1.785), (0.47, 1.735), (0.25, 1.75)], 18, mat=["palha", "palha", "verde", "palha", "madeira_clara", "palha", "palha"], escala=(1, 1, 0.95))
    m.parte("chapeu_3", (0, 1.4, 0), "cabeca")   # gorro com pompom
    m.torno([(0.275, 1.71), (0.29, 1.76), (0.275, 1.81), (0.25, 1.82), (0.2, 1.94), (0.09, 2.02), (0.01, 2.03)], 16, mat=["punho", "punho", "punho", "rosa", "rosa", "rosa"], escala=(1, 1, 0.96))
    m.bola(0.075, (0, 2.07, 0), "punho", lados=10, aneis=6)


def jato():
    m = Modelo("jato")   # nas costas, em -z; origem no meio das costas
    for s in (-1, 1):
        m.torno([(0.05, -0.26), (0.085, -0.2), (0.105, -0.12), (0.11, 0.2), (0.07, 0.3), (0.01, 0.33)], 13, (s * 0.12, 0, -0.14), ["aco_escuro", "vermelho", "vermelho", "punho", "vermelho"])
        m.torno([(0.05, -0.27), (0.08, -0.36)], 12, (s * 0.12, 0, -0.14), "ferro_velho")
        m.torno([(0.113, 0.0), (0.113, 0.04)], 13, (s * 0.12, 0, -0.14), "amarelo")
        m.chapa([(0, -0.2), (s * 0.13, -0.27), (s * 0.12, -0.12), (0, 0.04)], 0.025, (s * 0.21, 0, -0.14), "amarelo")
    m.caixa((0.16, 0.3, 0.07), (0, 0.02, -0.05), "aco_escuro", quina=0.02)
    m.torno([(0.035, 0), (0.035, 0.06)], 9, (0, 0.17, -0.14), "ouro")
    m.torno([(0.06, 0), (0.06, 0.02)], 12, (0, 0.05, -0.255), "punho", (-PI / 2, 0, 0))
    m.caixa((0.012, 0.045, 0.01), (0.008, 0.065, -0.28), "vermelho", (0, 0, -0.5))


boneco()
jato()
