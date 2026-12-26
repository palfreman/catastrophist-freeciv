#!/bin/bash
# Build and play the Catastrophist mod of Freeciv.
#
#   ./catastrophist.sh deps     print the apt command that installs build dependencies
#   ./catastrophist.sh build    configure, compile and install (re-run after each git pull)
#   ./catastrophist.sh play     start a NEW game: a fresh server and the GTK client
#   ./catastrophist.sh continue resume the most recent saved game
#   ./catastrophist.sh server   start only the server (connect a client yourself)
#   ./catastrophist.sh all      build, then play
#
# Settings (environment variables):
#   PREFIX      where to install          (default: $HOME/freeciv-catastrophist)
#   BUILD_DIR   meson build directory     (default: $HOME/freeciv-catastrophist-build)
#   MAP_K       map size in thousands of tiles (default: 8)
#   PLAYER      your player name          (default: $USER)
#   PORT        server port               (default: 5556)

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="${PREFIX:-$HOME/freeciv-catastrophist}"
BUILD_DIR="${BUILD_DIR:-$HOME/freeciv-catastrophist-build}"
MAP_K="${MAP_K:-8}"
PLAYER="${PLAYER:-${USER:-player}}"
PORT="${PORT:-5556}"
# The server exits by itself after this many seconds with nobody connected.
IDLE_QUIT="${IDLE_QUIT:-120}"

# The ruleset is read straight from the source tree, so edits to it need no
# rebuild; everything else (tilesets, flags, ...) comes from the install.
setup_env() {
  local libdir
  libdir="$(find "$PREFIX/lib" -name 'libfreeciv.so' -printf '%h' -quit 2>/dev/null || true)"
  export PATH="$PREFIX/bin:$PATH"
  export LD_LIBRARY_PATH="${libdir:+$libdir:}${LD_LIBRARY_PATH:-}"
  export FREECIV_DATA_PATH="$REPO/data:$PREFIX/share/freeciv"
}

cmd_deps() {
  echo "Run this (Debian/Ubuntu) to install what the build needs:"
  echo
  echo "  sudo apt install build-essential meson ninja-build pkg-config gettext python3 \\"
  echo "    libcurl4-openssl-dev zlib1g-dev liblzma-dev libzstd-dev libbz2-dev \\"
  echo "    libsqlite3-dev libreadline-dev libicu-dev libgtk-3-dev \\"
  echo "    libsdl2-mixer-dev"
  echo
  echo "(libsdl2-mixer-dev is only for sound; without it the game is built silent.)"
}

cmd_build() {
  for tool in gcc meson ninja pkg-config; do
    command -v "$tool" >/dev/null || { echo "Missing $tool. Run: $0 deps"; exit 1; }
  done
  # Sound needs SDL2_mixer; without it the game is built silent.
  local audio=none
  if pkg-config --exists SDL2_mixer; then
    audio=sdl2
    echo "Sound: on"
  else
    echo "Sound: off (for sound, install libsdl2-mixer-dev and build again)"
  fi
  if [ ! -d "$BUILD_DIR" ]; then
    meson setup "$BUILD_DIR" "$REPO" \
      -Dclients=gtk3.22 -Dfcmp=gtk3 -Dtools=manual,ruleup -Daudio="$audio" \
      --prefix="$PREFIX"
  elif ! meson introspect --buildoptions "$BUILD_DIR" \
         | python3 -c 'import json, sys
sys.exit(not any(o["name"] == "audio" and o["value"] == sys.argv[1]
                 for o in json.load(sys.stdin)))' "$audio"; then
    # SDL2_mixer was installed or removed since the last build.
    meson configure "$BUILD_DIR" -Daudio="$audio"
  fi
  ninja -C "$BUILD_DIR" install
  echo "Built and installed to $PREFIX"
}

# Server startup script: catastrophist rules, nobody but humans before the Flood.
write_server_script() {
  local file="$1"
  cat > "$file" <<EOF
rulesetdir catastrophist
set aifill 0
set minplayers 1
set mapsize FULLSIZE
set size $MAP_K
set startunits c
set timeout 0
EOF
}

