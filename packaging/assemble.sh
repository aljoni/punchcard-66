#!/usr/bin/env bash
# Run on Linux or macOS with the seven verified packages in dist/.
# No binary from the downloaded artefacts is executed here.
set -euo pipefail
manifest="$(dirname "$0")/runtime.sha256"
tag=${1:?expected vMAJOR.MINOR.PATCH}
bash packaging/check.sh "$tag"
out=build/release
mkdir -p build
mkdir "$out"
while read -r file; do
    test -s "dist/$file"
    cp "dist/$file" "$out/"
done < packaging/assets.txt
cp RELEASE-NOTES.md "$out/"
tree=$(git write-tree)
git diff --quiet
git archive --prefix=punchcard-66/ --format=tar "$tree" | gzip -n > "$out/PUNCHCARD-66-source.tar.gz"
# Fail closed on a runtime update. Refresh the reviewed sources and hashes
# together before distributing binaries built with a new compiler or library.
sources=$(mktemp -d "$PWD/build/sources.XXXXXX")
unzip -p dist/PUNCHCARD-66-Windows-x86_64.zip '*/Licenses/Versions.txt' | tr -d '\r' > "$sources/windows.txt"
unzip -p dist/PUNCHCARD-66-macOS-arm64.zip '*/Licenses/Versions.txt' > "$sources/macos.txt"
for cpu in arm64 amd64; do
    tar -xzOf "dist/punchcard-66-linux-$cpu.tar.gz" punchcard-66/licenses/Versions.txt > "$sources/linux-$cpu.txt"
done
check() {
    grep -Fxq "$2" "$sources/$1.txt" || {
        echo "Runtime source mismatch for $1. Check $2 and packaging/runtime.sha256." >&2
        exit 1
    }
}
check windows 'mingw-w64-ucrt-x86_64-gcc-fortran 16.2.0-8'
check windows 'mingw-w64-ucrt-x86_64-libquadmath 16.2.0-8'
check windows 'mingw-w64-ucrt-x86_64-libgcc 16.2.0-8'
check windows 'mingw-w64-ucrt-x86_64-libgfortran 16.2.0-8'
check windows 'mingw-w64-ucrt-x86_64-libiconv 1.19.1-1'
check windows 'mingw-w64-ucrt-x86_64-sdl3 3.4.22-1'
check macos '16.2.0'
grep -Eq '^3\.4\.(18|22)$' "$sources/macos.txt"
for cpu in arm64 amd64; do check "linux-$cpu" 'gcc-12 12.2.0-14+deb12u1'; done
grep -Fxq 'ARG SDL_VERSION=3.4.18' packaging/linux.Dockerfile

brew=https://raw.githubusercontent.com/Homebrew/homebrew-core/ed6580be98ee3ffcaad4f7459b239f3ec555cf93
cp "$manifest" THIRD-PARTY.md "$sources/"
while read -r hash name; do
    case "$name" in
        mingw-*) url="https://repo.msys2.org/mingw/sources/$name" ;;
        gcc-12_*) url="https://deb.debian.org/debian/pool/main/g/gcc-12/$name" ;;
        gcc.rb) url="$brew/Formula/g/gcc.rb" ;;
        Homebrew-LICENSE.txt) url="$brew/LICENSE.txt" ;;
        gcc-*.diff) url="$brew/Patches/gcc/$name" ;;
        SDL3-*) url="https://github.com/libsdl-org/SDL/releases/download/release-3.4.18/$name" ;;
        *) exit 1 ;;
    esac
    printf '%s  %s  %s\n' "$hash" "$name" "$url" >> "$sources/ORIGINS.txt"
    if [[ -n ${PC66_SOURCE_CACHE:-} && -f "$PC66_SOURCE_CACHE/$name" ]]; then
        cp "$PC66_SOURCE_CACHE/$name" "$sources/$name"
    else
        curl -fsSL --proto '=https' --retry 3 -o "$sources/$name" "$url"
    fi
done < "$manifest"
(cd "$sources" && shasum -a 256 -c runtime.sha256)
# POSIX archive without local owner names, Finder fields or absolute paths.
if grep -q 'GNU tar' < <(tar --version); then
    tar --owner=0 --group=0 -cf "$out/PUNCHCARD-66-runtime-sources.tar" -C "$sources" .
else
    COPYFILE_DISABLE=1 tar --uid 0 --gid 0 --uname root --gname root --no-xattrs \
        -cf "$out/PUNCHCARD-66-runtime-sources.tar" -C "$sources" .
fi
cd "$out"
shasum -a 256 ./*.zip ./*.exe ./*.deb ./*.tar.gz ./*.tar | sed 's|  \./|  |' > SHA256SUMS
test "$(wc -l < SHA256SUMS)" -eq 9
shasum -a 256 -c SHA256SUMS
