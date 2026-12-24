# Define the external providers required by this configuration.
terraform {
  required_providers {

    # Declare the provider responsible for managing libvirt resources.
    libvirt = {

      # Identify the provider in the provider registry.
      source = "dmacvicar/libvirt"

      # Pin the provider version to preserve reproducibility.
      version = "0.9.9"
    }
  }
}

# Configure how the libvirt provider connects to the hypervisor.
provider "libvirt" {

  # Connect to the local system-level QEMU/libvirt instance.
  uri = "qemu:///system"
}
