#!/bin/bash
set -euo pipefail

CALDERA_HOME="/var/lib/caldera"
CALDERA_BIN="$CALDERA_HOME/caldera-music/caldera-music"
CALDERA_AUTH_MARKER="$CALDERA_HOME/.caldera-authenticated"

if [ ! -x "$CALDERA_BIN" ]; then
  echo "Caldera Music is not installed. Run make install first." >&2
  exit 1
fi

caldera_is_initialized() {
  [ -f "$CALDERA_AUTH_MARKER" ]
}

initialize_caldera() {
  if caldera_is_initialized; then
    echo "Caldera Music is already authenticated; skipping login."
  else
    echo "Starting Caldera Music account login..."
    sudo -u caldera env \
      HOME="$CALDERA_HOME" \
      XDG_CONFIG_HOME="$CALDERA_HOME/.config" \
      "$CALDERA_BIN" --login
    sudo -u caldera touch "$CALDERA_AUTH_MARKER"
  fi

  echo "Restarting Caldera Music service..."
  sudo systemctl restart caldera.service
}

initialize_caldera
