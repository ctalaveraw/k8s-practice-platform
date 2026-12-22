#!/bin/sh

# Stop on unhandled command failures and unset variables.
set -eu

# Load shared logging and error-handling functions.
. ./scripts/lib/common.sh

# Validate host compatibility before modifying the local environment.
sh scripts/preflight/check-host.sh

# Reject symbolic links to avoid modifying an external environment.
[ ! -L .venv ] ||
    die "Virtual environment must not be a symbolic link."

# Create a virtual environment if one does not already exist.
if [ ! -e .venv ]; then

    # Use the native Python interpreter.
    # Prevent uv from downloading an alternative Python interpreter.
    run "Create virtual environment" \
        uv venv \
        --no-python-downloads \
        --python /usr/bin/python3 \
        .venv

else

    # Verify that the existing environment has an executable interpreter.
    [ -x .venv/bin/python ] ||
        die "Existing virtual environment is invalid."

    # Determine the system Python major and minor version.
    system_version=$(/usr/bin/python3 -c \
        'import sys; print("%d.%d" % sys.version_info[:2])')

    # Determine the virtual environment Python major and minor version.
    venv_version=$(.venv/bin/python -c \
        'import sys; print("%d.%d" % sys.version_info[:2])')

    # Ensure the existing environment uses the expected Python version.
    [ "$system_version" = "$venv_version" ] ||
        die "Virtual environment Python version mismatch."

    log SKIP "Compatible virtual environment already exists"
fi

# Synchronize installed packages with the pinned dependency file.
# Explicitly target the project-local environment.
run "Synchronize Python dependencies" \
    uv pip sync \
    --python .venv/bin/python \
    requirements.txt

# Check installed packages for missing or incompatible dependencies.
run "Verify Python dependencies" \
    uv pip check --python .venv/bin/python

# Verify that Ansible is available from the local environment.
.venv/bin/ansible --version

# Report successful completion.
log OK "Bootstrap complete"
