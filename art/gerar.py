"""Gera todos os modelos e exporta para assets/models/. No Blender, na aba de scripts:
exec(open(r"<projeto>/art/gerar.py").read(), {"__file__": r"<projeto>/art/gerar.py"})
Para só alguns arquivos, defina SO = ["ferramentas"] antes."""
import importlib
import os
import sys

import bpy

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
sys.dont_write_bytecode = True
TODOS = ["ferramentas", "quintal", "gente", "maquinas", "fundo", "porta"]
for n in ["formas"] + TODOS:
    sys.modules.pop(n, None)
import formas

total = {}
for linha, nome in enumerate(TODOS):
    if nome not in globals().get("SO", TODOS):
        continue
    formas.Modelo.todos.clear()
    importlib.import_module(nome)
    x = 0.0
    passo = {"ferramentas": 1.2, "quintal": 6.0, "gente": 2.5, "maquinas": 4.0, "fundo": 1.6, "porta": 30.0}[nome]
    for m in formas.Modelo.todos:
        total[m.nome] = m.gravar((x, [0, 8, 24, 30, 36, 70][linha]))
        x += passo
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(AQUI, "modelos.blend"))
print("triângulos:", total)
