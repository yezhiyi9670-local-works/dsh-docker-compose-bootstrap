#!/bin/sh
set -eu
log() { printf '[entrypoint] %s\n' "$*" >&2; }

# Print any diagnostics
dsh --profile web --dump-config >/dev/null || true

# Prepare desktops
# (preparing public /tmp/.X11-unix only in case the user directly runs serve-desktop in container)
# (normally, the default persistent desktop and agent-run desktops use private /tmp)
mkdir -p /tmp/.X11-unix
chmod 1777 /tmp/.X11-unix 2>/dev/null || true
DESKTOP_READY=0
if [ "${DSH_PERSISTENT_DESKTOP:-1}" = "1" ]; then
    /opt/dsh-desktops/persistent-desktop >/tmp/persistent-desktop.log 2>&1 &
    i=0
    while [ "$i" -lt 100 ]; do
        if xdpyinfo -display :73 >/dev/null 2>&1; then DESKTOP_READY=1; break; fi
        i=$((i + 1)); sleep 0.1
    done
fi

# Determine whether pinchtab should use headed mode
if [ "$DESKTOP_READY" = "1" ]; then
    export DISPLAY=:73; PINCHTAB_HEADED=--headed
else
    unset DISPLAY 2>/dev/null || true; PINCHTAB_HEADED=
fi

# Start proxies & pinchtab
socat TCP-LISTEN:3083,fork,reuseaddr TCP4:127.0.0.1:3082 &
( yes | pinchtab server --bind 127.0.0.1 --port 3082 $PINCHTAB_HEADED ) &
socat TCP-LISTEN:3081,fork,reuseaddr TCP4:127.0.0.1:3080 &

# Exec dsh
exec dsh --profile web --host 127.0.0.1 --port 3080 --no-open ${DSH_EXTRA_ARGS:-}
