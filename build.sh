#!/usr/bin/env bash
set -euo pipefail

APP_NAME="MenuLauncher"
APP_VERSION="2.0.0"
BUILD_NUMBER="2"
APP_BUNDLE="${APP_NAME}.app"
CONTENTS_DIR="${APP_BUNDLE}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"
MODE="${1:-universal}" # "universal" (default), "native", "arm64", or "x86_64"

echo "Building ${APP_NAME} (${MODE})..."

rm -rf "${APP_BUNDLE}"
mkdir -p "${MACOS_DIR}" "${RESOURCES_DIR}"

if [ -d "Resources" ]; then
    cp -R Resources/* "${RESOURCES_DIR}/"
fi

SOURCE_FILES=(
    Sources/Models.swift
    Sources/Localization.swift
    Sources/Translations.swift
    Sources/Alerts.swift
    Sources/LoginItemManager.swift
    Sources/LauncherStore.swift
    Sources/BackupManager.swift
    Sources/LinkItemSheet.swift
    Sources/AboutView.swift
    Sources/SettingsView.swift
    Sources/AppDelegate.swift
    Sources/main.swift
)

FRAMEWORKS=(
    -framework AppKit
    -framework SwiftUI
    -framework UniformTypeIdentifiers
    -framework ServiceManagement
)

case "${MODE}" in
    "universal")
        TMP_DIR=$(mktemp -d)
        trap 'rm -rf "${TMP_DIR}"' EXIT

        echo "  -> Compiling for Apple Silicon (arm64)..."
        swiftc -O -target arm64-apple-macos13.0 "${FRAMEWORKS[@]}" "${SOURCE_FILES[@]}" -o "${TMP_DIR}/${APP_NAME}_arm64"

        echo "  -> Compiling for Intel (x86_64)..."
        swiftc -O -target x86_64-apple-macos13.0 "${FRAMEWORKS[@]}" "${SOURCE_FILES[@]}" -o "${TMP_DIR}/${APP_NAME}_x86_64"

        echo "  -> Creating Universal Binary (arm64 + x86_64)..."
        lipo -create "${TMP_DIR}/${APP_NAME}_arm64" "${TMP_DIR}/${APP_NAME}_x86_64" -output "${MACOS_DIR}/${APP_NAME}"
        ;;
    "arm64")
        echo "  -> Compiling for Apple Silicon (arm64)..."
        swiftc -O -target arm64-apple-macos13.0 "${FRAMEWORKS[@]}" "${SOURCE_FILES[@]}" -o "${MACOS_DIR}/${APP_NAME}"
        ;;
    "x86_64")
        echo "  -> Compiling for Intel (x86_64)..."
        swiftc -O -target x86_64-apple-macos13.0 "${FRAMEWORKS[@]}" "${SOURCE_FILES[@]}" -o "${MACOS_DIR}/${APP_NAME}"
        ;;
    *)
        echo "  -> Compiling for native host architecture..."
        swiftc -O "${FRAMEWORKS[@]}" "${SOURCE_FILES[@]}" -o "${MACOS_DIR}/${APP_NAME}"
        ;;
esac

cat > "${CONTENTS_DIR}/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>de.sumaberlin.menulauncher</string>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundleDisplayName</key>
    <string>MenuLauncher</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${APP_VERSION}</string>
    <key>CFBundleVersion</key>
    <string>${BUILD_NUMBER}</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>© 2026 SUMA Berlin • Utku Ünal</string>
</dict>
</plist>
EOF

codesign --force --deep --sign - "${APP_BUNDLE}"

echo "✅ ${APP_BUNDLE} (${MODE}) built successfully!"
