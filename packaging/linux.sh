#!/bin/sh
# Run inside the matching Debian toolchain image, without network access.
set -eu
arch=$(dpkg --print-architecture)
name=punchcard-66-linux-$arch
pkg=punchcard-66
dist=/tmp/out/$pkg
deb=/tmp/deb
cp /src/VERSION /src/LICENSE /src/NOTICE /src/THIRD-PARTY.md .
cp -R /src/src /src/tests /src/Makefile /src/packaging .
make test test-storage
make LDFLAGS="-Wl,--disable-new-dtags,-rpath,'\$\$ORIGIN/lib'"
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
 Restore twelve bays of a mainframe with programmable rails and magnetic cores.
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
dpkg -i "/tmp/$name.deb"
test -x /usr/bin/punchcard66
test -s /usr/share/applications/punchcard66.desktop
xvfb-run -a /usr/bin/punchcard66 --smoke
cp "/tmp/$name.deb" "/tmp/$name.tar.gz" /out/
