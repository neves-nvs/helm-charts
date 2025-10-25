#!/bin/bash
#
# Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
#

#############################################
# CALL THIS SCRIPT FROM THE REPOSITORY ROOT #
#############################################

# Script to update dependencies in Chart.yaml to use GAR repositories
# This script updates multiple dependency repositories based on a configuration dictionary

# set -e  # Exit on any error - disabled for better error handling

# Configuration Dictionary: Maps dependency names to their new repository URLs
# To add new dependencies, simply add new key-value pairs here
declare -A DEPENDENCY_UPDATES=(
    ["dremio-mongodb-operator-helm"]="oci://us-west1-docker.pkg.dev/dremio-1093/dremio/dremio-mongodb-operator-helm"
    # Add more dependencies here as needed:
    # ["dremio-opensearch-operator-helm"]="oci://us-west1-docker.pkg.dev/dremio-1093/dremio/dremio-opensearch-operator-helm"
    # ["another-dependency"]="oci://new-repository-url"
)

CHART_FILE="charts/dremio/Chart.yaml"
BACKUP_FILE="${CHART_FILE}.backup"
TEMP_FILE="${CHART_FILE}.tmp"

# Check if Chart.yaml exists
if [ ! -f "$CHART_FILE" ]; then
    echo "Error: $CHART_FILE not found!"
    exit 1
fi

echo "Updating dependencies in $CHART_FILE..."
echo "Dependencies to update: ${!DEPENDENCY_UPDATES[@]}"
echo ""

# Create a backup of the original file
cp "$CHART_FILE" "$BACKUP_FILE"
echo "Backup created: $BACKUP_FILE"

# Initialize counters
updated_count=0
skipped_count=0
declare -a updated_dependencies=()
declare -a skipped_dependencies=()

# Copy original file to temp file for processing
cp "$CHART_FILE" "$TEMP_FILE"

# Iterate through each dependency in the configuration dictionary
for dependency_name in "${!DEPENDENCY_UPDATES[@]}"; do
    new_repository="${DEPENDENCY_UPDATES[$dependency_name]}"

    echo "Processing dependency: $dependency_name"

    # Check if the dependency exists in the Chart.yaml file
    if grep -q "name: $dependency_name" "$CHART_FILE"; then
        echo "  Found dependency '$dependency_name' in Chart.yaml"

        # Use awk with careful formatting preservation
        awk -v dep_name="$dependency_name" -v new_repo="$new_repository" '
        BEGIN {
            in_dependency = 0
            found_target = 0
        }

        # Start of a new dependency block (list item)
        /^  - / {
            in_dependency = 0
            found_target = 0
        }

        # Check if this dependency block contains our target dependency name
        # Handle both "- name: dep", "  name: dep" and "  name : dep" formats
        /name[ ]*:/ {
            # Extract the dependency name after the colon
            line = $0
            gsub(/^.*name[ ]*:[ ]*/, "", line)
            gsub(/[ \t]*$/, "", line)  # trim trailing whitespace
            if (line == dep_name) {
                in_dependency = 1
                found_target = 1
            }
        }

        # Reset flag when we hit a non-indented line (end of dependencies section)
        /^[^ ]/ && !/^$/ {
            in_dependency = 0
        }

        # Update repository line if we are in the target dependency block
        # Preserve exact indentation and spacing
        /^[ ]*repository[ ]*:/ && in_dependency {
            # Extract the leading whitespace to preserve indentation
            match($0, /^[ ]*/)
            leading_spaces = substr($0, 1, RLENGTH)
            # Replace the line while preserving indentation
            $0 = leading_spaces "repository: " new_repo
        }

        { print }
        ' "$TEMP_FILE" > "${TEMP_FILE}.awk"

        if [ $? -eq 0 ]; then
            mv "${TEMP_FILE}.awk" "$TEMP_FILE"
        else
            echo "  ⚠ Error: Failed to process dependency '$dependency_name'"
            rm -f "${TEMP_FILE}.awk"
            continue
        fi

        updated_dependencies+=("$dependency_name")
        ((updated_count++))
        echo "  ✓ Updated repository for '$dependency_name'"
    else
        echo "  ⚠ Warning: Dependency '$dependency_name' not found in Chart.yaml - skipping"
        skipped_dependencies+=("$dependency_name")
        ((skipped_count++))
    fi
    echo ""
done

# Replace the original file with the updated version
mv "$TEMP_FILE" "$CHART_FILE"

# Display summary
echo "========================================="
echo "Update Summary:"
echo "  Dependencies updated: $updated_count"
echo "  Dependencies skipped: $skipped_count"
echo "========================================="

# Show detailed changes for updated dependencies
if [ $updated_count -gt 0 ]; then
    echo ""
    echo "Changes made:"
    for dependency in "${updated_dependencies[@]}"; do
        echo ""
        echo "Dependency: $dependency"
        echo "Before:"
        grep -A 3 "name: $dependency" "$BACKUP_FILE" || echo "  (not found in backup)"
        echo "After:"
        grep -A 3 "name: $dependency" "$CHART_FILE" || echo "  (not found in updated file)"
    done
fi

# Show skipped dependencies
if [ $skipped_count -gt 0 ]; then
    echo ""
    echo "Skipped dependencies (not found in Chart.yaml):"
    for dependency in "${skipped_dependencies[@]}"; do
        echo "  - $dependency"
    done
fi

echo ""
if [ $updated_count -gt 0 ]; then
    echo "✓ Update completed successfully!"
    echo "Don't forget to run 'helm dependency update charts/dremio' after this change."
else
    echo "ℹ No dependencies were updated."
fi
