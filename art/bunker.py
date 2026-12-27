"""A sala secreta do vizinho: patinhos de borracha e pintinhos de corda em trajes de gala e a mobília de quem leva isso a sério."""
from formas import *


def corpo(m, cor="pato"):
    m.bola(0.17, (0, 0.13, 0), cor, (0.95, 0.8, 1.25), 12, 7)
    m.tubo([(0, 0.18, -0.15), (0, 0.25, -0.24), (0, 0.29, -0.27)], [0.08, 0.045, 0.01], cor, 7)
    m.bola(0.115, (0, 0.32, 0.09), cor, lados=12, aneis=7)
    for s in (-1, 1):
        m.bola(0.09, (s * 0.145, 0.16, -0.03), cor, (0.35, 0.65, 1.2), 8, 5)
        m.bola(0.02, (s * 0.055, 0.355, 0.185), "preto", lados=7, aneis=4)
    m.bola(0.055, (0, 0.3, 0.205), "laranja", (1.15, 0.45, 1.0), 9, 5)


def patos():
    m = Modelo("pato")
    corpo(m)
    m = Modelo("pato_rei")
    corpo(m)
    m.torno([(0.075, 0), (0.085, 0.05)], 10, (0, 0.41, 0.08), "ouro")
    for k in range(5):
        a = k * 2 * PI / 5
        m.torno([(0.022, 0), (0.002, 0.06)], 5, (math.sin(a) * 0.075, 0.45, 0.08 + math.cos(a) * 0.075), "ouro")
    m.torno([(0.12, 0.2), (0.2, 0.02)], 12, (0, 0.02, -0.05), "manto_real", escala=(0.95, 1, 1.1))
    m = Modelo("pato_marujo")
    corpo(m)
    m.torno([(0.1, 0), (0.105, 0.03), (0.09, 0.05), (0.02, 0.055)], 12, (0, 0.415, 0.08), ["azul", "branco", "branco"], (-0.15, 0, 0.12))
    m.torno([(0.1, 0.02), (0.125, 0)], 10, (0, 0.22, 0.06), "azul")
    m = Modelo("pato_gala")   # óculos escuros e bigode
    corpo(m)
    for s in (-1, 1):
        m.caixa((0.085, 0.05, 0.02), (s * 0.055, 0.355, 0.2), "preto", quina=0.006)
    m.caixa((0.05, 0.012, 0.02), (0, 0.365, 0.2), "preto")
    m.tubo([(-0.075, 0.27, 0.21), (0, 0.285, 0.245), (0.075, 0.27, 0.21)], [0.006, 0.018, 0.006], "bigode", 6)
    m = Modelo("pato_ouro")   # o preferido, num pedestal
    m.torno([(0.55, 0), (0.55, 0.12), (0.4, 0.18), (0.34, 0.9), (0.46, 0.98), (0.46, 1.08), (0.02, 1.08)], 16, mat=["branco", "branco", "cimento", "branco", "branco", "veludo"])
    m.torno([(0.3, 0), (0.4, 0.07), (0.3, 0.14), (0.02, 0.15)], 14, (0, 1.06, 0), "veludo")
    m.quadro = lugar((0, 1.17, 0), escala=(2.6, 2.6, 2.6))
    corpo(m, "ouro")


def pinto(m):
    """Pintinho de corda: a chave nas costas mostra que é de brinquedo."""
    m.bola(0.18, (0, 0.21, 0), "pintinho", (1, 0.95, 1.05), 13, 8)
    m.bola(0.135, (0, 0.42, 0.05), "pintinho", lados=12, aneis=7)
    m.torno([(0.035, 0), (0.004, 0.09)], 7, (0, 0.4, 0.165), "laranja", (PI / 2, 0, 0))
    for k in (-1, 0, 1):
        m.tubo([(k * 0.015, 0.54, 0.04), (k * 0.045, 0.6 - abs(k) * 0.02, 0.02)], [0.014, 0.004], "pintinho", 5)
    for s in (-1, 1):
        m.bola(0.021, (s * 0.062, 0.45, 0.165), "preto", lados=8, aneis=5)
        m.bola(0.028, (s * 0.1, 0.4, 0.145), "rosa", (1, 0.7, 0.5), 7, 4)
        m.bola(0.09, (s * 0.165, 0.22, -0.01), "pintinho", (0.4, 0.75, 1.1), 8, 5)
        m.tubo([(s * 0.07, 0.06, 0.02), (s * 0.07, 0.015, 0.02)], 0.014, "laranja", 5)
        for k in (-1, 0, 1):
            m.tubo([(s * 0.07, 0.012, 0.01), (s * 0.07 + k * 0.035, 0.012, 0.09)], 0.012, "laranja", 5)
        m.bola(0.045, (s * 0.045, 0.26, -0.27), "aco", (1, 0.85, 0.25), 9, 5)
    m.tubo([(0, 0.24, -0.16), (0, 0.26, -0.27)], 0.014, "aco", 6)


