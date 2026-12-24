#!/usr/bin/env bash
#
# setup.sh -- instalador idempotente del rice v3 (Hyprland + Quickshell).
#
# Se puede correr las veces que haga falta: no pisa nada que ya este bien,
# y todo lo que reemplaza lo deja al lado con sufijo .bak-<fecha>.
#
#   ./setup.sh              instala todo
#   ./setup.sh --dry-run    dice que haria, sin tocar nada
#   ./setup.sh --no-pkg     saltea la instalacion de paquetes (no pide sudo)
#   ./setup.sh --check      solo diagnostico (implica --dry-run)
#
# Lo unico que pide sudo es `pacman`. Si preferis instalar los paquetes a
# mano, corre con --no-pkg y el script te dice cuales faltan.
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"

DRY=0; NO_PKG=0; CHECK=0
for a in "$@"; do
    case "$a" in
        --dry-run) DRY=1 ;;
        --no-pkg)  NO_PKG=1 ;;
        --check)   CHECK=1; DRY=1 ;;
        -h|--help) sed -n '2,20p' "$0" | sed 's/^# \?//'; exit 0 ;;
        *) echo "opcion desconocida: $a (usa --help)" >&2; exit 2 ;;
    esac
done

# --- salida ----------------------------------------------------------------
if [[ -t 1 ]]; then
    C_OK=$'\e[32m'; C_WARN=$'\e[33m'; C_ERR=$'\e[31m'; C_DIM=$'\e[2m'; C_OFF=$'\e[0m'
else
    C_OK=; C_WARN=; C_ERR=; C_DIM=; C_OFF=
fi
ok()   { printf '  %s+%s %s\n'   "$C_OK"   "$C_OFF" "$*"; }
warn() { printf '  %s!%s %s\n'   "$C_WARN" "$C_OFF" "$*"; }
err()  { printf '  %sx%s %s\n'   "$C_ERR"  "$C_OFF" "$*"; }
skip() { printf '  %s=%s %s\n'   "$C_DIM"  "$C_OFF" "$*"; }
head_() { printf '\n%s\n' "== $* =="; }
run()  { if (( DRY )); then printf '  %s$ %s%s\n' "$C_DIM" "$*" "$C_OFF"; else eval "$@"; fi; }

FAILED=0

# --- 1. paquetes -----------------------------------------------------------
# Cada entrada es "binario:paquete". Se chequea el BINARIO (no el paquete)
# porque varios pueden venir de otro origen (AUR, go install, etc.) y en ese
# caso no hay nada que instalar.
PKGS=(
    "Hyprland:hyprland"          "quickshell:quickshell"
    "hyprctl:hyprland"           "hyprpaper:hyprpaper"
    "hyprlock:hyprlock"          "hyprshot:hyprshot"
    "hypridle:hypridle"
    "kitty:kitty"                "rofi:rofi"
    "wofi:wofi"                  "cliphist:cliphist"
    # brightnessctl y NO light: `light` solo existe en AUR, y pacman aborta
    # la transaccion ENTERA si un target no existe -- pedirlo hacia que no
    # se instalara ninguno de los otros paquetes de la misma linea.
    "wl-copy:wl-clipboard"       "brightnessctl:brightnessctl"
    "grim:grim"                  "slurp:slurp"
    "satty:satty"                "btop:btop"
    "nmtui:networkmanager"       "notify-send:libnotify"
    "qsb:qt6-shadertools"        "dolphin:dolphin"
)
# Sin binario propio, se chequean por paquete.
PKGS_BYNAME=( "adwaita-icon-theme" "breeze-icons" "ttf-jetbrains-mono-nerd" )

# Algunos binarios no estan en el PATH aunque su paquete SI este instalado.
# Caso real: qt6-shadertools deja `qsb` en /usr/lib/qt6/bin, que no esta en
# el PATH de nadie -- `command -v qsb` decia "falta" con el paquete puesto.
# Es la misma busqueda que hace quickshell/shaders/bake.sh.
EXTRA_BINDIRS=( /usr/lib/qt6/bin )
have() {
    command -v "$1" >/dev/null 2>&1 && return 0
    local d
    for d in "${EXTRA_BINDIRS[@]}"; do [[ -x "$d/$1" ]] && return 0; done
    return 1
}

