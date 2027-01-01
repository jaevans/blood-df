#!/bin/sh
# Builds "build/Disk Viewer.app". Needs only Blood and the tools that ship with macOS.
set -eu
cd "$(dirname "$0")/.."
app="build/Disk Viewer.app"
set_dir=build/icon.iconset
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$set_dir"

for pt in 16 32 128 256 512; do
  sips -s format png -z "$pt" "$pt" assets/icon.svg --out "$set_dir/icon_${pt}x${pt}.png" >/dev/null
  sips -s format png -z $((pt * 2)) $((pt * 2)) assets/icon.svg --out "$set_dir/icon_${pt}x${pt}@2x.png" >/dev/null
done
iconutil -c icns "$set_dir" -o "$app/Contents/Resources/icon.icns"

blood build -o "$app/Contents/MacOS/dfviewer"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Disk Viewer</string>
  <key>CFBundleIdentifier</key><string>local.dfviewer</string>
  <key>CFBundleExecutable</key><string>dfviewer</string>
  <key>CFBundleIconFile</key><string>icon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$app"
echo "built $app"
