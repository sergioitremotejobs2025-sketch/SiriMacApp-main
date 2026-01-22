# Xcode Capabilities Setup Guide for SiriMacApp

## Step-by-Step Instructions to Enable Siri and App Intents

### 1. Open Your Xcode Project
- Xcode should already be open with `SiriMacAppUITestRunner.xcodeproj`
- If not, double-click the `.xcodeproj` file in your project folder

### 2. Select Your App Target
1. **In the left sidebar** (Navigator), click on the **blue project icon** at the top
2. **In the center panel**, you'll see a list of targets
3. **Select "SiriMacApp"** (not the UITestRunner target)

### 3. Navigate to Signing & Capabilities
1. **Click the "Signing & Capabilities" tab** at the top of the center panel
2. It's usually the **second tab** after "General"

### 4. Add Siri Capability
1. **Click the "+ Capability" button** (usually in the top-right corner)
2. **Search for "Siri"** in the popup
3. **Double-click "Siri"** to add it
4. You should see a new **"Siri" section** appear in the capabilities list

### 5. Add App Intents Capability
1. **Click the "+ Capability" button** again
2. **Search for "App Intents"** in the popup
3. **Double-click "App Intents"** to add it
4. You should see a new **"App Intents" section** appear

### 6. Verify the Setup
Your Signing & Capabilities tab should now show:
- ✅ **Siri** (with a green checkmark)
- ✅ **App Intents** (with a green checkmark)
- Other existing capabilities (if any)

### 7. Build and Test
1. **Press Cmd+B** to build the project
2. **Press Cmd+R** to run the app
3. **Check System Settings > Siri & Spotlight > App Shortcuts** to see your app

---

## Visual Reference

```
┌─────────────────────────────────────────────────────────────┐
│ Xcode Window                                                │
├─────────────────────────────────────────────────────────────┤
│ [Project Navigator] │ [Editor Area]                        │
│ ┌─────────────────┐ │ ┌─────────────────────────────────────┐ │
│ │ 📁 SiriMacApp   │ │ │ General │ Signing & Capabilities │ │
│ │   └─ SiriMacApp │ │ └─────────────────────────────────────┘ │
│ │   └─ UITests    │ │                                         │
│ └─────────────────┘ │ ┌─────────────────────────────────────┐ │
│                     │ │ Target: SiriMacApp                  │ │
│                     │ │                                     │ │
│                     │ │ ┌─────────────────────────────────┐ │ │
│                     │ │ │ + Capability                    │ │ │
│                     │ │ └─────────────────────────────────┘ │ │
│                     │ │                                     │ │
│                     │ │ ┌─────────────────────────────────┐ │ │
│                     │ │ │ ✅ Siri                         │ │ │
│                     │ │ │ ✅ App Intents                  │ │ │
│                     │ │ └─────────────────────────────────┘ │ │
│                     │ └─────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

---

## Troubleshooting

### If you don't see the "+ Capability" button:
- Make sure you've selected the **SiriMacApp target** (not the project)
- Make sure you're on the **"Signing & Capabilities" tab**

### If capabilities don't appear:
- Try **cleaning the build folder** (Product > Clean Build Folder)
- **Restart Xcode** and try again
- Make sure you're using **macOS 13.0+**

### If Siri still doesn't detect commands:
1. **Build and run the app** from Xcode
2. **Check System Settings > Siri & Spotlight > App Shortcuts**
3. **Look for "SiriMacApp"** in the list
4. **Try saying "Hey Siri, create a task called test"**

---

## Expected Result

After enabling both capabilities, you should see:
- ✅ **Siri** capability enabled
- ✅ **App Intents** capability enabled
- Your app appears in **System Settings > Siri & Spotlight > App Shortcuts**
- Siri responds to commands like "Hey Siri, create a task called test"

---

## Quick Test Commands

Once everything is set up, try these commands:
- "Hey Siri, create a task called test task"
- "Hey Siri, what's the weather in San Francisco"
- "Hey Siri, ask AI what can you do?"
- "Hey Siri, show my tasks" 