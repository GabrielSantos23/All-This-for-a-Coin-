"""Vizinho e morador da cidade perdida. Cabeça grande, nariz maior ainda. Olham para +z."""
from formas import *


def olhos(m, pai, y, z, afasta, r, iris="preto", palpebra=None):
    for s in (-1, 1):
        m.bola(r, (s * afasta, y, z), "olho", (0.85, 1.12, 0.55), 12, 7)
        m.bola(r * 0.5, (s * afasta * 0.86, y - r * 0.05, z + r * 0.42), iris, (0.9, 1.1, 0.5), 9, 5)
        if iris != "preto":
            m.bola(r * 0.26, (s * afasta * 0.86, y - r * 0.05, z + r * 0.62), "preto", (0.9, 1.1, 0.5), 7, 4)
        if palpebra:   # meia pálpebra: nada o surpreende
            m.torno([(r * 1.08, 0), (r * 0.98, r * 0.55), (r * 0.6, r * 0.98), (0.001, r * 1.18)], 12, (s * afasta, y + r * 0.12, z - 0.002), palpebra, (0, 0, s * -0.1), (0.88, 1, 0.62))


def olhar(m, pai, x, y, z, r):
    """Olhos que o jogo troca: abertos (com as pupilas soltas), fechados e apertados de rir."""
    def bolas(cor):
        for s in (-1, 1):
            m.bola(r, (s * x, y, z), cor, (0.94, 1.14, 0.72), 18, 12)
    def riscos(alto):
        bolas("pele")
        for s in (-1, 1):
            m.tubo([(s * x + math.cos(PI * k / 8) * r * 0.72, y - r * 0.1 + math.sin(PI * k / 8) * alto * r, z + r * 0.665 + math.sin(PI * k / 8) * r * 0.08) for k in range(9)], [r * 0.065] + [r * 0.135] * 7 + [r * 0.065], "tinta", 7)
    m.parte("olhos_abre", (0, y, z), pai)
    bolas("olho")
    m.parte("pupilas", (0, y, z), "olhos_abre")
    for s in (-1, 1):
        px = s * (x - r * 0.15)
        m.bola(r * 0.51, (px, y - r * 0.05, z + r * 0.55), "preto", (0.88, 1.18, 0.48), 14, 9)
        m.bola(r * 0.17, (px + r * 0.15, y + r * 0.2, z + r * 0.79), "olho", (1, 1, 0.5), 9, 6)
    m.parte("olhos_fecha", (0, y, z), pai)
    riscos(-0.33)
    m.parte("olhos_ri", (0, y, z), pai)
    riscos(0.55)


