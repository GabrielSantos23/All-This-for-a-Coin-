"""Os esconderijos de cada camada: bar dos mineiros, baile dos cogumelos, sauna, cartório e achados e perdidos."""
from formas import *


def olhinhos(m, y, z, d, r=0.05):
    for s in (-1, 1):
        m.bola(r, (s * d, y, z), "olho", lados=9, aneis=6)
        m.bola(r * 0.5, (s * d, y, z + r * 0.72), "preto", lados=7, aneis=4)


def bar():
    m = Modelo("balcao")   # 3,4 m; o freguês fica em +z
    m.caixa((3.4, 1.0, 0.6), (0, 0.5, 0), "madeira_escura")
    for x in (-1.3, -0.43, 0.43, 1.3):
        m.caixa((0.7, 0.7, 0.04), (x, 0.5, 0.31), "madeira")
    m.caixa((3.6, 0.09, 0.8), (0, 1.04, 0.03), "madeira_clara", quina=0.05)
    m.tubo([(-1.7, 0.18, 0.45), (1.7, 0.18, 0.45)], 0.03, "ouro", 6)
    for x, cor in ((-1.4, "garrafa"), (-1.25, "vermelho"), (0.9, "garrafa")):
        m.torno([(0.05, 0), (0.06, 0.02), (0.06, 0.18), (0.022, 0.26), (0.022, 0.34)], 9, (x, 1.08, -0.1), cor)
    m.torno([(0.09, 0), (0.09, 0.01), (0.07, 0.08), (0.015, 0.1), (0.015, 0.13)], 12, (0.45, 1.08, 0.1), "ouro")   # campainha

    m = Modelo("garrafeira")
    m.caixa((3.0, 2.2, 0.06), (0, 1.3, 0.03), "madeira_escura")
    rng = random.Random(9)
    for k in range(3):
        m.caixa((3.0, 0.06, 0.3), (0, 0.6 + k * 0.62, 0.18), "madeira")
        for i in range(11):
            h = rng.uniform(0.7, 1.1)
            m.torno([(0.05, 0), (0.065, 0.02), (0.065, 0.2 * h), (0.022, 0.29 * h), (0.022, 0.4 * h)], 8, (-1.35 + i * 0.27, 0.63 + k * 0.62, 0.19), rng.choice(["garrafa", "garrafa", "vermelho", "laranja", "azul", "caco2"]))

    m = Modelo("banqueta")
    m.torno([(0.24, 0), (0.24, 0.03), (0.035, 0.06), (0.035, 0.66), (0.2, 0.68), (0.23, 0.74), (0.2, 0.8)], 12, mat=["aco_escuro", "aco_escuro", "aco_escuro", "aco_escuro", "vermelho", "vermelho"])

    m = Modelo("caveira")   # o último freguês, sentado: assento em y = 0,8
    m.tubo([(0, 0.82, 0), (0, 1.1, -0.04), (0, 1.38, 0.02), (0, 1.5, 0.05)], 0.045, "osso", 7)
    for k in range(4):
        w = 0.2 - k * 0.018
        m.tubo([(0, 1.36 - k * 0.09, -0.06), (-w, 1.34 - k * 0.09, 0.0), (-w * 0.7, 1.31 - k * 0.09, 0.14), (0, 1.3 - k * 0.09, 0.17), (w * 0.7, 1.31 - k * 0.09, 0.14), (w, 1.34 - k * 0.09, 0.0), (0, 1.36 - k * 0.09, -0.06)], 0.022, "osso", 6)
    m.bola(0.17, (0, 0.86, 0), "osso", (1, 0.5, 0.7), 10, 5)
    for s in (-1, 1):
        m.tubo([(s * 0.1, 0.84, 0.02), (s * 0.14, 0.84, 0.42), (s * 0.13, 0.42, 0.46)], 0.04, "osso", 6)
        m.caixa((0.11, 0.06, 0.24), (s * 0.13, 0.38, 0.52), "tronco")
    m.tubo([(-0.22, 1.38, 0), (-0.32, 1.12, 0.12), (-0.18, 1.16, 0.42)], 0.032, "osso", 6)
    m.tubo([(0.22, 1.38, 0), (0.36, 1.14, 0.16), (0.2, 1.26, 0.46)], 0.032, "osso", 6)
    m.torno([(0.07, 0), (0.08, 0.02), (0.08, 0.2), (0.065, 0.2)], 11, (0.17, 1.2, 0.52), ["caco2", "caco2", "branco"])
    m.parte("cabeca", (0, 1.52, 0.05))
    m.bola(0.17, (0, 1.68, 0.06), "osso", (1, 1.05, 1.05), 12, 8)
    m.caixa((0.19, 0.1, 0.14), (0, 1.53, 0.12), "osso", quina=0.03)
    for s in (-1, 1):
        m.bola(0.052, (s * 0.068, 1.68, 0.2), "preto", (1, 1.1, 0.6), 9, 5)
    for k in range(4):
        m.caixa((0.012, 0.06, 0.01), (-0.05 + k * 0.033, 1.545, 0.193), "preto")
    m.torno([(0.25, 0), (0.19, 0.02), (0.17, 0.12), (0.06, 0.19), (0.01, 0.19)], 13, (0, 1.76, 0.05), "amarelo")
    m.torno([(0.05, 0), (0.05, 0.05)], 9, (0, 1.85, 0.2), "luz", (PI / 2, 0, 0))

    m = Modelo("vitrola")   # jukebox
    m.caixa((1.0, 1.0, 0.6), (0, 0.5, 0), "madeira_escura", quina=0.08)
    m.torno([(0.5, -0.3), (0.5, 0.3)], 18, (0, 1.0, 0), "madeira_escura", (PI / 2, 0, 0))
    arco = [(math.cos(PI * k / 12) * 0.42, 1.0 + math.sin(PI * k / 12) * 0.42, 0.32) for k in range(13)]
    m.tubo([(0.42, 0.2, 0.32)] + arco + [(-0.42, 0.2, 0.32)], 0.04, "neon", 7)
    m.torno([(0.3, 0), (0.3, 0.02)], 18, (0, 1.02, 0.31), "breu", (PI / 2, 0, 0))
    m.torno([(0.1, 0), (0.1, 0.03)], 12, (0, 1.02, 0.31), "vermelho", (PI / 2, 0, 0))
    for k in range(5):
        m.caixa((0.6, 0.05, 0.04), (0, 0.25 + k * 0.09, 0.31), "ouro")


