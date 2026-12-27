"""Mãos e ferramentas. O cabo corre em z, com a cabeça em -z e o lado bonito em +y; a origem é a mão de trás.
Os braços são peças soltas, com o pulso na origem e já saindo reto da mão: scripts/hands.gd os gira a cada quadro."""
import re

from formas import *

POSES = open(os.path.join(RAIZ, "scripts", "hands.gd"), encoding="utf-8").read()


def cotovelo(nome, at, esquerda=False):
    """Direção do cotovelo vista pela ferramenta parada. As poses vêm do jogo, para nunca discordarem."""
    def vetor(achado):
        return Vector([float(n) for n in achado.split(",")])
    pose = re.search(r'"%s": \{"pronta": \[Vector3\(([^)]*)\), Vector3\(([^)]*)\)' % nome, POSES)
    alvo = vetor(re.search(r'"braco_%s": Vector3\(([^)]*)\)' % ("e" if esquerda else "d"), POSES)[1])
    return giro(vetor(pose[2])).to_3x3().transposed() @ (alvo - vetor(pose[1])) - Vector(at)


def mao(m, at, cima, r, esquerda=False, tomba=0.0, solta=False):
    """Luva fechada num cabo de raio `r`. `cima` segue o cabo até a cabeça. `tomba` inclina a palma para o pé do cabo,
    como numa mão de verdade: sem isso o pulso quebra quando o braço vem na direção do cabo. `solta` deixa o jogo girar e escorregar a mão."""
    lado = "e" if esquerda else "d"
    if solta:
        m.parte("mao_" + lado, at)
    u = Vector(cima).normalized()
    t = -cotovelo(m.nome, at, esquerda)
    t = (t - u * t.dot(u)).normalized()          # dos pulsos aos nós dos dedos
    p = u.cross(t) if esquerda else t.cross(u)   # do cabo às costas da mão
    antes = m.quadro
    m.quadro = Matrix.Translation(at) @ Matrix((p, t, u)).transposed().to_4x4()

    def volta(graus, raio, z):
        a = math.radians(graus)
        return (math.cos(a) * raio, math.sin(a) * raio, z)
    def palma(x, y, z):
        return (x, y, z - tomba * max(0.022 - y, 0.0))
    massa = []
    for i, z in enumerate((-0.04, -0.001, 0.038)):
        g = (0.0178, 0.0198, 0.019)[i]
        R = r + g * 0.86
        massa.append(([volta(48, R + 0.017, z), volta(92, R + 0.009, z), volta(140, R + 0.004, z), volta(190, R, z), volta(228, R, z)], [g * 1.08, g * 1.04, g, g * 0.98, g * 0.9]))
        massa.append(([volta(48, R + 0.016, z), palma(r + 0.027, -0.012, z * 0.92), palma(r + 0.024, -0.055, z * 0.62)], [g * 1.08, 0.022, 0.022]))
    massa.append(([palma(r + 0.022, -0.05, 0.0), palma(r + 0.02, -0.092, 0.0)], [0.032, 0.029]))
    # Polegar gordo, subindo pelo cabo.
    massa.append(([palma(r + 0.012, -0.05, 0.012), volta(-72, r + 0.027, 0.04), volta(-112, r + 0.02, 0.06), volta(-150, r + 0.0175, 0.072)], [0.026, 0.0225, 0.0205, 0.0195]))
    pele = m.fundido(massa, "luva")
    # Três pespontos nas costas, a marca de toda luva de desenho.
    for z in (-0.021, 0.0, 0.021):
        linha = []
        for k in range(5):
            y = 0.018 - k * 0.0125
            q = pele.ray_cast(Vector(palma(0.3, y, z * (1.12 - k * 0.09))), Vector((-1, 0, 0)))[0]
            if q:
                linha.append(q + Vector((0.0004, 0, 0)))
        m.tubo(linha, [0.0012] + [0.0027] * (len(linha) - 2) + [0.0012], "costura", 6)
    # Risco de tinta no vale entre os dedos: sem ele a mão vira uma massa só.
    for z in (-0.021, 0.0185):
        linha = []
        for a in range(38, 236, 18):
            fora = Vector(volta(a, 0.3, z))
            q = pele.ray_cast(fora, -Vector((fora.x, fora.y, 0)).normalized())[0]
            if q:
                linha.append(q)
        m.tubo(linha, [0.0006] + [0.0021] * (len(linha) - 2) + [0.0012], "tinta", 6)
    pulso = m.quadro @ Vector(palma(r + 0.02, -0.086, 0.0))
    reto = (m.quadro.to_3x3() @ Vector((0, -1, -tomba))).normalized()
    m.quadro = antes

    m.parte("braco_" + lado, pulso, "mao_" + lado if solta else None)
    m.quadro = Matrix.Translation(pulso) @ Vector((0, 1, 0)).rotation_difference(reto).to_matrix().to_4x4()
    m.torno([(0.024, -0.018), (0.031, -0.012), (0.036, 0.002), (0.041, 0.024), (0.047, 0.045)], 18, mat="luva")
    m.torno([(0.03, 0.036), (0.05, 0.036), (0.056, 0.042), (0.057, 0.052), (0.053, 0.06), (0.03, 0.061)], 18, mat="vermelho")
    m.torno([(0.034, 0.03), (0.037, 0.09), (0.045, 0.17), (0.047, 0.22)], 16, mat="pele")
    m.torno([(0.04, 0.186), (0.056, 0.182), (0.063, 0.19), (0.064, 0.226), (0.058, 0.236), (0.05, 0.237)], 18, mat="manga2")
    m.torno([(0.052, 0.225), (0.06, 0.25), (0.063, 0.33), (0.07, 0.42), (0.074, 0.9)], 16, mat="manga")
    m.quadro = antes
    m.parte(m.nome)


