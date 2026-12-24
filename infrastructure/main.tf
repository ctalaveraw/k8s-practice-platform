# Define shared values used by the infrastructure resources.
locals {
  # Resolve the downloaded cloud image to an absolute path.
  image_path = abspath(
    "${path.module}/../.runtime/ubuntu-24.04-server-cloudimg-amd64.img"
  )

  # Expected SHA-256 checksum of the pinned Ubuntu cloud image.
  image_sha256 = "ce8aacfc51dca2628edf87901336f21d0443bb9961d8523e727f33d76c2c77e2"

  # Name assigned to the virtual machine.
  vm_name = "k8s-lab-01"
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

# Create a writable copy-on-write disk for the VM.
resource "libvirt_volume" "vm_disk" {

  # Define the volume name and destination storage pool.
  name = "${local.vm_name}.qcow2"
  pool = "default"

  # Set the virtual disk capacity to 20 GiB.
  capacity = 20 * 1024 * 1024 * 1024

  # Request sparse disk allocation.
  allocation = 0

  # Declare the writable disk format.
  target = {
    format = {
      type = "qcow2"
    }
  }

  # Reference the managed Ubuntu base image.
  backing_store = {
    path = libvirt_volume.ubuntu_base.path

    # Identify the backing image format.
    format = {
      type = "qcow2"
    }
  }
}

# Generate the cloud-init configuration disk.
resource "libvirt_cloudinit_disk" "init" {

  # Assign a name to the generated configuration disk.
  name = "${local.vm_name}-init"

  # Define the instance identity and hostname.
  meta_data = yamlencode({
    instance-id    = local.vm_name
    local-hostname = local.vm_name
  })

  # Generate the cloud-init user configuration.
  user_data = "#cloud-config\n${yamlencode({

    # Retain the Ubuntu image's default user.
    users = ["default"]

    # Authorize the supplied SSH public key.
    ssh_authorized_keys = [var.ssh_public_key]

    # Disable password-based SSH authentication.
    ssh_pwauth = false

    # Disable direct root login.
    disable_root = true
  })}"
}

# Store the generated cloud-init ISO in the existing pool.
resource "libvirt_volume" "cloudinit" {

  # Define the ISO volume name and destination pool.
  name = "${local.vm_name}-init.iso"
  pool = "default"

  # Populate the volume from the generated cloud-init disk.
  create = {
    content = {
      url = libvirt_cloudinit_disk.init.path
    }
  }
}

# Define the virtual machine.
resource "libvirt_domain" "vm" {

  # Configure the VM identity and hypervisor type.
  name = local.vm_name
  type = "kvm"

  # Allocate two virtual CPUs and 2048 MiB of memory.
  vcpu        = 2
  memory      = 2048
  memory_unit = "MiB"

  # Start the VM on deployment but not on host boot.
  running   = true
  autostart = false

  # Configure the guest architecture and boot device.
  os = {
    type         = "hvm"
    type_arch    = "x86_64"
    type_machine = "q35"

    # Boot from the guest's hard disk.
    boot_devices = [
      {
        dev = "hd"
      }
    ]
  }

  # Define the virtual hardware attached to the guest.
  devices = {
    disks = [

      # Attach the writable operating system disk.
      {
        device = "disk"

        # Configure the QEMU disk format.
        driver = {
          name = "qemu"
          type = "qcow2"
        }

        # Use the resolved path of the managed volume.
        # File sources allow AppArmor backing-chain discovery
        # on affected Ubuntu/libvirt environments.
        # Upstream: terraform-provider-libvirt#1354
        source = {
          file = {
            file = libvirt_volume.vm_disk.path
          }
        }

        # Present the root disk through VirtIO.
        target = {
          dev = "vda"
          bus = "virtio"
        }
      },

      # Attach the cloud-init ISO as a read-only optical disk.
      {
        device    = "cdrom"
        read_only = true

        # Present the ISO contents as raw disk data.
        driver = {
          name = "qemu"
          type = "raw"
        }

        # Use a managed file source for the ISO as well.
        # The previous lab observed access failures when
        # attaching this disk through a pool/volume reference.
        source = {
          file = {
            file = libvirt_volume.cloudinit.path
          }
        }

        # Present the optical drive through SATA.
        target = {
          dev = "sda"
          bus = "sata"
        }
      }
    ]

    # Attach the VM to the existing libvirt network.
    interfaces = [
      {
        # Use a paravirtualized virtual network adapter.
        model = {
          type = "virtio"
        }

        # Reference the existing default network.
        source = {
          network = {
            network = "default"
          }
        }
      }
    ]
  }
}