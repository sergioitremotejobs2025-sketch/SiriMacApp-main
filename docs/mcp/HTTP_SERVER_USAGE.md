# Using MCP with HTTP Server Mode

## Overview

SiriMacApp now supports HTTP-based MCP communication, allowing Cursor and other MCP clients to connect via HTTP instead of stdio. This solves the compatibility issue where GUI applications cannot properly expose stdin/stdout for subprocess communication.

## Quick Start

### 1. Start SiriMacApp

Launch the SiriMacApp application on your macOS device.

### 2. Navigate to MCP Settings

Open the "MCP Settings" tab from the main navigation bar.

### 3. Configure Server

The server is pre-configured with:
- **Transport**: HTTP (default)
- **Port**: 3000 (default)

You can change these settings if needed, but the defaults should work for most users.

### 4. Start the Server

Click the "Start Server" button. You should see:
- Connection Status: "Server Running" (green)
- Activity Log: "Server started on port 3000 using HTTP"

### 5. Configure Cursor

Your Cursor configuration at `~/.cursor/mcp.json` should look like:

```json
{
  "mcpServers": {
    "SiriMacApp": {
      "url": "http://localhost:3000/mcp"
    }
  }
}
```

**Note**: The `/mcp` endpoint path is important - don't omit it!

### 6. Restart Cursor

After configuring `mcp.json`, restart Cursor for the changes to take effect.

### 7. Verify Connection

In Cursor's AI Panel:
1. Look for "SiriMacApp" in the MCP Servers list
2. The status should show "Connected" (green) instead of "Loading tools" (yellow)
3. You should see 14 available tools for tasks, projects, notes, and AI

## Troubleshooting

### Server Won't Start

**Problem**: Clicking "Start Server" shows an error.

**Solutions**:
- Check if port 3000 is already in use: `lsof -i :3000`
- Change the port number in MCP Settings
- Check Activity Logs for specific error messages

### Cursor Shows "Loading tools" Forever

**Problem**: Cursor's SiriMacApp status remains yellow and stuck on "Loading tools".

**Solutions**:
1. Verify the server is actually running in SiriMacApp
2. Check that the URL in `mcp.json` matches exactly: `http://localhost:3000/mcp`
3. Try restarting Cursor
4. Check Cursor's MCP logs: `Cmd+Shift+U` → Select "MCP Logs"
5. Verify the port number matches in both places

### Connection Refused

**Problem**: Cursor shows connection error or refused error.

**Solutions**:
1. Ensure SiriMacApp is running and the server is started
2. Verify firewall settings aren't blocking port 3000
3. Check that `localhost:3000` is accessible: `curl http://localhost:3000/mcp`

### Tools Not Loading

**Problem**: Cursor connects but no tools are available.

**Solutions**:
1. Check Cursor's MCP logs for initialization errors
2. Verify the server is properly handling requests in SiriMacApp's Activity Logs
3. Try stopping and restarting the server in SiriMacApp

## Advanced Configuration

### Changing the Port

If you need to use a different port:

1. **In SiriMacApp**: Update the port in MCP Settings
2. **In Cursor**: Update the URL in `mcp.json`: `http://localhost:YOUR_PORT/mcp`

**Important**: Both must match!

### Using Stdio Transport

If for some reason you want to use stdio transport:

1. Change Transport to "Standard I/O" in SiriMacApp MCP Settings
2. Note: This will NOT work with Cursor from a GUI app
3. Stdio is only useful for CLI-based MCP clients

### Custom Configuration

You can customize other settings in the MCP Settings tab:
- **Timeout**: Request timeout in seconds (default: 30)
- **Max Retries**: Maximum retry attempts (default: 3)

## Testing the Connection

### Manual Test with curl

You can manually test the MCP server with curl:

```bash
# Test health
curl http://localhost:3000/mcp

# Send an initialize request
curl -X POST http://localhost:3000/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}'

# List available tools
curl -X POST http://localhost:3000/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}'
```

### Activity Logs

Monitor Activity Logs in SiriMacApp's MCP Settings tab to see:
- Server startup/shutdown events
- Incoming requests from Cursor
- Tool calls and responses
- Any errors or warnings

## Architecture

### HTTP Server Implementation

The MCP HTTP server uses:
- **Network Framework**: Apple's native networking framework
- **Swift Concurrency**: `async/await` for efficient request handling
- **JSON-RPC 2.0**: Standard protocol for MCP messages

### Request Flow

1. Cursor sends HTTP POST request to `http://localhost:3000/mcp`
2. Server parses HTTP headers and body
3. Request is deserialized from JSON to `MCPRequest`
4. Request handler processes the MCP message
5. Response is serialized and sent back via HTTP

### CORS Support

The server includes CORS headers to allow cross-origin requests:
- `Access-Control-Allow-Origin: *`
- `Access-Control-Allow-Methods: POST, OPTIONS`
- `Access-Control-Allow-Headers: Content-Type`

## Security Considerations

### Localhost Only

The server currently only listens on `localhost`, meaning:
- ✅ Safe from external access
- ✅ Works for local development
- ❌ Cannot be accessed from other machines

### Future Enhancements

Possible improvements for production use:
- TLS/SSL encryption
- Authentication tokens
- Bind to specific network interfaces
- Rate limiting
- Request logging

## References

- [Model Context Protocol Specification](https://modelcontextprotocol.io)
- [Network Framework Documentation](https://developer.apple.com/documentation/network)
- Cursor MCP Configuration: `~/.cursor/mcp.json`
- SiriMacApp MCP Settings: MCP Settings tab

## Support

If you encounter issues not covered here:
1. Check Activity Logs in SiriMacApp
2. Review Cursor's MCP Logs
3. Consult the troubleshooting guide above
4. Open an issue on GitHub with:
   - Server logs from SiriMacApp
   - Client logs from Cursor
   - Configuration files (sanitized)
   - Steps to reproduce