def baile():
    m = Modelo("fungo")   # cogumelo com cara e gravata, louco para dançar
    m.torno([(0.15, 0.14), (0.2, 0.3), (0.16, 0.6), (0.14, 0.72)], 12, mat="talo")
    m.torno([(0.13, 0.66), (0.4, 0.64), (0.44, 0.72), (0.36, 0.9), (0.18, 1.02), (0.01, 1.05)], 15, mat=["lamela", "vermelho", "vermelho", "vermelho", "vermelho"])
    for a, r, y in ((0.4, 0.32, 0.88), (1.9, 0.3, 0.9), (3.3, 0.34, 0.86), (4.7, 0.3, 0.9), (5.6, 0.12, 1.03)):
        m.bola(0.07, (math.cos(a) * r, y, math.sin(a) * r), "branco", (1, 0.55, 1), 8, 5)
    olhinhos(m, 0.52, 0.15, 0.07, 0.042)
    m.tubo([(-0.05, 0.43, 0.185), (0, 0.41, 0.195), (0.05, 0.43, 0.185)], 0.01, "boca", 5)
    for s in (-1, 1):
        m.tubo([(s * 0.17, 0.4, 0), (s * 0.3, 0.46, 0.04), (s * 0.34, 0.62, 0.06)], [0.035, 0.03, 0.035], "talo", 7)
        m.bola(0.075, (s * 0.09, 0.05, 0.03), "preto", (0.9, 0.6, 1.3), 8, 5)
        m.tubo([(s * 0.09, 0.06, 0), (s * 0.08, 0.2, 0)], 0.035, "talo", 6)
        m.malha([(0, 0.33, 0.2), (s * 0.07, 0.365, 0.19), (s * 0.07, 0.295, 0.19)], [[0, 1, 2]], "preto")

    m = Modelo("som")   # mesa do DJ entre duas caixas de som
    m.caixa((1.5, 0.95, 0.6), (0, 0.48, 0), "carvao")
    m.caixa((1.6, 0.06, 0.7), (0, 0.98, 0), "aco_escuro")
    for x in (-0.42, 0.42):
        m.torno([(0.24, 0), (0.24, 0.03)], 16, (x, 1.01, 0), "breu")
        m.torno([(0.08, 0), (0.08, 0.035)], 10, (x, 1.01, 0), "laranja")
    for k in range(5):
        m.caixa((0.04, 0.05, 0.05), (-0.1 + k * 0.05, 1.03, (k % 3) * 0.08 - 0.08), ("neon", "neon2", "luz_verde")[k % 3])
    m.tubo([(-0.6, 0.4, 0.31), (-0.35, 0.65, 0.31), (-0.1, 0.35, 0.31), (0.15, 0.7, 0.31), (0.4, 0.3, 0.31), (0.6, 0.5, 0.31)], 0.025, "luz_verde", 6)
    for s in (-1, 1):
        m.caixa((0.8, 1.9, 0.7), (s * 1.35, 0.95, 0), "carvao", quina=0.04)
        for y, r in ((0.55, 0.3), (1.25, 0.24), (1.7, 0.1)):
            m.torno([(r, 0), (r, 0.03), (r * 0.8, 0.03), (r * 0.25, -0.03), (0.01, 0.0)], 15, (s * 1.35, y, 0.35), ["aco_escuro", "aco_escuro", "breu", "aco"], (PI / 2, 0, 0))


