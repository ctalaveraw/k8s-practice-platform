# K8s Practice Platform

This lab is meant for easy, disposable deployment of VMs for practicing K8s easily

## Getting Started

Initialize a new development workstation:

```bash
sudo -v
sh scripts/init.sh
export PATH="$PATH:$HOME/.local/bin"
```

Verify the development environment:

```bash
make preflight
make check
```

## Usage

```bash
make            # Display available targets
make prerequisites  # Install native host dependencies
make preflight  # Verify host compatibility
make bootstrap  # Initialize developer environment
make validate   # Validate shell syntax
make lint       # Run ShellCheck
make test       # Run shell helper tests
make check      # Run all verification checks
make hypervisor-init      # Configure persistent hypervisor resources
make hypervisor-preflight # Verify hypervisor resources
make credentials          # Prepare lab SSH credentials
make image                # Download and verify the pinned cloud image
```

## Documentation

- [Project Design](docs/DESIGN.md)
- [Tooling](docs/TOOLING.md)
- [Runtime Prerequisites](docs/PREREQUISITES.md)

