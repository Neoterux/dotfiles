#!/bin/sh
# Installs etc/nohang/nohang.conf, which stops nohang from picking the
# compositor and session plumbing (Hyprland, seatd, login, uwsm's
# systemctl --wait, dbus, pipewire...) as OOM victims.
#
# Root cause: once the real memory hogs are gone, every tiny process has the
# same oom_score (~666), so nohang keeps going down the list. On 2026-10-16 it
# killed seatd (Hyprland lost input + DRM and flooded its log into /run/user
# until that tmpfs filled) and then login, which ended the whole session.
#
# Must be run with root privileges (asks for sudo itself). Takes a backup
# of the current file before touching anything.

set -e

BASEDIR=$(cd "$(dirname "$0")/.." && pwd)
SRC="$BASEDIR/etc/nohang/nohang.conf"
DST="/etc/nohang/nohang.conf"

if [ ! -f "$SRC" ]; then
    echo "error: $SRC not found" >&2
    exit 1
fi

if diff -q "$SRC" "$DST" >/dev/null 2>&1; then
    echo "already applied, nothing to do"
    exit 0
fi

BACKUP="${DST}.bak-$(date +%Y%m%d%H%M%S)"
echo "backing up $DST -> $BACKUP"
sudo cp "$DST" "$BACKUP"

echo "installing $SRC -> $DST"
sudo install -m 644 -o root -g root "$SRC" "$DST"

echo "restarting nohang"
sudo systemctl restart nohang.service

echo "done. to revert: sudo cp $BACKUP $DST && sudo systemctl restart nohang"
