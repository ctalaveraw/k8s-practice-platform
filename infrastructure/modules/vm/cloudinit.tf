# Generate the cloud-init configuration disk.
resource "libvirt_cloudinit_disk" "init" {

  # Assign a name to the generated configuration disk.
  name = "${var.name}-init"

  # Render the guest network configuration from the YAML template.
  network_config = templatefile(
    "${path.module}/templates/network-config.yaml.tftpl",
    {
      network_address = var.network_address
      network_gateway = var.network_gateway
    }
  )

  # Render instance metadata from the native YAML template.
  meta_data = templatefile(
    "${path.module}/templates/meta-data.yaml.tftpl",
    {
      name = var.name
    }
  )

  # Render guest configuration from the native YAML template.
  user_data = templatefile(
    "${path.module}/templates/user-data.yaml.tftpl",
    {
      ssh_public_key = var.ssh_public_key
    }
  )
}

# Store the generated cloud-init ISO in the libvirt storage pool.
resource "libvirt_volume" "cloudinit" {

  # Define the ISO volume name.
  name = "${var.name}-init.iso"

  # Select the storage pool supplied by the root module.
  pool = var.pool_name

  # Populate the volume from the generated cloud-init disk.
  create = {
    content = {
      url = libvirt_cloudinit_disk.init.path
    }
  }
}