def vizinho():
    m = Modelo("vizinho")   # em pé num engradado, do lado de lá do muro
    m.caixa((0.9, 0.5, 0.6), (0, 0.25, 0), "amarelo")
    m.torno([(0.1, 1.0), (0.27, 1.04), (0.37, 1.14), (0.42, 1.27)], 28, mat="lona_azul", escala=(1, 1, 0.86))
    for x in (-0.18, 0.18):
        m.tubo([(x, 0.5, 0), (x, 0.95, 0), (x, 1.2, 0)], [0.11, 0.13, 0.17], "lona_azul", 16)
        m.bola(0.15, (x, 0.56, 0.08), "pele", (0.8, 0.5, 1.3), 14, 8)
        m.varre([(x, 0.51, -0.14), (x, 0.51, 0.3)], [(0.24, 0.03, 0.01), (0.27, 0.03, 0.01)], "azul", "azul")
    # Tronco numa massa só: peito, ombros, pescoço e o braço dele apoiado no muro.
    corpo = [([(-0.09, 1.88, 0.0), (0.09, 1.88, 0.0)], [0.285, 0.285]), ([(-0.3, 2.03, 0), (0.3, 2.03, 0)], [0.135, 0.135]), ([(0, 2.02, 0), (0, 2.3, 0.01)], [0.19, 0.16])]
    corpo.append(([(0.31, 2.03, 0), (0.53, 1.93, 0.09), (0.6, 1.94, 0.28), (0.57, 2.12, 0.48)], [0.135, 0.125, 0.11, 0.078]))
    corpo.append(([(0.565, 2.13, 0.5), (0.555, 2.17, 0.58)], [0.075, 0.085]))
    for k in range(4):
        x = 0.462 + k * 0.062
        corpo.append(([(0.51 + k * 0.03, 2.18, 0.6), (x, 2.205, 0.69), (x - 0.004, 2.165, 0.755)], [0.045, 0.036, 0.03]))
    corpo.append(([(0.51, 2.15, 0.55), (0.44, 2.16, 0.6), (0.425, 2.145, 0.66)], [0.045, 0.036, 0.03]))
    pele = m.fundido(corpo, "pele", 0.011, 7)
    # Regata em cima de uma barriga de respeito.
    m.torno([(0.3, 1.1), (0.43, 1.19), (0.49, 1.34), (0.507, 1.5), (0.482, 1.68), (0.425, 1.84), (0.352, 1.965), (0.335, 1.972), (0.3, 1.93)], 32, mat="regata", escala=(1, 1, 0.86))
    m.torno([(0.425, 1.14), (0.445, 1.16), (0.44, 1.18)], 32, mat="punho", escala=(1, 1, 0.86))
    m.bola(0.02, (0, 1.47, 0.436), "sombra_pano", (1, 1.2, 0.3), 10, 6)   # o umbigo marca o pano
    for s in (-1, 1):
        alca = [(s * 0.215, 1.84, 0.255)]
        for k in range(9):
            d = Vector((0, math.sin(0.25 + k * 0.33), math.cos(0.25 + k * 0.33)))
            alca.append(tuple(pele.ray_cast(Vector((s * 0.215, 1.92, 0)) + d * 0.8, -d)[0] + d * 0.006))
        m.tubo(alca + [(s * 0.215, 1.84, -0.255)], 0.06, "regata", 10, (1, 0.35))
    for k, x in enumerate((-0.05, -0.02, 0.015, 0.045)):   # pelos de peito e uma corrente de ouro
        m.tubo([(x, 1.985, 0.262), (x * 1.3, 2.02, 0.285), (x * 1.5 + 0.012, 2.045, 0.262)], [0.007, 0.009, 0.003], "bigode", 6)
    colar = []
    for k in range(13):
        a = PI * (k / 12 - 0.5) * 1.05
        d = Vector((math.sin(a), 0, math.cos(a)))
        q = pele.ray_cast(Vector((0, 2.19 - 0.09 * math.cos(a), 0)) + d * 0.32, -d)[0]
        colar.append(tuple(q + d * 0.007))
    m.tubo(colar, 0.0125, "ouro", 7)
    m.torno([(0.034, 0), (0.04, 0.007), (0.034, 0.014)], 16, tuple(Vector(colar[6]) + Vector((0, -0.045, 0.012))), "ouro", (PI / 2 - 0.5, 0, 0))
    d = (Vector((0.57, 2.12, 0.48)) - Vector((0.6, 1.94, 0.28))).normalized()   # relógio
    m.tubo([Vector((0.578, 2.07, 0.425)) - d * 0.022, Vector((0.578, 2.07, 0.425)) + d * 0.022], 0.094, "couro", 18)
    # Braço do café: sobe sozinho a cada gole.
    m.parte("braco", (-0.36, 2.08, 0.02))
    braco = [([(-0.31, 2.04, 0.01), (-0.57, 1.92, 0.1), (-0.61, 1.92, 0.23), (-0.44, 2.13, 0.43)], [0.135, 0.125, 0.112, 0.08]), ([(-0.43, 2.14, 0.44), (-0.385, 2.21, 0.5)], [0.08, 0.085])]
    for k in range(4):
        y = 2.145 + k * 0.05
        braco.append(([(-0.4, y, 0.53), (-0.345, y + 0.003, 0.645), (-0.25, y + 0.003, 0.682), (-0.19, y, 0.655)], [0.04, 0.034, 0.033, 0.027]))
    braco.append(([(-0.37, 2.22, 0.47), (-0.3, 2.27, 0.45), (-0.22, 2.27, 0.465)], [0.045, 0.036, 0.029]))
    m.fundido(braco, "pele", 0.0085, 5)
    m.parte("caneca", (-0.27, 2.24, 0.56), "braco")   # some da mão quando ele atira o café
    m.torno([(0.08, 0), (0.095, 0.012), (0.1, 0.03), (0.1, 0.2), (0.096, 0.21), (0.088, 0.2), (0.085, 0.175)], 24, (-0.27, 2.14, 0.56), ["vermelho", "vermelho", "vermelho", "branco", "branco", "branco", "tronco"])
    m.tubo([(-0.18, 2.3, 0.58), (-0.125, 2.305, 0.6), (-0.1, 2.26, 0.61), (-0.115, 2.2, 0.605), (-0.18, 2.185, 0.58)], 0.018, "vermelho", 9)
    # Cabeça: papada larga, testa menor, orelhas na mesma massa.
    c = "cabeca"
    m.parte(c, (0, 2.26, 0))
    massa = [([(-0.1, 2.46, 0.02), (0.1, 2.46, 0.02)], [0.235, 0.235]), ([(-0.06, 2.72, 0), (0.06, 2.72, 0)], [0.25, 0.25]), ([(-0.07, 2.34, 0.07), (0.07, 2.34, 0.07)], [0.17, 0.17])]
    for s in (-1, 1):
        massa.append(([(s * 0.3, 2.6, -0.01), (s * 0.36, 2.625, -0.03)], [0.065, 0.075]))
    m.fundido(massa, "pele", 0.012, 9)
    for s in (-1, 1):
        m.bola(0.04, (s * 0.397, 2.625, 0.015), "nariz", (0.6, 1, 0.7), 12, 7)
        m.bola(0.066, (s * 0.235, 2.505, 0.2), "nariz", (1, 0.75, 0.42), 14, 8, (0, s * 0.62, 0))
        # Cabelo ralo só dos lados.
        m.fundido([([(s * 0.3, 2.76, 0.08), (s * 0.312, 2.7, -0.06), (s * 0.2, 2.68, -0.215), (0, 2.67, -0.25)], [0.035, 0.05, 0.055, 0.055])], "bigode", 0.01, 5)
    m.fundido([([(0, 2.62, 0.27), (0, 2.57, 0.345)], [0.075, 0.108]), ([(-0.065, 2.555, 0.3), (0.065, 2.555, 0.3)], [0.062, 0.062])], "nariz", 0.009, 5)
    olhar(m, c, 0.112, 2.72, 0.2, 0.112)
    m.parte(c)
    # Bigodão de vassoura com as pontas viradas.
    m.fundido([([(0, 2.468, 0.325), (s * 0.09, 2.462, 0.33), (s * 0.19, 2.425, 0.27), (s * 0.27, 2.43, 0.2), (s * 0.315, 2.475, 0.165)], [0.055, 0.062, 0.05, 0.028, 0.01]) for s in (-1, 1)], "bigode", 0.008, 4)
    # Chapéu de palha empurrado para trás: a testa e as sobrancelhas ficam livres.
    m.torno([(0.02, 0.29), (0.13, 0.285), (0.2, 0.25), (0.235, 0.17), (0.262, 0.07), (0.272, 0.02), (0.4, -0.005), (0.52, 0.03), (0.535, 0.015), (0.4, -0.03), (0.26, -0.02)], 32, (0, 2.885, -0.05), ["palha", "palha", "palha", "palha", "fita", "palha", "palha", "madeira_clara", "palha", "palha"], (-0.24, 0, 0), (1.1, 1, 1))
    for s, lado in ((-1, "e"), (1, "d")):   # uma de cada vez: é nelas que o humor aparece
        m.parte("sobrancelha_" + lado, (s * 0.125, 2.865, 0.26), c)
        m.fundido([([(s * 0.04, 2.878, 0.285), (s * 0.125, 2.89, 0.272), (s * 0.225, 2.842, 0.205)], [0.026, 0.034, 0.014])], "bigode", 0.006, 3)
    # Três bocas embaixo do bigode; o jogo mostra uma.
    z = 0.262
    m.parte("boca_ri", (0, 2.37, z), c)
    meia = [(math.cos(PI + PI * k / 14) * 0.125, math.sin(PI + PI * k / 14) * 0.1) for k in range(15)]
    m.chapa(meia, 0.05, (0, 2.42, z - 0.012), "boca")
    m.varre([(0, 2.385, z + 0.012), (0, 2.42, z + 0.012)], [(0.2, 0.02, 0.004), (0.22, 0.02, 0.004)], "olho", "olho")
    m.bola(0.055, (0, 2.34, z + 0.008), "lingua", (1.2, 0.45, 0.3), 12, 7)
    m.parte("boca_brava", (0, 2.37, z), c)
    m.caixa((0.21, 0.09, 0.06), (0, 2.37, z - 0.012), "boca", quina=0.02)
    for k in range(4):
        for j in (-1, 1):
            m.caixa((0.043, 0.034, 0.02), (-0.072 + k * 0.048, 2.37 + j * 0.0185, z + 0.014), "olho")
    m.parte("boca_susto", (0, 2.37, z), c)
    m.bola(0.068, (0, 2.365, z - 0.004), "boca", (0.85, 1.15, 0.5), 16, 9)


