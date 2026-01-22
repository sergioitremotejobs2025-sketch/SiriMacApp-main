#!/bin/bash

# Cursor MCP Test Results Formatter
# Parses test output and generates formatted reports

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
INPUT_FILE="${1:-}"
OUTPUT_DIR="${OUTPUT_DIR:-$PROJECT_ROOT/test-results/cursor-mcp}"

# Functions
usage() {
    echo "Usage: $0 [input_file] [options]"
    echo ""
    echo "Options:"
    echo "  --output-dir, -o DIR   Specify output directory (default: test-results/cursor-mcp)"
    echo "  --format FORMAT         Output format: console, json, html, junit (default: all)"
    echo "  --help, -h              Show this help message"
}

if [[ -z "$INPUT_FILE" ]]; then
    # Try to find the most recent test output
    if [[ -f "$OUTPUT_DIR/test-output.txt" ]]; then
        INPUT_FILE="$OUTPUT_DIR/test-output.txt"
    else
        echo "Error: No input file specified and no test output found"
        usage
        exit 1
    fi
fi

if [[ ! -f "$INPUT_FILE" ]]; then
    echo "Error: Input file not found: $INPUT_FILE"
    exit 1
fi

# Parse test results
parse_test_results() {
    local file="$1"
    
    # Extract test information
    local total_tests=$(grep -c "Test Case.*started" "$file" 2>/dev/null || echo "0")
    local passed_tests=$(grep -c "passed" "$file" 2>/dev/null || echo "0")
    local failed_tests=$(grep -c "failed" "$file" 2>/dev/null || echo "0")
    
    # Extract failed test details
    local failed_test_names=()
    while IFS= read -r line; do
        if [[ "$line" =~ Test\ Case.*failed ]]; then
            if [[ "$line" =~ Test\ Case.*-\'\[.*\]\ (.*)\' ]]; then
                failed_test_names+=("${BASH_REMATCH[1]}")
            fi
        fi
    done < "$file"
    
    # Extract duration if available
    local duration=$(grep -oE "Executed.*in [0-9.]+" "$file" | grep -oE "[0-9.]+" | tail -1 || echo "0")
    
    echo "$total_tests|$passed_tests|$failed_tests|$duration|${failed_test_names[*]}"
}

# Generate console output
format_console() {
    local file="$1"
    local results="$2"
    
    IFS='|' read -r total passed failed duration failed_names <<< "$results"
    
    echo ""
    echo "=========================================="
    echo -e "${BLUE}Cursor MCP Test Results${NC}"
    echo "=========================================="
    echo "Input File: $file"
    echo "Total Tests: $total"
    echo -e "${GREEN}Passed: $passed${NC}"
    if [[ $failed -gt 0 ]]; then
        echo -e "${RED}Failed: $failed${NC}"
        if [[ -n "$failed_names" ]]; then
            echo ""
            echo "Failed Tests:"
            for name in $failed_names; do
                echo -e "  ${RED}✗${NC} $name"
            done
        fi
    else
        echo -e "${GREEN}Failed: $failed${NC}"
    fi
    echo "Duration: ${duration}s"
    echo "=========================================="
}

# Generate JSON report
format_json() {
    local file="$1"
    local results="$2"
    local output_file="$OUTPUT_DIR/test-results-formatted.json"
    
    IFS='|' read -r total passed failed duration failed_names <<< "$results"
    
    local failed_array="["
    local first=true
    for name in $failed_names; do
        if [[ "$first" == true ]]; then
            failed_array+="\"$name\""
            first=false
        else
            failed_array+=", \"$name\""
        fi
    done
    failed_array+="]"
    
    cat > "$output_file" <<EOF
{
  "timestamp": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "source_file": "$file",
  "summary": {
    "total_tests": $total,
    "passed": $passed,
    "failed": $failed,
    "duration_seconds": $duration,
    "success_rate": $(awk "BEGIN {printf \"%.2f\", ($passed / ($total + 0.001)) * 100}")
  },
  "failed_tests": $failed_array
}
EOF
    
    echo "JSON report generated: $output_file"
}

# Generate HTML report
format_html() {
    local file="$1"
    local results="$2"
    local output_file="$OUTPUT_DIR/test-report-formatted.html"
    
    IFS='|' read -r total passed failed duration failed_names <<< "$results"
    local success_rate=$(awk "BEGIN {printf \"%.2f\", ($passed / ($total + 0.001)) * 100}")
    
    cat > "$output_file" <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>Cursor MCP Test Results</title>
    <meta charset="UTF-8">
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Arial, sans-serif;
            margin: 20px;
            background: #f5f5f5;
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 20px;
            border-radius: 5px;
            margin-bottom: 20px;
        }
        .summary {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 20px;
        }
        .stat {
            padding: 15px;
            border-radius: 5px;
            text-align: center;
        }
        .stat.total { background: #e3f2fd; }
        .stat.passed { background: #e8f5e9; color: #2e7d32; }
        .stat.failed { background: #ffebee; color: #c62828; }
        .stat.duration { background: #fff3e0; }
        .stat h3 {
            margin: 0 0 10px 0;
            font-size: 14px;
            text-transform: uppercase;
            opacity: 0.7;
        }
        .stat .value {
            font-size: 32px;
            font-weight: bold;
        }
        .failed-tests {
            margin-top: 20px;
        }
        .failed-test {
            background: #ffebee;
            padding: 10px;
            margin: 5px 0;
            border-left: 4px solid #c62828;
            border-radius: 4px;
        }
        .output {
            margin-top: 20px;
        }
        pre {
            background: #f5f5f5;
            padding: 15px;
            border-radius: 5px;
            overflow-x: auto;
            font-size: 12px;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>Cursor MCP Connection Test Results</h1>
            <p>Generated: $(date)</p>
        </div>
        
        <div class="summary">
            <div class="stat total">
                <h3>Total Tests</h3>
                <div class="value">$total</div>
            </div>
            <div class="stat passed">
                <h3>Passed</h3>
                <div class="value">$passed</div>
            </div>
            <div class="stat failed">
                <h3>Failed</h3>
                <div class="value">$failed</div>
            </div>
            <div class="stat duration">
                <h3>Duration</h3>
                <div class="value">${duration}s</div>
            </div>
        </div>
        
        <div style="text-align: center; margin: 20px 0;">
            <strong>Success Rate: ${success_rate}%</strong>
        </div>
EOF

    if [[ $failed -gt 0 ]] && [[ -n "$failed_names" ]]; then
        cat >> "$output_file" <<EOF
        <div class="failed-tests">
            <h2>Failed Tests</h2>
EOF
        for name in $failed_names; do
            cat >> "$output_file" <<EOF
            <div class="failed-test">✗ $name</div>
EOF
        done
        cat >> "$output_file" <<EOF
        </div>
EOF
    fi

    cat >> "$output_file" <<EOF
        <div class="output">
            <h2>Test Output</h2>
            <pre>$(cat "$file" | sed 's/</\&lt;/g; s/>/\&gt;/g')</pre>
        </div>
    </div>
</body>
</html>
EOF
    
    echo "HTML report generated: $output_file"
}

# Generate JUnit XML (for CI tools)
format_junit() {
    local file="$1"
    local results="$2"
    local output_file="$OUTPUT_DIR/junit-results.xml"
    
    IFS='|' read -r total passed failed duration failed_names <<< "$results"
    
    cat > "$output_file" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<testsuites>
  <testsuite name="CursorConnectionTests"
             tests="$total"
             failures="$failed"
             time="$duration"
             timestamp="$(date -u +"%Y-%m-%dT%H:%M:%SZ")">
EOF
    
    # Extract individual test cases
    while IFS= read -r line; do
        if [[ "$line" =~ Test\ Case.*-\'\[.*\]\ (.*)\' ]]; then
            local test_name="${BASH_REMATCH[1]}"
            if [[ "$line" =~ failed ]]; then
                cat >> "$output_file" <<EOF
    <testcase name="$test_name" classname="CursorConnectionTests">
      <failure message="Test failed">See output for details</failure>
    </testcase>
EOF
            else
                cat >> "$output_file" <<EOF
    <testcase name="$test_name" classname="CursorConnectionTests"/>
EOF
            fi
        fi
    done < "$file"
    
    cat >> "$output_file" <<EOF
  </testsuite>
</testsuites>
EOF
    
    echo "JUnit XML report generated: $output_file"
}

# Main execution
mkdir -p "$OUTPUT_DIR"
RESULTS=$(parse_test_results "$INPUT_FILE")

FORMAT="${FORMAT:-all}"

case "$FORMAT" in
    console)
        format_console "$INPUT_FILE" "$RESULTS"
        ;;
    json)
        format_json "$INPUT_FILE" "$RESULTS"
        ;;
    html)
        format_html "$INPUT_FILE" "$RESULTS"
        ;;
    junit)
        format_junit "$INPUT_FILE" "$RESULTS"
        ;;
    all)
        format_console "$INPUT_FILE" "$RESULTS"
        format_json "$INPUT_FILE" "$RESULTS"
        format_html "$INPUT_FILE" "$RESULTS"
        format_junit "$INPUT_FILE" "$RESULTS"
        ;;
    *)
        echo "Unknown format: $FORMAT"
        exit 1
        ;;
esac

echo ""
echo "Formatted reports generated in: $OUTPUT_DIR"

