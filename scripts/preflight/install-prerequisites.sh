#!/bin/sh

# Stop on unhandled command failures and unset variables.
set -eu

# Load shared logging and execution functions.
. ./scripts/lib/common.sh

# Reject unsupported operating systems before making changes.
sh scripts/preflight/check-os.sh

# Ensure the native package manager is available.
command -v apt-get >/dev/null 2>&1 ||
    die "Required command not found: apt-get"

# Refresh the native package index.
run "Refresh package index" \
    as_root apt-get update

# Install project-required native packages.
run "Install native prerequisites" \
    as_root apt-get install -y \
        git \
        make \
        shellcheck \
        curl \
        ca-certificates \
        python3-apt

# Report successful prerequisite installation.
log OK "Native prerequisites installed"
