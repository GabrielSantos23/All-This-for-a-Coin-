"""O jogador visto pelos outros. Olha para +z. O jogo (scripts/avatar.gd) dobra cotovelos e joelhos, troca mãos, olhos e boca.
Com ferramenta, mãos e antebraços vêm dela e os daqui somem. A camisa usa "manga" e "manga2", que o jogo troca pela cor de cada pessoa."""
from formas import *
from gente import olhar


def mao(m, s, pose):
    """Luva de desenho com três dedos: pulso na origem, dedos para -y, palma para o corpo, polegar para a frente."""
    massa = [([(0, -0.005, 0), (0, -0.05, 0)], [0.043, 0.05]), ([(0, -0.055, -0.026), (0, -0.055, 0.026)], [0.044, 0.044])]
    for i, z in enumerate((-0.048, 0.0, 0.048)):
        if pose == "aberta" or (pose == "dedo" and i == 2):
            longe = (0.165, 0.19, 0.178)[i] + (0.03 if pose == "dedo" else 0)
            massa.append(([(0, -0.06, z * 0.8), (0.004, -0.115, z * 1.15), (-0.008, -longe, z * (1.6 if pose == "aberta" else 1.0))], [0.034, 0.032, 0.027]))
        else:
            massa.append(([(0.008, -0.06, z * 0.9), (0.014, -0.108, z * 0.92), (-0.034, -0.122, z * 0.9), (-0.056, -0.078, z * 0.85)], [0.035, 0.034, 0.032, 0.028]))
    if pose == "aberta":
        massa.append(([(0, -0.035, 0.03), (-0.012, -0.068, 0.088), (-0.02, -0.105, 0.12)], [0.034, 0.03, 0.026]))
    else:
        massa.append(([(-0.01, -0.03, 0.035), (-0.05, -0.062, 0.062), (-0.078, -0.09, 0.02)], [0.034, 0.03, 0.026]))
    pele = m.fundido(massa, "luva", 0.006, 5)
    for z in (-0.026, 0.0, 0.026):   # três pespontos nas costas da mão
        linha = [pele.ray_cast(Vector((0.3, -0.035 - k * 0.013, z * (0.8 + 0.12 * k))), Vector((-1, 0, 0)))[0] for k in range(4)]
        m.tubo([q + Vector((0.001, 0, 0)) for q in linha], [0.003, 0.0052, 0.0052, 0.003], "costura", 6)
    m.torno([(0.05, 0.018), (0.064, 0.012), (0.066, -0.008), (0.05, -0.02)], 16, mat="luva")


def cabelo(m, cor, cheio=0.05, desce=0.0):
    """Faixa de orelha a orelha por trás, que aparece embaixo de qualquer chapéu."""
    arco = [(math.sin(a) * 0.222, 1.7 - desce * math.cos(a / 2), -math.cos(a) * 0.205) for a in [k * 0.31 - 1.86 for k in range(13)]]
    baixo = [(x * 0.96, y - 0.07 - desce, z * 0.98) for x, y, z in arco[2:-2]]
    m.fundido([(arco, [cheio * 0.75] + [cheio] * 11 + [cheio * 0.75]), (baixo, [cheio] * len(baixo))], cor, 0.012, 6)


