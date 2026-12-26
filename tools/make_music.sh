#!/usr/bin/env bash
# Baixa os lofis do HoliznaCC0 (domínio público, CC0) e os deixa na mesma altura. Uso: tools/make_music.sh [pasta com os zips]
set -e
out="$(cd "$(dirname "$0")/.." && pwd)/assets"
dir="${1:-$(mktemp -d)}"
cd "$dir"
[ -f chill.zip ] || curl -sSfo chill.zip https://opengameart.org/sites/default/files/chill_beats.zip
[ -f happy.zip ] || curl -sSfo happy.zip https://opengameart.org/sites/default/files/happy_lo-fi_lofi_collection.zip
unzip -qo chill.zip; unzip -qo happy.zip
mkdir -p "$out/music"

# entrada, saída, filtro, sonoridade em LUFS, resto dos argumentos
convert() {
	local loud
	loud=$(ffmpeg -nostdin -hide_banner -i "$1" -af "$3,ebur128" -f null - 2>&1 | grep 'I:' | tail -1 | grep -oE '[-0-9.]+' | head -1)
	ffmpeg -nostdin -v error -y -i "$1" -map 0:a -map_metadata -1 -af "$3,volume=$(awk "BEGIN{print $4 - ($loud)}")dB" -ar 44100 "${@:5}" -c:a libvorbis "$2"
	echo "$(basename "$2"): era $loud LUFS"
}
while IFS='|' read -r file name; do
	from=$(find . -name "*$file*.ogg" | head -1)
	[ -n "$from" ] || { echo "faltou: $file"; exit 1; }
	if [ "$name" = radio ]; then   # caixinha pequena: sem grave nem agudo, e mono para o som 3D
		convert "$from" "$out/audio/radio.ogg" "highpass=f=200,lowpass=f=4500" -22 -ac 1 -q:a 3 &
	else
		convert "$from" "$out/music/$name.ogg" anull -20 -q:a 2 &
	fi
	while [ "$(jobs -rp | wc -l)" -ge 4 ]; do sleep 0.1; done
done <<'L'
Poor, But Happy|radio
City In The Rearview|city_in_the_rearview
Families|families
Opinions|opinions
Old Age|old_age
Dream Pop|dream_pop
Autumn|autumn
Blue Skies|blue_skies
Letting Go Of The Past|letting_go_of_the_past
Puppy Love|puppy_love
Clouds|clouds
but a little off|happy_but_a_little_off
New Shoes|new_shoes
L
wait