def pintos():
    pinto(Modelo("pintinho"))
    m = Modelo("reinaldo")   # o de cartola: gravata, monóculo e postura
    pinto(m)
    m.torno([(0.15, 0), (0.15, 0.016), (0.09, 0.02), (0.085, 0.05), (0.095, 0.2), (0.01, 0.2)], 14, (0, 0.525, 0.04), ["preto", "preto", "vermelho", "preto", "preto"], (-0.08, 0, 0))
    for s in (-1, 1):
        m.malha([(0, 0.31, 0.19), (s * 0.08, 0.35, 0.18), (s * 0.08, 0.27, 0.19)], [[0, 1, 2]], "vermelho")
    m.tubo([(0.062 + math.cos(k * PI / 5) * 0.042, 0.45 + math.sin(k * PI / 5) * 0.042, 0.182) for k in range(11)], 0.006, "ouro", 5)
    m.tubo([(0.1, 0.43, 0.18), (0.15, 0.33, 0.17), (0.12, 0.26, 0.19)], 0.004, "ouro", 4)


def elos(m, a, b, n, r=0.055, mat="aco"):
    """Corrente de `a` até `b`, um elo de lado e outro de frente."""
    a, b = Vector(a), Vector(b)
    d = (b - a) / n
    e = d.normalized()
    u = e.cross(Vector((0, 0, 1)))
    u = (u if u.length > 0.1 else e.cross(Vector((1, 0, 0)))).normalized()
    for i in range(n):
        lado = u if i % 2 else e.cross(u)
        c = a + d * (i + 0.5)
        m.tubo([c + e * math.cos(k * PI / 4) * d.length * 0.68 + lado * math.sin(k * PI / 4) * r for k in range(9)], r * 0.27, mat, 5)


def castigo():
    m = Modelo("correntes")   # barra na parede (z = 0) com cinco correntes, 2 m
    m.tubo([(-1.1, 0, 0.12), (1.1, 0, 0.12)], 0.035, "ferro_velho", 7)
    for x in (-1.0, 1.0):
        m.caixa((0.12, 0.2, 0.12), (x, 0, 0.06), "ferro_velho")
    for x, n in ((-0.8, 9), (-0.4, 5), (0.0, 11), (0.4, 6), (0.8, 9)):
        elos(m, (x, -0.02, 0.12), (x, -0.02 - n * 0.12, 0.12), n)

    m = Modelo("algemas")   # penduradas por um elo em y = 0
    elos(m, (-0.14, -0.05, 0.05), (0.14, -0.05, 0.05), 3, 0.03)
    for s in (-1, 1):
        m.tubo([(s * 0.2 + math.sin(k * PI / 7) * 0.11, -0.19 + math.cos(k * PI / 7) * 0.12, 0.05) for k in range(15)], 0.022, "prata", 7)
        m.caixa((0.09, 0.08, 0.06), (s * 0.2, -0.06, 0.05), "prata", quina=0.015)
        m.bola(0.012, (s * 0.2, -0.06, 0.085), "preto", lados=6, aneis=4)

    m = Modelo("cadeado")
    m.caixa((0.26, 0.22, 0.1), (0, 0.11, 0), "ouro", quina=0.03)
    m.tubo([(-0.08, 0.2, 0), (-0.08, 0.32, 0), (0, 0.38, 0), (0.08, 0.32, 0), (0.08, 0.2, 0)], 0.022, "aco", 7)
    m.bola(0.03, (0, 0.12, 0.05), "preto", (1, 1, 0.4), 8, 5)

    m = Modelo("cela")   # xadrez de pintinho: 1,1 m, com porta de grades
    m.caixa((1.1, 0.08, 0.7), (0, 0.04, 0), "ferro_velho")
    m.caixa((1.1, 0.08, 0.7), (0, 0.96, 0), "ferro_velho")
    for k in range(9):
        m.cano(0.018, 0.018, 0.9, (-0.52 + k * 0.13, 0.5, 0.32), "aco_escuro", lados=6)
    for s in (-1, 1):
        for k in range(4):
            m.cano(0.018, 0.018, 0.9, (s * 0.52, 0.5, -0.3 + k * 0.17), "aco_escuro", lados=6)
    elos(m, (-0.3, 0.45, 0.36), (0.3, 0.45, 0.36), 6, 0.04)


