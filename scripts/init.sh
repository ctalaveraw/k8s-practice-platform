#!/bin/sh

# Stop on unhandled failures and unset variables.
set -eu

# Load shared logging and execution functions.
. ./scripts/lib/common.sh

# Prevent installation of user tooling under the root account.
[ "$(id -u)" -ne 0 ] ||
    die "Run initialization as a regular user."

# Install native dependencies and verify OS compatibility.
sh scripts/preflight/install-prerequisites.sh

# Include user-local executables in subsequent commands.
export PATH="$PATH:$HOME/.local/bin"

# Install uv if it is not already available.
sh scripts/preflight/install-uv.sh

# Initialize the project-local Python and Ansible runtime.
sh scripts/preflight/bootstrap.sh

# Preserve an existing OpenTofu installation.
if command -v tofu >/dev/null 2>&1; then
    log SKIP "OpenTofu already installed"
else

    # Configure OpenTofu using the project-local Ansible runtime.
    .venv/bin/ansible-playbook \
        -i localhost, \
        ansible/host.yml \
        "$@"
fi

# Verify that OpenTofu is available.
tofu version

# Report successful workstation initialization.
log OK "Workstation initialization complete"
