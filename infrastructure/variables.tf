# Accept the operator's SSH public key as an input.
variable "ssh_public_key" {

  # Describe the purpose of this variable.
  description = "SSH public key authorized to access the lab VM"

  # Require the supplied value to be a string.
  type = string
}

# Identify the persistent host storage pool used for guest volumes.
variable "storage_pool_name" {

  # Describe the expected host-provided resource.
  description = "Libvirt storage pool used for platform VM volumes"

  # Require the pool name to be a string.
  type = string

  # Use the platform-specific pool unless explicitly overridden.
  default = "k8s-practice-vm-storage"
}

# Identify the host-provided virtual network used by platform guests.
variable "network_name" {

  # Describe the purpose of this input.
  description = "Libvirt network used for platform VM connectivity"

  # Require the network name to be supplied as a string.
  type = string
}

# Identify the gateway of the shared virtual network.
variable "network_gateway" {

  # Describe the gateway consumed by guest network configuration.
  description = "IPv4 gateway of the platform virtual network"

  # Require the gateway to be supplied as a string.
  type = string
}
