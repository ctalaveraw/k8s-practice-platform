# System Requirements

Host must meet the following conditions for bootstrap:

- OS is Debian or Ubuntu-based
- `git`, `make`, `uv` and `shellcheck` are installed

## Install native prerequisites

Native system dependencies can be installed from the project root:

```bash
sh scripts/preflight/install-prerequisites.sh
```

If Make is already installed:

```bash
make prerequisites
```

*Note: Installation requires root privileges.*
`uv` must be installed separately.

## Verify compatibility

Host compatibility can be verified from the project root:

```bash
sh scripts/preflight/check-host.sh
```

## Bootstrap

Initialize the project-local Python environment:

```bash
sh scripts/preflight/bootstrap.sh
```

Python runtime is managed by `uv`, with the version defined
in `.python-version`.

Python library dependencies are defined in `requirements.txt`.

Verbose output can be enabled for troubleshooting:

```bash
VERBOSE=1 sh scripts/preflight/bootstrap.sh
```
