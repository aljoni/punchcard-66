#!/usr/bin/env bash
# Run from the repository root in MSYS2 UCRT64 on x64 Windows.
set -euo pipefail
[[ $MSYSTEM == UCRT64 && $(gfortran -dumpmachine) == x86_64-w64-mingw32 ]] || exit 1
nsis=${NSIS_DIR:-'/c/Program Files (x86)/NSIS'}
out=$PWD/dist
mkdir -p "$out" build
game=PUNCHCARD-66-Windows-x86_64.zip
setup=PUNCHCARD-66-Setup-x86_64.exe
stage=build/win-stage/Punchcard66
# A unique staging root prevents old DLLs surviving a rebuild.
if [[ -e build/win-stage ]]; then mv build/win-stage "$(mktemp -d build/old-stage.XXXXXX)/previous"; fi
mkdir -p "$stage/Licenses"
make test test-storage all test-pad-only test-social-preview
cp build/punchcard66.exe "$stage/"
strip --strip-debug "$stage/punchcard66.exe"
cp packaging/windows/PLAY.txt LICENSE NOTICE THIRD-PARTY.md "$stage/"
version=$(cat VERSION)
[[ $(build/punchcard66.exe --version | tr -d '\r') == "PUNCHCARD 66 $version" ]]
objdump -f "$stage/punchcard66.exe" | grep 'pei-x86-64'
objdump -p "$stage/punchcard66.exe" | grep 'Windows GUI'
# Walk the import graph and refuse unaccounted-for non-system imports.
walk() {
  local file=$1 lib
  while IFS= read -r lib; do
    echo "${file##*/} -> $lib" >> build/windows-imports.txt
    case "${lib,,}" in
      api-ms-win-*|ext-ms-win-*) continue ;;
    esac
    if [[ -f "$stage/$lib" ]]; then continue; fi
    if [[ -f "/ucrt64/bin/$lib" ]]; then
      cp "/ucrt64/bin/$lib" "$stage/"
      walk "$stage/$lib"
    elif [[ ! -f "$SYSTEMROOT/System32/$lib" ]]; then
      echo "Unresolved import $lib" >&2
      exit 1
    fi
  done < <(objdump -p "$file" | awk '/DLL Name:/ {print $3}' | tr -d '\r')
}
: >build/windows-imports.txt
walk "$stage/punchcard66.exe"
ls "$stage"/*.dll
licenses=/ucrt64/share/licenses
dest=$stage/Licenses
cp "$licenses/SDL3/LICENSE.txt" "$dest/SDL3.txt"
cp "$licenses/libgcc/COPYING3" "$dest/GPL-3.txt"
cp "$licenses/libgfortran/COPYING.RUNTIME" "$dest/GCC-runtime-exception.txt"
cp "$licenses/libquadmath/COPYING.LIB" "$dest/Quadmath-LGPL.txt"
cp "$licenses/libwinpthread/COPYING" "$dest/Winpthreads.txt"
cp "$licenses/libiconv/COPYING.LIB" "$dest/Libiconv-LGPL.txt"
cp "$licenses/libiconv/README" "$dest/Libiconv.txt"
cp "$licenses/crt/COPYING" "$dest/MinGW-runtime.txt"
cp "$licenses/crt/COPYING.MinGW-w64-runtime.txt" "$dest/MinGW-w64-runtime.txt"
cp "$licenses/crt/COPYING.MinGW-w64.txt" "$dest/MinGW-w64.txt"
cp "$nsis/COPYING" "$dest/NSIS.txt"
pacman -Q mingw-w64-ucrt-x86_64-{sdl3,gcc-fortran,libgfortran,libgcc,libquadmath,libiconv,libwinpthread,crt} > "$dest/Versions.txt"
cp packaging/windows/NOTICE.txt "$dest/"
# Refuse to distribute an unfamiliar runtime before its licence is reviewed.
for dll in "$stage"/*.dll; do
  case "${dll,,}" in
    */sdl3.dll|*/libgcc_s_seh-1.dll|*/libwinpthread-1.dll|*/libquadmath-0.dll|*/libiconv-2.dll) ;;
    *) echo "Review dependency before release: $dll" >&2; exit 1 ;;
  esac
done
# Only these exact payload files may be removed by Uninstall.
(cd "$stage" && find . -type f ! -name punchcard66.exe -printf '%P\n' | sort |
  while IFS= read -r file; do
    # $INSTDIR is an NSIS variable in the generated include.
    # shellcheck disable=SC2016
    printf 'Delete "$INSTDIR\\%s"\n' "${file//\//\\}"
  done) >build/remove-files.nsh
