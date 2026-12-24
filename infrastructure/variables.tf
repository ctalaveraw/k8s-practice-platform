# Accept the operator's SSH public key as an input.
variable "ssh_public_key" {

  # Describe the purpose of this variable.
  description = "SSH public key authorized to access the lab VM"

  # Require the supplied value to be a string.
  type = string
}