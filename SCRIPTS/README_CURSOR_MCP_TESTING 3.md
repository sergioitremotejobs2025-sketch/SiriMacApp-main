# Cursor MCP Testing Automation

Quick reference guide for the automated Cursor MCP connection testing scripts.

## Quick Start

```bash
# 1. Setup environment (first time only)
make setup-cursor-test-env

# 2. Run all tests
make test-cursor

# 3. Check results
open test-results/cursor-mcp/test-report.html
```

## Available Commands

### Using Make (Recommended)

```bash
make test-cursor              # Run all tests
make test-cursor-quick       # Run quick subset
make test-cursor-verbose      # Detailed output
make test-cursor-coverage     # With code coverage
make test-cursor-single TEST=testCursorConnection_ShouldCompleteInitialization
make setup-cursor-test-env    # Verify environment
```

### Using Scripts Directly

```bash
# Run all tests
./Scripts/test_cursor_mcp.sh

# Run specific category
./Scripts/test_cursor_mcp.sh --connection
./Scripts/test_cursor_mcp.sh --tools
./Scripts/test_cursor_mcp.sh --resources
./Scripts/test_cursor_mcp.sh --e2e
./Scripts/test_cursor_mcp.sh --quick

# With options
./Scripts/test_cursor_mcp.sh --verbose
./Scripts/test_cursor_mcp.sh --coverage
./Scripts/test_cursor_mcp.sh --output-dir /custom/path

# Format results
./Scripts/format_cursor_test_results.sh test-results/cursor-mcp/test-output.txt
```

## Test Categories

- **`--all`** (default): All 10 test cases
- **`--connection`**: Connection and initialization tests
- **`--tools`**: Tool discovery and execution tests
- **`--resources`**: Resource access tests
- **`--e2e`**: End-to-end real-world flow test
- **`--quick`**: Fast subset for quick validation

## Output Files

After running tests, check `test-results/cursor-mcp/`:

- `test-output.txt` - Raw test output
- `test-results.json` - JSON summary
- `test-report.html` - HTML formatted report
- `test-run.log` - Execution log
- `junit-results.xml` - JUnit format (if formatted)

## CI/CD Integration

Tests run automatically via GitHub Actions:
- On pull requests (when MCP files change)
- On pushes to main/develop
- Nightly at 2 AM UTC

See `.github/workflows/test-cursor-mcp.yml` for details.

## Troubleshooting

### Port Already in Use

```bash
# Find process using port
lsof -i :3000

# Tests will automatically use available ports in range 9000-9999
```

### Tests Not Discovered

```bash
# Clean and rebuild
swift package clean
swift build
swift test --list-tests | grep CursorConnection
```

### Setup Script Issues

The setup script may warn about test discovery - this is normal on first run. Tests will be discoverable after the first build.

## Documentation

Full documentation: `docs/testing/CURSOR_MCP_TESTING.md`

