#!/bin/bash
# Rebuild photos and short silent demonstrations from the Fortran renderer.
set -euo pipefail
make build/pressroom
mkdir -p build/paper-gallery
./build/pressroom
./build/pressroom motion
in=(-f rawvideo -pixel_format bgr0 -video_size 1024x576 -framerate 15)
for file in front paper floor generation plant machines stack bag blank key load pins card crt amber green lcd vfd soft plasma modern early custom zoom tape board0{1..9} board10 stock04 stock05 stock07; do
    ffmpeg -v error -y "${in[@]}" -i "build/$file.raw" -frames:v 1 -compression_level 9 "build/paper-gallery/$file.png"
done
for file in programme machine04 machine07 punching; do
    ffmpeg -v error -y "${in[@]}" -i "build/$file.bgr0" -an -c:v libx264 -crf 15 -pix_fmt yuv420p -movflags +faststart "build/paper-gallery/$file.mp4"
done
ffmpeg -v error -y "${in[@]}" -i build/punching.bgr0 -filter_complex \
    'scale=512:288:flags=neighbor,split[u][v];[u]palettegen=stats_mode=diff[p];[v][p]paletteuse=dither=none:diff_mode=rectangle' \
    -loop 0 build/paper-gallery/punching.gif