def rosto(m):
    c = "cabeca"
    m.parte(c, (0, 1.36, 0), "tronco")
    # Queixo mais largo que a testa, orelhas na mesma massa.
    massa = [([(-0.075, 1.53, 0.01), (0.075, 1.53, 0.01)], [0.215, 0.215]), ([(-0.03, 1.7, 0), (0.03, 1.7, 0)], [0.225, 0.225])]
    for s in (-1, 1):
        massa.append(([(s * 0.25, 1.61, -0.01), (s * 0.31, 1.63, -0.025)], [0.05, 0.056]))
    m.fundido(massa, "pele", 0.011, 10)
    for s in (-1, 1):
        m.bola(0.03, (s * 0.335, 1.63, 0.012), "nariz", (0.6, 1, 0.7), 10, 6)
        m.bola(0.052, (s * 0.185, 1.525, 0.178), "nariz", (1, 0.72, 0.42), 14, 8, (0, s * 0.62, 0))
    m.bola(0.078, (0, 1.575, 0.262), "nariz", (1.12, 0.92, 1), 18, 12)
    olhar(m, c, 0.09, 1.665, 0.182, 0.092)
    for s, lado in ((-1, "e"), (1, "d")):
        m.parte("testa_" + lado, (s * 0.1, 1.785, 0.225), c)
        m.tubo([(s * 0.035, 1.792, 0.25), (s * 0.1, 1.8, 0.242), (s * 0.17, 1.764, 0.2)], [0.017, 0.024, 0.011], "bigode", 8)
    # Quatro bocas; o jogo mostra uma.
    z = 0.222
    m.parte("boca_sorri", (0, 1.46, z), c)
    m.tubo([(-0.092, 1.483, z - 0.022), (-0.05, 1.452, z), (0, 1.443, z + 0.004), (0.05, 1.452, z), (0.092, 1.483, z - 0.022)], [0.007, 0.0125, 0.014, 0.0125, 0.007], "tinta", 8)
    m.parte("boca_ri", (0, 1.46, z), c)
    meia = [(math.cos(PI + PI * k / 14) * 0.105, math.sin(PI + PI * k / 14) * 0.095) for k in range(15)]
    m.chapa(meia, 0.03, (0, 1.492, z - 0.006), "boca")
    m.varre([(0, 1.468, z + 0.006), (0, 1.492, z + 0.004)], [(0.17, 0.018, 0.004), (0.19, 0.018, 0.004)], "olho", "olho")
    m.bola(0.045, (0, 1.418, z + 0.004), "lingua", (1.15, 0.5, 0.3), 12, 7)
    m.parte("boca_triste", (0, 1.46, z), c)
    m.chapa([(x, -y) for x, y in meia], 0.03, (0, 1.405, z - 0.008), "boca")
    m.varre([(0, 1.466, z + 0.005), (0, 1.485, z + 0.002)], [(0.115, 0.018, 0.004), (0.085, 0.018, 0.004)], "olho", "olho")
    m.bola(0.045, (0, 1.418, z + 0.002), "lingua", (1.2, 0.45, 0.3), 12, 7)
    m.parte("boca_o", (0, 1.46, z), c)
    m.bola(0.045, (0, 1.452, z - 0.004), "boca", (0.95, 1.2, 0.45), 16, 9)


