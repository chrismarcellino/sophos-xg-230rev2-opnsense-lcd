#!/bin/sh
# Run from a trusted, unpacked copy of the repository on the appliance.
set -eu
PATH=/sbin:/bin:/usr/sbin:/usr/bin:/usr/local/sbin:/usr/local/bin
cd "$(dirname "$0")"
[ "$(id -u)" = 0 ] && [ "$(uname -s)" = FreeBSD ] && command -v opnsense-version >/dev/null ||
    { echo "Run as root on OPNsense" >&2; exit 1; }
conf=sophos-xg-230rev2.conf
etc=/usr/local/etc
hooks=$etc/rc.syshook.d
start=$hooks/start/90-sophos-lcd
stop=$hooks/stop/10-sophos-lcd
[ -c /dev/cuau1 ] && [ -s "$conf" ] && [ -s start.sh ] && [ -s stop.sh ] ||
    { echo "Check /dev/cuau1 and the extracted files" >&2; exit 1; }
sh -n start.sh
sh -n stop.sh
pkg info -e lcdproc || pkg install lcdproc
[ -r /usr/local/lib/lcdproc/hd44780.so ] || { echo "Missing hd44780.so" >&2; exit 1; }
if [ -x "$stop" ]; then "$stop"; fi
if pgrep -x LCDd >/dev/null || pgrep -x lcdproc >/dev/null; then
    echo "Stop the manual LCDd and lcdproc sessions first." >&2
    exit 1
fi
install -d "$hooks/start" "$hooks/stop"
if [ -f "$etc/$conf" ] && ! cmp -s "$conf" "$etc/$conf"; then
    backup=$(mktemp "$etc/$conf.backup.XXXXXX")
    cp -p "$etc/$conf" "$backup"
    echo "Saved previous configuration to $backup"
fi
install -m 644 "$conf" "$etc/$conf"
install -m 755 stop.sh "$stop"
install -m 755 start.sh "$start"
"$start"
echo "LCDd and lcdproc started. Check the front panel."
