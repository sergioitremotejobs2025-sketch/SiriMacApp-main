#!/bin/bash

# Clean up duplicate SiriMacApp entries in Accessibility
# Run this script to remove duplicates and reset permissions

echo "🧹 Cleaning up duplicate SiriMacApp entries..."
echo ""

# Step 1: Kill app if running
echo "1. Stopping SiriMacApp..."
killall SiriMacApp 2>/dev/null || echo "   App not running"

# Step 2: Remove duplicate app bundles
echo "2. Removing duplicate app bundles..."
rm -rf ~/Desktop/Github_Projects/AI_MACOS_APP_Sergio/SiriMacApp.app 2>/dev/null && echo "   ✅ Removed project directory copy"
rm -rf ~/Desktop/Github_Projects/AI_MACOS_APP_Sergio/"SiriMacApp 2.app" 2>/dev/null && echo "   ✅ Removed SiriMacApp 2.app"

# Step 3: Verify only one remains
echo "3. Verifying installations..."
APPS=$(find /Applications ~/Desktop -name "*SiriMacApp*.app" -type d 2>/dev/null | wc -l | tr -d ' ')
if [ "$APPS" -eq "1" ]; then
    echo "   ✅ Only one app bundle found: /Applications/SiriMacApp.app"
else
    echo "   ⚠️ Found $APPS app bundles. Check manually."
    find /Applications ~/Desktop -name "*SiriMacApp*.app" -type d 2>/dev/null
fi

echo ""
echo "4. Next steps:"
echo "   a) Open System Settings → Privacy & Security → Accessibility"
echo "   b) Remove ALL SiriMacApp entries (click '-' button)"
echo "   c) Restart Mac (recommended) OR logout/login"
echo "   d) Launch SiriMacApp from /Applications/"
echo "   e) Grant permission when prompted"
echo "   f) Only ONE entry should appear"
echo ""
echo "   OR use terminal command:"
echo "   sudo tccutil reset Accessibility com.sergioabad.SiriMacApp"
echo ""
echo "✅ Cleanup complete!"