def chapeus(m):
    """Cada chapéu traz o cabelo junto. O jogo mostra um. Do 4 em diante, saem de conquistas."""
    fora = m.quadro
    cabeca = Matrix.Translation((0, 0.045, -0.012)) @ lugar((0, 1.75, 0), (-0.13, 0, 0), (1.03, 1.03, 1.03)) @ Matrix.Translation((0, -1.75, 0))
    m.parte("chapeu_0", (0, 1.36, 0), "cabeca")   # capacete de obra com lanterna
    cabelo(m, "bigode")
    m.quadro = cabeca
    m.torno([(0.24, 1.75), (0.31, 1.742), (0.318, 1.757), (0.28, 1.778), (0.266, 1.86), (0.225, 1.94), (0.15, 1.995), (0.07, 2.02), (0.01, 2.024)], 28, mat="amarelo", escala=(1, 1, 1.04))
    m.grade(lambda u, v: (math.cos(PI * u) * (0.29 - 0.06 * v), 1.748 - 0.012 * v, 0.02 + math.sin(PI * u) * (0.29 + 0.085 * v)), 14, 2, 0.018, "amarelo")
    m.tubo([(0, 1.79, 0.285), (0, 1.87, 0.268), (0, 1.96, 0.19), (0, 2.025, 0.04), (0, 2.01, -0.1), (0, 1.93, -0.22), (0, 1.79, -0.28)], 0.03, "laranja", 9, (1.4, 0.6))
    m.torno([(0.058, 0), (0.066, 0.015), (0.066, 0.05), (0.05, 0.056)], 18, (0, 1.87, 0.262), ["aco_escuro", "aco_escuro", "luz"], (PI / 2 - 0.2, 0, 0))
    m.quadro = fora
    m.parte("chapeu_1", (0, 1.36, 0), "cabeca")   # boné para trás, topete ruivo e sardas
    cabelo(m, "ruivo", 0.055)
    m.fundido([([(-0.13, 1.815, 0.17), (-0.05, 1.83, 0.225), (0.06, 1.825, 0.225)], [0.03, 0.045, 0.045]), ([(0.02, 1.83, 0.23), (0.11, 1.845, 0.215), (0.175, 1.8, 0.16)], [0.05, 0.047, 0.012]), ([(-0.02, 1.835, 0.24), (0.05, 1.875, 0.275), (0.11, 1.885, 0.25)], [0.04, 0.036, 0.01])], "ruivo", 0.007, 3)
    for s in (-1, 1):
        for x, y in ((0.15, 1.555), (0.185, 1.567), (0.172, 1.532)):
            m.bola(0.0075, (s * x, y, 0.232 - (x - 0.15) * 0.75), "costura", lados=7, aneis=5)
    m.quadro = cabeca
    m.torno([(0.262, 1.755), (0.272, 1.765), (0.272, 1.82), (0.24, 1.91), (0.16, 1.98), (0.07, 2.003), (0.01, 2.005)], 24, mat="vermelho", escala=(1, 1, 0.97))
    m.torno([(0.275, 1.752), (0.281, 1.77), (0.275, 1.788)], 24, mat="punho", escala=(1, 1, 0.97))
    m.grade(lambda u, v: (math.cos(PI + PI * u) * 0.2 * (1 - 0.15 * v), 1.775 - 0.06 * v, -0.2 - math.sin(PI * u) * 0.12 * v - 0.13 * v), 12, 4, 0.02, "vermelho")
    m.bola(0.026, (0, 2.008, 0), "punho", lados=10, aneis=6)
    m.quadro = fora
    m.parte("chapeu_2", (0, 1.36, 0), "cabeca")   # chapéu de palha e cabelo branco
    cabelo(m, "barba", 0.055)
    m.quadro = cabeca
    m.torno([(0.02, 2.03), (0.12, 2.025), (0.19, 1.99), (0.22, 1.92), (0.258, 1.82), (0.262, 1.79), (0.38, 1.762), (0.47, 1.785), (0.485, 1.775), (0.38, 1.742), (0.25, 1.755)], 28, mat=["palha", "palha", "palha", "palha", "fita", "palha", "palha", "madeira_clara", "palha", "palha"], escala=(1, 1, 0.95))
    m.quadro = fora
    m.parte("chapeu_3", (0, 1.36, 0), "cabeca")   # gorro com pompom, franja e duas tranças
    cabelo(m, "tinta", 0.055)
    m.fundido([([(s * 0.03, 1.835, 0.205), (s * 0.12, 1.815, 0.19), (s * 0.215, 1.74, 0.105)], [0.034, 0.045, 0.035]) for s in (-1, 1)], "tinta", 0.008, 4)
    for s in (-1, 1):
        for k in range(4):
            m.bola(0.056 - 0.006 * k, (s * (0.285 + 0.012 * k), 1.53 - k * 0.068, 0.045 + 0.012 * k), "tinta", (1, 0.85, 1), 12, 8)
        m.torno([(0.032, 0), (0.036, 0.012), (0.032, 0.024)], 12, (s * 0.324, 1.262, 0.085), "vermelho")
        m.bola(0.03, (s * 0.327, 1.24, 0.088), "tinta", (1, 1.3, 1), 10, 6)
    m.quadro = cabeca
    m.torno([(0.268, 1.745), (0.292, 1.758), (0.296, 1.79), (0.288, 1.822), (0.262, 1.83), (0.25, 1.88), (0.19, 1.965), (0.1, 2.015), (0.01, 2.03)], 24, mat=["punho"] * 4 + ["rosa", "vermelho", "rosa", "vermelho"], escala=(1, 1, 0.96))
    m.pedra(0.085, (0, 2.075, 0), "punho", 3, detalhe=3, torto=0.07)
    m.quadro = fora
    m.parte("chapeu_4", (0, 1.36, 0), "cabeca")   # cartola
    cabelo(m, "tinta")
    m.quadro = cabeca
    m.torno([(0.25, 1.77), (0.37, 1.775), (0.4, 1.8), (0.38, 1.805), (0.255, 1.795), (0.262, 1.86), (0.255, 1.88), (0.25, 2.0), (0.272, 2.16), (0.262, 2.175), (0.01, 2.17)], 28, mat=["preto"] * 4 + ["veludo"] + ["preto"] * 5, escala=(1, 1, 0.97))
    m.quadro = fora
    m.parte("chapeu_5", (0, 1.36, 0), "cabeca")   # chapéu de pirata: aba dobrada, caveira e penas
    cabelo(m, "bigode", 0.055)
    m.quadro = cabeca
    m.torno([(0.255, 1.765), (0.262, 1.86), (0.22, 1.95), (0.1, 2.0), (0.01, 2.005)], 24, mat="preto", escala=(1, 1, 0.97))
    for lado in (1, -1):
        m.grade(lambda u, v: (math.cos(PI * u) * (0.27 + 0.13 * v), 1.765 + v * (0.1 + 0.2 * math.sin(PI * u)), lado * (0.02 + math.sin(PI * u) * (0.25 + 0.07 * v))), 18, 4, 0.02, "preto")
        m.tubo([(math.cos(PI * u / 18) * 0.4, 1.875 + 0.2 * math.sin(PI * u / 18), lado * (0.02 + math.sin(PI * u / 18) * 0.32)) for u in range(19)], 0.017, "ouro", 7)
    m.bola(0.055, (0, 1.95, 0.315), "olho", (1, 0.95, 0.5), 14, 9)
    m.caixa((0.055, 0.035, 0.03), (0, 1.893, 0.312), "olho")
    for x in (-0.02, 0.02):
        m.bola(0.014, (x, 1.95, 0.342), "tinta", (1, 1.2, 0.5), 9, 6)
    m.quadro = fora
    m.parte("chapeu_6", (0, 1.36, 0), "cabeca")   # coroa
    cabelo(m, "costura", 0.055)
    m.quadro = cabeca
    m.fundido([([(s * 0.03, 1.83, 0.18), (s * 0.13, 1.81, 0.16), (s * 0.21, 1.76, 0.08), (s * 0.12, 1.83, -0.1)], [0.05, 0.055, 0.05, 0.08]) for s in (-1, 1)], "costura", 0.01, 4)
    m.torno([(0.235, 1.8), (0.245, 1.81), (0.245, 1.85), (0.235, 1.86)], 26, mat="ouro")
    for k in range(9):
        a = k * 2 * PI / 9 + PI / 2
        m.torno([(0.062, 0), (0.04, 0.06), (0.012, 0.13)], 4, (math.cos(a) * 0.232, 1.85, math.sin(a) * 0.232), "ouro", (0, -a, 0), (0.35, 1, 1.25))
        m.bola(0.02, (math.cos(a) * 0.232, 1.99, math.sin(a) * 0.232), "ouro", lados=9, aneis=6)
        m.bola(0.022, (math.cos(a) * 0.246, 1.83, math.sin(a) * 0.246), ("vermelho", "cristal2", "verde")[k % 3], lados=9, aneis=6)
    m.quadro = fora
    m.parte("chapeu_7", (0, 1.36, 0), "cabeca")   # um pintinho de corda, dormindo no ninho
    cabelo(m, "ruivo", 0.055)
    m.quadro = cabeca
    m.fundido([([(math.cos(a) * 0.17, 1.86, math.sin(a) * 0.17) for a in [k * 2 * PI / 12 for k in range(13)]], [0.06] * 13), ([(-0.12, 1.82, 0.0), (0.12, 1.82, 0.0)], [0.13, 0.13])], "ruivo", 0.012, 3)
    m.fundido([([(0, 1.93, -0.02), (0, 1.95, 0.02)], [0.115, 0.115]), ([(0, 2.07, 0.05), (0, 2.08, 0.05)], [0.082, 0.082]), ([(0, 1.96, -0.12), (0, 2.03, -0.17)], [0.045, 0.012])], "pintinho", 0.009, 4)
    m.torno([(0.026, 0), (0.002, 0.05)], 8, (0, 2.065, 0.125), "laranja", (PI / 2, 0, 0))
    for s in (-1, 1):
        m.bola(0.013, (s * 0.04, 2.095, 0.118), "tinta", lados=9, aneis=6)
        m.bola(0.05, (s * 0.115, 1.95, 0.0), "pintinho", (0.35, 0.8, 1.2), 12, 7)
    m.quadro = fora
    m.parte("chapeu_8", (0, 1.36, 0), "cabeca")   # cone de trânsito
    cabelo(m, "bigode")
    m.quadro = cabeca @ lugar((0, 1.78, 0), (-0.05, 0.3, 0.09)) @ Matrix.Translation((0, -1.78, 0))
    m.caixa((0.56, 0.035, 0.56), (0, 1.785, 0), "laranja", quina=0.06)
    m.torno([(0.225, 1.8), (0.187, 1.9), (0.145, 2.01), (0.107, 2.11), (0.05, 2.26), (0.03, 2.265)], 24, mat=["laranja", "punho", "laranja", "punho", "laranja"])
    m.quadro = fora


