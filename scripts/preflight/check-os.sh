#!/bin/sh

# Stop on unhandled command failures and unset variables.
set -eu

# Load shared logging and error-handling functions.
. ./scripts/lib/common.sh

# Ensure the operating system provides identification metadata.
[ -r /etc/os-release ] ||
    die "Cannot identify the host operating system."

# Load operating system identification variables.
. /etc/os-release

# Accept Debian, Ubuntu and distributions identifying as derivatives.
case " ${ID:-} ${ID_LIKE:-} " in
    *" debian "*|*" ubuntu "*)
        log OK "Supported OS: ${PRETTY_NAME:-unknown}"
        ;;
    *)
        die "Unsupported operating system: ${PRETTY_NAME:-unknown}"
        ;;
esac