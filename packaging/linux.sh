#!/bin/sh
# Run inside the matching Debian toolchain image, without network access.
set -eu
arch=$(dpkg --print-architecture)
name=punchcard-66-linux-$arch
pkg=punchcard-66
dist=/tmp/out/$pkg
deb=/tmp/deb
cp /src/VERSION /src/LICENSE /src/NOTICE /src/THIRD-PARTY.md .
cp -R /src/src /src/tests /src/music /src/tools /src/Makefile /src/packaging .
make test test-storage
make LDFLAGS="-Wl,--disable-new-dtags,-rpath,'\$\$ORIGIN/lib'" all test-pad-only test-social-preview
mkdir -p "$dist/lib" "$dist/licenses" "$deb/DEBIAN" "$deb/opt" "$deb/usr/bin" \
    "$deb/usr/share/applications" "$deb/usr/share/icons/hicolor/256x256/apps"
cp build/punchcard66 "$dist/"
strip "$dist/punchcard66"
ldd build/punchcard66 | awk '/lib(SDL3|gfortran|gcc_s|quadmath).* => / {print $1, $3}' | \
while read -r lib path; do
    cp -L "$path" "$dist/lib/$lib"
    strip --strip-unneeded "$dist/lib/$lib"
done
cp /usr/local/share/SDL3.txt /usr/share/common-licenses/GPL-3 /usr/share/common-licenses/LGPL-2.1 "$dist/licenses/"
cp /usr/share/doc/libgfortran5/copyright "$dist/licenses/gcc.txt"
cp packaging/punchcard66.png "$dist/"
cp packaging/PLAY.txt LICENSE NOTICE THIRD-PARTY.md "$dist/"
version=$(cat VERSION)
test "$("$dist/punchcard66" --version)" = "PUNCHCARD 66 $version"
dpkg-query -W -f='${source:Package} ${source:Version}\n' libgfortran5 > "$dist/licenses/Versions.txt"
file "$dist/punchcard66"
ldd "$dist/punchcard66" | tee /tmp/links
grep -F 'libSDL3.so.0 => /tmp/out/punchcard-66/lib/' /tmp/links
grep -F 'libgfortran.so.5 => /tmp/out/punchcard-66/lib/' /tmp/links
if grep -F 'not found' /tmp/links; then exit 1; fi
tar czf "/tmp/$name.tar.gz" -C /tmp/out "$pkg"
cp -R "$dist" "$deb/opt/"
ln -s /opt/punchcard-66/punchcard66 "$deb/usr/bin/punchcard66"
cp packaging/punchcard66.png "$deb/usr/share/icons/hicolor/256x256/apps/"
cp packaging/punchcard66.desktop "$deb/usr/share/applications/"
cat >"$deb/DEBIAN/control" <<CONTROL
Package: punchcard-66
Version: $version-1
Architecture: $arch
Section: games
Priority: optional
Maintainer: Alex <alex@vilvic.com>
Depends: libc6 (>= 2.36), libx11-6, libxext6, libxrandr2, libxcursor1, libxi6, libxfixes3, libxkbcommon0
Recommends: libwayland-client0, libpulse0 | libasound2
Description: PUNCHCARD '66 puzzle platformer
 Explore 28 bays and build digital machines with punched cards and paper tape.
 The simulation, graphics and synthesiser are written in Fortran.
