"""O que faz a rua parecer uma cidadezinha: túnel, comércio, igreja, casas do morro e mobiliário.
"fachada" e "fachada2" mudam de cor no jogo; "janela" e "lampiao" acendem de noite (scripts/day.gd)."""
from formas import *


def janela(m, x, y, z, larg=1.4, alt=1.1, acesa=True, veneziana=None):
    m.caixa((larg + 0.28, alt + 0.28, 0.1), (x, y, z), "branco")
    m.caixa((larg, alt, 0.1), (x, y, z + 0.04), "janela" if acesa else "vidro")
    m.caixa((0.07, alt, 0.1), (x, y, z + 0.08), "branco")
    m.caixa((larg, 0.07, 0.1), (x, y + 0.1, z + 0.08), "branco")
    m.caixa((larg + 0.5, 0.12, 0.3), (x, y - alt / 2 - 0.16, z + 0.1), "cimento")
    if veneziana:
        for s in (-1, 1):
            m.caixa((larg * 0.42, alt + 0.2, 0.08), (x + s * (larg * 0.72 + 0.14), y, z + 0.06), veneziana)
            for k in range(4):
                m.caixa((larg * 0.32, 0.07, 0.05), (x + s * (larg * 0.72 + 0.14), y - alt * 0.36 + k * alt * 0.24, z + 0.11), "madeira_escura", (0.4, 0, 0))


def telhado(m, larg, prof, y, alto, z=0.0):
    """Duas águas com a cumeeira em x: as telhas ficam viradas para a rua. Oitões da cor da fachada."""
    a, b = larg / 2 + 0.35, prof / 2 + 0.45
    for s in (-1, 1):
        v = [(-a, y + alto, z), (a, y + alto, z), (a, y - 0.12, z + s * b), (-a, y - 0.12, z + s * b)]
        v += [(p[0], p[1] - 0.16, p[2]) for p in v]
        m.malha(v, [[0, 1, 2, 3], [4, 5, 6, 7], [2, 3, 7, 6], [0, 3, 7, 4], [1, 2, 6, 5]], ["telha", "branco", "telha2", "branco", "branco"])
        m.chapa([(-prof / 2, 0), (prof / 2, 0), (0, alto - 0.12)], 0.12, (s * (larg / 2 - 0.06), y - 0.05, z), "fachada", (0, PI / 2, 0))
    m.tubo([(-a, y + alto + 0.02, z), (a, y + alto + 0.02, z)], 0.17, "telha2", 6)
    m.tubo([(-a, y - 0.16, z + b + 0.06), (a, y - 0.16, z + b + 0.06)], 0.08, "aco", 5)   # calha


