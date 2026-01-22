# 🔧 Fix: Accessibility Permission Denied

**Date**: 2025-01-22  
**Issue**: Accessibility permission denied for SiriMacApp  
**Solution**: Grant permission through System Settings

---

## Quick Fix

### Step 1: Open System Settings
1. Click the **Apple menu** (🍎) in top-left corner
2. Select **"System Settings"** (or "System Preferences" on older macOS)
3. Go to **"Privacy & Security"**

### Step 2: Grant Accessibility Permission
1. Click **"Accessibility"** in the left sidebar
2. Look for **"SiriMacApp"** in the list
3. Toggle the switch **ON** next to SiriMacApp
4. If prompted, enter your password/Touch ID

### Step 3: Verify and Restart App
1. Close and reopen SiriMacApp
2. The permission dialog should no longer appear

---

## Alternative Method (Terminal)

If System Settings doesn't show the app:

```bash
# Open System Settings directly to Accessibility
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
```

Then follow Step 2 above.

---

## What Accessibility Permission Is Used For

The app requests accessibility permission to:
- ✅ Enable VoiceOver support
- ✅ Manage hotkey registration
- ✅ Enhance accessibility features
- ✅ Support keyboard shortcuts globally
- ✅ Improve accessibility for users with disabilities

**Note**: This permission is required for the app's accessibility features but the app will work without it (with limited functionality).

---

## Troubleshooting

### If App Doesn't Appear in Accessibility List

1. **Launch the app first**:
   - Right-click → Open SiriMacApp
   - The app must run once to appear in the list

2. **Check System Settings again**:
   - Quit and reopen System Settings
   - The app should now appear

3. **Manual Add (if needed)**:
   - Click the **"+"** button in Accessibility settings
   - Navigate to `/Applications/SiriMacApp.app`
   - Click "Open"

### If Permission Still Doesn't Work

```bash
# Reset accessibility database (requires restart)
sudo tccutil reset Accessibility com.sergioabad.SiriMacApp

# Then restart your Mac
sudo reboot
```

After restart:
1. Launch SiriMacApp
2. Grant permission when prompted

---

## Verify Permission Status

### Check via Terminal
```bash
# Check if app has accessibility permission
sqlite3 ~/Library/Application\ Support/com.apple.TCC/TCC.db "SELECT client,auth_value FROM access WHERE service='kTCCServiceAccessibility' AND client LIKE '%SiriMacApp%';"
```

If you see `auth_value=2`, permission is granted.

### Check in System Settings
- System Settings → Privacy & Security → Accessibility
- SiriMacApp should be listed with toggle **ON** (green)

---

## Impact on Shortcuts Integration

**Good News**: Accessibility permission is **NOT required** for:
- ✅ App Intents to work in Shortcuts
- ✅ Siri integration with Shortcuts
- ✅ Running shortcuts that use SiriMacApp intents

**However**, some app features may be limited without accessibility permission:
- ❌ Global hotkey support
- ❌ Enhanced VoiceOver features
- ❌ Some accessibility enhancements

**For Shortcuts Discovery**: The accessibility permission issue should NOT affect whether intents appear in Shortcuts app.

---

## Step-by-Step Visual Guide

1. **Open System Settings**
   ```
   🍎 Apple Menu → System Settings
   ```

2. **Navigate to Privacy**
   ```
   System Settings → Privacy & Security
   ```

3. **Select Accessibility**
   ```
   Left Sidebar → Accessibility
   ```

4. **Enable SiriMacApp**
   ```
   Find "SiriMacApp" → Toggle Switch ON
   ```

5. **Restart App**
   ```
   Quit SiriMacApp → Reopen
   ```

---

## After Granting Permission

✅ Permission dialog should not appear again  
✅ App features work fully  
✅ Can still use Shortcuts integration  
✅ Hotkeys and accessibility features enabled  

---

**Quick Command**: To open Accessibility settings directly:
```bash
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
```

