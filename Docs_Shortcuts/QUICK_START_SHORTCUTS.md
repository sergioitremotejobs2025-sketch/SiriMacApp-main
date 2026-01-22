# 🚀 Quick Start: Using SiriMacApp in Shortcuts

**Date**: 2025-01-22  
**Purpose**: Quick reference guide for using SiriMacApp intents in Shortcuts

---

## Prerequisites

1. ✅ **App Installed**: SiriMacApp in `/Applications/`
2. ✅ **App Launched**: App has been opened at least once
3. ⏳ **Permissions**: Grant Accessibility and Automation (see below)
4. ⏳ **Indexing**: Wait 30 seconds to 24 hours for system indexing

---

## Step 1: Grant Permissions

### Accessibility Permission
1. System Settings → Privacy & Security → Accessibility
2. Find "SiriMacApp"
3. Toggle switch **ON**

### Automation Permission
1. System Settings → Privacy & Security → Automation
2. Find "SiriMacApp"
3. Check box next to **"Shortcuts"**

**OR** - Create a shortcut first, system will prompt for permission automatically.

---

## Step 2: Find Intents in Shortcuts

1. **Open Shortcuts app**
2. **Create new shortcut** (or edit existing)
3. **Click "+"** to add action
4. **Search for**:
   - "SiriMacApp" (shows all intents)
   - "Create Task" or "Create Activity"
   - "List Tasks" or "List Activities"
   - "Create Project"
   - "Create Note"

---

## Step 3: Create Your First Shortcut

### Example 1: Create a Task
```
1. Add: "Create Activity" (from SiriMacApp)
2. Set Activity Title: "Buy groceries"
3. Set Priority: Medium (or leave default)
4. Run shortcut
```

### Example 2: List All Tasks
```
1. Add: "List Activities" (from SiriMacApp)
2. Add: "Show Notification" (show the result)
3. Run shortcut
4. Notification shows all task titles
```

### Example 3: Create Project and Add Task
```
1. Add: "Create Project" (from SiriMacApp)
   - Project Name: "Home Projects"
   - Description: "Tasks for home"
   
2. Add: "Create Activity" (from SiriMacApp)
   - Activity Title: "Fix sink"
   - Priority: High
   
3. Add: "Add Task to Project" (from SiriMacApp)
   - Task Title: "Fix sink"
   - Project Name: "Home Projects"
   
4. Run shortcut
```

---

## Available Intent Categories

### 🎯 Task Management
- **Create Activity** - Create a new task
- **List Activities** - Get all tasks
- **Complete Activity** - Mark task done
- **Delete Task** - Remove a task
- **Search Tasks** - Find tasks by query
- **Update Task Priority** - Change priority

### 📁 Project Management
- **Create Project** - New project
- **List Projects** - All projects
- **Add Task to Project** - Assign task
- **Get Project Statistics** - Project progress

### 📝 Note Management
- **Create Note** - New note
- **View Notes** - All notes
- **Search Notes** - Find notes
- **Summarize Note** - AI summary

### 🤖 AI Features
- **Summarize Text** - AI text summary
- **Get Activity Suggestions** - AI task ideas
- **Create Smart Activity** - AI-determined priority
- **Generate Activity Title** - AI title from description
- **Categorize Activity** - AI category suggestion
- **Conversational AI** - Chat with AI

### 📎 File Management
- **Attach File to Task** - Add file
- **List Attached Files** - Show attachments

---

## Siri Voice Commands

Once shortcuts are created, you can run them with Siri:

### Example Phrases
- **"Hey Siri, create an activity in SiriMacApp"**
  - Then tell Siri: "Buy milk"

- **"Hey Siri, list my activities in SiriMacApp"**

- **"Hey Siri, create a project in SiriMacApp"**
  - Then tell Siri: "Home Projects"

### Voice Command Variations
- "Create a task in SiriMacApp" (also works)
- "Add an activity in SiriMacApp"
- "Show my tasks in SiriMacApp"
- "New note in SiriMacApp"

---

## Troubleshooting

### Intents Don't Appear
1. **Quit Shortcuts** (Command+Q)
2. **Wait 15 seconds**
3. **Reopen Shortcuts**
4. **Wait 30 seconds** for indexing
5. **Search again**

If still not showing:
- Restart Mac (forces reindex)
- Verify app is in `/Applications/`
- Check permissions are granted

### Permission Issues
- See `FIX_ACCESSIBILITY_PERMISSION.md`
- See `FIX_AUTOMATION_PERMISSION.md`

### App Won't Launch
- See `FIX_APP_LAUNCH.md`
- Right-click → Open (first time)

---

## Quick Reference

### Intent Names to Search
- Create Activity / Create Task
- List Activities / List Tasks
- Create Project
- Create Note
- Search Tasks
- Search Notes
- Complete Activity
- Delete Task
- Get Project Statistics

### Common Parameters
- **Activity Title** - Task name
- **Priority** - Low, Medium, High (default: Medium)
- **Project Name** - Project identifier
- **Note Content** - Note text
- **Search Query** - Text to search for

---

**Next Steps**: Check `SHORTCUT_EXAMPLES.md` for 22 ready-to-use shortcut examples!