CONTROL
dpkg-deb --root-owner-group -Zgzip --build "$deb" "/tmp/$name.deb"
test "$(dpkg-deb -f "/tmp/$name.deb" Version)" = "$version-1"
test "$(dpkg-deb -f "/tmp/$name.deb" Architecture)" = "$arch"
mkdir /tmp/play
tar xzf "/tmp/$name.tar.gz" -C /tmp/play
dpkg-deb -x "/tmp/$name.deb" /tmp/install
diff -qr /tmp/play/punchcard-66 /tmp/install/opt/punchcard-66
test -s /tmp/play/punchcard-66/LICENSE
test ! -e /tmp/play/punchcard-66/portable.flag
test ! -e /tmp/play/punchcard-66/userdata
export SDL_AUDIO_DRIVER=dummy SDL_VIDEO_DRIVER=x11 SDL_RENDER_DRIVER=software
xvfb-run -a /tmp/play/punchcard-66/punchcard66 --smoke
touch /tmp/play/punchcard-66/portable.flag
xvfb-run -a /tmp/play/punchcard-66/punchcard66 --smoke-portable
test -s /tmp/play/punchcard-66/userdata/campaign.sav
test -s /tmp/play/punchcard-66/userdata/settings.cfg
# In the disposable container only, optionally exercise a real v1.0 upgrade.
profile=/opt/punchcard-66/userdata
if [ -f "/previous/$name.deb" ]; then
    case "$arch" in
        amd64) sha=2d1b57ec5baf88f16eaedb65110fb02a9db043bb1d041e74ec4c69ab637a9e27 ;;
        arm64) sha=10b34695f44e81e30f7ed8c40874e1bf50304cd56f3d8478974d47d1eaf3a2dd ;;
    esac
    echo "$sha  /previous/$name.deb" | sha256sum -c -
    dpkg -i "/previous/$name.deb"
    touch /opt/punchcard-66/portable.flag
    mkdir -p "$profile"
    cp build/controller-profile/campaign.sav build/controller-profile/settings.cfg "$profile/"
    xvfb-run -a /usr/bin/punchcard66 --smoke-portable
