# Where is "Signing & Capabilities" Tab in Xcode?

## 🎯 **Quick Steps:**

### **1. Look at the Left Sidebar**
- Find the **blue circle icon** at the very top of the left sidebar
- **Click on it** (this opens project settings)

### **2. Look at the Center Panel**
- After clicking the blue icon, look at the **top of the center panel**
- You'll see horizontal tabs like this:
  ```
  [General] [Signing & Capabilities] [Info] [Build Settings]
  ```

### **3. Click "Signing & Capabilities"**
- It's usually the **second tab** (after "General")
- **Click on it**

## 🔍 **If You Don't See It:**

### **Make sure you're in the right place:**
1. **Left sidebar**: Look for the **folder icon** (Project Navigator)
2. **Click the blue project icon** at the top of the left sidebar
3. **Center panel**: Look for tabs at the top

### **If you only see "General" tab:**
- Look for a **dropdown or list** below the tabs
- **Select "SiriMacApp"** target (not UITestRunner)

## 🎯 **What You Should See:**
- **Team** selection
- **Bundle Identifier** 
- **"+ Capability" button** ← Click this to add Siri

## 📋 **Next Steps:**
1. Click **"+ Capability"**
2. Search for **"Siri"** and add it
3. Click **"+ Capability"** again
4. Search for **"App Intents"** and add it
5. **Build and Run** (Cmd+R) 