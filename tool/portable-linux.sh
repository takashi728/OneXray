#!/usr/bin/env bash
# Package the release bundle from the Linux Fastforge ZIP.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
unzip -q "$1" -d "$tmp/unpacked"
app=$(find "$tmp/unpacked" -type f -name OneXray -print -quit)
test -n "$app"
root="$tmp/OneXray-Unlimited"
mv "$(dirname "$app")" "$root"
mv "$root/OneXray" "$root/OneXray-Unlimited"
chmod 755 "$root/OneXray-Unlimited" "$root/OneXrayCore"
test -s "$root/lib/libapp.so"
test -s "$root/lib/libXray.so"
test -s "$root/data/icudtl.dat"
cp LICENSE LICENSE-EXCEPTION "$root/"
printf '%s\n' 'Double-click OneXray-Unlimited and keep Local Proxy selected for unprivileged use.' \
  'Profiles are stored separately under ~/.local/share/OneXray-Unlimited.' \
  'TUN uses /opt/OneXray/OneXrayCore when installed. Quit the original app first. Do not run this GUI as root.' \
  "Source: https://github.com/takashi728/OneXray/tree/$(git rev-parse HEAD)" > "$root/README.txt"
XZ_OPT='-T2 -4' tar -cJf "$2" -C "$tmp" OneXray-Unlimited
