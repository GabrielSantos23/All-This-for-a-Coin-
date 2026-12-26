"""O que mora no buraco: tralhas, minérios, cogumelos, ruínas, a moeda e as seis descobertas."""
from formas import *


def tralhas():
    m = Modelo("minhoca")
    m.tubo([(-0.13, 0.02, 0), (-0.08, 0.05, 0.03), (-0.02, 0.02, 0), (0.04, 0.05, -0.03), (0.1, 0.06, 0), (0.125, 0.1, 0.01)], [0.012, 0.03, 0.034, 0.034, 0.036, 0.03], "minhoca", 9)
    m.tubo([(-0.035, 0.028, 0.0), (-0.01, 0.028, 0.0)], 0.04, "rosa", 9)
    for z in (-0.017, 0.025):
        m.bola(0.017, (0.143, 0.115, z), "olho", lados=8, aneis=5)
        m.bola(0.008, (0.157, 0.117, z), "preto", lados=6, aneis=4)
    m = Modelo("latinha")
    m.torno([(0.05, -0.115), (0.068, -0.1), (0.07, -0.03), (0.062, 0.0), (0.071, 0.03), (0.07, 0.09), (0.052, 0.112)], 12, mat=["aco", "vermelho", "vermelho", "branco", "vermelho", "aco"])
    m.torno([(0.02, 0), (0.02, 0.006)], 8, (0.012, 0.113, 0), "aco_escuro", escala=(1.4, 1, 0.8))
    m = Modelo("garrafa")
    m.torno([(0.05, -0.14), (0.07, -0.12), (0.07, 0.04), (0.03, 0.11), (0.026, 0.2), (0.034, 0.205), (0.034, 0.225)], 11, mat="garrafa")
    m.torno([(0.0725, -0.07), (0.0725, 0.02)], 11, mat="palha")
    m.torno([(0.022, 0.22), (0.026, 0.26)], 8, mat="madeira_clara")
    m = Modelo("trilobita")
    m.bola(0.12, (0, 0, -0.11), "osso", (1.15, 0.5, 0.75), 12, 6)
    for i in range(6):
        w = 0.125 - i * 0.014
        m.tubo([(-w, -0.02, -0.05 + i * 0.043), (0, 0.045 - i * 0.004, -0.06 + i * 0.043), (w, -0.02, -0.05 + i * 0.043)], [0.012, 0.028, 0.012], "osso" if i % 2 else "calcario", 7)
    for s in (-1, 1):
        m.bola(0.026, (s * 0.07, 0.05, -0.13), "calcario2", lados=8)
        m.tubo([(s * 0.05, 0.0, -0.19), (s * 0.12, 0.05, -0.27)], [0.01, 0.004], "calcario2", 5)
    m = Modelo("geodo")
    m.torno([(0.02, -0.17), (0.13, -0.12), (0.18, -0.02), (0.17, 0.05), (0.13, 0.05), (0.1, -0.01)], 9, mat=["rocha", "rocha", "rocha", "branco", "geodo"])
    for i in range(6):
        a = i * PI / 3
        m.ponta(0.035, 0.12 + 0.04 * (i % 2), (math.cos(a) * 0.07, -0.02, math.sin(a) * 0.07), (math.sin(a) * 0.5, 0, -math.cos(a) * 0.5), "geodo")
    m.ponta(0.045, 0.2, (0, -0.02, 0), (0, 0, 0), "geodo")
    m = Modelo("reliquia")
    m.torno([(0.13, 0), (0.12, 0.035), (0.045, 0.07), (0.04, 0.12), (0.13, 0.19), (0.15, 0.27), (0.14, 0.29), (0.12, 0.27), (0.05, 0.2)], 12, mat="ouro")
    for s in (-1, 1):
        m.tubo([(s * 0.12, 0.2, 0), (s * 0.21, 0.23, 0), (s * 0.21, 0.29, 0), (s * 0.14, 0.27, 0)], 0.016, "ouro", 7)
    for i in range(5):
        a = i * 2 * PI / 5
        m.bola(0.024, (math.cos(a) * 0.143, 0.235, math.sin(a) * 0.143), "iris", lados=8)
    m = Modelo("moeda")   # um real, em pé
    m.torno([(0.135, -0.017), (0.15, -0.01), (0.15, 0.01), (0.135, 0.017), (0.095, 0.014)], 24, mat=["ouro", "ouro", "ouro", "ouro"], rot=(PI / 2, 0, 0))
    m.torno([(0.095, -0.0155), (0.095, 0.0155)], 20, mat="prata", rot=(PI / 2, 0, 0))
    for s in (-1, 1):   # o 1 em relevo, dos dois lados
        m.chapa([(-0.012 * s, 0.055), (-0.04 * s, 0.03), (-0.03 * s, 0.018), (-0.012 * s, 0.03), (-0.012 * s, -0.04), (-0.032 * s, -0.04), (-0.032 * s, -0.056), (0.032 * s, -0.056), (0.032 * s, -0.04), (0.012 * s, -0.04), (0.012 * s, 0.055)], 0.006, (0, 0, s * 0.0165), "ouro")


