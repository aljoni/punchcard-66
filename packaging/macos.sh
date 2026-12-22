#!/bin/bash
# Use a fresh worktree outside cloud-synchronised folders.
set -euo pipefail
test "$(uname -m)" = arm64
app="PUNCHCARD '66.app"
out=dist/PUNCHCARD-66-macOS-arm64.zip
version=$(cat VERSION)
mkdir -p dist build
make FC="${FC:-gfortran}" test test-storage app
test "$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")" = "$version"
test "$(plutil -extract CFBundleVersion raw "$app/Contents/Info.plist")" = "$version"
# Archive the bundle alone, without Finder metadata or portable profiles.
(cd "$app" && test ! -e portable.flag && test ! -e userdata)
stage=$(mktemp -d "$PWD/build/mac-check.XXXXXX")
zip -Xqr "$stage/app.zip" "$app"
unzip -q "$stage/app.zip" -d "$stage"
cd "$stage"
exe="$app/Contents/MacOS/punchcard66"
codesign --verify --deep --strict "$app"
test "$("$exe" --version)" = "PUNCHCARD 66 $version"
test -s "$app/Contents/Resources/LICENSE"
test -s "$app/Contents/Resources/Licenses/SDL3.txt"
for file in "$exe" "$app"/Contents/Frameworks/*.dylib; do
    lipo "$file" -verify_arch arm64
    otool -L "$file" | awk 'NR > 1 && $1 ~ /^\// && $1 !~ /^\/(usr\/lib|System\/Library)\// {print; exit 1}'
done
export SDL_VIDEO_DRIVER=dummy SDL_AUDIO_DRIVER=dummy SDL_RENDER_DRIVER=software
"$exe" --smoke
touch portable.flag
(cd .. && "$stage/$exe" --smoke-portable)
test -s userdata/campaign.sav
test -s userdata/settings.cfg
codesign --verify --deep --strict "$app"
cd - >/dev/null
mv "$stage/app.zip" "$out"
shasum -a 256 "$out"
