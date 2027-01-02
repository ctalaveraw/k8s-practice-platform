#!/bin/sh

# Exit on unhandled failures and unset variables.
set -eu

# Reuse the existing project logging functions.
. ./scripts/lib/common.sh

# Require the Incus command-line client.
command -v incus >/dev/null 2>&1 ||
    die "Incus is not installed."

log OK "Incus client available"

# Verify hardware virtualization is exposed by the host.
# Incus manages access to KVM through its daemon.
[ -c /dev/kvm ] ||
    die "KVM device is unavailable."

log OK "KVM device available"

# Verify that the operator can communicate with the local daemon.
# Force local access rather than using a configured remote server.
run "Verify local Incus daemon access" \
    incus --force-local version

# Verify storage access using human-readable output.
run "Verify Incus storage access" \
    incus --force-local storage list

# Verify network access using human-readable output.
run "Verify Incus network access" \
    incus --force-local network list

# Report successful backend compatibility verification.
log OK "Incus host compatibility checks passed"