def anel(m, r, z, largura, mat, lados=16):
    """Argola de bordas redondas em volta do cabo."""
    c = largura * 0.28
    m.torno([(r - c, -largura / 2), (r, -largura / 2 + c), (r, largura / 2 - c), (r - c, largura / 2)], lados, (0, 0, z), mat, (PI / 2, 0, 0))


def cabo(m, perfil, mat="madeira", lados=16):
    m.torno([(r, z) for r, z in perfil], lados, (0, 0, 0), mat, (PI / 2, 0, 0))


def folha(m, meia, comprimento, fundo, borda, grossura, z0, mat="aco", fio="fio", linhas=16):
    """Lâmina côncava: `meia(v)` dá a meia largura, `fundo(s, v)` a altura. A beirada clara tem largura constante."""
    v, f, mats, cols = [], [], [], 11
    for lado in (0, 1):
        for j in range(linhas + 1):
            q = min(j / (linhas - 1) * (1 - borda / comprimento), 1 - borda / comprimento) if j < linhas else 1.0
            w = max(meia(min(q, 0.972)), 0.004)
            b = min(borda / w, 0.45)
            for i in range(cols):
                s = -1.0 if i == 0 else 1.0 if i == cols - 1 else (-1 + b) + (2 - 2 * b) * (i - 1) / (cols - 3)
                v.append((s * w, fundo(s, q) - lado * grossura, z0 - q * comprimento - (w * 0.35 * (1 - s * s) if j == linhas else 0)))
    n = (linhas + 1) * cols
    for j in range(linhas):
        for i in range(cols - 1):
            a = [j * cols + i, j * cols + i + 1, (j + 1) * cols + i + 1, (j + 1) * cols + i]
            claro = i in (0, cols - 2) or j == linhas - 1
            f += [a, [k + n for k in a]]
            mats += [fio if claro else mat] * 2
    beira = list(range(cols)) + [j * cols + cols - 1 for j in range(1, linhas + 1)] + [linhas * cols + i for i in range(cols - 2, -1, -1)] + [j * cols for j in range(linhas - 1, 0, -1)]
    for a, b in zip(beira, beira[1:] + beira[:1]):
        f.append([a, b, b + n, a + n])
        mats.append(fio)
    m.malha(v, f, mats)


