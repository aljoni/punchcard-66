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
"$exe" --designer-smoke
touch portable.flag
(cd .. && "$stage/$exe" --smoke-portable)
test -s userdata/campaign.sav
test -s userdata/settings.cfg
codesign --verify --deep --strict "$app"
cd - >/dev/null
# Replace only disposable bundles. Compare the external profile after removal.
if [[ -n ${PC66_V100_ZIP:-} ]]; then
    echo "99826a63233a866901fa54e25cfbd4b47b182d4f4835fe1c562af682731c74d0  $PC66_V100_ZIP" | shasum -a 256 -c -
    mkdir "$stage/upgrade"
    unzip -q "$PC66_V100_ZIP" -d "$stage/upgrade"
    touch "$stage/upgrade/portable.flag"
    mkdir -p "$stage/upgrade/userdata/decks"
    cp build/controller-profile/{campaign.sav,settings.cfg} "$stage/upgrade/userdata/"
    "$stage/upgrade/$exe" --smoke-portable
    mv "$stage/upgrade/$app" "$stage/previous.app"
    unzip -q "$stage/app.zip" -d "$stage/upgrade"
    cp build/slot-01.p66 "$stage/upgrade/userdata/decks/"
    "$stage/upgrade/$exe" --check-upgrade
    mv "$stage/upgrade/$app" "$stage/removed.app"
    cmp build/slot-01.p66 "$stage/upgrade/userdata/decks/slot-01.p66"
    for f in campaign.sav settings.cfg; do cmp "build/controller-profile/$f" "$stage/upgrade/userdata/$f"; done
fi
mv "$stage/app.zip" "$out"
shasum -a 256 "$out"
