#!/bin/zsh
# Try it in the browser with free sample photos. Does not touch your photos and installs nothing.
set -euo pipefail
cd "$(dirname "$0")"
export FOTOS_SWIPE_DATA=$(mktemp -d)
cp -R demo/img demo/items.json "$FOTOS_SWIPE_DATA/"
echo "Demo is running. Stop it with Ctrl+C."
/usr/bin/python3 -B app/server.py --browser
