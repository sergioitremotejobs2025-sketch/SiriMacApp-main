# 🔧 Fix: Multiple SiriMacApp Entries in Accessibility

**Date**: 2025-01-22  
**Issue**: 3 entries for SiriMacApp in System Settings → Accessibility  
**Solution**: Remove duplicates and keep only one

---

## Problem

**Symptoms**:
- System Settings → Privacy & Security → Accessibility shows **3 entries** for SiriMacApp
- Only one should exist

**Likely Causes**:
1. **Multiple app bundles installed**:
   - App in `/Applications/` 
   - App in project directory (build location)
   - Old versions or duplicates

2. **Different bundle identifiers** (less likely if all show "SiriMacApp")

3. **System cache issue**

---

## Solution Steps

### Step 1: Identify All Installations

Check for multiple app bundles:

```bash
# Find all SiriMacApp.app locations
find /Applications ~/Desktop -name "SiriMacApp.app" -type d 2>/dev/null

# Check bundle identifiers
defaults read /Applications/SiriMacApp.app/Contents/Info.plist CFBundleIdentifier
```

### Step 2: Remove Duplicates

**Keep only the one in `/Applications/`** (correct location):

```bash
# Remove from Desktop/build directory (if exists)
rm -rf ~/Desktop/Github_Projects/AI_MACOS_APP_Sergio/SiriMacApp.app

# Remove any old versions (if different paths)
# Only keep: /Applications/SiriMacApp.app
```

### Step 3: Reset Accessibility Permissions

**Option A: Manual Reset (Recommended)**
1. System Settings → Privacy & Security → Accessibility
2. Find all 3 "SiriMacApp" entries
3. **Remove all 3** (click "-" button or uncheck all)
4. Close System Settings
5. Wait 10 seconds
6. Reopen System Settings
7. Launch SiriMacApp (from `/Applications/`)
8. Grant permission when prompted
9. Only **one entry** should appear

**Option B: Terminal Reset (Requires Admin)**
```bash
# Reset all accessibility permissions for SiriMacApp
sudo tccutil reset Accessibility com.sergioabad.SiriMacApp

# Restart Mac (recommended) or at least logout/login
sudo reboot
```

### Step 4: Verify Single Entry

1. Open System Settings → Privacy & Security → Accessibility
2. Search for "SiriMacApp"
3. Should see only **1 entry**
4. Toggle it **ON**

---

## Why This Happens

### Common Scenarios

1. **Development Builds**
   - App built in project directory
   - App copied to `/Applications/`
   - Both register with system
   - **Solution**: Remove build directory copy

2. **Multiple Installations**
   - Old version in Applications
   - New version installed
   - Both register separately
   - **Solution**: Remove old version first

3. **Bundle Identifier Mismatch**
   - Different bundle IDs register separately
   - **Solution**: Ensure all use same ID: `com.sergioabad.SiriMacApp`

4. **System Cache**
   - macOS cached old registrations
   - **Solution**: Reset permissions

---

## Verification Commands

### Check Bundle Locations
```bash
# Find all app bundles
find /Applications ~/Desktop -name "SiriMacApp.app" -type d 2>/dev/null

# Should only show: /Applications/SiriMacApp.app
```

### Check Bundle Identifiers
```bash
# All should show the same ID
defaults read /Applications/SiriMacApp.app/Contents/Info.plist CFBundleIdentifier
# Expected: com.sergioabad.SiriMacApp
```

### Check TCC Database (Admin Required)
```bash
sudo sqlite3 ~/Library/Application\ Support/com.apple.TCC/TCC.db \
  "SELECT client, service FROM access WHERE service='kTCCServiceAccessibility' AND client LIKE '%SiriMacApp%';"
```

---

## Step-by-Step Fix

### Quick Fix (5 minutes)

1. **Close SiriMacApp** (if running)**
   ```bash
   killall SiriMacApp
   ```

2. **Remove Duplicate Installations**
   ```bash
   # Keep only /Applications/ version
   rm -rf ~/Desktop/Github_Projects/AI_MACOS_APP_Sergio/SiriMacApp.app
   ```

3. **Open System Settings**
   ```
   System Settings → Privacy & Security → Accessibility
   ```

4. **Remove All SiriMacApp Entries**
   - Find all 3 entries
   - For each: Click "-" button or toggle OFF and remove
   - Close System Settings

5. **Reset TCC (Optional, requires admin)**
   ```bash
   sudo tccutil reset Accessibility com.sergioabad.SiriMacApp
   ```

6. **Restart Mac** (Recommended)
   - Ensures clean state
   - Or logout/login

7. **Launch App from /Applications/**
   - Open `/Applications/SiriMacApp.app`
   - Grant permission when prompted
   - Only **one entry** should appear

8. **Verify Single Entry**
   - System Settings → Accessibility
   - Should see only 1 "SiriMacApp"
   - Toggle it ON

---

## Prevention

### Best Practices

1. **Single Installation**
   - Only install app in `/Applications/`
   - Remove build directory copies after testing

2. **Clean Builds**
   - Always delete old app bundle before building
   - Use build script that handles cleanup

3. **Consistent Bundle ID**
   - Ensure all builds use same bundle identifier
   - Current: `com.sergioabad.SiriMacApp`

4. **Permission Management**
   - Remove old entries before installing new version
   - Use `tccutil reset` when needed

---

## Alternative: Keep One, Identify Others

If you want to identify which entry is correct:

### Check App Paths
```bash
# Each entry in Accessibility should reference a path
# Check which paths exist:

# 1. /Applications/SiriMacApp.app (CORRECT)
ls -la /Applications/SiriMacApp.app

# 2. Build directory (WRONG - remove)
ls -la ~/Desktop/Github_Projects/AI_MACOS_APP_Sergio/SiriMacApp.app

# 3. Other locations? (check)
```

**Keep**: `/Applications/SiriMacApp.app`  
**Remove**: Any others

---

## After Fix

Once you have only 1 entry:

1. ✅ **Toggle it ON** in Accessibility
2. ✅ **Launch app** to verify
3. ✅ **No duplicate prompts**
4. ✅ **Clean permission state**

---

**Quick Command to Clean Up**:
```bash
# Remove build directory copy (keep only /Applications/)
rm -rf ~/Desktop/Github_Projects/AI_MACOS_APP_Sergio/SiriMacApp.app

# Then reset permissions
sudo tccutil reset Accessibility com.sergioabad.SiriMacApp
```

**Then restart Mac and grant permission once.**

