#!/usr/bin/env bash
# Baixa os lofis de HoliznaCC0 (domínio público, CC0) e Purrple Cat (CC BY 4.0) e os deixa na mesma altura. Uso: tools/make_music.sh [pasta com os zips]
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
# Purrple Cat: saída, arquivo em opengameart.org
while read -r name file; do
	[ -f "$name.mp3" ] || curl -sSfo "$name.mp3" "https://opengameart.org/sites/default/files/$file"
	convert "$name.mp3" "$out/music/$name.ogg" anull -20 -q:a 2 &
	while [ "$(jobs -rp | wc -l)" -ge 4 ]; do sleep 0.1; done
done <<'L'
beach_resort beach_resort.mp3
bookworm bookworm_0.mp3
box_of_kittens box_of_kittens_0.mp3
cloud_watching cloud_watching_0.mp3
coffee_jelly coffee_jelly_0.mp3
getting_a_haircut getting_a_haircut.mp3
its_going_to_be_a_good_day its_going_to_be_a_good_day.mp3
just_relax just_relax_0.mp3
lets_go_shopping lets_go_shopping_4.mp3
loading_screen loading_screen.mp3
my_cookie_fell_apart my_cookie_fell_apart_2.mp3
opening_the_window_for_some_fresh_air opening_the_window_for_some_fresh_air_0.mp3
saturday_morning saturday_morning_0.mp3
squeaky_computer_chair squeaky_computer_chair.mp3
stale_cookies_still_taste_pretty_good stale_cookies_still_taste_pretty_good_0.mp3
tiny_ballerina tiny_ballerina_0.mp3
turtle_sandbox turtle_sandbox_0.mp3
walking_to_the_park_at_3_am walking_to_the_park_at_3_a.m_0.mp3
L
wait