def barbas(m):
    """O jogo mostra uma, ou nenhuma, e pinta "pelo" da cor do cabelo."""
    m.parte("barba_1", (0, 1.36, 0), "cabeca")   # bigodão
    m.fundido([([(0, 1.52, 0.262), (s * 0.06, 1.512, 0.268), (s * 0.125, 1.488, 0.235), (s * 0.165, 1.505, 0.2)], [0.03, 0.037, 0.027, 0.011]) for s in (-1, 1)], "pelo", 0.006, 4)
    m.parte("barba_2", (0, 1.36, 0), "cabeca")   # barba cheia
    cheia = [([(s * 0.262, 1.62, 0.03), (s * 0.262, 1.5, 0.07), (s * 0.19, 1.395, 0.14), (0, 1.36, 0.185)], [0.026, 0.055, 0.075, 0.08]) for s in (-1, 1)]
    cheia.append(([(0, 1.37, 0.18), (0, 1.27, 0.21), (0.015, 1.2, 0.205)], [0.09, 0.06, 0.012]))
    cheia += [([(0, 1.522, 0.268), (s * 0.07, 1.516, 0.262), (s * 0.14, 1.485, 0.222)], [0.024, 0.03, 0.012]) for s in (-1, 1)]
    m.fundido(cheia, "pelo", 0.009, 5)
    m.parte("barba_3", (0, 1.36, 0), "cabeca")   # cavanhaque
    m.fundido([([(-0.05, 1.375, 0.2), (0.05, 1.375, 0.2)], [0.038, 0.038]), ([(0, 1.36, 0.215), (0, 1.3, 0.225), (0.01, 1.255, 0.215)], [0.042, 0.03, 0.01])], "pelo", 0.007, 4)
    m.parte("barba_4", (0, 1.36, 0), "cabeca")   # bigode de pontas viradas
    m.fundido([([(0, 1.512, 0.262), (s * 0.08, 1.5, 0.255), (s * 0.17, 1.512, 0.212), (s * 0.215, 1.555, 0.185), (s * 0.2, 1.592, 0.19)], [0.02, 0.024, 0.017, 0.013, 0.007]) for s in (-1, 1)], "pelo", 0.005, 3)


