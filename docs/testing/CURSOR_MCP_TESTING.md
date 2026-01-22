# Cursor MCP Connection Testing

This document provides comprehensive documentation for running and using the automated tests that verify Cursor can successfully connect to and communicate with the MCP server.

## Overview

The Cursor MCP connection tests simulate Cursor's exact connection behavior and verify that:
- Cursor can establish HTTP connections to the MCP server
- The initialization handshake completes successfully
- Tool discovery works correctly
- Tool execution works as expected
- Resource access functions properly
- Error handling is appropriate

## Quick Start

### Run All Tests

```bash
# Using the script
./Scripts/test_cursor_mcp.sh

# Using Make
make test-cursor
```

### Setup Test Environment

Before running tests for the first time, verify prerequisites:

```bash
./Scripts/setup_cursor_test_env.sh
```

## Test Organization

### Test Files

- **`CursorConnectionTests.swift`** - Main test suite with 10 test cases
- **`CursorClientSimulator.swift`** - Simulates Cursor's connection behavior
- **`CursorTestConfiguration.swift`** - Test configuration helpers
- **`HTTPMCPTestHelpers.swift`** - HTTP testing utilities
- **`MCPIntegrationTestHelper.swift`** - Integration test helpers

### Test Categories

The test suite includes:

1. **Connection Flow Tests**
   - `testCursorConnection_ShouldCompleteInitialization`
   - `testCursorConnection_WithWrongProtocolVersion_ShouldHandleGracefully`
   - `testCursorConnection_HandlesServerRestart`

2. **Tool Discovery Tests**
   - `testCursorToolDiscovery_ShouldReturnAllTools`

3. **Tool Execution Tests**
   - `testCursorToolCall_CreateTask_ShouldWork`
   - `testCursorConnection_WithInvalidToolCall_ShouldReturnError`

4. **Resource Access Tests**
   - `testCursorConnection_ResourceAccess`

5. **Concurrency Tests**
   - `testCursorConnection_ConcurrentToolCalls`

6. **End-to-End Tests**
   - `testCursorConnection_RealWorldFlow`

7. **Health Check Tests**
   - `testCursorConnection_ServerHealthCheck`

## Running Tests

### Using the Test Script

The main test runner script provides multiple options:

```bash
# Run all tests
./Scripts/test_cursor_mcp.sh --all

# Run only connection tests
./Scripts/test_cursor_mcp.sh --connection

# Run only tool-related tests
./Scripts/test_cursor_mcp.sh --tools

# Run only resource tests
./Scripts/test_cursor_mcp.sh --resources

# Run end-to-end flow test
./Scripts/test_cursor_mcp.sh --e2e

# Run quick subset of tests
./Scripts/test_cursor_mcp.sh --quick

# Run with verbose output
./Scripts/test_cursor_mcp.sh --verbose

# Run with code coverage
./Scripts/test_cursor_mcp.sh --coverage

# Specify output directory
./Scripts/test_cursor_mcp.sh --output-dir /path/to/results
```

### Using Make Targets

```bash
# Run all tests
make test-cursor

# Run specific test
make test-cursor-single TEST=testCursorConnection_ShouldCompleteInitialization

# Run with verbose output
make test-cursor-verbose

# Run with code coverage
make test-cursor-coverage

# Run quick tests
make test-cursor-quick

# Run by category
make test-cursor-connection
make test-cursor-tools
make test-cursor-resources
make test-cursor-e2e
```

### Using Swift Directly

```bash
# Run all Cursor tests
swift test --filter CursorConnectionTests

# Run specific test
swift test --filter CursorConnectionTests/testCursorConnection_ShouldCompleteInitialization

# Run with coverage
swift test --filter CursorConnectionTests --enable-code-coverage
```

## Test Results

### Output Files

After running tests, results are saved in `test-results/cursor-mcp/`:

- **`test-output.txt`** - Raw test output
- **`test-results.json`** - JSON summary report
- **`test-report.html`** - HTML formatted report
- **`test-run.log`** - Detailed execution log

### Formatting Results

Generate formatted reports from existing test output:

```bash
# Format all reports
./Scripts/format_cursor_test_results.sh test-results/cursor-mcp/test-output.txt

# Generate specific format
./Scripts/format_cursor_test_results.sh test-results/cursor-mcp/test-output.txt --format json
./Scripts/format_cursor_test_results.sh test-results/cursor-mcp/test-output.txt --format html
./Scripts/format_cursor_test_results.sh test-results/cursor-mcp/test-output.txt --format junit
./Scripts/format_cursor_test_results.sh test-results/cursor-mcp/test-output.txt --format console
```

### Viewing Results

- **HTML Report**: Open `test-results/cursor-mcp/test-report.html` in a browser
- **JSON Report**: Parse `test-results/cursor-mcp/test-results.json` programmatically
- **JUnit XML**: Import into CI tools that support JUnit format

## CI/CD Integration

### GitHub Actions

Tests run automatically on:
- Pull requests (when MCP-related files change)
- Pushes to main/develop branches
- Nightly scheduled runs (2 AM UTC)
- Manual workflow dispatch