def minerios():
    def cacho(nome, cores, semente, torto=0.2):
        m = Modelo(nome)
        rng = random.Random(semente)
        for i in range(5):
            a = i * 2.4
            d = 0.0 if i == 0 else 0.15
            m.pedra(0.17 if i == 0 else 0.1, (math.cos(a) * d, 0.04 + (0.05 if i == 0 else 0), math.sin(a) * d), cores, semente + i, (1, 0.9, 1), 1, torto, (0, rng.random() * 3, 0))
    cacho("carvao", ("carvao", "carvao", "carvao2"), 2)
    cacho("cobre", ("cobre", "cobre", "azinhavre"), 12)
    cacho("ferro", ("ferro", "ferro2"), 22, 0.3)
    cacho("ouro", ("ouro",), 32, 0.12)
    m = Modelo("cristal")
    for i, (h, inc) in enumerate(((0.62, 0), (0.42, 0.45), (0.36, 0.6), (0.46, 0.4), (0.28, 0.75), (0.32, 0.65))):
        a = i * 2.2
        m.ponta(0.085 if i == 0 else 0.06, h, (math.cos(a) * 0.06 * (i > 0), -0.05, math.sin(a) * 0.06 * (i > 0)), (math.sin(a) * inc, 0, -math.cos(a) * inc), "cristal" if i % 2 == 0 else "cristal2", 6)


def cogumelos():
    for nome, cor, alt, r in (("cogumelo1", "cogumelo_verde", 0.55, 0.32), ("cogumelo2", "cogumelo_roxo", 0.85, 0.26)):
        m = Modelo(nome)
        for dx, dz, e in ((0, 0, 1.0), (0.3, 0.12, 0.5), (-0.2, 0.26, 0.36)):
            h, q = alt * e, r * (0.4 + 0.6 * e)
            m.tubo([(dx, -0.08, dz), (dx + 0.04 * e, h * 0.5, dz), (dx, h, dz)], [0.1 * e + 0.02, 0.065 * e + 0.01, 0.055 * e + 0.01], "talo", 9)
            topo = q * (1.15 if nome == "cogumelo2" else 0.72)
            m.torno([(0.05 * e, h - 0.03), (q * 0.96, h - q * 0.12), (q, h), (q * 0.86, h + topo * 0.5), (q * 0.5, h + topo * 0.9), (0.01, h + topo)], 13, (dx, 0, dz), ["lamela", cor, cor, cor, cor])
            for k in range(6 if e == 1 else 0):
                a = k * PI / 3 + 0.3
                m.bola(0.045 - 0.012 * (k % 2), (dx + math.cos(a) * q * 0.72, h + topo * 0.66, dz + math.sin(a) * q * 0.72), "olho", (1, 0.7, 1), 8, 4)


