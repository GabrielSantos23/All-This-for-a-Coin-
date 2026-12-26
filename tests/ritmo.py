"""Resume várias rodadas de `tests/run.sh ritmo`: mediana e maior espera antes de cada compra.
Uso: python tests/ritmo.py rapido1.txt rapido2.txt ..."""
import re, statistics as st, sys

buys, layers, ends, saves = {}, {}, [], 0
for path in sys.argv[1:]:
    text = open(path, encoding="utf-8").read()
    for t, gap, name, deep in re.findall(r"^ *(\d+) s  \+ *(\d+) s  (\S+) .*?, (\d+) m", text, re.M):
        buys.setdefault(name, []).append((int(t), int(gap)))
    for t, deep in re.findall(r"^ *(\d+) s  camada (\d+)", text, re.M):
        layers.setdefault(int(deep), []).append(int(t))
    end = re.search(r"^FIM (\d+) s", text, re.M)
    ends.append(int(end[1]) if end else -1)   # -1: não terminou
    saves += text.count("resgate em")
clock = lambda s: f"{int(s) // 60}:{int(s) % 60:02d}"
for name, v in sorted(buys.items(), key=lambda x: st.median(t for t, _ in x[1])):
    gaps = [g for _, g in v]
    print(f"{name:11} {clock(st.median(t for t, _ in v)):>6}  espera {st.median(gaps):4.0f} s  maior {max(gaps):4d} s")
print("camadas  ", "  ".join(f"{d} m {clock(st.median(v))}" for d, v in sorted(layers.items())))
print("fim      ", " ".join(clock(e) for e in ends), "| resgates", saves)
every = [g for v in buys.values() for _, g in v]
print(f"compras   {len(every)}, até 90 s: {sum(g <= 90 for g in every)}, menos de 15 s: {sum(g < 15 for g in every)}")