def vendedor():
    m = Modelo("vendedor")   # atrás do balcão: só se vê da cintura para cima
    m.tubo([(-0.12, 0, 0), (-0.12, 0.8, 0)], 0.1, "lona_azul", 8)
    m.tubo([(0.12, 0, 0), (0.12, 0.8, 0)], 0.1, "lona_azul", 8)
    m.torno([(0.22, 0.75), (0.25, 0.95), (0.27, 1.2), (0.25, 1.38), (0.12, 1.5), (0.09, 1.55)], 14, mat=["amarelo"], escala=(1.05, 1, 0.75))
    m.varre([(0, 0.72, 0.2), (0, 1.0, 0.21), (0, 1.3, 0.21)], [(0.4, 0.03, 0.01), (0.36, 0.03, 0.01), (0.26, 0.03, 0.01)], "avental", "avental")
    m.caixa((0.2, 0.13, 0.02), (0, 0.98, 0.235), "folha3", quina=0.01)
    for s in (-1, 1):
        m.tubo([(s * 0.12, 1.29, 0.205), (s * 0.13, 1.46, 0.09), (s * 0.1, 1.48, -0.05)], 0.024, "avental", 6, (1, 0.5))
        # Mãos apoiadas no balcão.
        m.tubo([(s * 0.25, 1.36, 0), (s * 0.4, 1.17, 0.12), (s * 0.35, 1.07, 0.36)], [0.085, 0.08, 0.07], "amarelo", 9)
        m.bola(0.085, (s * 0.34, 1.05, 0.44), "pele_clara", (1, 0.65, 1.15), 9, 6)
    m.parte("cabeca", (0, 1.5, 0))
    m.torno([(0.09, 1.52), (0.19, 1.57), (0.23, 1.7), (0.235, 1.85), (0.2, 2.0), (0.1, 2.08), (0.01, 2.1)], 14, mat="pele_clara", escala=(1, 1, 0.94))
    m.bola(0.06, (0, 1.74, 0.24), "pele", (0.9, 1.2, 1.2), 10, 6)
    olhos(m, "cabeca", 1.86, 0.185, 0.085, 0.072)
    for s in (-1, 1):
        m.bola(0.05, (s * 0.235, 1.76, 0), "pele_clara", (0.5, 1, 0.8), 8, 5)
        m.tubo([(s * 0.095 + math.sin(k * PI / 6) * 0.095, 1.86 + math.cos(k * PI / 6) * 0.095, 0.25) for k in range(13)], 0.012, "lona_vermelha", 6)   # óculos
        m.tubo([(s * 0.04, 1.98, 0.21), (s * 0.1, 2.0, 0.2), (s * 0.15, 1.975, 0.17)], [0.012, 0.018, 0.008], "tinta", 6)
    m.tubo([(-0.09, 1.66, 0.2), (-0.04, 1.625, 0.225), (0.04, 1.625, 0.225), (0.09, 1.66, 0.2)], [0.008, 0.017, 0.017, 0.008], "boca", 6)
    # Viseira verde de caixa e topete.
    m.torno([(0.243, 1.96), (0.243, 2.03)], 16, mat="avental", escala=(1, 1, 0.95))
    m.grade(lambda u, v: (math.cos(PI * u) * 0.24 * (1 - 0.1 * v), 1.985 - 0.04 * v, 0.1 + math.sin(PI * u) * (0.13 + 0.16 * v)), 10, 3, 0.02, "avental")
    for i in range(5):
        m.bola(0.09, (-0.13 + i * 0.065, 2.1 + 0.03 * (i % 2), -0.02), "laranja", (1, 1, 1.3), 8, 5)
    m.tubo([(0.245, 1.83, 0.1), (0.25, 1.89, -0.1)], 0.013, "amarelo", 6)   # lápis na orelha


