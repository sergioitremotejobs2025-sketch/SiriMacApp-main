# 📱 User Guide: Using SiriMacApp with Shortcuts

**Date**: 2025-01-22  
**Audience**: End Users  
**Purpose**: Guide for using SiriMacApp intents in macOS Shortcuts

---

## Table of Contents

1. [Introduction](#introduction)
2. [Getting Started](#getting-started)
3. [Available Actions](#available-actions)
4. [Creating Shortcuts](#creating-shortcuts)
5. [Using with Siri](#using-with-siri)
6. [Example Shortcuts](#example-shortcuts)
7. [Tips and Tricks](#tips-and-tricks)
8. [Troubleshooting](#troubleshooting)

---

## Introduction

SiriMacApp integrates with macOS Shortcuts, allowing you to automate tasks and control the app using Siri voice commands. You can create powerful workflows that combine app actions with other shortcuts.

### What You Can Do

- ✅ Create and manage tasks via voice
- ✅ Create and search notes
- ✅ Manage projects
- ✅ Get AI-powered suggestions
- ✅ Attach files to tasks
- ✅ Search and filter your data

---

## Getting Started

### Step 1: Open Shortcuts App

1. Open **Shortcuts** app on your Mac
2. Click **+** to create a new shortcut
3. Or search for existing shortcuts

### Step 2: Find SiriMacApp Actions

1. Click the **+** button in your shortcut
2. Search for **"SiriMacApp"** or the action name
3. Browse available actions

### Step 3: Add Action to Shortcut

1. Click on an action to add it
2. Configure parameters
3. Add more actions to build a workflow

---

## Available Actions

### Task Management

**Create Activity**
- Create a new task with title and priority
- Parameters: Title, Priority (Low/Medium/High)
- Returns: Confirmation message

**List Activities**
- Get a list of all your tasks
- No parameters required
- Returns: Array of task titles

**Complete Activity**
- Mark a task as completed
- Parameters: Activity ID
- Returns: Confirmation message

**Delete Task**
- Remove a task
- Parameters: Task Title
- Returns: Confirmation message

**Search Tasks**
- Find tasks by keyword
- Parameters: Search Query (min 2 characters)
- Returns: Array of matching task titles

**Update Task Priority**
- Change task priority
- Parameters: Task Title, Priority
- Returns: Confirmation message

### Note Management

**Create Note**
- Create a new note
- Parameters: Title, Content
- Returns: Confirmation message

**Search Notes**
- Find notes by keyword
- Parameters: Search Query
- Returns: Array of matching note titles

**View Notes**
- List all notes
- No parameters required
- Returns: Array of note titles with dates

**Summarize Note**
- Get AI summary of note content
- Parameters: Note ID
- Returns: Summary text

### Project Management

**Create Project**
- Create a new project
- Parameters: Project Name (max 100 chars), Description (optional)
- Returns: Confirmation message

**List Projects**
- Get all projects
- No parameters required
- Returns: Array of project names

**Add Task to Project**
- Assign a task to a project
- Parameters: Task Title, Project Name
- Returns: Confirmation message

**Get Project Statistics**
- View project progress
- Parameters: Project Name
- Returns: Formatted statistics

### AI Features

**Summarize Text**
- Get AI summary of text
- Parameters: Text to Summarize (min 10 chars)
- Returns: Summary

**Get Activity Suggestions**
- AI-powered task suggestions
- Parameters: Context
- Returns: Array of suggestions

**Conversational AI**
- Chat with AI assistant
- Parameters: User Input
- Returns: AI Response

### File Management

**Attach File to Task**
- Link a file to a task
- Parameters: Task Title, File Path, File Name (optional)
- Returns: Confirmation message

**List Attached Files**
- View files attached to task/note
- Parameters: Item Title, Item Type (Task/Note)
- Returns: Array of file names

---

## Creating Shortcuts

### Simple Shortcut: Create Morning Task

1. Create new shortcut
2. Add **"Create Activity"** action
3. Set title: **"Review emails"**
4. Set priority: **High**
5. Save as **"Morning Task"**

**Run it**: Click play button or use Siri

### Complex Shortcut: Daily Review

1. **List Activities** - Get all tasks
2. **Get Project Statistics** - Check project progress
3. **Get Activity Suggestions** - Get AI suggestions
4. **Show Results** - Display in notification

**Workflow:**
```
List Activities → Get Project Statistics → 
Get Activity Suggestions → Show Notification
```

### Conditional Shortcut: Smart Task Creation

1. **Ask for Input** - Get task description
2. **Generate Activity Title** - AI generates title
3. **Create Activity** - Create task with generated title

**Workflow:**
```
Ask for Input → Generate Activity Title → Create Activity
```

---

## Using with Siri

### Voice Commands

Activate Siri and say:

**Creating Tasks:**
- "Create an activity in SiriMacApp"
- "Add a task in SiriMacApp"
- "New task in SiriMacApp"

**Listing Tasks:**
- "Show my activities in SiriMacApp"
- "List tasks in SiriMacApp"

**Managing Projects:**
- "Create a project in SiriMacApp"
- "List projects in SiriMacApp"
- "Get project statistics in SiriMacApp"

**Searching:**
- "Search tasks in SiriMacApp"
- "Find notes in SiriMacApp"

### Siri Tips

1. **Be Specific**: Include app name for better recognition
2. **Natural Language**: Speak naturally, not robotically
3. **Wait for Response**: Let Siri process before speaking again
4. **Provide Parameters**: Siri will ask for missing information

---

## Example Shortcuts

### 1. Morning Routine

**Purpose**: Start your day organized

**Steps:**
1. List Activities (show tasks)
2. Get Project Statistics (check progress)
3. Get Activity Suggestions (AI recommendations)
4. Show notification with summary

**Voice Command**: "Hey Siri, morning routine"

---

### 2. Quick Task from Note

**Purpose**: Convert note content into tasks

**Steps:**
1. Ask for Note Content
2. Create Multiple Activities from Note (AI analysis)
3. Show notification with count

**Voice Command**: "Hey Siri, tasks from note"

---

### 3. Project Status

**Purpose**: Check project progress

**Steps:**
1. Ask which project
2. Get Project Statistics
3. Show notification

**Voice Command**: "Hey Siri, project status"

---

### 4. Smart Task Creator

**Purpose**: Create task with AI help

**Steps:**
1. Ask for task description
2. Generate Activity Title (AI)
3. Suggest category (AI)
4. Create Activity with suggested priority
5. Show confirmation

**Voice Command**: "Hey Siri, smart task"

---

### 5. Weekly Review

**Purpose**: Review weekly progress

**Steps:**
1. List Activities (all tasks)
2. Count completed tasks
3. Get Project Statistics (all projects)
4. Compile summary
5. Send email with report

**Voice Command**: "Hey Siri, weekly review"

---

## Tips and Tricks

### 1. Chain Actions

Combine multiple actions for powerful workflows:
```
Search Tasks → Filter Results → Update Priority → 
Add to Project
```

### 2. Use Variables

Store results in variables for reuse:
- Get activity list → Store in variable
- Use variable in subsequent actions

### 3. Conditional Logic

Use "If" statements:
- If task count > 10: Get suggestions
- If project completion < 50%: Show alert

### 4. Automation Triggers

Set up automation:
- **Time-based**: Run shortcut at 9 AM
- **Event-based**: Run when app opens
- **Location-based**: Run at work location

### 5. Error Handling

**Tips for better reliability:**
- Validate parameters before using
- Handle empty results gracefully
- Provide fallback actions

### 6. Privacy and Permissions

**Required Permissions:**
- Shortcuts app access
- File access (for file attachments)
- Siri access

**Grant permissions when prompted**

---

## Troubleshooting

### Problem: Intent Not Found

**Solution:**
1. Ensure SiriMacApp is installed
2. Restart Shortcuts app
3. Check that intent is registered
4. Try searching with different terms

### Problem: Parameters Not Showing

**Solution:**
1. Click on the action to expand it
2. Check if parameters are optional
3. Verify action supports those parameters
4. Update to latest app version

### Problem: Siri Doesn't Recognize

**Solution:**
1. Speak clearly and naturally
2. Include app name in phrase
3. Try alternative phrases
4. Wait 24 hours for Siri indexing
5. Check Siri settings and language

### Problem: Error Messages

**Common Errors:**

**"Task not found"**
- Check task title spelling
- Use "List Activities" to see available tasks
- Case doesn't matter, but spelling does

**"Project already exists"**
- Use a different project name
- Or add task to existing project

**"File not found"**
- Verify file path is correct
- Check file permissions
- Ensure file exists

**"Parameter cannot be empty"**
- Provide all required parameters
- Check optional vs required fields

### Problem: Shortcut Runs Slowly

**Solution:**
1. Reduce number of actions
2. Optimize data queries
3. Check network connection (for AI features)
4. Close other apps

### Problem: Results Not Showing

**Solution:**
1. Add "Show Notification" action
2. Check notification settings
3. Verify return values in action details
4. Use "Get Contents of" to inspect results

---

## Advanced Usage

### Workflow Variables

Use variables to pass data between actions:

```
List Activities → Set Variable "My Tasks"
Get Project Statistics → Use Variable → Filter
```

### Conditional Workflows

Create smart shortcuts:

```
If (task count > 0):
  → Show tasks
Else:
  → Get suggestions
  → Create tasks
```

### Looping

Process multiple items:

```
List Projects → For Each Project:
  → Get Statistics
  → Compile Results
```

### Integration with Other Apps

Combine with system shortcuts:

```
Calendar Event → Create Activity in SiriMacApp
Email → Create Note in SiriMacApp
Reminders → Sync with Activities
```

---

## Best Practices

1. **Name Shortcuts Clearly**: Use descriptive names
2. **Add Comments**: Document complex shortcuts
3. **Test Before Sharing**: Verify shortcuts work
4. **Update Regularly**: Keep shortcuts current
5. **Backup Shortcuts**: Export important shortcuts

---

## Support

### Getting Help

- Check app documentation
- Review error messages
- Try alternative approaches
- Contact support if needed

### Feedback

We welcome feedback on:
- New action requests
- Shortcut improvements
- Siri phrase suggestions
- Bug reports

---

**Last Updated**: 2025-01-22  
**Version**: 1.0

