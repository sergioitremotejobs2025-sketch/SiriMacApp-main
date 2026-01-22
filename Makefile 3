# Makefile for SiriMacApp
# Provides convenient targets for common development tasks

.PHONY: help test-cursor test-cursor-single test-cursor-verbose test-cursor-coverage test-cursor-quick setup-cursor-test-env

# Default target
help:
	@echo "SiriMacApp Development Makefile"
	@echo ""
	@echo "Available targets:"
	@echo "  test-cursor              Run all Cursor MCP connection tests"
	@echo "  test-cursor-single        Run a specific Cursor test (TEST=TestName)"
	@echo "  test-cursor-verbose      Run Cursor tests with detailed output"
	@echo "  test-cursor-coverage     Run Cursor tests with code coverage"
	@echo "  test-cursor-quick        Run quick subset of Cursor tests"
	@echo "  setup-cursor-test-env    Setup test environment and verify prerequisites"
	@echo ""
	@echo "Examples:"
	@echo "  make test-cursor"
	@echo "  make test-cursor-single TEST=testCursorConnection_ShouldCompleteInitialization"
	@echo "  make test-cursor-verbose"

# Setup test environment
setup-cursor-test-env:
	@echo "Setting up Cursor MCP test environment..."
	@./Scripts/setup_cursor_test_env.sh

# Run all Cursor MCP tests
test-cursor:
	@echo "Running all Cursor MCP connection tests..."
	@./Scripts/test_cursor_mcp.sh --all

# Run a specific test
test-cursor-single:
ifndef TEST
	@echo "Error: TEST variable not set"
	@echo "Usage: make test-cursor-single TEST=testCursorConnection_ShouldCompleteInitialization"
	@exit 1
endif
	@echo "Running Cursor test: $(TEST)"
	@swift test --filter "CursorConnectionTests/$(TEST)"

# Run tests with verbose output
test-cursor-verbose:
	@echo "Running Cursor MCP tests with verbose output..."
	@./Scripts/test_cursor_mcp.sh --verbose --all

# Run tests with code coverage
test-cursor-coverage:
	@echo "Running Cursor MCP tests with code coverage..."
	@./Scripts/test_cursor_mcp.sh --coverage --all

# Run quick subset of tests
test-cursor-quick:
	@echo "Running quick Cursor MCP tests..."
	@./Scripts/test_cursor_mcp.sh --quick

# Run specific test category
test-cursor-connection:
	@./Scripts/test_cursor_mcp.sh --connection

test-cursor-tools:
	@./Scripts/test_cursor_mcp.sh --tools

test-cursor-resources:
	@./Scripts/test_cursor_mcp.sh --resources

test-cursor-e2e:
	@./Scripts/test_cursor_mcp.sh --e2e

