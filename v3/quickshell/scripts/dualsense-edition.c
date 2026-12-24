// Prints "battery-name|code" for each connected DualSense: 00 white, Z1 God of War Ragnarok...
//
// The code is characters 5-6 of the serial number, read with factory command (1, 19) through
// feature reports 0x80/0x81, like dualshock-tools does. Other commands on 0x80 write to the
// controller: never add one here. Codes are cached by MAC, so a pad is asked only once.
#define _GNU_SOURCE
#include <ctype.h>
#include <fcntl.h>
#include <glob.h>
#include <limits.h>
#include <linux/hidraw.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#include <unistd.h>

#ifndef ROOT
#define ROOT ""
#endif
#define PREFIX "ps-controller-battery-"
#define SIZE 64
#define MAX_PADS 128

struct entry { char mac[24], code[3]; };
static struct entry cache[MAX_PADS];
static int cached;

static uint32_t crc32(const uint8_t *data, size_t len) {
    uint32_t crc = ~0u;
    while (len--) {
        crc ^= *data++;
        for (int i = 0; i < 8; i++)
            crc = crc >> 1 ^ (0xEDB88320u & -(crc & 1));
    }
    return ~crc;
}

// Bluetooth reports end with a CRC that also covers a 0x53 prefix.
static void build_request(uint8_t out[SIZE], int bluetooth) {
    uint8_t body[SIZE - 3] = { 0x53, 0x80, 1, 19 };
    memset(out, 0, SIZE);
    memcpy(out, body + 1, SIZE - 4);
    if (!bluetooth)
        return;
    uint32_t crc = crc32(body, sizeof body);
    for (int i = 0; i < 4; i++)
        out[SIZE - 4 + i] = crc >> (8 * i);
}

static int valid_code(const char *c) {
    for (int i = 0; i < 2; i++)
        if (!(c[i] >= '0' && c[i] <= '9') && !(c[i] >= 'A' && c[i] <= 'Z'))
            return 0;
    return 1;
}

static int read_code(const char *path, int bluetooth, char code[3]) {
    int found = 0, fd = open(path, O_RDWR | O_CLOEXEC);
    if (fd < 0)
        return 0;
    uint8_t buf[SIZE];
    build_request(buf, bluetooth);
    if (ioctl(fd, HIDIOCSFEATURE(SIZE), buf) >= 0) {
        for (int i = 0; i < 8; i++) {
            memset(buf, 0, SIZE);
            buf[0] = 0x81;
            if (ioctl(fd, HIDIOCGFEATURE(SIZE), buf) < 0)
                break;
            if (buf[1] == 1 && buf[2] == 19 && buf[3] == 2) {
                memcpy(code, buf + 8, 2);
                code[2] = 0;
                found = valid_code(code);
                break;
            }
            usleep(20000);
        }
    }
    close(fd);
    return found;
}

static const char *lookup(const char *mac) {
    for (int i = 0; i < cached; i++)
        if (!strcmp(cache[i].mac, mac))
            return cache[i].code;
    return NULL;
}

static int remember(const char *mac, const char *code) {
    if (cached == MAX_PADS || strlen(mac) >= sizeof cache->mac)
        return 0;
    strcpy(cache[cached].mac, mac);
    strcpy(cache[cached++].code, code);
    return 1;
}

// Flat JSON object of "mac": "code". Anything that does not look like that is skipped.
static void load_cache(const char *path) {
    char text[8192], mac[24], code[3];
    FILE *f = fopen(path, "re");
    if (!f)
        return;
    text[fread(text, 1, sizeof text - 1, f)] = 0;
    fclose(f);
    int used;
    for (char *p = text; (p = strchr(p, '"')); p++) {
        used = 0;
        if (sscanf(p, "\"%23[0-9a-f:]\" : \"%2[0-9A-Z]\"%n", mac, code, &used) == 2 && used && code[1]) {
            if (!lookup(mac))
                remember(mac, code);
            p += used - 1;
        }
    }
}

static void save_cache(const char *path) {
    char tmp[PATH_MAX], dir[PATH_MAX];
    if (snprintf(tmp, sizeof tmp, "%s.tmp", path) >= (int)sizeof tmp)
        return;
    strcpy(dir, path);
    for (char *p = dir + 1; (p = strchr(p, '/')); p++) {
        *p = 0;
        mkdir(dir, 0755);
        *p = '/';
    }
    FILE *f = fopen(tmp, "we");
    if (!f)
        return;
    fputc('{', f);
    for (int i = 0; i < cached; i++)
        fprintf(f, "%s\"%s\": \"%s\"", i ? ", " : "", cache[i].mac, cache[i].code);
    fputc('}', f);
    int failed = ferror(f);
    if (fclose(f) || failed || rename(tmp, path))
        unlink(tmp);
}

int main(void) {
    char path[PATH_MAX - 8], pattern[PATH_MAX + 32], hid[PATH_MAX];
    const char *state = getenv("XDG_STATE_HOME"), *home = getenv("HOME");
    if (state && *state)
        snprintf(path, sizeof path, "%s/quickshell-dualsense.json", state);
    else
        snprintf(path, sizeof path, "%s/.local/state/quickshell-dualsense.json", home ? home : "");
    load_cache(path);

    int changed = 0;
    glob_t pads;
    if (glob(ROOT "/sys/class/power_supply/" PREFIX "*", 0, NULL, &pads))
        return 0;
    for (size_t i = 0; i < pads.gl_pathc; i++) {
        const char *name = strrchr(pads.gl_pathv[i], '/') + 1;
        char mac[24] = "", code[3];
        for (size_t j = 0; j < sizeof mac - 1 && name[j + sizeof PREFIX - 1]; j++)
            mac[j] = tolower((unsigned char)name[j + sizeof PREFIX - 1]);
        snprintf(pattern, sizeof pattern, "%s/device", pads.gl_pathv[i]);
        if (!lookup(mac) && realpath(pattern, hid) && (strstr(hid, ":054C:0CE6.") || strstr(hid, ":054C:0DF2."))) {
            glob_t raws;
            snprintf(pattern, sizeof pattern, "%s/hidraw/hidraw*", hid);
            if (!glob(pattern, 0, NULL, &raws)) {
                for (size_t j = 0; j < raws.gl_pathc && !lookup(mac); j++) {
                    snprintf(pattern, sizeof pattern, ROOT "/dev/%s", strrchr(raws.gl_pathv[j], '/') + 1);
                    if (read_code(pattern, strstr(hid, "/0005:") != NULL, code))
                        changed |= remember(mac, code);
                }
                globfree(&raws);
            }
        }
        if (lookup(mac))
            printf("%s|%s\n", name, lookup(mac));
    }
    globfree(&pads);
    if (changed)
        save_cache(path);
    return 0;
}
