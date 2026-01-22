# Connecting Cursor to SiriMacApp MCP Server

## Current Status

**Important Limitation**: The SiriMacApp MCP server is currently implemented as an in-app service, not as a standalone command-line tool. This means it cannot be directly connected from Cursor's `mcp.json` configuration without additional setup.

## Architecture Overview

### Current Implementation
- **MCP Server**: Runs in-app via `MCPManager.shared.startServer()`
- **Transport**: Uses stdio transport designed for subprocess communication
- **Exposed Resources**: 14 MCP tools (tasks, projects, notes, AI operations)
- **UI**: MCP Settings tab available in the app

### The Problem
Cursor's `mcp.json` configuration expects to run a command-line process, but SiriMacApp is a GUI macOS app. The stdio transport implementation exists but requires a way to expose the MCP server as a standalone executable.

## Current Limitation

**The SiriMacApp codebase architecture makes it difficult to create a standalone CLI wrapper because:**
- The app uses SwiftUI throughout, including in manager dependencies
- TaskManager, ProjectManager, NoteManager, and AIManager all have SwiftUI dependencies
- Creating a headless CLI would require significant architectural refactoring
- The MCP server was designed to run in-process within the GUI app

## Proposed Solutions

### Solution 1: HTTP Server Mode (Recommended for now)

Enable HTTP transport in the MCP server to expose it as a web service that Cursor can connect to via URL.

**Configuration (when implemented)**:
```json
{
  "mcpServers": {
    "SiriMacApp": {
      "url": "http://localhost:3000/mcp"
    }
  }
}
```

**Status**: Not yet implemented but HTTP transport classes exist.

### Solution 2: Refactor for Headless Mode (Long-term)

Create a separation between UI-dependent and UI-independent code:
1. Extract core managers (TaskManager, etc.) from SwiftUI dependencies
2. Create a standalone CLI executable
3. Provide both GUI and headless modes

**Configuration (future)**:
```json
{
  "mcpServers": {
    "SiriMacApp": {
      "command": "/path/to/sirimacapp-mcp-server",
      "args": []
    }
  }
}
```

**Status**: Requires significant refactoring work.

## Available MCP Tools

Once connected, Cursor can access these 14 tools:

### Task Operations (5 tools)
- `create_task` - Create a new task with title and priority
- `update_task` - Update existing task
- `delete_task` - Delete task by ID
- `list_tasks` - List all tasks (with optional filters)
- `complete_task` - Mark task as completed

### Project Operations (4 tools)
- `create_project` - Create new project
- `add_task_to_project` - Link task to project
- `get_project_stats` - Get project statistics
- `list_projects` - List all projects

### Note Operations (4 tools)
- `create_note` - Create new note
- `update_note` - Update note content
- `search_notes` - Search notes by keyword
- `list_notes` - List all notes

### AI Operations (1 tool)
- `summarize_text` - Summarize text using AI

## Setup Instructions

**Note**: The CLI wrapper is not yet functional due to architectural constraints. Use the in-app MCP Settings tab for now.

### Current Setup: Use the In-App Server

1. **Launch SiriMacApp**
2. **Navigate to "MCP Settings" tab**
3. **Click "Start Server"**
4. The MCP server is now running in-process

**Limitation**: This currently only works within the app. External connections from Cursor are not yet supported.

### Future Setup: External Connection

Once HTTP server mode is implemented:
1. Start the MCP server in HTTP mode via the MCP Settings tab
2. Configure Cursor's `~/.cursor/mcp.json`:
```json
{
  "mcpServers": {
    "SiriMacApp": {
      "url": "http://localhost:3000/mcp"
    }
  }
}
```
3. Restart Cursor to load the configuration

## Usage Examples

### Example 1: Create a Task from Cursor

In Cursor's AI chat:
```
Create a task in SiriMacApp: "Review pull requests"
```

This calls the `create_task` tool with:
- title: "Review pull requests"
- priority: medium (default)

### Example 2: List Projects

```
Show me all my active projects in SiriMacApp
```

This calls the `list_projects` tool and returns all non-archived projects.

### Example 3: Search Notes

```
Search for notes about "meeting notes" in SiriMacApp
```

This calls the `search_notes` tool with query "meeting notes".

## Troubleshooting

### Issue: Can't connect from Cursor

**Solution**: External Cursor connections are not yet supported. The MCP server currently runs in-process within SiriMacApp only.

### Issue: "Server not starting"

**Solution**: 
1. Check the MCP Settings tab for error messages
2. Verify no other instances are running
3. Check Activity Monitor for `SiriMacApp` processes

### Issue: Tools not working

**Solution**:
1. Verify the server is running (green status indicator)
2. Check the Activity Log for errors
3. Refresh the Available Tools list

## Technical Details

### Current Architecture
- **In-Process**: MCP server runs within the SiriMacApp process
- **Protocol**: JSON-RPC 2.0 over stdio transport
- **Content-Length framing** for message boundaries
- **UTF-8 encoding** for all messages

### Transport (Current)
- **Stdio**: stdin/stdout for bidirectional communication
- **Format**: `Content-Length: <n>\r\n\r\n<message>\n`

### Server Lifecycle (Current)
1. User clicks "Start Server" in MCP Settings tab
2. MCP server starts within the GUI app
3. Server listens on stdin
4. Server responds on stdout
5. Connection persists until server is stopped

## Future Enhancements

### Planned Features
- [ ] HTTP server mode for web-based connections
- [ ] WebSocket transport for real-time updates
- [ ] Authentication support (API keys)
- [ ] Resource streaming for large datasets
- [ ] Prompts/prompt templates support
- [ ] Sampling configuration support

### Performance
- Current stdio implementation: ~10-50ms latency
- HTTP mode target: <100ms latency
- WebSocket mode target: <10ms latency for real-time

## Related Documentation

- [MCP Usage Guide](MCP_USAGE_GUIDE.md)
- [API Reference](MCP_API_REFERENCE.md)
- [Troubleshooting Guide](MCP_TROUBLESHOOTING.md)

## Support

For issues or questions:
1. Check the [Troubleshooting Guide](MCP_TROUBLESHOOTING.md)
2. Review [MCP Settings Tab](../..) in the app
3. Check MCP activity logs in the app
4. Open an issue on GitHub

