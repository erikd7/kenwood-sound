#!/bin/bash
set -euo pipefail

CALDERA_HOME="/var/lib/caldera"
CALDERA_BIN="$CALDERA_HOME/caldera-music/caldera-music"

if [ ! -x "$CALDERA_BIN" ]; then
  echo "Caldera Music is not installed. Run make install first." >&2
  exit 1
fi

echo "Starting Caldera Music account login..."
sudo -u caldera env \
  HOME="$CALDERA_HOME" \
  XDG_CONFIG_HOME="$CALDERA_HOME/.config" \
  "$CALDERA_BIN" --login

echo "Restarting Caldera Music service..."
sudo systemctl restart caldera.service
