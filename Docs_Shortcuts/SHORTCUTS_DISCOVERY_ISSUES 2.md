# 🔍 Shortcuts Discovery Troubleshooting

**Date**: 2025-01-22  
**Issue**: SiriMacApp intents not appearing in Shortcuts app

---

## ✅ Issues Found and Fixed

### 1. Missing NSAppIntents in App Bundle ✅ FIXED

**Problem**: The app bundle's `Info.plist` was missing the `NSAppIntents` array.

**Root Cause**: 
- Source `Info.plist` has all 26 intents registered
- But app bundle had a minimal `Info.plist` without `NSAppIntents`
- This happened because app was built with wrong script

**Fix Applied**:
- Rebuilt app bundle using `SCRIPTS/build_and_sign_app.sh`
- Script now correctly copies `Sources/SiriMacApp/Info.plist` to bundle
- ✅ Verified: `NSAppIntents` array now present in app bundle

**Verification**:
```bash
grep -A 5 "NSAppIntents" SiriMacApp.app/Contents/Info.plist
# ✅ Shows NSAppIntents array with all intents
```

---

## Current Status

### ✅ Fixed
- **Info.plist**: Now includes `NSAppIntents` array (26 intents)
- **Entitlements**: Properly signed with `com.apple.developer.app-intents` and `com.apple.developer.siri`
- **App Bundle**: Properly structured with executable

### ⚠️ App Launch Issue
- App shows launch error: "Launch failed" (Error Code 162)
- This may prevent Shortcuts from discovering intents
- App needs to launch successfully at least once

---

## Troubleshooting Steps

### Step 1: Verify App Bundle Structure

```bash
# Check Info.plist has NSAppIntents
grep "NSAppIntents" SiriMacApp.app/Contents/Info.plist

# Check entitlements
codesign -d --entitlements :- SiriMacApp.app

# Verify executable exists
ls -la SiriMacApp.app/Contents/MacOS/SiriMacApp
```

### Step 2: Fix App Launch

**If app won't launch:**

1. **Check executable permissions:**
   ```bash
   chmod +x SiriMacApp.app/Contents/MacOS/SiriMacApp
   ```

2. **Verify bundle structure:**
   ```bash
   # Should have:
   # - Contents/
   #   - Info.plist (with NSAppIntents)
   #   - MacOS/
   #     - SiriMacApp (executable)
   ```

3. **Try running directly:**
   ```bash
   ./SiriMacApp.app/Contents/MacOS/SiriMacApp
   ```

4. **Check console logs:**
   ```bash
   log show --predicate 'process == "SiriMacApp"' --last 5m
   ```

### Step 3: Install App Properly

**For Shortcuts to discover the app:**

1. **Copy to Applications:**
   ```bash
   cp -R SiriMacApp.app /Applications/
   ```

2. **Or use build script:**
   ```bash
   # Script should handle this
   bash SCRIPTS/build_and_sign_app.sh
   ```

3. **Launch app at least once:**
   - App must launch successfully
   - This registers intents with system
   - Shortcuts indexes apps on launch

### Step 4: Index Shortcuts Database

1. **Quit Shortcuts app completely:**
   - Command+Q or Quit from menu
   - Don't just close window

2. **Restart Shortcuts:**
   - Reopen Shortcuts app
   - Wait 10-15 seconds

3. **Search for app:**
   - Open Shortcuts library
   - Search for "SiriMacApp"
   - Or search for intent name like "Create Task"

### Step 5: Force Reindex (if needed)

**If still not showing after 24 hours:**

1. **Remove Shortcuts cache:**
   ```bash
   rm -rf ~/Library/Caches/com.apple.shortcuts
   ```

2. **Restart Mac:**
   - Restart forces system to reindex all apps

3. **Reopen Shortcuts:**
   - Wait 30 seconds after opening
   - System needs time to scan apps

---

## Common Reasons Intents Don't Appear

### 1. App Not Launched ✅ CHECK THIS FIRST
- **Problem**: App never launched successfully
- **Solution**: Launch app successfully at least once
- **Verification**: App should open without errors

### 2. Info.plist Missing NSAppIntents ✅ FIXED
- **Problem**: App bundle Info.plist incomplete
- **Status**: ✅ Fixed - NSAppIntents now included

### 3. Wrong Bundle Identifier
- **Problem**: Bundle ID mismatch
- **Current**: `com.sergioabad.SiriMacApp` in source
- **Check**: Verify app bundle uses same ID

### 4. Entitlements Missing
- **Problem**: App not signed with app-intents entitlement
- **Status**: ✅ Fixed - Entitlements properly embedded

### 5. App Not Installed
- **Problem**: Running from build directory vs Applications
- **Solution**: Copy to /Applications/ folder

### 6. Indexing Delay
- **Problem**: System needs time to index (up to 24 hours)
- **Solution**: Wait or force reindex as above

### 7. Sandbox Issues
- **Problem**: App sandboxed but missing permissions
- **Check**: Verify entitlements allow app-intents

---

## Verification Checklist

After rebuilding, verify:

- [ ] ✅ Info.plist includes `NSAppIntents` array
- [ ] ✅ Info.plist includes all 26 intent registrations
- [ ] ✅ App bundle is properly signed
- [ ] ✅ Entitlements include `com.apple.developer.app-intents`
- [ ] ✅ Entitlements include `com.apple.developer.siri`
- [ ] ✅ App launches successfully (no errors)
- [ ] ✅ App installed in /Applications/ (recommended)
- [ ] ⏳ Wait 24 hours for system indexing

---

## Next Steps

1. **Fix App Launch Error** (Priority 1)
   - Diagnose why app won't launch
   - Fix launch error (Error 162)
   - App must launch successfully

2. **Install App Properly**
   - Copy to /Applications/
   - Launch app successfully
   - Let it run briefly

3. **Wait for Indexing**
   - Shortcuts needs time to discover
   - Wait 24 hours or restart Mac
   - Quit and reopen Shortcuts

4. **Verify Discovery**
   - Open Shortcuts app
   - Search for "SiriMacApp"
   - Intents should appear in library

---

## Diagnostic Commands

```bash
# Check Info.plist has intents
grep -c "NSAppIntentsName" SiriMacApp.app/Contents/Info.plist
# Should return: 26

# Verify entitlements
codesign -d --entitlements :- SiriMacApp.app | grep app-intents
# Should show: com.apple.developer.app-intents

# Check app is launchable
/usr/bin/codesign -vv SiriMacApp.app
# Should show: valid on disk

# List all registered intents in bundle
/usr/libexec/PlistBuddy -c "Print NSAppIntents" SiriMacApp.app/Contents/Info.plist
```

---

## Expected Behavior After Fix

**Once app launches successfully:**

1. **Shortcuts Discovery:**
   - App appears in Shortcuts library
   - Can search for "SiriMacApp" or intent names
   - All 26 intents discoverable

2. **Intent Usage:**
   - Can add intents to shortcuts
   - Parameters configurable
   - Can run shortcuts from Siri

3. **Timeline:**
   - Immediate: After app launch (sometimes)
   - Typical: Within 24 hours
   - Maximum: After Mac restart

---

**Status**: Info.plist fixed ✅ | Launch error needs investigation ⚠️  
**Priority**: Fix app launch error so Shortcuts can discover intents

