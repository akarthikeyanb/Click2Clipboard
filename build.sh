#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
APP="$ROOT/Click2Clipboard.app"
BIN="$APP/Contents/MacOS"
SDK="$(xcrun --sdk macosx --show-sdk-path)"
ARCH="$(uname -m)"

rm -rf "$APP" "$ROOT/LineClipboard.app"
mkdir -p "$BIN" "$APP/Contents/Resources"

cp "$ROOT/Info.plist" "$APP/Contents/Info.plist"
cp "$ROOT/sample-snippets.txt" "$APP/Contents/Resources/sample-snippets.txt"

swiftc \
  -parse-as-library \
  -O \
  -target "${ARCH}-apple-macosx14.0" \
  -sdk "$SDK" \
  -o "$BIN/Click2Clipboard" \
  "$ROOT/Sources/App.swift" \
  "$ROOT/Sources/SnippetStore.swift" \
  "$ROOT/Sources/ContentView.swift"

chmod +x "$BIN/Click2Clipboard"
/usr/bin/codesign --force --sign - "$APP" >/dev/null 2>&1 || true

echo "Built $APP"
echo "Open with: open \"$APP\""