def oculos(m):
    aro = lambda x, r, n=22: [(x + math.cos(k * 2 * PI / n) * r, 1.665 + math.sin(k * 2 * PI / n) * r, 0.288 - (abs(x + math.cos(k * 2 * PI / n) * r) ** 2) * 0.9) for k in range(n + 1)]
    def hastes(cor):
        m.tubo([(-0.03, 1.68, 0.288), (0, 1.69, 0.29), (0.03, 1.68, 0.288)], 0.011, cor, 7)
        for s in (-1, 1):
            m.tubo([(s * 0.18, 1.68, 0.255), (s * 0.245, 1.68, 0.18), (s * 0.275, 1.675, 0.02)], 0.011, cor, 7)
    m.parte("oculos_1", (0, 1.36, 0), "cabeca")   # redondos
    for s in (-1, 1):
        m.tubo(aro(s * 0.095, 0.088), 0.012, "ouro", 8)
    hastes("ouro")
    m.parte("oculos_2", (0, 1.36, 0), "cabeca")   # escuros
    for s in (-1, 1):
        m.chapa([(s * x, y) for x, y in ((0.012, 0.06), (0.195, 0.07), (0.19, -0.015), (0.15, -0.07), (0.07, -0.07), (0.025, -0.02))], 0.03, (0, 1.67, 0.31), "preto", (0, s * 0.3, 0))
        m.chapa([(s * x, y) for x, y in ((0.05, 0.045), (0.085, 0.045), (0.06, -0.01), (0.04, 0.005))], 0.004, (0, 1.67, 0.328), "aco_escuro", (0, s * 0.3, 0))
    hastes("preto")
    m.parte("oculos_3", (0, 1.36, 0), "cabeca")   # de coração
    cor = [(0.0062 * 16 * math.sin(t) ** 3, 0.0064 * (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))) for t in [k * 2 * PI / 26 for k in range(26)]]
    for s in (-1, 1):
        fora = [(s * 0.104 + x, 1.675 + y, 0.288 - (s * 0.104 + x) ** 2 * 0.9) for x, y in cor]
        m.tubo(fora + [fora[0]], 0.014, "flamingo", 8)
    hastes("flamingo")


