# K8s Practice Platform

This lab is meant for easy, disposable deployment of VMs for practicing K8s easily

## System Requirements

Host must meet the following conditions:

- OS is Debian or Ubuntu-based
- Python runtime version is between `3.12` to `3.14` and installed via native package manager
- `git`, `make` and `uv` is installed

### Verify compatibility

Host compatibility can be verified from the project root:

```bash
sh scripts/check-host.sh
```

## Documentation

[Project Design](docs/DESIGN.md)
[Tooling](docs/TOOLING.md)
