# MCP Quick Start Guide

## Current Status: In-App MCP Server

**Important**: The MCP server currently runs **within SiriMacApp only**. External connections from Cursor are not yet supported.

## Using the MCP Settings Tab

### Starting the Server

1. **Open SiriMacApp**
2. **Navigate to the "MCP Settings" tab** (next to Cursor IDE tab)
3. **Click "Start Server"**
4. Watch for the green status indicator - Server status will show "Running"

### Connection Status

**Status Indicators**:
- 🟢 Green dot = Running/Connected
- 🔴 Gray dot = Stopped/Disconnected

**Connection Status** shows the current state:
- "Not Connected" - Server is stopped
- "Server Running" - Server is active and listening
- "Connected to [endpoint]" - Client connection established

### Available Tools

Click **"Refresh"** in the Available Tools section to see all 14 MCP tools:

**Tasks**:
- `create_task`, `update_task`, `delete_task`, `list_tasks`, `complete_task`

**Projects**:
- `create_project`, `add_task_to_project`, `get_project_stats`, `list_projects`

**Notes**:
- `create_note`, `update_note`, `search_notes`, `list_notes`

**AI**:
- `summarize_text`

### Resources

Click **"Load Resources"** to see available resources:
- Task resources (all your tasks)
- Project resources (all your projects)
- Note resources (all your notes)

### Activity Log

View real-time activity in the Activity Log:
- Info messages (blue dot)
- Success messages (green dot)
- Error messages (red dot)

## Troubleshooting

### Server Won't Start

1. Check if another instance is running (close other SiriMacApp windows)
2. Look at the Error Message section for details
3. Check the Activity Log for more information

### Tools Not Loading

1. Verify server is running (green indicator)
2. Click "Refresh" button
3. Check Activity Log for errors

### Resources Not Loading

1. Ensure server is running first
2. Click "Load Resources" button
3. Check Error Message section if it fails

## Current Limitations

**What Works**:
- Starting/stopping the MCP server
- Viewing server status
- Loading available tools
- Loading resources (when server is running)
- Activity logging

**What's Not Available Yet**:
- External Cursor connections
- HTTP/WebSocket transport modes
- CLI wrapper for command-line use
- Remote connections

## Next Steps

See [MCP Cursor Connection Guide](MCP_CURSOR_CONNECTION_GUIDE.md) for information on future Cursor integration once HTTP server mode is implemented.

