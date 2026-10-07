#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

source ./vars.sh

# Check if a target directory is provided
TARGET_DIR="${1:-.}"

echo "Processing files in: $TARGET_DIR"

# Find all files recursively and process them
find "$TARGET_DIR" -type f -not -path '*/.*' | while IFS= read -r file; do
    # Skip binary files or the script itself
    if file --mime "$file" | grep -q "charset=binary"; then
        continue
    fi

    # Perform envsubst in a temporary file, then overwrite original
    envsubst < "$file" > "$file.tmp" && mv "$file.tmp" "$file"
    echo "Updated: $file"
done

echo "Environment variable replacement complete."