def colher():
    m = Modelo("colher")
    m.quina = 34
    # Colher de sopa enorme: cabo que alarga na ponta e pescoço fino.
    m.tubo([(0, 0.004, 0.098), (0, 0.004, 0.09), (0, 0.002, 0.065), (0, 0, 0.03), (0, 0, -0.06), (0, 0.004, -0.12), (0, 0.002, -0.165), (0, -0.012, -0.2)],
        [0.012, 0.021, 0.021, 0.0135, 0.0125, 0.012, 0.013, 0.017], "aco", 14, (1.15, 0.62))
    m.bola(0.0115, (0, 0.0145, 0.076), "vermelho", (1, 0.6, 1.2), 14, 8)
    ovo = lambda v: 0.071 * max(math.sin(PI * min(0.05 + v * 0.95, 1.0) ** 0.86), 0.0) ** 0.55
    folha(m, ovo, 0.185, lambda s, v: 0.004 - 0.034 * (1 - s * s) * math.sin(PI * min(max(v, 0.03), 1.0)) ** 0.7, 0.009, 0.007, -0.185)
    mao(m, (0, 0, 0), (0, 0, -1), 0.013, tomba=0.6)


def pa():
    m = Modelo("pa")
    m.quina = 34
    cabo(m, [(0.02, -0.1), (0.021, -0.16), (0.0215, -0.4), (0.024, -0.6)])
    # Punho em D, na largura da mão.
    for l in (-1, 1):
        m.tubo([(l * 0.01, 0, -0.14), (l * 0.04, 0, -0.112), (l * 0.071, 0, -0.07), (l * 0.077, 0, 0.0)], [0.014, 0.014, 0.0135, 0.0135], "vermelho", 12)
    m.torno([(0.012, -0.09), (0.018, -0.084), (0.0195, 0.0), (0.018, 0.084), (0.012, 0.09)], 14, (0, 0, 0), "vermelho", (0, 0, PI / 2))
    anel(m, 0.026, -0.15, 0.03, "aco_escuro")
    m.quadro = Matrix.Translation((0, 0, -0.18))
    # Encaixe de aço que entra na lâmina, com rebites.
    m.tubo([(0, 0, -0.34), (0, 0, -0.35), (0, 0, -0.43), (0, -0.002, -0.5), (0, -0.004, -0.58), (0, -0.006, -0.64)], [0.028, 0.032, 0.033, 0.029, 0.019, 0.004], "aco_escuro", 16, (1, 0.8))
    anel(m, 0.036, -0.345, 0.022, "fio")
    for z in (-0.385, -0.425):
        m.bola(0.0075, (0, 0.026, z), "fio", (1, 0.6, 1), 10, 6)
    corpo = lambda v: 0.132 * max(1 - max((v - 0.42) / 0.58, 0.0) ** 2.3, 0.0) ** 0.62 * (1 - 0.1 * max(1 - v / 0.1, 0.0))
    folha(m, corpo, 0.31, lambda s, v: -0.012 + 0.034 * abs(s * corpo(min(v, 0.972)) / 0.132) ** 2.2 + 0.03 * v * v, 0.014, 0.011, -0.455)
    for s in (-1, 1):   # onde se pisa
        m.torno([(0.006, -0.05), (0.0125, -0.044), (0.0125, 0.044), (0.006, 0.05)], 12, (s * 0.074, 0.012, -0.455), "aco_escuro", (0, 0, PI / 2 + s * 0.16))
    m.quadro = Matrix.Identity(4)
    mao(m, (0, 0, 0), (-1, 0, 0), 0.0195)
    mao(m, (0, 0, -0.4), (0, 0, -1), 0.0218, True, 0.45, True)


