# Show help menu with available commands when running `make` without target.
.DEFAULT_GOAL := help

# Pass logging verbosity to scripts invoked by Make.
export VERBOSE ?= 0

# These targets represent actions instead of files for a build.
.PHONY: help preflight bootstrap validate lint test check

# Display available project operations.
help:
	@printf '\nUsage: make <target>\n\n'
	@printf '  %-30s %s\n' \
		'help'      'Display available targets' \
		'preflight' 'Verify host compatibility' \
		'bootstrap' 'Prepare developer environment' \
		'validate'  'Validate shell syntax' \
		'lint'      'Run ShellCheck' \
		'test'      'Run shell helper tests' \
		'check'     'Run all verification checks'
	@printf '\n'

# Verify host prerequisites without changing the system.
preflight:
	@sh scripts/preflight/check-host.sh

# Initialize the project-local Python and Ansible runtime.
bootstrap: 
	@sh scripts/preflight/bootstrap.sh

# Check shell syntax without executing the scripts.
validate:
	@sh scripts/validate.sh

# Run static analysis against our POSIX shell scripts.
lint:
	@shellcheck -x -s sh scripts/*.sh scripts/lib/*.sh scripts/preflight/*.sh tests/*.sh

# Run the existing shell helper tests.
test:
	@sh tests/test-common.sh

# Run the independent verification targets.
check: validate lint test