def sobrado():
    m = Modelo("sobrado")   # 7 m de frente, virado para +z
    m.caixa((7, 5.6, 5), (0, 2.8, 0), "fachada")
    m.caixa((7.14, 0.9, 5.14), (0, 0.45, 0), "lajotas")
    m.caixa((7.16, 0.22, 5.16), (0, 2.85, 0), "branco")
    for x in (-3.4, 3.4):
        m.caixa((0.34, 5.6, 0.2), (x, 2.8, 2.5), "fachada2")
    telhado(m, 7, 5, 5.6, 1.9)
    # Reboco caído: o tijolo aparece.
    m.chapa([(-0.5, -0.4), (0.3, -0.5), (0.62, -0.1), (0.35, 0.2), (0.4, 0.5), (-0.15, 0.42), (-0.3, 0.1), (-0.6, 0.05)], 0.05, (2.55, 3.35, 2.5), "tijolos")
    m.chapa([(-0.4, -0.3), (0.5, -0.35), (0.35, 0.1), (0.05, 0.3), (-0.35, 0.2)], 0.05, (-0.35, 1.3, 2.5), "tijolos")
    m.caixa((1.5, 2.45, 0.14), (-1.9, 1.22, 2.5), "branco")
    m.caixa((1.2, 2.2, 0.12), (-1.9, 1.1, 2.56), "porta_madeira")
    for y in (0.6, 1.5):
        m.caixa((0.8, 0.6, 0.06), (-1.9, y, 2.63), "madeira_escura")
    m.bola(0.07, (-1.45, 1.1, 2.68), "ouro", lados=6, aneis=4)
    m.caixa((1.9, 0.2, 1.0), (-1.9, 0.1, 3.0), "cimento")
    janela(m, 1.5, 1.6, 2.5)
    janela(m, 1.5, 4.2, 2.5, veneziana="porta")
    # Sacada com grade e porta-janela.
    m.caixa((2.8, 0.18, 1.1), (-1.8, 2.95, 3.0), "cimento")
    janela(m, -1.8, 4.1, 2.5, 1.5, 1.7)
    m.caixa((2.8, 0.08, 0.08), (-1.8, 3.95, 3.5), "ferro_velho")
    for i in range(10):
        m.caixa((0.05, 0.95, 0.05), (-3.15 + i * 0.3, 3.5, 3.5), "ferro_velho")
    for k in range(3):
        m.pedra(0.2, (-2.8 + k * 0.95, 3.2, 3.3), ("folha", "folha3"), k)
        m.bola(0.09, (-2.75 + k * 0.95, 3.4, 3.38), ("flor", "flor2")[k % 2], lados=6, aneis=4)
    # Ar-condicionado, cano de descida e medidor.
    m.caixa((0.85, 0.55, 0.4), (0.05, 4.6, 2.65), "aco", quina=0.04)
    m.cano(0.19, 0.19, 0.04, (0.05, 4.6, 2.87), "aco_escuro", (PI / 2, 0, 0), 10)
    m.tubo([(3.15, 5.45, 2.85), (3.15, 5.2, 2.66), (3.15, 0.2, 2.66)], 0.07, "aco", 5)
    m.caixa((0.42, 0.55, 0.16), (-3.05, 1.5, 2.56), "aco_escuro")
    m.torno([(0.5, 0), (0.62, 0.8), (0.66, 0.95), (0.2, 1.12)], 10, (1.9, 7.05, -0.8), "caixa_agua")
    m.tubo([(-2.6, 6.9, 0), (-2.6, 8.5, 0)], 0.04, "ferro_velho", 5)
    for k in range(4):
        m.caixa((0.9 - k * 0.14, 0.03, 0.03), (-2.6, 8.4 - k * 0.2, 0), "ferro_velho", (0, 0.5, 0))


def loja(nome, toldo, toldo2):
    m = Modelo(nome)   # 8 m de frente, porta de enrolar, toldo listrado e moradia em cima
    m.caixa((8, 6.4, 6), (0, 3.2, 0), "fachada")
    m.caixa((8.14, 0.6, 6.14), (0, 0.3, 0), "lajotas")
    m.caixa((8.3, 0.4, 6.3), (0, 6.5, 0), "branco")
    m.caixa((8, 0.7, 0.3), (0, 7.0, 2.85), "fachada2")
    m.caixa((3.4, 0.9, 0.32), (0, 7.5, 2.85), "fachada2")
    m.caixa((8.1, 0.14, 6.1), (0, 3.55, 0), "branco")
    m.caixa((7.2, 2.4, 0.1), (0, 1.55, 3.0), "janela")
    for i in range(5):
        m.caixa((0.14, 2.5, 0.16), (-3.6 + i * 1.8, 1.5, 3.04), "madeira_escura")
    m.caixa((1.6, 2.5, 0.14), (2.7, 1.25, 3.06), "aco")   # metade fechada
    for k in range(8):
        m.caixa((1.6, 0.05, 0.05), (2.7, 0.3 + k * 0.3, 3.14), "aco_escuro")
    for i in range(10):   # toldo
        x = -3.78 + i * 0.84
        m.malha([(x - 0.42, 3.2, 3.0), (x + 0.42, 3.2, 3.0), (x + 0.42, 2.7, 4.3), (x - 0.42, 2.7, 4.3), (x + 0.42, 2.42, 4.32), (x, 2.3, 4.32), (x - 0.42, 2.42, 4.32)], [[0, 1, 2, 3], [3, 2, 4, 5, 6]], toldo if i % 2 else toldo2)
    m.caixa((6.4, 0.9, 0.18), (0, 3.95, 3.1), "madeira_escura")   # letreiro: o texto é do jogo
    for x in (-2.5, 0, 2.5):
        janela(m, x, 5.3, 3.0, 1.3, 1.1, x != 0, "porta")
    m.chapa([(-0.5, -0.4), (0.4, -0.45), (0.55, 0.15), (0.1, 0.4), (-0.4, 0.25)], 0.05, (3.4, 4.6, 3.0), "tijolos")
    for k in range(3):   # caixotes de fruta na calçada
        m.caixa((0.8, 0.45, 0.6), (-3.0 + k * 0.95, 0.25, 3.8), "madeira_clara")
        for j in range(5):
            m.bola(0.13, (-3.28 + k * 0.95 + j * 0.14, 0.52, 3.68 + 0.2 * (j % 2)), ("manga_fruta", "vermelho", "folha3")[k], lados=6, aneis=4)
    m.torno([(0.7, 0), (0.85, 1.0), (0.9, 1.15), (0.3, 1.35)], 10, (-2.2, 6.7, -1.2), "caixa_agua")


