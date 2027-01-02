#!/bin/sh

# Stop on unhandled failures and unset variables.
set -eu

# Load shared logging and error-handling functions.
. ./scripts/lib/common.sh

# Identify the declarative persistent resource configuration.
preseed=incus/preseed.yaml

# Require a nonempty configuration file.
[ -s "$preseed" ] ||
    die "Incus preseed configuration is missing."

# Inspect all local Incus instances before initialization.
# Capture the command output separately so failures are not hidden.
instances=$(incus --force-local list \
    --all-projects --format=csv -c n) ||
    die "Cannot inspect existing Incus instances."

# Refuse persistent configuration changes while instances exist.
# This conservative guard includes stopped instances.
[ -z "$instances" ] ||
    die "Incus instances exist. Review before reinitializing."

# Apply the persistent resource configuration through Incus.
run "Apply Incus platform configuration" \
    incus --force-local admin init --preseed < "$preseed"

# Report successful completion.
log OK "Incus platform initialized"
