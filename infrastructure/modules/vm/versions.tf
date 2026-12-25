# Declare the external providers used by this child module.
terraform {
  required_providers {

    # Identify the provider responsible for VM resources.
    libvirt = {

      # Specify the provider's registry namespace.
      source = "dmacvicar/libvirt"
    }
  }
}