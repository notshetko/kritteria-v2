#!/usr/bin/env bash
set -u

old_pid="$(pgrep -f '^qs -c kritteria-v2( |$)' | head -n 1)"
setsid env qsConfig=end4-pC qs -c end4-pC --no-color \
    >/tmp/kritteria-qs.log 2>&1 < /dev/null &
sleep 0.8

if [ -n "$old_pid" ]; then
    kill "$old_pid" 2>/dev/null || true
fi