def morador():
    m = Modelo("morador")   # túnica, pantufas e nenhuma pergunta
    m.torno([(0.4, 0.06), (0.41, 0.14), (0.35, 0.5), (0.27, 1.0), (0.25, 1.25), (0.13, 1.4)], 14, mat=["ouro", "manto", "manto", "manto", "manto"], escala=(1, 1, 0.85))
    m.torno([(0.285, 0.86), (0.275, 0.94)], 14, mat="ouro", escala=(1, 1, 0.86))
    m.tubo([(0.08, 0.9, 0.25), (0.1, 0.65, 0.29), (0.09, 0.5, 0.31)], [0.03, 0.035, 0.045], "ouro", 6)
    for s in (-1, 1):   # pantufas de coelho
        m.bola(0.14, (s * 0.16, 0.08, 0.3), "rosa", (0.85, 0.62, 1.35), 10, 6)
        for k in (-1, 1):
            m.tubo([(s * 0.16 + k * 0.045, 0.13, 0.33), (s * 0.16 + k * 0.06, 0.26, 0.28), (s * 0.16 + k * 0.08, 0.32, 0.22)], [0.03, 0.036, 0.012], "rosa", 6)
            m.bola(0.018, (s * 0.16 + k * 0.05, 0.13, 0.455), "preto", lados=6, aneis=4)
        m.bola(0.024, (s * 0.16, 0.095, 0.49), "flor", lados=7, aneis=4)
    # Uma mão na cintura.
    m.tubo([(0.2, 1.3, 0), (0.4, 1.12, -0.02), (0.44, 1.02, 0.03), (0.3, 0.95, 0.14)], [0.09, 0.1, 0.12, 0.1], "manto", 9)
    m.bola(0.075, (0.25, 0.95, 0.18), "pele_funda", lados=8)
    # A outra varre a rua.
    m.parte("vassoura", (-0.2, 1.28, 0.05))
    m.tubo([(-0.2, 1.3, 0), (-0.4, 1.15, 0.1), (-0.42, 1.08, 0.28)], [0.09, 0.1, 0.13], "manto", 9)
    m.tubo([(-0.42, 1.08, 0.24), (-0.4, 1.08, 0.38)], [0.055, 0.06], "pele_funda", 8)
    m.tubo([(-0.38, 1.5, 0.35), (-0.42, 0.3, 0.52)], 0.024, "madeira", 7)
    for k in range(3):
        y = 1.02 + k * 0.06
        m.tubo([(-0.46, y, 0.36), (-0.42, y, 0.45), (-0.35, y, 0.41)], [0.032, 0.034, 0.024], "pele_funda", 7)
    m.torno([(0.17, 0), (0.15, 0.06), (0.07, 0.24), (0.04, 0.3)], 10, (-0.42, 0.02, 0.545), ["palha", "palha", "vermelho"], (-0.12, 0, 0), (1.3, 1, 0.6))
    # Cabeça comprida, barba até a cintura, touca de dormir.
    m.parte("cabeca", (0, 1.38, 0))
    m.torno([(0.1, 1.34), (0.1, 1.44), (0.2, 1.5), (0.25, 1.64), (0.24, 1.86), (0.2, 2.02), (0.02, 2.1)], 14, mat="pele_funda", escala=(1, 1, 0.92))
    for s in (-1, 1):
        m.tubo([(s * 0.22, 1.72, 0), (s * 0.35, 1.78, -0.03), (s * 0.46, 1.9, -0.05)], [0.065, 0.055, 0.008], "pele_funda", 7, (1, 0.6))
        m.torno([(0.04, 0), (0.045, 0.012), (0.04, 0.024)], 10, (s * 0.28, 1.64, 0.02), "ouro", (0, 0, PI / 2))
    m.tubo([(0, 1.72, 0.2), (0, 1.63, 0.3), (0, 1.54, 0.33)], [0.05, 0.07, 0.06], "pele_funda", 9)
    olhos(m, "cabeca", 1.79, 0.2, 0.115, 0.115, "iris", "pele_funda")
    m.tubo([(0, 1.56, 0.17), (0, 1.38, 0.27), (0, 1.15, 0.29), (0.02, 0.98, 0.3)], [0.15, 0.17, 0.12, 0.012], "barba", 10, (1, 0.6), (0, 0, 1))
    for s in (-1, 1):
        m.tubo([(0, 1.515, 0.325), (s * 0.13, 1.49, 0.3), (s * 0.24, 1.42, 0.2)], [0.045, 0.045, 0.008], "barba", 7)
        m.tubo([(s * 0.04, 1.945, 0.215), (s * 0.12, 1.965, 0.23), (s * 0.21, 1.94, 0.18)], [0.02, 0.032, 0.01], "barba", 6)
    m.torno([(0.235, 1.95), (0.25, 1.98), (0.235, 2.04)], 14, mat="ouro", escala=(1, 1, 0.95))
    m.tubo([(0, 2.0, 0), (0.02, 2.2, -0.03), (0.16, 2.33, -0.08), (0.36, 2.26, -0.1), (0.44, 2.08, -0.1)], [0.23, 0.17, 0.11, 0.06, 0.025], "manto", 11)
    m.bola(0.065, (0.45, 2.02, -0.1), "ouro")

    m = Modelo("cantinho")   # a casa dele, sem paredes e sem problema
    m.caixa((2.6, 0.03, 2.0), (0, 0.015, 0), "manto", quina=0.15)
    m.caixa((2.3, 0.04, 1.7), (0, 0.02, 0), "ouro", quina=0.12)
    m.caixa((2.1, 0.05, 1.5), (0, 0.025, 0), "ladrilho", quina=0.1)
    # Poltrona florida.
    m.caixa((0.95, 0.4, 0.85), (-0.7, 0.24, -0.45), "verde", quina=0.1)
    m.caixa((0.95, 0.8, 0.26), (-0.7, 0.75, -0.82), "verde", (-0.12, 0, 0), (0.85, 1), 0.08)
    for s in (-1, 1):
        m.tubo([(-0.7 + s * 0.47, 0.55, -0.85), (-0.7 + s * 0.47, 0.57, -0.05)], 0.13, "verde", 9)
    for i in range(9):
        m.bola(0.045, (-1.0 + 0.3 * (i % 3), 0.5 + 0.25 * (i // 3), -0.655 - 0.035 * (i // 3)), ("flor2", "rosa")[i % 2], (1, 1, 0.4), 7, 3)
    # Abajur de cogumelo, caixa de correio.
    m.tubo([(0.45, 0, -0.75), (0.45, 1.25, -0.75)], [0.05, 0.04], "talo", 7)
    m.torno([(0.17, 0), (0.17, 0.05)], 10, (0.45, 0.03, -0.75), "talo")
    m.torno([(0.05, 0.02), (0.36, 0), (0.33, 0.14), (0.2, 0.28), (0.02, 0.33)], 12, (0.45, 1.2, -0.75), ["luz", "laranja", "laranja", "laranja"])
    m.tubo([(1.15, 0, 0.55), (1.15, 0.95, 0.55)], 0.05, "madeira_escura", 6)
    m.caixa((0.32, 0.3, 0.5), (1.15, 1.08, 0.55), "azul", quina=0.05)
    m.caixa((0.04, 0.22, 0.05), (1.33, 1.22, 0.45), "vermelho")
    m.caixa((0.2, 0.05, 0.02), (1.15, 1.13, 0.81), "preto")


vizinho()
vendedor()
morador()