def igreja():
    m = Modelo("igreja")   # frente em +z, torre no meio
    m.caixa((8, 7, 13), (0, 3.5, -3), "fachada")
    m.caixa((8.3, 1.0, 13.3), (0, 0.5, -3), "lajotas")
    for s in (-1, 1):
        v = [(0, 10.2, -9.9), (0, 10.2, 3.6), (s * 4.5, 6.9, 3.6), (s * 4.5, 6.9, -9.9)]
        v += [(p[0], p[1] - 0.2, p[2]) for p in v]
        m.malha(v, [[0, 1, 2, 3], [4, 5, 6, 7], [2, 3, 7, 6], [0, 3, 7, 4], [1, 2, 6, 5]], "telha")
    m.chapa([(-4, 0), (4, 0), (0, 3.1)], 0.3, (0, 6.9, 3.35), "fachada")
    m.caixa((3.4, 12.5, 3.2), (0, 6.25, 3.6), "fachada")
    for y in (4.6, 8.6, 12.4):
        m.caixa((3.8, 0.35, 3.6), (0, y, 3.6), "branco")
    m.torno([(2.35, 0), (1.5, 1.6), (0.12, 4.4)], 4, (0, 12.5, 3.6), "telha2", fase=PI / 4)
    m.caixa((0.16, 1.7, 0.16), (0, 17.5, 3.6), "ouro")
    m.caixa((0.95, 0.16, 0.16), (0, 17.8, 3.6), "ouro")
    m.caixa((1.9, 3.3, 0.2), (0, 1.65, 5.2), "branco")
    m.caixa((1.5, 3.0, 0.2), (0, 1.5, 5.26), "porta_madeira")
    m.cano(0.75, 0.75, 0.14, (0, 6.6, 5.24), "janela", (PI / 2, 0, 0), 12)
    m.caixa((1.3, 2.0, 0.14), (0, 10.4, 5.2), "tinta")
    m.torno([(0.5, 0), (0.42, 0.2), (0.3, 0.6), (0.08, 0.75)], 10, (0, 9.9, 5.25), "ouro")
    for x in (-2.9, 2.9):
        m.caixa((0.8, 2.4, 0.16), (x, 3.9, 3.5), "janela")
        for i in range(4):
            m.caixa((0.14, 2.4, 0.9), (x / 2.9 * 4.02, 3.9, 1.0 - i * 3), "janela")
    for k in range(4):
        m.caixa((3.4 + k * 0.5, 0.2, 0.5), (0, 0.7 - k * 0.2, 5.6 + k * 0.4), "cimento")