fi
if [ -f "/v110/$name.deb" ]; then
    case "$arch" in
        amd64) sha=f643d263729a88b129fb7b805f1fbecf2c08f85114050f102bbbec8ee74f89f1 ;;
        arm64) sha=14b9fee9b2c8b5b300d899c37c7e492e31237246b0c90b8d9321cd1ab6a93a0b ;;
    esac
    echo "$sha  /v110/$name.deb" | sha256sum -c -
    dpkg -i "/v110/$name.deb"
    touch /opt/punchcard-66/portable.flag
    mkdir -p "$profile/decks"
    cp build/controller-profile/campaign.sav build/controller-profile/settings.cfg "$profile/"
    for f in tests/v110/*.txt; do cp "$f" "$profile/decks/$(basename "$f" .txt)"; done
    /usr/bin/punchcard66 --check-upgrade
    xvfb-run -a /usr/bin/punchcard66 --smoke-portable
fi
if [ -f "/v120/$name.deb" ]; then
    case "$arch" in
        amd64) sha=697260d705309f509aa11701ccea6030d95363d713edc2d1b453de9dfd689c00 ;;
        arm64) sha=338c1ae0df0e70bf3be0e4293e95198f32e69d418afb4f13e6ab93086a0cbaac ;;
    esac
    echo "$sha  /v120/$name.deb" | sha256sum -c -
    dpkg -i "/v120/$name.deb"
    touch /opt/punchcard-66/portable.flag
    mkdir -p "$profile/decks"
    cp build/controller-profile/campaign.sav build/controller-profile/settings.cfg "$profile/"
    for f in tests/v120/*.txt; do cp "$f" "$profile/decks/$(basename "$f" .txt)"; done
    if [ ! -f "/v110/$name.deb" ]; then for f in tests/v110/*.txt; do cp "$f" "$profile/decks/$(basename "$f" .txt)"; done; fi
    /usr/bin/punchcard66 --check-upgrade
    xvfb-run -a /usr/bin/punchcard66 --smoke-portable
fi
if [ -f "/v130/$name.deb" ]; then
    case "$arch" in
        amd64) sha=11b370524208e8a2918ea17a083fbf399cb62407a0e4f1190c264a220ef700a8 ;;
        arm64) sha=215377e4690bc20ed5d90d8476dd6273eadde13d256f56d5e820b7550f8056fe ;;
    esac
    echo "$sha  /v130/$name.deb" | sha256sum -c -
    dpkg -i "/v130/$name.deb"
    touch /opt/punchcard-66/portable.flag
    mkdir -p "$profile/decks"
    cp build/controller-profile/campaign.sav build/controller-profile/settings.cfg "$profile/"
    if [ ! -f "/v120/$name.deb" ]; then for f in tests/v120/*.txt; do cp "$f" "$profile/decks/$(basename "$f" .txt)"; done; fi
    if [ ! -f "/v110/$name.deb" ]; then for f in tests/v110/*.txt; do cp "$f" "$profile/decks/$(basename "$f" .txt)"; done; fi
    cp tests/v130/facilities.p66deck.txt "$profile/decks/facilities.p66deck"
    cp tests/v130/display.cfg.txt "$profile/display.cfg"
    /usr/bin/punchcard66 --check-upgrade
    xvfb-run -a /usr/bin/punchcard66 --smoke-portable
fi
if [ -f "/v140/$name.deb" ]; then
    case "$arch" in
        amd64) sha=88370301fc43b47e25179c81c4e2dffcc87249dacf7964e09c1b32d1807cde60 ;;
        arm64) sha=6f9827ec05c68526c32aaaa8730c18d95aad37ff4e9f932a21c2975db49b4e55 ;;
    esac
    echo "$sha  /v140/$name.deb" | sha256sum -c -
    dpkg -i "/v140/$name.deb"
    touch /opt/punchcard-66/portable.flag
    mkdir -p "$profile/decks"
    cp build/controller-profile/campaign.sav build/controller-profile/settings.cfg "$profile/"
    if [ ! -f "/v120/$name.deb" ]; then for f in tests/v120/*.txt; do cp "$f" "$profile/decks/$(basename "$f" .txt)"; done; fi
    if [ ! -f "/v110/$name.deb" ]; then for f in tests/v110/*.txt; do cp "$f" "$profile/decks/$(basename "$f" .txt)"; done; fi
    cp tests/v130/facilities.p66deck.txt "$profile/decks/facilities.p66deck"
    cp tests/v130/display.cfg.txt "$profile/display.cfg"
    cp tests/v140/phosphor.cfg.txt "$profile/phosphor.cfg"
    /usr/bin/punchcard66 --check-upgrade
    xvfb-run -a /usr/bin/punchcard66 --smoke-portable
fi
dpkg -i "/tmp/$name.deb"
test -x /usr/bin/punchcard66
test -s /usr/share/applications/punchcard66.desktop
xvfb-run -a /usr/bin/punchcard66 --smoke
xvfb-run -a /usr/bin/punchcard66 --designer-smoke
xvfb-run -a /usr/bin/punchcard66 --logic-smoke
xvfb-run -a /usr/bin/punchcard66 --phosphor-smoke
xvfb-run -a /usr/bin/punchcard66 --music-smoke
if [ ! -e /opt/punchcard-66/portable.flag ]; then
    touch /opt/punchcard-66/portable.flag
    mkdir -p "$profile"
    cp build/controller-profile/campaign.sav build/controller-profile/settings.cfg "$profile/"
fi
mkdir -p "$profile/decks"
if [ ! -f "/v110/$name.deb" ]; then cp build/slot-01.p66 "$profile/decks/"; fi
/usr/bin/punchcard66 --check-upgrade
dpkg -r punchcard-66
test ! -e /usr/bin/punchcard66
test ! -e /opt/punchcard-66/punchcard66
cmp build/slot-01.p66 "$profile/decks/slot-01.p66"
if [ -f "/v110/$name.deb" ]; then
    for f in tests/v110/*.txt; do cmp "$f" "$profile/decks/$(basename "$f" .txt)"; done
    echo 'PASS Debian 1.1.0 upgrade and removal'
fi
if [ -f "/v120/$name.deb" ]; then
    for f in tests/v120/*.txt; do cmp "$f" "$profile/decks/$(basename "$f" .txt)"; done
    echo 'PASS Debian 1.2.0 upgrade and removal'
fi
for f in campaign.sav settings.cfg; do cmp "build/controller-profile/$f" "$profile/$f"; done
if [ -f "/v130/$name.deb" ]; then
    cmp tests/v130/facilities.p66deck.txt "$profile/decks/facilities.p66deck"
    cmp tests/v130/display.cfg.txt "$profile/display.cfg"
    echo 'PASS Debian 1.3.0 display, extended deck and recording retention'
fi
if [ -f "/v140/$name.deb" ]; then
    cmp tests/v140/phosphor.cfg.txt "$profile/phosphor.cfg"
    echo 'PASS Debian 1.4.0 monitor retention'
fi
cp "/tmp/$name.deb" "/tmp/$name.tar.gz" /out/
