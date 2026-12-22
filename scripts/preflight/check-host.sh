#!/bin/sh

# Stop on unhandled command failures and unset variables.
set -eu

# Load shared logging and error-handling functions.
. ./scripts/lib/common.sh

# Verify operating system compatibility.
sh scripts/preflight/check-os.sh

# Ensure all required host commands are available.
for tool in apt-get git make uv shellcheck; do

    # Fail if the required command cannot be located.
    command -v "$tool" >/dev/null 2>&1 ||
        die "Required command not found: $tool"

    # Report successful command discovery.
    log OK "$tool available"
done

# Report successful completion of all compatibility checks.
log OK "Host compatibility checks passed"