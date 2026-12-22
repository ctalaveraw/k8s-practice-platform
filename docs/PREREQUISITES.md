# System Requirements

Host must meet the following conditions for bootstrap:

- OS is Debian or Ubuntu-based
- Python runtime version is between `3.12` to `3.14` and installed via native package manager
- `git`, `make` and `uv` is installed

## Verify compatibility

Host compatibility can be verified from the project root:

```bash
sh scripts/preflight/check-host.sh
```
