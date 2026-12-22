#!/usr/bin/env bash
# Capture the game, with no external art. Pass an output directory to
# keep the supplementary lossless gallery and the full-motion comparisons.
set -euo pipefail
make museum
in=(-f rawvideo -pixel_format bgr0 -video_size 1024x576 -framerate 20)
stamp() {
    ffmpeg -v error -y "${in[@]}" -i "build/$1.raw" -frames:v 1 -compression_level 9 "$2"
}
stamp lab03 docs/monitor.png
stamp chart06 docs/calibration.png
stamp title04 docs/terminal.png
stamp district05 docs/scope.png
stamp options01 docs/settings.png
for k in 01 02 03 04 05 06 07 08 09 10 11; do
    stamp "bay$k" "docs/screen$k.png"
done
# Stack synchronous frames for the four-way comparison. Palette
# conversion is for the short README animation only.
ffmpeg -v error -y "${in[@]}" -i build/motion01.bgr0 "${in[@]}" -i build/motion03.bgr0 \
  "${in[@]}" -i build/motion06.bgr0 "${in[@]}" -i build/motion05.bgr0 \
  -filter_complex "[0][1]hstack[a];[2][3]hstack[b];[a][b]vstack,scale=1024:576:flags=area,fps=12,split[p][q];[p]palettegen=max_colors=224[pal];[q][pal]paletteuse=dither=none:diff_mode=rectangle" \
  -loop 0 docs/phosphor.gif
if [[ $# == 0 ]]; then exit 0; fi
out=$1
mkdir -p "$out"/{gallery,movies}
for scene in bay title lab chart reset logic night ascent board design binary district hex; do
    for k in 01 02 03 04 05 06 07 08 09 10 11; do
        stamp "$scene$k" "$out/gallery/$scene$k.png"
    done
done
for k in 01 02 03 04 05 06 07 08 09 10 11; do
    ffmpeg -v error -y "${in[@]}" -i "build/motion$k.bgr0" -pix_fmt yuv420p \
        -c:v libx264 -crf 11 -preset fast -movflags +faststart "$out/movies/$k.mp4"
done
ffmpeg -v error -y "${in[@]}" -i build/lab.bgr0 -pix_fmt yuv420p -c:v libx264 \
    -crf 11 -movflags +faststart "$out/laboratory.mp4"
ffmpeg -v error -y "${in[@]}" -i build/motion01.bgr0 "${in[@]}" -i build/motion03.bgr0 \
    "${in[@]}" -i build/motion06.bgr0 "${in[@]}" -i build/motion05.bgr0 \
    -filter_complex '[0][1]hstack[a];[2][3]hstack[b];[a][b]vstack' \
    -pix_fmt yuv420p -c:v libx264 -crf 11 -preset fast -movflags +faststart "$out/comparison.mp4"
cp docs/phosphor.gif docs/monitor.png docs/calibration.png docs/settings.png "$out/"
