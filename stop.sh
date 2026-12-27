#!/bin/sh
# Stop the statistics client first, then let LCDd send its GoodBye text.
PATH=/sbin:/bin:/usr/sbin:/usr/bin:/usr/local/sbin:/usr/local/bin
rc=0
for name in lcdproc LCDd; do
    file="/var/run/sophos-lcd/$name.pid"
    pid=$(pgrep -F "$file" -x "$name" 2>/dev/null) || continue
    kill -TERM "$pid" 2>/dev/null || :
    tries=0
    while pgrep -F "$file" -x "$name" >/dev/null 2>&1; do
        if [ "$tries" -ge 4 ]; then
            echo "sophos-lcd: $name still running after 4 seconds" >&2
            rc=1
            break
        fi
        tries=$((tries + 1))
        sleep 1
    done
done
exit "$rc"
