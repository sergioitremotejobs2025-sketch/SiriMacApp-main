#!/bin/bash

set -euo pipefail

APP_NAME="SiriMacApp"
APP_ID="com.sergioabad.SiriMacApp"
ARCH=$(uname -m)
BUILD_DIR=".build/${ARCH}-apple-macosx/debug"
APP_BUNDLE="${APP_NAME}.app"
EXECUTABLE_PATH="${APP_BUNDLE}/Contents/MacOS/${APP_NAME}"
PLIST_SRC="Sources/${APP_NAME}/Info.plist"
PLIST_DST="${APP_BUNDLE}/Contents/Info.plist"
ENTITLEMENTS_FILE="SiriMacApp.entitlements"

echo "🧱 Building ${APP_NAME}..."
swift build

echo "📦 Assembling app bundle..."
echo "🔍 Looking for executable in ${BUILD_DIR}..."
if [[ ! -f "${BUILD_DIR}/${APP_NAME}" ]]; then
  echo "❌ Executable not found at ${BUILD_DIR}/${APP_NAME}"
  echo "🔍 Searching for executable..."
  EXECUTABLE=$(find .build -name "${APP_NAME}" -type f ! -path "*.dSYM/*" | head -1)
  if [[ -n "${EXECUTABLE}" ]]; then
    echo "✅ Found executable at: ${EXECUTABLE}"
    BUILD_DIR=$(dirname "${EXECUTABLE}")
  else
    echo "❌ Executable not found. Build may have failed."
    exit 1
  fi
fi

rm -rf "${APP_BUNDLE}"
mkdir -p "${APP_BUNDLE}/Contents/MacOS"
cp "${BUILD_DIR}/${APP_NAME}" "${EXECUTABLE_PATH}"
echo "✅ Copied executable from ${BUILD_DIR}/${APP_NAME}"

if [[ -f "${PLIST_SRC}" ]]; then
  echo "🧾 Using project Info.plist"
  mkdir -p "${APP_BUNDLE}/Contents"
  cp "${PLIST_SRC}" "${PLIST_DST}"
else
  echo "⚠️ Sources Info.plist not found at ${PLIST_SRC}; using minimal placeholder"
  cat > "${PLIST_DST}" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key>
  <string>${APP_NAME}</string>
  <key>CFBundleIdentifier</key>
  <string>${APP_ID}</string>
  <key>CFBundleName</key>
  <string>${APP_NAME}</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>LSMinimumSystemVersion</key>
  <string>13.0</string>
</dict>
</plist>
EOF
fi

echo "🔏 Signing app with entitlements..."
if [[ -f "${ENTITLEMENTS_FILE}" ]]; then
  codesign --force --sign - --entitlements "${ENTITLEMENTS_FILE}" --timestamp=none "${APP_BUNDLE}"
else
  echo "⚠️ Entitlements file not found at ${ENTITLEMENTS_FILE}; signing without entitlements (Shortcuts may not detect App Intents)"
  codesign --force --sign - --timestamp=none "${APP_BUNDLE}"
fi

echo "🔍 Verifying embedded entitlements..."
codesign -d --entitlements :- "${APP_BUNDLE}" || true

echo "🚀 Opening app..."
open "${APP_BUNDLE}"

echo "✅ Done. If Shortcuts still doesn't show the app, open the Shortcuts app, go to Settings → Advanced → Enable "Allow Running Scripts" (if applicable) and try searching for the app again. You may also need to quit and relaunch Shortcuts."




