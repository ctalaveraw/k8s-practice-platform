#!/bin/sh

# Stop on unhandled command failures and unset variables.
set -eu

# Load shared logging and error-handling functions.
. ./scripts/lib/common.sh

# Validate host compatibility before modifying the environment.
sh scripts/preflight/check-host.sh

# Ensure the project defines its required Python version.
[ -s .python-version ] ||
    die "Missing or empty .python-version file."

# Read the required Python version from project configuration.
python_version=$(cat .python-version)

# Reject symbolic links to avoid modifying external environments.
[ ! -L .venv ] ||
    die "Virtual environment must not be a symbolic link."

# Install the requested Python runtime using uv.
# An existing matching managed installation can be reused.
run "Install Python $python_version" \
    uv python install "$python_version"

# Locate the uv-managed Python interpreter.
# Ignore existing virtual environments when selecting the runtime.
# Do not fall back to an operating system Python installation.
python_path=$(uv python find \
    --system \
    --managed-python \
    --no-python-downloads \
    "$python_version")

# Create a virtual environment if one does not already exist.
if [ ! -e .venv ]; then

    # Use the selected managed interpreter.
    run "Create virtual environment" \
        uv venv --python "$python_path" .venv

else

    # Verify the existing environment has virtual environment metadata.
    [ -f .venv/pyvenv.cfg ] ||
      die "Virtual environment configuration is missing."

    # Verify the existing environment has an executable Python interpreter.
    [ -x .venv/bin/python ] ||
      die "Virtual environment Python interpreter is invalid."

    # Identify the base installation of the managed interpreter.
    managed_base=$("$python_path" -c \
        'import sys; print(sys.base_prefix)')

    # Identify the base installation used by the virtual environment.
    venv_base=$(.venv/bin/python -c \
        'import sys; print(sys.base_prefix)')

    # Reject environments created from a different Python installation.
    # Never automatically delete or replace an existing environment.
    [ "$managed_base" = "$venv_base" ] ||
        die "Virtual environment uses a different Python runtime."

    log SKIP "Compatible virtual environment already exists"
fi

# Synchronize packages with the pinned requirements file.
run "Synchronize Python dependencies" \
    uv pip sync \
    --python .venv/bin/python \
    requirements.txt

# Verify installed dependency compatibility.
run "Verify Python dependencies" \
    uv pip check --python .venv/bin/python

# Report the installed Ansible version.
.venv/bin/ansible --version

# Report successful bootstrap completion.
log OK "Bootstrap complete"
