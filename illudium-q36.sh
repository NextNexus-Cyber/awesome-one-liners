#!/bin/sh
# illudium-q36.sh - the Illudium Q-36 Explosive Space Modulator deploy script.
# --dry-run is permanently true. It prints the kaboom and touches nothing.
# Usage: sh illudium-q36.sh [--force] [-h]
set -f
DRY_RUN=true  # locked. Marvin insists.

case "$1" in
  -h|--help) sed -n '2,4p' "$0"; exit 0 ;;
  --force)
    echo "Where's the kaboom? There was supposed to be an earth-shattering kaboom!"
    echo "(--force ignored: DRY_RUN=$DRY_RUN)"
    exit 0 ;;
  "") ;;
  *) echo "unknown option: $1 (try -h)" >&2; exit 2 ;;
esac

echo "[Q-36] arming modulator... (dry run)"
echo "[Q-36] checking line of sight to Venus..."
if [ "$DRY_RUN" = true ]; then
  echo "[Q-36] Earth is obstructing my view of Venus. Standing down."
fi
echo "[Q-36] *kaboom*  (simulated. nothing was touched.)"
exit 0
