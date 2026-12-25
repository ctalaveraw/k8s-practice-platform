# Define shared values used by the infrastructure resources.
locals {

  # Resolve the downloaded cloud image to an absolute path.
  image_path = abspath(
    "${path.module}/../.runtime/ubuntu-24.04-server-cloudimg-amd64.img"
  )

  # Expected SHA-256 checksum of the pinned Ubuntu cloud image.
  image_sha256 = "ce8aacfc51dca2628edf87901336f21d0443bb9961d8523e727f33d76c2c77e2"
}

# Import the Ubuntu cloud image into the existing storage pool.
resource "libvirt_volume" "ubuntu_base" {

  # Define the base volume name and destination storage pool.
  name = "k8s-lab-ubuntu-base.qcow2"
  pool = "default"

  # Declare the base image format.
  target = {
    format = {
      type = "qcow2"
    }
  }

  # Populate the volume from the locally downloaded cloud image.
  create = {
    content = {
      url = local.image_path
    }
  }

  # Reject missing or invalid images before creating the volume.
  lifecycle {
    precondition {

      # Return false if calculating the checksum fails.
      condition = try(
        filesha256(local.image_path) == local.image_sha256,
        false
      )

      # Explain how the operator should resolve the failure.
      error_message = "Ubuntu cloud image is missing or has an invalid checksum."
    }
  }
}