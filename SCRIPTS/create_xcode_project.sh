#!/bin/bash

echo "🔧 Creating Xcode project with Siri capabilities..."

# Create Xcode project
swift package generate-xcodeproj

# Create entitlements file
cat > SiriMacApp.entitlements << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.security.app-sandbox</key>
    <true/>
    <key>com.apple.security.network.client</key>
    <true/>
    <key>com.apple.security.files.user-selected.read-write</key>
    <true/>
    <key>com.apple.security.automation.apple-events</key>
    <true/>
    <key>com.apple.developer.siri</key>
    <true/>
    <key>com.apple.developer.app-intents</key>
    <true/>
</dict>
</plist>
EOF

echo "✅ Xcode project created!"
echo ""
echo "📋 Next steps:"
echo "1. Open SiriMacApp.xcodeproj in Xcode"
echo "2. Select SiriMacApp target"
echo "3. Go to 'Signing & Capabilities'"
echo "4. Add 'Siri' and 'App Intents' capabilities"
echo "5. Build and Run (Cmd+R)"
echo "6. Test: 'Hey Siri, create a task called test task'" 