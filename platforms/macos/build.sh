#!/bin/bash
# Builds dist/WordClock.saver (universal arm64 + x86_64). Needs Xcode command line tools; run on a Mac.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$HERE/../.."
OUT="$ROOT/dist/WordClock.saver"
rm -rf "$OUT"; mkdir -p "$OUT/Contents/MacOS" "$OUT/Contents/Resources/web" "$OUT/Contents/Resources/core"

for arch in arm64 x86_64; do
  swiftc -emit-library -module-name WordClock -target "$arch-apple-macos12.0" \
    -framework ScreenSaver -framework WebKit -Xlinker -bundle \
    "$HERE/WordClockView.swift" -o "$OUT/Contents/MacOS/WordClock.$arch"
done
lipo -create "$OUT"/Contents/MacOS/WordClock.* -output "$OUT/Contents/MacOS/WordClock"
rm "$OUT"/Contents/MacOS/WordClock.*

cp "$ROOT/web/index.html" "$OUT/Contents/Resources/web/"
cp "$ROOT/core/wordclock.js" "$OUT/Contents/Resources/core/"
cat >"$OUT/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>WordClock</string>
  <key>CFBundleExecutable</key><string>WordClock</string>
  <key>CFBundleIdentifier</key><string>com.wordclock.saver</string>
  <key>CFBundlePackageType</key><string>BNDL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>NSPrincipalClass</key><string>WordClockView</string>
</dict></plist>
PLIST
codesign --force --sign - "$OUT" 2>/dev/null || true   # ad-hoc; Gatekeeper still asks on first open
echo "Built $OUT. Double-click it to install."
