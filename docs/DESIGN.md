# Design

Project design is dictated by the following rules:

- Bias towards open-source tooling, and using native OS packages when possible
- Host prerequisites (Python, `make`, etc.) are intentionally seperated from resources (Ansible, OpenTofu, `libvirt`, etc.) to keep scope in check
- Project lifecycle phases ( bootstrap, validation, testing, provisioning, configuration, cleanup, etc.) are clearly defined so tooling ownership does not conflict
- Dependencies are pinned to preserve reproducibility
- Idempotency and repeated execution should be safe whenever practical
- Code should be documented for easy troubleshooting
- Failures should be explicitl and logging should be helpful
- If environment is incompatible, opt for throwing errors instead of complicated changes to the system
