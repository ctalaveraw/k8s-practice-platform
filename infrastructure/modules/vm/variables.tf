# Identify the virtual machine and its associated resources.
variable "name" {
  description = "Name assigned to the virtual machine"
  type        = string
}

# Specify the number of guest virtual CPUs.
variable "vcpus" {
  description = "Number of virtual CPUs"
  type        = number
}

# Specify the amount of guest memory.
variable "memory_mib" {
  description = "Guest memory capacity in MiB"
  type        = number
}

# Specify the capacity of the writable operating system disk.
variable "disk_gib" {
  description = "Guest disk capacity in GiB"
  type        = number
}

# Select the existing libvirt storage pool.
variable "pool_name" {
  description = "Name of the existing libvirt storage pool"
  type        = string
}

# Select the existing libvirt virtual network.
variable "network_name" {
  description = "Name of the existing libvirt network"
  type        = string
}

# Define the static IPv4 address assigned to the guest.
variable "network_address" {
  description = "Guest IPv4 address in CIDR notation"
  type        = string
}

# Define the guest's default gateway.
variable "network_gateway" {
  description = "IPv4 gateway of the guest network"
  type        = string
}

# Identify the shared backing image.
variable "base_image_path" {
  description = "Absolute path of the managed base image"
  type        = string
}

# Authorize the operator to access the guest.
variable "ssh_public_key" {
  description = "SSH public key authorized to access the VM"
  type        = string
}
