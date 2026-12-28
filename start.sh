#!/bin/sh
# OPNsense start hook. Keep both LCDproc processes in foreground mode
# under FreeBSD daemon so the PID files identify the actual children.
set -eu
PATH=/sbin:/bin:/usr/sbin:/usr/bin:/usr/local/sbin:/usr/local/bin
conf=/usr/local/etc/sophos-xg-230rev2.conf
run=/var/run/sophos-lcd
fail() {
    echo "sophos-lcd: $*" >&2
    logger -t sophos-lcd "$*" || :
    exit 1
}
[ -r "$conf" ] && [ -c /dev/cuau1 ] || fail "Missing $conf or /dev/cuau1"
[ -x /usr/local/sbin/LCDd ] && [ -x /usr/local/bin/lcdproc ] &&
    [ -r /usr/local/lib/lcdproc/hd44780.so ] || fail "Check the lcdproc package and hd44780 driver"
install -d -m 700 "$run"
running() {
    pgrep -F "$run/$1.pid" -x "$1" >/dev/null 2>&1
}
for name in LCDd lcdproc; do
    if ! running "$name" && pgrep -x "$name" >/dev/null; then
        fail "Unmanaged $name already running. Stop the manual session or conflicting service first."
    fi
done
if ! running LCDd; then
    daemon -f -p "$run/LCDd.pid" /usr/local/sbin/LCDd -f -c "$conf" ||
        fail "Could not launch LCDd"
fi
# Bound the wait and check that the listener belongs to this LCDd.
tries=0
until running LCDd && sockstat -4 -l -p 13666 |
    awk -v pid="$(cat "$run/LCDd.pid")" '$3 == pid && $6 == "127.0.0.1:13666" {ok=1} END {exit !ok}'
do
    [ "$tries" -lt 10 ] || fail "LCDd did not listen on 127.0.0.1:13666 within 10 seconds"
    tries=$((tries + 1))
    sleep 1
done
if ! running lcdproc; then
    daemon -f -p "$run/lcdproc.pid" /usr/local/bin/lcdproc -f -c "$conf" -s 127.0.0.1 -p 13666 ||
        fail "Could not launch lcdproc"
    sleep 1
fi
running LCDd && running lcdproc || fail "LCD process exited. Run the foreground test in README.md."
