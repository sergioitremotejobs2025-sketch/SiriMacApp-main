# 🔧 Fix: Allow SiriMacApp to Automate Your Mac

**Date**: 2025-01-22  
**Issue**: Need to grant Automation (Apple Events) permission  
**Solution**: Add app in System Settings → Privacy & Security → Automation

---

## Quick Fix

### Step 1: Open Automation Settings

I've opened System Settings for you. Navigate to:
- **System Settings** → **Privacy & Security** → **Automation**

OR use this command:
```bash
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation"
```

### Step 2: Find SiriMacApp

1. In the **Automation** list, look for **"SiriMacApp"**
2. If it's not there, the app needs to request this permission first (may require app restart)

### Step 3: Grant Permission

1. Click on **"SiriMacApp"** in the list
2. You'll see a list of apps/services it wants to automate
3. **Check the box** next to each app/service you want to allow:
   - ✅ **Shortcuts** (required for App Intents)
   - ✅ **System Events** (for automation features)
   - ✅ Any other apps listed
4. The checkboxes enable SiriMacApp to control those apps/services

---

## What This Permission Is For

**Automation Permission (Apple Events)** allows:
- ✅ App Intents to communicate with Shortcuts app
- ✅ Siri integration with your intents
- ✅ Apps to control other apps via Apple Events
- ✅ Automation scripts and shortcuts execution

**This permission IS required for:**
- Shortcuts app to discover and run your App Intents
- Siri to execute shortcuts that use your app

---

## Manual Addition (If App Doesn't Appear)

If SiriMacApp doesn't appear in the Automation list:

### Method 1: Trigger Permission Request
1. **Run the app** (if not already running)
2. The app may request automation permission automatically
3. A system dialog will appear: "SiriMacApp wants to control Shortcuts"
4. Click **"OK"** or **"Allow"**

### Method 2: Use Terminal (Advanced)
```bash
# Add automation permission via tccutil (requires admin)
sudo tccutil reset Automation com.sergioabad.SiriMacApp

# Then restart the app to trigger permission request
```

### Method 3: Test with Shortcuts
1. Open **Shortcuts app**
2. Create a new shortcut
3. Add an action that uses SiriMacApp intents
4. System may prompt: "Allow SiriMacApp to control Shortcuts?"
5. Click **"OK"**

---

## Verify Permission

### Check via Terminal
```bash
# Check automation permissions (if TCC database accessible)
sqlite3 ~/Library/Application\ Support/com.apple.TCC/TCC.db "SELECT client,allowed,service FROM access WHERE service='kTCCServiceAppleEvents' AND client LIKE '%SiriMacApp%';" 2>/dev/null || echo "Cannot access TCC database (normal - requires admin)"
```

### Check in System Settings
- System Settings → Privacy & Security → Automation
- **SiriMacApp** should be listed
- **Shortcuts** checkbox should be **checked**

---

## Required Permissions Summary

For full Shortcuts integration, you need:

1. ✅ **Automation (Apple Events)** ← **You're adding this now**
   - Location: Privacy & Security → Automation
   - Required for: App Intents, Shortcuts integration

2. ✅ **Accessibility** (optional, for hotkeys)
   - Location: Privacy & Security → Accessibility
   - Required for: Global hotkeys, VoiceOver

3. ✅ **App Intents Entitlement** (already in app)
   - Already configured in `SiriMacApp.entitlements`

---

## After Granting Permission

1. **Quit and restart SiriMacApp** (to refresh permissions)
2. **Quit and restart Shortcuts app** (to reindex intents)
3. **Wait 30 seconds** for system indexing
4. **Check Shortcuts app**:
   - Open Shortcuts
   - Search for "SiriMacApp" or "Create Task"
   - Intents should now appear

---

## Troubleshooting

### App Still Not in Automation List

1. **Check app is running**:
   ```bash
   ps aux | grep SiriMacApp
   ```

2. **Try triggering permission**:
   - Create a shortcut in Shortcuts app
   - Try to use a SiriMacApp intent
   - System should prompt for permission

3. **Check entitlements are correct**:
   - App should have `com.apple.security.automation.apple-events` entitlement ✅

### Permission Granted But Intents Don't Show

1. **Restart both apps**: SiriMacApp and Shortcuts
2. **Clear Shortcuts cache**:
   ```bash
   rm -rf ~/Library/Caches/com.apple.shortcuts
   ```
3. **Restart Mac** (most reliable)

---

## Quick Command Reference

```bash
# Open Automation settings
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation"

# Reset automation permission (if needed, requires admin)
sudo tccutil reset Automation com.sergioabad.SiriMacApp

# Check if app has entitlement
codesign -d --entitlements :- /Applications/SiriMacApp.app | grep automation
```

---

**Status**: System Settings opened for Automation permissions  
**Next Step**: Check box next to "Shortcuts" in SiriMacApp's automation list

