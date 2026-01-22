# MCP Integration Current Status

## Issue Report

**Problem**: Cursor shows "Loading tools" indefinitely with yellow status indicator.

**Root Cause**: The MCP server uses stdio transport designed for command-line subprocesses, but SiriMacApp is a GUI application. When running as a GUI app:
- `FileHandle.standardInput` is not connected to anything meaningful
- The `listenForMessages()` function receives no data from stdin
- Cursor can't establish a proper connection

## Technical Details

### Current Architecture Flaw

The MCP server implementation:
1. Creates an `MCPStdioTransport` instance
2. Calls `startListening()` which spawns a `Task` to read from `stdin.availableData`
3. In a GUI app, stdin is either closed or not connected to anything
4. The listening loop receives empty data and just sleeps
5. Cursor never receives responses to its initialization requests

### The MCP Protocol Expectation

According to the Model Context Protocol specification:
- Stdio transport is for **subprocess-based servers** (command-line tools)
- Cursor expects to spawn your server as: `cursor mcp --command "your-tool" --args []`
- The subprocess communicates via stdin/stdout pipes
- This doesn't work for GUI applications

## Solutions

### Option 1: Use HTTP Transport (Recommended)

Implement proper HTTP server mode for MCP:

```swift
// In MCPServer.start()
if configuration.transportType == .http {
    let httpTransport = MCPHTTPServerTransport(port: configuration.serverPort)
    // Wire up to URLSession or a proper HTTP server library
    // Implement GET /mcp endpoint
    // Handle POST requests with MCP messages
}
```

**Configuration for Cursor**:
```json
{
  "mcpServers": {
    "SiriMacApp": {
      "url": "http://localhost:3000/mcp"
    }
  }
}
```

**Requirements**:
- Need to implement actual HTTP server (URLSession or similar)
- Handle POST requests from Cursor
- Parse MCP messages from HTTP body
- Return MCP responses as HTTP responses

### Option 2: Create Separate CLI Binary

Extract MCP functionality into a separate command-line tool:

1. Create `Sources/SiriMacAppCLI/` with minimal dependencies
2. Share only the data models and business logic
3. Keep SwiftUI out of the CLI version
4. Build two targets: `SiriMacApp` (GUI) and `SiriMacAppCLI` (headless)

**Configuration for Cursor**:
```json
{
  "mcpServers": {
    "SiriMacApp": {
      "command": "/usr/local/bin/sirimacapp-mcp-server",
      "args": []
    }
  }
}
```

**Requirements**:
- Significant refactoring to separate UI from business logic
- Create adapter layer between managers and MCP handlers
- Minimal SwiftUI dependencies in CLI

### Option 3: Use Cursor's HTTP Support

If Cursor supports HTTP-based MCP servers (needs verification):
- Implement HTTP server mode as in Option 1
- Configure with URL instead of command

## Immediate Workaround

**There is no working workaround** for connecting Cursor to SiriMacApp's MCP server in the current architecture. The in-app MCP Settings tab shows the server is running, but it cannot actually receive connections from Cursor.

## Recommended Next Steps

1. **Implement HTTP Server Mode** (Option 1):
   - Use URLSession or a lightweight HTTP server library
   - Wire up MCP message handling to HTTP endpoints
   - Test with Cursor HTTP mode (if supported)

2. **If HTTP mode not supported**:
   - Begin architectural refactoring for Option 2
   - Extract core managers from SwiftUI dependencies
   - Create CLI wrapper

3. **Alternative**: Use the in-app MCP Settings tab for internal monitoring only until external connectivity is implemented

## Files to Modify

### For HTTP Mode:
- `Sources/SiriMacApp/MCPIntegration/Server/MCPServer.swift` - Add HTTP transport support
- `Sources/SiriMacApp/MCPIntegration/Transport/MCPHTTPServerTransport.swift` - Implement real HTTP server
- `Sources/SiriMacApp/MCPIntegration/MCPManager.swift` - Add transport selection
- `Sources/SiriMacApp/Views/MCPSettingsView.swift` - Add HTTP transport option

### For CLI Mode:
- Create `Sources/SiriMacAppCLI/` directory
- Refactor `TaskManager`, `ProjectManager`, `NoteManager`, `AIManager` to remove SwiftUI dependencies
- Create adapter layer
- Update `Package.swift` with new targets

## Testing

Once implemented:
1. Start SiriMacApp in server mode
2. Configure Cursor's `mcp.json`
3. Verify connection in Cursor's MCP panel
4. Test calling tools from Cursor's AI chat
5. Verify responses appear correctly

## References

- [Model Context Protocol Specification](https://modelcontextprotocol.io)
- Current implementation: `Sources/SiriMacApp/MCPIntegration/`
- MCP Settings UI: `Sources/SiriMacApp/Views/MCPSettingsView.swift`

