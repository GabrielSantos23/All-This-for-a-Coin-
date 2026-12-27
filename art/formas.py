"""Formas low-poly usadas por todos os modelos. Tudo em metros e nos eixos do Godot (x direita, y cima, z para trás);
a conversão para os eixos do Blender acontece só ao gravar os vértices."""
import math
import os
import random

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SAIDA = os.path.join(RAIZ, "assets", "models")
PI = math.pi

# nome: (cor sRGB, metálico, brilho)
CORES = {
    # gente
    "pele": ("F2A878", 0, 0), "pele_clara": ("FFC59A", 0, 0), "unha": ("F2C9A6", 0, 0), "manga": ("2F7FC4", 0, 0), "punho": ("FFF1D6", 0, 0),
    "luva": ("FFEFCF", 0, 0), "costura": ("C98F5C", 0, 0), "tinta": ("4A2A22", 0, 0), "manga2": ("5AA6E6", 0, 0),
    "bigode": ("4A3324", 0, 0), "regata": ("F0E9DA", 0, 0), "palha": ("E0BC6A", 0, 0), "fita": ("B5382F", 0, 0),
    "olho": ("FBF7EC", 0, 0), "preto": ("1D1B1E", 0, 0), "pele_funda": ("A6DCC0", 0, 0), "manto": ("E0603A", 0, 0), "barba": ("ECE7DB", 0, 0), "rosa": ("E58FA0", 0, 0),
    "pelo": ("4A3324", 0, 0), "iris": ("3FB6A8", 0, 0.6),
    "sombra_pano": ("C9BEAA", 0, 0), "nariz": ("F08C68", 0, 0), "ruivo": ("D9682A", 0, 0), "lingua": ("E8707C", 0, 0), "jeans": ("3C4A78", 0, 0), "jeans2": ("5567A0", 0, 0), "couro": ("B8743C", 0, 0),
    # quintal
    "madeira": ("B8763E", 0, 0), "madeira_clara": ("E5B06A", 0, 0), "madeira_escura": ("7E4C2A", 0, 0), "cerca": ("E0A65A", 0, 0), "cerca2": ("CF9148", 0, 0),
    "parede": ("FFE3A3", 0, 0), "barrado": ("E07F4A", 0, 0), "telha": ("E0603A", 0, 0), "telha2": ("C64C2C", 0, 0), "porta": ("2FA08A", 0, 0), "branco": ("F4EEDF", 0, 0),
    "estopa": ("C79A5E", 0, 0), "estopa2": ("A87C46", 0, 0),
    "vidro": ("8FD8F0", 0.0, 0), "caixa_agua": ("3A8FD6", 0, 0), "tijolo": ("DE7448", 0, 0), "tijolo2": ("C65E38", 0, 0), "reboco": ("8FDCC4", 0, 0), "cimento": ("A9A497", 0, 0),
    "palma": ("5DB53C", 0, 0), "palma2": ("93D045", 0, 0),   # folha grande e lisa
    "folha": ("5DB53C", 0, 0), "folha2": ("3F9440", 0, 0), "folha3": ("93D045", 0, 0), "tronco": ("8A5630", 0, 0), "manga_fruta": ("EFA02E", 0, 0), "flor": ("E8506A", 0, 0), "flor2": ("F4C13C", 0, 0),
    "lona_vermelha": ("CE4A36", 0, 0), "lona_azul": ("2F6E98", 0, 0), "gnomo": ("C93A34", 0, 0), "caco": ("4FD08E", 0.0, 0), "caco2": ("E8A93A", 0.0, 0),
    "nuvem": ("FFFFFF", 0, 0.25),
    # rua e enfeites
    "flamingo": ("FF7FA8", 0, 0), "caramelo": ("D8934A", 0, 0), "agua": ("4CC4F0", 0, 0), "lampada": ("FF6A5A", 0, 1.8), "lampada2": ("5AB8FF", 0, 1.8), "avental": ("3FA36C", 0, 0), "boca": ("6E2430", 0, 0),
    "fachada": ("FFE3A3", 0, 0), "fachada2": ("FFF4DE", 0, 0), "porta_madeira": ("9A5E34", 0, 0), "tijolos": ("FFFFFF", 0, 0), "lajotas": ("B9A78C", 0, 0),
    "pato": ("FFD23E", 0, 0), "pintinho": ("FFE680", 0, 0), "veludo": ("B3202E", 0, 0), "veludo2": ("86141F", 0, 0), "manto_real": ("7A2FA0", 0, 0),
    "alarme": ("FF3A2A", 0, 2.6), "neon": ("FFD84A", 0, 3.2), "neon2": ("FF6A2A", 0, 3.2), "luz_tv": ("9FD0FF", 0, 1.8),
    "janela": ("8FD8F0", 0, 0), "lampiao": ("FFE9C0", 0, 0), "tunel": ("4A4652", 0, 0), "breu": ("0B0A10", 0, 0),
    # metais
    "aco": ("C9D6E2", 0.0, 0), "aco_escuro": ("74859A", 0.0, 0), "fio": ("F7FBFF", 0.0, 0), "ferro_velho": ("4A5468", 0.0, 0), "borracha": ("2E2A3A", 0, 0),
    "amarelo": ("FFC02E", 0, 0), "laranja": ("F58A2A", 0, 0), "vermelho": ("E8473A", 0, 0), "verde": ("3FB56C", 0, 0), "azul": ("3B93E0", 0, 0),
    "ouro": ("FFC93C", 0.15, 0.12), "prata": ("E6EDF4", 0.1, 0), "luz": ("FFE3A0", 0, 3.0), "luz_verde": ("66F08A", 0, 1.5),
    # fundo
    "pepita": ("FFC93C", 0.1, 0.9), "cortica": ("C99A62", 0, 0), "papel": ("FFF6DE", 0, 0), "papel2": ("FFE08A", 0, 0), "papel3": ("BFE8DC", 0, 0),
    "estofado": ("2FA08A", 0, 0), "estofado2": ("5CC2AC", 0, 0), "colcha": ("9A5BE0", 0, 0), "colcha2": ("C79BF0", 0, 0),
    "carvao": ("33304A", 0, 0), "carvao2": ("5A5678", 0.0, 0), "cobre": ("FF8A47", 0.0, 0), "azinhavre": ("4FA88F", 0, 0), "ferro": ("D2614C", 0.0, 0), "ferro2": ("9E4440", 0.0, 0),
    "cristal": ("63E3F0", 0, 0.9), "cristal2": ("2FB3D6", 0, 0.6), "pedra": ("8592B8", 0, 0), "rocha": ("7D62AE", 0, 0), "geodo": ("B06BF0", 0, 0.9),
    "talo": ("E4DDC4", 0, 0), "cogumelo_verde": ("3CE8BE", 0, 1.6), "cogumelo_roxo": ("8C7BFF", 0, 1.6), "lamela": ("C9FFF0", 0, 0.7),
    "basalto": ("4A3040", 0, 0), "basalto2": ("633A42", 0, 0), "magma": ("FF7A1E", 0, 1.6),
    "calcario": ("DCC27E", 0, 0), "calcario2": ("BB9F5E", 0, 0), "ladrilho": ("3FA39C", 0, 0), "osso": ("DCCFAC", 0, 0), "minhoca": ("DE7378", 0, 0), "garrafa": ("3E9A63", 0.1, 0),
}


