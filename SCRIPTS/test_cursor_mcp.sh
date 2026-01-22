#!/bin/bash

# Cursor MCP Connection Test Runner
# This script runs automated tests for Cursor connecting to MCP servers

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
OUTPUT_DIR="${OUTPUT_DIR:-$PROJECT_ROOT/test-results/cursor-mcp}"
LOG_FILE="$OUTPUT_DIR/test-run.log"
TEST_FILTER="CursorConnectionTests"
VERBOSE=false
COVERAGE=false
NO_CLEANUP=false
TEST_CATEGORY="all"

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --verbose|-v)
            VERBOSE=true
            shift
            ;;
        --coverage|-c)
            COVERAGE=true
            shift
            ;;
        --no-cleanup)
            NO_CLEANUP=true
            shift
            ;;
        --output-dir|-o)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        --all)
            TEST_CATEGORY="all"
            shift
            ;;
        --connection)
            TEST_CATEGORY="connection"
            shift
            ;;
        --tools)
            TEST_CATEGORY="tools"
            shift
            ;;
        --resources)
            TEST_CATEGORY="resources"
            shift
            ;;
        --e2e)
            TEST_CATEGORY="e2e"
            shift
            ;;
        --quick)
            TEST_CATEGORY="quick"
            shift
            ;;
        --help|-h)
            echo "Usage: $0 [options]"
            echo ""
            echo "Options:"
            echo "  --verbose, -v          Detailed output"
            echo "  --coverage, -c         Run with code coverage"
            echo "  --no-cleanup           Skip cleanup after tests"
            echo "  --output-dir, -o DIR   Specify output directory (default: test-results/cursor-mcp)"
            echo "  --all                  Run all Cursor tests (default)"
            echo "  --connection            Run only connection tests"
            echo "  --tools                 Run only tool discovery/execution tests"
            echo "  --resources             Run only resource tests"
            echo "  --e2e                   Run only end-to-end flow test"
            echo "  --quick                 Run fast subset of tests"
            echo "  --help, -h              Show this help message"
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

# Functions
log() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "$LOG_FILE"
}

log_success() {
    echo -e "${GREEN}✓${NC} $1" | tee -a "$LOG_FILE"
}

log_error() {
    echo -e "${RED}✗${NC} $1" | tee -a "$LOG_FILE"
}

log_warning() {
    echo -e "${YELLOW}⚠${NC} $1" | tee -a "$LOG_FILE"
}

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Pre-flight checks
log "Running pre-flight checks..."

# Check if Swift is available
if ! command -v swift &> /dev/null; then
    log_error "Swift is not installed or not in PATH"
    exit 1
fi
log_success "Swift found: $(swift --version | head -n1)"

# Check if we're in the project root
if [[ ! -f "$PROJECT_ROOT/Package.swift" ]]; then
    log_error "Not in project root (Package.swift not found)"
    exit 1
fi
log_success "Project root verified"

# Check port availability (basic check)
log "Checking port availability..."
if lsof -Pi :3000 -sTCP:LISTEN -t >/dev/null 2>&1; then
    log_warning "Port 3000 is in use - tests may need different ports"
fi
log_success "Port check complete"

# Determine test filter based on category
case $TEST_CATEGORY in
    all)
        FILTER_ARG="CursorConnectionTests"
        ;;
    connection)
        FILTER_ARG="CursorConnectionTests/testCursorConnection_ShouldCompleteInitialization|CursorConnectionTests/testCursorConnection_WithWrongProtocolVersion"
        ;;
    tools)
        FILTER_ARG="CursorConnectionTests/testCursorToolDiscovery|CursorConnectionTests/testCursorToolCall"
        ;;
    resources)
        FILTER_ARG="CursorConnectionTests/testCursorConnection_ResourceAccess"
        ;;
    e2e)
        FILTER_ARG="CursorConnectionTests/testCursorConnection_RealWorldFlow"
        ;;
    quick)
        FILTER_ARG="CursorConnectionTests/testCursorConnection_ShouldCompleteInitialization|CursorConnectionTests/testCursorToolDiscovery_ShouldReturnAllTools"
        ;;
    *)
        FILTER_ARG="CursorConnectionTests"
        ;;
esac

# Build Swift test command
SWIFT_TEST_CMD="swift test"
SWIFT_TEST_CMD="$SWIFT_TEST_CMD --filter '$FILTER_ARG'"

if [[ "$COVERAGE" == true ]]; then
    SWIFT_TEST_CMD="$SWIFT_TEST_CMD --enable-code-coverage"
fi

if [[ "$VERBOSE" == true ]]; then
    SWIFT_TEST_CMD="$SWIFT_TEST_CMD"
else
    SWIFT_TEST_CMD="$SWIFT_TEST_CMD 2>&1"
fi

# Run tests
log "Running Cursor MCP connection tests..."
log "Filter: $FILTER_ARG"
log "Command: $SWIFT_TEST_CMD"

cd "$PROJECT_ROOT"

# Capture test output
TEST_OUTPUT_FILE="$OUTPUT_DIR/test-output.txt"
START_TIME=$(date +%s)

# Run tests and capture output
set +e
if [[ "$VERBOSE" == true ]]; then
    eval "$SWIFT_TEST_CMD" | tee "$TEST_OUTPUT_FILE"
    TEST_EXIT_CODE=${PIPESTATUS[0]}
