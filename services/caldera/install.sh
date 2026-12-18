#!/bin/bash
set -euo pipefail

CONFIG="/etc/kenwood-sound/device.json"
if [ -f "$CONFIG" ]; then
  USE_CALDERA=$(jq -r '.snapserver.streams.caldera // false' "$CONFIG")
  if [ "$USE_CALDERA" != "true" ]; then
    echo "Caldera Music is disabled, skipping installation..."
    exit 0
  fi
fi

ARCH="${1:-$(uname -m)}"
case "$ARCH" in
  aarch64) CALDERA_ARCH="aarch64" ;;
  armv7l|armhf) CALDERA_ARCH="armv7" ;;
  x86_64) CALDERA_ARCH="x86_64" ;;
  *)
    echo "Unsupported Caldera Music architecture: $ARCH" >&2
    exit 1
    ;;
esac

CALDERA_HOME="/var/lib/caldera"
INSTALL_DIR="$CALDERA_HOME/caldera-music"
VERSION_FILE="$INSTALL_DIR/.version"
LATEST_URL="https://releases.caldera.homes/music/headless/latest/latest.json"

if ! id caldera >/dev/null 2>&1; then
  sudo useradd --system --create-home --home-dir "$CALDERA_HOME" \
    --shell /usr/sbin/nologin caldera
fi
sudo usermod -aG audio caldera
sudo mkdir -p "$INSTALL_DIR"

LATEST_VERSION=$(curl -fsSL "$LATEST_URL" | jq -er '.version')
if [[ ! "$LATEST_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+([.-][A-Za-z0-9.-]+)?$ ]]; then
  echo "Invalid Caldera Music version from release metadata: $LATEST_VERSION" >&2
  exit 1
fi

if [ -f "$VERSION_FILE" ] && [ "$(cat "$VERSION_FILE")" = "$LATEST_VERSION" ]; then
  echo "Caldera Music $LATEST_VERSION is already installed."
else
  ARCHIVE="caldera-music-$LATEST_VERSION-linux-$CALDERA_ARCH.tar.gz"
  DOWNLOAD_URL="https://releases.caldera.homes/music/headless/v$LATEST_VERSION/$ARCHIVE"
  TMPDIR=$(mktemp -d)
  trap 'rm -rf "$TMPDIR"' EXIT

  echo "Installing Caldera Music $LATEST_VERSION for $CALDERA_ARCH..."
  curl -fsSL "$DOWNLOAD_URL" -o "$TMPDIR/$ARCHIVE"
  mkdir "$TMPDIR/unpacked"
  tar -xzf "$TMPDIR/$ARCHIVE" -C "$TMPDIR/unpacked"
  if [ ! -x "$TMPDIR/unpacked/caldera-music" ]; then
    echo "Caldera Music archive is missing its executable." >&2
    exit 1
  fi

  sudo cp -a "$TMPDIR/unpacked/." "$INSTALL_DIR/"
  printf '%s\n' "$LATEST_VERSION" | sudo tee "$VERSION_FILE" >/dev/null
fi

sudo chown -R caldera:caldera "$CALDERA_HOME"
echo "Caldera Music installed successfully."
