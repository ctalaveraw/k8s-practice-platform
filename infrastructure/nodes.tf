# Define the virtual machines belonging to the Kubernetes lab.
locals {

  # Map each node's hostname to its virtual hardware configuration.
  nodes = {

    # Allocate additional memory to the Kubernetes control plane.
    k8s-lab-control-01 = {
      vcpus           = 2
      memory_mib      = 4096
      disk_gib        = 20
      network_address = "192.168.150.10/24"
    }

    # Define the first Kubernetes worker.
    k8s-lab-worker-01 = {
      vcpus           = 2
      memory_mib      = 2048
      disk_gib        = 20
      network_address = "192.168.150.11/24"
    }

    # Define the second Kubernetes worker.
    k8s-lab-worker-02 = {
      vcpus           = 2
      memory_mib      = 2048
      disk_gib        = 20
      network_address = "192.168.150.12/24"
    }
  }
}