The workflow:
1. Sets up Swift/Xcode environment
2. Caches dependencies
3. Runs setup script
4. Executes tests
5. Formats results
6. Uploads artifacts
7. Comments on PRs with results

### Local CI Simulation

Run tests locally as CI would:

```bash
# Setup environment
./Scripts/setup_cursor_test_env.sh

# Run tests with same options as CI
./Scripts/test_cursor_mcp.sh --all --output-dir ./test-results/cursor-mcp

# Format results
./Scripts/format_cursor_test_results.sh \
  ./test-results/cursor-mcp/test-output.txt \
  --format all \
  --output-dir ./test-results/cursor-mcp
```

## Troubleshooting

### Common Issues

#### Port Already in Use

**Problem**: Tests fail with "Address already in use" error.

**Solution**:
```bash
# Find process using port
lsof -i :3000

# Kill the process if needed
kill -9 <PID>

# Or wait for port to be released
# Tests include cleanup delays between runs
```

#### Tests Timeout

**Problem**: Tests fail with timeout errors.

**Solutions**:
1. Check server is starting correctly
2. Verify network connectivity
3. Increase timeout in `PortManager.waitForServer()`
4. Check for resource constraints

#### Test Failures

**Problem**: Tests fail with connection or initialization errors.

**Solutions**:
1. Verify MCP server code hasn't changed
2. Check test helper implementations
3. Review test output for specific error messages
4. Ensure test data is cleaned up between runs

#### Swift Build Errors

**Problem**: Tests can't build.

**Solutions**:
```bash
# Clean build cache
swift package clean
rm -rf .build

# Rebuild
swift build

# Verify dependencies
swift package resolve
```

### Debugging

#### Verbose Output

Run tests with verbose output to see detailed information:

```bash
./Scripts/test_cursor_mcp.sh --verbose
```

#### Check Test Logs

Review the detailed log file:

```bash
cat test-results/cursor-mcp/test-run.log
```

#### Inspect Test Output

Check raw test output:

```bash
cat test-results/cursor-mcp/test-output.txt
```

#### Run Single Test

Isolate issues by running one test:

```bash
make test-cursor-single TEST=testCursorConnection_ShouldCompleteInitialization
```

## Best Practices

### Development Workflow

1. **Run tests before committing**:
   ```bash
   make test-cursor-quick
   ```

2. **Run full suite before pushing**:
   ```bash
   make test-cursor
   ```

3. **Check test coverage**:
   ```bash
   make test-cursor-coverage
   ```

### Writing New Tests

When adding new Cursor connection tests:

1. Follow TDD principles (RED-GREEN-REFACTOR)
2. Use `CursorClientSimulator` for Cursor behavior
3. Use `MCPIntegrationTestHelper` for setup/teardown
4. Clean up test data in `tearDown`
5. Name tests descriptively: `test[Feature]_[Condition]_[ExpectedResult]`

### Test Maintenance

- Review test failures promptly
- Keep tests isolated and independent
- Update tests when MCP protocol changes
- Maintain test documentation
- Monitor test execution time

## Advanced Usage

### Custom Test Filters

Run specific test patterns:

```bash
swift test --filter CursorConnectionTests/testCursorConnection.*
```

### Parallel Execution

Tests run in parallel by default. To run sequentially:

```bash
swift test --filter CursorConnectionTests --parallel false
```

### Code Coverage

Generate coverage reports:

```bash
make test-cursor-coverage
# Coverage data is in .build/debug/codecov
```

### Integration with Other Tools

#### Pre-commit Hooks

Add to `.git/hooks/pre-commit`:

```bash
#!/bin/bash
make test-cursor-quick
```

#### Watch Mode

Run tests automatically on file changes:

```bash
# Install fswatch
brew install fswatch

# Watch and run tests
fswatch -o Sources Tests | xargs -n1 -I{} make test-cursor-quick
```

## Test Metrics

### Current Status

- **Total Tests**: 10
- **Test Categories**: 7
- **Average Duration**: < 30 seconds
- **Coverage**: Connection flow, tools, resources, errors

### Success Criteria

Tests verify:
- ✅ Cursor connection flow works end-to-end
- ✅ All 14 tools are discoverable
- ✅ Tool execution creates actual data
- ✅ Resource access functions correctly
- ✅ Error handling is appropriate
- ✅ Concurrent requests are handled
- ✅ Server restart/reconnection works

## Related Documentation

- [MCP Implementation Summary](../mcp/IMPLEMENTATION_SUMMARY.md)
- [HTTP Server Usage](../mcp/HTTP_SERVER_USAGE.md)
- [Cursor Connection Guide](../mcp/MCP_CURSOR_CONNECTION_GUIDE.md)
- [Test Suite Overview](TESTS.md)

## Support

For issues or questions:
1. Check troubleshooting section
2. Review test output and logs
3. Check related MCP documentation
4. Create an issue with test logs attached

---

**Last Updated**: $(date)
**Test Suite Version**: 1.0