def picareta():
    m = Modelo("picareta")
    m.quina = 34
    cabo(m, [(0.018, 0.17), (0.029, 0.16), (0.03, 0.135), (0.0225, 0.09), (0.0215, -0.1), (0.024, -0.3), (0.029, -0.5), (0.03, -0.53), (0.02, -0.545)], "madeira_escura")
    for k in range(4):   # fita vermelha
        anel(m, 0.0275, -0.292 - k * 0.0185, 0.021, "vermelho")
    # Cabeça em arco: bico para baixo, enxó para cima, fio claro nas quinas.
    def arco(y):
        return (0, y, -0.455 + 1.15 * y * y)
    ys = [0.0, 0.05, 0.1, 0.155, 0.205, 0.25]
    m.varre([arco(-y) for y in ys] + [arco(-0.292)], [(0.062, 0.084, 0.013), (0.058, 0.078, 0.013), (0.052, 0.068, 0.012), (0.044, 0.056, 0.01), (0.034, 0.042, 0.008), (0.022, 0.026, 0.005), (0.004, 0.004, 0.001)], "aco_escuro", "aco")
    m.varre([arco(y) for y in ys[:5]] + [arco(0.235)], [(0.062, 0.084, 0.013), (0.06, 0.076, 0.013), (0.064, 0.062, 0.012), (0.08, 0.044, 0.01), (0.1, 0.026, 0.007), (0.108, 0.018, 0.005)], "aco_escuro", "aco")
    m.varre([arco(-0.232), arco(-0.262), arco(-0.296)], [(0.033, 0.039, 0.007), (0.021, 0.024, 0.005), (0.003, 0.003, 0.0008)], "fio", "fio")
    m.varre([arco(0.228), arco(0.262)], [(0.112, 0.024, 0.006), (0.12, 0.005, 0.001)], "fio", "fio")
    # Colar grosso com rebites dos dois lados.
    m.varre([(0, 0, -0.392), (0, 0, -0.4), (0, 0, -0.51), (0, 0, -0.518)], [(0.07, 0.078, 0.014), (0.084, 0.092, 0.016), (0.084, 0.092, 0.016), (0.07, 0.078, 0.014)], "ferro_velho", "aco_escuro")
    for s in (-1, 1):
        for y in (-0.022, 0.022):
            m.bola(0.0095, (s * 0.042, y, -0.455), "ouro", (0.6, 1, 1), 10, 6)
    mao(m, (0, 0, 0.06), (0, 0, -1), 0.0225, True, 0.5, True)
    mao(m, (0, 0, -0.2), (0, 0, -1), 0.0225, False, 0.5, True)


