variable "vm_name" {
  description = "Name of the Linux virtual machine."
  type        = string
}

variable "vm_size" {
  description = "Azure VM size."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the virtual machine."
  type        = string
}

variable "location" {
  description = "Azure region for the virtual machine."
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for the VM network interface."
  type        = string
}

variable "admin_username" {
  description = "Linux administrator username."
  type        = string
}

variable "admin_ssh_public_key" {
  description = "OpenSSH-format public key for administrator login."
  type        = string
}

variable "tags" {
  description = "Tags applied to VM resources that support tagging."
  type        = map(string)
}