def televisao():
    m = Modelo("tv_fotos")   # tubo de 1,3 m num rack, com videocassete; a tela é do jogo
    m.caixa((1.9, 0.55, 0.6), (0, 0.28, 0), "madeira", quina=0.03)
    m.caixa((0.7, 0.14, 0.4), (-0.35, 0.36, 0.13), "breu")
    m.caixa((0.3, 0.03, 0.02), (-0.4, 0.38, 0.34), "aco_escuro")
    m.caixa((0.08, 0.03, 0.02), (-0.12, 0.38, 0.34), "luz_verde")
    for k in range(5):
        m.caixa((0.07, 0.24, 0.3), (0.3 + k * 0.09, 0.42, 0.18), ("preto", "carvao", "vermelho")[k % 3], (0, 0, -0.12 if k == 4 else 0))
    m.caixa((1.7, 1.2, 0.55), (0, 1.16, 0), "madeira_escura", quina=0.04)
    m.caixa((1.3, 1.0, 0.04), (-0.14, 1.17, 0.28), "breu")
    for y in (1.5, 1.28):
        m.torno([(0.07, 0), (0.06, 0.05)], 10, (0.68, y, 0.27), "ouro", (PI / 2, 0, 0))
    for k in range(4):
        m.caixa((0.18, 0.02, 0.02), (0.68, 0.85 + k * 0.06, 0.28), "ouro")
    for s in (-1, 1):
        m.tubo([(0, 1.76, -0.1), (s * 0.45, 2.3, -0.1)], 0.014, "aco", 5)

    m = Modelo("bolo")
    m.torno([(0.42, 0), (0.42, 0.03), (0.34, 0.03), (0.34, 0.25), (0.22, 0.27), (0.22, 0.45), (0.01, 0.46)], 16, mat=["prata", "prata", "rosa", "branco", "rosa", "branco"])
    for k in range(5):
        a = k * 2 * PI / 5
        m.cano(0.014, 0.014, 0.14, (math.cos(a) * 0.13, 0.52, math.sin(a) * 0.13), "azul", lados=6)
        m.bola(0.022, (math.cos(a) * 0.13, 0.62, math.sin(a) * 0.13), "luz", (0.8, 1.5, 0.8), 6, 4)