def barracos():
    """Casinhas do morro: base alta de tijolo, porque o chão é torto."""
    m = Modelo("barraco1")   # duas águas
    m.caixa((5, 3.0, 4.4), (0, 1.5, 0), "fachada")
    m.caixa((5.1, 6.0, 4.5), (0, -3.0, 0), "tijolos")
    telhado(m, 5, 4.4, 3.0, 1.2)
    m.caixa((1.0, 2.0, 0.12), (-1.4, 1.0, 2.24), "porta_madeira")
    for x, l in ((0.35, "janela"), (1.75, "vidro")):
        m.caixa((1.1, 1.1, 0.1), (x, 1.6, 2.22), "branco")
        m.caixa((0.86, 0.86, 0.1), (x, 1.6, 2.26), l)
    m.caixa((5.2, 0.16, 1.2), (0, -0.05, 2.7), "cimento")

    m = Modelo("barraco2")   # laje com puxadinho, caixa d'água e varal
    m.caixa((4.6, 5.4, 4.4), (0, 2.7, 0), "fachada")
    m.caixa((4.7, 6.0, 4.5), (0, -3.0, 0), "tijolos")
    m.caixa((5.0, 0.22, 4.9), (0, 5.45, 0.1), "cimento")
    m.caixa((4.8, 0.18, 4.7), (0, 2.75, 0.1), "cimento")
    m.caixa((2.3, 1.7, 2.2), (-1.1, 6.35, -0.9), "tijolos")
    m.caixa((2.7, 0.12, 2.8), (-1.1, 7.25, -0.8), "aco_escuro", (0.1, 0, 0))
    m.torno([(0.55, 0), (0.66, 0.8), (0.7, 0.95), (0.2, 1.1)], 9, (1.4, 5.55, -1.1), "caixa_agua")
    m.caixa((1.0, 2.0, 0.12), (1.3, 1.0, 2.24), "porta_madeira")
    for x, y, l in ((-1.0, 1.5, "janela"), (-1.1, 4.2, "vidro"), (1.1, 4.2, "janela")):
        m.caixa((1.3, 1.2, 0.1), (x, y, 2.22), "branco")
        m.caixa((1.06, 0.96, 0.1), (x, y, 2.26), l)
    m.tubo([(-2.3, 6.4, 2.1), (2.3, 6.4, 2.1)], 0.03, "borracha", 4)
    for x in (-2.3, 2.3):
        m.caixa((0.08, 1.0, 0.08), (x, 6.0, 2.1), "madeira_escura")
    for x, c in ((-1.4, "vermelho"), (-0.4, "branco"), (0.7, "azul"), (1.6, "amarelo")):
        m.caixa((0.6, 0.6, 0.04), (x, 6.1, 2.1), c)

    m = Modelo("lampadinha")   # poste do morro
    m.cano(0.05, 0.05, 3.0, (0, -1.5, 0), "madeira_escura", lados=4)
    m.bola(0.24, (0, 0, 0), "lampiao", lados=6, aneis=4)

    m = Modelo("arvorezinha")   # só para longe
    m.cano(0.3, 0.2, 2.4, (0, 0.6, 0), "tronco", lados=5)
    for x, y, z, r in ((0, 2.9, 0, 1.6), (0.9, 2.3, 0.4, 1.1), (-0.8, 2.4, -0.3, 1.2)):
        m.pedra(r, (x, y, z), ("folha", "folha2", "folha2"), int(r * 10), detalhe=2, torto=0.07)


