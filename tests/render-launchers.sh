#!/usr/bin/env bash
# Generate the launcher scripts on a normal Linux box and check them.
#
# Loads each installer's functions without running main, points HOME and
# PREFIX at a temp dir, and calls the launcher steps for every desktop. Then:
#   - no real command may run while the launchers are written (issues #7, #10:
#     a stray backtick ran termux-x11 and hung the install), and
#   - every generated script must pass bash -n.
#
# Usage: tests/render-launchers.sh   (from the repo root)

# Variables below are read by the sourced installer functions.
# shellcheck disable=SC2034
set -o pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# Commands the launchers call at *run* time. If any of them runs while the
# installer is only *writing* the launcher, that is the bug.
STUBS="$WORK/stubs"
MARK="$WORK/ran-during-generation"
mkdir -p "$STUBS"
for cmd in termux-x11 pulseaudio pactl dbus-daemon dbus-uuidgen \
           dbus-update-activation-environment startxfce4 startlxqt \
           mate-session startplasma-x11 plasmashell proot-distro \
           termux-wake-lock termux-wake-unlock hass; do
    printf '#!/usr/bin/env bash\necho "%s $*" >> "%s"\n' "$cmd" "$MARK" > "$STUBS/$cmd"
    chmod +x "$STUBS/$cmd"
done

# Source a script's definitions only: drop the trailing parse_args/main calls.
load() {
    # shellcheck disable=SC1090
    source <(sed '/^parse_args "\$@"$/,$d' "$1")
}

fail=0
check_generated() {
    local label=$1; shift
    local f
    if [ -s "$MARK" ]; then
        echo "FAIL [$label]: commands ran while writing the launchers:"
        sed 's/^/    /' "$MARK"
        fail=1
        : > "$MARK"
    fi
    for f in "$@"; do
        if [ ! -s "$f" ]; then
            echo "FAIL [$label]: $f was not written"
            fail=1
        elif ! bash -n "$f"; then
            echo "FAIL [$label]: $f has a syntax error"
            fail=1
        fi
    done
}

# ---- Linux desktop launchers, every DE ----
for de in 1 2 3 4; do
    (
        export HOME="$WORK/home-$de" PREFIX="$WORK/prefix" PATH="$STUBS:$PATH"
        mkdir -p "$HOME" "$PREFIX"
        load "$ROOT/termux-linux-setup.sh"
        DE_CHOICE=$de
        case $de in 1) DE_NAME=XFCE4;; 2) DE_NAME=LXQt;; 3) DE_NAME=MATE;; 4) DE_NAME="KDE Plasma";; esac
        GPU_DRIVER=freedreno INSTALL_WINE=yes TOTAL_STEPS=11 CURRENT_STEP=0
        step_launchers > /dev/null
        step_shortcuts > /dev/null
    )
    check_generated "desktop DE=$de" \
        "$WORK/home-$de/start-linux.sh" \
        "$WORK/home-$de/stop-linux.sh" \
        "$WORK/home-$de/.config/linux-gpu.sh"
done

# ---- Home Assistant launchers ----
(
    export HOME="$WORK/home-ha" PREFIX="$WORK/prefix" PATH="$STUBS:$PATH"
    mkdir -p "$HOME" "$PREFIX"
    load "$ROOT/setup-homeassistant.sh"
    TOTAL_STEPS=8 CURRENT_STEP=0
    step_launchers > /dev/null
)
check_generated "home assistant" \
    "$WORK/home-ha/start-homeassistant.sh" \
    "$WORK/home-ha/stop-homeassistant.sh" \
    "$WORK/home-ha/upgrade-homeassistant.sh"

if [ "$fail" -eq 0 ]; then
    echo "render-launchers: OK (4 desktops + Home Assistant)"
fi
exit "$fail"
