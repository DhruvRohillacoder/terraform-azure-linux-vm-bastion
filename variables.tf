variable "resource_group_name" {
  description = "Name of the Azure resource group to create."
  type        = string
  default     = "rg-linux-vm-bastion-learning"
}

variable "location" {
  description = "Azure region for the VM and networking resources."
  type        = string
  default     = "eastus"
}

variable "vm_name" {
  description = "Name and naming prefix for the learning VM and network resources."
  type        = string
  default     = "learning-bastion"

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{0,49}$", var.vm_name))
    error_message = "vm_name must be 1-50 letters, digits, or hyphens and start with a letter or digit."
  }
}

variable "vm_size" {
  description = "Azure VM size. Standard_B1s is a small learning size; verify current free-offer eligibility."
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Linux administrator account created with SSH public-key authentication."
  type        = string
  default     = "azureuser"

  validation {
    condition     = can(regex("^[a-z_][a-z0-9_-]{0,31}$", var.admin_username))
    error_message = "admin_username must be a valid lowercase Linux username."
  }
}

variable "admin_ssh_public_key" {
  description = "OpenSSH-format public key installed for the Linux administrator. Never place a private key here."
  type        = string

  validation {
    condition     = length(trimspace(var.admin_ssh_public_key)) > 0
    error_message = "admin_ssh_public_key must contain your SSH public key."
  }
}

variable "admin_source_cidr" {
  description = "Trusted IPv4 CIDR permitted to SSH to the VM; use a fixed public IP, typically with /32."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.admin_source_cidr)) && var.admin_source_cidr != "0.0.0.0/0"
    error_message = "admin_source_cidr must be a valid IPv4 CIDR and must not be 0.0.0.0/0. Use a trusted public IP/CIDR."
  }
}

variable "tags" {
  description = "Tags applied to Azure resources that support tagging."
  type        = map(string)
  default = {
    environment = "learning"
    managed_by  = "terraform"
    project     = "azure-linux-vm-bastion"
  }
}