(cd build/win-stage && zip -Xqr fresh.zip Punchcard66)
mv -f build/win-stage/fresh.zip "$out/$game"
MSYS2_ARG_CONV_EXCL='*' "$nsis/makensis.exe" -NOCD -V3 packaging/windows/installer.nsi
(cd dist && sha256sum "$game" "$setup" >PUNCHCARD-66-Windows-SHA256SUMS.txt && sha256sum -c PUNCHCARD-66-Windows-SHA256SUMS.txt)
# Optional test-only lower version. No previous release is distributed.
if [[ ${1:-} == --with-tests ]]; then
  windres -I build -DTEST_PREVIOUS -i packaging/windows/game.rc -O coff -o build/previous.res
  mkdir -p build/previous
  cp -R "$stage/." build/previous/
  make -W build/previous.res BIN=build/previous/punchcard66.exe RES=build/previous.res all
  MSYS2_ARG_CONV_EXCL='*' "$nsis/makensis.exe" -NOCD -V2 -DTEST_INSTANCE \
    '-DOUTPUT=build\test-setup.exe' packaging/windows/installer.nsi
  MSYS2_ARG_CONV_EXCL='*' "$nsis/makensis.exe" -NOCD -V2 -DTEST_INSTANCE -DVERSION=0.9.0 \
    '-DOUTPUT=build\previous-setup.exe' '-DPAYLOAD=build\previous' packaging/windows/installer.nsi
  # Optional released payload in an isolated test registration.
  if [[ -n ${PC66_V100_ZIP:-} ]]; then
    echo "e197e5881fb234cc2e659222431e6554ac4234ffd64fef132f8e695a36a59bfa  $PC66_V100_ZIP" | sha256sum -c -
    mkdir build/old100
    unzip -q "$PC66_V100_ZIP" -d build/old100
    MSYS2_ARG_CONV_EXCL='*' "$nsis/makensis.exe" -NOCD -V2 -DTEST_INSTANCE -DVERSION=1.0.0 \
      '-DOUTPUT=build\upgrade-setup.exe' '-DPAYLOAD=build\old100\Punchcard66' packaging/windows/installer.nsi
  fi
  if [[ -n ${PC66_V110_ZIP:-} ]]; then
    echo "8af75139f9e4e61d9ce4551c91c5bfdb2dae0aded691b9c2f8922eef294b2b1a  $PC66_V110_ZIP" | sha256sum -c -
    mkdir build/old110
    unzip -q "$PC66_V110_ZIP" -d build/old110
    MSYS2_ARG_CONV_EXCL='*' "$nsis/makensis.exe" -NOCD -V2 -DTEST_INSTANCE -DVERSION=1.1.0 \
      '-DOUTPUT=build\upgrade110.exe' '-DPAYLOAD=build\old110\Punchcard66' packaging/windows/installer.nsi
  fi
  if [[ -n ${PC66_V120_ZIP:-} ]]; then
    echo "99c204c5b7b5ea273a059214f4dc383276fa6013a6c927d097751ce53b9f468e  $PC66_V120_ZIP" | sha256sum -c -
    mkdir build/old120
    unzip -q "$PC66_V120_ZIP" -d build/old120
    MSYS2_ARG_CONV_EXCL='*' "$nsis/makensis.exe" -NOCD -V2 -DTEST_INSTANCE -DVERSION=1.2.0 \
      '-DOUTPUT=build\upgrade120.exe' '-DPAYLOAD=build\old120\Punchcard66' packaging/windows/installer.nsi
  fi
  if [[ -n ${PC66_V130_ZIP:-} ]]; then
    echo "73ec6abf106ab0ef1eeff1559ab72b83db8e332cb8d1930b38c217161ff186fd  $PC66_V130_ZIP" | sha256sum -c -
    mkdir build/old130
    unzip -q "$PC66_V130_ZIP" -d build/old130
    MSYS2_ARG_CONV_EXCL='*' "$nsis/makensis.exe" -NOCD -V2 -DTEST_INSTANCE -DVERSION=1.3.0 \
      '-DOUTPUT=build\upgrade130.exe' '-DPAYLOAD=build\old130\Punchcard66' packaging/windows/installer.nsi
  fi
  if [[ -n ${PC66_V140_ZIP:-} ]]; then
    echo "34e7076eace796a3a1accb1b1fb2336f70522099b57dc157ccd4a26d390e6e08  $PC66_V140_ZIP" | sha256sum -c -
    mkdir build/old140
    unzip -q "$PC66_V140_ZIP" -d build/old140
    MSYS2_ARG_CONV_EXCL='*' "$nsis/makensis.exe" -NOCD -V2 -DTEST_INSTANCE -DVERSION=1.4.0 \
      '-DOUTPUT=build\upgrade140.exe' '-DPAYLOAD=build\old140\Punchcard66' packaging/windows/installer.nsi
  fi
  if [[ -n ${PC66_V150_ZIP:-} ]]; then
    echo "c759493cdcf8d37b04743aa15b784b9a995cff190ef0f77cbc5b29ba5774b9c5  $PC66_V150_ZIP" | sha256sum -c -
    mkdir build/old150
    unzip -q "$PC66_V150_ZIP" -d build/old150
    MSYS2_ARG_CONV_EXCL='*' "$nsis/makensis.exe" -NOCD -V2 -DTEST_INSTANCE -DVERSION=1.5.0 \
      '-DOUTPUT=build\upgrade150.exe' '-DPAYLOAD=build\old150\Punchcard66' packaging/windows/installer.nsi
  fi
  if [[ -n ${PC66_V160_ZIP:-} ]]; then
    echo "e497adfcac203214f0fd863d09cee672997bf166dda2d23a79e512e81349d35d  $PC66_V160_ZIP" | sha256sum -c -
    mkdir build/old160
    unzip -q "$PC66_V160_ZIP" -d build/old160
    MSYS2_ARG_CONV_EXCL='*' "$nsis/makensis.exe" -NOCD -V2 -DTEST_INSTANCE -DVERSION=1.6.0 \
      '-DOUTPUT=build\upgrade160.exe' '-DPAYLOAD=build\old160\Punchcard66' packaging/windows/installer.nsi
  fi
  if [[ -n ${PC66_V170_ZIP:-} ]]; then
    echo "4ccf020463adc6bb9421532cdaac8c9b59457bc00a6a12d01f80918ed221953b  $PC66_V170_ZIP" | sha256sum -c -
    mkdir build/old170
    unzip -q "$PC66_V170_ZIP" -d build/old170
    MSYS2_ARG_CONV_EXCL='*' "$nsis/makensis.exe" -NOCD -V2 -DTEST_INSTANCE -DVERSION=1.7.0 \
      '-DOUTPUT=build\upgrade170.exe' '-DPAYLOAD=build\old170\Punchcard66' packaging/windows/installer.nsi
  fi
fi
