#!/usr/bin/env bash
# Check source version declarations before starting any expensive builds.
set -euo pipefail
version=$(cat VERSION)
[[ $version =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]
[[ ${1:-v$version} == "v$version" ]] || { echo 'Tag and VERSION disagree' >&2; exit 1; }
check() {
    grep -Fq -- "$2" "$1" || { echo "Missing $2 in $1" >&2; exit 1; }
}
check README.md "v$version"
check docs/WINDOWS.md "v$version"
check RELEASE-NOTES.md "v$version"
[[ $(head -n 1 RELEASE-NOTES.md) == "# PUNCHCARD '66 v$version — "?* ]] || {
    echo 'Start the notes with the game name, version and update title' >&2
    exit 1
}
check packaging/windows/PLAY.txt " /   $version"
check packaging/windows/game.rc "#define PC_VERSION_TEXT \"$version\""
check packaging/windows/game.rc "#define PC_VERSION ${version//./,},0"
check packaging/windows/installer.nsi "!define VERSION \"$version\""
check packaging/Info.plist "<key>CFBundleShortVersionString</key><string>$version</string>"
check packaging/Info.plist "<key>CFBundleVersion</key><string>$version</string>"
check packaging/windows/installer.nsi 'Section "Game (required)" SecGame'
check LICENSE "PUNCHCARD '66 Non-Commercial Licence 1.0"
check LICENSE '3A. Recordings and coverage'
check NOTICE 'LicenseRef-Punchcard66-NC-1.0'
echo "Release metadata agrees on v$version"
