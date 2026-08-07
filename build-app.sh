#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

swift build -c release

APP="build/Flyby.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

cp ".build/release/Flyby" "$APP/Contents/MacOS/Flyby"
cp Assets/*.usdz Assets/*.png Assets/AppIcon.icns "$APP/Contents/Resources/"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>Flyby</string>
    <key>CFBundleDisplayName</key>
    <string>Flyby</string>
    <key>CFBundleIdentifier</key>
    <string>com.unionst.flyby</string>
    <key>CFBundleExecutable</key>
    <string>Flyby</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.1</string>
    <key>CFBundleVersion</key>
    <string>2</string>
    <key>NSCalendarsFullAccessUsageDescription</key>
    <string>Flyby reads your upcoming events so a plane can announce each meeting a few minutes before it starts.</string>
    <key>LSMinimumSystemVersion</key>
    <string>15.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

if [[ -n "${FLYBY_SIGN_IDENTITY:-}" ]]; then
    codesign --force --options runtime --timestamp --entitlements Assets/Flyby.entitlements --sign "$FLYBY_SIGN_IDENTITY" "$APP"

    if [[ -n "${FLYBY_NOTARY_PROFILE:-}" ]]; then
        ditto -c -k --keepParent "$APP" "build/Flyby-notarize.zip"
        xcrun notarytool submit "build/Flyby-notarize.zip" --keychain-profile "$FLYBY_NOTARY_PROFILE" --wait
        xcrun stapler staple "$APP"
        rm "build/Flyby-notarize.zip"
        ditto -c -k --keepParent "$APP" "build/Flyby.zip"
        echo "Notarized and ready to share: $PWD/build/Flyby.zip"
    fi
else
    codesign --force --entitlements Assets/Flyby.entitlements --sign - "$APP" >/dev/null 2>&1 || true
fi

echo "Built $PWD/$APP"
