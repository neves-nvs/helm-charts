#!/bin/bash
#
# Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
#

set -e

# Script to validate copyright headers in Helm chart files
# Usage: ./validate-copyright.sh [directory]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHART_DIR="${1:-$(dirname "$SCRIPT_DIR")}"

# Expected copyright header (without leading comment characters)
EXPECTED_COPYRIGHT="Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property."

# File patterns to check (relative to chart directory)
FILE_PATTERNS=(
    "*.yaml"
    "*.yml" 
    "*.sh"
    "*.tpl"
    "templates/*.yaml"
    "templates/*.yml"
    "tests/*.yaml"
    "tests/*.yml"
    "scripts/**/*.sh"
    "config/**/*.yaml"
    "config/**/*.yml"
)

# Files to exclude from copyright check
EXCLUDE_PATTERNS=(
    "Chart.lock"
    "values-*.yaml"
    "values.yaml"
    ".helmignore"
    "README.md"
    "NOTES.txt"
    "jenkins-agent.yaml"
)

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Counters
TOTAL_FILES=0
FILES_WITH_COPYRIGHT=0
FILES_WITHOUT_COPYRIGHT=0

echo "🔍 Validating copyright headers in Helm chart files..."
echo "📁 Chart directory: $CHART_DIR"
echo ""

# Function to check if file should be excluded
should_exclude_file() {
    local file="$1"
    local basename_file=$(basename "$file")
    
    for pattern in "${EXCLUDE_PATTERNS[@]}"; do
        if [[ "$basename_file" == $pattern ]]; then
            return 0
        fi
    done
    return 1
}

# Function to check copyright in a file
check_copyright() {
    local file="$1"
    local relative_path="${file#$CHART_DIR/}"
    
    # Skip if file should be excluded
    if should_exclude_file "$file"; then
        return 0
    fi
    
    # Skip if file doesn't exist or is not readable
    if [[ ! -f "$file" || ! -r "$file" ]]; then
        return 0
    fi
    
    TOTAL_FILES=$((TOTAL_FILES + 1))
    
    # Read first few lines to check for copyright
    local header_lines=$(head -n 10 "$file")
    
    if echo "$header_lines" | grep -q "$EXPECTED_COPYRIGHT"; then
        FILES_WITH_COPYRIGHT=$((FILES_WITH_COPYRIGHT + 1))
        echo -e "${GREEN}✓${NC} $relative_path"
        return 0
    else
        FILES_WITHOUT_COPYRIGHT=$((FILES_WITHOUT_COPYRIGHT + 1))
        echo -e "${RED}✗${NC} $relative_path - Missing copyright header"
        return 1
    fi
}

# Function to find files matching patterns
find_files() {
    local pattern="$1"
    find "$CHART_DIR" -type f -name "$pattern" 2>/dev/null || true
}

# Main validation logic
echo "Checking files for copyright headers..."
echo ""

VALIDATION_FAILED=false

# Check each file pattern
for pattern in "${FILE_PATTERNS[@]}"; do
    while IFS= read -r -d '' file; do
        if ! check_copyright "$file"; then
            VALIDATION_FAILED=true
        fi
    done < <(find "$CHART_DIR" -type f -name "$pattern" -print0 2>/dev/null)
done

echo ""
echo "📊 Summary:"
echo "  Total files checked: $TOTAL_FILES"
echo -e "  Files with copyright: ${GREEN}$FILES_WITH_COPYRIGHT${NC}"
echo -e "  Files without copyright: ${RED}$FILES_WITHOUT_COPYRIGHT${NC}"

if [[ "$VALIDATION_FAILED" == "true" ]]; then
    echo ""
    echo -e "${RED}❌ Copyright validation failed!${NC}"
    echo ""
    echo "Expected copyright header format:"
    echo "#"
    echo "# $EXPECTED_COPYRIGHT"
    echo "#"
    echo ""
    echo "Please add the copyright header to the files listed above."
    exit 1
else
    echo ""
    echo -e "${GREEN}✅ All files have valid copyright headers!${NC}"
    exit 0
fi