def britadeira():
    m = Modelo("britadeira")
    m.quina = 34
    # Punho traseiro em D: a mão direita fecha na barra vertical.
    m.torno([(0.014, -0.075), (0.0205, -0.066), (0.0215, 0.0), (0.0205, 0.066), (0.014, 0.075)], 14, (0, 0, 0), "borracha")
    for s in (-1, 1):
        m.varre([(0, s * 0.077, 0.018), (0, s * 0.08, -0.02), (0, s * 0.066, -0.075), (0, s * 0.05, -0.13)], [(0.04, 0.026, 0.007), (0.046, 0.032, 0.008), (0.05, 0.036, 0.009), (0.05, 0.04, 0.009)], "ferro_velho", "aco_escuro")
    # Barril amarelo, gordo, com aletas e faixas de perigo.
    cabo(m, [(0.05, -0.095), (0.084, -0.1), (0.098, -0.115), (0.104, -0.14), (0.106, -0.2), (0.104, -0.262), (0.094, -0.28)], "amarelo", 22)
    anel(m, 0.111, -0.128, 0.018, "laranja", 22)
    for k in range(4):
        anel(m, 0.103, -0.294 - k * 0.022, 0.0125, "aco", 22)
    cabo(m, [(0.088, -0.27), (0.088, -0.38)], "ferro_velho", 20)
    cabo(m, [(0.08, -0.365), (0.105, -0.372), (0.108, -0.385), (0.106, -0.43), (0.088, -0.47), (0.066, -0.49)], ["amarelo"], 22)
    faixa, quads = [], []   # listras de perigo, pintadas em diagonal
    for k in range(9):
        for i in range(5):
            for j in range(3):
                a = k * 2 * PI / 9 + i * 0.35 / 4 + j * 0.2
                faixa.append((math.sin(a) * 0.1078, math.cos(a) * 0.1078, -0.165 - j * 0.04))
        n = k * 15
        quads += [[n + i * 3 + j, n + i * 3 + 3 + j, n + i * 3 + 4 + j, n + i * 3 + 1 + j] for i in range(4) for j in range(2)]
    m.malha(faixa, quads, "borracha")
    # Pescoço de borracha sanfonado e ponteiro.
    for k in range(3):
        anel(m, 0.066 - k * 0.005, -0.503 - k * 0.022, 0.027, "borracha", 18)
    cabo(m, [(0.04, -0.55), (0.046, -0.556), (0.046, -0.59), (0.038, -0.6)], "aco_escuro", 16)
    m.varre([(0, 0, -0.59), (0, 0, -0.74), (0, 0, -0.8)], [(0.05, 0.05, 0.012), (0.05, 0.05, 0.012), (0.056, 0.044, 0.011)], "aco", "fio")
    m.varre([(0, 0, -0.795), (0, 0, -0.87)], [(0.056, 0.044, 0.01), (0.06, 0.005, 0.001)], "fio", "fio")
    # Medidor no alto, escapamento à direita e alça à esquerda.
    m.torno([(0.018, 0.09), (0.03, 0.1), (0.034, 0.112), (0.032, 0.125), (0.026, 0.127)], 16, (0, 0, -0.2), "vermelho")
    m.torno([(0.0255, 0.1255), (0.0255, 0.129)], 16, (0, 0, -0.2), "branco")
    m.tubo([(0, 0.131, -0.196), (0.008, 0.131, -0.216)], 0.0028, "preto", 6)
    m.tubo([(0.09, 0.03, -0.17), (0.128, 0.05, -0.172), (0.14, 0.085, -0.15), (0.142, 0.13, -0.12)], [0.019, 0.019, 0.0185, 0.023], "aco_escuro", 14)
    anel(m, 0.0985, -0.405, 0.001, "amarelo")
    m.torno([(0.02, 0.09), (0.026, 0.1), (0.026, 0.118), (0.0215, 0.124), (0.021, 0.23), (0.027, 0.236), (0.027, 0.25), (0.018, 0.258)], 14, (0, 0, -0.405), ["ferro_velho", "ferro_velho", "borracha", "borracha", "vermelho", "vermelho", "vermelho"], (0, 0, PI / 2))
    # Mangueira de ar, some embaixo da tela.
    m.tubo([(0.03, -0.075, -0.13), (0.05, -0.13, -0.1), (0.1, -0.2, 0.0), (0.12, -0.32, 0.12), (0.12, -0.6, 0.2)], 0.017, "borracha", 12)
    mao(m, (0, -0.004, 0), (0, 1, 0), 0.0215)
    mao(m, (-0.178, 0, -0.405), (1, 0, 0), 0.0215, True)


