# Show help menu with available commands when running `make` without target.
.DEFAULT_GOAL := help

# Pass logging verbosity to scripts invoked by Make.
export VERBOSE ?= 0

# These targets represent actions instead of files for a build.
.PHONY: help

# Display available project operations.
help:
	@printf '\nUsage: make <target>\n\n'
	@printf '  %-30s %s\n' \
		'help'      'Display available targets' \
		'prerequisites' 'Install native host dependencies' \
		'preflight' 'Verify host compatibility' \
		'credentials' 'Prepare lab SSH credentials' \
		'bootstrap' 'Prepare developer environment' \
		'image' 'Download and verify the pinned Ubuntu image' \
		'validate'  'Validate shell, Python and Ansible syntax' \
		'lint'      'Run ShellCheck' \
		'test'      'Run shell helper tests' \
		'check'     'Run all verification checks' \
		'hypervisor-preflight'	'Verify existing hypervisor infrastructure' \
		'hypervisor-init'	'Configure persistent hypervisor infrastructure' \
		'incus-preflight' 'Verify local Incus compatibility' \
		'incus-init' 'Configure persistent Incus infrastructure'

	@printf '\n'

# Install native dependencies using the system package manager.
.PHONY: prerequisites
prerequisites:
	@sh scripts/preflight/install-prerequisites.sh

# Verify host prerequisites without changing the system.
.PHONY: preflight
preflight:
	@sh scripts/preflight/check-host.sh

# Prepare persistent SSH credentials for the lab.
.PHONY: credentials
credentials:
	@sh scripts/prepare-credentials.sh

# Initialize the project-local Python and Ansible runtime.
.PHONY: bootstrap
bootstrap: 
	@sh scripts/preflight/bootstrap.sh

# Download and verify the pinned Ubuntu cloud image.
.PHONY: image
image:
	@sh scripts/prepare-image.sh

# Check shell, Python and Ansible syntax.
.PHONY: validate
validate:
	@sh scripts/validate.sh
	@.venv/bin/python -m py_compile scripts/libvirt-platform.py
	@.venv/bin/ansible-playbook -i localhost, \
		ansible/hypervisor.yml \
		-e @infrastructure/platform.auto.tfvars.json \
		--syntax-check

# Run static analysis against our POSIX shell scripts.
.PHONY: lint
lint:
	@shellcheck -x -s sh scripts/*.sh scripts/lib/*.sh scripts/preflight/*.sh tests/*.sh

# Run the existing shell helper tests.
.PHONY: test
test:
	@sh tests/test-common.sh

# Run the independent verification targets.
.PHONY: check
check: validate lint test

# Verify existing hypervisor infrastructure without modifying it.
.PHONY: hypervisor-preflight
hypervisor-preflight:
	@.venv/bin/ansible-playbook -i localhost, \
		ansible/hypervisor.yml \
		-e @infrastructure/platform.auto.tfvars.json \
		--tags verify

# Configure persistent hypervisor infrastructure.
.PHONY: hypervisor-init
hypervisor-init:
	@.venv/bin/ansible-playbook -i localhost, \
		ansible/hypervisor.yml \
		-e @infrastructure/platform.auto.tfvars.json -K

# Verify Incus host compatibility without modifying the system.
.PHONY: incus-preflight
incus-preflight:
	@sh scripts/preflight/check-incus.sh

# Initialize persistent Incus resources after verifying compatibility.
.PHONY: incus-init
incus-init: incus-preflight
	@sh scripts/preflight/init-incus.sh