start_server() {
  setup_env
  command -v freeciv-server >/dev/null || { echo "Not built yet. Run: $0 build"; exit 1; }
  local script
  script="$(mktemp /tmp/catastrophist-XXXXXX.serv)"
  write_server_script "$script"
  mkdir -p "$HOME/.freeciv/saves"
  freeciv-server -p "$PORT" -r "$script" -s "$HOME/.freeciv/saves"
}

cmd_server() {
  start_server
}

PIDFILE="$HOME/.freeciv/catastrophist-server.pid"

# A server left over from an earlier run would hand you its old game.
stop_old_server() {
  if [ -f "$PIDFILE" ]; then
    local old
    old="$(cat "$PIDFILE")"
    if [ -n "$old" ] && [ "$(ps -p "$old" -o comm= 2>/dev/null)" = "freeciv-server" ]; then
      echo "Stopping the previous server (pid $old)."
      kill "$old" 2>/dev/null || true
      sleep 1
    fi
    rm -f "$PIDFILE"
  fi
  # Servers from earlier versions of this script left no pid file: find them
  # by their command line (this script always starts them with "-p <port> -r").
  local stale
  stale="$(pgrep -f "freeciv-server -p $PORT " || true)"
  if [ -n "$stale" ]; then
    echo "Stopping a leftover server on port $PORT (pid $(echo $stale))."
    kill $stale 2>/dev/null || true
    sleep 1
  fi
  if (ss -ltn 2>/dev/null || true) | grep -q ":$PORT "; then
    echo "Port $PORT is still in use by another program. Set PORT=<other> or stop it."
    exit 1
  fi
}

# launch new|continue
launch() {
  local mode="$1" script save
  setup_env
  command -v freeciv-gtk3.22 >/dev/null || { echo "Not built yet. Run: $0 build"; exit 1; }
  mkdir -p "$HOME/.freeciv/saves"
  stop_old_server
  if [ "$mode" = "continue" ]; then
    save="$(ls -t "$HOME/.freeciv/saves"/*.sav* 2>/dev/null | head -1 || true)"
    [ -n "$save" ] || { echo "No saved game found in ~/.freeciv/saves"; exit 1; }
    echo "Resuming $save"
    freeciv-server -p "$PORT" -e -q "$IDLE_QUIT" -f "$save" -s "$HOME/.freeciv/saves" \
      < /dev/null > "$HOME/.freeciv/catastrophist-server.log" 2>&1 &
  else
    script="$(mktemp /tmp/catastrophist-XXXXXX.serv)"
    write_server_script "$script"
    freeciv-server -p "$PORT" -e -q "$IDLE_QUIT" -r "$script" -s "$HOME/.freeciv/saves" \
      < /dev/null > "$HOME/.freeciv/catastrophist-server.log" 2>&1 &
  fi
  # SERVER_PID is deliberately global: the trap runs after this function has
  # returned, when a local variable would be gone.
  SERVER_PID=$!
  echo "$SERVER_PID" > "$PIDFILE"
  # Stop the server however this script ends: normal exit, Ctrl-C, closed
  # terminal or kill.
  trap 'kill "$SERVER_PID" 2>/dev/null || true; rm -f "$PIDFILE"' EXIT
  trap 'exit 130' INT HUP TERM
  sleep 2
  echo "Server running (log: ~/.freeciv/catastrophist-server.log). Starting client as $PLAYER."
  [ "$mode" = "new" ] && echo "In the client, press Start Game when ready."
  freeciv-gtk3.22 -a -n "$PLAYER" -s localhost -p "$PORT" || true
  # The client has gone: stop the server now rather than waiting for the trap.
  kill "$SERVER_PID" 2>/dev/null || true
  rm -f "$PIDFILE"
}

cmd_play() {
  launch new
}

cmd_continue() {
  launch continue
}

case "${1:-}" in
  deps)   cmd_deps ;;
  build)  cmd_build ;;
  play)   cmd_play ;;
  continue) cmd_continue ;;
  server) cmd_server ;;
  all)    cmd_build; cmd_play ;;
  *)      sed -n '2,16p' "$0"; exit 1 ;;
esac