def boneco():
    m = Modelo("boneco")   # a raiz é só o quadril: o tronco balança sozinho por cima
    m.torno([(0.08, 0.545), (0.2, 0.57), (0.272, 0.64), (0.298, 0.73), (0.298, 0.8)], 26, mat="jeans", escala=(1, 1, 0.84))
    m.parte("tronco", (0, 0.76, 0))
    # Pera: barriga embaixo, ombro estreito.
    m.torno([(0.27, 0.72), (0.301, 0.76), (0.303, 0.84), (0.296, 0.93)], 26, mat="jeans", escala=(1, 1, 0.84))
    m.torno([(0.293, 0.91), (0.293, 1.0), (0.286, 1.1), (0.27, 1.2), (0.232, 1.28), (0.165, 1.33), (0.1, 1.35)], 26, mat="manga", escala=(1, 1, 0.84))
    m.torno([(0.302, 0.915), (0.308, 0.928), (0.302, 0.942)], 26, mat="jeans2", escala=(1, 1, 0.84))   # barra do macacão
    m.tubo([(math.sin(k * PI / 8) * 0.152, 1.335 - math.cos(k * PI / 8) * 0.022, math.cos(k * PI / 8) * 0.135) for k in range(17)], 0.034, "manga2", 9)   # gola
    frente = lambda y: 0.25 - max(0.0, y - 0.95) ** 1.6 * 0.42
    m.varre([(0, y, frente(y)) for y in (0.88, 0.98, 1.08, 1.17)], [(0.36, 0.05, 0.014), (0.345, 0.05, 0.014), (0.32, 0.05, 0.014), (0.29, 0.045, 0.014)], "jeans", "jeans2")
    m.varre([(0, y, frente(y) + 0.027) for y in (0.965, 1.03, 1.085)], [(0.13, 0.02, 0.006), (0.165, 0.022, 0.006), (0.165, 0.022, 0.006)], "jeans2", "costura")
    m.tubo([(0.045, 1.05, 0.28), (0.048, 1.15, 0.262)], 0.011, "amarelo", 7)   # lápis no bolso
    m.torno([(0.011, 0), (0.002, 0.02)], 7, (0.048, 1.149, 0.262), "madeira_clara", (-0.15, 0, 0))
    for s in (-1, 1):
        m.tubo([(s * 0.115, 1.12, 0.262), (s * 0.135, 1.215, 0.222), (s * 0.155, 1.3, 0.12), (s * 0.155, 1.33, 0.0), (s * 0.13, 1.27, -0.15), (s * 0.08, 1.12, -0.232), (s * 0.05, 0.93, -0.258)], 0.036, "jeans", 8, (1, 0.42))
        m.torno([(0.03, 0), (0.033, 0.008), (0.026, 0.016)], 16, (s * 0.115, 1.14, 0.262), "ouro", (PI / 2 - 0.3, 0, 0))
    for s, lado in ((-1, "e"), (1, "d")):
        # Coxa, joelho, canela e botina de trabalho.
        x = s * 0.137
        m.parte("perna_" + lado, (x, 0.64, 0))
        m.tubo([(x, 0.66, 0), (x, 0.5, 0.004), (x, 0.36, 0.006)], [0.13, 0.122, 0.112], "jeans", 16)
        m.bola(0.13, (x, 0.65, 0), "jeans", lados=16, aneis=9)
        m.bola(0.112, (x, 0.36, 0.006), "jeans", lados=16, aneis=9)
        m.parte("canela_" + lado, (x, 0.36, 0.006), "perna_" + lado)
        m.bola(0.111, (x, 0.36, 0.006), "jeans", lados=16, aneis=9)
        m.tubo([(x, 0.36, 0.006), (x, 0.2, 0.0)], [0.111, 0.115], "jeans", 16)
        m.torno([(0.11, 0.165), (0.133, 0.17), (0.136, 0.2), (0.13, 0.225), (0.112, 0.23)], 18, (x, 0, 0), "jeans2")
        xs = s * 0.147
        m.fundido([([(x, 0.17, -0.015), (x, 0.09, -0.02)], [0.098, 0.1]), ([(x, 0.09, -0.01), (xs, 0.085, 0.09), (xs + s * 0.006, 0.09, 0.15)], [0.1, 0.098, 0.108])], "couro", 0.009, 6)
        sola = [(x + math.sin(a) * (0.108 + 0.018 * (math.cos(a) > 0)), math.cos(a) * 0.2) for a in [2 * PI * k / 26 for k in range(26)]]
        m.malha([(a, 0.0, 0.068 + b) for a, b in sola] + [(a, 0.045, 0.068 + b) for a, b in sola], [[k, (k + 1) % 26, (k + 1) % 26 + 26, k + 26] for k in range(26)] + [list(range(26)), list(range(26, 52))], "borracha")
        for k in range(3):   # cadarço
            m.tubo([(x - 0.036, 0.178 - k * 0.012, 0.086 + k * 0.03), (x, 0.19 - k * 0.012, 0.092 + k * 0.03), (x + 0.036, 0.178 - k * 0.012, 0.086 + k * 0.03)], 0.0085, "punho", 6)
        # Braço em dois pedaços, apontado para -y. O jogo dobra no cotovelo.
        o = (s * 0.27, 1.24, 0)
        m.parte("ombro_" + lado, o, "tronco")
        m.tubo([o, (o[0], 1.1, 0), (o[0], 0.94, 0)], [0.108, 0.098, 0.084], "manga", 16)
        m.bola(0.108, o, "manga", lados=16, aneis=9)
        m.bola(0.084, (o[0], 0.94, 0), "manga", lados=16, aneis=9)
        m.parte("ante_" + lado, (o[0], 0.94, 0), "ombro_" + lado)
        m.bola(0.083, (o[0], 0.94, 0), "manga", lados=16, aneis=9)
        m.tubo([(o[0], 0.94, 0), (o[0], 0.77, 0)], [0.083, 0.074], "manga", 16)
        m.torno([(0.07, 0.725), (0.082, 0.73), (0.085, 0.75), (0.082, 0.772), (0.07, 0.776)], 18, (o[0], 0, 0), "manga2")
        m.tubo([(o[0], 0.75, 0), (o[0], 0.69, 0)], [0.045, 0.042], "pele", 12)
        for pose in ("aberta", "punho", "dedo"):
            m.parte("mao_%s_%s" % (pose, lado), (o[0], 0.69, 0), "ante_" + lado)
            m.quadro = Matrix.Translation((o[0], 0.69, 0)) @ Matrix.Diagonal((s, 1, 1, 1))
            mao(m, s, pose)
            m.quadro = Matrix.Identity(4)
    rosto(m)
    chapeus(m)
    barbas(m)
    oculos(m)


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
