#!/bin/bash
set -euo pipefail

CONFIG="$1"
ROLE="$2"
USE_CALDERA=$(jq -r '.snapserver.streams.caldera' "$CONFIG")

if [ "$USE_CALDERA" != "true" ]; then
  exit 0
fi

if [[ "$ROLE" != "server" && "$ROLE" != "both" ]]; then
  exit 0
fi

CALDERA_FIFO="/tmp/calderafifo"
CALDERA_SAMPLE_FORMAT=$(jq -r '.caldera.sample_format' "$CONFIG")
CALDERA_ASOUND_FILE="/etc/kenwood-sound/caldera.asound.conf"
CALDERA_ASOUND_TMP="$CALDERA_ASOUND_FILE.tmp"

if [[ ! "$CALDERA_SAMPLE_FORMAT" =~ ^[0-9]+:(16|24|32):[1-9][0-9]*$ ]]; then
  echo "Invalid Caldera sample format: $CALDERA_SAMPLE_FORMAT" >&2
  exit 1
fi

IFS=':' read -r CALDERA_RATE CALDERA_BITS CALDERA_CHANNELS <<< "$CALDERA_SAMPLE_FORMAT"
case "$CALDERA_BITS" in
  16) CALDERA_FORMAT="S16_LE" ;;
  24) CALDERA_FORMAT="S24_LE" ;;
  32) CALDERA_FORMAT="S32_LE" ;;
esac

if [ -e "$CALDERA_FIFO" ] && [ ! -p "$CALDERA_FIFO" ]; then
  echo "Removing stale non-pipe at $CALDERA_FIFO"
  rm -f "$CALDERA_FIFO"
fi

if [ ! -p "$CALDERA_FIFO" ]; then
  echo "Creating FIFO at $CALDERA_FIFO"
  mkfifo -m 0660 "$CALDERA_FIFO"
fi

chown caldera:audio "$CALDERA_FIFO"
chmod 0660 "$CALDERA_FIFO"

cat > "$CALDERA_ASOUND_TMP" <<EOF
</usr/share/alsa/alsa.conf>

pcm.caldera_fifo {
    type plug
    slave {
        pcm {
            type file
            slave.pcm "null"
            file "$CALDERA_FIFO"
            format "raw"
            perm 0660
        }
        format $CALDERA_FORMAT
        rate $CALDERA_RATE
        channels $CALDERA_CHANNELS
    }
}
EOF

mv "$CALDERA_ASOUND_TMP" "$CALDERA_ASOUND_FILE"
chmod 0644 "$CALDERA_ASOUND_FILE"
echo "Caldera Music FIFO ready at $CALDERA_FIFO"
