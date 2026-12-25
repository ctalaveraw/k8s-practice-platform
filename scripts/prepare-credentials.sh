#!/bin/sh

# Exit on unhandled failures and unset variables.
set -eu

# Load shared logging and error-handling functions.
. ./scripts/lib/common.sh

# Define the project-local credential paths.
runtime=.runtime
credentials="$runtime/credentials"

# Restrict permissions on newly created files.
umask 077

# Ensure the SSH key generator is installed.
command -v ssh-keygen >/dev/null 2>&1 ||
    die "ssh-keygen is required."

# Reject symbolic links to external runtime directories.
[ ! -L "$runtime" ] ||
    die "Runtime directory must not be a symbolic link."

# Create the private runtime directory.
mkdir -p "$runtime"
chmod 700 "$runtime"

# Preserve an existing complete credential directory.
if [ -e "$credentials" ] || [ -L "$credentials" ]; then

    # Require a real directory rather than a symbolic link.
    if [ ! -d "$credentials" ] || [ -L "$credentials" ]; then
        die "Invalid credentials directory."
    fi

    # Verify both expected key files exist.
    for name in id_ed25519 id_ed25519.pub; do

        # Reject missing, empty, or symbolic-linked key files.
        if [ ! -f "$credentials/$name" ] ||
            [ -L "$credentials/$name" ] ||
            [ ! -s "$credentials/$name" ]; then

            die "Incomplete runtime credentials."
        fi
    done

    # Restrict access to the private key.
    chmod 700 "$credentials"
    chmod 600 "$credentials/id_ed25519"

    # Preserve the existing SSH identity.
    log SKIP "Existing runtime credentials preserved"
    exit 0
fi

# Inspect existing local OpenTofu state before generating credentials.
if [ -f infrastructure/terraform.tfstate ]; then

    # Retrieve the addresses of currently managed resources.
    resources=$(tofu -chdir=infrastructure state list) ||
        die "Cannot inspect infrastructure state."

    # Never generate a new identity for deployed infrastructure.
    [ -z "$resources" ] ||
        die "Infrastructure exists but lab credentials are missing."

# Reject ambiguous recovery situations involving backup state.
elif [ -e infrastructure/terraform.tfstate.backup ]; then
    die "Backup state exists without current state. Inspect before continuing."
fi

# Prepare credentials in a private temporary directory.
tmp=$(mktemp -d "$runtime/.credentials.XXXXXX") ||
    die "Cannot create temporary credentials directory."

# Remove incomplete credentials on exit or interruption.
trap 'rm -rf "$tmp"' 0
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

# Generate a dedicated SSH key for automated lab access.
run "Generate lab SSH key" \
    ssh-keygen -q -t ed25519 -N '' \
    -C k8s-practice-platform \
    -f "$tmp/id_ed25519"

# Restrict access to the generated private key.
chmod 600 "$tmp/id_ed25519"

# Install the completed credential directory.
mv -T "$tmp" "$credentials"

# Report successful credential preparation.
log OK "Lab credentials initialized"
