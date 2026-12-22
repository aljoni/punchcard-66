#!/bin/sh
# Stage the three GCC runtimes and SDL beside the native executable.
# Only edit/sign the copies inside the local application.
set -eu
contents="PUNCHCARD '66.app/Contents"
exe="$contents/MacOS/punchcard66"
libs="$contents/Frameworks"
res="$contents/Resources"
mkdir -p "$contents/MacOS" "$libs" "$res/Licenses"
cp packaging/Info.plist "$contents/Info.plist"
cp build/Punchcard.icns "$res/"
cp build/punchcard66 "$exe"
gccdir=$(dirname "$("$FC" -print-file-name=libgfortran.5.dylib)")
for name in libSDL3.0.dylib libgfortran.5.dylib libquadmath.0.dylib libgcc_s.1.1.dylib; do
    case "$name" in
        libSDL*) source="$SDL_PREFIX/lib/$name" ;;
        *) source="$gccdir/$name" ;;
    esac
    cp -L "$source" "$libs/$name"
    chmod u+w "$libs/$name"
    install_name_tool -id "@rpath/$name" "$libs/$name"
    old=$(otool -L "$exe" | awk -v name="$name" 'index($1, "/" name) { print $1 }')
    if [ -n "$old" ]; then
        install_name_tool -change "$old" "@executable_path/../Frameworks/$name" "$exe"
    fi
done
install_name_tool -change @rpath/libquadmath.0.dylib @loader_path/libquadmath.0.dylib \
    -change @rpath/libgcc_s.1.1.dylib @loader_path/libgcc_s.1.1.dylib "$libs/libgfortran.5.dylib"
cp "$SDL_PREFIX/LICENSE.txt" "$res/Licenses/SDL3.txt"
cp LICENSE NOTICE THIRD-PARTY.md "$res/"
cp licences/GPL-3.0.txt licences/GCC-runtime-exception.txt licences/LGPL-2.1.txt "$res/Licenses/"
{
    "$FC" -dumpfullversion
    awk '/^#define SDL_(MAJOR|MINOR|MICRO)_VERSION / { print $3 }' "$SDL_PREFIX/include/SDL3/SDL_version.h" | paste -sd . -
} > "$res/Licenses/Versions.txt"
for lib in "$libs"/*.dylib; do
    codesign --force --sign - "$lib"
done
codesign --force --sign - "PUNCHCARD '66.app"
codesign --verify --deep --strict "PUNCHCARD '66.app"
