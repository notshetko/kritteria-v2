#!/usr/bin/env bash
# Lanza la ventana de prueba de widgets de Kritteria v2 como una ventana flotante
# normal (no layer-shell) en el workspace 4, sin tocar la shell activa.
set -euo pipefail

CONFIG="${1:-kritteria-v2}"
WORKSPACE="${2:-4}"
TITLE="Kritteria Widgets Test"
LOG="${XDG_CACHE_HOME:-$HOME/.cache}/kritteria-widget-test.log"
CLIENTS_TMP="$(mktemp /tmp/krit_wt_clients.XXXXXX)"
mkdir -p "$(dirname "$LOG")"

info() { # imprime "<address> <floating>"
    hyprctl clients -j > "$CLIENTS_TMP" 2>/dev/null || true
    python3 - "$TITLE" "$CLIENTS_TMP" <<'PY'
import json, sys
title, path = sys.argv[1], sys.argv[2]
try:
    data = json.load(open(path))
except Exception:
    raise SystemExit(0)
for c in data:
    if title in (c.get("title") or ""):
        print(c.get("address", ""), "true" if c.get("floating") else "false")
        break
PY
}

read -r addr floating <<<"$(info)"

if [ -z "${addr:-}" ]; then
    # Regla de ventana (runtime) para que abra ya flotante, con tamaño y en el workspace.
    hyprctl eval "hl.window_rule({ match={ title='^(Kritteria Widgets Test)\$' }, float=true, size={960,560}, workspace=$WORKSPACE })" >/dev/null 2>&1 || true
    KRITTERIA_TEST=1 setsid quickshell -c "$CONFIG" --no-color > "$LOG" 2>&1 < /dev/null &
    disown 2>/dev/null || true
    for _ in $(seq 1 40); do
        sleep 0.25
        read -r addr floating <<<"$(info)"
        [ -n "${addr:-}" ] && break
    done
fi

if [ -z "${addr:-}" ]; then
    echo "No apareció la ventana. Revisa $LOG"
    rm -f "$CLIENTS_TMP"
    exit 1
fi

# Hyprland 0.57 usa dispatchers Lua: hl.dispatch(hl.dsp....).
if [ "$floating" != "true" ]; then
    hyprctl eval "hl.dispatch(hl.dsp.window.float(hl.get_window('address:$addr')))" >/dev/null 2>&1 || true
fi
hyprctl eval "hl.dispatch(hl.dsp.window.move({ window=hl.get_window('address:$addr'), workspace=$WORKSPACE }))" >/dev/null 2>&1 || true

rm -f "$CLIENTS_TMP"
echo "Ventana de prueba lista (address=$addr) flotante en workspace $WORKSPACE."
echo "Log: $LOG"
