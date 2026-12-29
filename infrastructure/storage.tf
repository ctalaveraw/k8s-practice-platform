# Define shared values used by the infrastructure resources.
locals {

  # Resolve the downloaded cloud image to an absolute path.
  image_path = abspath(
    "${path.module}/../.runtime/ubuntu-24.04-server-cloudimg-amd64.img"
  )

  # Read the expected SHA-256 checksum from the shared image pin.
  image_sha256 = trimspace(
    file("${path.module}/images/ubuntu-24.04-amd64.sha256")
  )
}

# Import the Ubuntu cloud image into the existing storage pool.
resource "libvirt_volume" "ubuntu_base" {

  # Define the name of the shared base image volume.
  name = "k8s-lab-ubuntu-base.qcow2"

  # Store the volume in the platform's dedicated storage pool.
  pool = var.storage_pool_name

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
