# Create a writable copy-on-write disk for the VM.
resource "libvirt_volume" "vm_disk" {

  # Define the volume name using the VM identity.
  name = "${var.name}.qcow2"

  # Select the storage pool supplied by the root module.
  pool = var.pool_name

  # Convert the requested capacity from GiB into bytes.
  capacity = var.disk_gib * 1024 * 1024 * 1024

  # Request sparse disk allocation.
  allocation = 0

  # Declare the writable disk format.
  target = {
    format = {
      type = "qcow2"
    }
  }

  # Reference the shared backing image supplied by the root module.
  backing_store = {

    # Use the resolved path of the managed base volume.
    path = var.base_image_path

    # Identify the backing image format.
    format = {
      type = "qcow2"
    }
  }
}