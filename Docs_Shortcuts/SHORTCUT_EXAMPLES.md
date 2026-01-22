# 📚 Shortcut Examples Collection

**Date**: 2025-01-22  
**Purpose**: Ready-to-use shortcut examples for SiriMacApp

---

## Table of Contents

1. [Task Management Examples](#task-management-examples)
2. [Project Management Examples](#project-management-examples)
3. [Daily Workflow Examples](#daily-workflow-examples)
4. [AI-Powered Examples](#ai-powered-examples)
5. [Automation Examples](#automation-examples)

---

## Task Management Examples

### Example 1: Quick Task Creator

**Purpose**: Quickly create a task with voice

**Actions:**
1. Ask for Input (Text: "What task do you want to create?")
2. Create Activity
   - Title: [Input from step 1]
   - Priority: Medium
3. Show Notification (Show confirmation)

**Siri Command**: "Hey Siri, quick task"

**Use Case**: Voice-activated task creation while on the go

---

### Example 2: Task Search and Complete

**Purpose**: Find and complete a task

**Actions:**
1. Ask for Input (Text: "What task do you want to complete?")
2. Search Tasks
   - Query: [Input from step 1]
3. Choose from List (from search results)
4. Complete Activity
   - Activity ID: [Chosen task ID]
5. Show Notification

**Siri Command**: "Hey Siri, find and complete task"

**Use Case**: Complete tasks by description without knowing exact title

---

### Example 3: Daily Task List

**Purpose**: Get your daily task list with count

**Actions:**
1. List Activities
2. Count Items
3. Show Notification
   - Title: "You have [Count] tasks"
   - Body: [Task list]

**Siri Command**: "Hey Siri, my tasks today"

**Use Case**: Morning routine to see what needs to be done

---

### Example 4: Priority Task Filter

**Purpose**: See only high-priority tasks

**Actions:**
1. List Activities
2. Filter Files (custom script to filter by priority)
3. Show Notification

**Siri Command**: "Hey Siri, show urgent tasks"

**Use Case**: Focus on important tasks

---

### Example 5: Bulk Task Creation

**Purpose**: Create multiple tasks from a list

**Actions:**
1. Ask for Input (Text: "Enter tasks, one per line")
2. Split Text (by newlines)
3. Repeat with Each
   - Create Activity (for each item)
4. Show Notification (with count)

**Siri Command**: "Hey Siri, create multiple tasks"

**Use Case**: Planning session - create many tasks at once

---

## Project Management Examples

### Example 6: Project Overview

**Purpose**: Get complete project status

**Actions:**
1. List Projects
2. For Each Project:
   - Get Project Statistics
   - Compile Results
3. Show Notification (formatted summary)

**Siri Command**: "Hey Siri, project overview"

**Use Case**: Weekly project review

---

### Example 7: Create Project with First Task

**Purpose**: Start a new project and add initial task

**Actions:**
1. Ask for Input (Project Name)
2. Ask for Input (First Task)
3. Create Project
   - Project Name: [First input]
4. Create Activity
   - Title: [Second input]
5. Add Task to Project
   - Task Title: [Second input]
   - Project Name: [First input]
6. Show Notification

**Siri Command**: "Hey Siri, new project"

**Use Case**: Starting a new project quickly

---

### Example 8: Project Progress Report

**Purpose**: Detailed progress for a specific project

**Actions:**
1. List Projects
2. Choose from List
3. Get Project Statistics (for chosen project)
4. Format Text (format statistics nicely)
5. Show Notification

**Siri Command**: "Hey Siri, project report"

**Use Case**: Check project status before meetings

---

## Daily Workflow Examples

### Example 9: Morning Routine

**Purpose**: Start your day organized

**Actions:**
1. List Activities (get today's tasks)
2. Count Items
3. List Projects
4. For Each Project:
   - Get Project Statistics
5. Get Activity Suggestions (context: "morning tasks")
6. Format Text (compile all info)
7. Show Notification (morning summary)

**Siri Command**: "Hey Siri, morning routine"

**Automation**: Run at 9:00 AM daily

**Use Case**: Daily startup routine

---

### Example 10: End of Day Review

**Purpose**: Review what you accomplished

**Actions:**
1. List Activities
2. Filter completed tasks (custom logic)
3. Count Items
4. List Projects
5. For Each Project:
   - Get Project Statistics
6. Calculate completion percentage
7. Show Notification (end of day summary)

**Siri Command**: "Hey Siri, end of day"

**Automation**: Run at 6:00 PM daily

**Use Case**: Daily reflection and planning

---

### Example 11: Weekly Planning

**Purpose**: Plan your week ahead

**Actions:**
1. Get Activity Suggestions (context: "weekly planning")
2. Ask for Each Item:
   - Create Activity
   - Set priority
3. Organize into projects (if needed)
4. Show Notification (week plan summary)

**Siri Command**: "Hey Siri, plan my week"

**Use Case**: Sunday planning session

---

### Example 12: Meeting Preparation

**Purpose**: Prepare for a project meeting

**Actions:**
1. Ask which project
2. Get Project Statistics
3. List Activities (filter by project)
4. Get notes related to project (if available)
5. Format and show summary

**Siri Command**: "Hey Siri, meeting prep"

**Use Case**: Before project meetings

---

## AI-Powered Examples

### Example 13: Smart Task from Text

**Purpose**: Create task from natural language description

**Actions:**
1. Ask for Input (Text: "Describe what you need to do")
2. Generate Activity Title (from description)
3. Categorize Task (from description)
4. Suggest Reminder (from description)
5. Create Activity
   - Title: [Generated title]
   - Priority: [Based on category]
6. Show Notification (with AI suggestions)

**Siri Command**: "Hey Siri, smart task"

**Use Case**: Quick task creation with AI assistance

---

### Example 14: Summarize Meeting Notes

**Purpose**: Create summary from meeting notes

**Actions:**
1. Ask for Input (Meeting notes)
2. Summarize Text (AI summary)
3. Create Note
   - Title: "Meeting Summary"
   - Content: [Summary]
4. Create Multiple Activities from Note (extract action items)
5. Show Notification (summary and task count)

**Siri Command**: "Hey Siri, meeting summary"

**Use Case**: Post-meeting processing

---

### Example 15: AI Task Suggestions

**Purpose**: Get personalized task suggestions

**Actions:**
1. List Activities (current tasks)
2. List Projects (current projects)
3. Compile context
4. Get Activity Suggestions (with context)
5. Show Notification (suggestions)

**Siri Command**: "Hey Siri, suggest tasks"

**Use Case**: When you need ideas for what to work on

---

### Example 16: Note to Tasks Converter

**Purpose**: Convert note content into actionable tasks

**Actions:**
1. List Notes
2. Choose from List
3. Get Note Details (chosen note)
4. Create Multiple Activities from Note (AI extraction)
5. Show Notification (task count)

**Siri Command**: "Hey Siri, tasks from note"

**Use Case**: Converting meeting notes or ideas into tasks

---

## Automation Examples

### Example 17: Email to Task

**Purpose**: Create task from email content

**Actions:**
1. Get Latest Emails (Shortcuts action)
2. Ask to Choose Email
3. Get Contents of Email
4. Summarize Text (AI)
5. Generate Activity Title (AI)
6. Create Activity
7. Show Notification

**Automation**: Run from Share Sheet when viewing email

**Use Case**: Quick task creation from emails

---

### Example 18: Calendar Event to Task

**Purpose**: Create task from calendar event

**Actions:**
1. Get Upcoming Events
2. Choose from List
3. Get Event Details
4. Create Activity (from event title)
5. Set due date (from event date)
6. Show Notification

**Automation**: Run when calendar event is created

**Use Case**: Automatically create tasks for events

---

### Example 19: Daily Task Reminder

**Purpose**: Reminder to check tasks

**Actions:**
1. List Activities
2. Filter incomplete tasks
3. Count Items
4. If count > 0:
   - Show Notification ("You have X tasks")
   - List top 5 tasks
5. Else:
   - Show Notification ("All done!")

**Automation**: Run at 9:00 AM, 2:00 PM, 5:00 PM

**Use Case**: Regular task check-ins

---

### Example 20: Weekly Report Generator

**Purpose**: Generate weekly productivity report

**Actions:**
1. List Activities (all time)
2. Filter completed this week
3. Count Items
4. List Projects
5. For Each Project:
   - Get Project Statistics
6. Calculate metrics
7. Format as report
8. Send Email (or save to file)

**Automation**: Run every Friday at 6:00 PM

**Use Case**: Weekly productivity tracking

---

## Complex Workflow Examples

### Example 21: Project Kickoff Workflow

**Purpose**: Complete project setup process

**Actions:**
1. Ask for Project Name
2. Ask for Project Description
3. Ask for Initial Tasks (one per line)
4. Create Project
5. Split Text (tasks)
6. For Each Task:
   - Create Activity
   - Add Task to Project
   - Set Priority (ask or default)
7. Get Project Statistics
8. Show Notification (project created with X tasks)

**Siri Command**: "Hey Siri, new project setup"

**Use Case**: Starting major projects

---

### Example 22: Task Prioritization Workflow

**Purpose**: Review and reprioritize tasks

**Actions:**
1. List Activities
2. For Each Task:
   - Show task details
   - Ask for new priority
   - Update Task Priority (if changed)
3. Show Notification (prioritization complete)

**Siri Command**: "Hey Siri, prioritize tasks"

**Use Case**: Weekly task reorganization

---

## Tips for Customization

### Adjusting Examples

1. **Change Parameters**: Modify input prompts
2. **Add Actions**: Extend workflows with more steps
3. **Add Conditions**: Use "If" statements for logic
4. **Change Automation**: Set different triggers
5. **Modify Output**: Change notification format

### Combining Examples

Merge multiple examples:
- Morning Routine + Task Suggestions
- Project Report + Meeting Prep
- Smart Task + Priority Setting

### Sharing Shortcuts

1. Right-click shortcut
2. Select "Share"
3. Export as file
4. Send to team members

---

## Installation Instructions

### For Each Example

1. Open Shortcuts app
2. Create new shortcut
3. Add actions in order
4. Configure parameters
5. Test shortcut
6. Set Siri phrase (optional)
7. Set automation (optional)

### Quick Setup

Most examples require:
- SiriMacApp installed
- Shortcuts app access
- Optional: Siri access for voice commands

---

**Note**: These examples are templates. Customize them to fit your workflow!

**Last Updated**: 2025-01-22  
**Version**: 1.0

