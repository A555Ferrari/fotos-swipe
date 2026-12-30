#!/bin/zsh
# Removes the app. With --data also the log, the lists and the previews. Never touches your photos.
set -euo pipefail
if pgrep -f "Fotos-Swipe.app/Contents/MacOS/Fotos-Swipe" >/dev/null; then echo "Fotos-Swipe is still open. Quit it first."; exit 1; fi
rm -rf /Applications/Fotos-Swipe.app "$HOME/Applications/Fotos-Swipe.app"
echo "App removed."
data="$HOME/Library/Application Support/Fotos-Swipe"
if [[ "${1:-}" == --data ]]; then rm -rf "$data"; echo "Log, lists and previews removed."
elif [[ -d "$data" ]]; then echo "Log and lists are still in: $data (remove them with ./uninstall.sh --data)"; fi
