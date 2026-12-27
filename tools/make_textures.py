"""Pinta as texturas do jogo, todas sem emenda. Uso: python tools/make_textures.py"""
import os
import numpy as np
from PIL import Image

SAIDA = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "textures")
N = 512
rng = np.random.default_rng(7)
Y, X = np.mgrid[0:N, 0:N] / N


def fbm(base, oitavas=5, queda=0.55, sx=1, sy=1):
    """Ruído de valor que se repete na borda, de 0 a 1."""
    total, peso = np.zeros((N, N)), 1.0
    for o in range(oitavas):
        fx, fy = base * sx * 2 ** o, base * sy * 2 ** o
        g = rng.random((fy, fx))
        x, y = X * fx, Y * fy
        xi, yi = x.astype(int), y.astype(int)
        u, v = x - xi, y - yi
        u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
        p = lambda a, b: g[(yi + b) % fy, (xi + a) % fx]
        total += peso * ((p(0, 0) * (1 - u) + p(1, 0) * u) * (1 - v) + (p(0, 1) * (1 - u) + p(1, 1) * u) * v)
        peso *= queda
    return (total - total.min()) / (total.max() - total.min())


def celulas(n, torto=None):
    """Voronoi que se repete: distância até a borda da célula, número da célula e distância ao centro."""
    pts = np.array([((i + 0.15 + 0.7 * rng.random()) / n, (j + 0.15 + 0.7 * rng.random()) / n) for j in range(n) for i in range(n)])
    x, y = (X, Y) if torto is None else (X + torto[0], Y + torto[1])
    d1, d2, qual = np.full((N, N), 9.0), np.full((N, N), 9.0), np.zeros((N, N), int)
    for i, (px, py) in enumerate(pts):
        dx, dy = np.abs((x - px + 0.5) % 1 - 0.5), np.abs((y - py + 0.5) % 1 - 0.5)
        d = np.hypot(dx, dy)
        perto = d < d1
        d2 = np.where(perto, d1, np.minimum(d2, d))
        qual = np.where(perto, i, qual)
        d1 = np.where(perto, d, d1)
    return (d2 - d1) * n, rng.random(n * n)[qual], d1 * n


