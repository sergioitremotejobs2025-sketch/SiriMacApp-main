# Cursor IDE Control Tab - User Guide

## Overview

The Cursor IDE Control Tab provides a graphical user interface for controlling the Cursor IDE application through SiriMacApp. This tab allows you to manage Cursor, perform file operations, edit text, execute commands, navigate code, and manage windows and tabs—all from within SiriMacApp.

## Features

### Application Status
- **Installation Status**: Displays whether Cursor IDE is installed on your system
- **Running Status**: Shows if Cursor is currently running
- **Launch Button**: Launch Cursor IDE if it's not running
- **Activate Button**: Bring Cursor to the foreground
- **Refresh Status**: Manually refresh the status information

### Permission Management
- **Accessibility Permission Status**: Shows whether accessibility permission is granted
- **Request Permission Button**: Opens System Settings to grant accessibility permission
- **Permission Monitoring**: Automatically monitors permission status changes

### Context Awareness
- **Current Workspace**: Displays the active workspace/project root directory
- **Current File**: Shows the currently open file in Cursor
- **Automatic Updates**: Context information updates automatically every 2 seconds

### File Operations

#### Open File
1. Enter the file path in the "File path" field
2. (Optional) Enter a line number to navigate to a specific line
3. Click "Open File"
4. The file will open in Cursor at the specified line (if provided)

#### Create File
1. Enter the directory path where the file should be created
2. Enter the file name
3. Click "Create File"
4. A new file will be created in the specified directory

#### Open Folder
1. Enter the folder path or use the folder picker
2. Click "Open Folder"
3. The folder will open in Cursor as a workspace

### Text Operations

#### Insert Text
1. Enter the text to insert in the multi-line text editor
2. (Optional) Enter a file path to insert into a specific file
3. Click "Insert Text"
4. The text will be inserted at the cursor position in Cursor

#### Search Text
1. Enter the search query in the "Search query" field
2. Click "Search"
3. Cursor's search functionality will be activated with your query

#### Replace Text
1. Enter the text to find in the "Search text" field
2. Enter the replacement text in the "Replace text" field
3. Click "Replace"
4. The first occurrence will be replaced (use Cursor's find/replace for multiple replacements)

### Command Execution

#### Command Palette
1. Enter the command name (e.g., "Format Document")
2. Click "Execute"
3. The command will be executed in Cursor's command palette

#### Terminal Commands
1. Enter the terminal command
2. Click "Run Terminal Command"
3. The command will be executed in Cursor's integrated terminal

#### Quick Actions
Pre-configured buttons for common commands:
- **Save**: Save the current file (Cmd+S)
- **Format Document**: Format the current document
- **Reload Window**: Reload the Cursor window
- **Toggle Terminal**: Show/hide the terminal
- **Command Palette**: Open the command palette
- **Go to File**: Quick open (Cmd+P)

### Navigation

#### Go to Line
1. Enter a line number (must be a positive integer)
2. (Optional) Enter a file path to navigate to a line in a specific file
3. Click "Go to Line"
4. The cursor will move to the specified line

#### Code Navigation
- **Go to Definition**: Navigate to the definition of the symbol at the cursor (F12)
- **Find References**: Find all references to the symbol at the cursor (Shift+F12)

**Note**: Code navigation features require Cursor to be running and focused.

### Window Management

#### Tab Management
- **Switch Tab**: Enter a tab name or index (1-9) and click "Switch Tab"
- **Close Tab**: Enter a tab name (or leave empty to close the current tab) and click "Close Tab"

#### Window Operations
- **New Window**: Create a new Cursor window (Cmd+Shift+N)

## Error Handling

The interface provides clear error messages for common issues:

- **"Cursor IDE is not installed"**: Install Cursor IDE from [cursor.sh](https://cursor.sh)
- **"Cursor IDE is not running"**: Launch Cursor first using the Launch button
- **"Accessibility permission is required"**: Grant accessibility permission in System Settings
- **"File not found"**: Verify the file path is correct
- **"Invalid parameter"**: Check your input values and try again

## Success Feedback

Success messages appear automatically after successful operations and auto-dismiss after 3 seconds. Error messages auto-dismiss after 5 seconds. You can also manually dismiss messages using the X button.

## Tips

1. **Use Path Autocomplete**: The file path fields support workspace-relative paths when a workspace is detected
2. **Keyboard Shortcuts**: Many operations can also be triggered via Siri voice commands
3. **Context Awareness**: Keep an eye on the Context section to see your current workspace and file
4. **Permission Requirements**: Ensure accessibility permission is granted for all features to work
5. **Status Updates**: The interface automatically updates status every 2 seconds when the tab is active

## Troubleshooting

### Permission Issues
If operations fail with permission errors:
1. Check the Permission section at the top of the tab
2. Click "Request Permission" to open System Settings
3. Enable accessibility permission for SiriMacApp
4. Return to the app and check the status again

### Cursor Not Responding
If Cursor doesn't respond to commands:
1. Verify Cursor is running (check the Application Status section)
2. Try activating Cursor using the "Activate Cursor" button
3. Check if Cursor is responsive by manually interacting with it
4. Restart Cursor if necessary

### File Path Issues
If file operations fail:
1. Use absolute paths when possible
2. Verify the file or directory exists
3. Check that you have permission to access the file
4. For relative paths, ensure a workspace is open in Cursor

## Related Documentation

- [Cursor Control Guide](Cursor_Control_Guide.md): Comprehensive guide to controlling Cursor via Siri voice commands
- [Siri Commands Reference](Siri_Commands_Reference.md): Complete list of all Siri commands available in SiriMacApp

