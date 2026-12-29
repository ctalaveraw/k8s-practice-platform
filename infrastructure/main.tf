# Provision each lab node using the reusable VM module.
module "vm" {

  # Load the local module containing the VM resources.
  source = "./modules/vm"

  # Create one module instance for each declared node.
  for_each = local.nodes

  # Use the map key as the virtual machine's hostname.
  name = each.key

  # Allocate the compute resources defined for this node.
  vcpus      = each.value.vcpus
  memory_mib = each.value.memory_mib

  # Allocate the writable disk capacity defined for this node.
  disk_gib = each.value.disk_gib

  # Consume the existing host-provided storage and network resources.
  pool_name    = var.storage_pool_name
  network_name = var.network_name

  # Pass the declared node address and shared network gateway.
  network_address = each.value.network_address
  network_gateway = var.network_gateway

  # Reuse the shared Ubuntu base image for every virtual machine.
  base_image_path = libvirt_volume.ubuntu_base.path

  # Authorize the operator's project-local SSH public key.
  ssh_public_key = var.ssh_public_key
}
