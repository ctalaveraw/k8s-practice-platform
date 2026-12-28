# Provision a virtual machine using our reusable VM module.
module "vm" {

  # Load the local module containing the VM resources.
  source = "./modules/vm"

  # Define the identity of the guest.
  name = "k8s-lab-01"

  # Allocate virtual compute resources.
  vcpus      = 2
  memory_mib = 2048

  # Set the writable disk capacity in GiB.
  disk_gib = 20

  # Consume the selected host-provided storage and network resources.
  pool_name    = var.storage_pool_name
  network_name = var.network_name

  # Pass the resolved path of the shared base image.
  base_image_path = libvirt_volume.ubuntu_base.path

  # Pass the operator's authorized SSH public key.
  ssh_public_key = var.ssh_public_key
}
