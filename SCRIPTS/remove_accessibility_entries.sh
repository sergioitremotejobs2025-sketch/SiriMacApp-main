#!/bin/bash

# Script to remove SiriMacApp entries from Accessibility permissions
# This requires Full Disk Access and may need sudo

echo "🔍 Searching for SiriMacApp entries in TCC database..."

DB_PATH="$HOME/Library/Application Support/com.apple.TCC/TCC.db"

if [ ! -f "$DB_PATH" ]; then
    echo "❌ TCC database not found at: $DB_PATH"
    echo "   This script requires Full Disk Access to be granted to Terminal"
    exit 1
fi

echo "📋 Found entries for SiriMacApp:"
sudo sqlite3 "$DB_PATH" "SELECT rowid, service, client, allowed FROM access WHERE service='kTCCServiceAccessibility' AND (client LIKE '%Siri%' OR client LIKE '%siri%' OR client LIKE '%MacApp%' OR client LIKE '%macapp%');" 2>/dev/null

ENTRY_COUNT=$(sudo sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM access WHERE service='kTCCServiceAccessibility' AND (client LIKE '%Siri%' OR client LIKE '%siri%' OR client LIKE '%MacApp%' OR client LIKE '%macapp%');" 2>/dev/null)

if [ "$ENTRY_COUNT" -eq "0" ]; then
    echo "✅ No SiriMacApp entries found in database"
    echo "   The entries may be cached in System Settings UI"
    echo "   Try: 1. Quit System Settings completely (⌘Q)"
    echo "        2. Restart your Mac"
    exit 0
fi

echo ""
echo "⚠️  Found $ENTRY_COUNT entry/entries"
read -p "Do you want to DELETE these entries from the TCC database? (y/N): " confirm

if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
    echo "🗑️  Deleting entries..."
    sudo sqlite3 "$DB_PATH" "DELETE FROM access WHERE service='kTCCServiceAccessibility' AND (client LIKE '%Siri%' OR client LIKE '%siri%' OR client LIKE '%MacApp%' OR client LIKE '%macapp%');" 2>/dev/null
    
    # Verify deletion
    REMAINING=$(sudo sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM access WHERE service='kTCCServiceAccessibility' AND (client LIKE '%Siri%' OR client LIKE '%siri%' OR client LIKE '%MacApp%' OR client LIKE '%macapp%');" 2>/dev/null)
    
    if [ "$REMAINING" -eq "0" ]; then
        echo "✅ Entries successfully deleted from database"
        echo ""
        echo "⚠️  IMPORTANT: You must restart your Mac for the changes to take effect"
        echo "   After restart, the entries should be gone from System Settings"
    else
        echo "⚠️  Warning: $REMAINING entries still remain"
    fi
else
    echo "❌ Cancelled"
fi









