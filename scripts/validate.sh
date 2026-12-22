#!/bin/sh

# Stop on unhandled command failures and unset variables.
set -eu

# Load shared logging and error-handling functions.
. ./scripts/lib/common.sh

# Iterate over shell scripts in the existing project directories.
for file in scripts/*.sh \
            scripts/lib/*.sh \
            scripts/preflight/*.sh \
            tests/*.sh
do
    # Skip unmatched glob patterns when a directory has no scripts.
    [ -f "$file" ] || continue

    # Validate shell syntax without executing the script.
    run "Validate $file" sh -n "$file"
done

# Report successful completion.
log OK "Validation complete"
