#!/usr/bin/env python3
"""Prints "battery-name|code" for each connected DualSense: 00 white, Z1 God of War Ragnarok...

The code is characters 5-6 of the serial number, read with factory command (1, 19) through
feature reports 0x80/0x81, like dualshock-tools does. Other commands on 0x80 write to the
controller: never add one here. Codes are cached by MAC, so a pad is asked only once.
"""
import fcntl, glob, json, os, re, time, zlib

CACHE = os.path.join(os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state"), "quickshell-dualsense.json")
PREFIX = "ps-controller-battery-"
SIZE = 64


def ioc(nr):
    return 3 << 30 | SIZE << 16 | ord("H") << 8 | nr  # HIDIOC[SG]FEATURE


def request(bluetooth):
    body = bytes([0x80, 1, 19]).ljust(SIZE - 4, b"\0")
    crc = zlib.crc32(b"\x53" + body) if bluetooth else 0
    return body + crc.to_bytes(4, "little")


def read_code(path, bluetooth, ioctl=fcntl.ioctl):
    fd = os.open(path, os.O_RDWR | os.O_CLOEXEC)
    try:
        ioctl(fd, ioc(6), bytearray(request(bluetooth)))
        for _ in range(8):
            answer = bytearray(SIZE)
            answer[0] = 0x81
            ioctl(fd, ioc(7), answer)
            if answer[1:4] == bytes([1, 19, 2]):
                code = answer[8:10].decode("ascii", "replace")
                return code if re.fullmatch(r"[0-9A-Z]{2}", code) else None
            time.sleep(0.02)
    finally:
        os.close(fd)


def main():
    try:
        with open(CACHE) as f:
            cache = json.load(f)
    except (OSError, ValueError):
        cache = {}
    known = dict(cache)
    for battery in glob.glob(f"/sys/class/power_supply/{PREFIX}*"):
        name = os.path.basename(battery)
        mac = name.removeprefix(PREFIX).lower()
        hid = os.path.realpath(battery + "/device")
        if mac not in cache and re.search(r":054C:(0CE6|0DF2)\.", hid):
            for raw in glob.glob(hid + "/hidraw/hidraw*"):
                try:
                    code = read_code("/dev/" + os.path.basename(raw), "/0005:" in hid)
                except OSError:
                    continue
                if code:
                    cache[mac] = code
        if mac in cache:
            print(f"{name}|{cache[mac]}")
    if cache != known:
        os.makedirs(os.path.dirname(CACHE), exist_ok=True)
        with open(CACHE + ".tmp", "w") as f:
            json.dump(cache, f)
        os.replace(CACHE + ".tmp", CACHE)


if __name__ == "__main__":
    main()
