#!/bin/sh
# Lets the login password open the GNOME keyring everywhere it is typed.
#
# /etc/pam.d/login (and hyprlock, which includes it) already does this. Two
# places do not on a stock Arch install:
#   - greetd: logging in through a greeter leaves the keyring locked.
#   - passwd: changing the password leaves the keyring with the old one, so
#     it never opens by itself again.
# Only adds pam_gnome_keyring.so lines, all "optional": if the keyring fails,
# logging in and changing the password still work.
#
# Must be run with root privileges (asks for sudo itself). Takes a backup of
# each file before touching it.

set -e

BASEDIR=$(cd "$(dirname "$0")/.." && pwd)
STAMP=$(date +%Y%m%d%H%M%S)

for name in greetd passwd; do
    SRC="$BASEDIR/etc/pam.d/$name"
    DST="/etc/pam.d/$name"

    if [ ! -f "$SRC" ]; then
        echo "error: $SRC not found" >&2
        exit 1
    fi
    if [ ! -f "$DST" ]; then
        echo "$DST does not exist (package not installed), skipping"
        continue
    fi
    if diff -q "$SRC" "$DST" >/dev/null 2>&1; then
        echo "$DST already applied"
        continue
    fi

    # anything else in there would be lost
    if [ "$(grep -v pam_gnome_keyring "$SRC")" != "$(grep -v pam_gnome_keyring "$DST")" ]; then
        echo "error: $DST has other changes, not touching it:" >&2
        diff "$DST" "$SRC" >&2 || true
        exit 1
    fi

    echo "backing up $DST -> $DST.bak-$STAMP"
    sudo cp "$DST" "$DST.bak-$STAMP"
    echo "installing $SRC -> $DST"
    sudo install -m 644 -o root -g root "$SRC" "$DST"
done

echo "done. To revert: sudo cp /etc/pam.d/<file>.bak-$STAMP /etc/pam.d/<file>"