def marreta():
    m = Modelo("marreta")
    m.quina = 34
    cabo(m, [(0.018, 0.17), (0.029, 0.16), (0.03, 0.135), (0.0225, 0.09), (0.0215, -0.1), (0.024, -0.3), (0.028, -0.5), (0.028, -0.545), (0.02, -0.555)], "madeira")
    for k in range(4):
        anel(m, 0.0275, -0.27 - k * 0.0185, 0.021, "azul")
    # Bloco de aço com as duas faces gastas de tanto bater.
    m.varre([(0, y, -0.455) for y in (-0.15, -0.12, 0.12, 0.15)], [(0.1, 0.1, 0.024), (0.135, 0.135, 0.026), (0.135, 0.135, 0.026), (0.1, 0.1, 0.024)], "aco_escuro", "aco")
    for s in (-1, 1):
        m.varre([(0, s * 0.146, -0.455), (0, s * 0.166, -0.455)], [(0.108, 0.108, 0.022), (0.1, 0.1, 0.022)], "fio", "fio")
        m.varre([(0, s * 0.085, -0.455), (0, s * 0.06, -0.455)], [(0.143, 0.143, 0.027), (0.143, 0.143, 0.027)], "amarelo", "amarelo")
        for z in (-0.485, -0.425):
            m.bola(0.0095, (s * 0.068, 0, z), "ouro", (0.6, 1, 1), 10, 6)
    mao(m, (0, 0, 0.06), (0, 0, -1), 0.0225, True, 0.5, True)
    mao(m, (0, 0, -0.2), (0, 0, -1), 0.0225, False, 0.5, True)


def punhos(m, frente):
    """Punho em D atrás e alça à esquerda, nos mesmos lugares da britadeira."""
    m.torno([(0.014, -0.075), (0.0205, -0.066), (0.0215, 0.0), (0.0205, 0.066), (0.014, 0.075)], 14, (0, 0, 0), "borracha")
    for s in (-1, 1):
        m.varre([(0, s * 0.077, 0.018), (0, s * 0.08, -0.02), (0, s * 0.066, -0.075), (0, s * 0.05, -0.13)], [(0.04, 0.026, 0.007), (0.046, 0.032, 0.008), (0.05, 0.036, 0.009), (0.05, 0.04, 0.009)], "ferro_velho", "aco_escuro")
    m.torno([(0.02, 0.05), (0.026, 0.1), (0.026, 0.118), (0.0215, 0.124), (0.021, 0.23), (0.027, 0.236), (0.027, 0.25), (0.018, 0.258)], 14, (0, 0, -0.405), ["ferro_velho", "ferro_velho", "borracha", "borracha", frente, frente, frente], (0, 0, PI / 2))
    mao(m, (0, -0.004, 0), (0, 1, 0), 0.0215)
    mao(m, (-0.178, 0, -0.405), (1, 0, 0), 0.0215, True)


def macarico():
    m = Modelo("macarico")
    m.quina = 34
    # Botijão vermelho deitado, com registro e manômetro.
    cabo(m, [(0.03, -0.09), (0.07, -0.1), (0.092, -0.125), (0.096, -0.16), (0.096, -0.32), (0.09, -0.35), (0.066, -0.375), (0.04, -0.385)], "vermelho", 22)
    anel(m, 0.1, -0.2, 0.026, "branco", 22)
    anel(m, 0.1, -0.29, 0.014, "ferro_velho", 22)
    m.torno([(0.014, 0.08), (0.016, 0.115), (0.036, 0.118), (0.038, 0.13), (0.03, 0.136)], 12, (0, 0, -0.24), ["aco", "amarelo", "amarelo", "amarelo"])
    m.torno([(0.012, 0.085), (0.012, 0.1), (0.03, 0.102), (0.032, 0.118), (0.026, 0.121)], 14, (0.0, 0, -0.335), ["aco", "ferro_velho", "ferro_velho", "branco"])
    # Cano que afina, com anéis de calor e bocal largo.
    cabo(m, [(0.046, -0.37), (0.046, -0.45), (0.03, -0.47), (0.027, -0.66), (0.03, -0.68), (0.052, -0.71), (0.058, -0.78), (0.05, -0.79), (0.03, -0.75)], ["aco_escuro", "aco_escuro", "aco", "aco", "aco_escuro", "ferro_velho", "ferro_velho", "laranja"], 18)
    for k in range(4):
        anel(m, 0.042, -0.51 - k * 0.032, 0.012, "cobre", 16)
    m.tubo([(0.05, -0.05, -0.16), (0.085, -0.12, -0.26), (0.07, -0.1, -0.4), (0.03, -0.03, -0.47)], 0.0125, "borracha", 10)
    punhos(m, "vermelho")
    m.parte("feixe", (0, 0, -0.77))
    cabo(m, [(0.034, -0.765), (0.062, -0.84), (0.07, -0.95), (0.05, -1.12), (0.022, -1.3), (0.004, -1.42)], "magma", 12)
    cabo(m, [(0.02, -0.8), (0.04, -0.86), (0.036, -0.98), (0.004, -1.16)], "luz", 10)
    m.parte(m.nome)


