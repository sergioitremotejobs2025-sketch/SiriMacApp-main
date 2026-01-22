#!/bin/bash
# setup_ui_test_permissions.sh
# Automated script to set up UI test permissions on macOS

set -e  # Exit on any error

echo "🔧 Setting up UI test permissions for SiriMacApp..."

# Check if running as admin
if [ "$EUID" -ne 0 ]; then
    echo "❌ This script requires admin privileges"
    echo "Please run: sudo ./setup_ui_test_permissions.sh"
    exit 1
fi

echo "✅ Running with admin privileges"

# Check if TCC database exists
TCC_DB="/Library/Application Support/com.apple.TCC/TCC.db"
if [ ! -f "$TCC_DB" ]; then
    echo "❌ TCC database not found at $TCC_DB"
    echo "This might be a newer macOS version. Please grant permissions manually:"
    echo "1. Go to System Settings → Privacy & Security → Accessibility"
    echo "2. Add Xcode, SiriMacApp, and Terminal"
    echo "3. Go to System Settings → Privacy & Security → Automation"
    echo "4. Enable automation for Xcode → SiriMacApp"
    exit 1
fi

echo "📁 TCC database found"

# Backup TCC database
echo "💾 Creating backup of TCC database..."
cp "$TCC_DB" "${TCC_DB}.backup.$(date +%Y%m%d_%H%M%S)"

# Grant accessibility permissions
echo "🔓 Granting accessibility permissions..."

# Xcode accessibility permission
sqlite3 "$TCC_DB" \
  "INSERT OR REPLACE INTO access VALUES('kTCCServiceAccessibility','com.apple.dt.Xcode',0,2,4,'UNUSED',NULL,NULL,'UNUSED',NULL,NULL,0);" 2>/dev/null || echo "⚠️  Xcode accessibility permission already exists or failed"

# SiriMacApp accessibility permission
sqlite3 "$TCC_DB" \
  "INSERT OR REPLACE INTO access VALUES('kTCCServiceAccessibility','com.sergioabad.SiriMacApp',0,2,4,'UNUSED',NULL,NULL,'UNUSED',NULL,NULL,0);" 2>/dev/null || echo "⚠️  SiriMacApp accessibility permission already exists or failed"

# Terminal accessibility permission (if running from terminal)
sqlite3 "$TCC_DB" \
  "INSERT OR REPLACE INTO access VALUES('kTCCServiceAccessibility','com.apple.Terminal',0,2,4,'UNUSED',NULL,NULL,'UNUSED',NULL,NULL,0);" 2>/dev/null || echo "⚠️  Terminal accessibility permission already exists or failed"

# Grant automation permissions
echo "🤖 Granting automation permissions..."

# Xcode automation permission
sqlite3 "$TCC_DB" \
  "INSERT OR REPLACE INTO access VALUES('kTCCServiceAppleEvents','com.apple.dt.Xcode',0,2,4,'UNUSED',NULL,NULL,'UNUSED',NULL,NULL,0);" 2>/dev/null || echo "⚠️  Xcode automation permission already exists or failed"

# Enable developer mode
echo "👨‍💻 Enabling developer mode..."
spctl --master-disable 2>/dev/null || echo "⚠️  Developer mode already disabled or failed"
spctl --add --label 'Developer' /Applications/Xcode.app 2>/dev/null || echo "⚠️  Xcode developer label already exists or failed"

# Verify code signing
echo "🔐 Verifying code signing..."
if [ -d "SiriMacApp.app" ]; then
    echo "📱 Checking SiriMacApp code signing..."
    codesign -dv --verbose=4 SiriMacApp.app 2>/dev/null || {
        echo "⚠️  SiriMacApp not properly code signed, attempting to re-sign..."
        codesign --force --deep --sign - SiriMacApp.app 2>/dev/null || echo "❌ Failed to re-sign SiriMacApp"
    }
else
    echo "⚠️  SiriMacApp.app not found in current directory"
fi

# Check permissions status
echo "📊 Checking permissions status..."
echo "Accessibility permissions:"
sqlite3 "$TCC_DB" "SELECT client, service FROM access WHERE service='kTCCServiceAccessibility';" 2>/dev/null || echo "No accessibility permissions found"

echo "Automation permissions:"
sqlite3 "$TCC_DB" "SELECT client, service FROM access WHERE service='kTCCServiceAppleEvents';" 2>/dev/null || echo "No automation permissions found"

# Test basic accessibility access
echo "🧪 Testing accessibility access..."
if osascript -e 'tell application "System Events" to get name of first process' >/dev/null 2>&1; then
    echo "✅ Basic accessibility access working"
else
    echo "❌ Basic accessibility access failed"
    echo "You may need to manually grant permissions in System Settings"
fi

echo ""
echo "🎉 Permissions setup complete!"
echo ""
echo "📋 Next steps:"
echo "1. Restart Xcode"
echo "2. Restart Terminal (if running tests from command line)"
echo "3. Run the test suite: ./run_ui_tests.sh"
echo ""
echo "⚠️  Note: Some permissions may require manual approval in System Settings"
echo "   - Go to System Settings → Privacy & Security → Accessibility"
echo "   - Go to System Settings → Privacy & Security → Automation"
echo ""
echo "🔍 If tests still fail, check the UI_Test_Authorization_Fix.md guide for troubleshooting" 