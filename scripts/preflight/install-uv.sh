#!/bin/sh

# Stop on unhandled failures and unset variables.
set -eu

# Load shared logging and execution functions.
. ./scripts/lib/common.sh

# Do not install user tooling as root.
[ "$(id -u)" -ne 0 ] ||
    die "Run the uv installer as a regular user."

# Include the standard user-local binary directory.
export PATH="$PATH:$HOME/.local/bin"

# Match the version tested by our existing CI workflow.
uv_version="0.13.9"

# Preserve an existing uv installation.
if command -v uv >/dev/null 2>&1; then
    log SKIP "uv already installed: $(uv --version)"
    exit 0
fi

# Create a temporary file for the official installer.
installer=$(mktemp)

# Remove the installer when the script exits.
trap 'rm -f "$installer"' 0

# Download the version-specific installer over HTTPS.
run "Download uv $uv_version installer" \
    curl --proto '=https' --tlsv1.2 -fsSL \
    "https://astral.sh/uv/$uv_version/install.sh" \
    -o "$installer"

# Install uv without modifying the user's shell configuration.
run "Install uv $uv_version" \
    env UV_INSTALL_DIR="$HOME/.local/bin" \
    UV_NO_MODIFY_PATH=1 \
    sh "$installer"

# Verify that uv is available after installation.
command -v uv >/dev/null 2>&1 ||
    die "uv installation could not be verified."

# Report the installed version.
log OK "$(uv --version)"
