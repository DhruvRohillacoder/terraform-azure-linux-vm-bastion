variable "name_prefix" {
  description = "Short prefix for names of networking resources."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the network resources."
  type        = string
}

variable "location" {
  description = "Azure region for network resources."
  type        = string
}

variable "address_space" {
  description = "IPv4 address space for the virtual network."
  type        = list(string)
}

variable "subnet_cidr" {
  description = "IPv4 CIDR for the VM subnet."
  type        = string
}

variable "admin_source_cidr" {
  description = "Trusted IPv4 CIDR allowed to SSH to the VM."
  type        = string
}

variable "tags" {
  description = "Tags applied to resources that support tagging."
  type        = map(string)
}
