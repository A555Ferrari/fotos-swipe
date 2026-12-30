#!/bin/zsh
# Builds Fotos-Swipe on this Mac and puts it into Applications. No sudo, no downloads.
#   ./install.sh               build and install
#   ./install.sh --build DIR   only build the app into DIR
set -euo pipefail
cd "$(dirname "$0")"
[[ "$(uname)" == Darwin ]] || { echo "Fotos-Swipe only runs on macOS."; exit 1; }
if ! xcode-select -p >/dev/null 2>&1; then
  echo "Apple's Command Line Tools are missing. Run this, then start install.sh again:"; echo "  xcode-select --install"; exit 1
fi
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
app="$work/Fotos-Swipe.app"; res="$app/Contents/Resources"
mkdir -p "$app/Contents/MacOS" "$res" "$work/i.iconset"
echo "Building ..."
swiftc -O -o "$app/Contents/MacOS/Fotos-Swipe" app/main.swift
swift app/icon.swift "$work/icon.png"
for s in 16 32 128 256 512; do
  sips -z $s $s "$work/icon.png" --out "$work/i.iconset/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) "$work/icon.png" --out "$work/i.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$work/i.iconset" -o "$res/AppIcon.icns"
cp app/Info.plist "$app/Contents/"
cp app/server.py app/library.py app/index.html AGENTS.md "$res/"
codesign --force -s - "$app"
codesign --verify "$app"

if [[ "${1:-}" == --build ]]; then
  mkdir -p "$2"; rm -rf "$2/Fotos-Swipe.app"; cp -R "$app" "$2/"; echo "Built: $2/Fotos-Swipe.app"; exit 0
fi
target=/Applications; [[ -w $target ]] || { target="$HOME/Applications"; mkdir -p "$target"; }
if pgrep -f "Fotos-Swipe.app/Contents/MacOS/Fotos-Swipe" >/dev/null; then echo "Fotos-Swipe is still open. Quit it and run install.sh again."; exit 1; fi
rm -rf "$target/Fotos-Swipe.app"; cp -R "$app" "$target/"
echo "Installed: $target/Fotos-Swipe.app"
echo "On the first start macOS asks for access to your photos. Choose full access."
