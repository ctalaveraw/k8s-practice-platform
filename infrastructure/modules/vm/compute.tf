# Define the virtual machine.
resource "libvirt_domain" "vm" {

  # Configure the VM identity and hypervisor type.
  name = var.name
  type = "kvm"

  # Allocate the requested virtual compute resources.
  vcpu        = var.vcpus
  memory      = var.memory_mib
  memory_unit = "MiB"

  # Enable standard virtual hardware platform features.
  features = {

    # Enable ACPI for hardware discovery and power management.
    acpi = true

    # Enable APIC for interrupt routing between virtual devices and CPUs.
    apic = {}
  }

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

        # Use the resolved path of the managed ISO volume.
        # Avoid the pool/volume attachment issue observed
        # on affected AppArmor-enabled hosts.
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

    # Attach the VM to the supplied libvirt network.
    interfaces = [
      {
        # Use a paravirtualized virtual network adapter.
        model = {
          type = "virtio"
        }

        # Reference the network supplied by the root module.
        source = {
          network = {
            network = var.network_name
          }
        }
      }
    ]

    # Provide a pseudo-terminal-backed serial port.
    serials = [
      {
        # Present the first serial port to the guest.
        target = {
          port = 0
        }
      }
    ]

    # Expose the serial port as a libvirt console.
    consoles = [
      {
        # Connect the console to the first serial port.
        target = {
          type = "serial"
          port = 0
        }
      }
    ]
  }
}