def sauna():
    m = Modelo("fogareiro")
    m.caixa((0.9, 0.6, 0.7), (0, 0.35, 0), "ferro_velho", quina=0.06)
    m.caixa((0.6, 0.3, 0.04), (0, 0.32, 0.35), "magma")
    for k in range(4):
        m.caixa((0.03, 0.32, 0.05), (-0.2 + k * 0.135, 0.32, 0.36), "ferro_velho")
    for i in range(12):
        m.pedra(0.13, (-0.3 + (i % 4) * 0.2, 0.7 + (i // 8) * 0.12, -0.2 + (i // 4 % 2) * 0.24), ("basalto", "basalto2", "magma") if i % 3 == 0 else "basalto2", i + 1)
    m.cano(0.09, 0.09, 2.4, (0, 1.9, -0.28), "ferro_velho", lados=9)

    m = Modelo("arquibancada")   # dois degraus de ripas
    for k, (y, z) in enumerate(((0.45, 0.45), (0.95, -0.25))):
        for i in range(5):
            m.caixa((3.6, 0.05, 0.12), (0, y, z - 0.28 + i * 0.14), "madeira_clara")
        for x in (-1.7, 0, 1.7):
            m.caixa((0.1, y, 0.6), (x, y / 2, z), "madeira")

    m = Modelo("boneco_neve")   # derretendo, de toalha
    m.torno([(0.6, 0), (0.55, 0.03), (0.02, 0.05)], 14, mat="agua")
    m.bola(0.36, (0, 0.3, 0), "branco", (1.05, 0.85, 1), 13, 8)
    m.torno([(0.37, 0.18), (0.385, 0.42), (0.35, 0.45)], 14, mat=["vermelho", "branco"])
    m.bola(0.26, (0, 0.72, 0), "branco", (1, 0.95, 1), 12, 7)
    m.bola(0.2, (0.02, 1.05, 0.02), "branco", (1, 0.92, 1), 12, 7)
    for s in (-1, 1):
        m.bola(0.028, (s * 0.07 + 0.02, 1.09, 0.195), "preto", lados=7, aneis=4)
        m.tubo([(s * 0.22, 0.76, 0), (s * 0.45, 0.66, 0.1), (s * 0.55, 0.72, 0.16)], [0.024, 0.02, 0.012], "tronco", 5)
    m.torno([(0.035, 0), (0.005, 0.2)], 8, (0.02, 1.03, 0.2), "laranja", (PI / 2 + 0.35, 0, 0))
    m.torno([(0.17, 0), (0.17, 0.06), (0.12, 0.13), (0.01, 0.14)], 11, (0.02, 1.17, 0.0), "lona_azul", (0.0, 0, 0.1))

    m = Modelo("pinguim")   # sentado: assento em y = 0
    m.torno([(0.2, 0), (0.27, 0.12), (0.25, 0.4), (0.17, 0.62), (0.16, 0.72), (0.13, 0.84), (0.01, 0.89)], 14, mat="carvao")
    m.bola(0.2, (0, 0.28, 0.1), "branco", (0.95, 1.25, 0.95), 12, 8)
    m.bola(0.1, (0, 0.68, 0.08), "branco", (1.15, 0.85, 0.95), 10, 6)
    m.torno([(0.285, 0.05), (0.295, 0.24), (0.27, 0.26)], 14, (0, 0, 0.03), ["nuvem", "azul"])
    for s in (-1, 1):
        m.bola(0.022, (s * 0.055, 0.72, 0.165), "preto", lados=7, aneis=4)
        m.bola(0.15, (s * 0.26, 0.34, 0.02), "carvao", (0.3, 1.2, 0.7), 8, 5, (0, 0, s * 0.3))
        m.bola(0.09, (s * 0.12, 0.03, 0.32), "laranja", (0.9, 0.35, 1.3), 8, 4)
    m.bola(0.05, (0, 0.66, 0.2), "laranja", (0.8, 0.5, 1.5), 8, 5)

    m = Modelo("balde")
    m.torno([(0.15, 0), (0.2, 0.3), (0.18, 0.3), (0.16, 0.24)], 11, mat=["madeira", "ouro", "agua"])
    m.tubo([(0.05, 0.2, 0), (0.3, 0.55, 0.05)], 0.018, "madeira_clara", 6)


def cartorio():
    m = Modelo("guiche")   # 2,4 m; quem espera fica em +z
    m.caixa((2.4, 1.0, 0.6), (0, 0.5, 0), "madeira")
    m.caixa((2.5, 0.07, 0.75), (0, 1.03, 0.03), "madeira_clara")
    for x in (-1.15, 1.15):
        m.caixa((0.1, 1.3, 0.1), (x, 1.7, 0.1), "madeira_escura")
    m.caixa((2.5, 0.35, 0.12), (0, 2.4, 0.1), "madeira_escura")
    for x, n in ((-0.8, 9), (0.85, 14), (0.6, 5)):
        for k in range(n):
            m.caixa((0.24, 0.028, 0.32), (x + math.sin(k * 2.1) * 0.015, 1.08 + k * 0.03, -0.02), "branco" if k % 3 else "palha", (0, math.sin(k * 1.7) * 0.12, 0))

    m = Modelo("sapo")   # atendente, sentado atrás do guichê: olhos a 1,6 m
    m.torno([(0.3, 0.5), (0.4, 0.8), (0.36, 1.1), (0.2, 1.24)], 14, mat="branco", escala=(1, 1, 0.8))
    m.chapa([(-0.03, 1.18), (0.03, 1.18), (0.06, 0.86), (0, 0.78), (-0.06, 0.86)], 0.03, (0, 0, 0.32), "vermelho")
    m.bola(0.32, (0, 1.36, 0.04), "verde", (1.15, 0.72, 0.95), 14, 8)
    m.bola(0.26, (0, 1.24, 0.06), "folha3", (1.15, 0.5, 0.98), 12, 6)
    m.tubo([(-0.31, 1.33, 0.17), (-0.15, 1.27, 0.32), (0, 1.26, 0.345), (0.15, 1.27, 0.32), (0.31, 1.33, 0.17)], 0.014, "boca", 5)
    for s in (-1, 1):
        m.bola(0.12, (s * 0.17, 1.56, 0.06), "verde", lados=10, aneis=6)
        m.bola(0.09, (s * 0.17, 1.57, 0.12), "olho", lados=10, aneis=6)
        m.caixa((0.09, 0.024, 0.02), (s * 0.17, 1.55, 0.205), "preto")
        m.bola(0.123, (s * 0.17, 1.6, 0.06), "palma", (1.02, 0.7, 1.02), 10, 5)   # pálpebra de repartição
        m.tubo([(s * 0.33, 1.05, 0), (s * 0.46, 0.98, 0.2), (s * 0.3, 1.1, 0.42)], [0.08, 0.07, 0.055], "branco", 8)
        m.bola(0.08, (s * 0.28, 1.12, 0.46), "verde", (1.2, 0.5, 1.2), 8, 5)
    m.cano(0.03, 0.05, 0.16, (0.28, 1.2, 0.48), "madeira_escura")   # carimbo

    m = Modelo("cadeiras")   # três da sala de espera
    m.tubo([(-0.9, 0.34, 0), (0.9, 0.34, 0)], 0.035, "aco_escuro", 6)
    for x in (-0.62, 0, 0.62):
        m.caixa((0.52, 0.07, 0.5), (x, 0.44, 0.02), "laranja", quina=0.08)
        m.caixa((0.52, 0.5, 0.06), (x, 0.74, -0.25), "laranja", (-0.15, 0, 0))
    for x in (-0.75, 0.75):
        m.tubo([(x, 0.34, 0), (x, 0.02, 0)], 0.03, "aco_escuro", 6)
        m.tubo([(x, 0.03, -0.25), (x, 0.03, 0.25)], 0.03, "aco_escuro", 6)

    m = Modelo("senha")   # a máquina de senhas
    m.cano(0.04, 0.04, 1.0, (0, 0.5, 0), "aco_escuro")
    m.torno([(0.22, 0), (0.22, 0.04)], 12, mat="aco_escuro")
    m.caixa((0.34, 0.42, 0.2), (0, 1.18, 0), "vermelho", quina=0.04)
    m.caixa((0.14, 0.2, 0.02), (0, 1.0, 0.13), "branco", (0.3, 0, 0))


def achados():
    m = Modelo("guarda_chuva")
    m.tubo([(0, 0, 0), (0, 0.9, 0)], 0.015, "aco", 5)
    m.torno([(0.09, 0.2), (0.05, 0.75), (0.01, 0.85)], 8, mat=["azul", "vermelho"])
    m.tubo([(0, 0, 0), (0, -0.08, 0), (0.05, -0.12, 0), (0.1, -0.07, 0)], 0.02, "madeira", 6)
    m = Modelo("meia")
    m.tubo([(0, 0.34, 0), (0, 0.12, 0), (0.02, 0.05, 0.03), (0.02, 0.05, 0.2)], [0.065, 0.06, 0.07, 0.05], "branco", 9)
    for y in (0.24, 0.29):
        m.torno([(0.069, 0), (0.069, 0.025)], 9, (0, y, 0), "vermelho")
    m = Modelo("chaveiro")
    m.tubo([(math.cos(k * PI / 5) * 0.08, 0.28 + math.sin(k * PI / 5) * 0.08, 0) for k in range(11)], 0.012, "aco", 5)
    for k, cor in enumerate(("ouro", "prata", "cobre")):
        m.caixa((0.03, 0.2, 0.015), (-0.05 + k * 0.05, 0.12, 0.01 * k), cor, (0, 0, -0.25 + k * 0.25))
        m.caixa((0.05, 0.03, 0.015), (-0.075 + k * 0.075, 0.04, 0.01 * k), cor)
    m = Modelo("dentadura")
    for y, s in ((0.06, 1), (0.17, -1)):
        m.tubo([(math.cos(k * PI / 6) * 0.13, y, math.sin(k * PI / 6) * 0.14) for k in range(7)], 0.035, "rosa", 7)
        for k in range(7):
            m.caixa((0.045, 0.05, 0.03), (math.cos(k * PI / 6) * 0.135, y + s * 0.035, math.sin(k * PI / 6) * 0.145), "olho", (0, PI / 2 - k * PI / 6, 0))
    m = Modelo("toupeira")   # atendente com boné: em pé, 1,5 m
    m.torno([(0.26, 0), (0.42, 0.25), (0.42, 0.7), (0.3, 1.05), (0.25, 1.2), (0.12, 1.38), (0.01, 1.4)], 15, mat="carvao2")
    m.torno([(0.435, 0.28), (0.435, 0.7), (0.33, 1.0)], 15, mat="avental")
    m.caixa((0.18, 0.1, 0.02), (0.15, 0.82, 0.385), "branco")
    m.bola(0.15, (0, 1.14, 0.24), "pele", (1, 0.75, 1.2), 11, 6)
    m.bola(0.06, (0, 1.17, 0.42), "rosa", lados=9, aneis=5)
    for s in (-1, 1):
        m.torno([(0.09, 0), (0.09, 0.03)], 12, (s * 0.105, 1.28, 0.2), "breu", (PI / 2 - 0.2, 0, 0))   # óculos escuros
        m.tubo([(s * 0.38, 0.8, 0.05), (s * 0.5, 0.78, 0.25), (s * 0.35, 1.0, 0.42)], [0.09, 0.08, 0.07], "carvao2", 8)
        for k in range(3):
            m.torno([(0.022, 0), (0.004, 0.1)], 5, (s * (0.29 + k * 0.06), 1.02, 0.46), "pele", (PI / 2, 0, 0))
        for k in range(2):
            m.tubo([(s * 0.1, 1.12 + k * 0.03, 0.36), (s * 0.28, 1.1 + k * 0.07, 0.38)], 0.006, "preto", 4)
    m.torno([(0.23, 0), (0.22, 0.1), (0.01, 0.16)], 13, (0, 1.33, 0), "vermelho")
    m.caixa((0.3, 0.03, 0.22), (0, 1.35, 0.27), "vermelho", quina=0.06)


bar()
baile()
sauna()
cartorio()
achados()
