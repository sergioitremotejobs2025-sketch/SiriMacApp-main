# Cursor Control Guide

## Overview

This guide provides comprehensive documentation for controlling the Cursor IDE (code editor) through Siri voice commands. With this feature, you can open files, create new files, insert text, execute commands, navigate code, and manage windows entirely hands-free using voice commands.

**Note**: This feature requires:
- macOS 13.0 or later
- Cursor IDE installed on your Mac
- Accessibility permission granted to SiriMacApp
- Siri enabled and configured on your Mac

---

## Table of Contents

1. [Setup and Prerequisites](#setup-and-prerequisites)
2. [File Operations](#file-operations)
3. [Text Editing](#text-editing)
4. [Navigation](#navigation)
5. [Command Execution](#command-execution)
6. [Window Management](#window-management)
7. [Utility Commands](#utility-commands)
8. [Tips and Best Practices](#tips-and-best-practices)
9. [Troubleshooting](#troubleshooting)

---

## Setup and Prerequisites

### 1. Install Cursor IDE

Before using Cursor control features, ensure Cursor IDE is installed on your Mac:

1. Download Cursor from [cursor.sh](https://cursor.sh) or the Mac App Store
2. Install and launch Cursor at least once to complete setup
3. Verify Cursor is accessible at `/Applications/Cursor.app` (or your custom location)

### 2. Grant Accessibility Permission

SiriMacApp requires Accessibility permission to control Cursor:

1. Open **System Settings** (or System Preferences on older macOS)
2. Navigate to **Privacy & Security** → **Accessibility**
3. Find **SiriMacApp** in the list
4. Enable the toggle next to SiriMacApp
5. If prompted, enter your administrator password

**Important**: Without this permission, all Cursor control commands will fail with a permission error.

### 3. Verify Siri is Enabled

1. Open **System Settings** → **Siri & Spotlight**
2. Ensure Siri is enabled
3. Configure your preferred activation method (voice or keyboard shortcut)

### 4. Test Basic Functionality

Try a simple command to verify everything is working:

> **"Hey Siri, launch Cursor"**

If Cursor launches, your setup is complete! If not, see the [Troubleshooting](#troubleshooting) section.

---

## File Operations

### Open File in Cursor

Open an existing file in Cursor, optionally at a specific line number.

**Commands:**
- **"Hey Siri, open file [file path] in Cursor"**
- **"Hey Siri, open [file path] in Cursor"**
- **"Hey Siri, open [file path] at line [number] in Cursor"**

**Examples:**
- "Hey Siri, open file `/Users/me/project/src/main.swift` in Cursor"
- "Hey Siri, open `main.swift` in Cursor"
- "Hey Siri, open `~/Documents/notes.txt` in Cursor"
- "Hey Siri, open `src/utils.js` at line 42 in Cursor"

**Path Formats Supported:**
- Absolute paths: `/Users/username/project/file.swift`
- Tilde paths: `~/Documents/file.txt`
- Relative paths: `src/components/Button.tsx` (relative to workspace or current file)

**Note**: If the file is already open, Cursor will switch to that tab. If you specify a line number, the cursor will jump to that line.

---

### Create New File in Cursor

Create a new file in a specified directory.

**Commands:**
- **"Hey Siri, create file [file name] in Cursor"**
- **"Hey Siri, create file [file name] in [directory path] in Cursor"**
- **"Hey Siri, new file [file name] in Cursor"**

**Examples:**
- "Hey Siri, create file `test.py` in Cursor"
- "Hey Siri, create file `Helper.swift` in `/Users/me/project/src` in Cursor"
- "Hey Siri, new file `README.md` in `~/Projects/myapp` in Cursor"

**Behavior:**
- Creates a new file with the specified name
- Opens the file in a new editor tab
- The file is saved automatically when created
- If the directory doesn't exist, the operation will fail

---

### Open Folder/Project in Cursor

Open a folder or project directory in Cursor.

**Commands:**
- **"Hey Siri, open folder [folder path] in Cursor"**
- **"Hey Siri, open project [folder path] in Cursor"**
- **"Hey Siri, open folder [folder path] in Cursor"**

**Examples:**
- "Hey Siri, open folder `/Users/me/Projects/myapp` in Cursor"
- "Hey Siri, open project `~/Work/company-project` in Cursor"
- "Hey Siri, open folder `Documents/Code/javascript-app` in Cursor"

**Behavior:**
- Opens the folder as a workspace in Cursor
- If a folder is already open, Cursor may open it in a new window
- Opens in a new window if Cursor is not already running

---

## Text Editing

### Insert Text in Cursor

Insert text at the current cursor position or in a specific file.

**Commands:**
- **"Hey Siri, insert text [text] in Cursor"**
- **"Hey Siri, insert [text] in Cursor"**
- **"Hey Siri, type [text] in Cursor"**
- **"Hey Siri, insert [text] in [file path] in Cursor"**

**Examples:**
- "Hey Siri, insert text `console.log('Hello World')` in Cursor"
- "Hey Siri, insert `function example() {` in Cursor"
- "Hey Siri, type `// TODO: Add error handling` in `src/main.js` in Cursor"

**Tips:**
- Text is inserted at the current cursor position in the active editor
- If you specify a file path, the file must be open or will be opened automatically
- For multi-line text, use natural pauses or speak line by line
- Special characters and code syntax are preserved

---

### Search in Cursor

Open the search panel and search for text in the current file or project.

**Commands:**
- **"Hey Siri, search for [query] in Cursor"**
- **"Hey Siri, search [query] in Cursor"**
- **"Hey Siri, find [query] in Cursor"**

**Examples:**
- "Hey Siri, search for `function` in Cursor"
- "Hey Siri, search `TODO` in Cursor"
- "Hey Siri, find `error` in Cursor"

**Behavior:**
- Opens the search panel (Cmd+F equivalent)
- Enters the search query
- Highlights matches in the current file
- You can use Cursor's search UI to navigate between matches

---

### Replace Text in Cursor

Find and replace text in the current editor.

**Commands:**
- **"Hey Siri, replace [search text] with [replace text] in Cursor"**
- **"Hey Siri, find and replace [search text] with [replace text] in Cursor"**
- **"Hey Siri, replace text [search text] with [replace text] in Cursor"**

**Examples:**
- "Hey Siri, replace `var` with `let` in Cursor"
- "Hey Siri, find and replace `oldFunction` with `newFunction` in Cursor"
- "Hey Siri, replace text `console.log` with `logger.info` in Cursor"

**Behavior:**
- Opens the search and replace panel
- Enters the search and replace terms
- Shows matches (you may need to confirm replacement manually)
- Works on the current file or active editor

**Note**: For safety, the replace operation opens the search/replace UI rather than automatically replacing all occurrences. This allows you to review matches before replacing.

---

## Navigation

### Go to Line Number

Navigate to a specific line number in the current file or a specified file.

**Commands:**
- **"Hey Siri, go to line [number] in Cursor"**
- **"Hey Siri, navigate to line [number] in Cursor"**
- **"Hey Siri, go to line [number] in [file path] in Cursor"**

**Examples:**
- "Hey Siri, go to line 42 in Cursor"
- "Hey Siri, navigate to line 100 in Cursor"
- "Hey Siri, go to line 15 in `src/main.js` in Cursor"

**Behavior:**
- Jumps the cursor to the specified line number
- If a file path is specified, opens the file first (if not already open)
- Scrolls the view to show the line

---

### Go to Definition

Navigate to the definition of the symbol at the cursor position.

**Commands:**
- **"Hey Siri, go to definition in Cursor"**
- **"Hey Siri, find definition in Cursor"**
- **"Hey Siri, show definition in Cursor"**

**Examples:**
- "Hey Siri, go to definition in Cursor"
- "Hey Siri, find definition in Cursor"

**Behavior:**
- Requires the cursor to be positioned on a symbol (function name, variable, etc.)
- Opens the definition in the same window or a new editor tab
- Works with most programming languages supported by Cursor

**Note**: Language server must be running and configured for this to work. Ensure your language extension is installed in Cursor.

---

### Find References

Find all references to the symbol at the cursor position.

**Commands:**
- **"Hey Siri, find references in Cursor"**
- **"Hey Siri, search references in Cursor"**
- **"Hey Siri, show references in Cursor"**

**Examples:**
- "Hey Siri, find references in Cursor"
- "Hey Siri, search references in Cursor"

**Behavior:**
- Opens the References panel showing all usages of the current symbol
- Requires the cursor to be positioned on a symbol
- Works with most programming languages supported by Cursor

---

## Command Execution

### Execute Command Palette Command

Execute a command from Cursor's command palette.

**Commands:**
- **"Hey Siri, execute command [command name] in Cursor"**
- **"Hey Siri, run command [command name] in Cursor"**
- **"Hey Siri, execute [command name] in Cursor"**

**Examples:**
- "Hey Siri, execute command `Git: Commit` in Cursor"
- "Hey Siri, run command `Format Document` in Cursor"
- "Hey Siri, execute `View: Toggle Terminal` in Cursor"

**Common Commands:**
- `Git: Commit` - Stage and commit changes
- `Format Document` - Format the current file
- `View: Toggle Terminal` - Show/hide integrated terminal
- `File: Save All` - Save all open files
- `View: Toggle Sidebar` - Show/hide sidebar
- `Search: Find in Files` - Search across all files

**Tips:**
- Use the exact command name as it appears in Cursor's command palette
- Command names are case-sensitive
- Some commands may require additional interaction (e.g., commit dialog)

---

### Run Terminal Command

Execute a command in Cursor's integrated terminal.

**Commands:**
- **"Hey Siri, run [command] in Cursor terminal"**
- **"Hey Siri, execute [command] in Cursor terminal"**
- **"Hey Siri, run command [command] in Cursor terminal"**

**Examples:**
- "Hey Siri, run `npm install` in Cursor terminal"
- "Hey Siri, execute `git status` in Cursor terminal"
- "Hey Siri, run command `python main.py` in Cursor terminal"

**Behavior:**
- Opens the integrated terminal if it's not already visible
- Executes the command in the terminal
- Terminal output is visible in Cursor's terminal panel

**Note**: Complex commands with pipes, redirects, or multiple steps may need to be executed in parts or manually.

---

## Window Management

### Switch Tab

Switch to a different editor tab by name or index.

**Commands:**
- **"Hey Siri, switch to tab [name or number] in Cursor"**
- **"Hey Siri, go to tab [name or number] in Cursor"**
- **"Hey Siri, switch tab [name or number] in Cursor"**

**Examples:**
- "Hey Siri, switch to tab `main.swift` in Cursor"
- "Hey Siri, go to tab 2 in Cursor"
- "Hey Siri, switch tab `index.html` in Cursor"

**Tips:**
- Use the file name to switch to a specific tab
- Use numbers (1, 2, 3, etc.) to switch by tab index (left to right)
- Tab names are case-sensitive

---

### Close Tab

Close the current tab or a specific tab.

**Commands:**
- **"Hey Siri, close tab in Cursor"**
- **"Hey Siri, close current tab in Cursor"**
- **"Hey Siri, close tab [name] in Cursor"**

**Examples:**
- "Hey Siri, close tab in Cursor"
- "Hey Siri, close current tab in Cursor"
- "Hey Siri, close tab `temp.py` in Cursor"

**Note**: If a file has unsaved changes, Cursor may prompt for confirmation before closing.

---

### New Window

Open a new Cursor window.

**Commands:**
- **"Hey Siri, new window in Cursor"**
- **"Hey Siri, open new window in Cursor"**
- **"Hey Siri, create new window in Cursor"**

**Examples:**
- "Hey Siri, new window in Cursor"
- "Hey Siri, open new window in Cursor"

**Behavior:**
- Opens a new Cursor window
- New window starts empty (no files open)
- You can then open files or folders in the new window

---

## Utility Commands

### Launch Cursor

Launch Cursor IDE if it's not already running.

**Commands:**
- **"Hey Siri, launch Cursor"**
- **"Hey Siri, open Cursor"**
- **"Hey Siri, start Cursor"**

**Examples:**
- "Hey Siri, launch Cursor"
- "Hey Siri, open Cursor"

**Behavior:**
- Launches Cursor application if not running
- Activates Cursor if already running
- Brings Cursor to the foreground

**Note**: Most other Cursor commands will automatically launch Cursor if needed, so this command is mainly useful for just opening Cursor.

---

### Save File

Save the currently active file.

**Commands:**
- **"Hey Siri, save file in Cursor"**
- **"Hey Siri, save in Cursor"**
- **"Hey Siri, save current file in Cursor"**

**Examples:**
- "Hey Siri, save file in Cursor"
- "Hey Siri, save in Cursor"

**Behavior:**
- Saves the currently active file (Cmd+S equivalent)
- If the file is new/unsaved, Cursor may prompt for a save location
- Only saves the active tab, not all open files

---

### Format Document

Format the current file using Cursor's formatter.

**Commands:**
- **"Hey Siri, format document in Cursor"**
- **"Hey Siri, format code in Cursor"**
- **"Hey Siri, format file in Cursor"**

**Examples:**
- "Hey Siri, format document in Cursor"
- "Hey Siri, format code in Cursor"

**Behavior:**
- Formats the entire current file
- Uses the formatter configured for the file's language
- Requires a formatter extension to be installed (e.g., Prettier, Black, SwiftFormat)

---

## Tips and Best Practices

### 1. Path Resolution

Cursor control supports intelligent path resolution:

- **Relative paths**: Resolved relative to the current file's directory or workspace root
- **Tilde paths**: `~/Documents/file.txt` is expanded to your home directory
- **File names only**: If you just say "main.swift", Cursor will search for it in the current workspace

**Best Practice**: Be as specific as possible with file paths to avoid ambiguity.

### 2. Context Awareness

The system is context-aware and can:
- Detect the currently open file
- Resolve relative paths from the workspace root
- Understand project structure

This means you can use shorter, more natural commands like:
- "Open `utils.js`" (if it's in your workspace)
- "Go to line 10" (in the current file)

### 3. Voice Command Clarity

For best results:
- **Speak clearly** and at a normal pace
- **Pause between parameters** when commands have multiple parts
- **Use quotes mentally** for file paths and text (Siri will parse them)
- **Be specific** with command names and file paths

### 4. Command Combinations

You can combine multiple operations in sequence:
1. "Open file `main.py` in Cursor"
2. "Go to line 50 in Cursor"
3. "Insert text `print('Hello')` in Cursor"
4. "Save file in Cursor"

### 5. Error Handling

If a command fails:
- Check that Cursor is installed and accessible
- Verify Accessibility permission is granted
- Ensure file paths are correct
- Check that Cursor is running (most commands will auto-launch, but some may fail)

### 6. Performance

- **First command** after launching Cursor may take a moment (Cursor needs to initialize)
- **Large files** may take longer to open
- **Complex operations** like "find references" depend on language server performance

---

## Troubleshooting

### Issue: "Cursor is not installed" Error

**Symptoms**: Commands fail with "Cursor is not installed" or "application not found"

**Solutions**:
1. Verify Cursor is installed at `/Applications/Cursor.app`
2. Check if Cursor is accessible: Open Finder and navigate to Applications
3. If installed in a custom location, the system should auto-detect it, but you may need to reinstall
4. Reinstall Cursor if the bundle identifier doesn't match

### Issue: "Permission denied" Error

**Symptoms**: Commands fail with permission errors

**Solutions**:
1. Go to **System Settings** → **Privacy & Security** → **Accessibility**
2. Ensure **SiriMacApp** is enabled (toggle ON)
3. If it's already enabled, toggle it OFF and ON again
4. Restart SiriMacApp after granting permission
5. Restart your Mac if the issue persists

### Issue: Commands Don't Execute

**Symptoms**: Siri acknowledges the command but nothing happens in Cursor

**Solutions**:
1. Verify Cursor is running (check the Dock or Activity Monitor)
2. Ensure Cursor window is active (click on it once)
3. Check if Cursor is responding (try using keyboard shortcuts manually)
4. Restart Cursor and try again
5. Check Console.app for error messages from SiriMacApp

### Issue: File Not Found Errors

**Symptoms**: "File not found" errors when opening files

**Solutions**:
1. Verify the file path is correct (check spelling and path separators)
2. Use absolute paths for files outside your workspace
3. Ensure the file exists (check in Finder)
4. Check file permissions (ensure the file is readable)
5. Try using quotes around paths with spaces: "`/Users/me/My Project/file.swift`"

### Issue: Text Insertion Not Working

**Symptoms**: Insert text commands don't insert anything

**Solutions**:
1. Ensure an editor tab is active (click in the editor)
2. Verify the cursor is positioned where you want text inserted
3. Check if the file is read-only
4. Try opening the file explicitly first, then inserting text
5. Ensure Cursor is the active/focused application

### Issue: Command Palette Commands Not Found

**Symptoms**: "Command not found" when executing command palette commands

**Solutions**:
1. Use the exact command name as shown in Cursor's command palette (Cmd+Shift+P)
2. Check if the command requires an extension to be installed
3. Verify the command is available in the current context (some commands only work with specific file types)
4. Try the command manually in Cursor first to verify it works

### Issue: Slow Performance

**Symptoms**: Commands take a long time to execute

**Solutions**:
1. Close unnecessary Cursor windows or tabs
2. Check system resources (Activity Monitor)
3. Disable heavy extensions temporarily
4. Restart Cursor if it's been running for a long time
5. Large files naturally take longer to open

### Issue: Terminal Commands Not Executing

**Symptoms**: Terminal commands don't run or produce no output

**Solutions**:
1. Ensure Cursor's integrated terminal is visible
2. Check if the terminal is ready (prompt is visible)
3. Verify the command syntax is correct
4. Some commands may require shell configuration (bash/zsh profile)
5. Check terminal output manually in Cursor

### General Troubleshooting Steps

If you continue to experience issues:

1. **Restart Services**:
   - Quit and reopen Cursor
   - Quit and reopen SiriMacApp
   - Restart Siri (disable and enable in System Settings)

2. **Verify Setup**:
   - Check all prerequisites are met (Cursor installed, permissions granted)
   - Verify macOS version (13.0+ required)
   - Ensure Siri is working for other commands

3. **Check Logs**:
   - Open Console.app
   - Filter for "SiriMacApp" to see error messages
   - Look for accessibility or permission-related errors

4. **Re-grant Permissions**:
   - Remove SiriMacApp from Accessibility list
   - Re-add it and grant permission
   - Restart both applications

5. **Contact Support**:
   - Note the exact error message
   - Record the command you tried
   - Check Console.app logs for detailed errors

---

## Additional Resources

- **Siri Commands Reference**: See [Siri_Commands_Reference.md](./Siri_Commands_Reference.md) for all available Siri commands
- **Cursor Documentation**: Visit [cursor.sh/docs](https://cursor.sh/docs) for Cursor IDE documentation
- **macOS Accessibility**: Learn about macOS accessibility features in System Settings

---

## Command Quick Reference

### File Operations
- `Open file [path] in Cursor` - Open a file
- `Create file [name] in Cursor` - Create new file
- `Open folder [path] in Cursor` - Open workspace

### Text Operations
- `Insert [text] in Cursor` - Insert text
- `Search for [query] in Cursor` - Search text
- `Replace [old] with [new] in Cursor` - Find and replace

### Navigation
- `Go to line [number] in Cursor` - Jump to line
- `Go to definition in Cursor` - Navigate to definition
- `Find references in Cursor` - Find all usages

### Commands
- `Execute command [name] in Cursor` - Run command palette command
- `Run [command] in Cursor terminal` - Run terminal command

### Window Management
- `Switch to tab [name] in Cursor` - Change active tab
- `Close tab in Cursor` - Close current tab
- `New window in Cursor` - Open new window

### Utilities
- `Launch Cursor` - Start Cursor
- `Save file in Cursor` - Save current file
- `Format document in Cursor` - Format code

---

**Last Updated**: January 2025  
**Version**: 1.0  
**Compatible with**: Cursor IDE (all versions), macOS 13.0+

