# System Requirements

Host must meet the following conditions for bootstrap:

- OS is Debian or Ubuntu-based
- `git`, `make`, `uv` and `shellcheck` are installed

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