head_ "paquetes"
missing=()
for pair in "${PKGS[@]}"; do
    bin="${pair%%:*}"; pkg="${pair##*:}"
    if have "$bin"; then ok "$bin"; else warn "falta $bin (paquete: $pkg)"; missing+=("$pkg"); fi
done
for pkg in "${PKGS_BYNAME[@]}"; do
    if pacman -Qq "$pkg" >/dev/null 2>&1; then ok "$pkg"; else warn "falta $pkg"; missing+=("$pkg"); fi
done

if (( ${#missing[@]} )); then
    uniq_missing=$(printf '%s\n' "${missing[@]}" | sort -u | tr '\n' ' ')
    if (( NO_PKG )); then
        warn "instalalos con: sudo pacman -S --needed $uniq_missing"
    else
        head_ "instalando faltantes"
        run "sudo pacman -S --needed $uniq_missing" || { err "pacman fallo"; FAILED=1; }
    fi
else
    ok "no falta ningun paquete"
fi

# --- 2. enlaces ------------------------------------------------------------
# origen(en el repo) -> destino(en ~/.config)
LINKS=(
    "hypr:hypr"
    "quickshell:quickshell"
    "rofi:rofi"
    "wofi:wofi"
    "code-flags.conf:code-flags.conf"
    "bitwarden-flags.conf:bitwarden-flags.conf"
    "zed:zed"
    "gtk-3.0:gtk-3.0"
    "gtk-4.0:gtk-4.0"
    # Archivo por archivo y NO el directorio: ~/.config/uwsm/default-id lo
    # escribe `uwsm select` y es estado local de cada maquina.
    "uwsm/env:uwsm/env"
    "uwsm/env-hyprland:uwsm/env-hyprland"
    # Idem: ~/.config/systemd/user tiene servicios que no son del repo.
    "systemd/user/gnome-keyring-daemon.service.d/control.conf:systemd/user/gnome-keyring-daemon.service.d/control.conf"
)

head_ "enlaces en $CONFIG"
for pair in "${LINKS[@]}"; do
    src="$REPO/${pair%%:*}"; dst="$CONFIG/${pair##*:}"
    [[ -e "$src" ]] || { skip "${pair%%:*} no existe en el repo, se saltea"; continue; }
    if [[ -L "$dst" && "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]]; then
        ok "${pair##*:} ya apunta al repo"
    else
        if [[ -e "$dst" || -L "$dst" ]]; then
            warn "${pair##*:} existe y NO es del repo -> se guarda como ${pair##*:}.bak-$STAMP"
            run "mv -- '$dst' '$dst.bak-$STAMP'" || { err "no se pudo mover $dst"; FAILED=1; continue; }
        fi
        run "mkdir -p -- '$(dirname "$dst")'"
        run "ln -s -- '$src' '$dst'" && ok "${pair##*:} enlazado"
    fi
done

# El tema de iconos va en ~/.local/share, no en ~/.config.
ICONS="${XDG_DATA_HOME:-$HOME/.local/share}/icons/Brasa"
if [[ "$(readlink -f "$ICONS")" == "$REPO/icons/Brasa" ]]; then
    ok "iconos Brasa ya apuntan al repo"
elif [[ -e "$ICONS" && ! -L "$ICONS" ]]; then
    warn "$ICONS existe y NO es del repo, no se toca"
else
    run "mkdir -p -- '$(dirname "$ICONS")' && ln -sfn -- '$REPO/icons/Brasa' '$ICONS'" && ok "iconos Brasa enlazados"
fi

# --- 3. shaders ------------------------------------------------------------
# Los .qsb van commiteados (la config se carga en runtime, no hay build), asi
# que aca solo se re-hornean si falta alguno o si el .frag es mas nuevo.
# La logica de "esta al dia?" vive en bake.sh (--check) y no duplicada aca:
# es el mismo criterio que usa al compilar, asi que no pueden discrepar.
head_ "shaders"
BAKE="$REPO/quickshell/shaders/bake.sh"
if [[ -x "$BAKE" ]]; then
    if "$BAKE" --check >/dev/null 2>&1; then
        ok "todos los .qsb al dia"
    else
        "$BAKE" --check 2>&1 | grep -- '!' || true
        run "'$BAKE'" && ok "shaders rehorneados"
        (( DRY )) || warn "commitea los .qsb junto con los .frag, y reinicia el shell"
    fi
elif [[ -d "$REPO/quickshell/shaders" ]]; then
    err "falta $BAKE o no es ejecutable (chmod +x)"; FAILED=1
else
    skip "sin directorio de shaders"
fi

# --- programas de la barra -------------------------------------------------
# En C; el binario no se commitea.
head_ "programas de la barra"
BUILD="$REPO/quickshell/scripts/build.sh"
if "$BUILD" --check >/dev/null 2>&1; then
    ok "compilados y al dia"
else
    run "'$BUILD'" && ok "compilados" || { err "no compilaron (falta base-devel?)"; FAILED=1; }
fi

# --- 4. perfil de la maquina ----------------------------------------------
head_ "perfil de maquina"
HOST="$(hostname)"
PROFILE="$REPO/hypr/hyprland-neo/machines/$HOST.json"
if [[ -f "$PROFILE" ]]; then
    ok "$HOST.json encontrado"
else
    warn "no hay machines/$HOST.json -- se usara default.json (Hyprland autodetecta monitores)"
    warn "formato en hypr/hyprland-neo/machines/README.md"
fi

# --- 5. conflictos de servicios -------------------------------------------
# Quickshell ES el daemon de notificaciones: registra org.freedesktop.Notifications
# y solo un proceso puede tener ese nombre. mako es dbus-activatable, asi que
# se lo lleva apenas el shell suelte el nombre (p.ej. al reiniciarlo).
head_ "servicios"
if systemctl --user is-enabled mako >/dev/null 2>&1 || systemctl --user is-active mako >/dev/null 2>&1; then
    warn "mako esta habilitado/activo y pelea por org.freedesktop.Notifications con Quickshell"
    warn "  desactivalo con: systemctl --user disable --now mako"
elif [[ -f /usr/share/dbus-1/services/fr.emersion.mako.service ]]; then
    warn "mako no esta activo pero SI es dbus-activatable: puede robar el nombre si el shell se reinicia"
    warn "  para que no pase nunca: systemctl --user mask mako"
else
    ok "sin conflicto por el nombre de notificaciones"
fi
if ! systemctl is-active bluetooth >/dev/null 2>&1; then
    warn "bluetooth.service inactivo -- el modulo de BT queda vacio y Quickshell loguea un warning de org.bluez"
    warn "  arreglalo con: sudo systemctl enable --now bluetooth"
else
    ok "bluetooth activo"
fi

# --- bloqueo automatico ----------------------------------------------------
# hypridle trae su unidad; la config es hypr/hypridle.conf.
head_ "bloqueo automatico (hypridle)"
if systemctl --user is-enabled hypridle >/dev/null 2>&1; then
    ok "hypridle habilitado"
elif (( CHECK || DRY )); then
    warn "hypridle sin habilitar -- systemctl --user enable --now hypridle"
elif systemctl --user enable --now hypridle >/dev/null 2>&1; then
    ok "hypridle habilitado"
else
    warn "no se pudo habilitar hypridle (falta el paquete?)"
fi

# --- 6. diagnostico de iconos ---------------------------------------------
# Qt6 sin platform theme valido se queda sin tema de iconos y cae a `hicolor`,
# que casi no trae nada: los iconos de la bandeja y del launcher salen rotos.
head_ "tema de iconos (Qt)"
if [[ -f /usr/lib/qt6/plugins/platformthemes/libqgtk3.so ]]; then
    ok "libqgtk3.so presente (QT_QPA_PLATFORMTHEME=gtk3 lo usa; ver hyprland-neo/env)"
else
    err "falta libqgtk3.so -- instala qt6-gtk-platformtheme o los iconos van a fallar"; FAILED=1
fi

head_ "resultado"
if (( CHECK )); then
    echo "  (solo diagnostico)"
elif (( DRY )); then
    echo "  (dry-run: no se cambio nada)"
fi
if (( FAILED )); then
    err "termino con errores -- revisa las lineas con 'x'"; exit 1
fi
ok "listo"
echo
echo "  Si cambiaron variables de entorno (hyprland-neo/env), hace falta"
echo "  volver a entrar a la sesion: hl.env solo aplica a procesos nuevos."