def mobilia():
    m = Modelo("prateleira")   # 2,6 m de largo, fundo em z = 0
    m.caixa((2.6, 2.5, 0.06), (0, 1.25, 0.03), "madeira_escura")
    for x in (-1.3, 1.3):
        m.caixa((0.1, 2.6, 0.46), (x, 1.3, 0.22), "madeira")
    for k in range(5):
        m.caixa((2.6, 0.07, 0.46), (0, 0.1 + k * 0.6, 0.22), "madeira")
    m.caixa((2.8, 0.12, 0.54), (0, 2.62, 0.24), "ouro")

    m = Modelo("porta_bunker")   # vão de 1,5 x 2,1 m, dobradiça à esquerda
    for x in (-0.95, 0.95):
        m.caixa((0.4, 2.5, 0.5), (x, 1.25, 0), "ferro_velho")
    m.caixa((2.3, 0.4, 0.5), (0, 2.3, 0), "ferro_velho")
    for x in (-0.95, 0.95):
        for y in (0.3, 1.0, 1.7, 2.3):
            m.bola(0.05, (x, y, 0.26), "aco", lados=7, aneis=4)
    m.bola(0.12, (0, 2.62, 0.2), "alarme", (1, 0.8, 1), 10, 6)
    m.parte("folha", (-0.75, 0, 0))
    m.caixa((1.5, 2.1, 0.16), (0, 1.05, 0), "vermelho")
    for y in (0.3, 1.85):
        m.caixa((1.5, 0.1, 0.2), (0, y, 0), "aco_escuro")
    m.torno([(0.27, -0.12), (0.3, -0.12), (0.3, 0.12), (0.2, 0.12)], 14, (0, 1.5, 0), "aco", (PI / 2, 0, 0))
    m.torno([(0.21, -0.1), (0.21, 0.1)], 14, (0, 1.5, 0), "alarme", (PI / 2, 0, 0))
    m.tubo([(math.cos(k * PI / 6) * 0.22, 0.85 + math.sin(k * PI / 6) * 0.22, 0.2) for k in range(13)], 0.03, "ouro", 6)
    for k in range(3):
        m.tubo([(0, 0.85, 0.16), (math.cos(k * 2.09) * 0.22, 0.85 + math.sin(k * 2.09) * 0.22, 0.2)], 0.022, "ouro", 5)

    m = Modelo("cortina")   # 1 m de pregas de veludo, 3 m de altura
    n = 17
    onda = lambda i: 0.07 * math.sin(i * PI / 2)
    v = [(-0.5 + i / (n - 1), y, onda(i) * (1.0 if y else 1.4)) for y in (0.0, 3.0) for i in range(n)]
    m.malha(v, [[i, i + 1, n + i + 1, n + i] for i in range(n - 1)], ["veludo", "veludo2"])

    m = Modelo("poltrona")
    m.caixa((1.1, 0.45, 1.0), (0, 0.3, 0), "veludo2", quina=0.12)
    m.caixa((0.8, 0.2, 0.8), (0, 0.58, 0.06), "veludo", quina=0.12)
    m.caixa((1.1, 1.1, 0.28), (0, 0.95, -0.42), "veludo2", (-0.12, 0, 0), (0.86, 1), 0.08)
    for x in (-0.3, 0, 0.3):
        for y in (0.85, 1.15):
            m.bola(0.03, (x, y, -0.3 - (y - 0.85) * 0.13), "ouro", lados=6, aneis=4)
    for s in (-1, 1):
        m.tubo([(s * 0.52, 0.72, -0.4), (s * 0.52, 0.74, 0.42)], 0.13, "veludo2", 9)
        m.cano(0.05, 0.03, 0.12, (s * 0.42, 0.04, 0.4), "ouro")

    m = Modelo("banheira")   # espuma até a borda
    m.torno([(0.3, 0.16), (0.48, 0.2), (0.58, 0.45), (0.62, 0.72), (0.68, 0.76), (0.6, 0.78), (0.56, 0.68)], 18, mat="branco", escala=(1, 1, 1.6))
    m.torno([(0.57, 0.68), (0.57, 0.7)], 18, mat="agua", escala=(1, 1, 1.6))
    for i in range(22):
        a, d = i * 2.4, 0.09 * math.sqrt(i) + 0.08
        m.bola(0.1 + 0.03 * (i % 3), (math.cos(a) * d, 0.72, math.sin(a) * d * 1.6), "nuvem", (1, 0.7, 1), 7, 5)
    for x in (-0.36, 0.36):
        for z in (-0.6, 0.6):
            m.bola(0.09, (x, 0.09, z), "ouro", (1, 1, 1.2), 7, 5)
    m.tubo([(0, 0.5, -1.12), (0, 1.1, -1.12), (0, 1.15, -0.9), (0, 1.05, -0.85)], 0.04, "ouro", 7)

    m = Modelo("neon")   # contorno de um pato, 2 m
    pts = [(-0.95, 0.55), (-0.75, 0.05), (-0.2, -0.15), (0.45, -0.08), (0.75, 0.3), (0.55, 0.65), (0.72, 0.95), (0.6, 1.3), (0.25, 1.42), (-0.05, 1.2), (-0.05, 0.85), (0.0, 0.62), (-0.45, 0.5), (-0.95, 0.55)]
    m.tubo([(x, y, 0) for x, y in pts], 0.035, "neon", 6)
    m.tubo([(0.72, 1.12, 0), (1.05, 1.05, 0), (0.72, 0.95, 0)], 0.035, "neon2", 6)
    m.bola(0.05, (0.38, 1.12, 0), "neon2", lados=7, aneis=4)

    m = Modelo("globo")
    m.cano(0.015, 0.015, 0.5, (0, 0.55, 0), "aco_escuro", lados=5)
    m.quina = 5
    m.torno([(math.sin(PI * k / 8) * 0.3, -math.cos(PI * k / 8) * 0.3) for k in range(9)], 14, mat=["prata", "rosa", "aco", "branco"])

    for nome, chapeu in (("quadro_pato", False), ("quadro_dono", True)):
        m = Modelo(nome)   # retrato oval, pendurado em z = 0
        m.caixa((1.1, 1.4, 0.08), (0, 0, 0.04), "ouro", quina=0.0)
        m.caixa((0.9, 1.2, 0.04), (0, 0, 0.08), "tinta")
        m.quadro = lugar((0, -0.42, 0.1), escala=(1.9, 1.9, 0.2))
        if not chapeu:
            corpo(m)
        else:   # ele, abraçado ao pato
            m.bola(0.2, (0, 0.06, 0), "regata", (1.1, 1, 1), 10, 6)
            m.bola(0.13, (0, 0.35, 0), "pele", lados=11, aneis=7)
            m.torno([(0.22, 0), (0.12, 0.02), (0.1, 0.11), (0.01, 0.12)], 12, (0, 0.44, 0), ["palha", "fita", "palha"])
            m.tubo([(-0.08, 0.31, 0.12), (0, 0.33, 0.14), (0.08, 0.31, 0.12)], [0.006, 0.022, 0.006], "bigode", 6)
            m.bola(0.07, (0.02, 0.1, 0.2), "pato", (1, 0.9, 1), 9, 6)
            m.bola(0.045, (0.04, 0.19, 0.25), "pato", lados=8, aneis=5)

    m = Modelo("sala_dele")   # sofá, tevê, tapete e abajur: 5 x 4 m
    m.caixa((3.0, 0.04, 2.2), (0, 0.02, 0), "barrado", quina=0.2)
    m.caixa((2.6, 0.05, 1.8), (0, 0.025, 0), "palha", quina=0.2)
    m.caixa((2.3, 0.45, 0.95), (0, 0.3, -1.75), "verde", quina=0.1)
    m.caixa((2.3, 0.8, 0.28), (0, 0.8, -2.1), "verde", (-0.1, 0, 0), quina=0.08)
    for x in (-0.55, 0.55):
        m.caixa((0.95, 0.18, 0.75), (x, 0.6, -1.7), "palma2", quina=0.08)
    m.caixa((1.3, 0.5, 0.5), (-2.1, 0.25, 1.4), "madeira", (0, PI / 2, 0))
    m.caixa((1.0, 0.75, 0.55), (-2.1, 0.88, 1.4), "madeira_escura", (0, PI / 2, 0), quina=0.05)
    m.caixa((0.72, 0.52, 0.05), (-1.81, 0.9, 1.45), "luz_tv", (0, PI / 2, 0))
    for s in (-1, 1):
        m.tubo([(-2.1, 1.25, 1.4), (-2.1, 1.75, 1.4 + s * 0.3)], 0.014, "aco", 4)
    m.cano(0.03, 0.03, 1.5, (1.6, 0.75, -1.8), "madeira_escura", lados=6)
    m.torno([(0.34, 0), (0.2, 0.36)], 12, (1.6, 1.4, -1.8), "luz")


patos()
pintos()
castigo()
televisao()
mobilia()
