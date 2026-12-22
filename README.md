# K8s Practice Platform
This lab is meant for easy, disposable deployment of VMs for practicing K8s easily

## Tooling
Stack used for project deployment:

| Tooling | Role |
| :--- | :--- |
| GitHub Actions | CI pipeline runner |
| Ansible | Configuration management |
| OpenTofu | VM infrastructure provisioning |
| `libvirt` | VM infrastructure provider |
| `cloud-init` | VM first boot configuration |
| `uv` | Python dependency management |
| `make` | Entry point for task execution |

Stack for Kubernetes cluster:

| Tooling | Role |
| :--- | :--- |
| Kustomize | Kubernetes manifest generation |
| `kubeadm` | Kubernetes cluster bootstrap |
| `containerd` | Kubernetes cluster container runtime |