def suave(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def relevo(h, forca):
    """Inclinação do relevo em x e y, de 0 a 1 (0,5 = plano)."""
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * forca
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * forca
    return np.clip(0.5 - gx, 0, 1), np.clip(0.5 - gy, 0, 1)


def grava(nome, *canais):
    img = (np.clip(np.dstack(canais), 0, 1) * 255 + 0.5).astype(np.uint8)
    Image.fromarray(img[:, :, 0] if img.shape[2] == 1 else img).save(os.path.join(SAIDA, nome + ".png"), optimize=True)


def pedras():
    # Lajes quebradas: rg = relevo, b = altura (0 na rachadura), a = número da laje.
    torto = ((fbm(6, 3) - 0.5) * 0.09, (fbm(6, 3) - 0.5) * 0.09)
    borda, qual, _ = celulas(5, torto)
    alto = suave(0.0, 0.22, borda) * (0.75 + 0.25 * qual) + 0.18 * np.floor(fbm(5, 4) * 5) / 5
    r, g = relevo(alto, 2.2)
    grava("pedras", r, g, suave(0.0, 0.16, borda), qual)


def pincel():
    # r = manchas largas, g = pinceladas deitadas, b = seixos, a = veios finos.
    veio = 1 - np.abs(fbm(4, 4) * 2 - 1)
    borda, qual, meio = celulas(9)
    seixo = suave(0.34 * (0.5 + qual), 0.24 * (0.5 + qual), meio) * suave(0.06, 0.2, borda) * (qual > 0.4) * (0.65 + 0.35 * qual)
    grava("pincel", fbm(4, 5), np.floor(fbm(3, 4, 0.6, 1, 6) * 7) / 7 * 0.6 + fbm(6, 3, 0.6, 1, 8) * 0.4, seixo, suave(0.9, 0.985, veio))


def folhas():
    """Folhas sobrepostas, claras na ponta."""
    img = np.full((N, N), 0.55)
    for k in range(1500):
        cx, cy, a = rng.random() * N, rng.random() * N, rng.uniform(-0.9, 0.9)
        c, l = rng.uniform(17, 27), rng.uniform(7, 11)
        dx, dy = (X * N - cx + N / 2) % N - N / 2, (Y * N - cy + N / 2) % N - N / 2
        u, v = dx * np.cos(a) + dy * np.sin(a), -dx * np.sin(a) + dy * np.cos(a)
        t = np.clip((v + c) / (2 * c), 0, 1)   # 0 na ponta de cima
        dentro = np.abs(u) < l * np.sin(np.pi * t) ** 0.8
        dentro &= np.abs(v) < c
        tom = 0.66 + 0.34 * k / 1500 + rng.uniform(-0.08, 0.08)
        cor = tom * (1.08 - 0.38 * t) - 0.12 * (np.abs(u) < 0.9)
        img = np.where(dentro, cor, img)
    grava("folhas", img)


def madeira():
    veios = np.sin((X * 9 + (fbm(2, 4, 0.5, 2, 1) - 0.5) * 2.6) * 2 * np.pi) * 0.5 + 0.5
    # A onda usa um número inteiro de voltas para fechar na borda.
    grava("madeira", 0.8 + 0.2 * suave(0.08, 0.35, veios) - 0.1 * (fbm(24, 2, 0.5, 2, 1) > 0.62) + 0.08 * (fbm(3, 4) - 0.5))


def tinta():
    # Pinceladas largas para paredes, metais e tecidos.
    grava("tinta", 0.86 + 0.14 * np.floor(fbm(4, 5, 0.6) * 6) / 6 + 0.05 * (fbm(8, 3, 0.6, 5, 1) - 0.5))


def reboco():
    # Parede de cal: demãos largas, escorridos de chuva, trincas e lascas.
    demao = np.floor(fbm(3, 4, 0.55) * 7) / 7
    chuva = suave(0.5, 0.85, fbm(2, 4, 0.6, 7, 1))
    trinca = 1 - np.abs(fbm(3, 5, 0.6) * 2 - 1)
    onde = suave(0.55, 0.7, fbm(3, 2))
    lasca = suave(0.8, 0.83, fbm(6, 4))
    img = 0.80 + 0.17 * demao - 0.12 * chuva + 0.05 * (fbm(32, 2) - 0.5)
    img -= 0.36 * suave(0.975, 0.995, trinca) * onde
    img *= 1 - 0.2 * lasca
    grava("reboco", img)


def telha():
    # Telha de barro: canais ao longo de y, fileiras de ponta redonda, um tom por peça.
    cols, filas = 8, 6
    u = X * cols
    c = np.floor(u).astype(int) % cols
    dx = u - np.floor(u) - 0.5
    v = Y * filas + 0.22 * (1 - (2 * dx) ** 2)
    f = np.floor(v).astype(int) % filas
    dv = v - np.floor(v)
    tom = rng.random((filas, cols))[f, c]
    img = 0.72 + 0.26 * tom * 0.7 + 0.14 * np.cos(dx * np.pi) - 0.05
    img -= 0.34 * (1 - suave(0.0, 0.16, dv))            # sombra da fileira de cima
    img -= 0.4 * suave(0.4, 0.5, np.abs(dx))             # canal
    img += 0.07 * (fbm(10, 3) - 0.5)
    musgo = suave(0.62, 0.8, fbm(3, 4))[..., None]
    rgb = np.dstack([img, img, img])
    grava("telha", rgb * (1 - 0.45 * musgo) + 0.45 * musgo * img[..., None] * np.array([0.55, 0.75, 0.5]))


def tijolos():
    # Tijolo à vista, já com a cor: a massa é clara e cada peça tem o seu tom.
    filas, cols = 10, 5
    v = Y * filas
    f = np.floor(v).astype(int)
    u = X * cols + 0.5 * (f % 2) + 0.02 * (fbm(8, 2) - 0.5)
    c = np.floor(u).astype(int) % cols
    dx, dy = np.abs(u - np.floor(u) - 0.5), np.abs(v - f - 0.5)
    dentro = (1 - suave(0.455, 0.475, dx)) * (1 - suave(0.4, 0.44, dy))
    tom = (0.78 + 0.34 * rng.random((filas, cols))[f % filas, c] + 0.12 * (fbm(12, 3) - 0.5))[..., None]
    barro = np.array([0.80, 0.42, 0.28]) * tom
    massa = np.array([0.80, 0.75, 0.66]) * (0.85 + 0.2 * fbm(16, 2))[..., None]
    grava("tijolos", barro * dentro[..., None] + massa * (1 - dentro[..., None]))


def lajotas():
    # Pedras encaixadas: rodapé das casas, calçada e boca do túnel.
    borda, qual, _ = celulas(6, ((fbm(6, 2) - 0.5) * 0.05, (fbm(6, 2) - 0.5) * 0.05))
    grava("lajotas", (0.66 + 0.3 * qual + 0.1 * (fbm(10, 3) - 0.5)) * (0.52 + 0.48 * suave(0.03, 0.13, borda)))


def asfalto():
    # Piche com brita, remendos e rachaduras.
    remendo = suave(0.68, 0.7, fbm(3, 2))
    trinca = suave(0.975, 0.99, 1 - np.abs(fbm(4, 4) * 2 - 1))
    grava("asfalto", 0.78 + 0.12 * (fbm(48, 2) - 0.5) + 0.1 * (fbm(3, 3) - 0.5) - 0.16 * remendo - 0.3 * trinca)


if __name__ == "__main__":
    os.makedirs(SAIDA, exist_ok=True)
    for f in (pedras, pincel, folhas, madeira, tinta, reboco, telha, tijolos, lajotas, asfalto):
        f()
        print(f.__name__)
