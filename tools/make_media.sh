#!/usr/bin/env bash
# Prepara músicas e vídeo de terceiros para a pasta "midia" de quem joga. Eles não vão para o repositório nem para o .exe.
# Uso: tools/make_media.sh musica_do_baile video_do_telao musicas_do_radinho [pasta]
set -e
out="${4:-$APPDATA/Godot/app_userdata/Buraco Sem Fundo/midia}"
mkdir -p "$out"
# entrada, saída, filtro, sonoridade em LUFS. Mono, para o som 3D.
convert() {
	local loud
	loud=$(ffmpeg -nostdin -hide_banner -i "$1" -vn -af "$3,ebur128" -f null - 2>&1 | grep 'I:' | tail -1 | grep -oE '[-0-9.]+' | head -1)
	ffmpeg -nostdin -v error -y -i "$1" -vn -map_metadata -1 -af "$3,volume=$(awk "BEGIN{print $4 - ($loud)}")dB" -ar 44100 -ac 1 -c:a libvorbis -q:a 2 "$2"
}
convert "$1" "$out/baile.ogg" anull -17 &
ffmpeg -nostdin -v error -y -i "$2" -an -map_metadata -1 -vf scale=432:768,fps=30 -c:v libtheora -q:v 7 -g 30 "$out/baile.ogv" &
convert "$3" "$out/radinho.ogg" "highpass=f=120,lowpass=f=9000" -20 &
wait
ls -l "$out"
