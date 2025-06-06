#!/bin/bash
#
# Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
#

set -euo pipefail

# Check if version suffix is provided
if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <version-suffix>"
    echo "Example: $0 pr-11314-1"
    exit 1
fi

# Sanitize version suffix by replacing / with -
VERSION_SUFFIX=$(echo "$1" | sed 's|/|-|g')

# Configuration
CHART_DIR="charts/dremio"
CHART_YAML="${CHART_DIR}/Chart.yaml"
REGISTRY="us-west1-docker.pkg.dev/dremio-1093/dremio-helm"

# Check if we're in the right directory
if [[ ! -f "${CHART_YAML}" ]]; then
    echo "ERROR: Chart.yaml not found at ${CHART_YAML}. Please run this script from the repository root."
    exit 1
fi

# Check if helm is installed
if ! command -v helm &> /dev/null; then
    echo "ERROR: helm command not found. Please install Helm."
    exit 1
fi

# Read and backup current version
ORIGINAL_VERSION=$(grep '^version:' "${CHART_YAML}" | sed 's/^version: *"\([^"]*\)".*/\1/')
echo "Original version: ${ORIGINAL_VERSION}"

# Set up trap to always reset version and cleanup on exit
cleanup() {
    echo "Resetting Chart.yaml to original version..."
    if [[ "$OSTYPE" == "darwin"* ]]; then
        sed -i '' "s/^version: *\".*\"/version: \"${ORIGINAL_VERSION}\"/" "${CHART_YAML}"
    else
        sed -i "s/^version: *\".*\"/version: \"${ORIGINAL_VERSION}\"/" "${CHART_YAML}"
    fi

    # Clean up any package files
    if [[ -n "${PACKAGE_FILE:-}" && -f "${PACKAGE_FILE}" ]]; then
        echo "Cleaning up package file: ${PACKAGE_FILE}"
        rm -f "${PACKAGE_FILE}"
    fi
}
trap cleanup EXIT

# Extract base version (remove any existing suffix)
BASE_VERSION=$(echo "${ORIGINAL_VERSION}" | sed 's/-.*$//')
NEW_VERSION="${BASE_VERSION}-${VERSION_SUFFIX}"
echo "New version: ${NEW_VERSION}"

# Update Chart.yaml with new version
echo "Updating Chart.yaml..."
if [[ "$OSTYPE" == "darwin"* ]]; then
    sed -i '' "s/^version: *\".*\"/version: \"${NEW_VERSION}\"/" "${CHART_YAML}"
else
    sed -i "s/^version: *\".*\"/version: \"${NEW_VERSION}\"/" "${CHART_YAML}"
fi

# Package the chart
echo "Packaging chart..."
PACKAGE_OUTPUT=$(helm package "${CHART_DIR}" --destination .)
PACKAGE_FILE=$(echo "${PACKAGE_OUTPUT}" | grep -o '[^/]*\.tgz$')

# Push to registry
echo "Pushing to oci://${REGISTRY}..."
helm push "${PACKAGE_FILE}" "oci://${REGISTRY}"

echo "SUCCESS: Chart ${NEW_VERSION} pushed to oci://${REGISTRY}"
