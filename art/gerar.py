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
TODOS = ["ferramentas", "quintal", "gente", "maquinas", "fundo", "porta", "boneco", "tesouro", "rua", "cidade", "bunker", "esconderijos", "novidades"]
for n in ["formas"] + TODOS:
    sys.modules.pop(n, None)
import formas

total = {}
for linha, nome in enumerate(TODOS):
    if nome not in globals().get("SO", TODOS):
        continue
    importlib.import_module("gente")   # boneco usa os olhos dela; importada antes de limpar, não sai repetida
    formas.Modelo.todos.clear()
    importlib.reload(sys.modules[nome]) if nome in sys.modules else importlib.import_module(nome)
    x = 0.0
    passo = {"ferramentas": 1.2, "quintal": 6.0, "gente": 2.5, "maquinas": 4.0, "fundo": 1.6, "porta": 30.0, "boneco": 2.5, "tesouro": 4.0, "rua": 9.0, "cidade": 18.0, "bunker": 5.0, "esconderijos": 5.0, "novidades": 4.0}[nome]
    for m in formas.Modelo.todos:
        total[m.nome] = m.gravar((x, [0, 8, 24, 30, 36, 70, 110, 118, 130, 160, 190, 200, 215][linha]))
        x += passo
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(AQUI, "modelos.blend"))
print("triângulos:", total)
