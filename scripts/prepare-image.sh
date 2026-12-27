#!/bin/sh

# Exit on unhandled failures and unset variables.
set -eu

# Load shared logging and error-handling functions.
. ./scripts/lib/common.sh

# Define the runtime directory and destination image.
runtime=.runtime
image="$runtime/ubuntu-24.04-server-cloudimg-amd64.img"

# Pin the upstream Ubuntu cloud image release.
url="https://cloud-images.ubuntu.com/releases/noble/release-20261213/ubuntu-24.04-server-cloudimg-amd64.img"

# Identify the shared checksum file.
checksum_file=infrastructure/images/ubuntu-24.04-amd64.sha256

# Require the pinned checksum to exist.
[ -s "$checksum_file" ] ||
    die "Image checksum file is missing or empty."

# Read the expected SHA-256 checksum.
checksum=$(cat "$checksum_file")

# Define a reusable image verification function.
verify_image() {
    printf '%s  %s\n' "$checksum" "$1" |
        sha256sum --check --status
}

# Restrict permissions on newly created files.
umask 077

# Reject symbolic links to external runtime directories.
[ ! -L "$runtime" ] ||
    die "Runtime directory must not be a symbolic link."

# Create the runtime directory if necessary.
mkdir -p "$runtime"

# Preserve and verify an already downloaded image.
if [ -e "$image" ] || [ -L "$image" ]; then

    # Require a regular file rather than a symbolic link.
    if [ ! -f "$image" ] || [ -L "$image" ]; then
        die "Invalid cached image."
    fi

    # Verify the cached image before reusing it.
    run "Verify cached Ubuntu image" verify_image "$image"

    # Avoid unnecessary network downloads.
    log SKIP "Verified Ubuntu image already exists"
    exit 0
fi

# Require the HTTP download utility.
command -v curl >/dev/null 2>&1 ||
    die "curl is required."

# Create a temporary file for the incomplete download.
tmp=$(mktemp "$runtime/.ubuntu-image.XXXXXX") ||
    die "Cannot create temporary image file."

# Remove incomplete downloads on exit or interruption.
trap 'rm -f "$tmp"' 0
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

# Download the pinned image from Canonical.
run "Download Ubuntu cloud image" \
    curl --fail --location --show-error \
        --output "$tmp" "$url"

# Verify the downloaded image before installing it.
run "Verify downloaded Ubuntu image" verify_image "$tmp"

# Move the verified image into its expected location.
mv -T "$tmp" "$image"

# Report successful image preparation.
log OK "Ubuntu cloud image prepared"
