#!/bin/sh

# Stop on unhandled command failures and unset variables.
set -eu

# Load our existing logging and error-handling functions.
. ./scripts/lib/common.sh

# Ensure the operating system provides identification metadata.
[ -r /etc/os-release ] ||
    die "Cannot identify the host operating system."

# Load operating system identification variables.
. /etc/os-release

# Accept Debian, Ubuntu, and distributions identifying as their derivatives.
case " ${ID:-} ${ID_LIKE:-} " in
    *" debian "*|*" ubuntu "*)
        log OK "Supported OS: $PRETTY_NAME"
        ;;
    *)
        die "Unsupported operating system: ${PRETTY_NAME:-unknown}"
        ;;
esac

# Ensure all required developer commands are available.
for tool in apt-get dpkg-query git make uv; do

    # command -v checks whether a command can be located.
    # Suppress its output because we only need its exit status.
    command -v "$tool" >/dev/null 2>&1 ||
        die "Required command not found: $tool"

    log OK "$tool available"
done

# Verify that Python is installed through the system package manager.
[ "$(dpkg-query -W -f='${Status}' python3)" = "install ok installed" ] ||
    die "System Python package is not installed."

# Explicitly use the system interpreter rather than searching PATH.
[ -x /usr/bin/python3 ] ||
    die "System Python interpreter unavailable."

# Extract only the Python major and minor version numbers.
python_version=$(/usr/bin/python3 -c \
    'import sys; print("%d.%d" % sys.version_info[:2])')

# Enforce the Python versions supported by our pinned Ansible release.
case "$python_version" in
    3.12|3.13|3.14)
        log OK "Supported Python version: $python_version"
        ;;
    *)
        die "Unsupported Python $python_version. Required: 3.12-3.14."
        ;;
esac

# Report successful completion of all compatibility checks.
log OK "Host compatibility checks passed"
