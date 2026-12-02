#!/bin/sh
set -eu
log() { printf '[entrypoint] %s\n' "$*" >&2; }

dsh --profile web --dump-config >/dev/null || true

DESKTOP_READY=0
if [ "${DSH_PERSISTENT_DESKTOP:-1}" = "1" ]; then
    /usr/local/bin/persistent-desktop >/tmp/persistent-desktop.log 2>&1 &
    i=0
    while [ "$i" -lt 100 ]; do
        if xdpyinfo -display :73 >/dev/null 2>&1; then DESKTOP_READY=1; break; fi
        i=$((i + 1)); sleep 0.1
    done
fi

if [ "$DESKTOP_READY" = "1" ]; then
    export DISPLAY=:73; PINCHTAB_HEADED=--headed
else
    unset DISPLAY 2>/dev/null || true; PINCHTAB_HEADED=
fi

socat TCP-LISTEN:3083,fork,reuseaddr TCP4:127.0.0.1:3082 &
( yes | pinchtab server --bind 127.0.0.1 --port 3082 $PINCHTAB_HEADED ) &
socat TCP-LISTEN:3081,fork,reuseaddr TCP4:127.0.0.1:3080 &

exec dsh --profile web --host 127.0.0.1 --port 3080 --no-open ${DSH_EXTRA_ARGS:-}