def ruinas():
    m = Modelo("coluna")   # quebrada, 2,2 m
    m.caixa((1.1, 0.22, 1.1), (0, 0.11, 0), "calcario2", quina=0.08)
    m.torno([(0.46, 0.22), (0.48, 0.32), (0.38, 0.4)], 12, mat="ouro")
    for k in range(3):
        m.torno([(0.36, 0), (0.395, 0.04), (0.38, 0.5), (0.34, 0.54)], 12, (0.03 * (k % 2), 0.4 + k * 0.54, 0.02 * k), "calcario" if k % 2 else "calcario2", (0, k * 0.4, 0.03 * k))
    m.torno([(0.35, 0), (0.33, 0.16), (0.05, 0.34)], 7, (0.04, 2.0, 0.04), "calcario", (0.18, 0, 0.12))
    m.torno([(0.36, -0.3), (0.38, -0.25), (0.38, 0.25), (0.35, 0.3)], 12, (0.95, 0.36, 0.5), "calcario", (0.05, 0.5, PI / 2))
    m = Modelo("arco")   # 2,6 m de vão
    for s in (-1, 1):
        m.caixa((0.8, 0.25, 0.8), (s * 1.3, 0.125, 0), "calcario2", quina=0.07)
        for k in range(4):
            m.caixa((0.6, 0.48, 0.6), (s * (1.3 + 0.015 * (k % 2)), 0.49 + k * 0.49, 0), "calcario" if k % 2 else "calcario2", (0, 0.05 * (k - 1), 0), quina=0.05)
        m.caixa((0.78, 0.16, 0.76), (s * 1.3, 2.28, 0), "ouro", quina=0.05)
    for k in range(8):   # falta uma pedra
        a = PI * (k + 0.5) / 8
        if k == 2:
            continue
        m.caixa((0.56, 0.5, 0.58), (math.cos(a) * 1.3, 2.38 + math.sin(a) * 1.3, 0), "ladrilho" if k % 2 else "calcario", (0, 0, a), (1, 1), 0.05)
    m.caixa((0.5, 0.46, 0.5), (0.35, 0.2, 0.9), "ladrilho", (0.4, 0.7, 0.2), quina=0.05)
    m = Modelo("anfora")
    m.torno([(0.14, 0), (0.18, 0.05), (0.36, 0.42), (0.33, 0.68), (0.16, 0.84), (0.15, 0.94), (0.24, 1.0), (0.2, 1.0), (0.12, 0.9)], 13, mat=["manto", "manto", "ladrilho", "manto", "manto", "ouro", "ouro", "preto"])
    for s in (-1, 1):
        m.tubo([(s * 0.18, 0.92, 0), (s * 0.38, 0.88, 0), (s * 0.38, 0.72, 0), (s * 0.31, 0.62, 0)], 0.032, "manto", 7)
    m = Modelo("idolo")   # estátua de alguém surpreso com uma moeda
    m.caixa((1.0, 0.35, 1.0), (0, 0.175, 0), "calcario2", topo=(0.9, 0.9), quina=0.08)
    m.caixa((0.72, 0.85, 0.56), (0, 0.77, 0), "ladrilho", topo=(1.12, 1.05), quina=0.09)
    m.caixa((0.95, 0.9, 0.72), (0, 1.62, 0), "ladrilho", topo=(0.9, 0.9), quina=0.13)
    m.caixa((1.05, 0.2, 0.82), (0, 2.12, 0), "ouro", quina=0.13)
    for s in (-1, 1):
        m.torno([(0.17, 0), (0.17, 0.06), (0.11, 0.08)], 12, (s * 0.22, 1.76, 0.33), ["ouro", "luz_verde"], (PI / 2, 0, 0))
        m.tubo([(s * 0.42, 1.1, 0), (s * 0.56, 0.85, 0.15), (s * 0.3, 0.82, 0.36)], [0.12, 0.12, 0.1], "ladrilho", 7)
    m.caixa((0.18, 0.3, 0.2), (0, 1.58, 0.36), "calcario", topo=(0.6, 0.6))
    m.torno([(0.12, 0), (0.12, 0.08)], 12, (0, 1.32, 0.33), "preto", (PI / 2, 0, 0), (1, 1, 1.2))
    m.torno([(0.19, 0), (0.19, 0.06)], 16, (0, 0.88, 0.42), "ouro", (PI / 2, 0, 0))


