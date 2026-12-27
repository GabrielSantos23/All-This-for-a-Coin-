#!/usr/bin/env bash
# Uso: tests/run.sh [inicio | quintal | final | novo | coop [janela] | eventos | turma | turma2 [janela] | casa | cheia | segredo | esconderijos | radinho | gestos | fotos | rua | maos [ferramenta] | ritmo [lento] [sorteio] | custo | fps]. Sem argumento: controles, máquinas e jogo salvo. Para no primeiro erro de script.
cd "$(dirname "$0")/.." || exit 1
play() {
	log=$(mktemp)
	timeout ${limit:-100} godot $opts --path . res://tests/auto.tscn -- "$@" >"$log" 2>&1 &
	pid=$!
	while kill -0 $pid 2>/dev/null; do
		grep -q "SCRIPT ERROR" "$log" && kill $pid
		sleep 0.3
	done
	grep -vE '^\s*$|^Godot Engine|^Vulkan' "$log" | head -${lines:-200}
	rm -f "$log"
}
[ "$1" = ritmo ] && opts="--headless --fixed-fps 60"
if [ "$1" = coop ]; then   # dois jogos conversando neste computador
	[ "$2" = janela ] || opts="--headless"
	out=$(play dono & play visita & wait)
	echo "$out"
	[ "$(grep -o 'soma .*' <<<"$out" | sort -u | wc -l)" = 1 ] && echo "OK    os dois buracos são iguais" || echo "FALHOU os buracos ficaram diferentes"
elif [ "$1" = turma2 ]; then   # o que é novo na 1.5.0, a dois
	[ "$2" = janela ] || opts="--headless"
	out=$(play turma_dono & play turma_visita & wait)
	echo "$out"
	for x in soma novo; do [ "$(grep -o "$x [0-9]*" <<<"$out" | sort -u | wc -l)" = 1 ] && echo "OK    os dois buracos são iguais ($x)" || echo "FALHOU os buracos ficaram diferentes ($x)"; done
elif [ "$1" = cheia ]; then   # seis jogos: cinco cabem, o sexto não
	opts="--headless"
	play cheia_dono & for i in 1 2 3 4; do play cheia_visita & done; play cheia_sexta & wait
else
	play "$@"
fi
