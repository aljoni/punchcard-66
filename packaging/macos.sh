#!/bin/bash
# Use a fresh worktree outside cloud-synchronised folders.
set -euo pipefail
test "$(uname -m)" = arm64
app="PUNCHCARD '66.app"
out=dist/PUNCHCARD-66-macOS-arm64.zip
version=$(cat VERSION)
mkdir -p dist build
make FC="${FC:-gfortran}" test test-storage app test-pad-only test-social-preview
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
"$exe" --logic-smoke
"$exe" --phosphor-smoke
"$exe" --music-smoke
touch portable.flag
(cd .. && "$stage/$exe" --smoke-portable)
test -s userdata/campaign.sav
test -s userdata/settings.cfg
codesign --verify --deep --strict "$app"
cd - >/dev/null
# Exercise the historical versions independently when provided.
if [[ -n ${PC66_V110_ZIP:-} ]]; then
    echo "c9bc7aed508c8a3eec51e47e116d6fbecedcd7871289e7801bf93a7490ca336a  $PC66_V110_ZIP" | shasum -a 256 -c -
    base="$stage/old110"
    mkdir -p "$base/userdata/decks"
    unzip -q "$PC66_V110_ZIP" -d "$base"
    touch "$base/portable.flag"
    cp build/controller-profile/{campaign.sav,settings.cfg} "$base/userdata/"
    for f in tests/v110/*.txt; do cp "$f" "$base/userdata/decks/$(basename "$f" .txt)"; done
    "$base/$exe" --check-upgrade
    "$base/$exe" --smoke-portable
    mv "$base/$app" "$stage/before.app"
    unzip -q "$stage/app.zip" -d "$base"
    "$base/$exe" --check-upgrade
    "$base/$exe" --designer-smoke
    mv "$base/$app" "$stage/after.app"
    for f in tests/v110/*.txt; do cmp "$f" "$base/userdata/decks/$(basename "$f" .txt)"; done
    for f in campaign.sav settings.cfg; do cmp "build/controller-profile/$f" "$base/userdata/$f"; done
    echo 'PASS macOS 1.1.0 replacement and data retention'
fi
if [[ -n ${PC66_V120_ZIP:-} ]]; then
    echo "280d93b891102a7f3f62f9d7a66f563b2b8ee586afbd77a80375ba149f7a3e41  $PC66_V120_ZIP" | shasum -a 256 -c -
    base="$stage/old120"
    mkdir -p "$base/userdata/decks"
    unzip -q "$PC66_V120_ZIP" -d "$base"
    touch "$base/portable.flag"
    cp build/controller-profile/{campaign.sav,settings.cfg} "$base/userdata/"
    for f in tests/v110/*.txt; do cp "$f" "$base/userdata/decks/$(basename "$f" .txt)"; done
    for f in tests/v120/*.txt; do cp "$f" "$base/userdata/decks/$(basename "$f" .txt)"; done
    "$base/$exe" --check-upgrade
    "$base/$exe" --smoke-portable
    mv "$base/$app" "$stage/before120.app"
    unzip -q "$stage/app.zip" -d "$base"
    "$base/$exe" --check-upgrade
    "$base/$exe" --designer-smoke
    mv "$base/$app" "$stage/after120.app"
    for f in tests/v120/*.txt; do cmp "$f" "$base/userdata/decks/$(basename "$f" .txt)"; done
    for f in campaign.sav settings.cfg; do cmp "build/controller-profile/$f" "$base/userdata/$f"; done
    echo 'PASS macOS 1.2.0 replacement and data retention'
fi
if [[ -n ${PC66_V130_ZIP:-} ]]; then
    echo "677081de780ef94fcfd4a1eda77c2bbdc91d52d0e6a89c69492b6141bda7d084  $PC66_V130_ZIP" | shasum -a 256 -c -
    base="$stage/old130"
    mkdir -p "$base/userdata/decks"
    unzip -q "$PC66_V130_ZIP" -d "$base"
    touch "$base/portable.flag"
    cp build/controller-profile/{campaign.sav,settings.cfg} "$base/userdata/"
    for f in tests/v110/*.txt; do cp "$f" "$base/userdata/decks/$(basename "$f" .txt)"; done
    for f in tests/v120/*.txt; do cp "$f" "$base/userdata/decks/$(basename "$f" .txt)"; done
    cp tests/v130/facilities.p66deck.txt "$base/userdata/decks/facilities.p66deck"
    cp tests/v130/display.cfg.txt "$base/userdata/display.cfg"
    "$base/$exe" --check-upgrade
    "$base/$exe" --smoke-portable
    mv "$base/$app" "$stage/before130.app"
    unzip -q "$stage/app.zip" -d "$base"
    "$base/$exe" --check-upgrade
    "$base/$exe" --designer-smoke
    mv "$base/$app" "$stage/after130.app"
    for f in tests/v120/*.txt; do cmp "$f" "$base/userdata/decks/$(basename "$f" .txt)"; done
    for f in campaign.sav settings.cfg; do cmp "build/controller-profile/$f" "$base/userdata/$f"; done
    cmp tests/v130/facilities.p66deck.txt "$base/userdata/decks/facilities.p66deck"
    cmp tests/v130/display.cfg.txt "$base/userdata/display.cfg"
    echo 'PASS macOS 1.3.0 replacement and data retention'
fi
if [[ -n ${PC66_V140_ZIP:-} ]]; then
    echo "9641e9db77e0f68559a6247e233fce865b777ef5d6882e5d18e51801918c7b82  $PC66_V140_ZIP" | shasum -a 256 -c -
    base="$stage/old140"
    mkdir -p "$base/userdata/decks"
    unzip -q "$PC66_V140_ZIP" -d "$base"
    touch "$base/portable.flag"
    cp build/controller-profile/{campaign.sav,settings.cfg} "$base/userdata/"
    for f in tests/v110/*.txt; do cp "$f" "$base/userdata/decks/$(basename "$f" .txt)"; done
    for f in tests/v120/*.txt; do cp "$f" "$base/userdata/decks/$(basename "$f" .txt)"; done
    cp tests/v130/facilities.p66deck.txt "$base/userdata/decks/facilities.p66deck"
    cp tests/v130/display.cfg.txt "$base/userdata/display.cfg"
    cp tests/v140/phosphor.cfg.txt "$base/userdata/phosphor.cfg"
    "$base/$exe" --check-upgrade
    "$base/$exe" --smoke-portable
    mv "$base/$app" "$stage/before140.app"
    unzip -q "$stage/app.zip" -d "$base"
    "$base/$exe" --check-upgrade
    "$base/$exe" --designer-smoke
    mv "$base/$app" "$stage/after140.app"
    for f in tests/v120/*.txt; do cmp "$f" "$base/userdata/decks/$(basename "$f" .txt)"; done
    for f in campaign.sav settings.cfg; do cmp "build/controller-profile/$f" "$base/userdata/$f"; done
    cmp tests/v130/facilities.p66deck.txt "$base/userdata/decks/facilities.p66deck"
    cmp tests/v130/display.cfg.txt "$base/userdata/display.cfg"
    cmp tests/v140/phosphor.cfg.txt "$base/userdata/phosphor.cfg"
    echo 'PASS macOS 1.4.0 replacement and data retention'
fi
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
