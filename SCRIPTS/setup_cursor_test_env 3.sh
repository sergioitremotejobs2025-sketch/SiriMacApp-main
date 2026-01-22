#!/bin/bash

# Cursor MCP Test Environment Setup Script
# Verifies prerequisites and sets up test environment

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Functions
log() {
    echo -e "${BLUE}[SETUP]${NC} $1"
}

log_success() {
    echo -e "${GREEN}✓${NC} $1"
}

log_error() {
    echo -e "${RED}✗${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

# Check Swift
log "Checking Swift installation..."
if ! command -v swift &> /dev/null; then
    log_error "Swift is not installed or not in PATH"
    log "Please install Swift: https://www.swift.org/download/"
    exit 1
fi
SWIFT_VERSION=$(swift --version | head -n1)
log_success "Swift found: $SWIFT_VERSION"

# Check Xcode command line tools
log "Checking Xcode command line tools..."
if ! xcode-select -p &> /dev/null; then
    log_error "Xcode command line tools not found"
    log "Install with: xcode-select --install"
    exit 1
fi
log_success "Xcode command line tools found"

# Check if we're in project root
log "Verifying project structure..."
if [[ ! -f "$PROJECT_ROOT/Package.swift" ]]; then
    log_error "Not in project root (Package.swift not found)"
    exit 1
fi
log_success "Project root verified"

# Check for test directory
if [[ ! -d "$PROJECT_ROOT/Tests/SiriMacAppTests/MCPIntegration" ]]; then
    log_error "MCP Integration test directory not found"
    exit 1
fi
log_success "MCP Integration test directory found"

# Check for CursorConnectionTests
if [[ ! -f "$PROJECT_ROOT/Tests/SiriMacAppTests/MCPIntegration/CursorConnectionTests.swift" ]]; then
    log_error "CursorConnectionTests.swift not found"
    exit 1
fi
log_success "CursorConnectionTests.swift found"

# Check for test helpers
log "Checking test helpers..."
HELPER_FILES=(
    "Tests/SiriMacAppTests/MCPIntegration/TestHelpers/CursorClientSimulator.swift"
    "Tests/SiriMacAppTests/MCPIntegration/TestHelpers/CursorTestConfiguration.swift"
    "Tests/SiriMacAppTests/MCPIntegration/TestHelpers/HTTPMCPTestHelpers.swift"
    "Tests/SiriMacAppTests/MCPIntegration/TestHelpers/MCPIntegrationTestHelper.swift"
    "Tests/SiriMacAppTests/MCPIntegration/TestHelpers/PortManager.swift"
)

for file in "${HELPER_FILES[@]}"; do
    if [[ -f "$PROJECT_ROOT/$file" ]]; then
        log_success "Found: $file"
    else
        log_error "Missing: $file"
        exit 1
    fi
done

# Check port availability
log "Checking port availability..."
PORTS_TO_CHECK=(3000 9000 9001 9002)
PORT_CONFLICTS=0

for port in "${PORTS_TO_CHECK[@]}"; do
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        log_warning "Port $port is in use"
        PORT_CONFLICTS=$((PORT_CONFLICTS + 1))
    else
        log_success "Port $port is available"
    fi
done

if [[ $PORT_CONFLICTS -gt 0 ]]; then
    log_warning "$PORT_CONFLICTS port(s) in use - tests will use available ports"
fi

# Create test results directory
log "Setting up test results directory..."
TEST_RESULTS_DIR="$PROJECT_ROOT/test-results/cursor-mcp"
mkdir -p "$TEST_RESULTS_DIR"
log_success "Test results directory: $TEST_RESULTS_DIR"

# Verify Swift package can build
log "Verifying Swift package can build..."
cd "$PROJECT_ROOT"
if swift build 2>&1 | grep -q "error:"; then
    log_error "Swift package build has errors"
    log "Run 'swift build' to see details"
    exit 1
fi
log_success "Swift package builds successfully"

# Verify tests can be discovered
log "Verifying tests can be discovered..."
# Note: Test discovery requires compilation, which may take time
# We'll do a basic check that the test file exists and can compile
if swift build 2>&1 | grep -q "error:"; then
    log_warning "Build has errors - test discovery may fail"
else
    # Try to list tests (this may take a moment)
    if swift test --list-tests 2>/dev/null | grep -qi "cursorconnection"; then
        log_success "Cursor connection tests found in test suite"
    else
        log_warning "Cursor connection tests not yet discoverable (may need compilation)"
        log "Run 'swift test --list-tests' manually to verify after first build"
    fi
fi

# Summary
echo ""
log_success "=========================================="
log_success "Environment setup complete!"
log_success "=========================================="
log_success "All prerequisites verified"
log_success "Ready to run Cursor MCP tests"
log_success "Run: ./Scripts/test_cursor_mcp.sh"
log_success "=========================================="

exit 0