def material(nome):
    m = bpy.data.materials.get(nome) or bpy.data.materials.new(nome)
    cor, metal, brilho = CORES[nome]
    rgb = [int(cor[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb]
    m.use_nodes = True
    n = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    n.inputs["Base Color"].default_value = (*lin, 1)
    n.inputs["Metallic"].default_value = metal
    n.inputs["Roughness"].default_value = 0.5 if metal else 0.9
    n.inputs["Emission Color"].default_value = (*lin, 1)
    n.inputs["Emission Strength"].default_value = brilho
    m.diffuse_color = (*lin, 1)
    return m


def giro(r):
    """Mesma ordem de ângulos do Godot (YXZ)."""
    return Matrix.Rotation(r[1], 4, "Y") @ Matrix.Rotation(r[0], 4, "X") @ Matrix.Rotation(r[2], 4, "Z")


def lugar(at=(0, 0, 0), rot=(0, 0, 0), escala=(1, 1, 1)):
    return Matrix.Translation(at) @ giro(rot) @ Matrix.Diagonal((*escala, 1))


class Modelo:
    todos = []

    def __init__(self, nome):
        self.nome = nome
        self.partes = {}
        self.ordem = []
        self.quina = 61   # graus: dobras mais abertas que isso ficam lisas
        self.quadro = Matrix.Identity(4)   # aplicado a tudo que for criado a seguir
        self.parte(nome)
        Modelo.todos.append(self)

    def parte(self, nome, eixo=(0, 0, 0), pai=None):
        """Começa (ou retoma) uma peça que o jogo pode mexer sozinha, girando em `eixo`."""
        if nome not in self.partes:
            self.partes[nome] = {"bm": bmesh.new(), "eixo": Vector(eixo), "pai": pai, "mats": []}
            self.ordem.append(nome)
        self.atual = self.partes[nome]
        return self

    def _mat(self, nome):
        l = self.atual["mats"]
        if nome not in l:
            l.append(nome)
        return l.index(nome)

    def malha(self, verts, faces, mat, m=None):
        bm = self.atual["bm"]
        t = self.quadro @ (m or Matrix.Identity(4))
        novos = []
        for v in verts:
            p = t @ Vector(v) - self.atual["eixo"]
            novos.append(bm.verts.new((p.x, -p.z, p.y)))
        for i, f in enumerate(faces):
            f = list(dict.fromkeys(f))
            if len(f) < 3:
                continue
            face = bm.faces.new([novos[k] for k in f])
            face.material_index = self._mat(mat[i % len(mat)] if isinstance(mat, (list, tuple)) else mat)
        return self

    def caixa(self, tam, at=(0, 0, 0), mat="madeira", rot=(0, 0, 0), topo=(1, 1), quina=0.0):
        x, y, z = (t / 2 for t in tam)
        if quina:   # quinas cortadas na vista de cima
            q = quina
            base = [(-x + q, -z), (x - q, -z), (x, -z + q), (x, z - q), (x - q, z), (-x + q, z), (-x, z - q), (-x, -z + q)]
        else:
            base = [(-x, -z), (x, -z), (x, z), (-x, z)]
        n = len(base)
        v = [(a, -y, b) for a, b in base] + [(a * topo[0], y, b * topo[1]) for a, b in base]
        f = [[i, (i + 1) % n, (i + 1) % n + n, i + n] for i in range(n)] + [list(range(n)), list(range(n, 2 * n))]
        return self.malha(v, f, mat, lugar(at, rot))

    def torno(self, perfil, lados=8, at=(0, 0, 0), mat="aco", rot=(0, 0, 0), escala=(1, 1, 1), fase=0.0):
        """Gira um perfil [(raio, altura)] em volta de y. `mat` pode ser uma lista, uma cor por anel."""
        v, f, mats = [], [], []
        for r, y in perfil:
            r = max(r, 0.0004)
            v += [(math.cos(fase + i * 2 * PI / lados) * r, y, math.sin(fase + i * 2 * PI / lados) * r) for i in range(lados)]
        lista = mat if isinstance(mat, (list, tuple)) else [mat]
        for k in range(len(perfil) - 1):
            for i in range(lados):
                j = (i + 1) % lados
                f.append([k * lados + i, k * lados + j, (k + 1) * lados + j, (k + 1) * lados + i])
                mats.append(lista[k % len(lista)])
        f += [list(range(lados)), list(range(len(v) - lados, len(v)))]
        mats += [lista[0], lista[(len(perfil) - 2) % len(lista)]]
        return self.malha(v, f, mats, lugar(at, rot, escala))

    def cano(self, r0, r1, h, at=(0, 0, 0), mat="aco", rot=(0, 0, 0), lados=8):
        return self.torno([(r0, -h / 2), (r1, h / 2)], lados, at, mat, rot)

    def bola(self, r, at=(0, 0, 0), mat="aco", escala=(1, 1, 1), lados=8, aneis=5, rot=(0, 0, 0)):
        p = [(math.sin(PI * k / aneis) * r, -math.cos(PI * k / aneis) * r) for k in range(aneis + 1)]
        return self.torno(p, lados, at, mat, rot, escala)

    def tubo(self, pontos, raios, mat="aco", lados=7, achata=(1, 1), cima=(0, 1, 0)):
        """Tubo por uma lista de pontos. `achata` estica a seção para o lado e para `cima`."""
        ps = [Vector(p) for p in pontos]
        if not isinstance(raios, (list, tuple)):
            raios = [raios] * len(ps)
        v, f = [], []
        u = Vector(cima)
        for i, p in enumerate(ps):
            d = (ps[min(i + 1, len(ps) - 1)] - ps[max(i - 1, 0)]).normalized()
            s = d.cross(u)
            if s.length < 0.01:
                s = d.cross(Vector((1, 0, 0.3)))
            s.normalize()
            u = s.cross(d).normalized()
            for k in range(lados):
                a = (k + 0.5) * 2 * PI / lados
                v.append(p + s * math.cos(a) * raios[i] * achata[0] + u * math.sin(a) * raios[i] * achata[1])
        for i in range(len(ps) - 1):
            for k in range(lados):
                j = (k + 1) % lados
                f.append([i * lados + k, i * lados + j, (i + 1) * lados + j, (i + 1) * lados + k])
        f += [list(range(lados)), list(range(len(v) - lados, len(v)))]
        return self.malha(v, f, mat)

    def chapa(self, contorno, grossura, at=(0, 0, 0), mat="madeira", rot=(0, 0, 0), lado=None):
        """Polígono (x, y) com espessura em z."""
        n = len(contorno)
        v = [(x, y, -grossura / 2) for x, y in contorno] + [(x, y, grossura / 2) for x, y in contorno]
        f = [list(range(n)), list(range(n, 2 * n))] + [[i, (i + 1) % n, (i + 1) % n + n, i + n] for i in range(n)]
        return self.malha(v, f, [mat, mat] + [lado or mat] * n, lugar(at, rot))

    def grade(self, func, nu, nv, grossura, mat, m=None):
        """Superfície curva func(u, v) -> ponto, com espessura."""
        v = []
        for lado in (0, 1):
            for j in range(nv + 1):
                for i in range(nu + 1):
                    p = Vector(func(i / nu, j / nv))
                    v.append(p + Vector((0, grossura * lado, 0)))
        n = (nu + 1) * (nv + 1)
        q = lambda i, j: j * (nu + 1) + i
        f = []
        for j in range(nv):
            for i in range(nu):
                a = [q(i, j), q(i + 1, j), q(i + 1, j + 1), q(i, j + 1)]
                f += [a, [k + n for k in a]]
        borda = [q(i, 0) for i in range(nu)] + [q(nu, j) for j in range(nv)] + [q(i, nv) for i in range(nu, 0, -1)] + [q(0, j) for j in range(nv, 0, -1)]
        for a, b in zip(borda, borda[1:] + borda[:1]):
            f.append([a, b, b + n, a + n])
        return self.malha(v, f, mat, m)

    def varre(self, pontos, secoes, mat, borda, lado=(1, 0, 0)):
        """Barra de quinas chanfradas: cada seção é (largura, altura, chanfro). A cor `borda` pinta o chanfro."""
        ps, l, v, f, mats = [Vector(p) for p in pontos], Vector(lado), [], [], []
        for i, (w, h, c) in enumerate(secoes):
            d = (ps[min(i + 1, len(ps) - 1)] - ps[max(i - 1, 0)]).normalized()
            n = l.cross(d).normalized()
            w, h = w / 2, h / 2
            for a, b in ((w, -h + c), (w, h - c), (w - c, h), (c - w, h), (-w, h - c), (-w, c - h), (c - w, -h), (w - c, -h)):
                v.append(ps[i] + l * a + n * b)
        for i in range(len(ps) - 1):
            for k in range(8):
                j = (k + 1) % 8
                f.append([i * 8 + k, i * 8 + j, i * 8 + 8 + j, i * 8 + 8 + k])
                mats.append(borda if k % 2 else mat)
        return self.malha(v, f + [list(range(8)), list(range(len(v) - 8, len(v)))], mats + [borda, borda])

    def fundido(self, tubos, mat, grao=0.0035, alisa=5):
        """Massa única e macia a partir de tubos [(pontos, raios)], como argila. Devolve uma árvore para achar a superfície."""
        solto = Modelo.__new__(Modelo)
        solto.quadro, solto.atual = Matrix.Identity(4), {"bm": bmesh.new(), "eixo": Vector(), "mats": []}
        for pontos, raios in tubos:
            solto.tubo(pontos, raios, "pele", 14)
            for k in (0, -1):
                solto.bola(raios[k], pontos[k], "pele", lados=14, aneis=8)
        me = bpy.data.meshes.new("massa")
        bmesh.ops.recalc_face_normals(solto.atual["bm"], faces=solto.atual["bm"].faces)
        solto.atual["bm"].to_mesh(me)
        solto.atual["bm"].free()
        o = bpy.data.objects.new("massa", me)
        bpy.context.scene.collection.objects.link(o)
        r = o.modifiers.new("r", "REMESH")
        r.mode, r.voxel_size = "VOXEL", grao
        a = o.modifiers.new("s", "SMOOTH")
        a.factor, a.iterations = 0.5, alisa
        o.modifiers.new("d", "DECIMATE").ratio = 0.22
        pronto = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
        v = [Vector((w.co.x, w.co.z, -w.co.y)) for w in pronto.vertices]
        f = [list(q.vertices) for q in pronto.polygons]
        bpy.data.objects.remove(o)
        bpy.data.meshes.remove(me)
        self.malha(v, f, mat)
        return BVHTree.FromPolygons(v, f)

    def pedra(self, r, at=(0, 0, 0), mat="pedra", semente=1, escala=(1, 1, 1), detalhe=1, torto=0.22, rot=(0, 0, 0)):
        rng = random.Random(semente)
        b = bmesh.new()
        bmesh.ops.create_icosphere(b, subdivisions=detalhe, radius=r)
        v = [tuple(w.co * (1 + rng.uniform(-torto, torto))) for w in b.verts]
        b.verts.index_update()
        f = [[w.index for w in face.verts] for face in b.faces]
        b.free()
        mats = [rng.choice(mat) for _ in f] if isinstance(mat, (list, tuple)) else mat
        return self.malha(v, f, mats, lugar(at, rot, escala))

    def ponta(self, r, h, at, rot, mat, lados=5):
        """Cristal: prisma com ponta."""
        return self.torno([(r * 0.8, 0), (r, h * 0.65), (0, h)], lados, at, mat, rot)

    def gravar(self, canto):
        """Cria os objetos no Blender e exporta o .glb com a origem na base."""
        velho = bpy.data.collections.get(self.nome)
        if velho:
            for o in list(velho.objects):
                dados = o.data
                bpy.data.objects.remove(o)
                bpy.data.meshes.remove(dados)
            bpy.data.collections.remove(velho)
        col = bpy.data.collections.new(self.nome)
        bpy.context.scene.collection.children.link(col)
        obs = {}
        for nome in self.ordem:
            p = self.partes[nome]
            bmesh.ops.recalc_face_normals(p["bm"], faces=p["bm"].faces)
            me = bpy.data.meshes.new(nome)
            p["bm"].to_mesh(me)
            p["bm"].free()
            for m in p["mats"]:
                me.materials.append(material(m))
            # Curvas lisas e quinas vivas: a luz em degraus do jogo pede superfícies limpas.
            me.shade_smooth()
            me.set_sharp_from_angle(angle=math.radians(self.quina))
            o = bpy.data.objects.new(nome, me)
            col.objects.link(o)
            e = p["eixo"]
            if nome != self.nome:
                pai = p["pai"] or self.nome
                o.parent = obs[pai]
                e = e - self.partes[pai]["eixo"]
            o.location = (e.x, -e.z, e.y)
            obs[nome] = o
        raiz = obs[self.nome]
        bpy.ops.object.select_all(action="DESELECT")
        for o in obs.values():
            o.select_set(True)
        bpy.context.view_layer.objects.active = raiz
        bpy.ops.export_scene.gltf(filepath=os.path.join(SAIDA, self.nome + ".glb"), use_selection=True, export_apply=True, export_animations=False, export_texcoords=False)
        raiz.location = (canto[0], canto[1], 0)
        return sum(len(p.vertices) - 2 for o in obs.values() for p in o.data.polygons)
