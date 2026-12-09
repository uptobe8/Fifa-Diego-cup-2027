#!/usr/bin/env bash
set -euo pipefail
: "${VNC_PASSWORD:?Define VNC_PASSWORD (8 caracteres aleatorios; proteger acceso también mediante HTTPS y autenticación en proxy).}"
if [[ ${#VNC_PASSWORD} -ne 8 ]]; then echo 'VNC_PASSWORD debe contener exactamente 8 caracteres.' >&2; exit 64; fi
umask 077
mkdir -p "$HOME/.vnc"
x11vnc -storepasswd "$VNC_PASSWORD" "$HOME/.vnc/passwd" >/dev/null
unset VNC_PASSWORD
pids=()
cleanup(){ if ((${#pids[@]})); then kill "${pids[@]}" 2>/dev/null || true; fi; }
trap cleanup EXIT
trap 'exit 143' TERM INT
Xvfb :99 -screen 0 1280x720x24 -nolisten tcp -noreset +extension GLX & pids+=("$!")
for i in {1..100}; do if xdpyinfo -display :99 >/dev/null 2>&1; then break; fi; sleep .1; done
xdpyinfo -display :99 >/dev/null
openbox & pids+=("$!")
x11vnc -display :99 -localhost -rfbport 5900 -rfbauth "$HOME/.vnc/passwd" -forever -shared -noxdamage & pids+=("$!")
cd /game
./gameplayfootball & pids+=("$!")
websockify --web /web 0.0.0.0:6080 127.0.0.1:5900 & pids+=("$!")
wait -n "${pids[@]}"