def tunel():
    m = Modelo("tunel")   # boca em z = 0, virada para +z; vão de 10 m, com as duas calçadas
    arco = [(-5.0, 0.0), (-5.0, 1.6)] + [(-5.0 * math.cos(k * PI / 12), 1.6 + 4.4 * math.sin(k * PI / 12)) for k in range(1, 12)] + [(5.0, 1.6), (5.0, 0.0)]
    fora = [(-8.4, 0.0), (-8.4, 2.2), (-8.4, 4.4), (-8.4, 6.6), (-7.0, 8.6), (-4.6, 8.6), (-2.2, 8.6), (0.0, 8.6), (2.2, 8.6), (4.6, 8.6), (7.0, 8.6), (8.4, 6.6), (8.4, 4.4), (8.4, 2.2), (8.4, 0.0)]
    n = len(arco)
    v = [(x, y, 0.0) for x, y in arco + fora]
    m.malha(v, [[i, i + 1, n + i + 1, n + i] for i in range(n - 1)], "lajotas")
    v = [(x, y, 0.0) for x, y in fora] + [(x, y, -2.0) for x, y in fora]
    m.malha(v, [[i, i + 1, n + i + 1, n + i] for i in range(n - 1)], "cimento")
    # Aduelas em volta do vão, um tom sim, outro não.
    for i in range(n - 1):
        a, b = arco[i], arco[i + 1]
        q = lambda p, k: (p[0] * k, (p[1] - 1.6) * k + 1.6 if p[1] > 1.6 else p[1])
        pts = [a, b, q(b, 1.17), q(a, 1.17)]
        v = [(x, y, z) for z in (-0.1, 0.32) for x, y in pts]
        m.malha(v, [[4, 5, 6, 7], [0, 1, 5, 4], [2, 3, 7, 6], [1, 2, 6, 5], [3, 0, 4, 7]], "cimento" if i % 2 else "branco")
    m.caixa((17.4, 0.6, 1.0), (0, 8.8, -0.1), "cimento")
    m.caixa((6.6, 1.1, 0.24), (0, 7.55, 0.12), "ferro_velho")   # placa: o texto é do jogo
    # Por dentro: paredes escuras, com luz na parede, até sumir.
    v = [(x, y, z) for z in (0.0, -7.0, -20.0) for x, y in arco]
    m.malha(v, [[k * n + i, k * n + i + 1, (k + 1) * n + i + 1, (k + 1) * n + i] for k in range(2) for i in range(n - 1)], ["tunel"] * (n - 1) + ["breu"] * (n - 1))
    m.malha([(x, y, -20.0) for x, y in arco], [list(range(n))], "breu")
    for z in (-1.6, -4.6):
        for s in (-1, 1):
            m.caixa((0.12, 0.2, 1.3), (s * 4.72, 3.0, z), "luz")
    for s in (-1, 1):   # muros de arrimo
        m.caixa((3.4, 5.0, 1.0), (s * 9.6, 2.0, -0.4), "lajotas", (0, 0, s * -0.12))


