# Sophos XG 230 Rev. 2 LCD on OPNsense

The front panel shows CPU usage, individual CPU cores, memory and swap, and disk usage. Screens rotate every five seconds. LCDd listens on localhost only. The panel uses the second serial port, leaving the first available for the console.

The display settings were tested manually on an XG 230 Rev. 2 with OPNsense 26.7.11p3 and lcdproc 0.5.9_1. The hooks were tested with simulated processes. Verify boot and shutdown on your appliance.

## Install

Stop any manual lcdproc client first, then LCDd (Ctrl+C in each foreground session). Disable conflicting LCD services before installing. Use a root shell on OPNsense. From an extracted copy of this repository run

```sh
sh install.sh
```

To fetch a fresh copy once the scripts are published, run these commands in a new empty directory on the appliance. For repeatable deployments, use the commit URL below.

```sh
curl -fL https://github.com/chrismarcellino/sophos-xg-230rev2-opnsense-lcd/archive/refs/heads/main.tar.gz -o lcd.tar.gz
tar -xzf lcd.tar.gz --strip-components 1
less install.sh start.sh stop.sh sophos-xg-230rev2.conf
sh install.sh
```

For a commit ID use https://github.com/chrismarcellino/sophos-xg-230rev2-opnsense-lcd/archive/COMMIT_ID.tar.gz instead.

The installer installs lcdproc if needed, backs up a differing configuration beside the destination, installs the hooks and starts the display immediately. Reinstalling replaces these hooks. No reboot is required.

| File | Destination |
| --- | --- |
| sophos-xg-230rev2.conf | /usr/local/etc/sophos-xg-230rev2.conf |
| start.sh | /usr/local/etc/rc.syshook.d/start/90-sophos-lcd |
| stop.sh | /usr/local/etc/rc.syshook.d/stop/10-sophos-lcd |

Keep Foreground=yes. FreeBSD daemon runs both foreground commands in the background and tracks their child PIDs under /var/run/sophos-lcd. The start hook waits up to ten seconds for the local LCDd listener. The stop hook requests a clean exit from the client first, then LCDd, so LCDd can write the configured shutdown message. A power loss cannot trigger this hook.

## Verify

Check the rotation for a full cycle. Then run the stop and start commands separately, watching for the shutdown message between them.

```sh
/usr/local/etc/rc.syshook.d/stop/10-sophos-lcd
/usr/local/etc/rc.syshook.d/start/90-sophos-lcd
sockstat -4 -p 13666
ps axww | grep -E '[L]CDd|[l]cdproc'
```

At the next planned reboot verify that the display returns without a login. Keep this repository with your backups. Custom files and manually installed packages may need reinstalling after a firmware upgrade or configuration restore.

## Troubleshooting

If startup fails, run the stop hook first. Check /dev/cuau1 and try these commands in two separate shells to see diagnostics.

```sh
/usr/local/sbin/LCDd -f -r 5 -s 0 -c /usr/local/etc/sophos-xg-230rev2.conf
```

```sh
/usr/local/bin/lcdproc -f C P M D
```

The server status may appear until a client connects. For normal rotation keep ServerScreen=no. This hardware worked with hd44780, ConnectionType=ezio and Size=16x2. Other hardware revisions may differ.

## Remove

Run the stop hook before deleting the installed files. Restore any previous configuration from its backup if needed. These commands leave the lcdproc package installed.

```sh
/usr/local/etc/rc.syshook.d/stop/10-sophos-lcd
rm /usr/local/etc/rc.syshook.d/start/90-sophos-lcd
rm /usr/local/etc/rc.syshook.d/stop/10-sophos-lcd
rm /usr/local/etc/sophos-xg-230rev2.conf
```

[OPNsense syshook documentation](https://docs.opnsense.org/development/backend/autorun.html)
