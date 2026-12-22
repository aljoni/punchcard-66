#!/usr/bin/env bash
set -eu
# Only the test fixture receives the flag and restricted permissions.
work=$(mktemp -d "$PWD/build/pc66-fixture.XXXXXX")
bin="$work/Drive 中央"
mkdir -p "$bin" "$work/elsewhere"
: > "$bin/switch"
suffix=
if [[ ${OS:-} == Windows_NT ]]; then suffix=.exe; fi
cp "build/data-test$suffix" "$bin/check$suffix"
export XDG_DATA_HOME="$work/XDG data" XDG_CONFIG_HOME="$work/XDG config"
cd "$work/elsewhere"
if [[ $(id -u) == 0 && -z $suffix ]]; then
  chown -R nobody "$work"
  runuser -u nobody -- "$bin/check"
else
  "$bin/check$suffix"
fi
if [[ -n $suffix ]]; then
  file=$(cygpath -aw "$bin/userdata/campaign.sav")
  attrib.exe +R "$file"
  trap 'attrib.exe -R "$file"' EXIT
  "$bin/check.exe" readonly
else
  chmod a-w "$bin/userdata"
  trap 'chmod u+w "$bin/userdata"' EXIT
  if [[ $(id -u) == 0 ]]; then runuser -u nobody -- "$bin/check" readonly
  else "$bin/check" readonly; fi
fi
