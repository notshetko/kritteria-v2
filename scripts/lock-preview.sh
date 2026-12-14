#!/usr/bin/env bash
# Abre el preview del lockscreen como ventana flotante y captura una imagen.
set -euo pipefail

CONFIG="${1:-kritteria-v2}"
TITLE="Kritteria Lock Preview"
OUT="${2:-/tmp/kritteria-lock-preview.png}"
LOG="${XDG_CACHE_HOME:-$HOME/.cache}/kritteria-lock-preview.log"
W=1280
H=800
CLIENTS_TMP="$(mktemp /tmp/krit_lock_clients.XXXXXX)"
mkdir -p "$(dirname "$LOG")"

addr=""

if ! quickshell list --all 2>/dev/null | grep -q "kritteria-v2/shell.qml"; then
    hyprctl eval "hl.window_rule({ match={ title='^(${TITLE})\$' }, float=true, size={$W,$H} })" >/dev/null 2>&1 || true
    KRITTERIA_TEST=lock setsid quickshell -c "$CONFIG" --no-color > "$LOG" 2>&1 < /dev/null &
    disown 2>/dev/null || true
fi

for _ in $(seq 1 60); do
    sleep 0.25
    hyprctl clients -j > "$CLIENTS_TMP" 2>/dev/null || true
    read -r addr geom <<<"$(python3 - "$TITLE" "$CLIENTS_TMP" <<'PY'
import json, sys
title, path = sys.argv[1], sys.argv[2]
try:
    data = json.load(open(path))
except Exception:
    raise SystemExit(0)
for c in data:
    if title in (c.get("title") or ""):
        x, y = c.get("at", [0, 0])
        w, h = c.get("size", [0, 0])
        print(c.get("address", ""), f"{x},{y} {w}x{h}")
        break
PY
)"
    [ -n "${addr:-}" ] && break
done

if [ -z "${addr:-}" ]; then
    echo "No apareció la ventana de preview. Revisa $LOG"
    rm -f "$CLIENTS_TMP"
    exit 1
fi

sleep 0.6
grim -g "$geom" "$OUT" 2>/dev/null || grim "$OUT" 2>/dev/null || true
rm -f "$CLIENTS_TMP"
echo "Preview: $OUT"
echo "Ventana: $addr ($geom)"
echo "Log: $LOG"