else
    eval "$SWIFT_TEST_CMD" > "$TEST_OUTPUT_FILE" 2>&1
    TEST_EXIT_CODE=$?
    
    # Show summary from output
    if grep -q "Test Suite.*passed\|Test Suite.*failed" "$TEST_OUTPUT_FILE"; then
        grep -E "Test Suite|Test Case|passed|failed" "$TEST_OUTPUT_FILE" | tail -20
    fi
fi
set -e

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

# Parse test results
# Count passed tests (both "passed" and "✓" patterns)
PASSED_TESTS=$(grep -E "passed|Test Case.*passed|Test Suite.*passed" "$TEST_OUTPUT_FILE" 2>/dev/null | wc -l | tr -d ' ' || echo "0")
# Count failed tests more accurately
FAILED_TESTS=$(grep -E "failed|Test Case.*failed|Test Suite.*failed" "$TEST_OUTPUT_FILE" 2>/dev/null | wc -l | tr -d ' ' || echo "0")
# Count total tests that started
TOTAL_TESTS=$(grep -E "Test Case.*started|Test Suite.*started" "$TEST_OUTPUT_FILE" | wc -l | tr -d ' ' || echo "0")

# If we can't parse from output, try from test summary lines
if [[ $TOTAL_TESTS -eq 0 ]]; then
    # Try to extract from "Executed X tests" pattern
    EXECUTED_LINE=$(grep -E "Executed.*test" "$TEST_OUTPUT_FILE" | head -1)
    if [[ -n "$EXECUTED_LINE" ]]; then
        # Extract number from "Executed X tests" or "Executed X tests, with Y failures"
        TOTAL_TESTS=$(echo "$EXECUTED_LINE" | grep -oE "Executed [0-9]+" | grep -oE "[0-9]+" | head -1 || echo "0")
        FAILED_TESTS=$(echo "$EXECUTED_LINE" | grep -oE "[0-9]+ failure" | grep -oE "[0-9]+" | head -1 || echo "0")
        PASSED_TESTS=$((TOTAL_TESTS - FAILED_TESTS))
    fi
fi

# Generate summary
log ""
log "=========================================="
log "Test Summary"
log "=========================================="
log "Duration: ${DURATION}s"
log "Total Tests: $TOTAL_TESTS"
log_success "Passed: $PASSED_TESTS"
if [[ $FAILED_TESTS -gt 0 ]]; then
    log_error "Failed: $FAILED_TESTS"
else
    log_success "Failed: $FAILED_TESTS"
fi
log "=========================================="

# Generate JSON report
JSON_REPORT="$OUTPUT_DIR/test-results.json"
cat > "$JSON_REPORT" <<EOF
{
  "timestamp": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "duration_seconds": $DURATION,
  "test_category": "$TEST_CATEGORY",
  "total_tests": $TOTAL_TESTS,
  "passed": $PASSED_TESTS,
  "failed": $FAILED_TESTS,
  "exit_code": $TEST_EXIT_CODE,
  "success": $([ $TEST_EXIT_CODE -eq 0 ] && echo "true" || echo "false")
}
EOF

# Generate HTML report (simple)
HTML_REPORT="$OUTPUT_DIR/test-report.html"
cat > "$HTML_REPORT" <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>Cursor MCP Test Results</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .header { background: #f0f0f0; padding: 10px; border-radius: 5px; }
        .success { color: green; }
        .failure { color: red; }
        .summary { margin: 20px 0; }
        pre { background: #f5f5f5; padding: 10px; overflow-x: auto; }
    </style>
</head>
<body>
    <div class="header">
        <h1>Cursor MCP Connection Test Results</h1>
        <p>Generated: $(date)</p>
    </div>
    <div class="summary">
        <h2>Summary</h2>
        <p><strong>Duration:</strong> ${DURATION}s</p>
        <p><strong>Total Tests:</strong> $TOTAL_TESTS</p>
        <p class="$([ $PASSED_TESTS -gt 0 ] && echo "success" || echo "")"><strong>Passed:</strong> $PASSED_TESTS</p>
        <p class="$([ $FAILED_TESTS -gt 0 ] && echo "failure" || echo "")"><strong>Failed:</strong> $FAILED_TESTS</p>
        <p><strong>Exit Code:</strong> $TEST_EXIT_CODE</p>
    </div>
    <div>
        <h2>Test Output</h2>
        <pre>$(cat "$TEST_OUTPUT_FILE" | sed 's/</\&lt;/g; s/>/\&gt;/g')</pre>
    </div>
</body>
</html>
EOF

log_success "Reports generated:"
log "  - JSON: $JSON_REPORT"
log "  - HTML: $HTML_REPORT"
log "  - Log: $LOG_FILE"
log "  - Output: $TEST_OUTPUT_FILE"

# Cleanup
if [[ "$NO_CLEANUP" == false ]]; then
    log "Performing cleanup..."
    # Tests handle their own cleanup, but we can verify ports are released
    log_success "Cleanup complete"
fi

# Exit with test exit code
if [[ $TEST_EXIT_CODE -eq 0 ]]; then
    log_success "All tests passed!"
    exit 0
else
    log_error "Some tests failed (exit code: $TEST_EXIT_CODE)"
    log "Check $TEST_OUTPUT_FILE for details"
    exit $TEST_EXIT_CODE
fi

