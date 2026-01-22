#!/bin/bash

# Build the app
swift build

# Create a simple app bundle structure
mkdir -p SiriMacApp.app/Contents/MacOS
cp .build/debug/SiriMacApp SiriMacApp.app/Contents/MacOS/

# Create Info.plist
cat > SiriMacApp.app/Contents/Info.plist << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>SiriMacApp</string>
    <key>CFBundleIdentifier</key>
    <string>com.example.sirimacapp</string>
    <key>CFBundleName</key>
    <string>SiriMacApp</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

# Open the app bundle
open SiriMacApp.app 