def laser():
    m = Modelo("laser")
    m.quina = 34
    # Corpo branco de ficção científica barata, com o cristal à mostra.
    m.varre([(0, 0.004, -0.09), (0, 0.004, -0.13), (0, 0.004, -0.33), (0, 0.004, -0.37)], [(0.1, 0.11, 0.03), (0.15, 0.17, 0.045), (0.15, 0.17, 0.045), (0.11, 0.12, 0.035)], "branco", "azul")
    m.varre([(0, 0.09, -0.15), (0, 0.105, -0.17), (0, 0.105, -0.3), (0, 0.09, -0.33)], [(0.03, 0.02, 0.006), (0.04, 0.05, 0.01), (0.04, 0.05, 0.01), (0.03, 0.02, 0.006)], "azul", "aco")
    for k in range(3):   # luzinhas que não querem dizer nada
        m.bola(0.011, (0.074, 0.03, -0.17 - k * 0.045), ["luz_verde", "luz", "lampada"][k], (0.6, 1, 1), 10, 6)
    cabo(m, [(0.05, -0.36), (0.056, -0.375), (0.056, -0.4), (0.03, -0.41)], "aco_escuro", 18)
    m.ponta(0.036, 0.2, (0, 0, -0.4), (-PI / 2, 0, 0), "cristal", 6)
    for a in range(3):   # garras em volta do cristal
        g = a * 2 * PI / 3 + PI / 2
        c, s = math.cos(g), math.sin(g)
        m.tubo([(c * 0.05, s * 0.05, -0.39), (c * 0.074, s * 0.074, -0.47), (c * 0.07, s * 0.07, -0.58), (c * 0.03, s * 0.03, -0.66)], [0.013, 0.012, 0.011, 0.008], "aco", 8)
    for z, r in ((-0.5, 0.082), (-0.56, 0.076)):
        m.torno([(r - 0.012, -0.007), (r, -0.007), (r, 0.007), (r - 0.012, 0.007), (r - 0.012, -0.007)], 20, (0, 0, z), "azul", (PI / 2, 0, 0))
    cabo(m, [(0.02, -0.645), (0.034, -0.65), (0.034, -0.69), (0.022, -0.71), (0.012, -0.7)], ["aco_escuro", "aco_escuro", "aco_escuro", "cristal"], 16)
    m.tubo([(-0.02, -0.085, -0.13), (0.02, -0.15, -0.1), (0.09, -0.22, 0.0), (0.12, -0.34, 0.12), (0.12, -0.6, 0.2)], 0.015, "borracha", 12)
    punhos(m, "azul")
    m.parte("feixe", (0, 0, -0.69))
    cabo(m, [(0.006, -0.69), (0.012, -0.72), (0.012, -3.6), (0.004, -3.7)], "cristal", 8)
    m.parte(m.nome)


colher()
pa()
picareta()
britadeira()
marreta()
macarico()
laser()
