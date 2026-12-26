#!/usr/bin/env bash
# Uso: tests/run.sh [quintal | final | fotos | maos [ferramenta] | ritmo [lento] | fps]. Sem argumento: controles, máquinas e jogo salvo. Para no primeiro erro de script.
cd "$(dirname "$0")/.." || exit 1
log=$(mktemp)
[ "$1" = ritmo ] && opts="--headless --fixed-fps 60"
timeout 100 godot $opts --path . res://tests/auto.tscn -- "$@" >"$log" 2>&1 &
pid=$!
while kill -0 $pid 2>/dev/null; do
	grep -q "SCRIPT ERROR" "$log" && kill $pid
	sleep 0.3
done
grep -vE '^\s*$|^Godot Engine|^Vulkan' "$log" | head -60
rm -f "$log"
