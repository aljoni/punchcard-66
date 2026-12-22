#!/usr/bin/env bash
# SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
# A second executable beside a synthetic portable profile. No video driver.
set -euo pipefail
work=$(mktemp -d "$PWD/build/print-test.XXXXXX")
binary=$work/$(basename "$1")
cp "$1" "$binary"
cd "$work"
export SDL_VIDEO_DRIVER=unavailable SDL_AUDIO_DRIVER=unavailable
export HOME="$work" XDG_DATA_HOME="$work/data" XDG_CONFIG_HOME="$work/config"
mkdir -p userdata/decks
touch portable.flag
for f in operator.cfg settings.cfg campaign.sav display.cfg phosphor.cfg decks/slot-01.p66; do
    printf 'unchanged %s\n' "$f" > "userdata/$f"
done
cp -R userdata saved
# A base UCRT64 installation provides coreutils without diffutils.
same_bytes() {
    if command -v cmp >/dev/null; then
        cmp "$1" "$2"
    else
        test "$(sha256sum <"$1")" = "$(sha256sum <"$2")"
    fi
}
render() { "$binary" --social-preview "$@"; }
reject() {
    if render "$@" > diagnostic.txt 2>&1; then
        echo "Unexpected success: $*" >&2
        exit 1
    fi
    grep -q 'Social preview:' diagnostic.txt
}
header() {
    # Signature, IHDR length, type, width, height and 8-bit depth.
    local expected
    expected=$(printf '89504e470d0a1a0a0000000d49484452%08x%08x08' "$2" "$(($2/2))")
    test "$(od -An -v -tx1 -N25 "$1" | tr -d ' \r\n')" = "$expected"
    test "$(tail -c 8 "$1" | od -An -tx1 | tr -d ' \r\n')" = 49454e44ae426082
}
render --help > usage.txt
grep -Fq 'machine-room' usage.txt
test ! -e social-preview.png
render
header social-preview.png 1280
test "$(wc -c <social-preview.png)" -lt 1000000
render --preset box-art --scene machine-room --output 'same image.png'
same_bytes social-preview.png 'same image.png'
reject
reject --output social-preview.png --replace --dial 7=11
reject --scene invalid
reject --preset invalid
reject --dial 0=5
reject --dial 3=
reject --output
reject --unknown
reject --width 512
reject --output userdata/campaign.sav --replace
reject --output missing/preview.png
mkdir occupied.png
touch occupied.png/keep
reject --output occupied.png --replace
test -f occupied.png/keep
same_bytes social-preview.png 'same image.png'
render --preset classic --output raw.png
header raw.png 1280
render --scene programmer --width 640 --preset vintage-lcd --output short.png
header short.png 640
render --width 320 --scene living-computer --preset vfd --dial 19=10 --output short.png --replace
header short.png 320
render --scene living-computer --width 320 --dial 19=10 --preset vfd --output repeat.png
same_bytes short.png repeat.png
test "$(find userdata -type f | wc -l)" -eq 5
for f in saved/*.* saved/decks/*; do
    same_bytes "$f" "userdata/${f#saved/}"
done
test ! -e data
test ! -e config
test -z "$(find . -name '*.tmp-*' -print)"
echo 'PASS social preview, PNG structure, isolated portable data, output errors and repeat exposures'
