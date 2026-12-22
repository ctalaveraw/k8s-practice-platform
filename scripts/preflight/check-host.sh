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

# Ensure all required host commands are available.
for tool in apt-get git make uv shellcheck; do

    # command -v checks whether a command can be located.
    # Suppress its output because we only need its exit status.
    command -v "$tool" >/dev/null 2>&1 ||
        die "Required command not found: $tool"

    log OK "$tool available"
done

# Report successful completion of all compatibility checks.
log OK "Host compatibility checks passed"
