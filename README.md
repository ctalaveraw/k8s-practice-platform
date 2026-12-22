# K8s Practice Platform

This lab is meant for easy, disposable deployment of VMs for practicing K8s easily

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
```

## Documentation

- [Project Design](docs/DESIGN.md)
- [Tooling](docs/TOOLING.md)
- [Runtime Prerequisites](docs/PREREQUISITES.md)