def descobertas():
    # 1. Dinossauro de brinquedo.
    m = Modelo("achado1")
    m.tubo([(-0.24, 0.1, 0), (-0.14, 0.13, 0), (0, 0.18, 0), (0.09, 0.24, 0), (0.12, 0.33, 0)], [0.012, 0.05, 0.095, 0.075, 0.05], "verde", 10)
    m.bola(0.075, (0.15, 0.36, 0), "verde", (1.35, 0.9, 0.95), 10, 6)
    m.caixa((0.09, 0.012, 0.08), (0.2, 0.335, 0), "branco")
    for z in (-1, 1):
        m.bola(0.022, (0.16, 0.405, z * 0.045), "olho", lados=8)
        m.bola(0.011, (0.17, 0.407, z * 0.06), "preto", lados=6, aneis=4)
        m.tubo([(-0.01, 0.14, z * 0.06), (0.02, 0.07, z * 0.075), (0.0, 0.0, z * 0.075)], [0.05, 0.036, 0.034], "verde", 8)
        m.bola(0.035, (0.025, 0.015, z * 0.075), "folha2", (1.4, 0.5, 1), 8, 4)
        m.tubo([(0.1, 0.23, z * 0.055), (0.16, 0.21, z * 0.06)], [0.018, 0.012], "verde", 6)
    for i in range(5):
        m.torno([(0.026, 0), (0.002, 0.055)], 5, (-0.15 + i * 0.055, 0.17 + i * 0.026, 0), "laranja", (0, 0, 0.5 - i * 0.12), (1, 1, 0.5))
    # 2. Controle remoto fossilizado.
    m = Modelo("achado2")
    m.pedra(0.2, (0, 0.13, -0.02), "pedra", 8, (1.15, 0.65, 0.9), 2, 0.06)
    m.quadro = lugar((0.0, 0.22, 0.04), (0.75, 0.25, 0.12))
    m.caixa((0.14, 0.05, 0.36), (0, 0, 0), "osso", quina=0.02)
    m.caixa((0.035, 0.02, 0.025), (0.04, 0.03, -0.145), "vermelho")
    for i in range(9):
        m.caixa((0.024, 0.02, 0.022), (-0.038 + 0.038 * (i % 3), 0.028, -0.09 + 0.042 * (i // 3)), "calcario2")
    m.torno([(0.035, 0), (0.03, 0.016)], 10, (0, 0.022, 0.085), "calcario2")
    m.quadro = Matrix.Identity(4)
    # 3. Crânio de tiranossauro com óculos.
    m = Modelo("achado3")
    m.tubo([(-0.2, 0.26, 0), (-0.08, 0.29, 0), (0.08, 0.24, 0), (0.24, 0.19, 0)], [0.1, 0.14, 0.105, 0.065], "osso", 10, (0.9, 1))
    m.tubo([(-0.17, 0.14, 0), (0.02, 0.07, 0), (0.22, 0.075, 0)], [0.05, 0.06, 0.045], "osso", 9, (1.25, 0.7))
    for z in (-1, 1):
        m.bola(0.045, (-0.04, 0.32, z * 0.105), "preto", (1.1, 1, 0.5), 10, 5)
        m.bola(0.018, (0.24, 0.225, z * 0.035), "preto", lados=7, aneis=4)
        for k in range(4):
            m.torno([(0.016, 0), (0.002, -0.05)], 5, (0.06 + k * 0.055, 0.165 - k * 0.008, z * (0.07 - k * 0.009)), "branco")
            m.torno([(0.014, 0), (0.002, 0.04)], 5, (0.05 + k * 0.05, 0.1, z * (0.055 - k * 0.006)), "branco")
        m.tubo([(-0.02 + math.cos(a * PI / 6) * 0.072, 0.325 + math.sin(a * PI / 6) * 0.072, z * 0.15) for a in range(13)], 0.0125, "vermelho", 6, cima=(0, 0, 1))
        m.tubo([(-0.09, 0.335, z * 0.15), (-0.27, 0.32, z * 0.12)], 0.011, "vermelho", 6)
    m.tubo([(0.05, 0.335, -0.15), (0.1, 0.36, 0), (0.05, 0.335, 0.15)], 0.012, "vermelho", 6)
    # 4. Telefone de disco.
    m = Modelo("achado4")
    m.caixa((0.36, 0.15, 0.3), (0, 0.09, 0), "vermelho", topo=(0.62, 0.55), quina=0.05)
    m.torno([(0.09, 0), (0.09, 0.02), (0.035, 0.025)], 14, (0, 0.125, 0.105), ["branco", "branco", "ouro"], (0.62, 0, 0))
    m.quadro = lugar((0, 0.125, 0.105), (0.62, 0, 0))
    for i in range(9):
        a = i * 2 * PI / 11
        m.torno([(0.014, 0.02), (0.014, 0.027)], 7, (math.cos(a) * 0.064, 0, math.sin(a) * 0.064), "preto")
    m.quadro = Matrix.Identity(4)
    m.tubo([(-0.2, 0.21, -0.03), (-0.1, 0.27, -0.03), (0.1, 0.27, -0.03), (0.2, 0.21, -0.03)], [0.04, 0.03, 0.03, 0.04], "vermelho", 9)
    for s in (-1, 1):
        m.torno([(0.062, 0), (0.055, 0.045)], 10, (s * 0.195, 0.175, -0.03), "vermelho")
        m.caixa((0.04, 0.05, 0.05), (s * 0.07, 0.19, -0.03), "aco")
    m.tubo([(-0.2, 0.18, -0.03), (-0.27, 0.08, 0.0), (-0.24, 0.03, 0.08), (-0.17, 0.04, 0.09)], 0.012, "preto", 6)
    # 5. Disco voador de bolso.
    m = Modelo("achado5")
    m.torno([(0.06, 0.1), (0.2, 0.15), (0.24, 0.18), (0.2, 0.21), (0.1, 0.245)], 16, mat=["aco_escuro", "aco", "aco", "aco"])
    m.torno([(0.1, 0.235), (0.095, 0.29), (0.06, 0.335), (0.01, 0.35)], 12, mat="vidro")
    m.bola(0.042, (0, 0.27, 0.075), "luz_verde", (1, 1.15, 0.7), 9, 5)
    for i in range(8):
        a = i * PI / 4
        m.bola(0.02, (math.cos(a) * 0.222, 0.165, math.sin(a) * 0.222), "luz" if i % 2 else "luz_verde", lados=7, aneis=4)
    for i in range(3):
        a = i * 2 * PI / 3 + 0.5
        m.tubo([(math.cos(a) * 0.09, 0.13, math.sin(a) * 0.09), (math.cos(a) * 0.17, 0.0, math.sin(a) * 0.17)], 0.012, "aco_escuro", 6)
        m.bola(0.022, (math.cos(a) * 0.17, 0.012, math.sin(a) * 0.17), "vermelho", (1, 0.5, 1), 8, 4)
    # 6. Estátua antiga de você, com a colher.
    m = Modelo("achado6")
    m.caixa((0.3, 0.07, 0.24), (0, 0.035, 0), "calcario2", quina=0.03)
    m.caixa((0.16, 0.025, 0.012), (0, 0.035, 0.122), "ouro")
    for s in (-1, 1):
        m.tubo([(s * 0.045, 0.07, 0), (s * 0.045, 0.2, 0)], [0.036, 0.034], "ouro", 8)
        m.bola(0.035, (s * 0.048, 0.08, 0.025), "ouro", (0.9, 0.6, 1.4), 8, 4)
    m.torno([(0.075, 0.17), (0.09, 0.24), (0.075, 0.33), (0.03, 0.36)], 11, mat="ouro", escala=(1, 1, 0.8))
    m.bola(0.09, (0, 0.44, 0), "ouro", (1, 1.02, 0.95), 11, 7)
    m.bola(0.024, (0, 0.435, 0.088), "ouro", lados=8)
    for s in (-1, 1):
        m.bola(0.017, (s * 0.034, 0.465, 0.076), "iris", lados=8)
    m.tubo([(-0.07, 0.32, 0), (-0.14, 0.24, 0.03), (-0.1, 0.19, 0.07)], [0.03, 0.027, 0.026], "ouro", 7)
    m.tubo([(0.07, 0.32, 0), (0.15, 0.36, 0.03), (0.16, 0.45, 0.05)], [0.03, 0.027, 0.028], "ouro", 7)
    m.tubo([(0.16, 0.38, 0.05), (0.165, 0.56, 0.05)], 0.01, "prata", 6)
    m.bola(0.035, (0.166, 0.59, 0.05), "prata", (0.9, 1.35, 0.4), 9, 5)


tralhas()
minerios()
cogumelos()
ruinas()
descobertas()
