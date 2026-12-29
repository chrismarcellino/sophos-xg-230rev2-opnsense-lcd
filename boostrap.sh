#!/bin/sh
# Fetch and run the Sophos XG 230 Rev. 2 LCD installer on OPNsense.
set -eu
PATH=/sbin:/bin:/usr/sbin:/usr/bin:/usr/local/sbin:/usr/local/bin

[ "$(id -u)" = 0 ] && [ "$(uname -s)" = FreeBSD ] && command -v opnsense-version >/dev/null ||
    { echo "Run as root on OPNsense" >&2; exit 1; }

url=https://github.com/chrismarcellino/sophos-xg-230rev2-opnsense-lcd/archive/refs/heads/main.tar.gz
workdir=$(mktemp -d /tmp/sophos-lcd.XXXXXXXX)
trap 'rm -rf "$workdir"' EXIT
trap 'exit 1' HUP INT TERM

curl -fsSL "$url" -o "$workdir/lcd.tar.gz"
mkdir "$workdir/repo"
tar -xzf "$workdir/lcd.tar.gz" -C "$workdir/repo" --strip-components 1
cd "$workdir/repo"
/bin/sh ./install.sh