def mobiliario():
    m = Modelo("ponto")   # ponto de ônibus
    m.caixa((3.4, 0.14, 1.5), (0, 2.6, 0), "azul")
    for x in (-1.5, 1.5):
        m.caixa((0.1, 2.6, 0.1), (x, 1.3, -0.6), "aco_escuro")
        m.caixa((0.1, 2.6, 0.1), (x, 1.3, 0.55), "aco_escuro")
    m.caixa((3.0, 1.5, 0.06), (0, 1.5, -0.6), "vidro")
    m.caixa((2.4, 0.1, 0.5), (0, 0.55, -0.25), "madeira_clara")
    for x in (-0.9, 0.9):
        m.caixa((0.1, 0.55, 0.4), (x, 0.27, -0.25), "aco_escuro")
    m.cano(0.05, 0.05, 3.2, (2.2, 1.6, 0.4), "aco_escuro", lados=6)
    m.caixa((0.75, 0.75, 0.08), (2.2, 3.0, 0.4), "azul")
    m.caixa((0.45, 0.3, 0.1), (2.2, 3.05, 0.4), "branco")

    m = Modelo("orelhao")
    m.cano(0.07, 0.07, 1.9, (0, 0.95, -0.3), "aco_escuro", lados=7)
    m.grade(lambda u, w: (0.62 * math.sin((u - 0.5) * 3.6) * math.sin(0.35 + w * 1.7), 1.25 + 1.25 * (1 - w) ** 0.8, 0.1 - 0.62 * math.cos((u - 0.5) * 3.6) * math.sin(0.35 + w * 1.7)), 10, 6, 0.05, "laranja")
    m.caixa((0.34, 0.5, 0.2), (0, 1.65, -0.3), "aco_escuro")
    m.tubo([(-0.24, 1.5, -0.2), (-0.26, 1.68, -0.12), (-0.24, 1.86, -0.2)], 0.045, "preto", 6)

    m = Modelo("lixeira")
    m.cano(0.05, 0.05, 1.1, (0, 0.55, 0), "aco_escuro", lados=6)
    m.torno([(0.24, 0), (0.3, 0.65), (0.33, 0.7), (0.2, 0.86)], 10, (0, 0.45, 0.25), ["laranja", "laranja", "aco_escuro"])

    m = Modelo("banco")
    for k in range(3):
        m.caixa((2.0, 0.07, 0.15), (0, 0.5, -0.18 + k * 0.18), "madeira")
        m.caixa((2.0, 0.15, 0.07), (0, 0.7 + k * 0.19, -0.33 - k * 0.04), "madeira")
    for x in (-0.8, 0.8):
        m.caixa((0.12, 0.5, 0.5), (x, 0.25, 0), "ferro_velho")

    m = Modelo("placa")   # lombada
    m.cano(0.05, 0.05, 2.9, (0, 1.45, 0), "aco_escuro", lados=6)
    m.chapa([(-0.52, 0), (0, -0.52), (0.52, 0), (0, 0.52)], 0.06, (0, 2.7, 0.04), "amarelo")
    m.chapa([(-0.24, -0.08), (0.24, -0.08), (0.12, 0.06), (-0.12, 0.06)], 0.09, (0, 2.7, 0.04), "preto")

    m = Modelo("pare")
    m.cano(0.05, 0.05, 2.9, (0, 1.45, 0), "aco_escuro", lados=6)
    m.cano(0.46, 0.46, 0.06, (0, 2.7, 0.04), "vermelho", (PI / 2, 0, 0), 8)
    m.caixa((0.6, 0.12, 0.09), (0, 2.7, 0.04), "branco")

    m = Modelo("jornal")   # banca de jornal
    m.caixa((3.2, 2.5, 2.0), (0, 1.25, 0), "verde", quina=0.2)
    m.caixa((3.7, 0.2, 2.6), (0, 2.6, 0.1), "branco", quina=0.25)
    m.caixa((2.5, 1.3, 0.1), (0, 1.5, 1.0), "janela")
    for i in range(6):
        for y in (1.15, 1.75):
            m.caixa((0.32, 0.44, 0.04), (-1.0 + i * 0.4, y, 1.08), ("vermelho", "amarelo", "azul", "branco", "rosa")[(i + int(y * 2)) % 5])
    m.caixa((2.6, 0.12, 0.6), (0, 0.75, 1.25), "madeira_clara")

    m = Modelo("canteiro")   # mudinha na calçada
    m.caixa((1.1, 0.3, 1.1), (0, 0.15, 0), "tijolos")
    m.cano(0.08, 0.06, 1.7, (0, 1.0, 0), "tronco", lados=6)
    for x, y, z, r in ((0, 2.3, 0, 0.72), (0.4, 2.0, 0.1, 0.45), (-0.4, 2.05, 0, 0.5)):
        m.pedra(r, (x, y, z), ("folha", "folha3"), int(r * 20), detalhe=2, torto=0.08)

    m = Modelo("mureta")   # 4 m de muro baixo com grade, na frente das casas
    m.caixa((4.0, 0.7, 0.25), (0, 0.35, 0), "tijolos")
    m.caixa((4.0, 0.12, 0.36), (0, 0.75, 0), "cimento")
    m.caixa((0.36, 1.5, 0.36), (-1.85, 0.75, 0), "cimento")
    m.caixa((3.6, 0.06, 0.06), (0.1, 1.35, 0), "ferro_velho")
    for i in range(9):
        m.caixa((0.05, 0.7, 0.05), (-1.4 + i * 0.4, 1.1, 0), "ferro_velho")

    m = Modelo("fios")   # 16 m entre dois postes, um pouco bagunçados
    for y, z, b in ((5.05, 0.75, 0.6), (5.05, -0.75, 0.7), (5.05, 0.3, 0.45), (4.6, 0.05, 0.9)):
        m.tubo([(-8 + k * 2, y - b * (1 - ((k - 4) / 4) ** 2), z) for k in range(9)], 0.025, "borracha", 3)

    m = Modelo("escadaria")   # sobe o barranco: 7 m de fundo e 2,7 de altura
    for k in range(14):
        m.caixa((2.4, 0.42, 0.56), (0, -0.02 + k * 0.193, 3.25 - k * 0.5), "cimento")
    for s in (-1, 1):
        m.tubo([(s * 1.25, 0.95, 3.4), (s * 1.25, 3.7, -3.6)], 0.05, "ferro_velho", 5)
        for k in range(5):
            m.cano(0.04, 0.04, 1.1, (s * 1.25, 0.45 + k * 0.67, 3.2 - k * 1.65), "ferro_velho", lados=5)


sobrado()
loja("mercado", "verde", "punho")
loja("padaria", "vermelho", "punho")
igreja()
barracos()
tunel()
mobiliario()
