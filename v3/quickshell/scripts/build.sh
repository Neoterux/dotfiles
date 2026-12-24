#!/bin/sh
# Compiles the bar's helpers. `--check` only says whether they are up to date.
set -e
cd "$(dirname "$0")"
for src in *.c; do
    bin="${src%.c}"
    [ "$bin" -nt "$src" ] && continue
    if [ "$1" = "--check" ]; then
        echo "! $bin is missing or older than $src"
        exit 1
    fi
    ${CC:-cc} -O2 -Wall -Wextra -s -o "$bin" "$src"
    echo "built $bin"
done
